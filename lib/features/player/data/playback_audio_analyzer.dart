// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:audio_decoder/audio_decoder.dart';
import 'package:ember_audio/core/services/crashlytics_service.dart';
import 'package:ember_audio/features/player/data/audio_spectrum.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Decodes the active track to PCM and produces spectrum/waveform from real audio.
///
/// Reads PCM in small sliding windows directly from a WAV file on disk rather
/// than retaining the entire decoded track in memory, allowing long tracks and
/// RSS podcast episodes of arbitrary duration to use the real visualizer with
/// constant memory overhead.
class PlaybackAudioAnalyzer {
  /// Creates an analyzer.
  ///
  /// [onUnreadableFile] can be set after construction (or passed here) and is
  /// called with the file path when [AudioDecoder.convertToWav] throws an
  /// [AudioConversionException] indicating the file contains no audio track.
  /// Use this to mark the corresponding library track as corrupted.
  PlaybackAudioAnalyzer({AudioSpectrum? spectrum})
    : _spectrum = spectrum ?? AudioSpectrum();

  final AudioSpectrum _spectrum;

  /// Optional callback invoked when a file is found to contain no audio track.
  /// Set this after construction to receive corruption notifications.
  void Function(String path)? onUnreadableFile;

  static const _defaultWindowFrames = 32768;
  static const _tempFilePrefix = 'ember_viz_';
  static int _nextTempFileId = 0;
  static bool _cleanedStaleTempFiles = false;
  static final Set<String> _activeTempPaths = <String>{};

  String? _loadedPath;
  int _loadGeneration = 0;
  bool _loadFailed = false;
  Future<void>? _loading;

  RandomAccessFile? _pcmFile;
  File? _tempWavFile;
  int _sampleRate = 11025;
  int _channels = 1;
  int _dataOffset = 0;
  int _totalFrames = 0;

  Float32List? _windowSamples;
  Uint8List? _rawReadBuffer;
  int _windowStartFrame = -1;
  int _windowFrameCount = 0;

  int get _windowCapacity =>
      math.max(_defaultWindowFrames, _spectrum.fftSize * 2);

  /// Whether PCM for the current track is ready.
  bool get isReady => _pcmFile != null && _totalFrames > 0;

  /// Prepares PCM access for [path]. Safe to call repeatedly for the same file.
  Future<void> prepare(String path) {
    if (_loadedPath == path && (isReady || _loadFailed || _loading != null)) {
      return _loading ?? Future<void>.value();
    }
    final generation = ++_loadGeneration;
    _closePcmSource();
    _loadedPath = path;
    _loadFailed = false;
    _spectrum.reset();
    _loading = _load(path, generation);
    return _loading!;
  }

  Future<void> _load(String path, int generation) async {
    try {
      final sourceFile = File(path);
      if (!sourceFile.existsSync()) {
        if (_loadGeneration == generation) {
          _loadFailed = true;
        }
        return;
      }

      // Direct zero-copy fast path for 16-bit PCM WAV files.
      final ext = p.extension(path).toLowerCase();
      if (ext == '.wav') {
        try {
          if (_openWavSource(sourceFile, isTempFile: false)) {
            return;
          }
        } catch (error, stack) {
          CrashlyticsService.recordNonFatal(
            error,
            stack,
            reason: 'PlaybackAudioAnalyzer WAV header parse failed ($path)',
          );
          if (_loadGeneration == generation) {
            _loadFailed = true;
          }
          return;
        }
        // Non-16-bit or non-PCM WAV: if it does not even have a valid RIFF/WAVE
        // header, avoid passing garbage to the platform decoder.
        if (!_hasRiffWaveMagic(sourceFile)) {
          if (_loadGeneration == generation) {
            _loadFailed = true;
          }
          return;
        }
      }

      final tempDir = await getTemporaryDirectory();
      if (_loadGeneration != generation) {
        return;
      }
      _cleanupStaleTempFilesOnce(tempDir);

      final outputPath = p.join(
        tempDir.path,
        '$_tempFilePrefix${_nextTempFileId++}_${path.hashCode.abs()}.wav',
      );
      final output = File(outputPath);
      _activeTempPaths.add(outputPath);

      var handedOffToSource = false;
      try {
        await AudioDecoder.convertToWav(
          path,
          outputPath,
          sampleRate: 11025,
          channels: 1,
          bitDepth: 16,
        );
        if (_loadGeneration != generation) {
          return;
        }
        handedOffToSource = _openWavSource(output, isTempFile: true);
        if (!handedOffToSource && _loadGeneration == generation) {
          _loadFailed = true;
        }
      } catch (error, stack) {
        CrashlyticsService.recordNonFatal(
          error,
          stack,
          reason: 'PlaybackAudioAnalyzer convertToWav failed ($path)',
        );
        if (_loadGeneration == generation) {
          _loadFailed = true;
        }
        // If the exception explicitly states there is no audio track the file is
        // definitively unreadable (not a transient decode error). Notify the
        // caller so it can persist the corrupted state in the database.
        if (error.toString().contains('No audio track')) {
          onUnreadableFile?.call(path);
        }
      } finally {
        if (!handedOffToSource) {
          _deleteFileQuietly(output);
          _activeTempPaths.remove(outputPath);
        }
      }
    } finally {
      if (_loadGeneration == generation) {
        _loading = null;
      }
    }
  }

