import 'dart:math' as math;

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
import 'package:multicred_agent/core/widgets/empty_state_view.dart';
import 'package:multicred_agent/core/widgets/error_retry_view.dart';
import 'package:multicred_agent/core/widgets/humane_ui.dart';
import 'package:multicred_agent/features/pigmi/data/models/pigmi_models.dart';
import 'package:multicred_agent/features/pigmi/presentation/widgets/pigmi_ui_widgets.dart';
import 'package:multicred_agent/features/pigmi/providers/pigmi_provider.dart';

class PigmiCustomerDetailScreen extends ConsumerWidget {
  const PigmiCustomerDetailScreen({super.key, required this.customerId});

  final int customerId;

  String _friendlyColStatus(PigmiCollectionStatus status, String paymentMethod) {
    return switch (status) {
      PigmiCollectionStatus.verified => 'Confirmed',
      PigmiCollectionStatus.pending =>
        paymentMethod.toUpperCase() == 'CASH'
            ? 'Awaiting Super Admin Approval'
            : 'Awaiting Approval',
      PigmiCollectionStatus.rejected => 'Needs attention',
    };
  }

  String _lastVisitText(PigmiCustomerModel c) {
    final int? d = c.daysSinceLastCollection;
    if (c.collectedToday) return 'Paid today';
    if (d == null) return 'No visits yet';
    if (d <= 0) return 'Visited today';
    if (d == 1) return 'Last visit yesterday';
    return 'Last visit $d days ago';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<PigmiCustomerDetailModel> detailAsync =
        ref.watch(pigmiCustomerDetailProvider(customerId));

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
                          onTap: () => context.safePop(RouteNames.pigmi),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'Saver profile',
                                style: TextStyle(
                                  fontFamily: 'Space Grotesk',
                                  color: context.textPrimary,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.4,
                                  fontSize: 21,
                                ),
                              ),
                              Text(
                                'Savings progress & visit history',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 12,
                                  color: context.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        PigmiHeaderIconButton(
                          icon: Icons.edit_outlined,
                          tooltip: 'Edit customer',
                          onTap: () => context
                              .push(RouteNames.pigmiCustomerEditOf(customerId)),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: detailAsync.when(
                      loading: () => const DetailPageSkeleton(),
                      error: (Object err, _) => ErrorRetryView(
                        title: 'Could not load customer details',
                        error: err,
                        onRetry: () => ref.invalidate(
                          pigmiCustomerDetailProvider(customerId),
                        ),
                      ),
                      data: (PigmiCustomerDetailModel detail) {
                        final PigmiCustomerModel c = detail.customer;
                        final bool canCollect =
                            c.availableCollectableBalance > 0 ||
                                c.targetAmount <= 0;
                        final double targetProgress = c.targetAmount > 0
                            ? (c.totalVerifiedDeposits / c.targetAmount)
                                .clamp(0.0, 1.0)
                            : 0.0;
                        final bool hasExtraInfo =
                            (c.dailyExpectedAmount != null &&
                                    c.dailyExpectedAmount! > 0) ||
                                (c.email != null && c.email!.isNotEmpty) ||
                                (c.address != null && c.address!.isNotEmpty) ||
                                c.pendingAmount > 0;
                        int idx = 0;

                        return RefreshIndicator(
                          color: AppColors.ink,
                          backgroundColor: AppColors.accentLime,
                          onRefresh: () async {
                            ref.invalidate(
                              pigmiCustomerDetailProvider(customerId),
                            );
                          },
                          child: ListView(
                            padding: const EdgeInsets.fromLTRB(20, 14, 20, 44),
                            physics: const AlwaysScrollableScrollPhysics(
                              parent: BouncingScrollPhysics(),
                            ),
                            children: <Widget>[
                              // 1. Calm Hero Customer Card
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
                                          HumaneAvatar(
                                            name: c.name,
                                            size: 50,
                                            statusColor: c.collectedToday
                                                ? AppColors.success
                                                : c.missedToday
                                                    ? AppColors.warning
                                                    : null,
                                            statusIcon: c.collectedToday
                                                ? Icons.check_rounded
                                                : null,
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: <Widget>[
                                                Text(
                                                  c.name,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontFamily: 'Space Grotesk',
                                                    fontSize: 20,
                                                    fontWeight: FontWeight.w700,
                                                    letterSpacing: -0.3,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                                const SizedBox(height: 3),
                                                Text(
                                                  '${_lastVisitText(c)} · ${c.pigmiAccountNumber}',
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontFamily: 'Inter',
                                                    fontSize: 12,
                                                    color: Colors.white
                                                        .withValues(
                                                      alpha: 0.72,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          HumaneGlassPill(
                                            label: c.collectedToday
                                                ? 'Paid today'
                                                : c.missedToday
                                                    ? 'Waiting'
                                                    : c.status,
                                            dotColor: c.collectedToday
                                                ? AppColors.accentLime
                                                : c.missedToday
                                                    ? AppColors.warning
                                                    : Colors.white54,
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 18),

                                      // Saved & Still to save strip
                                      Container(
                                        padding: const EdgeInsets.all(14),
                                        decoration: BoxDecoration(
                                          color: Colors.white
                                              .withValues(alpha: 0.06),
                                          borderRadius:
                                              BorderRadius.circular(18),
                                          border: Border.all(
                                            color: Colors.white
                                                .withValues(alpha: 0.10),
                                          ),
                                        ),
                                        child: Row(
                                          children: <Widget>[
                                            Expanded(
                                              child: _DarkStat(
                                                label: 'Saved so far',
                                                value: InrFormatter.format(
                                                  c.totalVerifiedDeposits,
                                                ),
                                                highlight: true,
                                              ),
                                            ),
                                            Container(
                                              width: 1,
                                              height: 34,
                                              margin:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 12,
                                              ),
                                              color: Colors.white
                                                  .withValues(alpha: 0.14),
                                            ),
                                            Expanded(
                                              child: _DarkStat(
                                                label: c.targetAmount > 0
                                                    ? 'Still to save'
                                                    : 'Saves daily',
                                                value: c.targetAmount > 0
                                                    ? InrFormatter.format(
                                                        c.outstandingBalance,
                                                      )
                                                    : (c.dailyExpectedAmount !=
                                                            null
                                                        ? InrFormatter.format(
                                                            c.dailyExpectedAmount!,
                                                          )
                                                        : 'Flexible'),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),

                                      if (c.targetAmount > 0) ...<Widget>[
                                        const SizedBox(height: 16),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: <Widget>[
                                            Text(
                                              'Goal progress',
                                              style: TextStyle(
                                                fontFamily: 'Inter',
                                                fontSize: 12,
                                                color: Colors.white
                                                    .withValues(alpha: 0.72),
                                              ),
                                            ),
                                            Text(
                                              '${(targetProgress * 100).toStringAsFixed(0)}% of ${InrFormatter.formatWhole(c.targetAmount)}',
                                              style: const TextStyle(
                                                fontFamily: 'Space Grotesk',
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.accentLime,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 7),
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(999),
                                          child: TweenAnimationBuilder<double>(
                                            tween: Tween<double>(
                                              begin: 0,
                                              end: targetProgress,
                                            ),
                                            duration: const Duration(
                                              milliseconds: 900,
                                            ),
                                            curve: Curves.easeOutCubic,
                                            builder: (BuildContext context,
                                                    double v, _) =>
                                                LinearProgressIndicator(
                                              value: v,
                                              minHeight: 7,
                                              backgroundColor: Colors.white
                                                  .withValues(alpha: 0.14),
                                              valueColor:
                                                  const AlwaysStoppedAnimation<
                                                      Color>(
                                                AppColors.accentLime,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],

                                      const SizedBox(height: 18),

                                      // Primary Collect + Quick Call/WhatsApp
                                      HumaneSoftButton(
                                        label: c.collectedToday
                                            ? 'Collected today'
                                            : 'Collect from ${c.name}',
                                        icon: c.collectedToday
                                            ? Icons.check_circle_rounded
                                            : Icons.qr_code_2_rounded,
                                        accent: !c.collectedToday,
                                        height: 52,
                                        onTap: (canCollect && !c.collectedToday)
                                            ? () => context.push(
                                                  '${RouteNames.pigmiCollect}?accountId=${c.pigmiCustomerAccountId}',
                                                )
                                            : null,
                                      ),
                                      const SizedBox(height: 10),
                                      Row(
                                        children: <Widget>[
                                          Expanded(
                                            child: _HeroActionChip(
                                              icon: Icons.call_outlined,
                                              label: 'Call',
                                              onTap: () =>
                                                  UrlLauncherHelper.call(
                                                c.mobile,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: _HeroActionChip(
                                              icon: Icons.chat_bubble_outline_rounded,
                                              label: 'WhatsApp',
                                              onTap: () =>
                                                  UrlLauncherHelper.whatsapp(
                                                c.mobile,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              if (hasExtraInfo) ...<Widget>[
                                const SizedBox(height: 16),
                                HumaneReveal(
                                  index: idx++,
                                  child: PigmiSurfaceCard(
                                    radius: 22,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 18,
                                      vertical: 8,
                                    ),
                                    child: Column(
                                      children: <Widget>[
                                        PigmiDetailRow(
                                          label: 'Customer ID',
                                          value: c.customerNumber,
                                          isMono: true,
                                        ),
                                        PigmiDetailRow(
                                          label: 'Phone',
                                          value: c.mobile,
                                          isMono: true,
                                        ),
                                        if (c.dailyExpectedAmount != null &&
                                            c.dailyExpectedAmount! > 0)
                                          PigmiDetailRow(
                                            label: 'Usual daily saving',
                                            value: InrFormatter.format(
                                              c.dailyExpectedAmount!,
                                            ),
                                            isMono: true,
                                          ),
                                        if (c.pendingAmount > 0)
                                          PigmiDetailRow(
                                            label: 'Being checked',
                                            value:
                                                '${InrFormatter.format(c.pendingAmount)} (${c.pendingCount})',
                                            valueColor: AppColors.warning,
                                            isMono: true,
                                          ),
                                        if (c.email != null &&
                                            c.email!.isNotEmpty)
                                          PigmiDetailRow(
                                            label: 'Email',
                                            value: c.email!,
                                          ),
                                        if (c.address != null &&
                                            c.address!.isNotEmpty)
                                          PigmiDetailRow(
                                            label: 'Address',
                                            value: c.pinCode != null &&
                                                    c.pinCode!.isNotEmpty
                                                ? '${c.address!}, ${c.pinCode!}'
                                                : c.address!,
                                            showDivider: false,
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],

                              const SizedBox(height: 26),

                              // 2. Confirmed Savings Passbook
                              HumaneReveal(
                                index: idx++,
                                child: HumaneSectionHeading(
                                  title: 'Confirmed savings',
                                  subtitle: detail.ledger.isEmpty
                                      ? 'Passbook entries will appear here'
                                      : '${detail.ledger.length} verified entries in their passbook',
                                ),
                              ),
                              const SizedBox(height: 12),
                              if (detail.ledger.isEmpty)
                                const EmptyStateView(
                                  icon: Icons.menu_book_outlined,
                                  title: 'No confirmed savings yet',
                                  message:
                                      'Once a deposit is checked by the branch, it shows up in this passbook.',
                                )
                              else
                                ...detail.ledger.asMap().entries.map(
                                  (MapEntry<int, PigmiLedgerEntryModel> e) {
                                    final PigmiLedgerEntryModel entry = e.value;
                                    return HumaneReveal(
                                      index: math.min(idx + e.key, 9),
                                      child: PigmiSurfaceCard(
                                        margin:
                                            const EdgeInsets.only(bottom: 10),
                                        padding: const EdgeInsets.all(15),
                                        radius: 20,
                                        child: Row(
                                          children: <Widget>[
                                            HumaneIconBadge(
                                              icon: Icons.south_west_rounded,
                                              bg: AppColors.success
                                                  .withValues(alpha: 0.12),
                                              fg: AppColors.success,
                                              size: 40,
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: <Widget>[
                                                  Text(
                                                    entry.receiptNumber,
                                                    style: TextStyle(
                                                      fontFamily:
                                                          'Space Grotesk',
                                                      fontSize: 14.5,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color:
                                                          context.textPrimary,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    entry.utrNumber.isNotEmpty
                                                        ? '${entry.collectionDate ?? ''} · Ref ${entry.utrNumber}'
                                                        : (entry.collectionDate ??
                                                            ''),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontFamily: 'Inter',
                                                      fontSize: 12,
                                                      color: context.textMuted,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.end,
                                              children: <Widget>[
                                                Text(
                                                  '+${InrFormatter.format(entry.amount)}',
                                                  style: const TextStyle(
                                                    fontFamily: 'Space Grotesk',
                                                    fontSize: 15.5,
                                                    fontWeight: FontWeight.w700,
                                                    color: AppColors.success,
                                                    fontFeatures: <FontFeature>[
                                                      FontFeature
                                                          .tabularFigures(),
                                                    ],
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  'Left: ${InrFormatter.format(entry.outstandingAfter)}',
                                                  style: TextStyle(
                                                    fontFamily: 'Inter',
                                                    fontSize: 11,
                                                    color:
                                                        context.textSecondary,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),

                              const SizedBox(height: 26),

                              // 3. All Collections
                              HumaneSectionHeading(
                                title: 'All visits & submissions',
                                subtitle:
                                    '${detail.collections.length} recorded collections',
                              ),
                              const SizedBox(height: 12),
                              if (detail.collections.isEmpty)
                                const EmptyStateView(
                                  icon: Icons.receipt_long_outlined,
                                  title: 'No collections yet',
                                  message:
                                      'Tap Collect above to record their first saving.',
                                )
                              else
                                ...detail.collections.map(
                                  (PigmiCollectionModel col) =>
                                      PigmiSurfaceCard(
                                    margin: const EdgeInsets.only(bottom: 10),
                                    padding: const EdgeInsets.all(15),
                                    radius: 20,
                                    onTap: () => context.push(
                                      RouteNames.pigmiCollectionOf(col.id),
                                    ),
                                    child: Row(
                                      children: <Widget>[
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: <Widget>[
                                              Text(
                                                InrFormatter.format(col.amount),
                                                style: TextStyle(
                                                  fontFamily: 'Space Grotesk',
                                                  fontSize: 16.5,
                                                  fontWeight: FontWeight.w700,
                                                  color: context.textPrimary,
                                                  fontFeatures: const <
                                                      FontFeature>[
                                                    FontFeature
                                                        .tabularFigures(),
                                                  ],
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                col.utrNumber.isNotEmpty
                                                    ? '${col.collectionNumber} · Ref ${col.utrNumber}'
                                                    : '${col.collectionNumber} · ${col.collectionDate ?? ''}',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontFamily: 'Inter',
                                                  fontSize: 12,
                                                  color: context.textMuted,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        PigmiStatusPill(
                                          label: _friendlyColStatus(col.status, col.paymentMethod),
                                          color: col.status.color,
                                        ),
                                        const SizedBox(width: 6),
                                        Icon(
                                          Icons.chevron_right_rounded,
                                          size: 20,
                                          color: context.textMuted,
                                        ),
                                      ],
                                    ),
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
}

class _HeroActionChip extends StatelessWidget {
  const _HeroActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return HumanePressable(
      onTap: onTap,
      child: Container(
        height: 42,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(icon, size: 16, color: Colors.white),
            const SizedBox(width: 7),
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DarkStat extends StatelessWidget {
  const _DarkStat({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
            color: Colors.white.withValues(alpha: 0.65),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: 'Space Grotesk',
            fontSize: 19,
            fontWeight: FontWeight.w700,
            color: highlight ? AppColors.accentLime : Colors.white,
            fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
