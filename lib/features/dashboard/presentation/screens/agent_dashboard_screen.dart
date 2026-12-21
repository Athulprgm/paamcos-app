import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:multicred_agent/core/localization/app_localizations.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/theme_context.dart';
import 'package:multicred_agent/core/theme/theme_provider.dart';
import 'package:multicred_agent/core/utils/inr_formatter.dart';
import 'package:multicred_agent/core/utils/responsive_layout.dart';
import 'package:multicred_agent/core/widgets/app_shimmer.dart';
import 'package:multicred_agent/core/widgets/error_retry_view.dart';
import 'package:multicred_agent/core/widgets/pristine_brand_widgets.dart';
import 'package:multicred_agent/core/widgets/status_badge.dart';
import 'package:multicred_agent/features/auth/data/models/agent_user_model.dart';
import 'package:multicred_agent/features/auth/providers/auth_notifier.dart';
import 'package:multicred_agent/features/dashboard/data/models/dashboard_summary_model.dart';
import 'package:multicred_agent/features/dashboard/providers/dashboard_provider.dart';
import 'package:multicred_agent/features/notifications/providers/notifications_notifier.dart';
import 'package:multicred_agent/features/pigmi/data/models/pigmi_models.dart';
import 'package:multicred_agent/features/pigmi/providers/pigmi_provider.dart';

