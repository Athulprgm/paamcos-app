import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:multicred_agent/core/localization/app_localizations.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/theme_context.dart';
import 'package:multicred_agent/core/utils/nav_extensions.dart';
import 'package:multicred_agent/core/widgets/app_shimmer.dart';
import 'package:multicred_agent/core/widgets/error_retry_view.dart';
import 'package:multicred_agent/features/career/data/models/promotion_history_model.dart';
import 'package:multicred_agent/features/career/data/models/promotion_progress_model.dart';
import 'package:multicred_agent/features/career/providers/career_provider.dart';

class PromotionHistoryScreen extends ConsumerWidget {
  const PromotionHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<PromotionProgressModel> progressAsync =
        ref.watch(promotionProgressProvider);
    final AsyncValue<PromotionHistory> historyAsync =
        ref.watch(careerHistoryProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: context.textPrimary),
          onPressed: () => context.safePop(RouteNames.career),
        ),
        title: Text(
          context.bi('Promotion history', 'പ്രൊമോഷൻ ചരിത്രം'),
          style: TextStyle(
            fontFamily: 'Space Grotesk',
            color: context.textPrimary,
            fontWeight: FontWeight.w700,
            fontSize: 17,
          ),
        ),
      ),
      body: historyAsync.when(
        loading: () => const DetailPageSkeleton(),
        error: (Object err, _) => ErrorRetryView(
          title: context.bi('Unable to load history', 'ചരിത്രം ലോഡ് ചെയ്യാനായില്ല'),
          error: err,
          onRetry: () {
            ref.invalidate(careerHistoryProvider);
            ref.invalidate(promotionProgressProvider);
          },
        ),
        data: (PromotionHistory history) {
          final PromotionProgressModel? progress = progressAsync.valueOrNull;
          final String currentRole = progress?.currentRank?.name ?? '—';
          final String nextRole = progress?.nextRank?.name ??
              context.bi('Max Rank', 'ഉയർന്ന പദവി');
          final double progressPct =
              (progress?.progressPercentage ?? 0.0).clamp(0.0, 100.0);

          return RefreshIndicator(
            color: AppColors.ink,
            backgroundColor: AppColors.accentLime,
            onRefresh: () async {
              ref.invalidate(careerHistoryProvider);
              ref.invalidate(promotionProgressProvider);
              await ref.read(promotionProgressProvider.future);
            },
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.ink,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Row(
                    children: <Widget>[
                      SizedBox(
                        width: 82,
                        height: 82,
                        child: CustomPaint(
                          painter: _HistoryRingPainter(
                            progress: progressPct / 100.0,
                          ),
                          child: Center(
                            child: Text(
                              '${progressPct.round()}%',
                              style: const TextStyle(
                                fontFamily: 'Space Grotesk',
                                fontSize: 19,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            const Text(
                              'CURRENT ROLE',
                              style: TextStyle(
                                fontFamily: 'Space Grotesk',
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.border,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              currentRole,
                              style: const TextStyle(
                                fontFamily: 'Space Grotesk',
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                height: 1.15,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Next: $nextRole',
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 13,
                                color: AppColors.border,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  context.bi('Your journey', 'നിങ്ങളുടെ യാത്ര'),
                  style: TextStyle(
                    fontFamily: 'Space Grotesk',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                if (history.careerHistory.isEmpty)
                  const _NoPromotionsDashedCard()
                else
                  for (final CareerHistoryItem item
                      in history.careerHistory) ...<Widget>[
                    _HistoryEntryCard(
                      title: item.rankName,
                      subtitle: item.type ?? 'PROMOTION',
                      date: item.changedAt != null
                          ? DateFormat('dd MMM yyyy').format(item.changedAt!)
                          : item.period,
                      remarks: item.remarks,
                    ),
                    const SizedBox(height: 10),
                  ],
                if (history.promotionRequests.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 16),
                  Text(
                    context.bi('Promotion requests', 'പ്രൊമോഷൻ അപേക്ഷകൾ'),
                    style: TextStyle(
                      fontFamily: 'Space Grotesk',
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: context.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  for (final PromotionRequestItem req
                      in history.promotionRequests) ...<Widget>[
                    _HistoryEntryCard(
                      title: req.requestedRankName ?? 'Next Rank',
                      subtitle: req.status.label,
                      date: req.createdAt != null
                          ? DateFormat('dd MMM yyyy').format(req.createdAt!)
                          : req.period,
                      remarks: req.reviewRemarks ?? req.remarks,
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton(
                    onPressed: () => context.safePop(RouteNames.career),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: context.cardBg,
                      foregroundColor: context.textPrimary,
                      side: BorderSide(
                        color: context.isDark
                            ? AppColors.accentLime
                            : AppColors.ink,
                        width: 1.5,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: Text(
                      context.bi('Back to Promotion Progress', 'തിരികെ പോകുക'),
                      style: TextStyle(
                        fontFamily: 'Space Grotesk',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: context.isDark
                            ? AppColors.accentLime
                            : AppColors.ink,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _HistoryEntryCard extends StatelessWidget {
  const _HistoryEntryCard({
    required this.title,
    required this.subtitle,
    required this.date,
    this.remarks,
  });

  final String title;
  final String subtitle;
  final String date;
  final String? remarks;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.cardBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'Space Grotesk',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.accentLime,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  subtitle,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            date,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              color: context.textSecondary,
            ),
          ),
          if (remarks != null && remarks!.isNotEmpty) ...<Widget>[
            const SizedBox(height: 6),
            Text(
              remarks!,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                color: context.textPrimary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _HistoryRingPainter extends CustomPainter {
  const _HistoryRingPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = size.width / 2 - 4;

    final Paint trackPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8.0;

    final Paint progressPaint = Paint()
      ..color = AppColors.accentLime
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 8.0;

    canvas.drawCircle(center, radius, trackPaint);

    final double sweepAngle = 2 * 3.1415926535 * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -3.1415926535 / 2,
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _HistoryRingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _NoPromotionsDashedCard extends StatelessWidget {
  const _NoPromotionsDashedCard();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedCardPainter(
        color: context.cardBorderColor,
        radius: 22,
      ),
      child: Container(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: <Widget>[
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.ink.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.adjust_rounded,
                color: context.textSecondary,
                size: 24,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    context.bi('No promotions yet', 'ഇതുവരെ പ്രൊമോഷൻ ഇല്ല'),
                    style: TextStyle(
                      fontFamily: 'Space Grotesk',
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: context.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    context.bi(
                      'Each promotion you earn will be added to this timeline.',
                      'നിങ്ങൾ നേടുന്ന ഓരോ പ്രൊമോഷനും ഇവിടെ കാണിക്കും.',
                    ),
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      color: context.textSecondary,
                      height: 1.3,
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

class _DashedCardPainter extends CustomPainter {
  const _DashedCardPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final RRect rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Radius.circular(radius),
    );

    final Path path = Path()..addRRect(rrect);
    const double dashWidth = 5;
    const double dashSpace = 4;
    double distance = 0.0;

    for (final PathMetric metric in path.computeMetrics()) {
      while (distance < metric.length) {
        final double len = (distance + dashWidth < metric.length)
            ? dashWidth
            : metric.length - distance;
        canvas.drawPath(metric.extractPath(distance, distance + len), paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
