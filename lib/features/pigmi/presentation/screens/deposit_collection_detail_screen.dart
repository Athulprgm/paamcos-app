import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/theme_context.dart';
import 'package:multicred_agent/core/utils/nav_extensions.dart';
import 'package:multicred_agent/core/utils/responsive_layout.dart';
import 'package:multicred_agent/core/widgets/app_shimmer.dart';
import 'package:multicred_agent/core/widgets/error_retry_view.dart';
import 'package:multicred_agent/core/widgets/humane_ui.dart';
import 'package:multicred_agent/features/pigmi/data/models/pigmi_models.dart';
import 'package:multicred_agent/features/pigmi/presentation/widgets/pigmi_ui_widgets.dart';
import 'package:multicred_agent/features/pigmi/providers/pigmi_provider.dart';

/// Post-submission summary and detail view for a deposit collection,
/// matching the Daily Collection summary flow ([PigmiCollectionDetailScreen]).
class DepositCollectionDetailScreen extends ConsumerWidget {
  const DepositCollectionDetailScreen({
    super.key,
    required this.collectionId,
    this.initialSubmission,
  });

  final int collectionId;
  final DepositCollectionSubmissionModel? initialSubmission;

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
    final DepositCollectionSubmissionModel? cached = initialSubmission;

    if (cached != null && cached.id == collectionId) {
      return _buildScaffold(context, ref, AsyncValue.data(cached));
    }

    final AsyncValue<List<DepositCollectionSubmissionModel>> historyAsync =
        ref.watch(depositCollectionHistoryProvider);

    final AsyncValue<DepositCollectionSubmissionModel> resolvedAsync =
        historyAsync.whenData((List<DepositCollectionSubmissionModel> items) {
      for (final DepositCollectionSubmissionModel item in items) {
        if (item.id == collectionId) return item;
      }
      throw StateError('Deposit collection #$collectionId not found.');
    });

    return _buildScaffold(context, ref, resolvedAsync);
  }

  Widget _buildScaffold(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<DepositCollectionSubmissionModel> itemAsync,
  ) {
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
                              context.safePop(RouteNames.pigmiDeposits),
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
                    child: itemAsync.when(
                      loading: () => const DetailPageSkeleton(),
                      error: (Object err, _) => ErrorRetryView(
                        title: 'Could not load this collection',
                        error: err,
                        onRetry: () =>
                            ref.invalidate(depositCollectionHistoryProvider),
                      ),
                      data: (DepositCollectionSubmissionModel item) {
                        final bool isCash =
                            item.paymentMethod.toUpperCase() == 'CASH';
                        final List<Widget> rows = _buildDetailRows(item, isCash);
                        int idx = 0;

                        return RefreshIndicator(
                          color: AppColors.ink,
                          backgroundColor: AppColors.accentLime,
                          onRefresh: () async {
                            ref.invalidate(depositCollectionHistoryProvider);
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
                                                    '${item.collectionNumber} · ${item.customerNumber.isNotEmpty ? item.customerNumber : item.depositNumber}',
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

                              if (item.screenshotUrl != null &&
                                  item.screenshotUrl!.isNotEmpty) ...<Widget>[
                                const SizedBox(height: 22),
                                HumaneReveal(
                                  index: idx++,
                                  child: const HumaneSectionHeading(
                                    title: 'Payment photo',
                                    subtitle: 'Captured UPI evidence',
                                  ),
                                ),
                                const SizedBox(height: 12),
                                HumaneReveal(
                                  index: idx++,
                                  child: PigmiSurfaceCard(
                                    radius: 22,
                                    padding: const EdgeInsets.all(12),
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
                                    if (item.status !=
                                        PigmiCollectionStatus
                                            .rejected) ...<Widget>[
                                      HumaneSoftButton(
                                        label: item.status ==
                                                PigmiCollectionStatus.verified
                                            ? 'View & share receipt'
                                            : 'View acknowledgment & share',
                                        icon: Icons.receipt_long_rounded,
                                        accent: true,
                                        height: 54,
                                        onTap: () => context.push(
                                          RouteNames.pigmiDepositReceiptOf(
                                            item.id,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                    ],
                                    HumaneSoftButton(
                                      label: 'Collect another deposit',
                                      icon: Icons.add_circle_outline_rounded,
                                      height: 50,
                                      onTap: () => context.pushReplacement(
                                        RouteNames.pigmiDepositCollection,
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

  List<Widget> _buildDetailRows(
    DepositCollectionSubmissionModel item,
    bool isCash,
  ) {
    final List<({String label, String value, Color? color, bool mono})>
        entries = <({String label, String value, Color? color, bool mono})>[
      (
        label: 'Deposit account',
        value: item.depositNumber,
        color: null,
        mono: true,
      ),
      (
        label: 'Scheme',
        value: item.schemeName,
        color: null,
        mono: false,
      ),
      (
        label: 'Collection mode',
        value: item.collectionMode,
        color: null,
        mono: false,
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
      if (item.receiptNumber != null && item.receiptNumber!.isNotEmpty)
        (
          label: 'Receipt #',
          value: item.receiptNumber!,
          color: null,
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
}
