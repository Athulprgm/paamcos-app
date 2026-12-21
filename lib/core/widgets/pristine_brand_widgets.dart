import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';

/// Pristine Agro Circular Emblem Logo.
class PristineEmblemLogo extends StatelessWidget {
  const PristineEmblemLogo({
    super.key,
    this.size = 100.0,
  });

  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/logo.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _PristineEmblemPainter(),
        ),
      ),
    );
  }
}

class _PristineEmblemPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double radius = size.width / 2;
    final Offset center = Offset(radius, radius);

    // 1. Outer Dark Green Circle
    final Paint darkGreenPaint = Paint()
      ..color = const Color(0xFF09582A)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, darkGreenPaint);

    // 2. White Inner Ring (Text Track)
    final double outerRingR = radius * 0.95;
    final double innerRingR = radius * 0.72;
    final Paint whiteRingPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, outerRingR, whiteRingPaint);

    // Re-fill inner with dark green for the inner emblem border
    canvas.drawCircle(center, innerRingR, darkGreenPaint);

    // 3. Draw Curved Text on White Ring
    const String titleText =
        'PRISTINE AGRO AND ALLIED MULTI - STATE CO - OPERATIVE SOCIETY LIMITED  *';
    _drawCurvedText(
      canvas,
      titleText,
      center,
      (outerRingR + innerRingR) / 2,
      style: TextStyle(
        fontFamily: 'sans-serif',
        fontSize: size.width * 0.052,
        fontWeight: FontWeight.w900,
        color: const Color(0xFF09582A),
        letterSpacing: 0.5,
      ),
    );

    // 4. Inner Emblem Sunburst & Leaves
    final double emblemR = innerRingR * 0.92;

    // Sunburst Background (Upper Arc)
    final Paint sunBgPaint = Paint()..color = const Color(0xFFFFA726);
    final Rect emblemRect = Rect.fromCircle(center: center, radius: emblemR);
    canvas.drawArc(emblemRect, -math.pi, math.pi, true, sunBgPaint);

    // Sun Rays
    final Paint rayPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.012;

    for (int i = 1; i < 7; i++) {
      final double angle = -math.pi + (math.pi / 7) * i;
      final Offset rayEnd = Offset(
        center.dx + emblemR * math.cos(angle),
        center.dy + emblemR * math.sin(angle),
      );
      canvas.drawLine(center, rayEnd, rayPaint);
    }

    // Yellow/Orange Sun Gradient Overlay
    final Paint sunCenterPaint = Paint()
      ..color = const Color(0xFFFB8C00)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, emblemR * 0.45, sunCenterPaint);

    // Lower Half Base (Dark Green)
    final Paint lowerBasePaint = Paint()..color = const Color(0xFF09582A);
    canvas.drawArc(emblemRect, 0, math.pi, true, lowerBasePaint);

    // Leaf Blades Graphic (Center)
    _drawLeaves(canvas, center, emblemR);

    // Outer border stroke around whole emblem
    final Paint borderStroke = Paint()
      ..color = const Color(0xFF063B1C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.03;
    canvas.drawCircle(center, radius - size.width * 0.015, borderStroke);
  }

  void _drawLeaves(Canvas canvas, Offset center, double radius) {
    // Light Green Side Leaves
    final Paint sideLeafPaint = Paint()
      ..color = const Color(0xFF9CCC65)
      ..style = PaintingStyle.fill;

    final Path leftLeaf = Path();
    leftLeaf.moveTo(center.dx, center.dy + radius * 0.2);
    leftLeaf.cubicTo(
      center.dx - radius * 0.8,
      center.dy - radius * 0.1,
      center.dx - radius * 0.7,
      center.dy + radius * 0.4,
      center.dx,
      center.dy + radius * 0.5,
    );
    canvas.drawPath(leftLeaf, sideLeafPaint);

    final Path rightLeaf = Path();
    rightLeaf.moveTo(center.dx, center.dy + radius * 0.2);
    rightLeaf.cubicTo(
      center.dx + radius * 0.8,
      center.dy - radius * 0.1,
      center.dx + radius * 0.7,
      center.dy + radius * 0.4,
      center.dx,
      center.dy + radius * 0.5,
    );
    canvas.drawPath(rightLeaf, sideLeafPaint);

    // Center Green Leaf (Darker Green)
    final Paint mainLeafPaint = Paint()
      ..color = const Color(0xFF1B5E20)
      ..style = PaintingStyle.fill;

    final Path centerLeaf = Path();
    centerLeaf.moveTo(center.dx, center.dy + radius * 0.6);
    centerLeaf.cubicTo(
      center.dx - radius * 0.35,
      center.dy - radius * 0.2,
      center.dx - radius * 0.1,
      center.dy - radius * 0.8,
      center.dx,
      center.dy - radius * 0.85,
    );
    centerLeaf.cubicTo(
      center.dx + radius * 0.1,
      center.dy - radius * 0.8,
      center.dx + radius * 0.35,
      center.dy - radius * 0.2,
      center.dx,
      center.dy + radius * 0.6,
    );
    canvas.drawPath(centerLeaf, mainLeafPaint);

    // Leaf center vein
    final Paint veinPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.04;
    canvas.drawLine(
      Offset(center.dx, center.dy + radius * 0.5),
      Offset(center.dx, center.dy - radius * 0.7),
      veinPaint,
    );
  }

  void _drawCurvedText(
    Canvas canvas,
    String text,
    Offset center,
    double radius, {
    required TextStyle style,
  }) {
    const double startAngle = -math.pi * 1.35;
    const double sweepAngle = math.pi * 1.70;
    final double anglePerChar = sweepAngle / text.length;

    for (int i = 0; i < text.length; i++) {
      final String char = text[i];
      final double charAngle = startAngle + (i * anglePerChar);

      final TextSpan span = TextSpan(text: char, style: style);
      final TextPainter tp = TextPainter(
        text: span,
        textDirection: TextDirection.ltr,
      )..layout();

      canvas.save();
      final double x = center.dx + radius * math.cos(charAngle);
      final double y = center.dy + radius * math.sin(charAngle);

      canvas.translate(x, y);
      canvas.rotate(charAngle + math.pi / 2);
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _PristineEmblemPainter oldDelegate) => false;
}