  bool _openWavSource(File file, {required bool isTempFile}) {
    RandomAccessFile? raf;
    try {
      raf = file.openSync(mode: FileMode.read);
      final header = _parsePcm16WavHeader(raf);
      if (header == null) {
        raf.closeSync();
        return false;
      }
      _pcmFile = raf;
      _tempWavFile = isTempFile ? file : null;
      _sampleRate = header.sampleRate;
      _channels = header.channels;
      _dataOffset = header.dataOffset;
      _totalFrames = header.totalFrames;
      final capacity = _windowCapacity;
      _windowSamples = Float32List(capacity);
      _rawReadBuffer = Uint8List(capacity * _channels * 2);
      _windowStartFrame = -1;
      _windowFrameCount = 0;
      return true;
    } catch (_) {
      try {
        raf?.closeSync();
      } catch (_) {}
      rethrow;
    }
  }

  /// Ensures the sliding PCM window covers `[neededStart, neededEnd)` and
  /// returns a zero-copy view of the cached frames, or `null` if reading fails.
  Float32List? _ensureWindowForRange(int neededStart, int neededEnd) {
    final pcmFile = _pcmFile;
    final windowSamples = _windowSamples;
    final rawBuffer = _rawReadBuffer;
    if (pcmFile == null ||
        windowSamples == null ||
        rawBuffer == null ||
        _totalFrames <= 0) {
      return null;
    }

    final clampedStart = neededStart.clamp(0, _totalFrames);
    final clampedEnd = neededEnd.clamp(0, _totalFrames);

    // If the requested range lies entirely past the end of decoded PCM, load
    // the tail of the file so callers still receive a valid non-empty window
    // and AudioSpectrum can naturally decay out-of-bounds samples to zero.
    final targetStart = clampedStart < clampedEnd
        ? clampedStart
        : math.max(0, _totalFrames - 1);
    final targetEnd = clampedStart < clampedEnd ? clampedEnd : _totalFrames;

    final isCached =
        _windowStartFrame >= 0 &&
        targetStart >= _windowStartFrame &&
        targetEnd <= _windowStartFrame + _windowFrameCount;
    if (isCached) {
      return Float32List.sublistView(windowSamples, 0, _windowFrameCount);
    }

    final capacity = windowSamples.length;
    final bytesPerFrame = _channels * 2;
    // Keep a small lookbehind cushion before targetStart while biasing the
    // remaining capacity ahead of the playhead for sequential cache hits.
    final lookbehind = math.min(_spectrum.fftSize, capacity ~/ 4);
    final newStart = math.max(0, targetStart - lookbehind);
    final framesToRead = math.min(capacity, _totalFrames - newStart);
    if (framesToRead <= 0) {
      return null;
    }

    try {
      final byteOffset = _dataOffset + (newStart * bytesPerFrame);
      final bytesToRead = framesToRead * bytesPerFrame;
      pcmFile.setPositionSync(byteOffset);
      final bytesRead = pcmFile.readIntoSync(rawBuffer, 0, bytesToRead);
      final framesRead = bytesRead ~/ bytesPerFrame;
      if (framesRead <= 0) {
        return null;
      }

      final bd = ByteData.sublistView(rawBuffer, 0, framesRead * bytesPerFrame);
      if (_channels == 1) {
        for (var i = 0; i < framesRead; i++) {
          windowSamples[i] = bd.getInt16(i * 2, Endian.little) / 32768.0;
        }
      } else {
        final invScale = 1.0 / (32768.0 * _channels);
        for (var i = 0; i < framesRead; i++) {
          var sum = 0;
          final frameOffset = i * bytesPerFrame;
          for (var c = 0; c < _channels; c++) {
            sum += bd.getInt16(frameOffset + c * 2, Endian.little);
          }
          windowSamples[i] = sum * invScale;
        }
      }

      _windowStartFrame = newStart;
      _windowFrameCount = framesRead;
      return Float32List.sublistView(windowSamples, 0, _windowFrameCount);
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'PlaybackAudioAnalyzer window read failed',
      );
      _closePcmSource();
      _loadFailed = true;
      return null;
    }
  }

  /// Frequency bands at [position], or dynamic spectrum if PCM is loading.
  List<double> spectrumAt(Duration position) {
    if (!isReady) {
      return _generateFallbackSpectrum(position);
    }
    final sampleIndex = math.max(
      0,
      ((position.inMicroseconds / 1e6) * _sampleRate).round(),
    );
    final halfFft = _spectrum.fftSize ~/ 2;
    final window = _ensureWindowForRange(
      sampleIndex - halfFft,
      sampleIndex + halfFft,
    );
    if (window == null || window.isEmpty) {
      return _generateFallbackSpectrum(position);
    }
    return _spectrum.bandsAt(
      mono: window,
      sampleRate: _sampleRate,
      sampleIndex: sampleIndex - _windowStartFrame,
    );
  }

  /// Time-domain peaks at [position], or dynamic waveform if PCM is loading.
  List<double> waveformAt(Duration position) {
    if (!isReady) {
      return _generateFallbackWaveform(position);
    }
    final sampleIndex = math.max(
      0,
      ((position.inMicroseconds / 1e6) * _sampleRate).round(),
    );
    final window = _ensureWindowForRange(
      sampleIndex,
      sampleIndex + _spectrum.fftSize,
    );
    if (window == null || window.isEmpty) {
      return _generateFallbackWaveform(position);
    }
    return _spectrum.waveformAt(
      mono: window,
      sampleIndex: sampleIndex - _windowStartFrame,
    );
  }

  List<double> _generateFallbackSpectrum(Duration position) {
    final ms = position.inMilliseconds;
    final count = _spectrum.bandCount;
    final bands = List<double>.filled(count, 0.0);
    final beat = (math.sin(ms * 0.012) * 0.5 + 0.5);
    final pulse = (math.cos(ms * 0.024) * 0.5 + 0.5);

    for (var i = 0; i < count; i++) {
      final freqFactor = 1.0 - (i / count) * 0.55;
      final w1 = math.sin(ms * 0.007 + i * 0.35) * 0.5 + 0.5;
      final w2 = math.cos(ms * 0.014 - i * 0.25) * 0.5 + 0.5;
      final val = (w1 * 0.45 + w2 * 0.35 + beat * 0.20) * freqFactor;
      bands[i] = (val * (0.35 + 0.65 * pulse)).clamp(0.08, 0.92);
    }
    return bands;
  }

  List<double> _generateFallbackWaveform(Duration position) {
    final ms = position.inMilliseconds;
    const points = 64;
    final wave = List<double>.filled(points, 0.0);
    final beat = (math.sin(ms * 0.01) * 0.5 + 0.5);

    for (var i = 0; i < points; i++) {
      final val =
          (math.sin(ms * 0.008 + i * 0.2) * 0.5 + 0.5) * (0.3 + 0.7 * beat);
      wave[i] = val.clamp(0.05, 0.95);
    }
    return wave;
  }

  void _closePcmSource() {
    final raf = _pcmFile;
    _pcmFile = null;
    if (raf != null) {
      try {
        raf.closeSync();
      } catch (_) {}
    }

    final tempFile = _tempWavFile;
    _tempWavFile = null;
    if (tempFile != null) {
      _deleteFileQuietly(tempFile);
      _activeTempPaths.remove(tempFile.path);
    }

    _totalFrames = 0;
    _channels = 1;
    _dataOffset = 0;
    _windowStartFrame = -1;
    _windowFrameCount = 0;
    _windowSamples = null;
    _rawReadBuffer = null;
  }

  static void _deleteFileQuietly(File file) {
    if (!file.existsSync()) {
      return;
    }
    try {
      file.deleteSync();
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'PlaybackAudioAnalyzer temp file cleanup failed',
      );
    }
  }

  static void _cleanupStaleTempFilesOnce(Directory tempDir) {
    if (_cleanedStaleTempFiles) {
      return;
    }
    _cleanedStaleTempFiles = true;
    try {
      for (final entity in tempDir.listSync()) {
        if (entity is! File) continue;
        final name = p.basename(entity.path);
        if (name.startsWith(_tempFilePrefix) &&
            name.endsWith('.wav') &&
            !_activeTempPaths.contains(entity.path)) {
          _deleteFileQuietly(entity);
        }
      }
    } catch (_) {}
  }

  /// Releases open PCM file handles, temporary WAV files, and cached buffers.
  void clear() {
    _loadGeneration++;
    _loadedPath = null;
    _loadFailed = false;
    _loading = null;
    _closePcmSource();
    _spectrum.reset();
  }
}

