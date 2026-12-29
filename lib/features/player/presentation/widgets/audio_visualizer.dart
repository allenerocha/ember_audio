// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:ember_audio/core/database/app_database.dart';
import 'package:ember_audio/core/presentation/previews/preview_wrapper.dart';
import 'package:ember_audio/core/services/crashlytics_service.dart';
import 'package:ember_audio/core/utils/app_path_resolver.dart';
import 'package:material_ui/material_ui.dart';

/// Renders an audio visualizer from [amplitudes] using [style].
class AudioVisualizer extends StatefulWidget {
  const AudioVisualizer({
    super.key,
    required this.style,
    required this.amplitudes,
    this.artworkPath,
  });

  final VisualizerStyle style;
  final List<double> amplitudes;
  final String? artworkPath;

  @override
  State<AudioVisualizer> createState() => _AudioVisualizerState();
}

class _AudioVisualizerState extends State<AudioVisualizer> {
  ui.Image? _artworkImage;
  int _imageLoadVersion = 0;

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  @override
  void didUpdateWidget(covariant AudioVisualizer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.artworkPath != oldWidget.artworkPath) {
      _loadImage();
    }
  }

  @override
  void dispose() {
    _imageLoadVersion++;
    _artworkImage?.dispose();
    _artworkImage = null;
    super.dispose();
  }

  void _setArtworkImage(ui.Image? next) {
    final previous = _artworkImage;
    _artworkImage = next;
    previous?.dispose();
  }

  Future<void> _loadImage() async {
    final version = ++_imageLoadVersion;
    final rawPath = widget.artworkPath;

    if (rawPath == null || rawPath.trim().isEmpty) {
      if (mounted && version == _imageLoadVersion) {
        setState(() => _setArtworkImage(null));
      } else if (!mounted) {
        _setArtworkImage(null);
      }
      return;
    }

    final trimmed = rawPath.trim();
    final isNetwork =
        trimmed.startsWith('http://') || trimmed.startsWith('https://');

    if (isNetwork) {
      try {
        final image = await _loadNetworkImage(trimmed);
        if (!mounted || version != _imageLoadVersion) {
          image.dispose();
          return;
        }
        setState(() => _setArtworkImage(image));
      } catch (error, stack) {
        CrashlyticsService.recordNonFatal(
          error,
          stack,
          reason: 'AudioVisualizer._loadImage failed for $trimmed',
        );
        if (mounted && version == _imageLoadVersion) {
          setState(() => _setArtworkImage(null));
        }
      }
      return;
    }

    final path = AppPathResolver.resolve(trimmed);
    if (path.isEmpty || !File(path).existsSync()) {
      if (mounted && version == _imageLoadVersion) {
        setState(() => _setArtworkImage(null));
      } else if (!mounted) {
        _setArtworkImage(null);
      }
      return;
    }

    try {
      final bytes = await File(path).readAsBytes();
      if (bytes.isEmpty) {
        if (mounted && version == _imageLoadVersion) {
          setState(() => _setArtworkImage(null));
        }
        return;
      }
      final codec = await ui.instantiateImageCodec(
        bytes,
        targetWidth: 512,
        targetHeight: 512,
      );
      try {
        final frame = await codec.getNextFrame();
        if (!mounted || version != _imageLoadVersion) {
          frame.image.dispose();
          return;
        }
        setState(() => _setArtworkImage(frame.image));
      } finally {
        codec.dispose();
      }
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'AudioVisualizer._loadImage failed for $path',
      );
      if (mounted && version == _imageLoadVersion) {
        setState(() => _setArtworkImage(null));
      }
    }
  }

  Future<ui.Image> _loadNetworkImage(String url) {
    final completer = Completer<ui.Image>();
    final ImageStream stream = NetworkImage(
      url,
    ).resolve(ImageConfiguration.empty);
    late final ImageStreamListener listener;
    listener = ImageStreamListener(
      (ImageInfo info, bool synchronousCall) {
        if (!completer.isCompleted) {
          completer.complete(info.image.clone());
        }
        stream.removeListener(listener);
      },
      onError: (dynamic error, StackTrace? stackTrace) {
        if (!completer.isCompleted) {
          completer.completeError(error, stackTrace ?? StackTrace.current);
        }
        stream.removeListener(listener);
      },
    );
    stream.addListener(listener);
    return completer.future;
  }

  static const List<double> _reducedMotionAmplitudes = [
    0.35,
    0.55,
    0.45,
    0.70,
    0.50,
    0.80,
    0.60,
    0.40,
    0.65,
    0.50,
    0.75,
    0.45,
    0.55,
    0.35,
    0.50,
    0.40,
  ];

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    final secondary = Theme.of(context).colorScheme.secondary;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    final samples = reduceMotion ? _reducedMotionAmplitudes : widget.amplitudes;
    List<double> normalizedAmplitudes = samples;

    if (!reduceMotion && samples.isNotEmpty) {
      final maxVal = samples.reduce(math.max);
      final minVal = samples.reduce(math.min);

      if (maxVal > 0.0) {
        final range = maxVal - minVal;
        if (range > 0.01) {
          normalizedAmplitudes = samples.map((v) {
            final norm = (v - minVal) / range;
            return 0.15 + 0.85 * norm;
          }).toList();
        } else if (maxVal > 0.1) {
          normalizedAmplitudes = samples.map((v) => v / maxVal).toList();
        }
      }
    }

    return RepaintBoundary(
      child: switch (widget.style) {
        VisualizerStyle.albumArtBars => CustomPaint(
          painter: AlbumArtBarsVisualizerPainter(
            amplitudes: normalizedAmplitudes,
            image: _artworkImage,
            color: color,
            secondaryColor: secondary,
          ),
          child: const SizedBox.expand(),
        ),
        VisualizerStyle.bars => CustomPaint(
          painter: BarsVisualizerPainter(
            amplitudes: normalizedAmplitudes,
            color: color,
            secondaryColor: secondary,
          ),
          child: const SizedBox.expand(),
        ),
        VisualizerStyle.waveform => CustomPaint(
          painter: WaveformVisualizerPainter(
            amplitudes: normalizedAmplitudes,
            color: color,
          ),
          child: const SizedBox.expand(),
        ),
        VisualizerStyle.circular => CustomPaint(
          painter: CircularVisualizerPainter(
            amplitudes: normalizedAmplitudes,
            color: color,
            secondaryColor: secondary,
          ),
          child: const SizedBox.expand(),
        ),
      },
    );
  }
}

