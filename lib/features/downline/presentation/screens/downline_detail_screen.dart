import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/app_typography.dart';
import 'package:multicred_agent/core/theme/theme_context.dart';
import 'package:multicred_agent/core/utils/nav_extensions.dart';
import 'package:multicred_agent/core/utils/url_launcher_helper.dart';
import 'package:multicred_agent/core/widgets/app_shimmer.dart';
import 'package:multicred_agent/core/widgets/error_retry_view.dart';
import 'package:multicred_agent/core/widgets/inr_text.dart';
import 'package:multicred_agent/core/widgets/status_badge.dart';
import 'package:multicred_agent/features/downline/data/models/downline_agent_model.dart';
import 'package:multicred_agent/features/downline/providers/downline_provider.dart';

class DownlineDetailScreen extends ConsumerWidget {
  const DownlineDetailScreen({super.key, required this.agentId});

  final int agentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<DownlineAgentModel> agentAsync =
        ref.watch(downlineDetailProvider(agentId));

    return Scaffold(
      backgroundColor: context.scaffoldBg,
      appBar: AppBar(
        backgroundColor: context.cardBg,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.safePop(RouteNames.downline),
        ),
        title: Text(
          'Agent Details',
          style: AppTypography.titleLarge.copyWith(
            color: context.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: agentAsync.when(
        loading: () => const DetailPageSkeleton(),
        error: (Object err, _) => ErrorRetryView(
          title: 'Unable to load agent details',
          error: err,
          onRetry: () => ref.refresh(downlineDetailProvider(agentId)),
        ),
        data: (DownlineAgentModel agent) {
          final DateFormat dateFmt = DateFormat('dd MMM yyyy');

          return RefreshIndicator(
            color: context.primaryColor,
            backgroundColor: context.cardBg,
            onRefresh: () async => ref.refresh(downlineDetailProvider(agentId)),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                // Header profile card
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: context.cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: context.isDark
                          ? const Color(0xFF1E2E25)
                          : AppColors.cardBorderLime,
                      width: 1.2,
                    ),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: Colors.black
                            .withValues(alpha: context.isDark ? 0.3 : 0.05),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          CircleAvatar(
                            radius: 30,
                            backgroundColor:
                                context.primaryColor.withValues(alpha: 0.15),
                            foregroundImage: agent.profileImageUrl != null
                                ? NetworkImage(agent.profileImageUrl!)
                                : null,
                            child: Text(
                              agent.initials,
                              style: TextStyle(
                                color: context.primaryColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  agent.name,
                                  style: AppTypography.titleLarge.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: context.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'ID: ${agent.agentId} • Code: ${agent.memberCode}',
                                  style: AppTypography.caption.copyWith(
                                    color: context.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: <Widget>[
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: context.primaryColor
                                            .withValues(alpha: 0.14),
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
                                    StatusBadge.agentStatus(agent.status,
                                        dense: true),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () =>
                                  UrlLauncherHelper.call(agent.phone),
                              icon: const Icon(Icons.call_rounded, size: 18),
                              label: const Text('Call'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: context.primaryColor,
                                side: BorderSide(color: context.primaryColor),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () =>
                                  UrlLauncherHelper.email(agent.email),
                              icon: const Icon(Icons.email_outlined, size: 18),
                              label: const Text('Email'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: context.textPrimary,
                                side: BorderSide(
                                    color: context.cardBorderColor),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Performance snapshot
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: context.cardBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: context.cardBorderColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Performance Metrics',
                        style: TextStyle(
                          color: context.textPrimary,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: _MetricTile(
                              label: 'Total Business',
                              customValue: InrText(
                                agent.totalCollectionAmount,
                                style: AppTypography.titleMedium.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: context.primaryColor,
                                ),
                                compact: true,
                              ),
                            ),
                          ),
                          Expanded(
                            child: _MetricTile(
                              label: 'Total Leads',
                              value: '${agent.totalLeadsCount}',
                            ),
                          ),
                          Expanded(
                            child: _MetricTile(
                              label: 'Converted',
                              value: '${agent.convertedLeadsCount}',
                              valueColor: AppColors.success,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Details Card
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: context.cardBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: context.cardBorderColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Profile Information',
                        style: TextStyle(
                          color: context.textPrimary,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _InfoRow(label: 'Phone', value: agent.phone),
                      _InfoRow(label: 'Email', value: agent.email),
                      _InfoRow(
                        label: 'Branch',
                        value: agent.branch?.name ?? 'Free Field Agent',
                      ),
                      _InfoRow(
                        label: 'Joining Date',
                        value: dateFmt.format(agent.joiningDate),
                      ),
                      if (agent.place != null && agent.place!.isNotEmpty)
                        _InfoRow(label: 'Place', value: agent.place!),
                      if (agent.address != null && agent.address!.isNotEmpty)
                        _InfoRow(label: 'Address', value: agent.address!),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    this.value,
    this.customValue,
    this.valueColor,
  });

  final String label;
  final String? value;
  final Widget? customValue;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        customValue ??
            Text(
              value ?? '',
              style: AppTypography.titleMedium.copyWith(
                fontWeight: FontWeight.bold,
                color: valueColor ?? context.textPrimary,
              ),
            ),
        const SizedBox(height: 2),
        Text(
          label,
          style: AppTypography.caption.copyWith(
            color: context.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: AppTypography.bodySmall.copyWith(
                color: context.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTypography.bodySmall.copyWith(
                color: context.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
