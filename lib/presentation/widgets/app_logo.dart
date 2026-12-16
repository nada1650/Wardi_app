import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';

class AppLogo extends StatelessWidget {
  final double size;
  final bool showTagline;
  final String? customTagline;
  final Color? color;
  final bool isHorizontal;

  const AppLogo({
    super.key,
    this.size = 80,
    this.showTagline = true,
    this.customTagline,
    this.color,
    this.isHorizontal = false,
  });

  @override
  Widget build(BuildContext context) {
    final primaryColor = color ?? AppColors.brown;
    final accentColor = AppColors.primary;

    final logoIcon = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.3),
          width: 1.5,
        ),
      ),
      child: Center(
        child: CustomPaint(
          size: Size(size * 0.6, size * 0.6),
          painter: _HangerLogoPainter(
            primaryColor: primaryColor,
            accentColor: accentColor,
          ),
        ),
      ),
    );

    final titleText = Text(
      'WARDI',
      style: GoogleFonts.cormorantGaramond(
        fontSize: size * 0.42,
        fontWeight: FontWeight.w700,
        letterSpacing: 4.0,
        color: primaryColor,
      ),
    );

    final taglineText = showTagline
        ? Padding(
            padding: const EdgeInsets.only(top: 4.0),
            child: Text(
              customTagline ?? 'Wear More. Wonder Less',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: size * 0.15,
                fontWeight: FontWeight.w500,
                color: AppColors.mutedText,
                letterSpacing: 1.2,
              ),
            ),
          )
        : const SizedBox.shrink();

    if (isHorizontal) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          logoIcon,
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              titleText,
              if (showTagline) taglineText,
            ],
          ),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        logoIcon,
        SizedBox(height: size * 0.18),
        titleText,
        if (showTagline) taglineText,
      ],
    );
  }
}

class _HangerLogoPainter extends CustomPainter {
  final Color primaryColor;
  final Color accentColor;

  _HangerLogoPainter({
    required this.primaryColor,
    required this.accentColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final strokePaint = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.08
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final accentPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;

    // Hook at the top
    final hookPath = Path();
    hookPath.moveTo(w * 0.5, h * 0.42);
    hookPath.quadraticBezierTo(w * 0.5, h * 0.18, w * 0.62, h * 0.15);
    hookPath.arcToPoint(
      Offset(w * 0.5, h * 0.05),
      radius: Radius.circular(w * 0.12),
      clockwise: false,
    );
    canvas.drawPath(hookPath, strokePaint);

    // Hanger triangle body
    final hangerPath = Path();
    hangerPath.moveTo(w * 0.5, h * 0.42);
    hangerPath.lineTo(w * 0.92, h * 0.68);
    hangerPath.quadraticBezierTo(w * 0.94, h * 0.76, w * 0.88, h * 0.78);
    hangerPath.lineTo(w * 0.12, h * 0.78);
    hangerPath.quadraticBezierTo(w * 0.06, h * 0.76, w * 0.08, h * 0.68);
    hangerPath.close();
    canvas.drawPath(hangerPath, strokePaint);

    // Small luxury sparkle/diamond at center
    final sparklePath = Path();
    sparklePath.moveTo(w * 0.5, h * 0.54);
    sparklePath.lineTo(w * 0.54, h * 0.60);
    sparklePath.lineTo(w * 0.5, h * 0.66);
    sparklePath.lineTo(w * 0.46, h * 0.60);
    sparklePath.close();
    canvas.drawPath(sparklePath, accentPaint);
  }

  @override
  bool shouldRepaint(covariant _HangerLogoPainter oldDelegate) {
    return oldDelegate.primaryColor != primaryColor ||
        oldDelegate.accentColor != accentColor;
  }
}
