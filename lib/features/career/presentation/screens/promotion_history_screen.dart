import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/app_typography.dart';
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
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        title: Text('Promotion & Rank History', style: AppTypography.titleLarge),
      ),
      body: historyAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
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

          return RefreshIndicator(
            color: AppColors.primary,
            backgroundColor: AppColors.surface,
            onRefresh: () async => ref.refresh(careerHistoryProvider),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                // Pending / Active Promotion Requests
                if (requests.isNotEmpty) ...<Widget>[
                  const Text(
                    'Promotion Requests',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...requests.map(
                    (PromotionRequestItem req) => Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.cardBorder),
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
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              StatusBadge.promotion(req.status, dense: true),
                            ],
                          ),
                          if (req.remarks != null &&
                              req.remarks!.isNotEmpty) ...<Widget>[
                            const SizedBox(height: 6),
                            Text(
                              req.remarks!,
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                          const SizedBox(height: 8),
                          Text(
                            req.createdAt != null
                                ? 'Submitted on: ${dateFmt.format(req.createdAt!)}'
                                : 'Period: ${req.period}',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],

                // Career History Timeline
                if (rankChanges.isNotEmpty) ...<Widget>[
                  const Text(
                    'Rank Progression Timeline',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...rankChanges.map(
                    (CareerHistoryItem item) => Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Row(
                        children: <Widget>[
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.primary
                                  .withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.military_tech_rounded,
                              color: AppColors.primary,
                              size: 22,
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
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  'Level ${item.rankLevel} • ${item.type ?? "Promotion"}',
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                if (item.remarks != null &&
                                    item.remarks!.isNotEmpty)
                                  Text(
                                    item.remarks!,
                                    style: AppTypography.caption.copyWith(
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          if (item.changedAt != null)
                            Text(
                              dateFmt.format(item.changedAt!),
                              style: AppTypography.caption.copyWith(
                                color: AppColors.textMuted,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