/// Official Pristine Brand Header Logo ("Pristine AGRO AND ALLIED...").
class PristineHeaderLogo extends StatelessWidget {
  const PristineHeaderLogo({
    super.key,
    this.lightTheme = false,
  });

  final bool lightTheme;

  @override
  Widget build(BuildContext context) {
    final Color primaryTextColor =
        lightTheme ? const Color(0xFF09582A) : Colors.white;
    final Color secondaryTextColor = lightTheme
        ? const Color(0xFF1B5E20)
        : Colors.white.withValues(alpha: 0.92);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        // "Pristine" with double leaves icon overlay
        Stack(
          alignment: Alignment.center,
          children: <Widget>[
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: <Widget>[
                Text(
                  'Prist',
                  style: TextStyle(
                    fontFamily: 'serif',
                    fontSize: 42,
                    fontWeight: FontWeight.w900,
                    color: primaryTextColor,
                    letterSpacing: -0.5,
                  ),
                ),
                Text(
                  'ine',
                  style: TextStyle(
                    fontFamily: 'serif',
                    fontSize: 42,
                    fontWeight: FontWeight.w900,
                    color: lightTheme
                        ? const Color(0xFF7CB342)
                        : const Color(0xFFD4AF37),
                    letterSpacing: -0.5,
                  ),
                ),
              ],
            ),
            // Top double leaf icon over "i"
            Positioned(
              top: 0,
              right: 68,
              child: Icon(
                Icons.eco_rounded,
                size: 24,
                color: lightTheme
                    ? const Color(0xFF7CB342)
                    : const Color(0xFFD4AF37),
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),

        // "AGRO AND ALLIED"
        Text(
          'AGRO AND ALLIED',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w900,
            color: secondaryTextColor,
            letterSpacing: 1.8,
          ),
        ),
        const SizedBox(height: 2),

        // "MULTISTATE COOPERATIVE SOCIETY"
        Text(
          'MULTISTATE COOPERATIVE SOCIETY',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: secondaryTextColor,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 6),

        // Centered line rules with registration number
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 36,
              height: 1.2,
              color: secondaryTextColor.withValues(alpha: 0.5),
            ),
            const SizedBox(width: 8),
            Text(
              '(MSCS/CR/1725/2026)',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: secondaryTextColor.withValues(alpha: 0.9),
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 36,
              height: 1.2,
              color: secondaryTextColor.withValues(alpha: 0.5),
            ),
          ],
        ),
      ],
    );
  }
}

/// Reusable Agent Avatar Widget that renders network image, file image, asset image
/// or falls back to stylized initials text.
class AgentAvatar extends StatelessWidget {
  const AgentAvatar({
    super.key,
    required this.imageUrl,
    required this.initials,
    this.size = 44.0,
    this.isCircle = false,
    this.borderRadius,
    this.backgroundColor = AppColors.ink,
    this.textColor = AppColors.accentLime,
    this.fontSize,
    this.border,
  });

  final String? imageUrl;
  final String initials;
  final double size;
  final bool isCircle;
  final BorderRadius? borderRadius;
  final Color backgroundColor;
  final Color textColor;
  final double? fontSize;
  final Border? border;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = borderRadius ??
        (isCircle ? BorderRadius.circular(size / 2) : BorderRadius.circular(14));

    final String? trimmedUrl = imageUrl?.trim();
    final bool hasUrl = trimmedUrl != null && trimmedUrl.isNotEmpty;

    Widget? imageWidget;

    if (hasUrl) {
      if (trimmedUrl.startsWith('http://') || trimmedUrl.startsWith('https://')) {
        imageWidget = Image.network(
          trimmedUrl,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _buildFallbackText(),
        );
      } else if (trimmedUrl.startsWith('assets/')) {
        imageWidget = Image.asset(
          trimmedUrl,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _buildFallbackText(),
        );
      } else {
        final String localPath = trimmedUrl.startsWith('file://')
            ? trimmedUrl.replaceFirst('file://', '')
            : trimmedUrl;
        final File file = File(localPath);
        if (file.existsSync()) {
          imageWidget = Image.file(
            file,
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _buildFallbackText(),
          );
        } else if (trimmedUrl.contains('/') || trimmedUrl.contains('\\')) {
          imageWidget = Image.network(
            trimmedUrl,
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _buildFallbackText(),
          );
        }
      }
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: radius,
        border: border,
      ),
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.center,
      child: imageWidget ?? _buildFallbackText(),
    );
  }

  Widget _buildFallbackText() {
    final String cleanInitials = initials.trim();
    final String text = cleanInitials.isNotEmpty
        ? (cleanInitials.length > 2
            ? cleanInitials.substring(0, 2)
            : cleanInitials)
            .toUpperCase()
        : 'A';
    final double computedFontSize = fontSize ?? (size * 0.40);

    return Center(
      child: Text(
        text,
        style: TextStyle(
          fontFamily: 'Space Grotesk',
          fontSize: computedFontSize,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }
}

