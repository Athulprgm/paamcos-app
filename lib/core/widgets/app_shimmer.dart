import 'package:flutter/material.dart';
import 'package:multicred_agent/core/theme/theme_context.dart';

/// Lightweight, modern shimmer skeleton widget system designed specifically
/// for Pristine Agro without bulky third-party dependencies.
class AppShimmer extends StatefulWidget {
  const AppShimmer({super.key, required this.child});

  final Widget child;

  @override
  State<AppShimmer> createState() => _AppShimmerState();
}

class _AppShimmerState extends State<AppShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = context.isDark;
    final Color baseColor =
        isDark ? const Color(0xFF16221C) : const Color(0xFFE2E8F0);
    final Color highlightColor =
        isDark ? const Color(0xFF24362D) : const Color(0xFFF1F5F9);

    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (Rect bounds) {
            final double value = _controller.value;
            return LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: <Color>[
                baseColor,
                highlightColor,
                baseColor,
              ],
              stops: const <double>[0.0, 0.5, 1.0],
              transform: _SlidingGradientTransform(slidePercent: value),
            ).createShader(bounds);
          },
          child: widget.child,
        );
      },
    );
  }
}

class _SlidingGradientTransform extends GradientTransform {
  const _SlidingGradientTransform({required this.slidePercent});

  final double slidePercent;

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(
      (bounds.width * 2 * slidePercent) - bounds.width,
      0.0,
      0.0,
    );
  }
}

/// Shimmer block representing a loading placeholder.
class AppSkeleton extends StatelessWidget {
  const AppSkeleton({
    super.key,
    this.width,
    this.height,
    this.radius = 8.0,
    this.shape = BoxShape.rectangle,
  });

  final double? width;
  final double? height;
  final double radius;
  final BoxShape shape;

  @override
  Widget build(BuildContext context) {
    final bool isDark = context.isDark;
    final Color color =
        isDark ? const Color(0xFF1A2922) : const Color(0xFFE2E8F0);

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        shape: shape,
        borderRadius:
            shape == BoxShape.rectangle ? BorderRadius.circular(radius) : null,
      ),
    );
  }
}

/// Full screen skeleton for the Agent Dashboard.
class DashboardSkeleton extends StatelessWidget {
  const DashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        physics: const NeverScrollableScrollPhysics(),
        children: <Widget>[
          // Agent Welcome Card Skeleton
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: context.cardBg,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
              children: <Widget>[
                AppSkeleton(width: 56, height: 56, shape: BoxShape.circle),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      AppSkeleton(width: 140, height: 16),
                      SizedBox(height: 8),
                      AppSkeleton(width: 100, height: 12),
                      SizedBox(height: 6),
                      AppSkeleton(width: 80, height: 10),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Quick Action Bar
          const Row(
            children: <Widget>[
              Expanded(child: AppSkeleton(height: 48, radius: 12)),
              SizedBox(width: 10),
              Expanded(child: AppSkeleton(height: 48, radius: 12)),
            ],
          ),
          const SizedBox(height: 16),

          // Career Progress Banner Skeleton
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: context.cardBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    AppSkeleton(width: 130, height: 14),
                    AppSkeleton(width: 70, height: 20, radius: 10),
                  ],
                ),
                SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    AppSkeleton(width: 100, height: 12),
                    AppSkeleton(width: 40, height: 12),
                  ],
                ),
                SizedBox(height: 8),
                AppSkeleton(height: 6, radius: 4),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // KPI Grid Skeleton (2x2)
          const Row(
            children: <Widget>[
              Expanded(child: AppSkeleton(height: 88, radius: 12)),
              SizedBox(width: 10),
              Expanded(child: AppSkeleton(height: 88, radius: 12)),
            ],
          ),
          const SizedBox(height: 10),
          const Row(
            children: <Widget>[
              Expanded(child: AppSkeleton(height: 88, radius: 12)),
              SizedBox(width: 10),
              Expanded(child: AppSkeleton(height: 88, radius: 12)),
            ],
          ),
          const SizedBox(height: 20),

          // Section Header & List Skeleton
          const AppSkeleton(width: 120, height: 16),
          const SizedBox(height: 12),
          const AppSkeleton(height: 64, radius: 10),
          const SizedBox(height: 8),
          const AppSkeleton(height: 64, radius: 10),
        ],
      ),
    );
  }
}

/// Shimmer skeleton for list screens (Leads, Team, Commissions, Notifications).
class ListPageSkeleton extends StatelessWidget {
  const ListPageSkeleton({
    super.key,
    this.itemCount = 5,
    this.hasHeader = true,
    this.shrinkWrap = true,
  });

  final int itemCount;
  final bool hasHeader;
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        shrinkWrap: shrinkWrap,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        physics: const NeverScrollableScrollPhysics(),
        children: <Widget>[
          if (hasHeader) ...<Widget>[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: context.cardBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: <Widget>[
                  AppSkeleton(width: 48, height: 32, radius: 6),
                  AppSkeleton(width: 48, height: 32, radius: 6),
                  AppSkeleton(width: 48, height: 32, radius: 6),
                  AppSkeleton(width: 48, height: 32, radius: 6),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],
          for (int i = 0; i < itemCount; i++) ...<Widget>[
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: context.cardBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: <Widget>[
                  AppSkeleton(width: 40, height: 40, shape: BoxShape.circle),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        AppSkeleton(width: 140, height: 14),
                        SizedBox(height: 6),
                        AppSkeleton(width: 90, height: 11),
                      ],
                    ),
                  ),
                  SizedBox(width: 10),
                  AppSkeleton(width: 60, height: 22, radius: 999),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Shimmer skeleton for detailed view screens.
class DetailPageSkeleton extends StatelessWidget {
  const DetailPageSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(16),
        physics: const NeverScrollableScrollPhysics(),
        children: <Widget>[
          // Header Card Skeleton
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: context.cardBg,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              children: <Widget>[
                Row(
                  children: <Widget>[
                    AppSkeleton(width: 56, height: 56, shape: BoxShape.circle),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          AppSkeleton(width: 160, height: 16),
                          SizedBox(height: 6),
                          AppSkeleton(width: 100, height: 12),
                        ],
                      ),
                    ),
                    AppSkeleton(width: 60, height: 22, radius: 999),
                  ],
                ),
                SizedBox(height: 16),
                Row(
                  children: <Widget>[
                    Expanded(child: AppSkeleton(height: 42, radius: 10)),
                    SizedBox(width: 10),
                    Expanded(child: AppSkeleton(height: 42, radius: 10)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Detail Section Skeleton
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: context.cardBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                AppSkeleton(width: 120, height: 14),
                SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    AppSkeleton(width: 100, height: 12),
                    AppSkeleton(width: 130, height: 12),
                  ],
                ),
                SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    AppSkeleton(width: 110, height: 12),
                    AppSkeleton(width: 90, height: 12),
                  ],
                ),
                SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    AppSkeleton(width: 80, height: 12),
                    AppSkeleton(width: 120, height: 12),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
