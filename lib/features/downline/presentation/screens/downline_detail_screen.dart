import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/theme_context.dart';
import 'package:multicred_agent/core/utils/nav_extensions.dart';
import 'package:multicred_agent/core/utils/responsive_layout.dart';
import 'package:multicred_agent/core/utils/url_launcher_helper.dart';
import 'package:multicred_agent/core/widgets/app_shimmer.dart';
import 'package:multicred_agent/core/widgets/error_retry_view.dart';
import 'package:multicred_agent/core/widgets/inr_text.dart';
import 'package:multicred_agent/core/widgets/pristine_brand_widgets.dart';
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
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: context.textPrimary),
          onPressed: () => context.safePop(RouteNames.downline),
        ),
        title: Text(
          'Agent Details',
          style: TextStyle(
            fontFamily: 'Space Grotesk',
            color: context.textPrimary,
            fontWeight: FontWeight.w700,
            fontSize: 17,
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

          return ResponsiveLayout.constrainWidth(
            context,
            child: RefreshIndicator(
              color: AppColors.ink,
              backgroundColor: AppColors.accentLime,
              onRefresh: () async => ref.refresh(downlineDetailProvider(agentId)),
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              children: <Widget>[
                // Header profile card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.ink,
                    borderRadius: BorderRadius.circular(28), // 28 hero
                  ),
                  child: Column(
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          AgentAvatar(
                            imageUrl: agent.formattedProfileImageUrl,
                            initials: agent.initials,
                            size: 52,
                            borderRadius: BorderRadius.circular(16),
                            backgroundColor: AppColors.accentLime,
                            textColor: AppColors.ink,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  agent.name,
                                  style: const TextStyle(
                                    fontFamily: 'Space Grotesk',
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    fontSize: 22,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'ID: ${agent.agentId}',
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    color: AppColors.border,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          StatusBadge.agentStatus(agent.status, dense: true),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () =>
                                  UrlLauncherHelper.call(agent.phone),
                              icon: const Icon(Icons.phone_rounded,
                                  size: 18, color: Colors.white),
                              label: const Text(
                                'Call Agent',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 13,
                                  color: Colors.white,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: AppColors.border),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () =>
                                  UrlLauncherHelper.whatsapp(agent.phone),
                              icon: const Icon(Icons.chat_rounded,
                                  size: 18, color: AppColors.ink),
                              label: const Text(
                                'WhatsApp',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 13,
                                  color: AppColors.ink,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.accentLime,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Details Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: context.cardBg,
                    borderRadius: BorderRadius.circular(22), // 22 cards
                    border: Border.all(color: context.cardBorderColor, width: 1),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Downline Performance & Details',
                        style: TextStyle(
                          fontFamily: 'Space Grotesk',
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: context.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _RowItem(label: 'Rank', value: agent.rank.name),
                      const SizedBox(height: 12),
                      _RowItem(label: 'Email', value: agent.email),
                      const SizedBox(height: 12),
                      _RowItem(label: 'Phone', value: agent.phone),
                      const SizedBox(height: 12),
                      _RowItem(
                          label: 'Branch',
                          value: agent.branch?.name ?? 'Head Office'),
                      const SizedBox(height: 12),
                      _RowItem(
                          label: 'Joined Date',
                          value: dateFmt.format(agent.joiningDate)),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          const Text(
                            'Total Team Deposit Volume',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppColors.muted,
                            ),
                          ),
                          InrText(
                            agent.totalCollectionAmount,
                            style: const TextStyle(
                              fontFamily: 'Space Grotesk',
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        );
      },
      ),
    );
  }
}

class _RowItem extends StatelessWidget {
  const _RowItem({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: context.textMuted,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: context.textPrimary,
          ),
        ),
      ],
    );
  }
}
