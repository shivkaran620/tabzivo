import 'package:flutter/material.dart';

class TabzivoLogoIcon extends StatelessWidget {
  final double size;
  final bool showGlow;

  const TabzivoLogoIcon({
    super.key,
    this.size = 100,
    this.showGlow = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFF09202D),
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: showGlow
            ? [
                BoxShadow(
                  color: const Color(0xFFFF6F00).withValues(alpha: 0.5),
                  blurRadius: size * 0.3,
                  spreadRadius: size * 0.05,
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.4),
                  blurRadius: size * 0.2,
                  offset: Offset(0, size * 0.1),
                ),
              ]
            : null,
      ),
      child: Center(
        child: SizedBox(
          width: size * 0.65,
          height: size * 0.65,
          child: CustomPaint(
            painter: _TabzivoLogoPainter(),
          ),
        ),
      ),
    );
  }
}

class _TabzivoLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    // 1. Top 3 radiating orange rays
    final Paint rayPaint = Paint()
      ..color = const Color(0xFFFF7A00)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.075
      ..strokeCap = StrokeCap.round;

    // Center ray (vertical)
    canvas.drawLine(
      Offset(w * 0.5, h * 0.18),
      Offset(w * 0.5, h * 0.05),
      rayPaint,
    );

    // Left ray (angled)
    canvas.drawLine(
      Offset(w * 0.38, h * 0.2),
      Offset(w * 0.28, h * 0.09),
      rayPaint,
    );

    // Right ray (angled)
    canvas.drawLine(
      Offset(w * 0.62, h * 0.2),
      Offset(w * 0.72, h * 0.09),
      rayPaint,
    );

    // 2. Orange curved Table Top shape
    final Paint orangeTopPaint = Paint()
      ..color = const Color(0xFFFF7A00)
      ..style = PaintingStyle.fill;

    final Path orangeTopPath = Path();
    orangeTopPath.moveTo(w * 0.2, h * 0.35);
    orangeTopPath.quadraticBezierTo(w * 0.5, h * 0.22, w * 0.8, h * 0.35);
    orangeTopPath.quadraticBezierTo(w * 0.85, h * 0.45, w * 0.75, h * 0.52);
    orangeTopPath.quadraticBezierTo(w * 0.5, h * 0.44, w * 0.25, h * 0.52);
    orangeTopPath.quadraticBezierTo(w * 0.15, h * 0.45, w * 0.2, h * 0.35);
    orangeTopPath.close();

    canvas.drawPath(orangeTopPath, orangeTopPaint);

    // 3. White bottom T-pedestal with curved split legs
    final Paint whitePedestalPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final Path whitePath = Path();

    // Top edge of white section (overlapping lower curve of orange top)
    whitePath.moveTo(w * 0.15, h * 0.53);
    whitePath.quadraticBezierTo(w * 0.5, h * 0.42, w * 0.85, h * 0.53);

    // Right curved arm ending down to right leg
    whitePath.quadraticBezierTo(w * 0.95, h * 0.65, w * 0.65, h * 0.7);
    whitePath.lineTo(w * 0.65, h * 0.9);
    whitePath.quadraticBezierTo(w * 0.65, h * 0.95, w * 0.58, h * 0.95);
    whitePath.lineTo(w * 0.52, h * 0.95);
    whitePath.lineTo(w * 0.52, h * 0.72);

    // Center dip between legs
    whitePath.quadraticBezierTo(w * 0.5, h * 0.66, w * 0.48, h * 0.72);

    // Left leg down
    whitePath.lineTo(w * 0.48, h * 0.95);
    whitePath.lineTo(w * 0.42, h * 0.95);
    whitePath.quadraticBezierTo(w * 0.35, h * 0.95, w * 0.35, h * 0.9);
    whitePath.lineTo(w * 0.35, h * 0.7);
    whitePath.quadraticBezierTo(w * 0.05, h * 0.65, w * 0.15, h * 0.53);

    whitePath.close();

    canvas.drawPath(whitePath, whitePedestalPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Logo Header Text Widget ("Tabzivo")
class TabzivoLogoHeader extends StatelessWidget {
  final bool isHeaderSmall;
  final String subtitle;

  const TabzivoLogoHeader({
    super.key,
    this.isHeaderSmall = false,
    this.subtitle = 'Queue & Table Management',
  });

  @override
  Widget build(BuildContext context) {
    if (isHeaderSmall) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const TabzivoLogoIcon(size: 46, showGlow: false),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              RichText(
                text: const TextSpan(
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                  children: [
                    TextSpan(
                      text: 'Tabz',
                      style: TextStyle(color: Colors.white),
                    ),
                    TextSpan(
                      text: 'ivo',
                      style: TextStyle(color: Color(0xFFFF7A00)),
                    ),
                  ],
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 10,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const TabzivoLogoIcon(size: 110, showGlow: true),
        const SizedBox(height: 20),
        RichText(
          text: TextSpan(
            style: const TextStyle(
              fontSize: 38,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.0,
            ),
            children: [
              const TextSpan(
                text: 'Tabz',
                style: TextStyle(color: Colors.white),
              ),
              WidgetSpan(
                alignment: PlaceholderAlignment.top,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      margin: const EdgeInsets.only(bottom: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF7A00),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const Text(
                      'i',
                      style: TextStyle(
                        fontSize: 38,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        height: 0.9,
                      ),
                    ),
                  ],
                ),
              ),
              const TextSpan(
                text: 'vo',
                style: TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 14,
            fontStyle: FontStyle.italic,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}
