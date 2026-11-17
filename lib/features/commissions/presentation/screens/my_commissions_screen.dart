import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/app_typography.dart';
import 'package:multicred_agent/core/theme/theme_context.dart';
import 'package:multicred_agent/core/widgets/app_shimmer.dart';
import 'package:multicred_agent/core/widgets/empty_state_view.dart';
import 'package:multicred_agent/core/widgets/error_retry_view.dart';
import 'package:multicred_agent/core/widgets/inr_text.dart';
import 'package:multicred_agent/core/widgets/month_period_selector.dart';
import 'package:multicred_agent/core/widgets/status_badge.dart';
import 'package:multicred_agent/features/commissions/data/models/commission_model.dart';
import 'package:multicred_agent/features/commissions/data/models/commission_overview_model.dart';
import 'package:multicred_agent/features/commissions/providers/commissions_provider.dart';

class MyCommissionsScreen extends ConsumerWidget {
  const MyCommissionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String currentPeriod = ref.watch(selectedCommissionPeriodProvider);
    final CommissionStatus? currentStatus =
        ref.watch(selectedCommissionStatusProvider);
    final AsyncValue<CommissionOverview> overviewAsync =
        ref.watch(commissionOverviewProvider);
    final AsyncValue<CommissionPageResult> listAsync =
        ref.watch(commissionsListProvider);

    return Scaffold(
      backgroundColor: context.scaffoldBg,
      body: Column(
        children: <Widget>[
          const SizedBox(height: 10),
          // Month selector
          MonthPeriodSelector(
            period: currentPeriod,
            onChanged: (String p) {
              ref.read(selectedCommissionPeriodProvider.notifier).state = p;
            },
          ),
          const SizedBox(height: 10),

          // Overview card
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: overviewAsync.when(
              loading: () => const AppSkeleton(height: 72, radius: 14),
              error: (_, __) => const SizedBox.shrink(),
              data: (CommissionOverview overview) =>
                  _MonthlyOverviewBanner(overview: overview),
            ),
          ),
          const SizedBox(height: 10),

          // Status filter chips
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: <Widget>[
                _StatusChip(
                  label: 'All',
                  isSelected: currentStatus == null,
                  onTap: () {
                    ref.read(selectedCommissionStatusProvider.notifier).state =
                        null;
                  },
                ),
                ...CommissionStatus.values.map(
                  (CommissionStatus s) => _StatusChip(
                    label: s.label,
                    isSelected: currentStatus == s,
                    onTap: () {
                      ref.read(selectedCommissionStatusProvider.notifier).state =
                          s;
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Divider(height: 1, color: context.dividerColor),

          // Commissions list
          Expanded(
            child: listAsync.when(
              loading: () => const ListPageSkeleton(hasHeader: false),
              error: (Object err, _) => ErrorRetryView(
                title: 'Unable to load commissions',
                error: err,
                onRetry: () => ref.refresh(commissionsListProvider),
              ),
              data: (CommissionPageResult data) {
                final List<CommissionModel> items = data.commissions;

                if (items.isEmpty) {
                  return const EmptyStateView(
                    icon: Icons.currency_rupee_rounded,
                    title: 'No commission records',
                    message:
                        'No commissions found for the selected period and filter.',
                  );
                }

                return RefreshIndicator(
                  color: context.primaryColor,
                  backgroundColor: context.cardBg,
                  onRefresh: () async {
                    ref.invalidate(commissionOverviewProvider);
                    ref.invalidate(commissionsListProvider);
                  },
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (BuildContext context, int index) {
                      final CommissionModel item = items[index];
                      return _CommissionListItem(commission: item);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthlyOverviewBanner extends StatelessWidget {
  const _MonthlyOverviewBanner({required this.overview});

  final CommissionOverview overview;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: context.isDark
              ? const Color(0xFF1E2E25)
              : AppColors.cardBorderLime,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: context.isDark ? 0.2 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: <Widget>[
          _OverviewStat(
            label: 'Total Earned',
            amount: overview.paidAmount + overview.payableAmount,
            color: AppColors.success,
          ),
          Container(height: 36, width: 1, color: context.dividerColor),
          _OverviewStat(
            label: 'Pending',
            amount: overview.pendingAmount,
            color: AppColors.warning,
          ),
          Container(height: 36, width: 1, color: context.dividerColor),
          _OverviewStat(
            label: 'Total Paid',
            amount: overview.paidAmount,
            color: context.primaryColor,
          ),
        ],
      ),
    );
  }
}

class _OverviewStat extends StatelessWidget {
  const _OverviewStat({
    required this.label,
    required this.amount,
    required this.color,
  });

  final String label;
  final double amount;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        InrText(
          amount,
          style: AppTypography.titleSmall.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
          compact: true,
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: AppTypography.caption.copyWith(
            color: context.textSecondary,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6.5),
          decoration: BoxDecoration(
            color: isSelected
                ? context.primaryColor.withValues(alpha: 0.16)
                : context.cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected
                  ? context.primaryColor
                  : context.cardBorderColor,
              width: isSelected ? 1.4 : 1.0,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected
                  ? context.primaryColor
                  : context.textSecondary,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }
}

class _CommissionListItem extends StatelessWidget {
  const _CommissionListItem({required this.commission});

  final CommissionModel commission;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.cardBorderColor),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: context.isDark ? 0.2 : 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.push(RouteNames.commission(commission.id)),
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            commission.customerOrLeadName,
                            style: AppTypography.titleMedium.copyWith(
                              fontWeight: FontWeight.w600,
                              color: context.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${commission.scheme.name} • ${commission.depositNumber}',
                            style: AppTypography.caption.copyWith(
                              color: context.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    StatusBadge.commission(commission.status, dense: true),
                  ],
                ),
                const SizedBox(height: 10),
                Divider(height: 1, color: context.dividerColor),
                const SizedBox(height: 8),
                Row(
                  children: <Widget>[
                    Text(
                      'Base: ',
                      style: AppTypography.caption.copyWith(
                        color: context.textMuted,
                      ),
                    ),
                    InrText(
                      commission.baseAmount,
                      style: AppTypography.caption.copyWith(
                        color: context.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                      compact: true,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '(${commission.ratePercentage.toStringAsFixed(2)}%)',
                      style: AppTypography.caption.copyWith(
                        color: context.textMuted,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'Commission: ',
                      style: AppTypography.caption.copyWith(
                        color: context.textMuted,
                      ),
                    ),
                    InrText(
                      commission.commissionAmount,
                      style: AppTypography.titleSmall.copyWith(
                        fontWeight: FontWeight.bold,
                        color: commission.status == CommissionStatus.paid
                            ? AppColors.success
                            : context.primaryColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
