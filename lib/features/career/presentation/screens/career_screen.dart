import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/app_typography.dart';
import 'package:multicred_agent/core/widgets/error_retry_view.dart';
import 'package:multicred_agent/core/widgets/inr_text.dart';
import 'package:multicred_agent/core/widgets/status_badge.dart';
import 'package:multicred_agent/features/career/data/models/career_evaluation_model.dart';
import 'package:multicred_agent/features/career/data/models/promotion_request_result.dart';
import 'package:multicred_agent/features/career/providers/career_provider.dart';

class CareerScreen extends ConsumerWidget {
  const CareerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<CareerEvaluationModel> evalAsync =
        ref.watch(careerEvaluationProvider);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        title: Text('Career & Promotion', style: AppTypography.titleLarge),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.history_rounded, color: AppColors.primary),
            tooltip: 'Promotion History',
            onPressed: () => context.push(RouteNames.careerHistory),
          ),
        ],
      ),
      body: evalAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (Object err, _) => ErrorRetryView(
          title: 'Unable to load career evaluation',
          error: err,
          onRetry: () => ref.refresh(careerEvaluationProvider),
        ),
        data: (CareerEvaluationModel eval) {
          final double progress = (eval.compositeScore / 100).clamp(0.0, 1.0);

          return RefreshIndicator(
            color: AppColors.primary,
            backgroundColor: AppColors.surface,
            onRefresh: () async => ref.refresh(careerEvaluationProvider),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                // Rank Overview Banner
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: <Color>[
                        AppColors.surfaceElevated,
                        AppColors.surface,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.cardBorderLime),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color:
                                  AppColors.primary.withValues(alpha: 0.15),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.emoji_events_rounded,
                              color: AppColors.primary,
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  eval.currentRank.name,
                                  style: AppTypography.titleLarge.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  'Level ${eval.currentRank.level} • Evaluation Period ${eval.period}',
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          StatusBadge.career(eval.eligibilityBadge),
                        ],
                      ),
                      const SizedBox(height: 18),
                      // Progress Bar
                      Row(
                        children: <Widget>[
                          Text(
                            eval.nextRank != null
                                ? 'Next: ${eval.nextRank!.name}'
                                : 'Top Rank Achieved',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${eval.compositeScore.toStringAsFixed(1)}% Score',
                            style: AppTypography.titleSmall.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: progress,
                          backgroundColor: AppColors.scaffoldBackground,
                          color: AppColors.primary,
                          minHeight: 8,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Eligibility Criteria checklist
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          const Text(
                            'Promotion Criteria Checklist',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${eval.eligibilityCriteria.metCount} / 3 Met',
                            style: TextStyle(
                              color: eval.eligibilityCriteria.allMet
                                  ? AppColors.success
                                  : AppColors.warning,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _CriteriaCheckItem(
                        label: 'Team Deposit Target Met',
                        subtext:
                            'Achieved ₹${eval.eligibilityCriteria.actualTeamDeposit.toStringAsFixed(0)} of ₹${eval.eligibilityCriteria.requiredTeamDeposit.toStringAsFixed(0)}',
                        isMet: eval.eligibilityCriteria.isTeamDepositMet,
                      ),
                      _CriteriaCheckItem(
                        label: 'Individual Deposit Target Met',
                        subtext:
                            'Achieved ₹${eval.eligibilityCriteria.actualIndividualDeposit.toStringAsFixed(0)} of ₹${eval.eligibilityCriteria.requiredIndividualDeposit.toStringAsFixed(0)}',
                        isMet: eval.eligibilityCriteria.isIndividualDepositMet,
                      ),
                      _CriteriaCheckItem(
                        label: 'Active Facilitators / Downlines',
                        subtext:
                            '${eval.eligibilityCriteria.actualQualifyingFacilitators} active out of ${eval.eligibilityCriteria.requiredQualifyingFacilitators} required',
                        isMet: eval.eligibilityCriteria.isFacilitatorsMet,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Target Achievement Breakdown
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Text(
                        'Target Achievement Breakdown',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _BreakdownRow(
                        label: 'Total Target',
                        amount: eval.targetAchievement.targetAmount,
                      ),
                      _BreakdownRow(
                        label: 'Gross Deposits',
                        amount: eval.targetAchievement.grossDeposits,
                        color: AppColors.primary,
                      ),
                      _BreakdownRow(
                        label: 'Recurring Deposits (RD)',
                        amount: eval.targetAchievement.rawRdAmount,
                        subtext:
                            'Min 10% required (₹${eval.targetAchievement.minRequiredRdAmount.toStringAsFixed(0)})',
                      ),
                      _BreakdownRow(
                        label: 'Fixed Deposits (FD)',
                        amount: eval.targetAchievement.rawFdAmount,
                        subtext: 'Capped at 90% of target',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // CTA Button
                if (eval.hasPendingPromotionRequest)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.warning),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Icon(Icons.hourglass_top_rounded,
                            color: AppColors.warning, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Promotion Request Under Review',
                          style: TextStyle(
                            color: AppColors.warning,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ElevatedButton(
                    onPressed: eval.canRequestPromotion
                        ? () => _showRequestPromotionModal(context, ref, eval)
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.onPrimary,
                      disabledBackgroundColor: AppColors.surfaceElevated,
                      disabledForegroundColor: AppColors.textMuted,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      eval.canRequestPromotion
                          ? 'Request Promotion to ${eval.nextRank?.name ?? "Next Rank"}'
                          : 'Not Yet Eligible for Promotion',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showRequestPromotionModal(
    BuildContext context,
    WidgetRef ref,
    CareerEvaluationModel eval,
  ) {
    if (eval.nextRank == null) return;
    final TextEditingController notesController = TextEditingController();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'Request Promotion to ${eval.nextRank!.name}',
                style: AppTypography.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'You have met all the eligibility requirements for promotion to ${eval.nextRank!.name} (Level ${eval.nextRank!.level}).',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: notesController,
                maxLines: 3,
                style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Add remarks for review (optional)...',
                  hintStyle: const TextStyle(color: AppColors.textMuted),
                  filled: true,
                  fillColor: AppColors.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.cardBorder),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: () async {
                  Navigator.pop(ctx);
                  try {
                    final PromotionRequestResult result = await ref
                        .read(promotionRequestNotifierProvider.notifier)
                        .submitRequest(
                          targetRankId: eval.nextRank!.id,
                          notes: notesController.text.trim().isNotEmpty
                              ? notesController.text.trim()
                              : null,
                        );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            result.wasPromoted
                                ? 'Congratulations! Promoted to ${result.newRank?.name}!'
                                : 'Promotion request submitted for review!',
                          ),
                        ),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Request failed: $e')),
                      );
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Submit Promotion Request',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CriteriaCheckItem extends StatelessWidget {
  const _CriteriaCheckItem({
    required this.label,
    required this.subtext,
    required this.isMet,
  });

  final String label;
  final String subtext;
  final bool isMet;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            isMet ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
            color: isMet ? AppColors.success : AppColors.textMuted,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  label,
                  style: TextStyle(
                    color: isMet
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                    fontWeight: isMet ? FontWeight.w600 : FontWeight.normal,
                    fontSize: 13.5,
                  ),
                ),
                Text(
                  subtext,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textMuted,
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

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({
    required this.label,
    required this.amount,
    this.subtext,
    this.color,
  });

  final String label;
  final double amount;
  final String? subtext;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  label,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                if (subtext != null)
                  Text(
                    subtext!,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textMuted,
                      fontSize: 10.5,
                    ),
                  ),
              ],
            ),
          ),
          InrText(
            amount,
            style: AppTypography.titleSmall.copyWith(
              fontWeight: FontWeight.bold,
              color: color ?? AppColors.textPrimary,
            ),
            compact: true,
          ),
        ],
      ),
    );
  }
}
