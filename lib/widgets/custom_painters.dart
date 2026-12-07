import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';

/// Ticket painter with left and right semi-circle notches and dashed border
class TicketDashedBorderPainter extends CustomPainter {
  final Color borderColor;
  final Color fillColor;

  TicketDashedBorderPainter({
    this.borderColor = const Color(0xFFFF9800),
    this.fillColor = const Color(0xFFFFF7EE),
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double radius = 16.0;
    final double notchRadius = 14.0;
    final double notchCenterY = size.height / 2;

    // Create path for ticket background shape with side notches
    final Path path = Path();
    path.moveTo(radius, 0);

    // Top border
    path.lineTo(size.width - radius, 0);
    path.quadraticBezierTo(size.width, 0, size.width, radius);

    // Right border with notch
    path.lineTo(size.width, notchCenterY - notchRadius);
    path.arcToPoint(
      Offset(size.width, notchCenterY + notchRadius),
      radius: Radius.circular(notchRadius),
      clockwise: false,
    );
    path.lineTo(size.width, size.height - radius);
    path.quadraticBezierTo(
        size.width, size.height, size.width - radius, size.height);

    // Bottom border
    path.lineTo(radius, size.height);
    path.quadraticBezierTo(0, size.height, 0, size.height - radius);

    // Left border with notch
    path.lineTo(0, notchCenterY + notchRadius);
    path.arcToPoint(
      Offset(0, notchCenterY - notchRadius),
      radius: Radius.circular(notchRadius),
      clockwise: false,
    );
    path.lineTo(0, radius);
    path.quadraticBezierTo(0, 0, radius, 0);

    path.close();

    // Fill path
    final Paint fillPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    // Draw dashed border
    final Paint borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final PathMetrics metrics = path.computeMetrics();
    for (PathMetric metric in metrics) {
      double distance = 0.0;
      final double dashWidth = 6.0;
      final double dashSpace = 4.0;

      while (distance < metric.length) {
        final double end = (distance + dashWidth < metric.length)
            ? distance + dashWidth
            : metric.length;
        canvas.drawPath(metric.extractPath(distance, end), borderPaint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Bottom decorative wave painter matching the orange and dark teal bottom curves
class BottomWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    // 1. Dark Teal / Navy Wave (Background layer)
    final Paint darkNavyPaint = Paint()
      ..color = const Color(0xFF071D2A)
      ..style = PaintingStyle.fill;

    final Path darkNavyPath = Path();
    darkNavyPath.moveTo(0, h * 0.15);
    darkNavyPath.cubicTo(
      w * 0.35,
      h * 0.7,
      w * 0.65,
      h * 0.05,
      w,
      h * 0.3,
    );
    darkNavyPath.lineTo(w, h);
    darkNavyPath.lineTo(0, h);
    darkNavyPath.close();

    canvas.drawPath(darkNavyPath, darkNavyPaint);

    // 2. Vibrant Orange Wave (Foreground accent layer sweeping at bottom right)
    final Paint orangePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          Color(0xFFFF8A00),
          Color(0xFFFF5500),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h))
      ..style = PaintingStyle.fill;

    final Path orangePath = Path();
    orangePath.moveTo(0, h);
    orangePath.cubicTo(
      w * 0.25,
      h * 0.95,
      w * 0.45,
      h * 0.88,
      w * 0.68,
      h * 0.55,
    );
    orangePath.cubicTo(
      w * 0.82,
      h * 0.32,
      w * 0.94,
      h * 0.35,
      w,
      h * 0.45,
    );
    orangePath.lineTo(w, h);
    orangePath.lineTo(0, h);
    orangePath.close();

    canvas.drawPath(orangePath, orangePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Burst rays painter behind green checkmark on confirmation screen
class ConfettiRaysPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint paintGreen = Paint()
      ..color = const Color(0xFF4CAF50)
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3.0;

    final Paint paintOrange = Paint()
      ..color = const Color(0xFFFF9800)
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3.0;

    final Offset center = Offset(size.width / 2, size.height / 2);
    final double innerRadius = size.width / 2 + 6;
    final double outerRadius = innerRadius + 10;

    const int count = 12;
    for (int i = 0; i < count; i++) {
      final double angle = (i * 30) * (3.141592653589793 / 180);
      final Offset p1 = Offset(
        center.dx + innerRadius * cos(angle),
        center.dy + innerRadius * sin(angle),
      );
      final Offset p2 = Offset(
        center.dx + outerRadius * cos(angle),
        center.dy + outerRadius * sin(angle),
      );

      canvas.drawLine(p1, p2, i % 2 == 0 ? paintGreen : paintOrange);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
