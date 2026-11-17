import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/app_typography.dart';
import 'package:multicred_agent/core/theme/theme_context.dart';
import 'package:multicred_agent/core/widgets/app_shimmer.dart';
import 'package:multicred_agent/core/widgets/empty_state_view.dart';
import 'package:multicred_agent/core/widgets/error_retry_view.dart';
import 'package:multicred_agent/core/widgets/inr_text.dart';
import 'package:multicred_agent/core/widgets/status_badge.dart';
import 'package:multicred_agent/features/downline/data/models/downline_agent_model.dart';
import 'package:multicred_agent/features/downline/data/models/downline_kpi_model.dart';
import 'package:multicred_agent/features/downline/providers/downline_provider.dart';

class MyTeamScreen extends ConsumerStatefulWidget {
  const MyTeamScreen({super.key});

  @override
  ConsumerState<MyTeamScreen> createState() => _MyTeamScreenState();
}

class _MyTeamScreenState extends ConsumerState<MyTeamScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    final String initial = ref.read(downlineSearchQueryProvider);
    if (initial.isNotEmpty) {
      _searchController.text = initial;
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
      ref.read(downlineSearchQueryProvider.notifier).state = query.trim();
    });
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<DownlinePageResult> pageAsync =
        ref.watch(downlinesListProvider);

    return Scaffold(
      backgroundColor: context.scaffoldBg,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(RouteNames.downlineRecruit),
        backgroundColor: context.primaryColor,
        foregroundColor: AppColors.onPrimary,
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text(
          'Recruit Agent',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: <Widget>[
          // Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
            child: TextField(
              controller: _searchController,
              style: TextStyle(color: context.textPrimary, fontSize: 14),
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Search team by name, ID or phone...',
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
          ),
          Divider(height: 1, color: context.dividerColor),

          // Content
          Expanded(
            child: pageAsync.when(
              loading: () => const ListPageSkeleton(hasHeader: true),
              error: (Object err, _) => ErrorRetryView(
                title: 'Unable to load downlines',
                error: err,
                onRetry: () => ref.refresh(downlinesListProvider),
              ),
              data: (DownlinePageResult data) {
                final List<DownlineAgentModel> agents = data.agents;

                return RefreshIndicator(
                  color: context.primaryColor,
                  backgroundColor: context.cardBg,
                  onRefresh: () async => ref.refresh(downlinesListProvider),
                  child: ListView(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    children: <Widget>[
                      // Team KPI Header
                      _TeamKpiBar(kpis: data.kpis),
                      const SizedBox(height: 14),

                      if (agents.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 40),
                          child: EmptyStateView(
                            icon: Icons.group_off_rounded,
                            title: 'No downline agents found',
                            message: _searchController.text.isNotEmpty
                                ? 'No team members match "${_searchController.text}".'
                                : 'Start expanding your network by recruiting new field agents.',
                            actionLabel: _searchController.text.isNotEmpty
                                ? 'Clear Search'
                                : 'Recruit Agent',
                            onAction: () {
                              if (_searchController.text.isNotEmpty) {
                                _searchController.clear();
                                _onSearchChanged('');
                                setState(() {});
                              } else {
                                context.push(RouteNames.downlineRecruit);
                              }
                            },
                          ),
                        )
                      else
                        ...agents.map(
                          (DownlineAgentModel agent) =>
                              _DownlineAgentCard(agent: agent),
                        ),
                      const SizedBox(height: 68), // FAB space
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

class _TeamKpiBar extends StatelessWidget {
  const _TeamKpiBar({required this.kpis});

  final DownlineKpiModel kpis;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: context.isDark
              ? const Color(0xFF1E2E25)
              : AppColors.cardBorderLime,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: context.isDark ? 0.2 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: <Widget>[
              _KpiColumn(label: 'Total Agents', value: '${kpis.totalDownlines}'),
              _KpiColumn(
                label: 'Active',
                value: '${kpis.activeCount}',
                color: AppColors.success,
              ),
              _KpiColumn(
                label: 'Pending',
                value: '${kpis.pendingCount}',
                color: AppColors.warning,
              ),
              _KpiColumn(
                label: 'Team Leads',
                value: '${kpis.totalTeamLeads}',
                color: AppColors.info,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(height: 1, color: context.dividerColor),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(
                'Total Team Business: ',
                style: TextStyle(
                  color: context.textSecondary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
              InrText(
                kpis.totalTeamCollection,
                style: AppTypography.titleSmall.copyWith(
                  fontWeight: FontWeight.bold,
                  color: context.primaryColor,
                ),
                compact: true,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _KpiColumn extends StatelessWidget {
  const _KpiColumn({
    required this.label,
    required this.value,
    this.color,
  });

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Text(
          value,
          style: AppTypography.titleMedium.copyWith(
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

class _DownlineAgentCard extends StatelessWidget {
  const _DownlineAgentCard({required this.agent});

  final DownlineAgentModel agent;

  @override
  Widget build(BuildContext context) {
    final DateFormat dateFmt = DateFormat('dd MMM yyyy');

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
          onTap: () => context.push(RouteNames.downlineAgent(agent.id)),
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
                      foregroundImage: agent.profileImageUrl != null
                          ? NetworkImage(agent.profileImageUrl!)
                          : null,
                      child: Text(
                        agent.initials,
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
                            agent.name,
                            style: AppTypography.titleMedium.copyWith(
                              fontWeight: FontWeight.w600,
                              color: context.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${agent.agentId} • ${agent.phone}',
                            style: AppTypography.caption.copyWith(
                              color: context.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    StatusBadge.agentStatus(agent.status, dense: true),
                  ],
                ),
                const SizedBox(height: 10),
                Divider(height: 1, color: context.dividerColor),
                const SizedBox(height: 8),
                Row(
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: context.primaryColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        agent.rank.name,
                        style: TextStyle(
                          color: context.primaryColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        agent.branch?.name ?? 'Free Field',
                        style: AppTypography.caption.copyWith(
                          color: context.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      'Joined: ${dateFmt.format(agent.joiningDate)}',
                      style: AppTypography.caption.copyWith(
                        color: context.textMuted,
                        fontSize: 11,
                      ),
                    ),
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
