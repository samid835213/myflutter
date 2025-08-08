import 'package:flutter/material.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class CameraOverlayWidget extends StatelessWidget {
  final bool isDocumentDetected;
  final Rect? detectedBounds;
  final Size screenSize;

  const CameraOverlayWidget({
    super.key,
    required this.isDocumentDetected,
    this.detectedBounds,
    required this.screenSize,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: screenSize,
      painter: DocumentDetectionPainter(
        isDetected: isDocumentDetected,
        bounds: detectedBounds,
      ),
    );
  }
}

class DocumentDetectionPainter extends CustomPainter {
  final bool isDetected;
  final Rect? bounds;

  DocumentDetectionPainter({
    required this.isDetected,
    this.bounds,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = isDetected
          ? AppTheme.lightTheme.colorScheme.secondary
          : AppTheme.lightTheme.colorScheme.error
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke;

    // Draw detection rectangle
    if (bounds != null) {
      canvas.drawRect(bounds!, paint);

      // Draw corner indicators
      _drawCornerIndicators(canvas, bounds!, paint);
    } else {
      // Draw default scanning area
      final defaultRect = Rect.fromCenter(
        center: Offset(size.width / 2, size.height / 2),
        width: size.width * 0.8,
        height: size.height * 0.6,
      );

      final dashedPaint = Paint()
        ..color =
            AppTheme.lightTheme.colorScheme.onSurface.withValues(alpha: 0.5)
        ..strokeWidth = 2.0
        ..style = PaintingStyle.stroke;

      _drawDashedRect(canvas, defaultRect, dashedPaint);
    }
  }

  void _drawCornerIndicators(Canvas canvas, Rect rect, Paint paint) {
    const cornerLength = 20.0;

    // Top-left corner
    canvas.drawLine(
      Offset(rect.left, rect.top),
      Offset(rect.left + cornerLength, rect.top),
      paint,
    );
    canvas.drawLine(
      Offset(rect.left, rect.top),
      Offset(rect.left, rect.top + cornerLength),
      paint,
    );

    // Top-right corner
    canvas.drawLine(
      Offset(rect.right, rect.top),
      Offset(rect.right - cornerLength, rect.top),
      paint,
    );
    canvas.drawLine(
      Offset(rect.right, rect.top),
      Offset(rect.right, rect.top + cornerLength),
      paint,
    );

    // Bottom-left corner
    canvas.drawLine(
      Offset(rect.left, rect.bottom),
      Offset(rect.left + cornerLength, rect.bottom),
      paint,
    );
    canvas.drawLine(
      Offset(rect.left, rect.bottom),
      Offset(rect.left, rect.bottom - cornerLength),
      paint,
    );

    // Bottom-right corner
    canvas.drawLine(
      Offset(rect.right, rect.bottom),
      Offset(rect.right - cornerLength, rect.bottom),
      paint,
    );
    canvas.drawLine(
      Offset(rect.right, rect.bottom),
      Offset(rect.right, rect.bottom - cornerLength),
      paint,
    );
  }

  void _drawDashedRect(Canvas canvas, Rect rect, Paint paint) {
    const dashWidth = 10.0;
    const dashSpace = 5.0;

    // Top edge
    double startX = rect.left;
    while (startX < rect.right) {
      canvas.drawLine(
        Offset(startX, rect.top),
        Offset((startX + dashWidth).clamp(rect.left, rect.right), rect.top),
        paint,
      );
      startX += dashWidth + dashSpace;
    }

    // Bottom edge
    startX = rect.left;
    while (startX < rect.right) {
      canvas.drawLine(
        Offset(startX, rect.bottom),
        Offset((startX + dashWidth).clamp(rect.left, rect.right), rect.bottom),
        paint,
      );
      startX += dashWidth + dashSpace;
    }

    // Left edge
    double startY = rect.top;
    while (startY < rect.bottom) {
      canvas.drawLine(
        Offset(rect.left, startY),
        Offset(rect.left, (startY + dashWidth).clamp(rect.top, rect.bottom)),
        paint,
      );
      startY += dashWidth + dashSpace;
    }

    // Right edge
    startY = rect.top;
    while (startY < rect.bottom) {
      canvas.drawLine(
        Offset(rect.right, startY),
        Offset(rect.right, (startY + dashWidth).clamp(rect.top, rect.bottom)),
        paint,
      );
      startY += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return oldDelegate is DocumentDetectionPainter &&
        (oldDelegate.isDetected != isDetected || oldDelegate.bounds != bounds);
  }
}
