import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/theme_context.dart';
import 'package:multicred_agent/core/utils/inr_formatter.dart';

/// Humane Premium design kit.
///
/// Shared building blocks for the warm, people-first premium look used across
/// the agent app. See `docs/HUMANE_DESIGN_GUIDE.md` for usage rules.

// ── Motion ───────────────────────────────────────────────────────────────────

/// Staggered fade + slide-up entrance. Give each section an increasing
/// [index] (cap around 8–10 for long lists).
class HumaneReveal extends StatelessWidget {
  const HumaneReveal({super.key, required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final int delay = 70 * index;
    final int total = 420 + delay;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(delay / total, 1, curve: Curves.easeOutCubic),
      builder: (BuildContext context, double t, Widget? c) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 18 * (1 - t)),
          child: c,
        ),
      ),
      child: child,
    );
  }
}

/// Tap target with a subtle press-down scale for a tactile, premium feel.
class HumanePressable extends StatefulWidget {
  const HumanePressable({super.key, required this.child, required this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  State<HumanePressable> createState() => _HumanePressableState();
}

class _HumanePressableState extends State<HumanePressable> {
  bool _down = false;

  void _set(bool v) {
    if (widget.onTap == null) return;
    setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _set(true),
      onTapCancel: () => _set(false),
      onTapUp: (_) => _set(false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? 0.96 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Animated INR count-up text.
class HumaneCountUpInr extends StatelessWidget {
  const HumaneCountUpInr({super.key, required this.value, required this.style});

  final double value;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value),
      duration: const Duration(milliseconds: 1100),
      curve: Curves.easeOutExpo,
      builder: (BuildContext context, double v, _) => Text(
        InrFormatter.formatWhole(v),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: style,
      ),
    );
  }
}

// ── Decor ────────────────────────────────────────────────────────────────────

/// Soft radial glow used sparingly for ambient depth.
class HumaneGlowBlob extends StatelessWidget {
  const HumaneGlowBlob({super.key, required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: <Color>[color, color.withValues(alpha: 0)],
          ),
        ),
      ),
    );
  }
}

/// Circular progress ring painter.
class HumaneRingPainter extends CustomPainter {
  const HumaneRingPainter({
    required this.progress,
    required this.trackColor,
    required this.color,
    this.stroke = 8,
    this.gradient,
  });

  final double progress;
  final Color trackColor;
  final Color color;
  final double stroke;
  final List<Color>? gradient;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = (Offset.zero & size).deflate(stroke / 2);
    final Paint track = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawArc(rect, 0, math.pi * 2, false, track);

    if (progress <= 0) return;
    final Paint arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    if (gradient != null) {
      arc.shader = SweepGradient(
        startAngle: 0,
        endAngle: math.pi * 2,
        colors: gradient!,
        transform: const GradientRotation(-math.pi / 2),
      ).createShader(rect);
    } else {
      arc.color = color;
    }
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * progress.clamp(0.0, 1.0),
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(covariant HumaneRingPainter old) =>
      old.progress != progress ||
      old.color != color ||
      old.trackColor != trackColor;
}

/// Animated ring with centered child.
class HumaneRing extends StatelessWidget {
  const HumaneRing({
    super.key,
    required this.progress,
    this.size = 46,
    this.stroke = 5,
    this.color,
    this.trackColor,
    this.child,
  });

  final double progress;
  final double size;
  final double stroke;
  final Color? color;
  final Color? trackColor;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: progress.clamp(0.0, 1.0)),
        duration: const Duration(milliseconds: 1000),
        curve: Curves.easeOutCubic,
        builder: (BuildContext context, double v, Widget? c) => CustomPaint(
          painter: HumaneRingPainter(
            progress: v,
            trackColor: trackColor ?? context.cardBorderColor,
            color: color ??
                (context.isDark ? AppColors.accentLime : AppColors.ink),
            stroke: stroke,
          ),
          child: Center(child: c),
        ),
        child: child,
      ),
    );
  }
}

/// Rounded-square icon chip.
class HumaneIconBadge extends StatelessWidget {
  const HumaneIconBadge({
    super.key,
    required this.icon,
    this.bg,
    this.fg,
    this.size = 38,
  });

  final IconData icon;
  final Color? bg;
  final Color? fg;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg ??
            (context.isDark
                ? AppColors.accentLime.withValues(alpha: 0.14)
                : AppColors.softLimeTint),
        borderRadius: BorderRadius.circular(size * 0.34),
      ),
      alignment: Alignment.center,
      child: Icon(
        icon,
        size: size * 0.5,
        color: fg ?? (context.isDark ? AppColors.accentLime : AppColors.ink),
      ),
    );
  }
}

// ── Typography blocks ────────────────────────────────────────────────────────

