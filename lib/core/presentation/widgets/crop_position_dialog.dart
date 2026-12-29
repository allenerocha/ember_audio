// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:ember_audio/core/services/crashlytics_service.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:ember_audio/core/presentation/previews/preview_wrapper.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:vector_math/vector_math_64.dart' show Vector3;

/// Target shape for cropping images.
enum CropShape {
  /// Circular cutout (1:1 aspect ratio, e.g. for profile pictures).
  circle,

  /// Square cutout (1:1 aspect ratio, e.g. for track/album artwork).
  square,

  /// Rectangular cutout (2:1 aspect ratio, e.g. for container backgrounds).
  rectangle,
}

/// Dialog that allows zooming and panning an image to crop/position it for profile pictures or container backgrounds.
class CropPositionDialog extends StatefulWidget {
  /// Creates the crop position dialog.
  const CropPositionDialog({
    super.key,
    required this.imageFile,
    this.shape = CropShape.square,
  });

  /// Image file to position.
  final File imageFile;

  /// Target shape for crop cutout.
  final CropShape shape;

  /// Shows the crop position dialog and returns the cropped image file.
  static Future<File?> show(
    BuildContext context, {
    required File imageFile,
    CropShape shape = CropShape.square,
  }) {
    return showDialog<File>(
      context: context,
      builder: (dialogContext) =>
          CropPositionDialog(imageFile: imageFile, shape: shape),
    );
  }

  @override
  State<CropPositionDialog> createState() => _CropPositionDialogState();
}

class _CropPositionDialogState extends State<CropPositionDialog> {
  final TransformationController _transformationController =
      TransformationController();
  ui.Image? _loadedImage;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  void _zoomBy(double factor, Size viewportSize) {
    final current = _transformationController.value.clone();
    final currentScale = current.getMaxScaleOnAxis();
    final targetScale = (currentScale * factor).clamp(0.1, 5.0);
    final appliedFactor = currentScale > 0 ? targetScale / currentScale : 1.0;
    if ((appliedFactor - 1.0).abs() < 0.001) return;

    final cx = viewportSize.width / 2;
    final cy = viewportSize.height / 2;
    final focalTransform = Matrix4.identity()
      ..translateByDouble(cx, cy, 0.0, 1.0)
      ..scaleByVector3(Vector3(appliedFactor, appliedFactor, 1.0))
      ..translateByDouble(-cx, -cy, 0.0, 1.0);
    _transformationController.value = focalTransform * current;
  }

  void _resetTransform() {
    _transformationController.value = Matrix4.identity();
  }

