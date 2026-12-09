import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Palet warna tetap untuk layar kamera Pindai ISBN pada tema terang maupun gelap.
abstract final class ScanPalette {
  static const Color background = Color(0xFF0F0C09);
  static const Color accent = Color(0xFFE08A6D);
  static const Color text = Color(0xFFEFE6D6);
  static const Color muted = Color(0xFFB3A38D);
}

/// Overlay visual bingkai pindai barcode ISBN dengan lubang tengah, sudut siku,
/// dan garis pindai animasi.
class ScanOverlay extends StatefulWidget {
  const ScanOverlay({super.key, this.frameRect});

  final Rect? frameRect;

  /// Menghitung persegi panjang bingkai pindai terpusat untuk [areaSize].
  static Rect computeFrameRect(Size areaSize) {
    final maxWidth = math.max(120.0, areaSize.width - 48);
    final maxHeight = areaSize.height > 280
        ? math.max(80.0, areaSize.height - 220)
        : math.max(80.0, areaSize.height * 0.5);

    var frameWidth = math.min(300.0, maxWidth);
    var frameHeight = frameWidth * 0.63;
    if (frameHeight > maxHeight) {
      frameHeight = maxHeight;
      frameWidth = math.min(frameWidth, frameHeight / 0.63);
    }

    return Rect.fromCenter(
      center: areaSize.center(Offset.zero),
      width: frameWidth,
      height: frameHeight,
    );
  }

  @override
  State<ScanOverlay> createState() => _ScanOverlayState();
}

class _ScanOverlayState extends State<ScanOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations = MediaQuery.of(context).disableAnimations;
    if (disableAnimations) {
      if (_controller.isAnimating) {
        _controller.stop();
      }
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.of(context).disableAnimations;

    return IgnorePointer(
      child: Semantics(
        label: 'Bingkai pindai barcode ISBN',
        child: LayoutBuilder(
          builder: (context, constraints) {
            final frame =
                widget.frameRect ??
                ScanOverlay.computeFrameRect(constraints.biggest);

            return AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final progress = disableAnimations ? 0.5 : _controller.value;
                return CustomPaint(
                  size: constraints.biggest,
                  painter: _ScanOverlayPainter(
                    frameRect: frame,
                    lineProgress: progress,
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _ScanOverlayPainter extends CustomPainter {
  _ScanOverlayPainter({required this.frameRect, required this.lineProgress});

  final Rect frameRect;
  final double lineProgress;

  @override
  void paint(Canvas canvas, Size size) {
    final outerPath = Path()..addRect(Offset.zero & size);
    final holePath = Path()
      ..addRRect(RRect.fromRectAndRadius(frameRect, const Radius.circular(4)));
    final scrimPath = Path.combine(
      PathOperation.difference,
      outerPath,
      holePath,
    );

    canvas.drawPath(
      scrimPath,
      Paint()..color = Colors.black.withValues(alpha: 0.55),
    );

    final cornerPaint = Paint()
      ..color = ScanPalette.accent
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.square;

    const cornerLength = 34.0;
    final left = frameRect.left;
    final top = frameRect.top;
    final right = frameRect.right;
    final bottom = frameRect.bottom;

    // Kiri atas
    canvas.drawPath(
      Path()
        ..moveTo(left, top + cornerLength)
        ..lineTo(left, top)
        ..lineTo(left + cornerLength, top),
      cornerPaint,
    );
    // Kanan atas
    canvas.drawPath(
      Path()
        ..moveTo(right - cornerLength, top)
        ..lineTo(right, top)
        ..lineTo(right, top + cornerLength),
      cornerPaint,
    );
    // Kanan bawah
    canvas.drawPath(
      Path()
        ..moveTo(right, bottom - cornerLength)
        ..lineTo(right, bottom)
        ..lineTo(right - cornerLength, bottom),
      cornerPaint,
    );
    // Kiri bawah
    canvas.drawPath(
      Path()
        ..moveTo(left + cornerLength, bottom)
        ..lineTo(left, bottom)
        ..lineTo(left, bottom - cornerLength),
      cornerPaint,
    );

    final lineY =
        (top + 8) +
        ((frameRect.height - 16).clamp(0.0, frameRect.height) * lineProgress);
    final scanLinePaint = Paint()
      ..color = ScanPalette.accent
      ..strokeWidth = 2;

    canvas.drawLine(
      Offset(left + 8, lineY),
      Offset(right - 8, lineY),
      scanLinePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ScanOverlayPainter oldDelegate) {
    return oldDelegate.frameRect != frameRect ||
        oldDelegate.lineProgress != lineProgress;
  }
}
