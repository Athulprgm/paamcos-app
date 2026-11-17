import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/app_typography.dart';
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
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        title: Text('Commission Breakdown',
            style: AppTypography.titleLarge),
      ),
      body: commissionAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (Object err, _) => ErrorRetryView(
          title: 'Unable to load commission',
          error: err,
          onRetry: () => ref.refresh(commissionDetailProvider(commissionId)),
        ),
        data: (CommissionModel commission) {
          final DateFormat dateFmt = DateFormat('dd MMM yyyy, hh:mm a');

          return RefreshIndicator(
            color: AppColors.primary,
            backgroundColor: AppColors.surface,
            onRefresh: () async =>
                ref.refresh(commissionDetailProvider(commissionId)),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                // Amount Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.cardBorderLime),
                  ),
                  child: Column(
                    children: <Widget>[
                      StatusBadge.commission(commission.status),
                      const SizedBox(height: 12),
                      InrText(
                        commission.commissionAmount,
                        style: AppTypography.headline.copyWith(
                          fontWeight: FontWeight.bold,
                          color: commission.status == CommissionStatus.paid
                              ? AppColors.success
                              : AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Voucher: ${commission.commissionNumber}',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textSecondary,
                          fontFamily: 'monospace',
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Calculation breakdown
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Text(
                        'Calculation Details',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 12),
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
                            color: AppColors.textPrimary,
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
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Text(
                        'Lifecycle & Settlement',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 12),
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
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: customValue ??
                Text(
                  value ?? '',
                  style: AppTypography.bodySmall.copyWith(
                    color:
                        isWarning ? AppColors.danger : AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
          ),
        ],
      ),
    );
  }
}
