import 'package:flutter/material.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/theme_context.dart';

/// Subtle concentric lime rings painted in the top-right of dark hero cards,
/// matching the Home Page (`AgentDashboardScreen`) signature visual language.
class PigmiConcentricRingsPainter extends CustomPainter {
  const PigmiConcentricRingsPainter({this.color});

  final Color? color;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width - 24, 24);
    final Paint paint = Paint()
      ..color = color ?? AppColors.accentLime.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    canvas.drawCircle(center, 44, paint);
    canvas.drawCircle(center, 78, paint);
    canvas.drawCircle(center, 114, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Signature dark ink hero container (`#10201A`, radius 28) with subtle
/// concentric lime rings, matching the Home Page Agent ID hero card.
class PigmiHeroCard extends StatelessWidget {
  const PigmiHeroCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.radius = 28,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(radius),
        border: context.isDark
            ? Border.all(color: context.cardBorderColor)
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: <Widget>[
          const Positioned.fill(
            child: CustomPaint(
              painter: PigmiConcentricRingsPainter(),
            ),
          ),
          Padding(
            padding: padding,
            child: child,
          ),
        ],
      ),
    );
  }
}

/// Standard clean minimal card matching the Home Page bento cards
/// (`radius: 22`, 1px structural border, zero shadow).
class PigmiSurfaceCard extends StatelessWidget {
  const PigmiSurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.margin,
    this.radius = 22,
    this.backgroundColor,
    this.borderColor,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double radius;
  final Color? backgroundColor;
  final Color? borderColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final BorderRadius borderRadius = BorderRadius.circular(radius);
    final Widget content = Padding(padding: padding, child: child);

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: backgroundColor ?? context.cardBg,
        borderRadius: borderRadius,
        border: Border.all(
          color: borderColor ?? context.cardBorderColor,
          width: 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: onTap != null
          ? Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: borderRadius,
                onTap: onTap,
                child: content,
              ),
            )
          : content,
    );
  }
}

/// 44x44 rounded-16 surface icon button matching the Home Page header buttons.
class PigmiHeaderIconButton extends StatelessWidget {
  const PigmiHeaderIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.tooltip,
    this.iconColor,
    this.backgroundColor,
    this.borderColor,
    this.badgeBgColor,
    this.badgeTextColor,
    this.badgeCount = 0,
    this.size = 44,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;
  final Color? iconColor;
  final Color? backgroundColor;
  final Color? borderColor;
  final Color? badgeBgColor;
  final Color? badgeTextColor;
  final int badgeCount;
  final double size;

  @override
  Widget build(BuildContext context) {
    final double radius = size <= 40 ? 13 : 16;
    final Widget button = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(radius),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: backgroundColor ?? context.cardBg,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: borderColor ?? context.cardBorderColor),
        ),
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: <Widget>[
            Icon(
              icon,
              size: size <= 40 ? 18 : 20,
              color: iconColor ?? context.textPrimary,
            ),
            if (badgeCount > 0)
              Positioned(
                top: -4,
                right: -4,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: badgeBgColor ??
                        (context.isDark ? AppColors.accentLime : AppColors.ink),
                    shape: BoxShape.circle,
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 18,
                    minHeight: 18,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    badgeCount > 99 ? '99+' : '$badgeCount',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: badgeTextColor ??
                          (context.isDark ? AppColors.ink : Colors.white),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    if (tooltip != null) {
      return Tooltip(message: tooltip!, child: button);
    }
    return button;
  }
}

/// Consistent minimal AppBar back button matching the Home Page button geometry.
class PigmiAppBarBackButton extends StatelessWidget {
  const PigmiAppBarBackButton({
    super.key,
    required this.onTap,
  });

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(left: 16),
        child: PigmiHeaderIconButton(
          icon: Icons.arrow_back_ios_new_rounded,
          onTap: onTap,
          tooltip: 'Back',
        ),
      ),
    );
  }
}

/// Section header with Space Grotesk title and optional count or trailing action.
class PigmiSectionHeader extends StatelessWidget {
  const PigmiSectionHeader({
    super.key,
    required this.title,
    this.count,
    this.actionLabel,
    this.onActionTap,
  });

  final String title;
  final String? count;
  final String? actionLabel;
  final VoidCallback? onActionTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Row(
          children: <Widget>[
            Text(
              title,
              style: TextStyle(
                fontFamily: 'Space Grotesk',
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: context.textPrimary,
              ),
            ),
            if (count != null) ...<Widget>[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: context.cardBg,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: context.cardBorderColor),
                ),
                child: Text(
                  count!,
                  style: TextStyle(
                    fontFamily: 'Space Grotesk',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: context.textSecondary,
                  ),
                ),
              ),
            ],
          ],
        ),
        if (actionLabel != null && onActionTap != null)
          InkWell(
            onTap: onActionTap,
            borderRadius: BorderRadius.circular(999),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    actionLabel!,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: context.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 15,
                    color: context.textPrimary,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Pill filter chip matching the Pristine Agro ink/lime + surface palette.
class PigmiFilterPill extends StatelessWidget {
  const PigmiFilterPill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color bg = selected
        ? (context.isDark ? AppColors.accentLime : AppColors.ink)
        : context.cardBg;
    final Color border = selected
        ? (context.isDark ? AppColors.accentLime : AppColors.ink)
        : context.cardBorderColor;
    final Color fg = selected
        ? (context.isDark ? AppColors.ink : AppColors.accentLime)
        : context.textPrimary;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: fg,
          ),
        ),
      ),
    );
  }
}

/// Soft semantic status pill (`radius: 999`).
class PigmiStatusPill extends StatelessWidget {
  const PigmiStatusPill({
    super.key,
    required this.label,
    required this.color,
    this.icon,
    this.solid = false,
    this.textColor,
  });

  final String label;
  final Color color;
  final IconData? icon;
  final bool solid;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    final Color bg = solid ? color : color.withValues(alpha: 0.14);
    final Color fg = textColor ?? (solid ? AppColors.ink : color);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Clean key-value detail row for ledgers, receipts, and collection details.
class PigmiDetailRow extends StatelessWidget {
  const PigmiDetailRow({
    super.key,
    required this.label,
    required this.value,
    this.valueColor,
    this.isMono = false,
    this.showDivider = true,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final bool isMono;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: context.textMuted,
                ),
              ),
              const SizedBox(width: 16),
              Flexible(
                child: Text(
                  value,
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontFamily: isMono ? 'Space Grotesk' : 'Inter',
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: valueColor ?? context.textPrimary,
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            thickness: 1,
            color: context.cardBorderColor.withValues(alpha: 0.65),
          ),
      ],
    );
  }
}

/// Inline error banner with clean semantic danger tint.
class PigmiErrorBanner extends StatelessWidget {
  const PigmiErrorBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.danger.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.danger.withValues(alpha: 0.40),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Icon(
            Icons.error_outline_rounded,
            color: AppColors.danger,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontFamily: 'Inter',
                color: AppColors.danger,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Clean search field matching Pristine Agro surface + border tokens.
class PigmiSearchBar extends StatelessWidget {
  const PigmiSearchBar({
    super.key,
    required this.controller,
    required this.hintText,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.cardBorderColor),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: <Widget>[
          Icon(
            Icons.search_rounded,
            size: 20,
            color: context.textMuted,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13.5,
                color: context.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13.5,
                  color: context.textMuted,
                ),
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          if (controller.text.isNotEmpty)
            GestureDetector(
              onTap: onClear,
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: context.textMuted,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