/// Draws vertical frequency bars.
class BarsVisualizerPainter extends CustomPainter {
  BarsVisualizerPainter({
    required this.amplitudes,
    required this.color,
    required this.secondaryColor,
  }) : _paint = Paint()..style = PaintingStyle.fill;

  final List<double> amplitudes;
  final Color color;
  final Color secondaryColor;
  final Paint _paint; // Cached paint object

  @override
  void paint(Canvas canvas, Size size) {
    final samples = amplitudes.isEmpty ? const [0.08] : amplitudes;
    final barWidth = size.width / (samples.length * 1.6);
    final gap = barWidth * 0.6;

    for (var i = 0; i < samples.length; i++) {
      final value = samples[i].clamp(0.0, 1.0);
      final height = math.max(4.0, value * size.height);
      final x = i * (barWidth + gap);

      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, size.height - height, barWidth, height),
        const Radius.circular(3),
      );

      _paint.color = Color.lerp(color, secondaryColor, value) ?? color;
      canvas.drawRRect(rect, _paint);
    }
  }

  @override
  bool shouldRepaint(covariant BarsVisualizerPainter oldDelegate) =>
      oldDelegate.amplitudes != amplitudes ||
      oldDelegate.color != color ||
      oldDelegate.secondaryColor != secondaryColor;
}

/// Draws a continuous waveform line.
class WaveformVisualizerPainter extends CustomPainter {
  WaveformVisualizerPainter({required this.amplitudes, required this.color})
    : _paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

  final List<double> amplitudes;
  final Color color;
  final Paint _paint; // Cached paint object

  @override
  void paint(Canvas canvas, Size size) {
    final samples = amplitudes.isEmpty ? List.filled(32, 0.15) : amplitudes;
    final midY = size.height / 2;
    final step = size.width / math.max(samples.length - 1, 1);

    final path = Path();
    final mirror = Path();

    // Pre-calculate to avoid double iteration
    for (var i = 0; i < samples.length; i++) {
      final value = samples[i].clamp(0.0, 1.0);
      final offset = value * midY * 0.9;
      final x = i * step;

      final yTop = midY - offset;
      final yBottom = midY + offset;

      if (i == 0) {
        path.moveTo(x, yTop);
        mirror.moveTo(x, yBottom);
      } else {
        path.lineTo(x, yTop);
        mirror.lineTo(x, yBottom);
      }
    }

    _paint.color = color;
    canvas.drawPath(path, _paint);

    _paint.color = color.withValues(alpha: 0.45);
    canvas.drawPath(mirror, _paint);
  }

  @override
  bool shouldRepaint(covariant WaveformVisualizerPainter oldDelegate) =>
      oldDelegate.amplitudes != amplitudes || oldDelegate.color != color;
}

/// Draws radial bars around a circle.
class CircularVisualizerPainter extends CustomPainter {
  CircularVisualizerPainter({
    required this.amplitudes,
    required this.color,
    required this.secondaryColor,
  }) : _linePaint = Paint()
         ..strokeCap = StrokeCap.round
         ..strokeWidth = 3
         ..style = PaintingStyle.stroke,
       _circlePaint = Paint()
         ..color = color.withValues(alpha: 0.15)
         ..style = PaintingStyle.fill;

