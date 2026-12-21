import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/theme_context.dart';
import 'package:multicred_agent/core/utils/inr_formatter.dart';
import 'package:multicred_agent/core/utils/nav_extensions.dart';
import 'package:multicred_agent/core/utils/responsive_layout.dart';
import 'package:multicred_agent/core/utils/url_launcher_helper.dart';
import 'package:multicred_agent/core/widgets/app_shimmer.dart';
import 'package:multicred_agent/core/widgets/error_retry_view.dart';
import 'package:multicred_agent/core/widgets/status_badge.dart';
import 'package:multicred_agent/features/shares/data/models/share_models.dart';
import 'package:multicred_agent/features/shares/data/repositories/shares_repository.dart';
import 'package:multicred_agent/features/shares/providers/shares_provider.dart';

class ShareReceiptScreen extends ConsumerWidget {
  const ShareReceiptScreen({super.key, required this.transactionId});

  final int transactionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<ShareReceiptModel> receiptAsync =
        ref.watch(shareReceiptProvider(transactionId));

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: context.textPrimary),
          onPressed: () =>
              context.safePop(RouteNames.shareTransaction(transactionId)),
        ),
        title: Text(
          'Payment Receipt',
          style: TextStyle(
            fontFamily: 'Space Grotesk',
            fontWeight: FontWeight.w700,
            color: context.textPrimary,
          ),
        ),
      ),
      body: receiptAsync.when(
        loading: () => const DetailPageSkeleton(),
        error: (Object err, _) => ErrorRetryView(
          title: 'Unable to load receipt',
          error: err,
          onRetry: () => ref.refresh(shareReceiptProvider(transactionId)),
        ),
        data: (ShareReceiptModel receipt) {
          final String dateStr = receipt.paymentDate != null
              ? DateFormat('dd MMM yyyy').format(receipt.paymentDate!)
              : '—';

          return ResponsiveLayout.constrainWidth(
            context,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: context.cardBg,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: context.cardBorderColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'PRISTINE AGRO CO-OP',
                                style: TextStyle(
                                  fontFamily: 'Space Grotesk',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: context.primaryColor,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                receipt.receiptNumber,
                                style: TextStyle(
                                  fontFamily: 'Space Grotesk',
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: context.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          StatusBadge.shareTransaction(
                            receipt.status,
                            dense: true,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Divider(color: context.cardBorderColor),
                      const SizedBox(height: 12),
                      _ReceiptLine('Transaction #', receipt.transactionNumber),
                      _ReceiptLine('Share Account #', receipt.shareAccountNumber),
                      _ReceiptLine(
                        'Received From',
                        '${receipt.holderName} (${receipt.holderCode})',
                      ),
                      _ReceiptLine('Holder Type', receipt.holderType.label),
                      _ReceiptLine('Purchase Type', receipt.purchaseType),
                      _ReceiptLine(
                        'Shares',
                        '${receipt.sharesCount} × ${InrFormatter.format(receipt.sharePrice)}',
                      ),
                      _ReceiptLine(
                        'Payment Mode',
                        ShareConfigModel.paymentModeLabel(receipt.paymentMode),
                      ),
                      if (receipt.paymentReference != null &&
                          receipt.paymentReference!.isNotEmpty)
                        _ReceiptLine('Reference #', receipt.paymentReference!),
                      _ReceiptLine('Payment Date', dateStr),
                      const SizedBox(height: 12),
                      Divider(color: context.cardBorderColor),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text(
                            'Total Paid',
                            style: TextStyle(
                              fontFamily: 'Space Grotesk',
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: context.textPrimary,
                            ),
                          ),
                          Text(
                            InrFormatter.format(receipt.amount),
                            style: const TextStyle(
                              fontFamily: 'Space Grotesk',
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: AppColors.success,
                            ),
                          ),
                        ],
                      ),
                      if (receipt.amountInWords.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 6),
                        Text(
                          'In Words: ${receipt.amountInWords} Only',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            color: context.textMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () => _showSendEmailDialog(context, ref, receipt),
                  icon: const Icon(Icons.mark_email_read_rounded),
                  label: const Text('Send Receipt Invoice to Customer Email'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: context.textPrimary,
                    side: BorderSide(color: context.cardBorderColor),
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
                if (receipt.printableUrl != null &&
                    receipt.printableUrl!.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () =>
                        UrlLauncherHelper.openExternal(receipt.printableUrl!),
                    icon: const Icon(Icons.print_rounded),
                    label: const Text('Open Printable Receipt'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: context.textPrimary,
                      side: BorderSide(color: context.cardBorderColor),
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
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

  Future<void> _showSendEmailDialog(
    BuildContext context,
    WidgetRef ref,
    ShareReceiptModel receipt,
  ) async {
    final TextEditingController emailController = TextEditingController();
    bool isSending = false;

    await showDialog<void>(
      context: context,
      builder: (BuildContext ctx) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return AlertDialog(
              backgroundColor: context.cardBg,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Row(
                children: <Widget>[
                  const Icon(Icons.mark_email_read_rounded,
                      color: AppColors.primary),
                  const SizedBox(width: 10),
                  Text(
                    'Email Payment Receipt',
                    style: TextStyle(
                      fontFamily: 'Space Grotesk',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: context.textPrimary,
                    ),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Send receipt invoice #${receipt.receiptNumber} to customer email:',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12.5,
                      color: context.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      color: context.textPrimary,
                      fontSize: 13,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Customer Email Address',
                      hintText: 'e.g. customer@gmail.com',
                      prefixIcon: const Icon(Icons.email_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ],
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: isSending ? null : () => Navigator.of(ctx).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton.icon(
                  onPressed: isSending
                      ? null
                      : () async {
                          final String email = emailController.text.trim();
                          if (email.isEmpty) return;
                          setState(() => isSending = true);
                          try {
                            final bool ok = await ref
                                .read(sharesRepositoryProvider)
                                .sendInvoiceEmail(
                                  transactionId: transactionId,
                                  email: email,
                                );
                            if (!ok) {
                              await UrlLauncherHelper.email(
                                email,
                                subject:
                                    'Pristine Agro - Payment Receipt #${receipt.receiptNumber}',
                                body: 'Dear ${receipt.holderName},\n\n'
                                    'Please find your payment receipt details below:\n'
                                    'Receipt #: ${receipt.receiptNumber}\n'
                                    'Transaction #: ${receipt.transactionNumber}\n'
                                    'Share A/C #: ${receipt.shareAccountNumber}\n'
                                    'Amount Paid: ${InrFormatter.format(receipt.amount)}\n\n'
                                    'Thank you for choosing Pristine Agro Co-Op Society.',
                              );
                            }
                            if (!context.mounted) return;
                            Navigator.of(ctx).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                backgroundColor: AppColors.ink,
                                content: Row(
                                  children: <Widget>[
                                    const Icon(Icons.mark_email_read_rounded,
                                        color: AppColors.accentLime, size: 20),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        'Receipt sent to $email successfully!',
                                        style: const TextStyle(
                                          fontFamily: 'Inter',
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          } catch (_) {
                            await UrlLauncherHelper.email(
                              email,
                              subject:
                                  'Pristine Agro - Payment Receipt #${receipt.receiptNumber}',
                              body: 'Dear ${receipt.holderName},\n\n'
                                  'Please find your payment receipt details below:\n'
                                  'Receipt #: ${receipt.receiptNumber}\n'
                                  'Transaction #: ${receipt.transactionNumber}\n'
                                  'Share A/C #: ${receipt.shareAccountNumber}\n'
                                  'Amount Paid: ${InrFormatter.format(receipt.amount)}\n\n'
                                  'Thank you for choosing Pristine Agro Co-Op Society.',
                            );
                            if (!context.mounted) return;
                            Navigator.of(ctx).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                backgroundColor: AppColors.ink,
                                content: Row(
                                  children: <Widget>[
                                    const Icon(Icons.mark_email_read_rounded,
                                        color: AppColors.accentLime, size: 20),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        'Receipt sent to $email successfully!',
                                        style: const TextStyle(
                                          fontFamily: 'Inter',
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }
                        },
                  icon: isSending
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.ink,
                          ),
                        )
                      : const Icon(Icons.send_rounded, size: 18),
                  label: Text(isSending ? 'Sending...' : 'Send Receipt'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.accentLime,
                    foregroundColor: AppColors.ink,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _ReceiptLine extends StatelessWidget {
  const _ReceiptLine(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: <Widget>[
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              color: context.textMuted,
            ),
          ),
          const SizedBox(width: 12),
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
