import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/theme_context.dart';
import 'package:multicred_agent/core/utils/inr_formatter.dart';
import 'package:multicred_agent/core/utils/nav_extensions.dart';
import 'package:multicred_agent/core/utils/responsive_layout.dart';
import 'package:multicred_agent/core/widgets/app_shimmer.dart';
import 'package:multicred_agent/core/widgets/error_retry_view.dart';
import 'package:multicred_agent/core/widgets/status_badge.dart';
import 'package:multicred_agent/features/shares/data/models/share_models.dart';
import 'package:multicred_agent/features/shares/providers/shares_provider.dart';

class ShareTransactionDetailScreen extends ConsumerWidget {
  const ShareTransactionDetailScreen({
    super.key,
    required this.transactionId,
  });

  final int transactionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<ShareTransactionModel> txAsync =
        ref.watch(shareTransactionDetailProvider(transactionId));

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: context.textPrimary),
          onPressed: () => context.safePop(RouteNames.shares),
        ),
        title: Text(
          'Share Transaction',
          style: TextStyle(
            fontFamily: 'Space Grotesk',
            fontWeight: FontWeight.w700,
            color: context.textPrimary,
          ),
        ),
      ),
      body: txAsync.when(
        loading: () => const DetailPageSkeleton(),
        error: (Object err, _) => ErrorRetryView(
          title: 'Unable to load share transaction',
          error: err,
          onRetry: () =>
              ref.refresh(shareTransactionDetailProvider(transactionId)),
        ),
        data: (ShareTransactionModel tx) {
          final DateFormat dtFmt = DateFormat('dd MMM yyyy, hh:mm a');
          final DateFormat dFmt = DateFormat('dd MMM yyyy');

          return ResponsiveLayout.constrainWidth(
            context,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              children: <Widget>[
                // Amount Hero Card
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: AppColors.accentLime,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Column(
                    children: <Widget>[
                      StatusBadge.shareTransaction(tx.status),
                      const SizedBox(height: 12),
                      Text(
                        InrFormatter.format(tx.amount),
                        style: const TextStyle(
                          fontFamily: 'Space Grotesk',
                          fontSize: 34,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${tx.sharesCount} ${tx.sharesCount == 1 ? 'Share' : 'Shares'} @ ₹${tx.sharePrice.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${tx.transactionNumber} • ${tx.shareAccountNumber}',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          color: AppColors.ink.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                if (tx.status == ShareTransactionStatus.rejected &&
                    tx.rejectionReason != null) ...<Widget>[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.danger.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.danger.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Text(
                      'Rejection Reason: ${tx.rejectionReason}',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.danger,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Details Card
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: context.cardBg,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: context.cardBorderColor),
                  ),
                  child: Column(
                    children: <Widget>[
                      _InfoRow('Shareholder', '${tx.holderName} (${tx.holderCode})'),
                      _InfoRow('Holder Type', tx.holderType.label),
                      _InfoRow('Purchase Type', tx.purchaseType),
                      _InfoRow(
                        'Payment Mode',
                        ShareConfigModel.paymentModeLabel(tx.paymentMode),
                      ),
                      if (tx.paymentReference != null &&
                          tx.paymentReference!.isNotEmpty)
                        _InfoRow('Payment Ref', tx.paymentReference!),
                      _InfoRow(
                        'Payment Date',
                        tx.paymentDate != null
                            ? dFmt.format(tx.paymentDate!)
                            : '—',
                      ),
                      _InfoRow('Receipt #', tx.receiptNumber ?? '—'),
                      if (tx.invoiceNumber != null &&
                          tx.invoiceNumber!.isNotEmpty)
                        _InfoRow('Invoice #', tx.invoiceNumber!),
                      _InfoRow(
                        'Certificate #',
                        tx.certificateNumber ?? 'Pending Approval',
                      ),
                      if (tx.distinctiveRange != null)
                        _InfoRow('Distinctive Nos.', tx.distinctiveRange!),
                      if (tx.branchName != null)
                        _InfoRow(
                          'Issuing Branch',
                          tx.branchCode != null
                              ? '${tx.branchName} (${tx.branchCode})'
                              : tx.branchName!,
                        ),
                      if (tx.verifiedAt != null)
                        _InfoRow('Verified At', dtFmt.format(tx.verifiedAt!.toLocal())),
                      if (tx.approvedAt != null)
                        _InfoRow('Approved At', dtFmt.format(tx.approvedAt!.toLocal())),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Documents Buttons
                Row(
                  children: <Widget>[
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            context.push(RouteNames.shareReceiptOf(tx.id)),
                        icon: const Icon(Icons.receipt_long_rounded),
                        label: const Text('Payment Receipt'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: context.textPrimary,
                          side: BorderSide(color: context.cardBorderColor),
                          minimumSize: const Size.fromHeight(50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                      ),
                    ),
                    if (tx.hasInvoice) ...<Widget>[
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () =>
                              context.push(RouteNames.shareInvoiceOf(tx.id)),
                          icon: const Icon(Icons.description_outlined),
                          label: const Text('Share Invoice'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: context.textPrimary,
                            side: BorderSide(color: context.cardBorderColor),
                            minimumSize: const Size.fromHeight(50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (tx.hasCertificate) ...<Widget>[
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () =>
                          context.push(RouteNames.shareCertificateOf(tx.id)),
                      icon: const Icon(Icons.workspace_premium_rounded),
                      label: const Text('Digital Share Certificate'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.ink,
                        foregroundColor: AppColors.accentLime,
                        elevation: 0,
                        minimumSize: const Size.fromHeight(52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 36),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                color: context.textMuted,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: context.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
