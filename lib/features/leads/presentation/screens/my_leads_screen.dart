import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/app_typography.dart';
import 'package:multicred_agent/core/utils/date_period_utils.dart';
import 'package:multicred_agent/core/widgets/empty_state_view.dart';
import 'package:multicred_agent/core/widgets/error_retry_view.dart';
import 'package:multicred_agent/core/widgets/inr_text.dart';
import 'package:multicred_agent/core/widgets/status_badge.dart';
import 'package:multicred_agent/features/leads/data/models/lead_filter_params.dart';
import 'package:multicred_agent/features/leads/data/models/lead_model.dart';
import 'package:multicred_agent/features/leads/data/models/lead_pipeline_stats_model.dart';
import 'package:multicred_agent/features/leads/providers/leads_provider.dart';

class MyLeadsScreen extends ConsumerStatefulWidget {
  const MyLeadsScreen({super.key});

  @override
  ConsumerState<MyLeadsScreen> createState() => _MyLeadsScreenState();
}

class _MyLeadsScreenState extends ConsumerState<MyLeadsScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final LeadFilterParams params = ref.watch(leadFilterParamsProvider);
    final AsyncValue<LeadPageResult> pageAsync = ref.watch(leadsListProvider);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(RouteNames.leadsNew),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'New Lead',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: <Widget>[
          // Search & Filter header
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            color: AppColors.scaffoldBackground,
            child: Column(
              children: <Widget>[
                // Search bar
                TextField(
                  controller: _searchController,
                  style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'Search leads by name, phone...',
                    hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 14),
                    prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textSecondary, size: 20),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, color: AppColors.textSecondary, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              ref.read(leadFilterParamsProvider.notifier).state =
                                  params.copyWith(search: '');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: AppColors.surface,
                    contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.cardBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.cardBorder),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.primary),
                    ),
                  ),
                  onSubmitted: (String val) {
                    ref.read(leadFilterParamsProvider.notifier).state =
                        params.copyWith(search: val.trim());
                  },
                ),
                const SizedBox(height: 10),

                // Status Chips
                SizedBox(
                  height: 36,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: <Widget>[
                      _FilterTabChip(
                        label: 'All',
                        isSelected: params.status == null,
                        onTap: () {
                          ref.read(leadFilterParamsProvider.notifier).state =
                              params.copyWith(status: null);
                        },
                      ),
                      ...LeadStatus.values.map(
                        (LeadStatus s) => _FilterTabChip(
                          label: s.label,
                          isSelected: params.status == s,
                          onTap: () {
                            ref.read(leadFilterParamsProvider.notifier).state =
                                params.copyWith(status: s);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.divider),

          // Content
          Expanded(
            child: pageAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
              error: (Object err, _) => ErrorRetryView(
                title: 'Unable to load leads',
                error: err,
                onRetry: () => ref.refresh(leadsListProvider),
              ),
              data: (LeadPageResult data) {
                final List<LeadModel> leads = data.leads;

                return RefreshIndicator(
                  color: AppColors.primary,
                  backgroundColor: AppColors.surface,
                  onRefresh: () async => ref.refresh(leadsListProvider),
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    children: <Widget>[
                      // Pipeline Summary strip
                      _PipelineSummaryBar(pipeline: data.pipeline),
                      const SizedBox(height: 14),

                      if (leads.isEmpty)
                        const Padding(
                          padding: EdgeInsets.only(top: 40),
                          child: EmptyStateView(
                            icon: Icons.person_search_rounded,
                            title: 'No leads found',
                            message: 'Try adjusting filters or tap "+ New Lead" to create one.',
                          ),
                        )
                      else
                        ...leads.map((LeadModel lead) => _LeadListItemCard(lead: lead)),
                      const SizedBox(height: 60), // FAB spacing
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterTabChip extends StatelessWidget {
  const _FilterTabChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primary.withValues(alpha: 0.18)
                : AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.cardBorder,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }
}

class _PipelineSummaryBar extends StatelessWidget {
  const _PipelineSummaryBar({required this.pipeline});

  final LeadPipelineStats pipeline;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: <Widget>[
          _PipelineStatItem(label: 'Total', count: pipeline.totalLeads),
          _PipelineStatItem(label: 'New', count: pipeline.countFor(LeadStatus.newLead), color: AppColors.info),
          _PipelineStatItem(label: 'Contacted', count: pipeline.countFor(LeadStatus.contacted), color: AppColors.primary),
          _PipelineStatItem(label: 'Interested', count: pipeline.countFor(LeadStatus.interested), color: AppColors.warning),
          _PipelineStatItem(label: 'Converted', count: pipeline.convertedCount, color: AppColors.success),
        ],
      ),
    );
  }
}

class _PipelineStatItem extends StatelessWidget {
  const _PipelineStatItem({
    required this.label,
    required this.count,
    this.color,
  });

  final String label;
  final int count;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Text(
          '$count',
          style: AppTypography.titleSmall.copyWith(
            fontWeight: FontWeight.bold,
            color: color ?? AppColors.textPrimary,
          ),
        ),
        Text(
          label,
          style: AppTypography.caption.copyWith(
            color: AppColors.textMuted,
            fontSize: 10.5,
          ),
        ),
      ],
    );
  }
}

class _LeadListItemCard extends StatelessWidget {
  const _LeadListItemCard({required this.lead});

  final LeadModel lead;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: InkWell(
        onTap: () => context.push(RouteNames.lead(lead.id)),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                    child: Text(
                      lead.initials,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          lead.name,
                          style: AppTypography.titleMedium.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: <Widget>[
                            const Icon(Icons.phone_rounded, size: 13, color: AppColors.textSecondary),
                            const SizedBox(width: 4),
                            Text(
                              lead.mobile,
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  StatusBadge.lead(lead.status, dense: true),
                ],
              ),
              const SizedBox(height: 10),
              const Divider(height: 1, color: AppColors.divider),
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  if (lead.interestedScheme != null)
                    Expanded(
                      child: Text(
                        lead.interestedScheme!.name,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  if (lead.expectedAmount > 0) ...<Widget>[
                    const SizedBox(width: 8),
                    InrText(
                      lead.expectedAmount,
                      style: AppTypography.label.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                      compact: true,
                    ),
                  ],
                  if (lead.followUpDate != null) ...<Widget>[
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: (lead.isOverdue ? AppColors.danger : AppColors.warning)
                            .withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            lead.isOverdue ? Icons.error_outline : Icons.schedule,
                            size: 11,
                            color: lead.isOverdue ? AppColors.danger : AppColors.warning,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            DatePeriodUtils.formatDate(lead.followUpDate!),
                            style: TextStyle(
                              color: lead.isOverdue ? AppColors.danger : AppColors.warning,
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
