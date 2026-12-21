import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:multicred_agent/core/localization/app_localizations.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/theme_context.dart';
import 'package:multicred_agent/core/utils/inr_formatter.dart';
import 'package:multicred_agent/core/utils/responsive_layout.dart';
import 'package:multicred_agent/core/widgets/app_shimmer.dart';
import 'package:multicred_agent/core/widgets/error_retry_view.dart';
import 'package:multicred_agent/features/career/data/models/promotion_progress_model.dart';
import 'package:multicred_agent/features/career/data/models/promotion_request_result.dart';
import 'package:multicred_agent/features/career/providers/career_provider.dart';

/// Server-driven Rank Promotion Progress Dashboard.
/// Displays exact Laravel-calculated promotion targets, weightages,
/// FD/RD composition progress, personal vs downline contributions, and scheme breakdown.
class CareerScreen extends ConsumerWidget {
  const CareerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<PromotionProgressModel> progressAsync =
        ref.watch(promotionProgressProvider);
    final AsyncValue<void> requestState =
        ref.watch(promotionRequestNotifierProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: ResponsiveLayout.constrainWidth(
          context,
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      context.l10n.career,
                      style: TextStyle(
                        fontFamily: 'Space Grotesk',
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: context.textPrimary,
                      ),
                    ),
                    IconButton(
                      onPressed: () =>
                          context.push(RouteNames.careerStatement),
                      tooltip: context.bi(
                        'Contribution Statement',
                        'പ്രൊമോഷൻ സ്റ്റേറ്റ്മെന്റ്',
                      ),
                      icon: Icon(
                        Icons.receipt_long_rounded,
                        color: context.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: progressAsync.when(
                  loading: () => const DetailPageSkeleton(),
                  error: (Object err, _) => ErrorRetryView(
                    title: context.bi(
                      'Unable to load promotion progress',
                      'പ്രൊമോഷൻ പുരോഗതി ലോഡ് ചെയ്യാനായില്ല',
                    ),
                    error: err,
                    onRetry: () => ref.refresh(promotionProgressProvider),
                  ),
                  data: (PromotionProgressModel progress) {
                    final String currentRole =
                        progress.currentRank?.name.isNotEmpty == true
                            ? progress.currentRank!.name
                            : '—';
                    final String nextRole =
                        progress.nextRank?.name.isNotEmpty == true
                            ? progress.nextRank!.name
                            : context.bi('Max Rank', 'ഉയർന്ന പദവി');
                    final double ringProgress =
                        (progress.progressPercentage / 100.0).clamp(0.0, 1.0);
                    final String ringText =
                        '${progress.progressPercentage.clamp(0.0, 999.0).toStringAsFixed(0)}%';

                    return RefreshIndicator(
                      color: AppColors.ink,
                      backgroundColor: AppColors.accentLime,
                      onRefresh: () async =>
                          ref.refresh(promotionProgressProvider.future),
                      child: ListView(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 4,
                        ),
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        children: <Widget>[
                          // 1. Hero Card: Current Role, Next Role & Progress Ring
                          _PromotionHeroCard(
                            currentRole: currentRole,
                            nextRole: nextRole,
                            progressFraction: ringProgress,
                            progressLabel: ringText,
                            statusLabel: progress.statusLabel,
                            isEligible: progress.isEligible,
                            ruleVersion: progress.ruleVersion,
                            periodKey: progress.periodKey,
                          ),
                          const SizedBox(height: 16),

                          // 2. Track Card
                          _RankTrackCard(
                            currentRole: currentRole,
                            nextRole: nextRole,
                            hasNextRank: progress.nextRank != null,
                          ),
                          const SizedBox(height: 16),

                          // 3. Target / Achieved / Remaining KPI Trio
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: _MetricTile(
                                  label: context.bi('Target', 'ലക്ഷ്യം'),
                                  value: InrFormatter.compact(
                                    progress.requiredTargetAmount,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _MetricTile(
                                  label: context.bi('Achieved', 'നേടിയത്'),
                                  value: InrFormatter.compact(
                                    progress.totalAchievedAmount,
                                  ),
                                  highlight: true,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _MetricTile(
                                  label: context.bi('Remaining', 'ബാക്കി'),
                                  value: InrFormatter.compact(
                                    progress.remainingTargetAmount,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // 4. FD / RD Mandatory Composition Qualification Card
                          _CompositionCard(composition: progress.composition),
                          const SizedBox(height: 16),

                          // 5. Personal vs Downline Contribution & Eligible Leads
                          _ContributionsSplitCard(progress: progress),
                          const SizedBox(height: 16),

                          // 6. Deposit Scheme-wise Breakdown
                          if (progress.schemeBreakdown.isNotEmpty) ...<Widget>[
                            Text(
                              context.bi(
                                'Scheme-wise Contribution',
                                'സ്കീം തിരിച്ചുള്ള വിഹിതം',
                              ),
                              style: TextStyle(
                                fontFamily: 'Space Grotesk',
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: context.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            _SchemeBreakdownCard(
                              items: progress.schemeBreakdown,
                            ),
                            const SizedBox(height: 16),
                          ],

                          // 7. Pending Requirements / Unmet Conditions
                          if (progress.pendingRequirements.isNotEmpty) ...<Widget>[
                            _PendingRequirementsCard(
                              requirements: progress.pendingRequirements,
                              isEligible: progress.isEligible,
                            ),
                            const SizedBox(height: 16),
                          ],

                          // 8. Self-service Promotion Request Action
                          if (progress.canRequestPromotion &&
                              progress.nextRank != null) ...<Widget>[
                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: ElevatedButton.icon(
                                onPressed: requestState.isLoading
                                    ? null
                                    : () => _submitPromotionRequest(
                                          context,
                                          ref,
                                          progress.nextRank!,
                                        ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.accentLime,
                                  foregroundColor: AppColors.ink,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                ),
                                icon: requestState.isLoading
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: AppColors.ink,
                                        ),
                                      )
                                    : const Icon(Icons.arrow_upward_rounded),
                                label: Text(
                                  context.bi(
                                    'Request Promotion to $nextRole',
                                    '$nextRole പദവിയിലേക്ക് അപേക്ഷിക്കുക',
                                  ),
                                  style: const TextStyle(
                                    fontFamily: 'Space Grotesk',
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],

                          // 9. Navigation Links: Lead-wise Statement & Promotion History
                          _NavLinkCard(
                            icon: Icons.receipt_long_rounded,
                            title: context.bi(
                              'Lead-wise Promotion Statement',
                              'ലീഡ് തിരിച്ചുള്ള പ്രൊമോഷൻ സ്റ്റേറ്റ്മെന്റ്',
                            ),
                            subtitle: context.bi(
                              'View weightage %, deposit amount & credit per lead',
                              'ഓരോ ലീഡിന്റെയും വെയ്റ്റേജും ക്രെഡിറ്റും കാണുക',
                            ),
                            onTap: () =>
                                context.push(RouteNames.careerStatement),
                          ),
                          const SizedBox(height: 10),
                          _NavLinkCard(
                            icon: Icons.history_rounded,
                            title: context.bi(
                              'Promotion History',
                              'പ്രൊമോഷൻ ചരിത്രം',
                            ),
                            subtitle: context.bi(
                              'Past rank elevations and promotion requests',
                              'മുൻ പദവി ഉയർച്ചകളും അപേക്ഷകളും',
                            ),
                            onTap: () => context.push(RouteNames.careerHistory),
                          ),
                          const SizedBox(height: 100),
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
    );
  }

  Future<void> _submitPromotionRequest(
    BuildContext context,
    WidgetRef ref,
    PromotionRankInfo nextRank,
  ) async {
    try {
      final PromotionRequestResult result = await ref
          .read(promotionRequestNotifierProvider.notifier)
          .submitRequest(targetRankId: nextRank.id);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.wasPromoted
                ? context.bi(
                    'Promoted to ${nextRank.name}!',
                    '${nextRank.name} ആയി പ്രൊമോട്ട് ചെയ്തു!',
                  )
                : context.bi(
                    'Promotion request submitted for review.',
                    'പ്രൊമോഷൻ അപേക്ഷ പരിശോധനയ്ക്കായി സമർപ്പിച്ചു.',
                  ),
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }
}

class _PromotionHeroCard extends StatelessWidget {
  const _PromotionHeroCard({
    required this.currentRole,
    required this.nextRole,
    required this.progressFraction,
    required this.progressLabel,
    required this.statusLabel,
    required this.isEligible,
    required this.ruleVersion,
    required this.periodKey,
  });

  final String currentRole;
  final String nextRole;
  final double progressFraction;
  final String progressLabel;
  final String statusLabel;
  final bool isEligible;
  final int ruleVersion;
  final String periodKey;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 86,
            height: 86,
            child: CustomPaint(
              painter: _RingProgressPainter(progress: progressFraction),
              child: Center(
                child: Text(
                  progressLabel,
                  style: const TextStyle(
                    fontFamily: 'Space Grotesk',
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: isEligible
                        ? AppColors.accentLime
                        : Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    statusLabel,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                      color: isEligible ? AppColors.ink : Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  currentRole,
                  style: const TextStyle(
                    fontFamily: 'Space Grotesk',
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${context.bi('Next:', 'അടുത്തത്:')} $nextRole',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    color: AppColors.border,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Rule v$ruleVersion • $periodKey',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11,
                    color: Colors.white.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RankTrackCard extends StatelessWidget {
  const _RankTrackCard({
    required this.currentRole,
    required this.nextRole,
    required this.hasNextRank,
  });

  final String currentRole;
  final String nextRole;
  final bool hasNextRank;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: context.cardBorderColor),
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 34,
                height: 34,
                decoration: const BoxDecoration(
                  color: AppColors.accentLime,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 19,
                  color: AppColors.ink,
                ),
              ),
              Expanded(
                child: CustomPaint(
                  painter: _DashedTrackLinePainter(),
                  child: const SizedBox(height: 2),
                ),
              ),
              CustomPaint(
                painter: _DashedCirclePainter(),
                child: SizedBox(
                  width: 34,
                  height: 34,
                  child: hasNextRank
                      ? const Icon(
                          Icons.flag_outlined,
                          size: 16,
                          color: AppColors.muted,
                        )
                      : const Icon(
                          Icons.emoji_events_rounded,
                          size: 16,
                          color: AppColors.ink,
                        ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Flexible(
                child: Text(
                  currentRole,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Space Grotesk',
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
              ),
              Flexible(
                child: Text(
                  nextRole,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: context.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: highlight ? AppColors.accentLime : context.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: highlight ? AppColors.accentLime : context.cardBorderColor,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: highlight ? AppColors.ink : context.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontFamily: 'Space Grotesk',
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: highlight ? AppColors.ink : context.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CompositionCard extends StatelessWidget {
  const _CompositionCard({required this.composition});

  final PromotionCompositionModel composition;

  @override
  Widget build(BuildContext context) {
    final double fdRatio = composition.fdRequiredAmount > 0
        ? (composition.displayFdValue / composition.fdRequiredAmount)
            .clamp(0.0, 1.0)
        : 1.0;
    final double rdRatio = composition.rdRequiredAmount > 0
        ? (composition.displayRdValue / composition.rdRequiredAmount)
            .clamp(0.0, 1.0)
        : 1.0;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: context.cardBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                context.bi('FD / RD Qualification', 'FD / RD യോഗ്യത'),
                style: TextStyle(
                  fontFamily: 'Space Grotesk',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: context.textPrimary,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: (composition.compositionMet
                          ? AppColors.success
                          : AppColors.warning)
                      .withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  !composition.enabled
                      ? 'DISABLED'
                      : (composition.compositionMet ? 'MET' : 'PENDING'),
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: composition.compositionMet
                        ? AppColors.success
                        : AppColors.warning,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${composition.mandatoryFdPercentage.toStringAsFixed(0)}% FD / ${composition.mandatoryRdPercentage.toStringAsFixed(0)}% RD • ${composition.basis} • ${composition.mode}',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 11,
              color: context.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          _ProgressLabelRow(
            label:
                'FD (${composition.mandatoryFdPercentage.toStringAsFixed(0)}%)',
            value:
                '${InrFormatter.compact(composition.displayFdValue)} / ${InrFormatter.compact(composition.fdRequiredAmount)}',
            met: composition.fdMet,
          ),
          const SizedBox(height: 6),
          _RequirementProgressBar(progress: fdRatio),
          const SizedBox(height: 14),
          _ProgressLabelRow(
            label:
                'RD (${composition.mandatoryRdPercentage.toStringAsFixed(0)}%)',
            value:
                '${InrFormatter.compact(composition.displayRdValue)} / ${InrFormatter.compact(composition.rdRequiredAmount)}',
            met: composition.rdMet,
          ),
          const SizedBox(height: 6),
          _RequirementProgressBar(progress: rdRatio),
        ],
      ),
    );
  }
}

class _ProgressLabelRow extends StatelessWidget {
  const _ProgressLabelRow({
    required this.label,
    required this.value,
    required this.met,
  });

  final String label;
  final String value;
  final bool met;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(
              met ? Icons.check_circle_rounded : Icons.schedule_rounded,
              size: 15,
              color: met ? AppColors.success : AppColors.warning,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Space Grotesk',
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: context.textPrimary,
              ),
            ),
          ],
        ),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: context.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _ContributionsSplitCard extends StatelessWidget {
  const _ContributionsSplitCard({required this.progress});

  final PromotionProgressModel progress;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: context.cardBorderColor),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: _StatCol(
              label: context.bi('Personal', 'വ്യക്തിഗതം'),
              value: InrFormatter.compact(progress.personalContribution),
            ),
          ),
          Container(width: 1, height: 34, color: context.cardBorderColor),
          Expanded(
            child: _StatCol(
              label: context.bi('Team', 'ടീം'),
              value: InrFormatter.compact(progress.downlineContribution),
            ),
          ),
          Container(width: 1, height: 34, color: context.cardBorderColor),
          Expanded(
            child: _StatCol(
              label: context.bi('Eligible Leads', 'ലീഡുകൾ'),
              value: '${progress.eligibleLeadCount}',
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCol extends StatelessWidget {
  const _StatCol({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Space Grotesk',
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: context.textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 11,
            color: context.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _SchemeBreakdownCard extends StatelessWidget {
  const _SchemeBreakdownCard({required this.items});

  final List<SchemeContributionBreakdownModel> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: context.cardBorderColor),
      ),
      child: Column(
        children: <Widget>[
          for (int i = 0; i < items.length; i++) ...<Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          items[i].schemeName,
                          style: TextStyle(
                            fontFamily: 'Space Grotesk',
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: context.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${items[i].schemeType} • ${items[i].tenureYears}Y • ${items[i].weightagePercentage.toStringAsFixed(0)}% • ${items[i].count} deposit${items[i].count == 1 ? '' : 's'}',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 11.5,
                            color: context.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Text(
                        InrFormatter.compact(items[i].creditedAmount),
                        style: TextStyle(
                          fontFamily: 'Space Grotesk',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: context.textPrimary,
                        ),
                      ),
                      Text(
                        'of ${InrFormatter.compact(items[i].actualAmount)}',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11,
                          color: context.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (i < items.length - 1)
              Divider(height: 1, color: context.cardBorderColor),
          ],
        ],
      ),
    );
  }
}

class _PendingRequirementsCard extends StatelessWidget {
  const _PendingRequirementsCard({
    required this.requirements,
    required this.isEligible,
  });

  final List<String> requirements;
  final bool isEligible;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.warning.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(
                Icons.info_outline_rounded,
                size: 18,
                color: AppColors.warning,
              ),
              const SizedBox(width: 8),
              Text(
                context.bi(
                  'Pending Requirements',
                  'ബാക്കിയുള്ള യോഗ്യതകൾ',
                ),
                style: TextStyle(
                  fontFamily: 'Space Grotesk',
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: context.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final String req in requirements)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                '• $req',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12.5,
                  color: context.textPrimary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _NavLinkCard extends StatelessWidget {
  const _NavLinkCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.cardBorderColor),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: <Widget>[
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.ink.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, size: 19, color: context.textPrimary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        style: TextStyle(
                          fontFamily: 'Space Grotesk',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: context.textPrimary,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11.5,
                          color: context.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: context.textPrimary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RingProgressPainter extends CustomPainter {
  const _RingProgressPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = size.width / 2 - 4;

    final Paint trackPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8.0;

    final Paint progressPaint = Paint()
      ..color = AppColors.accentLime
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 8.0;

    canvas.drawCircle(center, radius, trackPaint);

    final double sweepAngle = 2 * 3.1415926535 * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -3.1415926535 / 2,
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingProgressPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _DashedTrackLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = AppColors.border
      ..strokeWidth = 2.0;

    const double dashWidth = 4;
    const double dashSpace = 4;
    double startX = 10;
    final double endX = size.width - 10;

    while (startX < endX) {
      canvas.drawLine(
        Offset(startX, size.height / 2),
        Offset(startX + dashWidth, size.height / 2),
        paint,
      );
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _DashedCirclePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = AppColors.border
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = size.width / 2 - 1;

    final Path path = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius));

    const double dashWidth = 4;
    const double dashSpace = 3;
    double distance = 0.0;

    for (final PathMetric metric in path.computeMetrics()) {
      while (distance < metric.length) {
        final double len = (distance + dashWidth < metric.length)
            ? dashWidth
            : metric.length - distance;
        canvas.drawPath(metric.extractPath(distance, distance + len), paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RequirementProgressBar extends StatelessWidget {
  const _RequirementProgressBar({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final double clamped = progress.clamp(0.0, 1.0);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: 11,
      width: double.infinity,
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.12)
            : AppColors.border.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(999),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(999),
        child: FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: clamped,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? <Color>[AppColors.accentLime, const Color(0xFF66C923)]
                    : <Color>[const Color(0xFF15803D), AppColors.accentLime],
              ),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ),
      ),
    );
  }
}
