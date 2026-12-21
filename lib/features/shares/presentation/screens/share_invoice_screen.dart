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
import 'package:multicred_agent/core/utils/url_launcher_helper.dart';
import 'package:multicred_agent/features/shares/data/models/share_models.dart';
import 'package:multicred_agent/features/shares/data/repositories/shares_repository.dart';
import 'package:multicred_agent/features/shares/providers/shares_provider.dart';

class ShareInvoiceScreen extends ConsumerWidget {
  const ShareInvoiceScreen({required this.transactionId, super.key});

  final int transactionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<ShareInvoiceModel> invoiceAsync =
        ref.watch(shareInvoiceProvider(transactionId));
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color primaryText = isDark ? Colors.white : AppColors.ink;
    final Color mutedText = isDark ? const Color(0xFF9AA8A2) : AppColors.muted;
    final Color cardBg = isDark ? const Color(0xFF101815) : AppColors.surface;
    final Color cardBorder = isDark ? const Color(0xFF1C2722) : AppColors.border;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded,
              size: 18, color: primaryText),
          onPressed: () =>
              context.safePop(RouteNames.shareTransaction(transactionId)),
        ),
        title: Text(
          'Tax / Allotment Invoice',
          style: TextStyle(
            fontFamily: 'Space Grotesk',
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: primaryText,
          ),
        ),
      ),
      body: ResponsiveLayout.constrainWidth(
        context,
        child: invoiceAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.accentLime),
          ),
          error: (Object err, StackTrace st) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(Icons.receipt_outlined,
                      size: 46, color: AppColors.warning),
                  const SizedBox(height: 12),
                  Text(
                    err.toString(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      color: primaryText,
                    ),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: () =>
                        ref.invalidate(shareInvoiceProvider(transactionId)),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
          data: (ShareInvoiceModel invoice) {
            final DateFormat fmt = DateFormat('dd MMM yyyy');
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  // Header Hero Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: <Color>[AppColors.ink, Color(0xFF143525)],
                      ),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: AppColors.accentLime.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.accentLime,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: const Text(
                                'OFFICIAL SHARE INVOICE',
                                style: TextStyle(
                                  fontFamily: 'Space Grotesk',
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.6,
                                  color: AppColors.ink,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.success.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: const Text(
                                'PAID & ALLOTTED',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.accentLime,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          invoice.invoiceNumber,
                          style: const TextStyle(
                            fontFamily: 'Space Grotesk',
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Txn ${invoice.transactionNumber} • A/C ${invoice.shareAccountNumber}',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            color: Colors.white.withValues(alpha: 0.78),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    'TOTAL ALLOTMENT VALUE',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.5,
                                      color:
                                          Colors.white.withValues(alpha: 0.7),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    InrFormatter.format(invoice.amount),
                                    style: const TextStyle(
                                      fontFamily: 'Space Grotesk',
                                      fontSize: 24,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.accentLime,
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: <Widget>[
                                  Text(
                                    '${invoice.sharesCount} Shares',
                                    style: const TextStyle(
                                      fontFamily: 'Space Grotesk',
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                  Text(
                                    '@ ${InrFormatter.format(invoice.sharePrice)}/sh',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 12,
                                      color:
                                          Colors.white.withValues(alpha: 0.75),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        if (invoice.amountInWords.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 10),
                          Text(
                            'In words: ${invoice.amountInWords}',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 12,
                              fontStyle: FontStyle.italic,
                              color: Colors.white.withValues(alpha: 0.8),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Shareholder & Allotment Details Card
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: cardBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Allotment & Billing Particulars',
                          style: TextStyle(
                            fontFamily: 'Space Grotesk',
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: primaryText,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _InvoiceRow(
                          label: 'Shareholder',
                          value: '${invoice.holderName} (${invoice.holderCode})',
                          primaryText: primaryText,
                          mutedText: mutedText,
                        ),
                        _InvoiceRow(
                          label: 'Holder Category',
                          value: invoice.holderType.label,
                          primaryText: primaryText,
                          mutedText: mutedText,
                        ),
                        _InvoiceRow(
                          label: 'Purchase Type',
                          value: invoice.purchaseType,
                          primaryText: primaryText,
                          mutedText: mutedText,
                        ),
                        if (invoice.certificateNumber != null)
                          _InvoiceRow(
                            label: 'Certificate #',
                            value: invoice.certificateNumber!,
                            primaryText: primaryText,
                            mutedText: mutedText,
                          ),
                        if (invoice.distinctiveRange != null)
                          _InvoiceRow(
                            label: 'Distinctive Nos.',
                            value: invoice.distinctiveRange!,
                            primaryText: primaryText,
                            mutedText: mutedText,
                          ),
                        _InvoiceRow(
                          label: 'Total Balance After',
                          value: '${invoice.balanceAfterShares} shares',
                          primaryText: primaryText,
                          mutedText: mutedText,
                        ),
                        if (invoice.receiptNumber != null)
                          _InvoiceRow(
                            label: 'Receipt #',
                            value: invoice.receiptNumber!,
                            primaryText: primaryText,
                            mutedText: mutedText,
                          ),
                        _InvoiceRow(
                          label: 'Payment Mode',
                          value: ShareConfigModel.paymentModeLabel(
                              invoice.paymentMode),
                          primaryText: primaryText,
                          mutedText: mutedText,
                        ),
                        if (invoice.paymentReference != null &&
                            invoice.paymentReference!.isNotEmpty)
                          _InvoiceRow(
                            label: 'Payment Ref.',
                            value: invoice.paymentReference!,
                            primaryText: primaryText,
                            mutedText: mutedText,
                          ),
                        _InvoiceRow(
                          label: 'Payment Date',
                          value: invoice.paymentDate != null
                              ? fmt.format(invoice.paymentDate!.toLocal())
                              : '—',
                          primaryText: primaryText,
                          mutedText: mutedText,
                        ),
                        _InvoiceRow(
                          label: 'Approved On',
                          value: invoice.approvedAt != null
                              ? fmt.format(invoice.approvedAt!.toLocal())
                              : '—',
                          primaryText: primaryText,
                          mutedText: mutedText,
                        ),
                        if (invoice.approvedBy != null)
                          _InvoiceRow(
                            label: 'Approved By',
                            value: invoice.approvedBy!,
                            primaryText: primaryText,
                            mutedText: mutedText,
                          ),
                        if (invoice.branchName != null)
                          _InvoiceRow(
                            label: 'Issuing Branch',
                            value: invoice.branchCode != null
                                ? '${invoice.branchName} (${invoice.branchCode})'
                                : invoice.branchName!,
                            primaryText: primaryText,
                            mutedText: mutedText,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Action Buttons
                  SizedBox(
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed: () => _showSendEmailDialog(context, ref, invoice),
                      icon: const Icon(Icons.mark_email_read_rounded, size: 18),
                      label: const Text('Send Invoice to Customer Email'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.accentLime,
                        backgroundColor: isDark ? const Color(0xFF101815) : AppColors.ink,
                        side: const BorderSide(color: AppColors.accentLime),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  if (invoice.printableUrl != null &&
                      invoice.printableUrl!.isNotEmpty) ...<Widget>[
                    SizedBox(
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: () => UrlLauncherHelper.openExternal(
                          invoice.printableUrl!,
                        ),
                        icon: const Icon(Icons.print_rounded, size: 18),
                        label: const Text('Open Printable Invoice / PDF'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accentLime,
                          foregroundColor: AppColors.ink,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  if (invoice.certificateNumber != null &&
                      invoice.certificateNumber!.isNotEmpty)
                    SizedBox(
                      height: 48,
                      child: OutlinedButton.icon(
                        onPressed: () => context.push(
                          RouteNames.shareCertificateOf(transactionId),
                        ),
                        icon: const Icon(Icons.workspace_premium_rounded,
                            size: 18),
                        label: const Text('View Share Certificate'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: primaryText,
                          side: BorderSide(color: cardBorder),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _showSendEmailDialog(
    BuildContext context,
    WidgetRef ref,
    ShareInvoiceModel invoice,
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
                    'Email Share Invoice',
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
                    'Send Share Invoice #${invoice.invoiceNumber} to shareholder (${invoice.holderName}):',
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
                                    'Pristine Agro - Share Invoice #${invoice.invoiceNumber}',
                                body: 'Dear ${invoice.holderName},\n\n'
                                    'Please find your official share invoice details below:\n'
                                    'Invoice #: ${invoice.invoiceNumber}\n'
                                    'Transaction #: ${invoice.transactionNumber}\n'
                                    'Share A/C #: ${invoice.shareAccountNumber}\n'
                                    'Shares Allotted: ${invoice.sharesCount}\n'
                                    'Total Amount: ${InrFormatter.format(invoice.amount)}\n\n'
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
                                        'Invoice sent to $email successfully!',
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
                                  'Pristine Agro - Share Invoice #${invoice.invoiceNumber}',
                              body: 'Dear ${invoice.holderName},\n\n'
                                  'Please find your official share invoice details below:\n'
                                  'Invoice #: ${invoice.invoiceNumber}\n'
                                  'Transaction #: ${invoice.transactionNumber}\n'
                                  'Share A/C #: ${invoice.shareAccountNumber}\n'
                                  'Shares Allotted: ${invoice.sharesCount}\n'
                                  'Total Amount: ${InrFormatter.format(invoice.amount)}\n\n'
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
                                        'Invoice sent to $email successfully!',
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
                  label: Text(isSending ? 'Sending...' : 'Send Invoice'),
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

class _InvoiceRow extends StatelessWidget {
  const _InvoiceRow({
    required this.label,
    required this.value,
    required this.primaryText,
    required this.mutedText,
  });

  final String label;
  final String value;
  final Color primaryText;
  final Color mutedText;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 132,
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                color: mutedText,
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
                color: primaryText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
