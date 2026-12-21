import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/utils/inr_formatter.dart';
import 'package:multicred_agent/core/utils/url_launcher_helper.dart';
import 'package:multicred_agent/features/profile/providers/profile_mutation_notifier.dart';
import 'package:multicred_agent/features/shares/data/models/share_models.dart';

class AgentShareCardSection extends ConsumerWidget {
  const AgentShareCardSection({required this.isDark, super.key});

  final bool isDark;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<ShareProfileCardBundle?> bundleAsync =
        ref.watch(profileShareCardProvider);
    final Color cardBg = isDark ? const Color(0xFF101815) : AppColors.surface;
    final Color cardBorder = isDark ? const Color(0xFF1C2722) : AppColors.border;
    final Color primaryText = isDark ? Colors.white : AppColors.ink;
    final Color mutedText = isDark ? const Color(0xFF9AA8A2) : AppColors.muted;

    return bundleAsync.when(
      loading: () => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: cardBorder),
        ),
        child: const Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              color: AppColors.accentLime,
            ),
          ),
        ),
      ),
      error: (Object err, StackTrace st) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: cardBorder),
        ),
        child: Row(
          children: <Widget>[
            const Icon(Icons.pie_chart_outline_rounded,
                color: AppColors.warning),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Could not load Share Card.',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  color: primaryText,
                ),
              ),
            ),
            TextButton(
              onPressed: () => ref.invalidate(profileShareCardProvider),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
      data: (ShareProfileCardBundle? bundle) {
        if (bundle == null) {
          return const SizedBox.shrink();
        }
        final ShareCardModel card = bundle.shareCard;
        final List<ShareProfileInvoiceItem> invoices = bundle.invoices;
        final DateFormat dateFmt = DateFormat('dd MMM yyyy');

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // Digital Share Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[Color(0xFF0A2417), AppColors.ink],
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
                      const Expanded(
                        child: Row(
                          children: <Widget>[
                            Icon(
                              Icons.verified_outlined,
                              color: AppColors.accentLime,
                              size: 18,
                            ),
                            SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'EQUITY SHARE CARD',
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: 'Space Grotesk',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.6,
                                  color: AppColors.accentLime,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: card.hasShareAccount
                              ? AppColors.accentLime
                              : Colors.white12,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          card.status.replaceAll('_', ' '),
                          style: TextStyle(
                            fontFamily: 'Space Grotesk',
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: card.hasShareAccount
                                ? AppColors.ink
                                : Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'ALLOTTED SHARES',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.5,
                                color: Colors.white.withValues(alpha: 0.7),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${card.totalShares} sh',
                              style: const TextStyle(
                                fontFamily: 'Space Grotesk',
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: <Widget>[
                            Text(
                              'SHARE CAPITAL',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.5,
                                color: Colors.white.withValues(alpha: 0.7),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              InrFormatter.format(card.totalShareCapital),
                              style: const TextStyle(
                                fontFamily: 'Space Grotesk',
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: AppColors.accentLime,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.07),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: <Widget>[
                        _DarkMetricRow(
                          label: 'Share A/C No.',
                          value: card.shareAccountNumber ?? 'Not yet allotted',
                        ),
                        const SizedBox(height: 4),
                        _DarkMetricRow(
                          label: 'Latest Certificate',
                          value: card.latestCertificateNumber ?? '—',
                        ),
                        if (card.distinctiveRanges.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 4),
                          _DarkMetricRow(
                            label: 'Distinctive Nos.',
                            value: card.distinctiveRanges.join(', '),
                          ),
                        ],
                        if (card.pendingPurchasesCount > 0) ...<Widget>[
                          const SizedBox(height: 4),
                          _DarkMetricRow(
                            label: 'Pending Approval',
                            value: '${card.pendingPurchasesCount} order(s)',
                            highlight: true,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => context.push(RouteNames.shares),
                          icon: const Icon(Icons.pie_chart_outline_rounded,
                              size: 16),
                          label: const Text('My Shares'),
                          style: OutlinedButton.styleFrom(
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.12),
                            foregroundColor: Colors.white,
                            side: BorderSide(
                              color: Colors.white.withValues(alpha: 0.35),
                            ),
                            minimumSize: const Size(0, 44),
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            textStyle: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () =>
                              context.push(RouteNames.sharesPurchase),
                          icon: const Icon(Icons.add_circle_outline_rounded,
                              size: 16),
                          label: Text(
                            card.hasShareAccount
                                ? 'Buy Shares'
                                : 'Buy Initial (Min 5)',
                            overflow: TextOverflow.ellipsis,
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.accentLime,
                            foregroundColor: AppColors.ink,
                            elevation: 0,
                            minimumSize: const Size(0, 44),
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            textStyle: const TextStyle(
                              fontFamily: 'Space Grotesk',
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (card.cardUrl != null && card.cardUrl!.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            UrlLauncherHelper.openExternal(card.cardUrl!),
                        icon: const Icon(Icons.print_rounded, size: 16),
                        label: const Text('Print Share Card'),
                        style: OutlinedButton.styleFrom(
                          backgroundColor:
                              Colors.white.withValues(alpha: 0.12),
                          foregroundColor: AppColors.accentLime,
                          side: BorderSide(
                            color: AppColors.accentLime.withValues(alpha: 0.5),
                          ),
                          minimumSize: const Size(0, 44),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          textStyle: const TextStyle(
                            fontFamily: 'Space Grotesk',
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Approved Share Invoices & Certificates Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: cardBorder, width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Expanded(
                        child: Row(
                          children: <Widget>[
                            Icon(Icons.receipt_long_rounded,
                                color: primaryText, size: 18),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                'Approved Share Invoices',
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: 'Space Grotesk',
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: primaryText,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.accentLime.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${invoices.length}',
                          style: TextStyle(
                            fontFamily: 'Space Grotesk',
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: primaryText,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Official invoices and share certificates issued after Super Admin approval.',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 11,
                      color: mutedText,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (invoices.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF0B1310) : AppColors.bg,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        'No approved share invoices yet. Complete a share purchase to receive your official email invoice, certificate, and share card.',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          color: mutedText,
                        ),
                      ),
                    )
                  else
                    ...invoices.map(
                      (ShareProfileInvoiceItem item) => Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF0B1310) : AppColors.bg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: cardBorder),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    item.invoiceNumber,
                                    style: TextStyle(
                                      fontFamily: 'Space Grotesk',
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: primaryText,
                                    ),
                                  ),
                                ),
                                Text(
                                  InrFormatter.format(item.amount),
                                  style: const TextStyle(
                                    fontFamily: 'Space Grotesk',
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.success,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${item.sharesCount} shares (${item.purchaseType})'
                              '${item.distinctiveRange != null ? ' • Nos. ${item.distinctiveRange}' : ''}'
                              '${item.approvedAt != null ? ' • ${dateFmt.format(item.approvedAt!.toLocal())}' : ''}',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 11.5,
                                color: mutedText,
                              ),
                            ),
                            if (item.certificateNumber != null) ...<Widget>[
                              const SizedBox(height: 2),
                              Text(
                                'Cert: ${item.certificateNumber}',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: primaryText,
                                ),
                              ),
                            ],
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: <Widget>[
                                OutlinedButton.icon(
                                  onPressed: () => context.push(
                                    RouteNames.shareInvoiceOf(
                                        item.transactionId),
                                  ),
                                  icon: const Icon(Icons.description_outlined,
                                      size: 14),
                                  label: const Text('View Invoice'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: primaryText,
                                    side: BorderSide(color: cardBorder),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 6),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    textStyle: const TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                if (item.certificateNumber != null)
                                  ElevatedButton.icon(
                                    onPressed: () => context.push(
                                      RouteNames.shareCertificateOf(
                                          item.transactionId),
                                    ),
                                    icon: const Icon(
                                        Icons.workspace_premium_rounded,
                                        size: 14),
                                    label: const Text('Certificate'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.ink,
                                      foregroundColor: AppColors.accentLime,
                                      elevation: 0,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 6),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      textStyle: const TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                if (item.printableInvoiceUrl != null &&
                                    item.printableInvoiceUrl!.isNotEmpty)
                                  IconButton(
                                    tooltip: 'Print Invoice',
                                    onPressed: () =>
                                        UrlLauncherHelper.openExternal(
                                      item.printableInvoiceUrl!,
                                    ),
                                    icon: Icon(Icons.print_rounded,
                                        size: 18, color: mutedText),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _DarkMetricRow extends StatelessWidget {
  const _DarkMetricRow({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 11.5,
            color: Colors.white.withValues(alpha: 0.7),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: highlight ? AppColors.warning : Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}