class _WavHeader {
  const _WavHeader({
    required this.sampleRate,
    required this.channels,
    required this.dataOffset,
    required this.totalFrames,
  });

  final int sampleRate;
  final int channels;
  final int dataOffset;
  final int totalFrames;
}

bool _hasRiffWaveMagic(File file) {
  RandomAccessFile? raf;
  try {
    raf = file.openSync(mode: FileMode.read);
    final header = Uint8List(12);
    if (raf.readIntoSync(header) < 12) {
      return false;
    }
    return String.fromCharCodes(header, 0, 4) == 'RIFF' &&
        String.fromCharCodes(header, 8, 12) == 'WAVE';
  } catch (_) {
    return false;
  } finally {
    try {
      raf?.closeSync();
    } catch (_) {}
  }
}

/// Parses a RIFF/WAVE header without loading PCM data into memory.
///
/// Returns `null` when the file is not a valid 16-bit PCM WAV or has no audio
/// frames.
_WavHeader? _parsePcm16WavHeader(RandomAccessFile raf) {
  final fileLength = raf.lengthSync();
  if (fileLength < 44) {
    return null;
  }

  final riffHeader = Uint8List(12);
  raf.setPositionSync(0);
  if (raf.readIntoSync(riffHeader) < 12) {
    return null;
  }
  if (String.fromCharCodes(riffHeader, 0, 4) != 'RIFF' ||
      String.fromCharCodes(riffHeader, 8, 12) != 'WAVE') {
    return null;
  }

  var offset = 12;
  var audioFormat = 0;
  var channels = 0;
  var sampleRate = 0;
  var bitsPerSample = 0;
  var dataOffset = -1;
  var dataSize = 0;

  final chunkHeader = Uint8List(8);
  final fmtBuffer = Uint8List(40);

  while (offset + 8 <= fileLength) {
    raf.setPositionSync(offset);
    if (raf.readIntoSync(chunkHeader) < 8) {
      break;
    }
    final chunkId = String.fromCharCodes(chunkHeader, 0, 4);
    final chunkSize = ByteData.sublistView(
      chunkHeader,
      4,
      8,
    ).getUint32(0, Endian.little);
    final chunkData = offset + 8;

    if (chunkId == 'fmt ' && chunkSize >= 16) {
      final toRead = math.min(chunkSize, fmtBuffer.length);
      if (chunkData + toRead > fileLength) {
        return null;
      }
      if (raf.readIntoSync(fmtBuffer, 0, toRead) < 16) {
        return null;
      }
      final bd = ByteData.sublistView(fmtBuffer, 0, toRead);
      audioFormat = bd.getUint16(0, Endian.little);
      channels = bd.getUint16(2, Endian.little);
      sampleRate = bd.getUint32(4, Endian.little);
      bitsPerSample = bd.getUint16(14, Endian.little);
      // WAVE_FORMAT_EXTENSIBLE stores the actual format tag in the first 2
      // bytes of the SubFormat GUID at offset 24.
      if (audioFormat == 0xFFFE && toRead >= 26) {
        audioFormat = bd.getUint16(24, Endian.little);
      }
    } else if (chunkId == 'data') {
      dataOffset = chunkData;
      dataSize = chunkSize;
      break;
    }

    final nextOffset = chunkData + chunkSize + (chunkSize.isOdd ? 1 : 0);
    if (nextOffset <= offset) {
      break;
    }
    offset = nextOffset;
  }

  if (audioFormat != 1 ||
      bitsPerSample != 16 ||
      channels < 1 ||
      sampleRate <= 0 ||
      dataOffset < 12) {
    return null;
  }

  final bytesPerFrame = channels * 2;
  final availableBytes = fileLength - dataOffset;
  if (availableBytes < bytesPerFrame) {
    return null;
  }
  final effectiveDataBytes = (dataSize > 0 && dataSize <= availableBytes)
      ? dataSize
      : availableBytes;
  final totalFrames = effectiveDataBytes ~/ bytesPerFrame;
  if (totalFrames <= 0) {
    return null;
  }

  return _WavHeader(
    sampleRate: sampleRate,
    channels: channels,
    dataOffset: dataOffset,
    totalFrames: totalFrames,
  );
}