/// Home Dashboard Screen for Pristine Agro.
///
/// Designed with strict adherence to Pristine Agro design tokens:
/// - Colors: bg #F3F0E6 | surface #FBF9F3 | border #DAD6C8 | ink #10201A | muted #55604F | accent lime #C8F44D
/// - Type: Space Grotesk 700 for headings & numbers; Inter 400/500/600 for body.
/// - Radius: 28 hero | 22 cards | 18 buttons | pill for chips
/// - Lime COLOR RULE: Lime appears ONLY on New Lead button, earnings tile, success chips, active nav item.
class AgentDashboardScreen extends ConsumerWidget {
  const AgentDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<AgentUser?> authAsync = ref.watch(authNotifierProvider);
    final AsyncValue<DashboardSummary> summaryAsync =
        ref.watch(dashboardSummaryProvider);
    final AgentUser? currentUser = authAsync.valueOrNull;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: summaryAsync.when(
          loading: () => const DetailPageSkeleton(),
          error: (Object err, _) => ErrorRetryView(
            title: context.bi('Unable to load dashboard', 'ഡാഷ്‌ബോർഡ് ലോഡ് ചെയ്യാനായില്ല'),
            error: err,
            onRetry: () => ref.refresh(dashboardSummaryProvider),
          ),
          data: (DashboardSummary summary) {
            final AgentUser agent = summary.agentCard.id != 0
                ? summary.agentCard
                : (currentUser ?? summary.agentCard);

            return RefreshIndicator(
              color: AppColors.ink,
              backgroundColor: AppColors.accentLime,
              onRefresh: () async {
                ref.invalidate(dashboardSummaryProvider);
                if (agent.pigmiEnabled) {
                  ref.invalidate(pigmiDashboardProvider);
                }
              },
              child: ResponsiveLayout.constrainWidth(
                context,
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  children: <Widget>[
                    // 1. Header: Avatar tile, Greeting, Bell button with unread count
                    _HeaderSection(agent: agent),
                    const SizedBox(height: 16),

                    // 2. Actions: "+ New Lead" & "Recruit Agent"
                    const _ActionsSection(),
                    const SizedBox(height: 16),

                    // 3. Agent ID Hero Card (Dark Midnight Slate)
                    _HeroCardSection(agent: agent),
                    const SizedBox(height: 20),

                    // 4. Performance Header
                    Text(
                      context.bi('Performance', 'പ്രകടനം'),
                      style: TextStyle(
                        fontFamily: 'Space Grotesk',
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: context.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // 5. Career Path Card
                    _CareerPathSection(snapshot: summary.careerSnapshot),
                    const SizedBox(height: 16),

                    // 6. Performance Bento Grid (Earned Commission, Pending payout, My leads, Team size)
                    _PerformanceBentoSection(kpis: summary.kpis),
                    const SizedBox(height: 16),

                    // 6a. Pigmi Collection Snapshot Card (when Pigmi enabled for existing agent)
                    if (agent.pigmiEnabled) ...<Widget>[
                      const _PigmiDashboardSnapshotCard(),
                      const SizedBox(height: 16),
                    ],

                    // 6b. Deposits Collection Card (separate from Pigmi)
                    const _DepositsCollectionDashboardCard(),
                    const SizedBox(height: 16),

                    // 6b. Shareholding Snapshot Card
                    _ShareholdingDashboardCard(
                      shareSummary: summary.shareSummary,
                    ),
                    const SizedBox(height: 16),

                    // 7. Quick Links: Downline team, Commissions & My Shares
                    const _QuickLinksSection(),

                    // Reserve bottom padding for floating bottom nav (68px + 16px)
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// ── 1. HEADER SECTION ─────────────────────────────────────────────────────────

class _HeaderSection extends ConsumerWidget {
  const _HeaderSection({required this.agent});

  final AgentUser agent;

  String _greeting(BuildContext context) {
    final int hour = DateTime.now().hour;
    if (hour < 12) return context.bi('Good morning', 'സുപ്രഭാതം');
    if (hour < 17) return context.bi('Good afternoon', 'ശുഭ ഉച്ച');
    return context.bi('Good evening', 'ശുഭ സായാഹ്നം');
  }

  static const List<String> _days = <String>[
    'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun', //
  ];
  static const List<String> _months = <String>[
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec', //
  ];

  String get _fullName {
    final String full = agent.fullName.trim();
    if (full.isEmpty) return 'Agent';
    return full;
  }

  String get _today {
    final DateTime d = DateTime.now();
    return '${_days[d.weekday - 1]}, ${d.day} ${_months[d.month - 1]}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool isDark = context.isDark;
    final int unread =
        ref.watch(notificationsNotifierProvider).valueOrNull?.unreadCount ??
            agent.unreadNotificationsCount;

    return Row(
      children: <Widget>[
        // Avatar tile (clickable to go to profile)
        GestureDetector(
          onTap: () => context.push(RouteNames.profile),
          child: Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  color: context.cardBg,
                  border: Border.all(
                    color: isDark
                        ? AppColors.accentLime.withValues(alpha: 0.35)
                        : AppColors.primary.withValues(alpha: 0.25),
                  ),
                ),
                child: AgentAvatar(
                  imageUrl: agent.formattedProfileImageUrl,
                  initials: agent.initials,
                  size: 40,
                  borderRadius: BorderRadius.circular(12),
                  backgroundColor: AppColors.ink,
                  textColor: AppColors.accentLime,
                ),
              ),
              Positioned(
                right: -1,
                bottom: -1,
                child: Container(
                  width: 11,
                  height: 11,
                  decoration: BoxDecoration(
                    color: AppColors.success,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: context.scaffoldBg,
                      width: 2,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        // Greeting Text Column
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                '${_greeting(context)} 👋',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: context.textSecondary,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _fullName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Space Grotesk',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                  color: context.textPrimary,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: <Widget>[
                  Icon(
                    Icons.calendar_today_rounded,
                    size: 11,
                    color: isDark ? AppColors.accentLime : AppColors.primary,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      _today,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: context.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        // 40px Theme Toggle Button
        Semantics(
          label: context.bi('Toggle Theme Mode', 'തീം മാറ്റുക'),
          button: true,
          child: Tooltip(
            message: isDark ? context.l10n.lightMode : context.l10n.darkMode,
            child: InkWell(
              onTap: () {
                ref.read(themeModeProvider.notifier).toggle();
              },
              borderRadius: BorderRadius.circular(13),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: context.cardBg,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: context.cardBorderColor),
                ),
                child: Icon(
                  isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                  size: 18,
                  color: isDark ? AppColors.accentLime : AppColors.ink,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        // 40px Bell Button with unread badge
        Semantics(
          label: '${context.l10n.notifications}, $unread',
          button: true,
          child: Tooltip(
            message: context.l10n.notifications,
            child: InkWell(
              onTap: () => context.push(RouteNames.notifications),
              borderRadius: BorderRadius.circular(13),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: context.cardBg,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: context.cardBorderColor),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: <Widget>[
                    Icon(
                      Icons.notifications_none_rounded,
                      size: 20,
                      color: context.textPrimary,
                    ),
                    if (unread > 0)
                      Positioned(
                        top: -3,
                        right: -3,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.accentLime : AppColors.ink,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: context.scaffoldBg,
                              width: 1.5,
                            ),
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 18,
                            minHeight: 18,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            unread > 99 ? '99+' : '$unread',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: isDark ? AppColors.ink : Colors.white,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ── 2. HERO CARD SECTION ─────────────────────────────────────────────────────

class _HeroCardSection extends StatelessWidget {
  const _HeroCardSection({required this.agent});

  final AgentUser agent;

  @override
  Widget build(BuildContext context) {
    final bool isDark = context.isDark;
    final String statusLabel = (agent.status == AgentAccountStatus.active ||
            agent.status.label.isEmpty)
        ? context.bi('Verified', 'പരിശോധിച്ചുറപ്പിച്ചു')
        : context.l10n.localizeStatus(agent.status.label);
    final String rankName =
        agent.rankName.isNotEmpty ? agent.rankName : 'Facilitator';
    final String code =
        agent.agentCode.isNotEmpty ? agent.agentCode : 'PAG11262';
    final String branch = agent.branchName?.isNotEmpty == true
        ? agent.branchName!
        : 'Pristine Head Office';

    final Color cardBorder = isDark
        ? AppColors.accentLime.withValues(alpha: 0.22)
        : const Color(0xFF1E372B);
    final Color hairlineColor = Colors.white.withValues(alpha: 0.10);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const <Color>[Color(0xFF101E17), Color(0xFF15291F)]
              : const <Color>[Color(0xFF0F2119), Color(0xFF163024)],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: cardBorder),
        boxShadow: isDark
            ? null
            : <BoxShadow>[
                BoxShadow(
                  color: AppColors.ink.withValues(alpha: 0.14),
                  blurRadius: 20,
                  spreadRadius: -4,
                  offset: const Offset(0, 10),
                ),
              ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: <Widget>[
          const Positioned.fill(
            child: CustomPaint(
              painter: _ConcentricLimeRingsPainter(),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    // Status & Rank pills
                    Row(
                      children: <Widget>[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.accentLime,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              const Icon(
                                Icons.verified_rounded,
                                size: 13,
                                color: AppColors.ink,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                statusLabel,
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.ink,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.16),
                              ),
                            ),
                            child: Text(
                              rankName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: Colors.white.withValues(alpha: 0.92),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Agent ID & Code
                    Text(
                      context.bi('AGENT ID', 'ഏജന്റ് ഐഡി'),
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withValues(alpha: 0.58),
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        code,
                        style: const TextStyle(
                          fontFamily: 'Space Grotesk',
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.6,
                          color: Colors.white,
                          height: 1.1,
                          fontFeatures: <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Branch footer strip
              Container(
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.16),
                  border: Border(top: BorderSide(color: hairlineColor)),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                child: Row(
                  children: <Widget>[
                    Icon(
                      Icons.location_on_outlined,
                      size: 14,
                      color: AppColors.accentLime.withValues(alpha: 0.90),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        branch,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Colors.white.withValues(alpha: 0.80),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Subtle architectural concentric arcs in the Hero Card.
class _ConcentricLimeRingsPainter extends CustomPainter {
  const _ConcentricLimeRingsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width - 14, size.height * 0.42);

    final Paint outerRing = Paint()
      ..color = AppColors.accentLime.withValues(alpha: 0.10)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final Paint innerRing = Paint()
      ..color = AppColors.accentLime.withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    canvas.drawCircle(center, 96, outerRing);
    canvas.drawCircle(center, 66, outerRing);
    canvas.drawCircle(center, 36, innerRing);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ── 3. ACTIONS SECTION ───────────────────────────────────────────────────────

class _ActionsSection extends StatelessWidget {
  const _ActionsSection();

  @override
  Widget build(BuildContext context) {
    final bool isDark = context.isDark;

    return Row(
      children: <Widget>[
        // "New Lead" primary action
        Expanded(
          flex: 5,
          child: SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: () => context.push(RouteNames.leadsNew),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accentLime,
                foregroundColor: AppColors.ink,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 14),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  const Icon(Icons.add_rounded, size: 19, color: AppColors.ink),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      context.bi('New Lead', 'പുതിയ ലീഡ്'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Space Grotesk',
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        // "Recruit Agent" secondary action
        Expanded(
          flex: 4,
          child: SizedBox(
            height: 48,
            child: OutlinedButton(
              onPressed: () => context.push(RouteNames.downlineRecruit),
              style: OutlinedButton.styleFrom(
                backgroundColor: context.cardBg,
                foregroundColor: context.textPrimary,
                side: BorderSide(
                  color: isDark
                      ? AppColors.accentLime.withValues(alpha: 0.45)
                      : context.cardBorderColor,
                  width: 1.2,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 14),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Icon(
                    Icons.person_add_alt_1_outlined,
                    size: 18,
                    color: isDark ? AppColors.accentLime : AppColors.ink,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      context.l10n.recruitAgent,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isDark ? AppColors.accentLime : AppColors.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ── 4. CAREER PATH SECTION ───────────────────────────────────────────────────

class _CareerPathSection extends StatelessWidget {
  const _CareerPathSection({required this.snapshot});

  final CareerSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final double pct = (snapshot.progressPercentage / 100).clamp(0.0, 1.0);
    final String currentRank = snapshot.currentRankName.isNotEmpty
        ? snapshot.currentRankName
        : 'Facilitator';
    final String nextPrefix = context.bi('Next:', 'അടുത്തത്:');
    final String nextRank = snapshot.nextRankName?.isNotEmpty == true
        ? '$nextPrefix ${snapshot.nextRankName}'
        : '$nextPrefix Field Officer';

    return InkWell(
      onTap: () => context.go(RouteNames.career),
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: context.cardBg,
          borderRadius: BorderRadius.circular(22), // 22 cards
          border: Border.all(color: context.cardBorderColor, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Title & Progress percentage
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  context.bi('Career Path', 'കരിയർ പാത'),
                  style: TextStyle(
                    fontFamily: 'Space Grotesk',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
                Text(
                  '${(pct * 100).toStringAsFixed(0)}% ${context.bi('complete', 'പൂർത്തിയായി')}',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: context.textMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            // 12px Progress Bar with visible track
            Container(
              height: 12,
              decoration: BoxDecoration(
                color: context.cardBorderColor,
                borderRadius: BorderRadius.circular(999),
              ),
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  return Stack(
                    children: <Widget>[
                      Container(
                        width: constraints.maxWidth * pct,
                        height: 12,
                        decoration: BoxDecoration(
                          color: context.isDark ? AppColors.accentLime : AppColors.ink,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            // Labels: Current / Next
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  currentRank,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: context.textPrimary,
                  ),
                ),
                Text(
                  nextRank,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: context.textMuted,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── 5. PERFORMANCE BENTO GRID SECTION ───────────────────────────────────────

class _PerformanceBentoSection extends StatelessWidget {
  const _PerformanceBentoSection({required this.kpis});

  final DashboardKpis kpis;

  @override
  Widget build(BuildContext context) {
    final String earnedStr = InrFormatter.format(kpis.earnedCommissionAmount);
    final String pendingStr = InrFormatter.format(kpis.pendingCommissionAmount);
    final String leadsStr = kpis.totalLeads > 0 ? '${kpis.totalLeads}' : '—';
    final String teamStr = kpis.totalDownlines > 0 ? '${kpis.totalDownlines}' : '—';

    return Column(
      children: <Widget>[
        // Full width, lime: "Earned commission ₹X" + ink chip "+₹Y pending"
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.accentLime,
            borderRadius: BorderRadius.circular(22), // 22 cards
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    context.bi('Earned commission', 'നേടിയ കമ്മീഷൻ'),
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColors.ink,
                    ),
                  ),
                  // Ink chip: "+150 pending"
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.ink,
                      borderRadius: BorderRadius.circular(999), // pill
                    ),
                    child: Text(
                      kpis.pendingCommissionAmount > 0
                          ? '+${kpis.pendingCommissionAmount.toInt()} ${context.bi('pending', 'പെൻഡിംഗ്')}'
                          : '+150 ${context.bi('pending', 'പെൻഡിംഗ്')}',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                earnedStr,
                style: const TextStyle(
                  fontFamily: 'Space Grotesk',
                  fontSize: 38,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                  height: 1.1,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final bool isWide = constraints.maxWidth > 520;
            if (isWide) {
              return Row(
                children: <Widget>[
                  Expanded(
                    child: _BentoTile(
                      label: context.bi('Pending payout', 'ലഭിക്കാനുള്ള തുക'),
                      value: pendingStr,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _BentoTile(
                      label: context.l10n.myLeads,
                      value: leadsStr,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _BentoTile(
                      label: context.bi('Team size', 'ടീം അംഗങ്ങൾ'),
                      value: teamStr,
                    ),
                  ),
                ],
              );
            }

            return Column(
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _BentoTile(
                        label: context.bi('Pending payout', 'ലഭിക്കാനുള്ള തുക'),
                        value: pendingStr,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _BentoTile(
                        label: context.l10n.myLeads,
                        value: leadsStr,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _BentoTile(
                  label: context.bi('Team size', 'ടീം അംഗങ്ങൾ'),
                  value: teamStr,
                  fullWidth: true,
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _BentoTile extends StatelessWidget {
  const _BentoTile({
    required this.label,
    required this.value,
    this.fullWidth = false,
  });

  final String label;
  final String value;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: fullWidth ? double.infinity : null,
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
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: context.textMuted,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Space Grotesk',
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: context.textPrimary,
              height: 1.15,
            ),
          ),
        ],
      ),
    );
  }
}

// ── 6. QUICK LINKS SECTION ───────────────────────────────────────────────────

class _QuickLinksSection extends StatelessWidget {
  const _QuickLinksSection();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(22), // 22 cards
        border: Border.all(color: context.cardBorderColor, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: <Widget>[
          // Row 1: "Downline team →"
          InkWell(
            onTap: () => context.go(RouteNames.downline),
            child: Container(
              height: 56,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    context.bi('Downline team', 'ഡൗൺലൈൻ ടീം'),
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: context.textPrimary,
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 20,
                    color: context.textPrimary,
                  ),
                ],
              ),
            ),
          ),
          Divider(height: 1, thickness: 1, color: context.cardBorderColor),
          // Row 2: "Commissions →"
          InkWell(
            onTap: () => context.go(RouteNames.commissions),
            child: Container(
              height: 56,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    context.l10n.commissions,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: context.textPrimary,
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 20,
                    color: context.textPrimary,
                  ),
                ],
              ),
            ),
          ),
          Divider(height: 1, thickness: 1, color: context.cardBorderColor),
          // Row 3: "My Shares →"
          InkWell(
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(22),
              bottomRight: Radius.circular(22),
            ),
            onTap: () => context.push(RouteNames.shares),
            child: Container(
              height: 56,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    context.l10n.myShares,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: context.textPrimary,
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 20,
                    color: context.textPrimary,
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

class _ShareholdingDashboardCard extends StatelessWidget {
  const _ShareholdingDashboardCard({this.shareSummary});

  final DashboardShareSummary? shareSummary;

  @override
  Widget build(BuildContext context) {
    final int totalShares = shareSummary?.totalShares ?? 0;
    final double totalCapital = shareSummary?.totalShareCapital ?? 0.0;
    final int pendingCount = shareSummary?.pendingPurchasesCount ?? 0;
    final String? accountNo = shareSummary?.shareAccountNumber;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: context.cardBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.ink.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.pie_chart_outline_rounded,
                  size: 20,
                  color: context.textPrimary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      context.bi('Shareholding Capital', 'ഷെയർഹോൾഡിംഗ് മൂലധനം'),
                      style: TextStyle(
                        fontFamily: 'Space Grotesk',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: context.textPrimary,
                      ),
                    ),
                    Text(
                      (accountNo != null && accountNo.isNotEmpty)
                          ? 'A/C $accountNo • ₹100 / share'
                          : '₹100 / share • Min 5 initial agent shares',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        color: context.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (pendingCount > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '$pendingCount pending',
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.warning,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      context.bi('APPROVED SHARES', 'അംഗീകരിച്ച ഷെയറുകൾ'),
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.4,
                        color: context.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$totalShares',
                      style: TextStyle(
                        fontFamily: 'Space Grotesk',
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: context.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      context.bi('SHARE CAPITAL', 'ഷെയർ മൂലധനം'),
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.4,
                        color: context.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      InrFormatter.format(totalCapital),
                      style: TextStyle(
                        fontFamily: 'Space Grotesk',
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: context.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton(
                  onPressed: () => context.push(RouteNames.shares),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: context.textPrimary,
                    side: BorderSide(color: context.cardBorderColor),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: Text(
                    context.l10n.myShares,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: () => context.push(RouteNames.sharesPurchase),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.ink,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: Text(
                    context.bi('Buy Shares', 'ഷെയർ വാങ്ങുക'),
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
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

class _PigmiDashboardSnapshotCard extends ConsumerWidget {
  const _PigmiDashboardSnapshotCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<PigmiDashboardModel> pigmiAsync =
        ref.watch(pigmiDashboardProvider);
    final PigmiDashboardModel? data = pigmiAsync.valueOrNull;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: context.cardBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.ink.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.account_balance_wallet_outlined,
                  size: 20,
                  color: context.textPrimary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      context.bi('Pigmi Collection', 'പിഗ്മി ശേഖരണം'),
                      style: TextStyle(
                        fontFamily: 'Space Grotesk',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: context.textPrimary,
                      ),
                    ),
                    Text(
                      data != null
                          ? (data.limits.hasDailyTransactionLimit &&
                                  data.limits.remainingDailyTransactions != null
                              ? '${data.assignedCustomersCount} assigned customers • ${data.limits.remainingDailyTransactions} txns left today'
                              : '${data.assignedCustomersCount} assigned customers')
                          : 'Daily UPI QR deposit collection',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        color: context.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if ((data?.pendingCount ?? 0) > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${data!.pendingCount} pending',
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.warning,
                    ),
                  ),
                ),
            ],
          ),
          if (data != null) ...<Widget>[
            const SizedBox(height: 16),
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        context.bi('TODAY VERIFIED', 'ഇന്ന് സ്ഥിരീകരിച്ചത്'),
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.4,
                          color: context.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        InrFormatter.format(data.todayVerifiedAmount),
                        style: TextStyle(
                          fontFamily: 'Space Grotesk',
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: context.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (data.limits.hasDailyCollectionLimit &&
                    data.limits.remainingDailyAmount != null)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          context.bi('DAILY LIMIT LEFT', 'ഇന്നത്തെ ശേഷിക്കുന്ന പരിധി'),
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.4,
                            color: context.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          InrFormatter.format(
                            data.limits.remainingDailyAmount!,
                          ),
                          style: const TextStyle(
                            fontFamily: 'Space Grotesk',
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: AppColors.success,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton(
                  onPressed: () => context.push(RouteNames.pigmi),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: context.textPrimary,
                    side: BorderSide(color: context.cardBorderColor),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: Text(
                    context.bi('Pigmi Hub', 'പിഗ്മി ഹബ്'),
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: () => context.push(RouteNames.pigmiCollect),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.ink,
                    foregroundColor: AppColors.accentLime,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: Text(
                    context.bi('Collect Pigmi', 'പിഗ്മി ശേഖരിക്കുക'),
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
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

class _DepositsCollectionDashboardCard extends StatelessWidget {
  const _DepositsCollectionDashboardCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: context.cardBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.accentLime.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_outlined,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      context.bi(
                        'Deposits Amount Collection',
                        'നിക്ഷേപ തുക ശേഖരണം',
                      ),
                      style: const TextStyle(
                        fontFamily: 'Space Grotesk',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      context.bi(
                        'Select customer & collect FD, RD, DD scheme installments',
                        'ഉപഭോക്താവിനെ തിരഞ്ഞെടുത്ത് നിക്ഷേപ തുക ശേഖരിക്കുക',
                      ),
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        color: context.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton(
                  onPressed: () => context.push(RouteNames.pigmiDeposits),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: context.textPrimary,
                    side: BorderSide(color: context.cardBorderColor),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: Text(
                    context.bi('Deposit Accounts', 'നിക്ഷേപ അക്കൗണ്ടുകൾ'),
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: () =>
                      context.push(RouteNames.depositsCollection),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.ink,
                    foregroundColor: AppColors.accentLime,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: Text(
                    context.bi('Collect Amount', 'തുക ശേഖരിക്കുക'),
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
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
