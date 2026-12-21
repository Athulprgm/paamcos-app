import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:multicred_agent/core/localization/app_localizations.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/theme_context.dart';
import 'package:multicred_agent/core/utils/date_period_utils.dart';
import 'package:multicred_agent/core/utils/inr_formatter.dart';
import 'package:multicred_agent/core/utils/responsive_layout.dart';
import 'package:multicred_agent/core/widgets/app_shimmer.dart';
import 'package:multicred_agent/core/widgets/error_retry_view.dart';
import 'package:multicred_agent/core/widgets/inr_text.dart';
import 'package:multicred_agent/core/widgets/status_badge.dart';
import 'package:multicred_agent/features/commissions/data/models/commission_model.dart';
import 'package:multicred_agent/features/commissions/data/models/commission_overview_model.dart';
import 'package:multicred_agent/features/commissions/providers/commissions_provider.dart';

/// My Commissions screen displaying full detailed commission overview,
/// period filter, status chips, and commission transaction details.
class MyCommissionsScreen extends ConsumerWidget {
  const MyCommissionsScreen({super.key});

  void _showPeriodPickerModal(BuildContext context, WidgetRef ref) {
    final String currentPeriod = ref.read(selectedCommissionPeriodProvider);
    final List<String> periods = DatePeriodUtils.recentPeriods(count: 12);

    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    context.bi('Select Commission Period', 'കമ്മീഷൻ കാലയളവ് തിരഞ്ഞെടുക്കുക'),
                    style: const TextStyle(
                      fontFamily: 'Space Grotesk',
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: periods.length,
                    itemBuilder: (BuildContext context, int index) {
                      final String period = periods[index];
                      final bool isSelected = period == currentPeriod;
                      return ListTile(
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 24),
                        title: Text(
                          DatePeriodUtils.labelOfPeriod(period),
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isSelected
                                ? AppColors.ink
                                : AppColors.ink.withValues(alpha: 0.8),
                          ),
                        ),
                        trailing: isSelected
                            ? const Icon(Icons.check_circle,
                                color: AppColors.ink)
                            : null,
                        onTap: () {
                          ref
                              .read(selectedCommissionPeriodProvider.notifier)
                              .state = period;
                          Navigator.pop(ctx);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String selectedPeriod = ref.watch(selectedCommissionPeriodProvider);
    final CommissionStatus? currentStatus =
        ref.watch(selectedCommissionStatusProvider);
    final AsyncValue<CommissionOverview> overviewAsync =
        ref.watch(commissionOverviewProvider);
    final AsyncValue<CommissionPageResult> listAsync =
        ref.watch(commissionsListProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: ResponsiveLayout.constrainWidth(
          context,
          child: Column(
          children: <Widget>[
            // Header: Title "Commissions" & Calendar button
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    context.l10n.commissions,
                    style: TextStyle(
                      fontFamily: 'Space Grotesk',
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: context.textPrimary,
                    ),
                  ),
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: context.cardBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: context.cardBorderColor),
                    ),
                    child: IconButton(
                      icon: Icon(Icons.calendar_today_outlined,
                          size: 20, color: context.textPrimary),
                      onPressed: () => _showPeriodPickerModal(context, ref),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: RefreshIndicator(
                color: AppColors.ink,
                backgroundColor: AppColors.accentLime,
                onRefresh: () async {
                  ref.invalidate(commissionOverviewProvider);
                  ref.invalidate(commissionsListProvider);
                },
                child: ListView(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  children: <Widget>[
                    // 1. Earned Commission Lime Hero Card
                    overviewAsync.when(
                      loading: () => const AppSkeleton(height: 156, radius: 28),
                      error: (_, __) => const _EarnedCommissionHeroCard(
                        earned: 0.0,
                        pending: 0.0,
                      ),
                      data: (CommissionOverview overview) {
                        final double pendingSum = overview.pendingAmount +
                            overview.approvedAmount +
                            overview.payableAmount;
                        return _EarnedCommissionHeroCard(
                          earned: overview.totalAmount,
                          pending: pendingSum,
                        );
                      },
                    ),
                    const SizedBox(height: 12),

                    // 2. Pending Payout & Paid Out Row
                    overviewAsync.when(
                      loading: () => const Row(
                        children: <Widget>[
                          Expanded(child: AppSkeleton(height: 72, radius: 22)),
                          SizedBox(width: 12),
                          Expanded(child: AppSkeleton(height: 72, radius: 22)),
                        ],
                      ),
                      error: (_, __) => Row(
                        children: <Widget>[
                          Expanded(
                            child: _BentoStatTile(
                              label: context.bi('Pending payout', 'ലഭിക്കാനുള്ള തുക'),
                              value: '₹0.00',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _BentoStatTile(
                              label: context.bi('Paid out', 'നൽകിയത്'),
                              value: '₹0.00',
                            ),
                          ),
                        ],
                      ),
                      data: (CommissionOverview overview) {
                        final double pendingSum = overview.pendingAmount +
                            overview.approvedAmount +
                            overview.payableAmount;
                        final int pendingCount = overview.pendingCount +
                            overview.approvedCount +
                            overview.payableCount;
                        return Row(
                          children: <Widget>[
                            Expanded(
                              child: _BentoStatTile(
                                label: context.bi('Pending payout', 'ലഭിക്കാനുള്ള തുക'),
                                value: InrFormatter.format(pendingSum),
                                subtitle: '$pendingCount ${context.bi('entries', 'എൻട്രികൾ')}',
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _BentoStatTile(
                                label: context.bi('Paid out', 'നൽകിയത്'),
                                value: InrFormatter.format(overview.paidAmount),
                                subtitle: '${overview.paidCount} ${context.bi('payouts', 'പേഔട്ടുകൾ')}',
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 20),

                    // 3. Transactions Header Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          context.bi('Transactions', 'ഇടപാടുകൾ'),
                          style: const TextStyle(
                            fontFamily: 'Space Grotesk',
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                        Text(
                          DatePeriodUtils.labelOfPeriod(selectedPeriod),
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // 4. Status Filter Chips (All, Pending, Approved, Payable, Paid, Rejected)
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: <Widget>[
                          _FilterChip(
                            label: context.tr('all'),
                            isSelected: currentStatus == null,
                            onTap: () {
                              ref
                                  .read(
                                      selectedCommissionStatusProvider.notifier)
                                  .state = null;
                            },
                          ),
                          const SizedBox(width: 8),
                          _FilterChip(
                            label: context.tr('pending'),
                            isSelected:
                                currentStatus == CommissionStatus.pending,
                            onTap: () {
                              ref
                                  .read(
                                      selectedCommissionStatusProvider.notifier)
                                  .state = CommissionStatus.pending;
                            },
                          ),
                          const SizedBox(width: 8),
                          _FilterChip(
                            label: context.tr('approved'),
                            isSelected:
                                currentStatus == CommissionStatus.approved,
                            onTap: () {
                              ref
                                  .read(
                                      selectedCommissionStatusProvider.notifier)
                                  .state = CommissionStatus.approved;
                            },
                          ),
                          const SizedBox(width: 8),
                          _FilterChip(
                            label: context.tr('payable'),
                            isSelected:
                                currentStatus == CommissionStatus.payable,
                            onTap: () {
                              ref
                                  .read(
                                      selectedCommissionStatusProvider.notifier)
                                  .state = CommissionStatus.payable;
                            },
                          ),
                          const SizedBox(width: 8),
                          _FilterChip(
                            label: context.tr('paid'),
                            isSelected: currentStatus == CommissionStatus.paid,
                            onTap: () {
                              ref
                                  .read(
                                      selectedCommissionStatusProvider.notifier)
                                  .state = CommissionStatus.paid;
                            },
                          ),
                          const SizedBox(width: 8),
                          _FilterChip(
                            label: context.tr('rejected'),
                            isSelected:
                                currentStatus == CommissionStatus.rejected,
                            onTap: () {
                              ref
                                  .read(
                                      selectedCommissionStatusProvider.notifier)
                                  .state = CommissionStatus.rejected;
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 5. Transaction items
                    listAsync.when(
                      loading: () => const ListPageSkeleton(hasHeader: false),
                      error: (Object err, _) => ErrorRetryView(
                        title: 'Unable to load commissions',
                        error: err,
                        onRetry: () => ref.refresh(commissionsListProvider),
                      ),
                      data: (CommissionPageResult data) {
                        final List<CommissionModel> items = data.commissions;

                        if (items.isEmpty) {
                          return const _NoPayoutsDashedCard();
                        }

                        return Column(
                          children: items
                              .map((CommissionModel c) =>
                                  _TransactionCard(commission: c))
                              .toList(),
                        );
                      },
                    ),
                    const SizedBox(height: 100),
                  ],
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

class _EarnedCommissionHeroCard extends StatelessWidget {
  const _EarnedCommissionHeroCard({
    required this.earned,
    required this.pending,
  });

  final double earned;
  final double pending;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 156,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.accentLime,
        borderRadius: BorderRadius.circular(28),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: <Widget>[
          const Positioned.fill(
            child: CustomPaint(
              painter: _LimeCardRingsPainter(),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              const Text(
                'EARNED COMMISSION',
                style: TextStyle(
                  fontFamily: 'Space Grotesk',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                  letterSpacing: 0.5,
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: <Widget>[
                  Text(
                    InrFormatter.format(earned),
                    style: const TextStyle(
                      fontFamily: 'Space Grotesk',
                      fontSize: 38,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                      height: 1.1,
                    ),
                  ),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.ink,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  pending > 0
                      ? '+${InrFormatter.format(pending)} pending'
                      : 'All payouts settled',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LimeCardRingsPainter extends CustomPainter {
  const _LimeCardRingsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width - 20, size.height / 2);
    final Paint ringPaint = Paint()
      ..color = AppColors.ink.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    canvas.drawCircle(center, 100, ringPaint);
    canvas.drawCircle(center, 75, ringPaint);
    canvas.drawCircle(center, 50, ringPaint);
    canvas.drawCircle(center, 25, ringPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BentoStatTile extends StatelessWidget {
  const _BentoStatTile({
    required this.label,
    required this.value,
    this.subtitle,
  });

  final String label;
  final String value;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: context.cardBorderColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: context.textMuted,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Space Grotesk',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: context.textPrimary,
            ),
          ),
          if (subtitle != null) ...<Widget>[
            const SizedBox(height: 2),
            Text(
              subtitle!,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 11,
                color: AppColors.muted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.ink : AppColors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: isSelected ? AppColors.ink : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Inter',
            color: isSelected ? Colors.white : AppColors.ink,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

class _TransactionCard extends StatelessWidget {
  const _TransactionCard({required this.commission});

  final CommissionModel commission;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.push(RouteNames.commission(commission.id)),
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: <Widget>[
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEBE6D9),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.south_west_rounded,
                    color: AppColors.ink,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        commission.scheme.name,
                        style: const TextStyle(
                          fontFamily: 'Space Grotesk',
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: AppColors.ink,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${commission.customerOrLeadName} · ${DatePeriodUtils.relativeLabel(commission.createdAt)}',
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          color: AppColors.muted,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${commission.depositNumber} • Base: ${InrFormatter.formatWhole(commission.baseAmount)}',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11,
                          color: AppColors.ink.withValues(alpha: 0.6),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    InrText(
                      commission.commissionAmount,
                      style: const TextStyle(
                        fontFamily: 'Space Grotesk',
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 6),
                    StatusBadge.commission(commission.status, dense: true),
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

class _NoPayoutsDashedCard extends StatelessWidget {
  const _NoPayoutsDashedCard();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: const _DashedBorderPainter(
        color: AppColors.border,
        radius: 22,
      ),
      child: Container(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: <Widget>[
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: Color(0xFFEBE6D9),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.adjust_rounded,
                color: AppColors.muted,
                size: 24,
              ),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'No commissions found',
                    style: TextStyle(
                      fontFamily: 'Space Grotesk',
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: AppColors.ink,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'No commission records match your selected status and period filter.',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      color: AppColors.muted,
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

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color, required this.radius});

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