  Future<void> _loadImage() async {
    try {
      final bytes = await widget.imageFile.readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      if (mounted) {
        setState(() {
          _loadedImage = frame.image;
          _isLoading = false;
        });
      }
    } catch (error, stack) {
      CrashlyticsService.recordNonFatal(
        error,
        stack,
        reason: 'CropPositionDialog._loadImage failed',
      );
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading || _loadedImage == null) {
      final l10n = Localizations.of<AppLocalizations>(
        context,
        AppLocalizations,
      );
      return Dialog.fullscreen(
        child: Scaffold(
          backgroundColor: Colors.black,
          body: Center(
            child: CircularProgressIndicator(
              color: Colors.white,
              semanticsLabel: l10n?.loading ?? 'Loading',
            ),
          ),
        ),
      );
    }

    final image = _loadedImage!;

    Size? activeViewportSize;
    Rect? activeCropRect;
    final l10n = AppLocalizations.of(context);

    return Dialog.fullscreen(
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          title: Text(switch (widget.shape) {
            CropShape.circle => l10n.cropPositionProfilePicture,
            CropShape.square => l10n.cropPositionImage,
            CropShape.rectangle => l10n.cropPositionContainerBackground,
          }),
          actions: [
            TextButton(
              onPressed: () async {
                final viewportSize = activeViewportSize;
                final cropRect = activeCropRect;
                if (viewportSize == null || cropRect == null) {
                  Navigator.pop(context);
                  return;
                }

                try {
                  final double outputWidth = switch (widget.shape) {
                    CropShape.circle => 600,
                    CropShape.square => 800,
                    CropShape.rectangle => 1200,
                  };
                  final double outputHeight = switch (widget.shape) {
                    CropShape.circle => 600,
                    CropShape.square => 800,
                    CropShape.rectangle => 600,
                  };

                  final double scaleFit = math.min(
                    viewportSize.width / image.width,
                    viewportSize.height / image.height,
                  );
                  final double dispW = image.width * scaleFit;
                  final double dispH = image.height * scaleFit;
                  final double dispX = (viewportSize.width - dispW) / 2;
                  final double dispY = (viewportSize.height - dispH) / 2;

                  final Matrix4 userMatrix = _transformationController.value;

                  final Matrix4 canvasTransform = Matrix4.identity();
                  canvasTransform.scaleByVector3(
                    Vector3(
                      outputWidth / cropRect.width,
                      outputHeight / cropRect.height,
                      1.0,
                    ),
                  );
                  canvasTransform.translateByVector3(
                    Vector3(-cropRect.left, -cropRect.top, 0.0),
                  );
                  canvasTransform.multiply(userMatrix);
                  canvasTransform.translateByVector3(
                    Vector3(dispX, dispY, 0.0),
                  );
                  canvasTransform.scaleByVector3(
                    Vector3(scaleFit, scaleFit, 1.0),
                  );

                  final recorder = ui.PictureRecorder();
                  final canvas = Canvas(
                    recorder,
                    Rect.fromLTWH(0, 0, outputWidth, outputHeight),
                  );

                  canvas.transform(canvasTransform.storage);
                  canvas.drawImage(
                    image,
                    Offset.zero,
                    Paint()..filterQuality = ui.FilterQuality.high,
                  );

                  final picture = recorder.endRecording();
                  final croppedImage = await picture.toImage(
                    outputWidth.toInt(),
                    outputHeight.toInt(),
                  );
                  final byteData = await croppedImage.toByteData(
                    format: ui.ImageByteFormat.png,
                  );

                  final tempDir = await getTemporaryDirectory();
                  final destFile = File(
                    p.join(
                      tempDir.path,
                      'cropped_${DateTime.now().millisecondsSinceEpoch}.png',
                    ),
                  );
                  await destFile.writeAsBytes(byteData!.buffer.asUint8List());

                  if (context.mounted) {
                    Navigator.pop(context, destFile);
                  }
                } catch (error, stack) {
                  CrashlyticsService.recordNonFatal(
                    error,
                    stack,
                    reason: 'CropPositionDialog render/crop failed',
                  );
                  if (context.mounted) {
                    Navigator.pop(context);
                  }
                }
              },
              child: Text(
                l10n.apply,
                style: const TextStyle(
                  color: Colors.lightBlueAccent,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
        body: LayoutBuilder(
          builder: (context, constraints) {
            final viewportSize = Size(
              constraints.maxWidth,
              constraints.maxHeight,
            );
            final cropRect = switch (widget.shape) {
              CropShape.circle || CropShape.square => Rect.fromCenter(
                center: Offset(viewportSize.width / 2, viewportSize.height / 2),
                width: constraints.maxWidth * 0.85,
                height: constraints.maxWidth * 0.85,
              ),
              CropShape.rectangle => Rect.fromCenter(
                center: Offset(viewportSize.width / 2, viewportSize.height / 2),
                width: constraints.maxWidth * 0.9,
                height: constraints.maxWidth * 0.9 * 0.5,
              ),
            };

            activeViewportSize = viewportSize;
            activeCropRect = cropRect;

            return Stack(
              children: [
                InteractiveViewer(
                  transformationController: _transformationController,
                  boundaryMargin: const EdgeInsets.all(1000),
                  clipBehavior: Clip.none,
                  minScale: 0.1,
                  maxScale: 5.0,
                  child: SizedBox(
                    width: viewportSize.width,
                    height: viewportSize.height,
                    child: Center(
                      child: Image.file(widget.imageFile, fit: BoxFit.contain),
                    ),
                  ),
                ),
                IgnorePointer(
                  child: CustomPaint(
                    size: viewportSize,
                    painter: _CropMaskPainter(
                      cropRect: cropRect,
                      shape: widget.shape,
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 16,
                  child: SafeArea(
                    top: false,
                    child: Center(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.72),
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: l10n.zoomOut,
                              icon: const Icon(
                                Icons.zoom_out,
                                color: Colors.white,
                              ),
                              onPressed: () => _zoomBy(0.8, viewportSize),
                            ),
                            IconButton(
                              tooltip: l10n.equalizerReset,
                              icon: const Icon(
                                Icons.restart_alt,
                                color: Colors.white,
                              ),
                              onPressed: _resetTransform,
                            ),
                            IconButton(
                              tooltip: l10n.zoomIn,
                              icon: const Icon(
                                Icons.zoom_in,
                                color: Colors.white,
                              ),
                              onPressed: () => _zoomBy(1.25, viewportSize),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CropMaskPainter extends CustomPainter {
  _CropMaskPainter({required this.cropRect, required this.shape});

  final Rect cropRect;
  final CropShape shape;

  @override
  void paint(Canvas canvas, Size size) {
    final backgroundPath = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height));

    final cutoutPath = Path();
    if (shape == CropShape.circle) {
      cutoutPath.addOval(cropRect);
    } else {
      cutoutPath.addRRect(
        RRect.fromRectAndRadius(cropRect, const Radius.circular(16)),
      );
    }

    final overlayPath = Path.combine(
      PathOperation.difference,
      backgroundPath,
      cutoutPath,
    );

    final overlayPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.75)
      ..style = PaintingStyle.fill;

    canvas.drawPath(overlayPath, overlayPaint);

    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    if (shape == CropShape.circle) {
      canvas.drawOval(cropRect, borderPaint);
    } else {
      canvas.drawRRect(
        RRect.fromRectAndRadius(cropRect, const Radius.circular(16)),
        borderPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CropMaskPainter oldDelegate) {
    return oldDelegate.cropRect != cropRect || oldDelegate.shape != shape;
  }
}

/// Preview of CropPositionDialog with dummy image file.
@ComponentPreview(name: 'CropPositionDialog - Square Shape')
Widget cropPositionDialogSquarePreview() {
  return CropPositionDialog(
    imageFile: File('/dev/null'),
    shape: CropShape.square,
  );
}

/// Preview of CropPositionDialog with circle shape.
@ComponentPreview(name: 'CropPositionDialog - Circle Shape')
Widget cropPositionDialogCirclePreview() {
  return CropPositionDialog(
    imageFile: File('/dev/null'),
    shape: CropShape.circle,
  );
}
