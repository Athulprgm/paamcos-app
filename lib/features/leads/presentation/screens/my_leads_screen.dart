import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/app_typography.dart';
import 'package:multicred_agent/core/theme/theme_context.dart';
import 'package:multicred_agent/core/utils/date_period_utils.dart';
import 'package:multicred_agent/core/widgets/app_shimmer.dart';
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
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    final String initialSearch = ref.read(leadFilterParamsProvider).search;
    if (initialSearch.isNotEmpty) {
      _searchController.text = initialSearch;
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      final LeadFilterParams current = ref.read(leadFilterParamsProvider);
      ref.read(leadFilterParamsProvider.notifier).state =
          current.copyWith(search: query.trim());
    });
  }

  @override
  Widget build(BuildContext context) {
    final LeadFilterParams params = ref.watch(leadFilterParamsProvider);
    final AsyncValue<LeadPageResult> pageAsync = ref.watch(leadsListProvider);

    return Scaffold(
      backgroundColor: context.scaffoldBg,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(RouteNames.leadsNew),
        backgroundColor: context.primaryColor,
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
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
            color: context.scaffoldBg,
            child: Column(
              children: <Widget>[
                // Search bar with live debounce
                TextField(
                  controller: _searchController,
                  style: TextStyle(color: context.textPrimary, fontSize: 14),
                  onChanged: _onSearchChanged,
                  decoration: InputDecoration(
                    hintText: 'Search leads by name, phone...',
                    hintStyle:
                        TextStyle(color: context.textMuted, fontSize: 14),
                    prefixIcon: Icon(Icons.search_rounded,
                        color: context.textSecondary, size: 20),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.clear,
                                color: context.textSecondary, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              _onSearchChanged('');
                              setState(() {});
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: context.cardBg,
                    contentPadding:
                        const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: context.cardBorderColor),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: context.cardBorderColor),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: context.primaryColor),
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Status Filter Chips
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
          Divider(height: 1, color: context.dividerColor),

          // Content
          Expanded(
            child: pageAsync.when(
              loading: () => const ListPageSkeleton(hasHeader: true),
              error: (Object err, _) => ErrorRetryView(
                title: 'Unable to load leads',
                error: err,
                onRetry: () => ref.refresh(leadsListProvider),
              ),
              data: (LeadPageResult data) {
                final List<LeadModel> leads = data.leads;

                return RefreshIndicator(
                  color: context.primaryColor,
                  backgroundColor: context.cardBg,
                  onRefresh: () async => ref.refresh(leadsListProvider),
                  child: ListView(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    children: <Widget>[
                      // Pipeline Summary strip
                      _PipelineSummaryBar(pipeline: data.pipeline),
                      const SizedBox(height: 14),

                      if (leads.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 40),
                          child: EmptyStateView(
                            icon: Icons.person_search_rounded,
                            title: 'No leads found',
                            message: params.search.isNotEmpty ||
                                    params.status != null
                                ? 'No results matched your filters. Try clearing search or status.'
                                : 'Expand your member network by creating your first lead.',
                            actionLabel: params.search.isNotEmpty ||
                                    params.status != null
                                ? 'Reset Filters'
                                : 'Create Lead',
                            onAction: () {
                              if (params.search.isNotEmpty ||
                                  params.status != null) {
                                _searchController.clear();
                                ref.read(leadFilterParamsProvider.notifier).state =
                                    LeadFilterParams.initial();
                              } else {
                                context.push(RouteNames.leadsNew);
                              }
                            },
                          ),
                        )
                      else
                        ...leads.map((LeadModel lead) =>
                            _LeadListItemCard(lead: lead)),
                      const SizedBox(height: 68), // FAB spacing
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
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: isSelected
                ? context.primaryColor.withValues(alpha: 0.16)
                : context.cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected
                  ? context.primaryColor
                  : context.cardBorderColor,
              width: isSelected ? 1.4 : 1.0,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected
                  ? context.primaryColor
                  : context.textSecondary,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              fontSize: 12.5,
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.cardBorderColor),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: context.isDark ? 0.2 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: <Widget>[
          _PipelineStatItem(label: 'Total', count: pipeline.totalLeads),
          _PipelineStatItem(
              label: 'New',
              count: pipeline.countFor(LeadStatus.newLead),
              color: AppColors.info),
          _PipelineStatItem(
              label: 'Contacted',
              count: pipeline.countFor(LeadStatus.contacted),
              color: context.primaryColor),
          _PipelineStatItem(
              label: 'Interested',
              count: pipeline.countFor(LeadStatus.interested),
              color: AppColors.warning),
          _PipelineStatItem(
              label: 'Converted',
              count: pipeline.convertedCount,
              color: AppColors.success),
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
            color: color ?? context.textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: AppTypography.caption.copyWith(
            color: context.textMuted,
            fontSize: 11,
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
        color: context.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.cardBorderColor),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: context.isDark ? 0.2 : 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.push(RouteNames.lead(lead.id)),
          borderRadius: BorderRadius.circular(14),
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
                      backgroundColor:
                          context.primaryColor.withValues(alpha: 0.14),
                      child: Text(
                        lead.initials,
                        style: TextStyle(
                          color: context.primaryColor,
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
                              color: context.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: <Widget>[
                              Icon(Icons.phone_rounded,
                                  size: 13, color: context.textSecondary),
                              const SizedBox(width: 4),
                              Text(
                                lead.mobile,
                                style: AppTypography.bodySmall.copyWith(
                                  color: context.textSecondary,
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
                Divider(height: 1, color: context.dividerColor),
                const SizedBox(height: 8),
                Row(
                  children: <Widget>[
                    if (lead.interestedScheme != null)
                      Expanded(
                        child: Text(
                          lead.interestedScheme!.name,
                          style: AppTypography.caption.copyWith(
                            color: context.textSecondary,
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
                          color: context.primaryColor,
                        ),
                        compact: true,
                      ),
                    ],
                    if (lead.followUpDate != null) ...<Widget>[
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: (lead.isOverdue
                                  ? AppColors.danger
                                  : AppColors.warning)
                              .withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              lead.isOverdue
                                  ? Icons.error_outline
                                  : Icons.schedule,
                              size: 12,
                              color: lead.isOverdue
                                  ? AppColors.danger
                                  : AppColors.warning,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              DatePeriodUtils.formatDate(lead.followUpDate!),
                              style: TextStyle(
                                color: lead.isOverdue
                                    ? AppColors.danger
                                    : AppColors.warning,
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
      ),
    );
  }
}
