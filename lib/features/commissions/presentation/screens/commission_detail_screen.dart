import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/theme_context.dart';
import 'package:multicred_agent/core/utils/date_period_utils.dart';
import 'package:multicred_agent/core/utils/nav_extensions.dart';
import 'package:multicred_agent/core/utils/responsive_layout.dart';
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
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: context.textPrimary),
          onPressed: () => context.safePop(RouteNames.commissions),
        ),
        title: Text(
          'Commission Breakdown',
          style: TextStyle(
            fontFamily: 'Space Grotesk',
            color: context.textPrimary,
            fontWeight: FontWeight.w700,
            fontSize: 17,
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

          return ResponsiveLayout.constrainWidth(
            context,
            child: RefreshIndicator(
              color: AppColors.ink,
              backgroundColor: AppColors.accentLime,
              onRefresh: () async =>
                  ref.refresh(commissionDetailProvider(commissionId)),
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              children: <Widget>[
                // Amount Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.accentLime,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Column(
                    children: <Widget>[
                      StatusBadge.commission(commission.status),
                      const SizedBox(height: 12),
                      InrText(
                        commission.commissionAmount,
                        style: const TextStyle(
                          fontFamily: 'Space Grotesk',
                          fontWeight: FontWeight.w700,
                          fontSize: 34,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Voucher: ${commission.commissionNumber}',
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          color: AppColors.ink,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Earned Period: ${DatePeriodUtils.labelOfPeriod(commission.period)}',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          color: AppColors.ink.withValues(alpha: 0.8),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Rejection Banner
                if (commission.status == CommissionStatus.rejected ||
                    commission.rejectionReason != null) ...<Widget>[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF5F5),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFFEB2B2)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Icon(
                          Icons.error_outline_rounded,
                          color: AppColors.danger,
                          size: 22,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              const Text(
                                'Commission Rejected',
                                style: TextStyle(
                                  fontFamily: 'Space Grotesk',
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                  color: AppColors.danger,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                commission.rejectionReason ??
                                    'Deposit closed before lock-in period or eligibility criteria not met.',
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 12,
                                  color: AppColors.ink,
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Lifecycle Stepper / Timeline Card
                _CommissionLifecycleCard(
                  commission: commission,
                  dateFmt: dateFmt,
                ),
                const SizedBox(height: 16),

                // Deposit & Calculation Ledger Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: context.cardBg,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: context.cardBorderColor, width: 1),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Deposit & Calculation Ledger',
                        style: TextStyle(
                          fontFamily: 'Space Grotesk',
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: context.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _Row(
                        label: 'Customer / Lead',
                        value: commission.customerOrLeadName,
                      ),
                      const SizedBox(height: 12),
                      _Row(
                        label: 'Deposit Account',
                        value: commission.depositNumber,
                      ),
                      const SizedBox(height: 12),
                      _Row(
                        label: 'Deposit Scheme',
                        value:
                            '${commission.scheme.name} (${commission.scheme.code})',
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          const Text(
                            'Deposit Base Amount',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppColors.muted,
                            ),
                          ),
                          InrText(
                            commission.baseAmount,
                            style: const TextStyle(
                              fontFamily: 'Space Grotesk',
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _Row(
                        label: 'Commission Rate',
                        value:
                            '${commission.ratePercentage.toStringAsFixed(1)}%',
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          const Text(
                            'Commission Amount',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppColors.muted,
                            ),
                          ),
                          InrText(
                            commission.commissionAmount,
                            style: const TextStyle(
                              fontFamily: 'Space Grotesk',
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _Row(
                        label: 'Earned Period',
                        value: DatePeriodUtils.labelOfPeriod(commission.period),
                      ),
                      const SizedBox(height: 12),
                      _Row(
                        label: 'Calculated At',
                        value: dateFmt.format(commission.createdAt),
                      ),
                      if (commission.approvedAt != null) ...<Widget>[
                        const SizedBox(height: 12),
                        _Row(
                          label: 'Approved At',
                          value: dateFmt.format(commission.approvedAt!),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Payout Settlement Details Card
                if (commission.status == CommissionStatus.paid ||
                    commission.paymentDate != null ||
                    commission.paymentMethod != null ||
                    commission.paymentReference != null) ...<Widget>[
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: context.cardBg,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: context.cardBorderColor, width: 1),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Payout Settlement Details',
                          style: TextStyle(
                            fontFamily: 'Space Grotesk',
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: context.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _Row(
                          label: 'Payout Date',
                          value: commission.paymentDate != null
                              ? dateFmt.format(commission.paymentDate!)
                              : '—',
                        ),
                        const SizedBox(height: 12),
                        _Row(
                          label: 'Payment Method',
                          value: commission.paymentMethod ?? '—',
                        ),
                        const SizedBox(height: 12),
                        _Row(
                          label: 'Reference',
                          value: commission.paymentReference ??
                              commission.referenceNumber ??
                              '—',
                        ),
                        if (commission.paymentNotes != null) ...<Widget>[
                          const SizedBox(height: 12),
                          _Row(
                            label: 'Settlement Notes',
                            value: commission.paymentNotes!,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                const SizedBox(height: 30),
              ],
            ),
          ),
        );
      },
      ),
    );
  }
}

class _CommissionLifecycleCard extends StatelessWidget {
  const _CommissionLifecycleCard({
    required this.commission,
    required this.dateFmt,
  });

  final CommissionModel commission;
  final DateFormat dateFmt;

  bool get isApproved =>
      commission.status == CommissionStatus.approved ||
      commission.status == CommissionStatus.payable ||
      commission.status == CommissionStatus.paid;

  bool get isPaid => commission.status == CommissionStatus.paid;

  bool get isRejected => commission.status == CommissionStatus.rejected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: context.cardBorderColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Lifecycle & Settlement Progress',
            style: TextStyle(
              fontFamily: 'Space Grotesk',
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: context.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              _StepCircle(
                title: 'Calculated',
                subtitle: DateFormat('dd MMM').format(commission.createdAt),
                isDone: true,
                isCurrent: commission.status == CommissionStatus.pending,
              ),
              Expanded(
                child: Container(
                  height: 2,
                  color: isApproved ? AppColors.ink : AppColors.border,
                ),
              ),
              _StepCircle(
                title: 'Approved',
                subtitle: commission.approvedAt != null
                    ? DateFormat('dd MMM').format(commission.approvedAt!)
                    : (isRejected ? 'Rejected' : 'Pending'),
                isDone: isApproved,
                isCurrent: commission.status == CommissionStatus.approved ||
                    commission.status == CommissionStatus.payable,
                isRejected: isRejected,
              ),
              Expanded(
                child: Container(
                  height: 2,
                  color: isPaid ? AppColors.ink : AppColors.border,
                ),
              ),
              _StepCircle(
                title: 'Settled',
                subtitle: commission.paymentDate != null
                    ? DateFormat('dd MMM').format(commission.paymentDate!)
                    : (isRejected ? 'Cancelled' : 'Pending'),
                isDone: isPaid,
                isCurrent: isPaid,
                isRejected: isRejected,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StepCircle extends StatelessWidget {
  const _StepCircle({
    required this.title,
    required this.subtitle,
    required this.isDone,
    required this.isCurrent,
    this.isRejected = false,
  });

  final String title;
  final String subtitle;
  final bool isDone;
  final bool isCurrent;
  final bool isRejected;

  @override
  Widget build(BuildContext context) {
    Color bg = AppColors.surface;
    Color border = AppColors.border;
    IconData icon = Icons.circle_outlined;
    Color iconColor = AppColors.muted;

    if (isRejected) {
      bg = const Color(0xFFFFF5F5);
      border = AppColors.danger;
      icon = Icons.cancel;
      iconColor = AppColors.danger;
    } else if (isDone) {
      bg = AppColors.ink;
      border = AppColors.ink;
      icon = Icons.check;
      iconColor = Colors.white;
    } else if (isCurrent) {
      bg = AppColors.accentLime;
      border = AppColors.ink;
      icon = Icons.hourglass_top_rounded;
      iconColor = AppColors.ink;
    }

    return Column(
      children: <Widget>[
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: bg,
            shape: BoxShape.circle,
            border: Border.all(color: border, width: 1.5),
          ),
          child: Icon(icon, size: 16, color: iconColor),
        ),
        const SizedBox(height: 6),
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'Space Grotesk',
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 10,
            color: AppColors.muted,
          ),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: context.textMuted,
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: context.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
