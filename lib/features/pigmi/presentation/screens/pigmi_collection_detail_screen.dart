import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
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

class PigmiCollectionDetailScreen extends ConsumerWidget {
  const PigmiCollectionDetailScreen({super.key, required this.collectionId});

  final int collectionId;

  String _friendlyStatus(PigmiCollectionStatus status, String paymentMethod) {
    return switch (status) {
      PigmiCollectionStatus.verified => 'Confirmed',
      PigmiCollectionStatus.pending =>
        paymentMethod.toUpperCase() == 'CASH'
            ? 'Awaiting Super Admin Approval'
            : 'Awaiting Approval',
      PigmiCollectionStatus.rejected => 'Needs attention',
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<PigmiCollectionModel> detailAsync =
        ref.watch(pigmiCollectionDetailProvider(collectionId));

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
                          onTap: () =>
                              context.safePop(RouteNames.pigmiHistory),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'Collection summary',
                                style: TextStyle(
                                  fontFamily: 'Space Grotesk',
                                  color: context.textPrimary,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.4,
                                  fontSize: 21,
                                ),
                              ),
                              Text(
                                'Full record & receipt options',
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
                    child: detailAsync.when(
                      loading: () => const DetailPageSkeleton(),
                      error: (Object err, _) => ErrorRetryView(
                        title: 'Could not load this collection',
                        error: err,
                        onRetry: () => ref.invalidate(
                          pigmiCollectionDetailProvider(collectionId),
                        ),
                      ),
                      data: (PigmiCollectionModel item) {
                        final bool isCash =
                            item.paymentMethod.toUpperCase() == 'CASH';
                        final List<Widget> rows = _buildDetailRows(item, isCash);
                        int idx = 0;

                        return RefreshIndicator(
                          color: AppColors.ink,
                          backgroundColor: AppColors.accentLime,
                          onRefresh: () async {
                            ref.invalidate(
                              pigmiCollectionDetailProvider(collectionId),
                            );
                          },
                          child: ListView(
                            padding: const EdgeInsets.fromLTRB(20, 14, 20, 40),
                            physics: const AlwaysScrollableScrollPhysics(
                              parent: BouncingScrollPhysics(),
                            ),
                            children: <Widget>[
                              // 1. Calm Hero Summary
                              HumaneReveal(
                                index: idx++,
                                child: HumaneHeroSurface(
                                  padding: const EdgeInsets.all(20),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Row(
                                        children: <Widget>[
                                          HumaneGlassPill(
                                            label: _friendlyStatus(item.status, item.paymentMethod),
                                            dotColor: item.status ==
                                                    PigmiCollectionStatus
                                                        .verified
                                                ? AppColors.accentLime
                                                : item.status.color,
                                          ),
                                          const SizedBox(width: 8),
                                          HumaneGlassPill(
                                            icon: isCash
                                                ? Icons.payments_outlined
                                                : Icons.bolt_rounded,
                                            label: isCash ? 'Cash' : 'UPI QR',
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 18),
                                      Text(
                                        'Collected from ${item.customerName}',
                                        style: TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.white
                                              .withValues(alpha: 0.72),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      FittedBox(
                                        fit: BoxFit.scaleDown,
                                        alignment: Alignment.centerLeft,
                                        child: HumaneCountUpInr(
                                          value: item.amount,
                                          style: const TextStyle(
                                            fontFamily: 'Space Grotesk',
                                            fontSize: 38,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: -1,
                                            color: Colors.white,
                                            height: 1.08,
                                            fontFeatures: <FontFeature>[
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 10,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white
                                              .withValues(alpha: 0.06),
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          border: Border.all(
                                            color: Colors.white
                                                .withValues(alpha: 0.10),
                                          ),
                                        ),
                                        child: Row(
                                          children: <Widget>[
                                            HumaneAvatar(
                                              name: item.customerName,
                                              size: 34,
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: <Widget>[
                                                  Text(
                                                    item.customerName,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontFamily:
                                                          'Space Grotesk',
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                  Text(
                                                    '${item.collectionNumber} · ${item.customerNumber}',
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontFamily: 'Inter',
                                                      fontSize: 11.5,
                                                      color: Colors.white
                                                          .withValues(
                                                        alpha: 0.65,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              // Contextual humane status note
                              if (item.status ==
                                  PigmiCollectionStatus.pending) ...<Widget>[
                                const SizedBox(height: 14),
                                HumaneReveal(
                                  index: idx++,
                                  child: HumaneNote(
                                    emoji: '⏳',
                                    title: isCash
                                        ? 'Cash-in-Hand Requires Super Admin Approval'
                                        : 'Awaiting Branch Approval',
                                    message: isCash
                                        ? 'Cash-in-hand transactions require Super Admin approval. It is currently awaiting approval.'
                                        : 'Once your branch confirms this deposit, the official receipt will be ready to share.',
                                    tone: HumaneNoteTone.warning,
                                  ),
                                ),
                              ] else if (item.status ==
                                      PigmiCollectionStatus.rejected &&
                                  (item.rejectionReason ?? '')
                                      .isNotEmpty) ...<Widget>[
                                const SizedBox(height: 14),
                                HumaneReveal(
                                  index: idx++,
                                  child: HumaneNote(
                                    emoji: '⚠️',
                                    title: 'Branch flagged this deposit',
                                    message: item.rejectionReason!,
                                    tone: HumaneNoteTone.danger,
                                  ),
                                ),
                              ],

                              const SizedBox(height: 22),

                              // 2. Details Card
                              HumaneReveal(
                                index: idx++,
                                child: const HumaneSectionHeading(
                                  title: 'Payment details',
                                  subtitle: 'Reference numbers & account info',
                                ),
                              ),
                              const SizedBox(height: 12),
                              HumaneReveal(
                                index: idx++,
                                child: PigmiSurfaceCard(
                                  radius: 22,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 8,
                                  ),
                                  child: Column(children: rows),
                                ),
                              ),

                              if (item.screenshotUrl != null) ...<Widget>[
                                const SizedBox(height: 22),
                                HumaneReveal(
                                  index: idx++,
                                  child: const HumaneSectionHeading(
                                    title: 'Payment photo',
                                    subtitle: 'Tap the image to zoom in',
                                  ),
                                ),
                                const SizedBox(height: 12),
                                HumaneReveal(
                                  index: idx++,
                                  child: PigmiSurfaceCard(
                                    radius: 22,
                                    padding: const EdgeInsets.all(12),
                                    onTap: () => _showFullImage(
                                      context,
                                      item.screenshotUrl!,
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(14),
                                      child: Image.network(
                                        item.screenshotUrl!,
                                        height: 240,
                                        width: double.infinity,
                                        fit: BoxFit.contain,
                                        errorBuilder: (_, __, ___) => Padding(
                                          padding: const EdgeInsets.all(24),
                                          child: Text(
                                            'Unable to preview image',
                                            style: TextStyle(
                                              fontFamily: 'Inter',
                                              color: context.textMuted,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],

                              const SizedBox(height: 24),

                              // 3. Actions
                              HumaneReveal(
                                index: idx++,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: <Widget>[
                                    if (item.status ==
                                        PigmiCollectionStatus
                                            .verified) ...<Widget>[
                                      HumaneSoftButton(
                                        label: 'View & share receipt',
                                        icon: Icons.receipt_long_rounded,
                                        accent: true,
                                        height: 54,
                                        onTap: () => context.push(
                                          RouteNames.pigmiReceiptOf(item.id),
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                    ],
                                    if (item.status !=
                                        PigmiCollectionStatus.rejected)
                                      HumaneSoftButton(
                                        label: 'Email invoice to customer',
                                        icon: Icons.mark_email_read_outlined,
                                        height: 50,
                                        onTap: () => _showSendEmailDialog(
                                          context,
                                          ref,
                                          item,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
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

  List<Widget> _buildDetailRows(PigmiCollectionModel item, bool isCash) {
    final List<({String label, String value, Color? color, bool mono})>
        entries = <({String label, String value, Color? color, bool mono})>[
      (
        label: 'Pigmi account',
        value: item.pigmiAccountNumber,
        color: null,
        mono: true,
      ),
      (
        label: 'Collected on',
        value: item.collectionDate ?? '—',
        color: null,
        mono: false,
      ),
      (
        label: 'Paid via',
        value: isCash ? 'Cash handover' : 'UPI / Bank QR',
        color: null,
        mono: false,
      ),
      if (item.utrNumber.isNotEmpty)
        (
          label: 'Reference / UTR',
          value: item.utrNumber,
          color: null,
          mono: true,
        ),
      if (item.transactionDate != null && item.transactionDate!.isNotEmpty)
        (
          label: 'Txn Date / Time (IST)',
          value: (item.transactionTime != null &&
                  item.transactionTime!.isNotEmpty)
              ? '${item.transactionDate} · ${item.transactionTime}'
              : item.transactionDate!,
          color: null,
          mono: true,
        ),
      if (item.qrBankName != null && item.qrBankName!.isNotEmpty)
        (
          label: 'Bank',
          value: item.qrBankName!,
          color: null,
          mono: false,
        ),
      if (item.qrUpiId != null && item.qrUpiId!.isNotEmpty)
        (
          label: 'UPI ID',
          value: item.qrUpiId!,
          color: null,
          mono: false,
        ),
      if (item.receiptNumber != null && item.receiptNumber!.isNotEmpty)
        (
          label: 'Receipt #',
          value: item.receiptNumber!,
          color: null,
          mono: true,
        ),
      if (item.verifiedBy != null && item.verifiedBy!.isNotEmpty)
        (
          label: 'Confirmed by',
          value: item.verifiedBy!,
          color: null,
          mono: false,
        ),
      if (item.ledgerAfterBalance != null)
        (
          label: 'Balance after',
          value: InrFormatter.format(item.ledgerAfterBalance!),
          color: AppColors.success,
          mono: true,
        ),
      if (item.remarks != null && item.remarks!.isNotEmpty)
        (
          label: 'Notes',
          value: item.remarks!,
          color: null,
          mono: false,
        ),
      if (item.rejectionReason != null && item.rejectionReason!.isNotEmpty)
        (
          label: 'Branch note',
          value: item.rejectionReason!,
          color: AppColors.danger,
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

  void _showFullImage(BuildContext context, String url) {
    showDialog<void>(
      context: context,
      builder: (BuildContext ctx) => Dialog(
        backgroundColor: AppColors.ink,
        insetPadding: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        child: Stack(
          children: <Widget>[
            InteractiveViewer(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Image.network(url, fit: BoxFit.contain),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                onPressed: () => Navigator.of(ctx).pop(),
                icon: const Icon(Icons.close_rounded, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showSendEmailDialog(
    BuildContext context,
    WidgetRef ref,
    PigmiCollectionModel item,
  ) async {
    final TextEditingController emailController =
        TextEditingController(text: item.customerEmail ?? '');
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
                        'Email invoice',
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
                      'Send invoice #${item.collectionNumber} to ${item.customerName}:',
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
                              final bool ok = await ref
                                  .read(pigmiRepositoryProvider)
                                  .sendReceiptEmail(
                                    collectionId: item.id,
                                    email: email,
                                  );
                              if (!ok) {
                                await _launchFallbackEmail(email, item);
                              }
                            } catch (_) {
                              await _launchFallbackEmail(email, item);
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
                                        'Invoice sent to $email!',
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

  Future<void> _launchFallbackEmail(String email, PigmiCollectionModel item) {
    return UrlLauncherHelper.email(
      email,
      subject: 'Pristine Agro - Collection Invoice #${item.collectionNumber}',
      body: 'Dear ${item.customerName},\n\n'
          'Please find your collection invoice details below:\n'
          'Collection #: ${item.collectionNumber}\n'
          'Amount: ${InrFormatter.format(item.amount)}\n'
          'Ref: ${item.utrNumber}\n'
          'Date: ${item.collectionDate ?? "N/A"}\n\n'
          'Thank you for choosing Pristine Agro Co-Op Society.',
    );
  }
}
