import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/theme_context.dart';
import 'package:multicred_agent/core/utils/inr_formatter.dart';
import 'package:multicred_agent/core/utils/nav_extensions.dart';
import 'package:multicred_agent/core/utils/responsive_layout.dart';
import 'package:multicred_agent/core/utils/url_launcher_helper.dart';
import 'package:multicred_agent/core/widgets/app_shimmer.dart';
import 'package:multicred_agent/core/widgets/error_retry_view.dart';
import 'package:multicred_agent/core/widgets/humane_ui.dart';
import 'package:multicred_agent/features/pigmi/data/models/pigmi_models.dart';
import 'package:multicred_agent/features/pigmi/presentation/widgets/pigmi_ui_widgets.dart';
import 'package:multicred_agent/features/pigmi/providers/pigmi_provider.dart';

class PigmiReceiptScreen extends ConsumerWidget {
  const PigmiReceiptScreen({
    super.key,
    required this.collectionId,
    this.isDeposit = false,
  });

  final int collectionId;
  final bool isDeposit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = isDeposit
        ? depositReceiptProvider(collectionId)
        : pigmiReceiptProvider(collectionId);
    final AsyncValue<PigmiReceiptModel> receiptAsync = ref.watch(provider);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: <Widget>[
          Positioned(
            top: -120,
            left: -80,
            child: HumaneGlowBlob(
              size: 300,
              color: AppColors.accentLime
                  .withValues(alpha: context.isDark ? 0.08 : 0.18),
            ),
          ),
          SafeArea(
            bottom: false,
            child: ResponsiveLayout.constrainWidth(
              context,
              child: Column(
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                    child: Row(
                      children: <Widget>[
                        PigmiHeaderIconButton(
                          icon: Icons.arrow_back_ios_new_rounded,
                          tooltip: 'Back',
                          onTap: () => context.safePop(
                            isDeposit
                                ? RouteNames.pigmiDepositCollectionOf(
                                    collectionId,
                                  )
                                : RouteNames.pigmiCollectionOf(collectionId),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'Official receipt',
                                style: TextStyle(
                                  fontFamily: 'Space Grotesk',
                                  color: context.textPrimary,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.4,
                                  fontSize: 21,
                                ),
                              ),
                              Text(
                                'Ready to share with your customer',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 12,
                                  color: context.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: receiptAsync.when(
                      loading: () => const DetailPageSkeleton(),
                      error: (Object err, _) => ErrorRetryView(
                        title: 'Receipt not ready yet',
                        error: err,
                        onRetry: () => ref.invalidate(provider),
                      ),
                      data: (PigmiReceiptModel receipt) {
                        final bool isCash =
                            receipt.paymentMethod.toUpperCase() == 'CASH';
                        final List<Widget> receiptRows =
                            _buildReceiptRows(receipt, isCash);

                        return ListView(
                          padding: const EdgeInsets.fromLTRB(20, 14, 20, 44),
                          physics: const BouncingScrollPhysics(),
                          children: <Widget>[
                            // 1. Unified Premium Digital Receipt Ticket
                            HumaneReveal(
                              index: 0,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: context.cardBg,
                                  borderRadius: BorderRadius.circular(28),
                                  border: Border.all(
                                    color: context.cardBorderColor,
                                  ),
                                  boxShadow: <BoxShadow>[
                                    BoxShadow(
                                      color: AppColors.ink.withValues(
                                        alpha: context.isDark ? 0.35 : 0.10,
                                      ),
                                      blurRadius: 24,
                                      spreadRadius: -8,
                                      offset: const Offset(0, 14),
                                    ),
                                  ],
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: <Widget>[
                                    // Calm Dark Ticket Header
                                    Container(
                                      decoration: const BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: <Color>[
                                            Color(0xFF1C3A2A),
                                            AppColors.ink,
                                            Color(0xFF0A1510),
                                          ],
                                          stops: <double>[0, 0.55, 1],
                                        ),
                                      ),
                                      child: Stack(
                                        children: <Widget>[
                                          Positioned(
                                            top: -60,
                                            right: -40,
                                            child: HumaneGlowBlob(
                                              size: 190,
                                              color: AppColors.accentLime
                                                  .withValues(alpha: 0.20),
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.all(22),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: <Widget>[
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: <Widget>[
                                                    HumaneGlassPill(
                                                      label: receipt
                                                              .isPendingAcknowledgment
                                                          ? 'Pending acknowledgment'
                                                          : 'Confirmed receipt',
                                                      dotColor: receipt
                                                              .isPendingAcknowledgment
                                                          ? AppColors.warning
                                                          : AppColors.accentLime,
                                                    ),
                                                    Text(
                                                      receipt.receiptNumber,
                                                      style: const TextStyle(
                                                        fontFamily:
                                                            'Space Grotesk',
                                                        fontSize: 12.5,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: Colors.white,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 18),
                                                Text(
                                                  'Received with thanks from ${receipt.customerName}',
                                                  style: TextStyle(
                                                    fontFamily: 'Inter',
                                                    fontSize: 12.5,
                                                    color: Colors.white
                                                        .withValues(
                                                      alpha: 0.72,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                FittedBox(
                                                  fit: BoxFit.scaleDown,
                                                  alignment:
                                                      Alignment.centerLeft,
                                                  child: HumaneCountUpInr(
                                                    value: receipt.amount,
                                                    style: const TextStyle(
                                                      fontFamily:
                                                          'Space Grotesk',
                                                      fontSize: 38,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      letterSpacing: -1,
                                                      color:
                                                          AppColors.accentLime,
                                                      height: 1.08,
                                                      fontFeatures: <
                                                          FontFeature>[
                                                        FontFeature
                                                            .tabularFigures(),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                                if (receipt.amountInWords
                                                    .isNotEmpty) ...<Widget>[
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    '${receipt.amountInWords} Only',
                                                    style: TextStyle(
                                                      fontFamily: 'Inter',
                                                      fontSize: 12,
                                                      color: Colors.white
                                                          .withValues(
                                                        alpha: 0.74,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    // Receipt Body Rows
                                    Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                        20,
                                        12,
                                        20,
                                        14,
                                      ),
                                      child: Column(children: receiptRows),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(height: 22),

                            // 2. Actions
                            HumaneReveal(
                              index: 1,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  HumaneSoftButton(
                                    label:
                                        'Share with ${receipt.customerName} on WhatsApp',
                                    icon: Icons.share_rounded,
                                    accent: true,
                                    height: 54,
                                    onTap: () async {
                                      final String msg =
                                          'Pristine Agro Co-Op Society - ${isDeposit ? 'Deposit' : 'Pigmi'} Receipt\n'
                                          'Receipt #: ${receipt.receiptNumber}\n'
                                          'Collection #: ${receipt.collectionNumber}\n'
                                          'Customer: ${receipt.customerName} (${receipt.customerNumber})\n'
                                          '${isDeposit ? 'Deposit A/C' : 'Pigmi A/C'}: ${receipt.pigmiAccountNumber}\n'
                                          'Amount Paid: ${InrFormatter.format(receipt.amount)}\n'
                                          'Mode: ${isCash ? 'Cash' : 'UPI'}\n'
                                          '${receipt.utrNumber.isNotEmpty ? 'Ref: ${receipt.utrNumber}\n' : ''}'
                                          'Date: ${receipt.collectionDate ?? 'N/A'}\n'
                                          'Outstanding After: ${InrFormatter.format(receipt.ledgerAfterBalance)}'
                                          '${receipt.printableUrl != null ? '\n\nDownload Receipt: ${receipt.printableUrl}' : ''}';
                                      final bool launched =
                                          await UrlLauncherHelper.whatsapp(
                                        receipt.customerMobile,
                                        message: msg,
                                      );
                                      if (!launched && context.mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'Could not open WhatsApp on this device.',
                                            ),
                                          ),
                                        );
                                      }
                                    },
                                  ),
                                  if (receipt.printableUrl != null) ...<Widget>[
                                    const SizedBox(height: 12),
                                    HumaneSoftButton(
                                      label: 'Open printable PDF',
                                      icon: Icons.print_outlined,
                                      primary: true,
                                      height: 50,
                                      onTap: () =>
                                          UrlLauncherHelper.openExternal(
                                        receipt.printableUrl!,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 12),
                                  HumaneSoftButton(
                                    label: 'Email receipt to customer',
                                    icon: Icons.mark_email_read_outlined,
                                    height: 50,
                                    onTap: () => _showSendEmailDialog(
                                      context,
                                      ref,
                                      receipt,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildReceiptRows(PigmiReceiptModel receipt, bool isCash) {
    final List<({String label, String value, Color? color, bool mono})>
        entries = <({String label, String value, Color? color, bool mono})>[
      (
        label: 'Customer',
        value: '${receipt.customerName} (${receipt.customerNumber})',
        color: null,
        mono: false,
      ),
      (
        label: isDeposit ? 'Deposit account' : 'Pigmi account',
        value: receipt.pigmiAccountNumber,
        color: null,
        mono: true,
      ),
      (
        label: 'Collection #',
        value: receipt.collectionNumber,
        color: null,
        mono: true,
      ),
      (
        label: 'Collected on',
        value: receipt.collectionDate ?? '—',
        color: null,
        mono: false,
      ),
      (
        label: 'Paid via',
        value: isCash ? 'Cash handover' : 'UPI / Bank QR',
        color: null,
        mono: false,
      ),
      if (receipt.utrNumber.isNotEmpty)
        (
          label: 'Reference / UTR',
          value: receipt.utrNumber,
          color: null,
          mono: true,
        ),
      (
        label: 'Collected by',
        value: '${receipt.agentName} (${receipt.agentCode})',
        color: null,
        mono: false,
      ),
      (
        label: 'Balance after',
        value: InrFormatter.format(receipt.ledgerAfterBalance),
        color: AppColors.success,
        mono: true,
      ),
      if (receipt.verifiedBy != null && receipt.verifiedBy!.isNotEmpty)
        (
          label: 'Confirmed by',
          value: receipt.verifiedBy!,
          color: null,
          mono: false,
        ),
    ];

    return List<Widget>.generate(entries.length, (int i) {
      final entry = entries[i];
      return PigmiDetailRow(
        label: entry.label,
        value: entry.value,
        valueColor: entry.color,
        isMono: entry.mono,
        showDivider: i < entries.length - 1,
      );
    });
  }

  Future<void> _showSendEmailDialog(
    BuildContext context,
    WidgetRef ref,
    PigmiReceiptModel receipt,
  ) async {
    final TextEditingController emailController =
        TextEditingController(text: receipt.customerEmail ?? '');
    bool isSending = false;

    try {
      await showDialog<void>(
        context: context,
        builder: (BuildContext ctx) {
          return StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return AlertDialog(
                backgroundColor: context.cardBg,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                  side: BorderSide(color: context.cardBorderColor),
                ),
                title: Row(
                  children: <Widget>[
                    const HumaneIconBadge(
                      icon: Icons.mark_email_read_outlined,
                      bg: AppColors.ink,
                      fg: AppColors.accentLime,
                      size: 38,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Email receipt',
                        style: TextStyle(
                          fontFamily: 'Space Grotesk',
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: context.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Send receipt #${receipt.receiptNumber} to ${receipt.customerName}:',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12.5,
                        color: context.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Customer email',
                        hintText: 'e.g. customer@gmail.com',
                        prefixIcon: Icon(Icons.email_outlined, size: 20),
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
                              if (isDeposit) {
                                await _launchFallbackEmail(email, receipt);
                              } else {
                                final bool ok = await ref
                                    .read(pigmiRepositoryProvider)
                                    .sendReceiptEmail(
                                      collectionId: collectionId,
                                      email: email,
                                    );
                                if (!ok) {
                                  await _launchFallbackEmail(email, receipt);
                                }
                              }
                            } catch (_) {
                              await _launchFallbackEmail(email, receipt);
                            }
                            if (!context.mounted) return;
                            Navigator.of(ctx).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                backgroundColor: AppColors.ink,
                                content: Row(
                                  children: <Widget>[
                                    const Icon(
                                      Icons.mark_email_read_rounded,
                                      color: AppColors.accentLime,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        'Receipt sent to $email!',
                                        style: const TextStyle(
                                          fontFamily: 'Inter',
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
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
                        : const Icon(Icons.send_rounded, size: 17),
                    label: Text(isSending ? 'Sending...' : 'Send'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.accentLime,
                      foregroundColor: AppColors.ink,
                      minimumSize: const Size(0, 44),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      );
    } finally {
      emailController.dispose();
    }
  }

  Future<void> _launchFallbackEmail(String email, PigmiReceiptModel receipt) {
    return UrlLauncherHelper.email(
      email,
      subject: 'Pristine Agro - Digital Receipt #${receipt.receiptNumber}',
      body: 'Dear ${receipt.customerName},\n\n'
          'Please find your digital receipt details below:\n'
          'Receipt #: ${receipt.receiptNumber}\n'
          'Collection #: ${receipt.collectionNumber}\n'
          'Amount: ${InrFormatter.format(receipt.amount)}\n'
          'Ref: ${receipt.utrNumber}\n'
          'Date: ${receipt.collectionDate ?? "N/A"}\n\n'
          'Thank you for choosing Pristine Agro Co-Op Society.',
    );
  }
}
