import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/app_typography.dart';
import 'package:multicred_agent/core/theme/theme_context.dart';
import 'package:multicred_agent/core/utils/nav_extensions.dart';
import 'package:multicred_agent/core/utils/responsive_layout.dart';
import 'package:multicred_agent/core/widgets/app_shimmer.dart';
import 'package:multicred_agent/core/widgets/empty_state_view.dart';
import 'package:multicred_agent/core/widgets/error_retry_view.dart';
import 'package:multicred_agent/core/widgets/status_badge.dart';
import 'package:multicred_agent/features/career/data/models/promotion_history_model.dart';
import 'package:multicred_agent/features/career/providers/career_provider.dart';

class PromotionHistoryScreen extends ConsumerWidget {
  const PromotionHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<PromotionHistory> historyAsync =
        ref.watch(careerHistoryProvider);

    return Scaffold(
      backgroundColor: context.scaffoldBg,
      appBar: AppBar(
        backgroundColor: context.cardBg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.safePop(RouteNames.career),
        ),
        title: Text(
          'Promotion & Rank History',
          style: AppTypography.titleLarge.copyWith(
            color: context.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: historyAsync.when(
        loading: () => const ListPageSkeleton(hasHeader: false),
        error: (Object err, _) => ErrorRetryView(
          title: 'Unable to load history',
          error: err,
          onRetry: () => ref.refresh(careerHistoryProvider),
        ),
        data: (PromotionHistory history) {
          final List<CareerHistoryItem> rankChanges = history.careerHistory;
          final List<PromotionRequestItem> requests =
              history.promotionRequests;

          if (rankChanges.isEmpty && requests.isEmpty) {
            return const EmptyStateView(
              icon: Icons.history_rounded,
              title: 'No promotion records',
              message: 'No rank transitions or promotion requests recorded.',
            );
          }

          final DateFormat dateFmt = DateFormat('dd MMM yyyy');

          return ResponsiveLayout.constrainWidth(
            context,
            child: RefreshIndicator(
              color: AppColors.primary,
              backgroundColor: context.cardBg,
              onRefresh: () async => ref.refresh(careerHistoryProvider),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: <Widget>[
                  // Pending / Active Promotion Requests
                  if (requests.isNotEmpty) ...<Widget>[
                    Text(
                      'Promotion Requests',
                      style: TextStyle(
                        color: context.textPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...requests.map(
                      (PromotionRequestItem req) => Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: context.cardBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: context.cardBorderColor),
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: Colors.black.withValues(
                                alpha: context.isDark ? 0.3 : 0.04,
                              ),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    'Requested: ${req.requestedRankName ?? "Rank"}',
                                    style: AppTypography.titleMedium.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: context.textPrimary,
                                    ),
                                  ),
                                ),
                                StatusBadge.promotion(req.status, dense: true),
                              ],
                            ),
                            if (req.remarks != null &&
                                req.remarks!.isNotEmpty) ...<Widget>[
                              const SizedBox(height: 8),
                              Text(
                                req.remarks!,
                                style: AppTypography.bodySmall.copyWith(
                                  color: context.textSecondary,
                                ),
                              ),
                            ],
                            const SizedBox(height: 10),
                            Row(
                              children: <Widget>[
                                Icon(
                                  Icons.calendar_today_rounded,
                                  size: 13,
                                  color: context.textMuted,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  req.createdAt != null
                                      ? 'Submitted: ${dateFmt.format(req.createdAt!)}'
                                      : 'Period: ${req.period}',
                                  style: AppTypography.caption.copyWith(
                                    color: context.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Career History Timeline
                  if (rankChanges.isNotEmpty) ...<Widget>[
                    Text(
                      'Rank Progression Timeline',
                      style: TextStyle(
                        color: context.textPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...rankChanges.map(
                      (CareerHistoryItem item) => Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: context.cardBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: context.cardBorderColor),
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: Colors.black.withValues(
                                alpha: context.isDark ? 0.3 : 0.04,
                              ),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          children: <Widget>[
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.primary
                                    .withValues(alpha: 0.15),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.military_tech_rounded,
                                color: AppColors.primary,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    item.rankName,
                                    style: AppTypography.titleMedium.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: context.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Level ${item.rankLevel} • ${item.type ?? "Promotion"}',
                                    style: AppTypography.caption.copyWith(
                                      color: context.textSecondary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  if (item.remarks != null &&
                                      item.remarks!.isNotEmpty) ...<Widget>[
                                    const SizedBox(height: 4),
                                    Text(
                                      item.remarks!,
                                      style: AppTypography.caption.copyWith(
                                        color: context.textMuted,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            if (item.changedAt != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: context.isDark
                                      ? const Color(0xFF16221C)
                                      : const Color(0xFFF3F4F6),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  dateFmt.format(item.changedAt!),
                                  style: AppTypography.caption.copyWith(
                                    color: context.textMuted,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
