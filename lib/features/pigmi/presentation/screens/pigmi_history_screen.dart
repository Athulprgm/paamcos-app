import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:multicred_agent/core/localization/app_localizations.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/theme_context.dart';
import 'package:multicred_agent/core/utils/inr_formatter.dart';
import 'package:multicred_agent/core/utils/nav_extensions.dart';
import 'package:multicred_agent/core/utils/responsive_layout.dart';
import 'package:multicred_agent/core/widgets/app_shimmer.dart';
import 'package:multicred_agent/core/widgets/empty_state_view.dart';
import 'package:multicred_agent/core/widgets/error_retry_view.dart';
import 'package:multicred_agent/core/widgets/humane_ui.dart';
import 'package:multicred_agent/features/pigmi/data/models/pigmi_models.dart';
import 'package:multicred_agent/features/pigmi/presentation/widgets/pigmi_ui_widgets.dart';
import 'package:multicred_agent/features/pigmi/providers/pigmi_provider.dart';

class PigmiHistoryScreen extends ConsumerStatefulWidget {
  const PigmiHistoryScreen({super.key, this.isRootTab = false});

  final bool isRootTab;

  @override
  ConsumerState<PigmiHistoryScreen> createState() => _PigmiHistoryScreenState();
}

class _PigmiHistoryScreenState extends ConsumerState<PigmiHistoryScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _humanStatusLabel(BuildContext context, PigmiCollectionStatus status) {
    return switch (status) {
      PigmiCollectionStatus.verified => context.bi('Confirmed', 'സ്ഥിരീകരിച്ചു'),
      PigmiCollectionStatus.pending => context.bi('Awaiting Approval', 'അംഗീകാരത്തിനായി കാത്തിരിക്കുന്നു'),
      PigmiCollectionStatus.rejected => context.bi('Needs attention', 'ശ്രദ്ധ ആവശ്യമാണ്'),
    };
  }

  IconData _statusIcon(PigmiCollectionStatus status) {
    return switch (status) {
      PigmiCollectionStatus.verified => Icons.task_alt_rounded,
      PigmiCollectionStatus.pending => Icons.hourglass_top_rounded,
      PigmiCollectionStatus.rejected => Icons.error_outline_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    final PigmiCollectionStatus? selectedStatus =
        ref.watch(pigmiHistoryStatusFilterProvider);
    final String? selectedMethod =
        ref.watch(pigmiHistoryPaymentMethodProvider);
    final AsyncValue<PigmiCollectionsPageResult> collectionsAsync =
        ref.watch(pigmiCollectionsProvider);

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
                  // Top Bar
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                    child: Row(
                      children: <Widget>[
                        if (!widget.isRootTab) ...<Widget>[
                          PigmiHeaderIconButton(
                            icon: Icons.arrow_back_ios_new_rounded,
                            tooltip: 'Back',
                            onTap: () => context.safePop(RouteNames.pigmi),
                          ),
                          const SizedBox(width: 12),
                        ],
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                context.bi(
                                  'Your collection history',
                                  'നിങ്ങളുടെ ശേഖരണ ചരിത്രം',
                                ),
                                style: TextStyle(
                                  fontFamily: 'Space Grotesk',
                                  color: context.textPrimary,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.4,
                                  fontSize: 22,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                context.bi(
                                  'Every deposit you have collected & its status',
                                  'നിങ്ങൾ ശേഖരിച്ച എല്ലാ നിക്ഷേപങ്ങളും അവയുടെ സ്റ്റാറ്റസും',
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 12.5,
                                  color: context.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Search & Filter Pills
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 6, 20, 10),
                    child: Column(
                      children: <Widget>[
                        PigmiSearchBar(
                          controller: _searchController,
                          hintText: context.bi(
                            'Find by customer, receipt or reference',
                            'ഉപഭോക്താവ്, രസീത് അല്ലെങ്കിൽ റഫറൻസ് തിരയുക',
                          ),
                          onChanged: (String val) {
                            setState(() {});
                            ref
                                .read(pigmiHistorySearchProvider.notifier)
                                .state = val;
                          },
                          onClear: () {
                            _searchController.clear();
                            setState(() {});
                            ref
                                .read(pigmiHistorySearchProvider.notifier)
                                .state = '';
                          },
                        ),
                        const SizedBox(height: 12),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          child: Row(
                            children: <Widget>[
                              HumaneFilterChip(
                                label: context.tr('all'),
                                icon: Icons.apps_rounded,
                                selected: selectedStatus == null,
                                onTap: () => ref
                                    .read(
                                      pigmiHistoryStatusFilterProvider.notifier,
                                    )
                                    .state = null,
                              ),
                              ...PigmiCollectionStatus.values.map(
                                (PigmiCollectionStatus s) => HumaneFilterChip(
                                  label: _humanStatusLabel(context, s),
                                  icon: _statusIcon(s),
                                  selected: selectedStatus == s,
                                  onTap: () => ref
                                      .read(
                                        pigmiHistoryStatusFilterProvider
                                            .notifier,
                                      )
                                      .state = s,
                                ),
                              ),
                              HumaneFilterChip(
                                label: 'UPI',
                                icon: Icons.bolt_rounded,
                                selected: selectedMethod == 'UPI_QR',
                                onTap: () => ref
                                    .read(
                                      pigmiHistoryPaymentMethodProvider
                                          .notifier,
                                    )
                                    .state = selectedMethod == 'UPI_QR'
                                        ? null
                                        : 'UPI_QR',
                              ),
                              HumaneFilterChip(
                                label: 'Cash',
                                icon: Icons.payments_outlined,
                                selected: selectedMethod == 'CASH',
                                onTap: () => ref
                                    .read(
                                      pigmiHistoryPaymentMethodProvider
                                          .notifier,
                                    )
                                    .state = selectedMethod == 'CASH'
                                        ? null
                                        : 'CASH',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Body List
                  Expanded(
                    child: collectionsAsync.when(
                      loading: () => const DetailPageSkeleton(),
                      error: (Object err, _) => ErrorRetryView(
                        title: 'Could not load your history',
                        error: err,
                        onRetry: () => ref.invalidate(pigmiCollectionsProvider),
                      ),
                      data: (PigmiCollectionsPageResult page) {
                        return RefreshIndicator(
                          color: AppColors.ink,
                          backgroundColor: AppColors.accentLime,
                          onRefresh: () async {
                            ref.invalidate(pigmiCollectionsProvider);
                          },
                          child: ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(
                              parent: BouncingScrollPhysics(),
                            ),
                            padding: EdgeInsets.fromLTRB(
                              20,
                              4,
                              20,
                              widget.isRootTab ? 110 : 36,
                            ),
                            itemCount:
                                page.items.isEmpty ? 2 : page.items.length + 1,
                            itemBuilder: (BuildContext context, int index) {
                              if (index == 0) {
                                return HumaneReveal(
                                  index: 0,
                                  child: _HistorySummaryHero(
                                    summary: page.summary,
                                    totalShown: page.items.length,
                                  ),
                                );
                              }
                              if (page.items.isEmpty) {
                                return const Padding(
                                  padding: EdgeInsets.only(top: 28),
                                  child: EmptyStateView(
                                    icon: Icons.receipt_long_outlined,
                                    title: 'No collections match yet',
                                    message:
                                        'Once you collect a deposit, it will show up right here with its verification status.',
                                  ),
                                );
                              }
                              final PigmiCollectionModel item =
                                  page.items[index - 1];
                              return HumaneReveal(
                                index: math.min(index, 8),
                                child: _HistoryCollectionCard(item: item),
                              );
                            },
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

class _HistorySummaryHero extends StatelessWidget {
  const _HistorySummaryHero({
    required this.summary,
    required this.totalShown,
  });

  final PigmiHistorySummaryModel summary;
  final int totalShown;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: HumaneHeroSurface(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                HumaneGlassPill(
                  icon: Icons.calendar_today_rounded,
                  label: HumaneCopy.shortDate(),
                ),
                const SizedBox(width: 8),
                HumaneGlassPill(
                  icon: Icons.receipt_long_rounded,
                  label: totalShown == 1
                      ? '1 record shown'
                      : '$totalShown records shown',
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Collected today',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Colors.white.withValues(alpha: 0.68),
                        ),
                      ),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: HumaneCountUpInr(
                          value: summary.todayAmount,
                          style: const TextStyle(
                            fontFamily: 'Space Grotesk',
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.6,
                            color: Colors.white,
                            fontFeatures: <FontFeature>[
                              FontFeature.tabularFigures(),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 1,
                  height: 40,
                  margin: const EdgeInsets.symmetric(horizontal: 14),
                  color: Colors.white.withValues(alpha: 0.14),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Saved this month',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Colors.white.withValues(alpha: 0.68),
                        ),
                      ),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: HumaneCountUpInr(
                          value: summary.monthAmount,
                          style: const TextStyle(
                            fontFamily: 'Space Grotesk',
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.6,
                            color: AppColors.accentLime,
                            fontFeatures: <FontFeature>[
                              FontFeature.tabularFigures(),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.10),
                ),
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Row(
                      children: <Widget>[
                        Icon(
                          Icons.payments_outlined,
                          size: 14,
                          color: Colors.white.withValues(alpha: 0.65),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Cash ',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            color: Colors.white.withValues(alpha: 0.68),
                          ),
                        ),
                        Flexible(
                          child: Text(
                            InrFormatter.formatWhole(summary.cashAmount),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Space Grotesk',
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              fontFeatures: <FontFeature>[
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 18,
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    color: Colors.white.withValues(alpha: 0.14),
                  ),
                  Expanded(
                    child: Row(
                      children: <Widget>[
                        Icon(
                          Icons.bolt_rounded,
                          size: 14,
                          color: AppColors.accentLime.withValues(alpha: 0.85),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'UPI ',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            color: Colors.white.withValues(alpha: 0.68),
                          ),
                        ),
                        Flexible(
                          child: Text(
                            InrFormatter.formatWhole(summary.upiAmount),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Space Grotesk',
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              fontFeatures: <FontFeature>[
                                FontFeature.tabularFigures(),
                              ],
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
    );
  }
}

class _HistoryCollectionCard extends StatelessWidget {
  const _HistoryCollectionCard({required this.item});

  final PigmiCollectionModel item;

  String get _friendlyStatus {
    return switch (item.status) {
      PigmiCollectionStatus.verified => 'Confirmed',
      PigmiCollectionStatus.pending =>
        item.paymentMethod.toUpperCase() == 'CASH'
            ? 'Awaiting Super Admin Approval'
            : 'Awaiting Approval',
      PigmiCollectionStatus.rejected => 'Needs attention',
    };
  }

  IconData? get _statusAvatarIcon {
    return switch (item.status) {
      PigmiCollectionStatus.verified => Icons.check_rounded,
      PigmiCollectionStatus.pending => Icons.schedule_rounded,
      PigmiCollectionStatus.rejected => Icons.priority_high_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    final bool isCash = item.paymentMethod.toUpperCase() == 'CASH';
    final bool isVerified = item.status == PigmiCollectionStatus.verified;

    return PigmiSurfaceCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      radius: 22,
      borderColor: item.status == PigmiCollectionStatus.rejected
          ? AppColors.danger.withValues(alpha: 0.35)
          : null,
      onTap: () => context.push(RouteNames.pigmiCollectionOf(item.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              HumaneAvatar(
                name: item.customerName,
                size: 44,
                statusColor: item.status.color,
                statusIcon: _statusAvatarIcon,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      item.customerName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Space Grotesk',
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                        color: context.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      item.utrNumber.isNotEmpty
                          ? '${item.collectionNumber} · Ref ${item.utrNumber}'
                          : '${item.collectionNumber} · ${item.collectionDate ?? ''}',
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text(
                    InrFormatter.format(item.amount),
                    style: TextStyle(
                      fontFamily: 'Space Grotesk',
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color:
                          isVerified ? AppColors.success : context.textPrimary,
                      fontFeatures: const <FontFeature>[
                        FontFeature.tabularFigures(),
                      ],
                    ),
                  ),
                  if (item.collectionDate != null &&
                      item.collectionDate!.isNotEmpty)
                    Text(
                      item.collectionDate!,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        color: context.textMuted,
                      ),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              PigmiStatusPill(
                label: _friendlyStatus,
                color: item.status.color,
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: context.isDark
                      ? Colors.white.withValues(alpha: 0.06)
                      : AppColors.bg,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: context.cardBorderColor),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      isCash ? Icons.payments_outlined : Icons.bolt_rounded,
                      size: 11.5,
                      color: context.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      isCash ? 'Cash' : 'UPI',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: context.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              if (isVerified)
                HumanePressable(
                  onTap: () =>
                      context.push(RouteNames.pigmiReceiptOf(item.id)),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: context.isDark
                          ? AppColors.accentLime
                          : AppColors.ink,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          Icons.receipt_outlined,
                          size: 13,
                          color: context.isDark
                              ? AppColors.ink
                              : AppColors.accentLime,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'Receipt',
                          style: TextStyle(
                            fontFamily: 'Space Grotesk',
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: context.isDark
                                ? AppColors.ink
                                : AppColors.accentLime,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          if (item.status == PigmiCollectionStatus.rejected &&
              item.rejectionReason != null) ...<Widget>[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: AppColors.danger.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.danger.withValues(alpha: 0.22),
                ),
              ),
              child: Text(
                'Branch note: ${item.rejectionReason}',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.danger,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
