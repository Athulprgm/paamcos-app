import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:multicred_agent/core/localization/app_localizations.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/utils/responsive_layout.dart';
import 'package:multicred_agent/core/widgets/pristine_brand_widgets.dart';
import 'package:multicred_agent/features/auth/data/models/agent_user_model.dart';
import 'package:multicred_agent/features/auth/providers/auth_notifier.dart';

/// 5-tab persistent floating bottom navigation shell styled according to design tokens.
class AgentScaffoldWithNavBar extends ConsumerWidget {
  const AgentScaffoldWithNavBar({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  List<AgentNavItem> _buildNavItems(BuildContext context) => <AgentNavItem>[
        AgentNavItem(
          label: context.l10n.home,
          icon: Icons.grid_view_rounded,
          activeIcon: Icons.grid_view_rounded,
        ),
        AgentNavItem(
          label: context.l10n.leads,
          icon: Icons.bar_chart_rounded,
          activeIcon: Icons.bar_chart_rounded,
        ),
        AgentNavItem(
          label: context.l10n.team,
          icon: Icons.people_outline_rounded,
          activeIcon: Icons.people_rounded,
        ),
        AgentNavItem(
          label: context.l10n.commissions,
          icon: Icons.credit_card_outlined,
          activeIcon: Icons.credit_card_rounded,
        ),
        AgentNavItem(
          label: context.l10n.career,
          icon: Icons.wine_bar_outlined,
          activeIcon: Icons.wine_bar_rounded,
        ),
        AgentNavItem(
          label: context.l10n.support,
          icon: Icons.support_agent_outlined,
          activeIcon: Icons.support_agent_rounded,
        ),
      ];

  List<AgentNavItem> _buildPigmiItems(BuildContext context) => <AgentNavItem>[
        AgentNavItem(
          label: context.l10n.pigmi,
          icon: Icons.account_balance_wallet_outlined,
          activeIcon: Icons.account_balance_wallet_rounded,
        ),
        const AgentNavItem(
          label: 'Deposits',
          icon: Icons.savings_outlined,
          activeIcon: Icons.savings_rounded,
        ),
        AgentNavItem(
          label: context.l10n.collect,
          icon: Icons.qr_code_2_outlined,
          activeIcon: Icons.qr_code_2_rounded,
          isQr: true,
        ),
        AgentNavItem(
          label: context.l10n.history,
          icon: Icons.history_rounded,
          activeIcon: Icons.history_rounded,
        ),
        AgentNavItem(
          label: context.l10n.support,
          icon: Icons.support_agent_outlined,
          activeIcon: Icons.support_agent_rounded,
        ),
      ];

  int _calculatePigmiIndex(BuildContext context, int branchIndex) {
    final String location = GoRouterState.of(context).matchedLocation;
    if (location.startsWith(RouteNames.pigmiCollect)) {
      return 2;
    }
    if (location.startsWith(RouteNames.depositsCollection) ||
        location.startsWith(RouteNames.pigmiDeposits)) {
      return 1;
    }
    if (location.startsWith(RouteNames.pigmiHistory)) {
      return 3;
    }
    if (branchIndex == 5) {
      return 4;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<AgentUser?> auth = ref.watch(authNotifierProvider);
    final AgentUser? agent = auth.valueOrNull;

    if (agent == null) return const _SessionBootstrapView();

    if (agent.isPigmiOnly) {
      final int pigmiIndex = _calculatePigmiIndex(
        context,
        navigationShell.currentIndex,
      );

      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Stack(
          children: <Widget>[
            Positioned.fill(child: navigationShell),
            Positioned(
              left: 16,
              right: 16,
              bottom: 16 + MediaQuery.paddingOf(context).bottom,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: ResponsiveLayout.constrainWidth(
                  context,
                  maxWidth: 480,
                  child: PremiumFloatingNavBar(
                    currentIndex: pigmiIndex,
                    items: _buildPigmiItems(context),
                    onTap: (int i) {
                      if (i == 0) {
                        navigationShell.goBranch(0, initialLocation: true);
                      } else if (i == 1) {
                        context.push(RouteNames.depositsCollection);
                      } else if (i == 2) {
                        context.push(RouteNames.pigmiCollect);
                      } else if (i == 3) {
                        context.push(RouteNames.pigmiHistory);
                      } else if (i == 4) {
                        navigationShell.goBranch(5, initialLocation: true);
                      }
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final int index = navigationShell.currentIndex;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: <Widget>[
          Positioned.fill(
            child: navigationShell,
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 16 + MediaQuery.paddingOf(context).bottom,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: ResponsiveLayout.constrainWidth(
                context,
                maxWidth: 600,
                child: PremiumFloatingNavBar(
                  currentIndex: index,
                  items: _buildNavItems(context),
                  onTap: (int i) => navigationShell.goBranch(
                    i,
                    initialLocation: i == navigationShell.currentIndex,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Descriptor for an item in [PremiumFloatingNavBar].
class AgentNavItem {
  const AgentNavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    this.isQr = false,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool isQr;
}

/// Sculpted frosted-obsidian & aurora-lime floating navigation dock.
///
/// Supports both:
/// - Standard 5/6-tab mode with an animated glowing lime pill and ambient beacon.
/// - Pigmi collection mode with a curved center cradle and elevated orbital QR button.
class PremiumFloatingNavBar extends StatelessWidget {
  const PremiumFloatingNavBar({
    super.key,
    required this.currentIndex,
    required this.items,
    required this.onTap,
  });

  final int currentIndex;
  final List<AgentNavItem> items;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final bool isCompact = items.length >= 6;
    final int qrIndex = items.indexWhere((AgentNavItem item) => item.isQr);

    if (qrIndex != -1) {
      return _buildCenterQrBar(context, qrIndex);
    }

    return _buildStandardDock(context, isCompact: isCompact);
  }

  Widget _buildStandardDock(BuildContext context, {required bool isCompact}) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    const double barHeight = 72;
    const BorderRadius radius = BorderRadius.all(Radius.circular(36));

    return DecoratedBox(
      decoration: _outerShadowDecoration(isDark: isDark, radius: radius),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            height: barHeight,
            decoration: _dockSurfaceDecoration(isDark: isDark, radius: radius),
            child: Stack(
              children: <Widget>[
                // Subtle top specular highlight shimmer
                Positioned(
                  left: 28,
                  right: 28,
                  top: 0,
                  child: IgnorePointer(
                    child: Container(
                      height: 1.2,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: <Color>[
                            Colors.transparent,
                            AppColors.accentLime.withValues(alpha: 0.42),
                            Colors.white.withValues(alpha: 0.32),
                            AppColors.accentLime.withValues(alpha: 0.42),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                // Navigation items
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isCompact ? 8 : 12,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List<Widget>.generate(
                      items.length,
                      (int i) => _PremiumNavTab(
                        item: items[i],
                        isActive: i == currentIndex,
                        isCompact: isCompact,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          onTap(i);
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  BoxDecoration _outerShadowDecoration({
    required bool isDark,
    required BorderRadius radius,
  }) {
    return BoxDecoration(
      borderRadius: radius,
      boxShadow: <BoxShadow>[
        BoxShadow(
          color: Colors.black.withValues(alpha: isDark ? 0.52 : 0.28),
          blurRadius: 26,
          spreadRadius: -2,
          offset: const Offset(0, 12),
        ),
        BoxShadow(
          color: AppColors.accentLime.withValues(alpha: isDark ? 0.14 : 0.10),
          blurRadius: 20,
          spreadRadius: -6,
          offset: const Offset(0, 6),
        ),
      ],
    );
  }

  BoxDecoration _dockSurfaceDecoration({
    required bool isDark,
    required BorderRadius radius,
  }) {
    return BoxDecoration(
      borderRadius: radius,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? <Color>[
                const Color(0xEE0B3D1E),
                const Color(0xF5062B14),
              ]
            : <Color>[
                const Color(0xF20E6330),
                const Color(0xF70A4D24),
              ],
      ),
      border: Border.all(
        color: Colors.white.withValues(alpha: isDark ? 0.14 : 0.12),
        width: 1.0,
      ),
    );
  }

  Widget _buildCenterQrBar(BuildContext context, int qrIndex) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final AgentNavItem qrItem = items[qrIndex];
    final bool isQrActive = qrIndex == currentIndex;

    final List<Widget> leftWidgets = <Widget>[
      for (int i = 0; i < qrIndex; i++)
        _PremiumNavTab(
          item: items[i],
          isActive: i == currentIndex,
          isCompact: true,
          allowShrink: true,
          onTap: () {
            HapticFeedback.selectionClick();
            onTap(i);
          },
        ),
    ];

    final List<Widget> rightWidgets = <Widget>[
      for (int i = qrIndex + 1; i < items.length; i++)
        _PremiumNavTab(
          item: items[i],
          isActive: i == currentIndex,
          isCompact: true,
          allowShrink: true,
          onTap: () {
            HapticFeedback.selectionClick();
            onTap(i);
          },
        ),
    ];

    return SizedBox(
      height: 88,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: <Widget>[
          // Sculpted notched dock with glass blur, gradient & rim stroke
          SizedBox(
            height: 72,
            width: double.infinity,
            child: CustomPaint(
              painter: _NotchedDockShadowPainter(isDark: isDark),
              child: ClipPath(
                clipper: const _NotchedDockClipper(),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: CustomPaint(
                    foregroundPainter: _NotchedDockBorderPainter(isDark: isDark),
                    child: Container(
                      height: 72,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: isDark
                              ? <Color>[
                                  const Color(0xEE0B3D1E),
                                  const Color(0xF5062B14),
                                ]
                              : <Color>[
                                  const Color(0xF20E6330),
                                  const Color(0xF70A4D24),
                                ],
                        ),
                      ),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: leftWidgets,
                            ),
                          ),
                          const SizedBox(width: 72),
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: rightWidgets,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Elevated orbital QR Collect button nestled in the cradle
          Positioned(
            top: 0,
            child: _PremiumQrOrb(
              item: qrItem,
              isActive: isQrActive,
              onTap: () {
                HapticFeedback.mediumImpact();
                onTap(qrIndex);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _PremiumNavTab extends StatefulWidget {
  const _PremiumNavTab({
    required this.item,
    required this.isActive,
    required this.isCompact,
    required this.onTap,
    this.allowShrink = false,
  });

  final AgentNavItem item;
  final bool isActive;
  final bool isCompact;
  final VoidCallback onTap;
  final bool allowShrink;

  @override
  State<_PremiumNavTab> createState() => _PremiumNavTabState();
}

class _PremiumNavTabState extends State<_PremiumNavTab> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final bool isActive = widget.isActive;
    final bool isCompact = widget.isCompact;

    final Widget content = Semantics(
      label: widget.item.label,
      button: true,
      selected: isActive,
      child: Tooltip(
        message: widget.item.label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => setState(() => _isPressed = true),
          onTapUp: (_) => setState(() => _isPressed = false),
          onTapCancel: () => setState(() => _isPressed = false),
          onTap: widget.onTap,
          child: AnimatedScale(
            scale: _isPressed ? 0.92 : 1.0,
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOutCubic,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOutCubic,
                  height: 44,
                  constraints: BoxConstraints(
                    minWidth: isCompact ? 34 : 44,
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: isActive ? (isCompact ? 8 : 16) : 0,
                  ),
                  decoration: isActive
                      ? BoxDecoration(
                          borderRadius: BorderRadius.circular(22),
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: <Color>[
                              Color(0xFFE5C76B),
                              AppColors.accentLime,
                              Color(0xFFB48E22),
                            ],
                          ),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.45),
                            width: 0.8,
                          ),
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color:
                                  AppColors.accentLime.withValues(alpha: 0.36),
                              blurRadius: 14,
                              spreadRadius: -2,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        )
                      : BoxDecoration(
                          borderRadius: BorderRadius.circular(22),
                          color: _isPressed
                              ? Colors.white.withValues(alpha: 0.08)
                              : Colors.transparent,
                        ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      AnimatedScale(
                        scale: isActive ? 1.04 : 1.0,
                        duration: const Duration(milliseconds: 260),
                        curve: Curves.easeOutBack,
                        child: Icon(
                          isActive ? widget.item.activeIcon : widget.item.icon,
                          size: isActive
                              ? (isCompact ? 16 : 20)
                              : (isCompact ? 20 : 22),
                          color: isActive
                              ? AppColors.ink
                              : const Color(0xFF9AA8A2),
                        ),
                      ),
                      Flexible(
                        child: AnimatedSize(
                          duration: const Duration(milliseconds: 280),
                          curve: Curves.easeOutCubic,
                          child: isActive
                              ? Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    SizedBox(width: isCompact ? 4 : 5),
                                    Flexible(
                                      child: ConstrainedBox(
                                        constraints: BoxConstraints(
                                          maxWidth: isCompact ? 84 : 108,
                                        ),
                                        child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            widget.item.label,
                                            maxLines: 1,
                                            softWrap: false,
                                            style: TextStyle(
                                              fontFamily: 'Space Grotesk',
                                              fontSize: isCompact ? 12 : 13,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: -0.2,
                                              color: AppColors.ink,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              : const SizedBox.shrink(),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 3),
                // Micro glowing lime beacon under active tab
                AnimatedContainer(
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOutCubic,
                  width: isActive ? 14 : 0,
                  height: 3,
                  decoration: BoxDecoration(
                    color: AppColors.accentLime,
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: isActive
                        ? <BoxShadow>[
                            BoxShadow(
                              color:
                                  AppColors.accentLime.withValues(alpha: 0.75),
                              blurRadius: 6,
                            ),
                          ]
                        : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (widget.allowShrink || isActive) {
      return Flexible(child: content);
    }
    return content;
  }
}

class _PremiumQrOrb extends StatefulWidget {
  const _PremiumQrOrb({
    required this.item,
    required this.isActive,
    required this.onTap,
  });

  final AgentNavItem item;
  final bool isActive;
  final VoidCallback onTap;

  @override
  State<_PremiumQrOrb> createState() => _PremiumQrOrbState();
}

class _PremiumQrOrbState extends State<_PremiumQrOrb> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final bool isActive = widget.isActive;

    return Semantics(
      label: widget.item.label,
      button: true,
      selected: isActive,
      child: Tooltip(
        message: widget.item.label,
        child: GestureDetector(
          onTapDown: (_) => setState(() => _isPressed = true),
          onTapUp: (_) => setState(() => _isPressed = false),
          onTapCancel: () => setState(() => _isPressed = false),
          onTap: widget.onTap,
          child: AnimatedScale(
            scale: _isPressed ? 0.91 : (isActive ? 1.04 : 1.0),
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutBack,
            child: Container(
              width: 68,
              height: 68,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isActive
                      ? <Color>[
                          Colors.white,
                          AppColors.accentLime,
                        ]
                      : <Color>[
                          AppColors.accentLime.withValues(alpha: 0.55),
                          const Color(0xFF1F261D),
                        ],
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: AppColors.accentLime
                        .withValues(alpha: isActive ? 0.55 : 0.36),
                    blurRadius: isActive ? 22 : 16,
                    spreadRadius: isActive ? 1 : -1,
                    offset: const Offset(0, 6),
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: <Color>[
                      Color(0xFFE5C76B),
                      AppColors.accentLime,
                      Color(0xFFB48E22),
                    ],
                  ),
                  border: Border.all(
                    color: AppColors.ink.withValues(alpha: 0.14),
                    width: 1,
                  ),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    // Top crescent gloss highlight
                    Positioned(
                      top: 5,
                      child: Container(
                        width: 28,
                        height: 8,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: <Color>[
                              Colors.white.withValues(alpha: 0.45),
                              Colors.white.withValues(alpha: 0.0),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Icon(
                      isActive ? widget.item.activeIcon : widget.item.icon,
                      size: 32,
                      color: AppColors.ink,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Path _buildNotchedDockPath(Size size) {
  final double w = size.width;
  final double h = size.height;
  final double r = h / 2;
  final double centerX = w / 2;
  const double notchHalfWidth = 46;
  const double notchDepth = 22;

  return Path()
    ..moveTo(r, 0)
    ..lineTo(centerX - notchHalfWidth, 0)
    ..cubicTo(
      centerX - notchHalfWidth + 16,
      0,
      centerX - 28,
      notchDepth,
      centerX,
      notchDepth,
    )
    ..cubicTo(
      centerX + 28,
      notchDepth,
      centerX + notchHalfWidth - 16,
      0,
      centerX + notchHalfWidth,
      0,
    )
    ..lineTo(w - r, 0)
    ..arcToPoint(Offset(w - r, h), radius: Radius.circular(r))
    ..lineTo(r, h)
    ..arcToPoint(Offset(r, 0), radius: Radius.circular(r))
    ..close();
}

class _NotchedDockClipper extends CustomClipper<Path> {
  const _NotchedDockClipper();

  @override
  Path getClip(Size size) => _buildNotchedDockPath(size);

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _NotchedDockShadowPainter extends CustomPainter {
  const _NotchedDockShadowPainter({required this.isDark});

  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final Path path = _buildNotchedDockPath(size);
    canvas.drawShadow(
      path,
      Colors.black.withValues(alpha: isDark ? 0.58 : 0.34),
      16,
      true,
    );
  }

  @override
  bool shouldRepaint(covariant _NotchedDockShadowPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}

class _NotchedDockBorderPainter extends CustomPainter {
  const _NotchedDockBorderPainter({required this.isDark});

  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final Path path = _buildNotchedDockPath(size);
    final Paint strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[
          Colors.white.withValues(alpha: isDark ? 0.22 : 0.18),
          AppColors.accentLime.withValues(alpha: 0.16),
          Colors.white.withValues(alpha: 0.06),
        ],
      ).createShader(Offset.zero & size);
    canvas.drawPath(path, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _NotchedDockBorderPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}

class _SessionBootstrapView extends StatelessWidget {
  const _SessionBootstrapView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F3EC),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            const Spacer(),

            // Concentric Circles + Emblem + Loader
            Center(
              child: SizedBox(
                width: 300,
                height: 300,
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    // Concentric background rings
                    CustomPaint(
                      size: const Size(300, 300),
                      painter: _ConcentricRingsPainter(),
                    ),

                    // Loader Arc
                    const SizedBox(
                      width: 172,
                      height: 172,
                      child: CircularProgressIndicator(
                        strokeWidth: 3.8,
                        color: Color(0xFF0D1912),
                        backgroundColor: Colors.transparent,
                      ),
                    ),

                    // Lime Green Ring Container
                    Container(
                      width: 148,
                      height: 148,
                      decoration: const BoxDecoration(
                        color: AppColors.accentLime, // Lime green
                        shape: BoxShape.circle,
                      ),
                      padding: const EdgeInsets.all(7),
                      child: Container(
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: PristineEmblemLogo(size: 92),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Loading Text
            Text(
              context.l10n.loading,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0D1912),
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              context.l10n.justAMoment,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF6B7280),
              ),
            ),

            const Spacer(),

            // Footer
            const Padding(
              padding: EdgeInsets.only(bottom: 24),
              child: Column(
                children: <Widget>[
                  Text(
                    'Pristine Agro & Allied MSCS',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF4B5563),
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'MSCS/CR/1725/2026',
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConcentricRingsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final Paint ringPaint = Paint()
      ..color = const Color(0xFFE5E0C9).withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final List<double> radii = <double>[75.0, 95.0, 115.0, 130.0];
    for (final double r in radii) {
      canvas.drawCircle(center, r, ringPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
