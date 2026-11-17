import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/app_typography.dart';
import 'package:multicred_agent/core/theme/theme_context.dart';
import 'package:multicred_agent/core/utils/nav_extensions.dart';
import 'package:multicred_agent/core/widgets/app_shimmer.dart';
import 'package:multicred_agent/core/widgets/error_retry_view.dart';
import 'package:multicred_agent/core/widgets/inr_text.dart';
import 'package:multicred_agent/core/widgets/status_badge.dart';
import 'package:multicred_agent/features/commissions/data/models/commission_model.dart';
import 'package:multicred_agent/features/commissions/providers/commissions_provider.dart';

class CommissionDetailScreen extends ConsumerWidget {
  const CommissionDetailScreen({super.key, required this.commissionId});

  final int commissionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<CommissionModel> commissionAsync =
        ref.watch(commissionDetailProvider(commissionId));

    return Scaffold(
      backgroundColor: context.scaffoldBg,
      appBar: AppBar(
        backgroundColor: context.cardBg,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.safePop(RouteNames.commissions),
        ),
        title: Text(
          'Commission Breakdown',
          style: AppTypography.titleLarge.copyWith(
            color: context.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: commissionAsync.when(
        loading: () => const DetailPageSkeleton(),
        error: (Object err, _) => ErrorRetryView(
          title: 'Unable to load commission',
          error: err,
          onRetry: () => ref.refresh(commissionDetailProvider(commissionId)),
        ),
        data: (CommissionModel commission) {
          final DateFormat dateFmt = DateFormat('dd MMM yyyy, hh:mm a');

          return RefreshIndicator(
            color: context.primaryColor,
            backgroundColor: context.cardBg,
            onRefresh: () async =>
                ref.refresh(commissionDetailProvider(commissionId)),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                // Amount Card
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: context.cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: context.isDark
                          ? const Color(0xFF1E2E25)
                          : AppColors.cardBorderLime,
                      width: 1.2,
                    ),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: Colors.black
                            .withValues(alpha: context.isDark ? 0.3 : 0.05),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: <Widget>[
                      StatusBadge.commission(commission.status),
                      const SizedBox(height: 14),
                      InrText(
                        commission.commissionAmount,
                        style: AppTypography.headline.copyWith(
                          fontWeight: FontWeight.w800,
                          fontSize: 28,
                          color: commission.status == CommissionStatus.paid
                              ? AppColors.success
                              : context.primaryColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Voucher: ${commission.commissionNumber}',
                        style: AppTypography.caption.copyWith(
                          color: context.textSecondary,
                          fontFamily: 'monospace',
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Calculation breakdown
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: context.cardBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: context.cardBorderColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Calculation Details',
                        style: TextStyle(
                          color: context.textPrimary,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 14),
                      _DetailItem(
                        label: 'Customer / Lead',
                        value: commission.customerOrLeadName,
                      ),
                      _DetailItem(
                        label: 'Deposit Account',
                        value: commission.depositNumber,
                      ),
                      _DetailItem(
                        label: 'Scheme',
                        value:
                            '${commission.scheme.name} (${commission.scheme.code})',
                      ),
                      _DetailItem(
                        label: 'Base Deposit Amount',
                        customValue: InrText(
                          commission.baseAmount,
                          style: AppTypography.bodySmall.copyWith(
                            color: context.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      _DetailItem(
                        label: 'Applicable Rate',
                        value:
                            '${commission.ratePercentage.toStringAsFixed(2)}%',
                      ),
                      _DetailItem(
                        label: 'Period',
                        value: commission.period,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Payment & lifecycle details
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: context.cardBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: context.cardBorderColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Lifecycle & Settlement',
                        style: TextStyle(
                          color: context.textPrimary,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 14),
                      _DetailItem(
                        label: 'Calculated On',
                        value: dateFmt.format(commission.createdAt.toLocal()),
                      ),
                      if (commission.approvedAt != null)
                        _DetailItem(
                          label: 'Approved On',
                          value:
                              dateFmt.format(commission.approvedAt!.toLocal()),
                        ),
                      if (commission.paymentDate != null)
                        _DetailItem(
                          label: 'Payment Date',
                          value:
                              dateFmt.format(commission.paymentDate!.toLocal()),
                        ),
                      if (commission.paymentMethod != null)
                        _DetailItem(
                          label: 'Payment Method',
                          value: commission.paymentMethod!,
                        ),
                      if (commission.paymentReference != null)
                        _DetailItem(
                          label: 'Payment Ref / UTR',
                          value: commission.paymentReference!,
                        ),
                      if (commission.rejectionReason != null)
                        _DetailItem(
                          label: 'Rejection Reason',
                          value: commission.rejectionReason!,
                          isWarning: true,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DetailItem extends StatelessWidget {
  const _DetailItem({
    required this.label,
    this.value,
    this.customValue,
    this.isWarning = false,
  });

  final String label;
  final String? value;
  final Widget? customValue;
  final bool isWarning;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: AppTypography.bodySmall.copyWith(
                color: context.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: customValue ??
                Text(
                  value ?? '',
                  style: AppTypography.bodySmall.copyWith(
                    color: isWarning ? AppColors.danger : context.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
          ),
        ],
      ),
    );
  }
}
