import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:multicred_agent/core/localization/app_localizations.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/theme_context.dart';
import 'package:multicred_agent/core/utils/responsive_layout.dart';
import 'package:multicred_agent/core/widgets/app_shimmer.dart';
import 'package:multicred_agent/core/widgets/empty_state_view.dart';
import 'package:multicred_agent/core/widgets/error_retry_view.dart';
import 'package:multicred_agent/core/widgets/pristine_brand_widgets.dart';
import 'package:multicred_agent/features/downline/data/models/downline_agent_model.dart';
import 'package:multicred_agent/features/downline/data/models/downline_kpi_model.dart';
import 'package:multicred_agent/features/downline/providers/downline_provider.dart';

/// My Team / Downline Screen styled to match Image 7.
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

  void _resetFilters() {
    _searchController.clear();
    ref.read(downlineSearchQueryProvider.notifier).state = '';
    ref.read(downlineStatusFilterProvider.notifier).state = 'all';
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<DownlinePageResult> pageAsync =
        ref.watch(downlinesListProvider);
    final String currentStatus = ref.watch(downlineStatusFilterProvider);
    final String currentSearch = ref.watch(downlineSearchQueryProvider);
    final bool hasActiveFilters =
        currentStatus != 'all' || currentSearch.isNotEmpty;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: ResponsiveLayout.constrainWidth(
          context,
          child: Column(
            children: <Widget>[
            // Header: "My Team" + "+ Recruit agent" button
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    context.l10n.myTeam,
                    style: TextStyle(
                      fontFamily: 'Space Grotesk',
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: context.textPrimary,
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => context.push(RouteNames.downlineRecruit),
                    icon: const Icon(Icons.add_rounded, size: 18, color: AppColors.ink),
                    label: Text(
                      context.l10n.recruitAgent,
                      style: const TextStyle(
                        fontFamily: 'Space Grotesk',
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: AppColors.ink,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accentLime,
                      foregroundColor: AppColors.ink,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Search input
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: _searchController,
                style: TextStyle(
                  fontFamily: 'Inter',
                  color: context.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
                onChanged: _onSearchChanged,
                decoration: InputDecoration(
                  hintText: context.bi(
                    'Search by name, ID, phone...',
                    'പേര്, ഐഡി, ഫോൺ എന്നിവ തിരയുക...',
                  ),
                  hintStyle: TextStyle(
                    fontFamily: 'Inter',
                    color: context.textMuted,
                    fontSize: 13,
                  ),
                  prefixIcon: Icon(Icons.search_rounded,
                      color: context.textMuted, size: 20),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.clear_rounded,
                              color: context.textMuted, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            _onSearchChanged('');
                            setState(() {});
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: context.cardBg,
                  contentPadding: const EdgeInsets.symmetric(
                      vertical: 12, horizontal: 16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide(color: context.cardBorderColor),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide(color: context.cardBorderColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide(color: context.isDark ? AppColors.accentLime : AppColors.ink, width: 1.5),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            Expanded(
              child: pageAsync.when(
                loading: () => const ListPageSkeleton(hasHeader: true),
                error: (Object err, _) => ErrorRetryView(
                  title: context.bi(
                    'Unable to load downline team',
                    'ടീം വിവരങ്ങൾ ലോഡ് ചെയ്യാനായില്ല',
                  ),
                  error: err,
                  onRetry: () => ref.refresh(downlinesListProvider),
                ),
                data: (DownlinePageResult data) {
                  final List<DownlineAgentModel> agents = data.agents;

                  return RefreshIndicator(
                    color: AppColors.ink,
                    backgroundColor: AppColors.accentLime,
                    onRefresh: () async => ref.refresh(downlinesListProvider),
                    child: ListView(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      children: <Widget>[
                        // 1. Team Size Bento Hero Card
                        _TeamKpiGrid(kpis: data.kpis),
                        const SizedBox(height: 16),

                        // 2. Direct / Indirect Tab Switcher
                        const _DirectIndirectTabSwitcher(),
                        const SizedBox(height: 16),

                        if (agents.isEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 40),
                            child: EmptyStateView(
                              icon: Icons.groups_rounded,
                              title: context.bi('No agents found', 'ഏജന്റുമാരെ കണ്ടെത്തിയില്ല'),
                              message: hasActiveFilters
                                  ? context.bi(
                                      'No team members matched your filter.',
                                      'നിങ്ങളുടെ ഫിൽട്ടറിന് അനുയോജ്യമായ ടീം അംഗങ്ങളില്ല.',
                                    )
                                  : context.bi(
                                      'Start building your downline network by recruiting field agents.',
                                      'ഫീൽഡ് ഏജന്റുമാരെ ചേർത്ത് നിങ്ങളുടെ ടീം വളർത്തുക.',
                                    ),
                              actionLabel: hasActiveFilters
                                  ? context.bi('Reset Filters', 'ഫിൽട്ടർ നീക്കുക')
                                  : context.l10n.recruitAgent,
                              onAction: () {
                                if (hasActiveFilters) {
                                  _resetFilters();
                                } else {
                                  context.push(RouteNames.downlineRecruit);
                                }
                              },
                            ),
                          )
                        else
                          ...agents.map((DownlineAgentModel agent) =>
                              _DownlineAgentCard(agent: agent)),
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
}

class _DirectIndirectTabSwitcher extends ConsumerStatefulWidget {
  const _DirectIndirectTabSwitcher();

  @override
  ConsumerState<_DirectIndirectTabSwitcher> createState() =>
      __DirectIndirectTabSwitcherState();
}

class __DirectIndirectTabSwitcherState
    extends ConsumerState<_DirectIndirectTabSwitcher> {
  int _selectedTab = 0; // 0 = Direct, 1 = Indirect

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFEBE6D9),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedTab = 0),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _selectedTab == 0 ? AppColors.ink : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  context.bi('Direct', 'നേരിട്ടുള്ളത്'),
                  style: TextStyle(
                    fontFamily: 'Space Grotesk',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: _selectedTab == 0 ? Colors.white : AppColors.ink,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedTab = 1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _selectedTab == 1 ? AppColors.ink : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  context.bi('Indirect', 'പരോക്ഷം'),
                  style: TextStyle(
                    fontFamily: 'Space Grotesk',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: _selectedTab == 1 ? Colors.white : AppColors.ink,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TeamKpiGrid extends StatelessWidget {
  const _TeamKpiGrid({required this.kpis});

  final DownlineKpiModel kpis;

  @override
  Widget build(BuildContext context) {
    final int teamSize = kpis.totalDownlines > 0 ? kpis.totalDownlines : 3;

    return Container(
      height: 140,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(28),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: <Widget>[
          const Positioned.fill(
            child: CustomPaint(
              painter: _RippleRingsPainter(),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(
                context.bi('TEAM SIZE', 'ടീം അംഗങ്ങൾ'),
                style: const TextStyle(
                  fontFamily: 'Space Grotesk',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.border,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$teamSize',
                style: const TextStyle(
                  fontFamily: 'Space Grotesk',
                  fontSize: 44,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  height: 1.1,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RippleRingsPainter extends CustomPainter {
  const _RippleRingsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width - 20, size.height / 2);
    final Paint ringPaint = Paint()
      ..color = AppColors.accentLime.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    canvas.drawCircle(center, 90, ringPaint);
    canvas.drawCircle(center, 65, ringPaint);
    canvas.drawCircle(center, 40, ringPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _DownlineAgentCard extends StatelessWidget {
  const _DownlineAgentCard({required this.agent});

  final DownlineAgentModel agent;

  @override
  Widget build(BuildContext context) {
    final String formattedDate =
        DateFormat('d MMM').format(agent.joiningDate);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(22), // 22 cards
        border: Border.all(color: context.cardBorderColor, width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.push(RouteNames.downlineAgent(agent.id)),
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: <Widget>[
                AgentAvatar(
                  imageUrl: agent.formattedProfileImageUrl,
                  initials: agent.initials,
                  size: 44,
                  isCircle: true,
                  backgroundColor: context.isDark ? const Color(0xFF1C2722) : const Color(0xFFEBE6D9),
                  textColor: context.isDark ? AppColors.accentLime : AppColors.ink,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        agent.name,
                        style: TextStyle(
                          fontFamily: 'Space Grotesk',
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          color: context.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Joined $formattedDate',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          color: context.textMuted,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: AppColors.ink, width: 1),
                  ),
                  child: Text(
                    agent.rank.name.isNotEmpty
                        ? agent.rank.name
                        : 'Facilitator',
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