  final List<double> amplitudes;
  final Color color;
  final Color secondaryColor;
  final Paint _linePaint;
  final Paint _circlePaint;

  @override
  void paint(Canvas canvas, Size size) {
    final samples = amplitudes.isEmpty ? List.filled(48, 0.12) : amplitudes;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) * 0.28;

    canvas.drawCircle(center, radius * 0.55, _circlePaint);

    for (var i = 0; i < samples.length; i++) {
      final value = samples[i].clamp(0.0, 1.0);
      final angle = (i / samples.length) * math.pi * 2 - math.pi / 2;

      final cosAngle = math.cos(angle);
      final sinAngle = math.sin(angle);

      final inner = Offset(
        center.dx + cosAngle * radius,
        center.dy + sinAngle * radius,
      );
      final outer = Offset(
        center.dx + cosAngle * (radius + value * radius * 1.4),
        center.dy + sinAngle * (radius + value * radius * 1.4),
      );

      _linePaint.color = Color.lerp(color, secondaryColor, value) ?? color;
      canvas.drawLine(inner, outer, _linePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CircularVisualizerPainter oldDelegate) =>
      oldDelegate.amplitudes != amplitudes ||
      oldDelegate.color != color ||
      oldDelegate.secondaryColor != secondaryColor;
}

/// GPU-optimized Album Art Bars.
/// Uses an ImageShader instead of expensive Canvas clipping.
class AlbumArtBarsVisualizerPainter extends CustomPainter {
  AlbumArtBarsVisualizerPainter({
    required this.amplitudes,
    required this.image,
    required this.color,
    required this.secondaryColor,
  }) : _paint = Paint()..style = PaintingStyle.fill;

  final List<double> amplitudes;
  final ui.Image? image;
  final Color color;
  final Color secondaryColor;
  final Paint _paint;

  @override
  void paint(Canvas canvas, Size size) {
    final samples = amplitudes.isEmpty ? const [0.08] : amplitudes;
    final barWidth = size.width / (samples.length * 1.6);
    final gap = barWidth * 0.6;

    if (image != null) {
      // Calculate BoxFit.cover matrix for the GPU shader
      final imgW = image!.width.toDouble();
      final imgH = image!.height.toDouble();
      final scale = math.max(size.width / imgW, size.height / imgH);

      final dx = (size.width - imgW * scale) / 2;
      final dy = (size.height - imgH * scale) / 2;

      // Use Matrix4 from math or raw Float64List mapping
      final matrix4 = Float64List(16)
        ..[0] = scale
        ..[5] = scale
        ..[10] = 1.0
        ..[15] = 1.0
        ..[12] = dx
        ..[13] = dy;

      // Map the texture natively on the GPU during the draw call
      _paint.shader = ui.ImageShader(
        image!,
        ui.TileMode.clamp,
        ui.TileMode.clamp,
        matrix4,
      );
    } else {
      _paint.shader = null;
    }

    for (var i = 0; i < samples.length; i++) {
      final value = samples[i].clamp(0.0, 1.0);
      final height = math.max(4.0, value * size.height);
      final x = i * (barWidth + gap);

      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, size.height - height, barWidth, height),
        const Radius.circular(3),
      );

      if (image == null) {
        _paint.color = Color.lerp(color, secondaryColor, value) ?? color;
      }

      canvas.drawRRect(rect, _paint);
    }
  }

  @override
  bool shouldRepaint(covariant AlbumArtBarsVisualizerPainter oldDelegate) =>
      oldDelegate.amplitudes != amplitudes ||
      oldDelegate.image != image ||
      oldDelegate.color != color ||
      oldDelegate.secondaryColor != secondaryColor;
}

/// Preview of AudioVisualizer in Bars style.
@ComponentPreview(name: 'AudioVisualizer - Bars Style')
Widget audioVisualizerBarsPreview() {
  final sampleAmplitudes = List.generate(32, (i) => 0.2 + (i % 5) * 0.15);
  return SizedBox(
    height: 200,
    width: 300,
    child: AudioVisualizer(
      style: VisualizerStyle.bars,
      amplitudes: sampleAmplitudes,
    ),
  );
}

/// Preview of AudioVisualizer in Waveform style.
@ComponentPreview(name: 'AudioVisualizer - Waveform Style')
Widget audioVisualizerWaveformPreview() {
  final sampleAmplitudes = List.generate(32, (i) => 0.1 + (i % 7) * 0.12);
  return SizedBox(
    height: 200,
    width: 300,
    child: AudioVisualizer(
      style: VisualizerStyle.waveform,
      amplitudes: sampleAmplitudes,
    ),
  );
}
