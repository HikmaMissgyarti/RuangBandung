import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Ilustrasi matahari senja dan pegunungan Bandung, tanpa file gambar.
class BandungScene extends CustomPainter {
  const BandungScene();
  @override
  void paint(Canvas c, Size s) {
    final w = s.width, h = s.height;
    c.drawRect(Offset.zero & s, Paint()..color = hijau);
    c.drawCircle(Offset(w * .76, h * .32), h * .17, Paint()..color = pasir);
    c.drawPath(
        Path()
          ..moveTo(0, h * .66)
          ..lineTo(w * .28, h * .36)
          ..lineTo(w * .40, h * .42)
          ..lineTo(w * .52, h * .37)
          ..lineTo(w, h * .76)
          ..lineTo(w, h)
          ..lineTo(0, h),
        Paint()..color = const Color(0xFF2F6B58));
    c.drawPath(
        Path()
          ..moveTo(0, h * .84)
          ..quadraticBezierTo(w * .3, h * .60, w * .6, h * .80)
          ..quadraticBezierTo(w * .85, h * .94, w, h * .70)
          ..lineTo(w, h)
          ..lineTo(0, h),
        Paint()..color = const Color(0xFF143A30));
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