/// Section heading: lime→emerald accent bar, title, friendly subtitle,
/// optional pill action.
class HumaneSectionHeading extends StatelessWidget {
  const HumaneSectionHeading({
    super.key,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onActionTap,
    this.actionIcon = Icons.arrow_outward_rounded,
  });

  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onActionTap;
  final IconData actionIcon;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        Container(
          width: 4,
          height: subtitle != null ? 38 : 22,
          margin: const EdgeInsets.only(right: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[AppColors.accentLime, AppColors.emerald],
            ),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: TextStyle(
                  fontFamily: 'Space Grotesk',
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                  color: context.textPrimary,
                ),
              ),
              if (subtitle != null) ...<Widget>[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    color: context.textMuted,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (actionLabel != null && onActionTap != null)
          Material(
            color: context.cardBg,
            shape: StadiumBorder(
              side: BorderSide(color: context.cardBorderColor),
            ),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: onActionTap,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      actionLabel!,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: context.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(actionIcon, size: 15, color: context.textPrimary),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Large friendly page title + supportive one-liner, for top of screens.
class HumanePageIntro extends StatelessWidget {
  const HumanePageIntro({
    super.key,
    required this.title,
    this.message,
    this.icon,
  });

  final String title;
  final String? message;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          title,
          style: TextStyle(
            fontFamily: 'Space Grotesk',
            fontSize: 24,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
            height: 1.15,
            color: context.textPrimary,
          ),
        ),
        if (message != null) ...<Widget>[
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(
                    icon,
                    size: 14,
                    color: context.isDark
                        ? AppColors.accentLime
                        : AppColors.harvestGoldDark,
                  ),
                ),
                const SizedBox(width: 6),
              ],
              Expanded(
                child: Text(
                  message!,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    height: 1.4,
                    color: context.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

// ── Buttons & chips ──────────────────────────────────────────────────────────

/// 44–52px soft button. [primary] = ink (light) / lime (dark).
/// [accent] = signature lime in both modes (use for THE main action).
class HumaneSoftButton extends StatelessWidget {
  const HumaneSoftButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.primary = false,
    this.accent = false,
    this.height = 46,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool primary;
  final bool accent;
  final double height;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final Color bg = accent
        ? AppColors.accentLime
        : primary
            ? (context.isDark ? AppColors.accentLime : AppColors.ink)
            : (context.isDark
                ? Colors.white.withValues(alpha: 0.05)
                : AppColors.bg);
    final Color fg = accent
        ? AppColors.ink
        : primary
            ? (context.isDark ? AppColors.ink : Colors.white)
            : context.textPrimary;
    final bool disabled = onTap == null || loading;

    return HumanePressable(
      onTap: disabled ? null : onTap,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 150),
        opacity: onTap == null ? 0.45 : 1,
        child: Container(
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(height * 0.32),
            border: (!primary && !accent)
                ? Border.all(color: context.cardBorderColor)
                : null,
            boxShadow: accent
                ? <BoxShadow>[
                    BoxShadow(
                      color: AppColors.accentLime.withValues(alpha: 0.4),
                      blurRadius: 18,
                      spreadRadius: -8,
                      offset: const Offset(0, 10),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (loading)
                SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: fg),
                )
              else if (icon != null)
                Icon(icon, size: 18, color: fg),
              if (loading || icon != null) const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Space Grotesk',
                    fontSize: height >= 50 ? 15 : 13.5,
                    fontWeight: FontWeight.w700,
                    color: fg,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Translucent pill for use on dark ink hero surfaces.
class HumaneGlassPill extends StatelessWidget {
  const HumaneGlassPill({
    super.key,
    required this.label,
    this.icon,
    this.dotColor,
  });

  final String label;
  final IconData? icon;
  final Color? dotColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (dotColor != null) ...<Widget>[
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: dotColor!.withValues(alpha: 0.7),
                    blurRadius: 6,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
          ] else if (icon != null) ...<Widget>[
            Icon(icon, size: 13, color: Colors.white.withValues(alpha: 0.8)),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Filter chip with icon and optional count.
class HumaneFilterChip extends StatelessWidget {
  const HumaneFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.count,
  });

  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final Color activeBg = context.isDark ? AppColors.accentLime : AppColors.ink;
    final Color activeFg = context.isDark ? AppColors.ink : AppColors.accentLime;
    final Color fg = selected ? activeFg : context.textPrimary;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          decoration: BoxDecoration(
            color: selected ? activeBg : context.cardBg,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? activeBg : context.cardBorderColor,
            ),
            boxShadow: selected
                ? <BoxShadow>[
                    BoxShadow(
                      color: activeBg.withValues(alpha: 0.28),
                      blurRadius: 12,
                      spreadRadius: -4,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, size: 15, color: fg),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
              if (count != null) ...<Widget>[
                const SizedBox(width: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(
                    color: selected
                        ? activeFg.withValues(alpha: 0.18)
                        : context.cardBorderColor.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '$count',
                    style: TextStyle(
                      fontFamily: 'Space Grotesk',
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: fg,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ── Surfaces ─────────────────────────────────────────────────────────────────

/// Signature gradient midnight-ink hero with a single soft lime glow.
class HumaneHeroSurface extends StatelessWidget {
  const HumaneHeroSurface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(20, 20, 20, 18),
    this.radius = 30,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFF1C3A2A), AppColors.ink, Color(0xFF0A1510)],
          stops: <double>[0, 0.55, 1],
        ),
        border: Border.all(
          color: context.isDark
              ? AppColors.accentLime.withValues(alpha: 0.18)
              : Colors.transparent,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.ink.withValues(alpha: context.isDark ? 0.5 : 0.28),
            blurRadius: 30,
            spreadRadius: -6,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: <Widget>[
          Positioned(
            top: -70,
            right: -50,
            child: HumaneGlowBlob(
              size: 220,
              color: AppColors.accentLime.withValues(alpha: 0.18),
            ),
          ),
          Padding(padding: padding, child: child),
        ],
      ),
    );
  }
}

/// Friendly celebration / reassurance note (emoji + title + message).
class HumaneNote extends StatelessWidget {
  const HumaneNote({
    super.key,
    required this.emoji,
    required this.title,
    this.message,
    this.tone = HumaneNoteTone.success,
  });

  final String emoji;
  final String title;
  final String? message;
  final HumaneNoteTone tone;

  @override
  Widget build(BuildContext context) {
    final Color c = switch (tone) {
      HumaneNoteTone.success => AppColors.success,
      HumaneNoteTone.warning => AppColors.warning,
      HumaneNoteTone.info => AppColors.info,
      HumaneNoteTone.danger => AppColors.danger,
    };
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.withValues(alpha: context.isDark ? 0.10 : 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'Space Grotesk',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
                if (message != null) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(
                    message!,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12.5,
                      height: 1.4,
                      color: context.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

enum HumaneNoteTone { success, warning, info, danger }

// ── Humane copy helpers ──────────────────────────────────────────────────────

class HumaneCopy {
  HumaneCopy._();

  static String firstName(String? fullName, {String fallback = 'there'}) {
    final String t = (fullName ?? '').trim();
    if (t.isEmpty) return fallback;
    return t.split(RegExp(r'\s+')).first;
  }

  static String initials(String name) {
    final List<String> parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((String s) => s.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  static (String, IconData) greeting([DateTime? now]) {
    final int hour = (now ?? DateTime.now()).hour;
    if (hour < 12) return ('Good morning', Icons.wb_twilight_rounded);
    if (hour < 17) return ('Good afternoon', Icons.wb_sunny_rounded);
    return ('Good evening', Icons.nightlight_round);
  }

  static const List<String> _days = <String>[
    'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun', //
  ];
  static const List<String> _months = <String>[
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec', //
  ];

  static String shortDate([DateTime? d]) {
    final DateTime x = d ?? DateTime.now();
    return '${_days[x.weekday - 1]}, ${x.day} ${_months[x.month - 1]}';
  }

  /// "today", "yesterday", "3 days ago", or "12 Mar".
  static String relativeDay(DateTime? d) {
    if (d == null) return '';
    final DateTime now = DateTime.now();
    final DateTime a = DateTime(now.year, now.month, now.day);
    final DateTime b = DateTime(d.year, d.month, d.day);
    final int diff = a.difference(b).inDays;
    if (diff == 0) return 'today';
    if (diff == 1) return 'yesterday';
    if (diff > 1 && diff < 7) return '$diff days ago';
    return '${d.day} ${_months[d.month - 1]}';
  }

  static const List<List<Color>> avatarGradients = <List<Color>>[
    <Color>[Color(0xFF1C3A2A), Color(0xFF10201A)],
    <Color>[Color(0xFF0F766E), Color(0xFF134E4A)],
    <Color>[Color(0xFFCA8A04), Color(0xFF92400E)],
    <Color>[Color(0xFF4338CA), Color(0xFF312E81)],
    <Color>[Color(0xFFBE123C), Color(0xFF881337)],
    <Color>[Color(0xFF0369A1), Color(0xFF0C4A6E)],
  ];

  static List<Color> avatarGradientFor(String seed) =>
      avatarGradients[seed.hashCode.abs() % avatarGradients.length];
}

/// Gradient initials avatar for people (customers, leads, members).
class HumaneAvatar extends StatelessWidget {
  const HumaneAvatar({
    super.key,
    required this.name,
    this.size = 46,
    this.statusColor,
    this.statusIcon,
  });

  final String name;
  final double size;
  final Color? statusColor;
  final IconData? statusIcon;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(size * 0.33),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: HumaneCopy.avatarGradientFor(name),
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            HumaneCopy.initials(name),
            style: TextStyle(
              fontFamily: 'Space Grotesk',
              fontSize: size * 0.33,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
        if (statusColor != null)
          Positioned(
            right: -3,
            bottom: -3,
            child: Container(
              width: size * 0.35,
              height: size * 0.35,
              decoration: BoxDecoration(
                color: statusColor,
                shape: BoxShape.circle,
                border: Border.all(color: context.cardBg, width: 2.5),
              ),
              child: statusIcon != null
                  ? Icon(statusIcon, size: size * 0.2, color: Colors.white)
                  : null,
            ),
          ),
      ],
    );
  }
}
