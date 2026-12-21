import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:multicred_agent/core/localization/app_localizations.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/theme_context.dart';
import 'package:multicred_agent/core/theme/theme_provider.dart';
import 'package:multicred_agent/core/utils/inr_formatter.dart';
import 'package:multicred_agent/core/utils/nav_extensions.dart';
import 'package:multicred_agent/core/utils/responsive_layout.dart';
import 'package:multicred_agent/core/utils/url_launcher_helper.dart';
import 'package:multicred_agent/core/widgets/app_shimmer.dart';
import 'package:multicred_agent/core/widgets/empty_state_view.dart';
import 'package:multicred_agent/core/widgets/error_retry_view.dart';
import 'package:multicred_agent/features/auth/data/models/agent_user_model.dart';
import 'package:multicred_agent/features/auth/providers/auth_notifier.dart';
import 'package:multicred_agent/features/notifications/providers/notifications_notifier.dart';
import 'package:multicred_agent/features/pigmi/data/models/pigmi_models.dart';
import 'package:multicred_agent/features/pigmi/presentation/widgets/pigmi_ui_widgets.dart';
import 'package:multicred_agent/features/pigmi/providers/pigmi_provider.dart';

/// Pigmi Hub / Dashboard Screen — Premium edition.
///
/// Continuous forest-green (#073424) header surface extending behind the status bar,
/// through Cash, UPI, and Awaiting breakdown. Ends just above "Your next stop".
class PigmiDashboardScreen extends ConsumerStatefulWidget {
  const PigmiDashboardScreen({super.key, this.isRootHome = false});

  final bool isRootHome;

  @override
  ConsumerState<PigmiDashboardScreen> createState() =>
      _PigmiDashboardScreenState();
}

class _PigmiDashboardScreenState extends ConsumerState<PigmiDashboardScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _customersSectionKey = GlobalKey();

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToCustomers() {
    final BuildContext? targetContext = _customersSectionKey.currentContext;
    if (targetContext != null) {
      Scrollable.ensureVisible(
        targetContext,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void _setFilter(String value, {bool scrollToCustomers = false}) {
    ref.read(pigmiCustomerFilterProvider.notifier).state = value;
    if (scrollToCustomers) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToCustomers();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AgentUser? agent = ref.watch(authNotifierProvider).valueOrNull;
    final AsyncValue<PigmiDashboardModel> dashAsync =
        ref.watch(pigmiDashboardProvider);
    final AsyncValue<PigmiCustomersPageModel> allCustomersAsync =
        ref.watch(pigmiAllCustomersProvider);
    final AsyncValue<PigmiCustomersPageModel> customersAsync =
        ref.watch(pigmiCustomersProvider);
    final String filter = ref.watch(pigmiCustomerFilterProvider);

    final bool isDark = context.isDark;
    final Color scaffoldBg = Theme.of(context).scaffoldBackgroundColor;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarBrightness: Brightness.dark,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: scaffoldBg,
        systemNavigationBarIconBrightness:
            isDark ? Brightness.light : Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: scaffoldBg,
        body: Stack(
          children: <Widget>[
            // Ambient background glow for depth in the body
            Positioned(
              top: 240,
              left: -80,
              child: _GlowBlob(
                size: 320,
                color: AppColors.accentLime
                    .withValues(alpha: context.isDark ? 0.08 : 0.18),
              ),
            ),
            dashAsync.when(
              loading: () => const SafeArea(
                bottom: false,
                child: DetailPageSkeleton(),
              ),
              error: (Object err, _) => SafeArea(
                bottom: false,
                child: ErrorRetryView(
                  title: context.bi(
                    'Unable to load Pigmi Dashboard',
                    'പിഗ്മി ഡാഷ്‌ബോർഡ് ലോഡ് ചെയ്യാനായില്ല',
                  ),
                  error: err,
                  onRetry: () {
                    ref.invalidate(pigmiDashboardProvider);
                    ref.invalidate(pigmiAllCustomersProvider);
                    ref.invalidate(pigmiCustomersProvider);
                  },
                ),
              ),
              data: (PigmiDashboardModel dash) {
                final List<PigmiCustomerModel>? allCustomers =
                    allCustomersAsync.valueOrNull?.customers;
                final int syncedWaitingCount = allCustomers != null
                    ? allCustomers.where(_isCustomerWaitingToday).length
                    : dash.missedTodayCount;
                final int syncedPaidTodayCount = allCustomers != null
                    ? allCustomers.where(_isCustomerPaidToday).length
                    : dash.collectedTodayCount;
                final int syncedTotalCount = allCustomers != null
                    ? allCustomers.length
                    : dash.assignedCustomersCount;
                int i = 0;
                return AnnotatedRegion<SystemUiOverlayStyle>(
                  value: SystemUiOverlayStyle(
                    statusBarColor: Colors.transparent,
                    statusBarBrightness: Brightness.dark,
                    statusBarIconBrightness: Brightness.light,
                    systemNavigationBarColor: scaffoldBg,
                    systemNavigationBarIconBrightness:
                        isDark ? Brightness.light : Brightness.dark,
                  ),
                  child: RefreshIndicator(
                    color: AppColors.ink,
                    backgroundColor: AppColors.accentLime,
                    onRefresh: () async {
                      ref.invalidate(pigmiDashboardProvider);
                      ref.invalidate(pigmiAllCustomersProvider);
                      ref.invalidate(pigmiCustomersProvider);
                    },
                    child: ResponsiveLayout.constrainWidth(
                      context,
                      child: ListView(
                        controller: _scrollController,
                        padding: EdgeInsets.zero,
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        children: <Widget>[
                          // Full-width continuous forest-green (#073424) header
                          _Reveal(
                            index: i++,
                            child: _PigmiContinuousHeaderSection(
                              agent: agent,
                              dash: dash,
                              isRootHome: widget.isRootHome,
                              waitingCountOverride: syncedWaitingCount,
                              paidTodayCountOverride: syncedPaidTodayCount,
                              totalCountOverride: syncedTotalCount,
                              onWaitingTap: () => _setFilter(
                                'missed_today',
                                scrollToCustomers: true,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                _Reveal(
                                  index: i++,
                                  child: _UpNextCard(
                                    customers: allCustomers ??
                                        const <PigmiCustomerModel>[],
                                    onCollect: (PigmiCustomerModel c) =>
                                        context.push(
                                      '${RouteNames.pigmiCollect}?accountId=${c.pigmiCustomerAccountId}',
                                    ),
                                    onOpen: (PigmiCustomerModel c) =>
                                        context.push(
                                      RouteNames.pigmiCustomerOf(
                                        c.pigmiCustomerAccountId,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 14),
                                _Reveal(
                                  index: i++,
                                  child: _PigmiQuickActions(
                                    dueCount: syncedWaitingCount,
                                    onDueTap: () => _setFilter(
                                      'missed_today',
                                      scrollToCustomers: true,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 14),
                                _Reveal(
                                  index: i++,
                                  child: Card(
                                    margin: EdgeInsets.zero,
                                    child: Padding(
                                      padding: const EdgeInsets.all(14),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Wrap(
                                            alignment:
                                                WrapAlignment.spaceBetween,
                                            crossAxisAlignment:
                                                WrapCrossAlignment.center,
                                            spacing: 8,
                                            runSpacing: 8,
                                            children: <Widget>[
                                              Text(
                                                'All Deposit Schemes',
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .titleMedium
                                                    ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                              ),
                                              Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: <Widget>[
                                                  TextButton.icon(
                                                    onPressed: () =>
                                                        context.push(
                                                      RouteNames.pigmiDeposits,
                                                    ),
                                                    icon: const Icon(
                                                      Icons.layers_outlined,
                                                      size: 18,
                                                    ),
                                                    label:
                                                        const Text('Accounts'),
                                                  ),
                                                  const SizedBox(width: 4),
                                                  FilledButton.tonalIcon(
                                                    style: FilledButton
                                                        .styleFrom(
                                                      minimumSize:
                                                          const Size(0, 40),
                                                    ),
                                                    onPressed: () =>
                                                        context.push(
                                                      RouteNames
                                                          .depositsCollection,
                                                    ),
                                                    icon: const Icon(
                                                      Icons.payments_outlined,
                                                      size: 18,
                                                    ),
                                                    label:
                                                        const Text('Collect'),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          Wrap(
                                            spacing: 10,
                                            runSpacing: 8,
                                            children: <Widget>[
                                              Chip(
                                                label: Text(
                                                  'Deposits: ${dash.assignedDepositAccountsCount}',
                                                ),
                                              ),
                                              Chip(
                                                label: Text(
                                                  'Due Today: ${dash.todayDueCollectionsCount}',
                                                ),
                                              ),
                                              Chip(
                                                label: Text(
                                                  'Upcoming: ${dash.upcomingInstallmentsCount}',
                                                ),
                                              ),
                                              Chip(
                                                label: Text(
                                                  'Overdue: ${dash.overduePaymentsCount}',
                                                ),
                                              ),
                                            ],
                                          ),
                                          if (dash.limits
                                              .allowNewCustomerRegistration) ...<Widget>[
                                            const SizedBox(height: 10),
                                            OutlinedButton.icon(
                                              onPressed: () => context.push(
                                                RouteNames.pigmiCustomerNew,
                                              ),
                                              icon: const Icon(
                                                Icons.person_add_alt_1_rounded,
                                                size: 18,
                                              ),
                                              label: const Text(
                                                'Register New Customer',
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 14),
                                _Reveal(
                                  index: i++,
                                  child: _TodayRouteCard(
                                    dash: dash,
                                    waitingCountOverride: syncedWaitingCount,
                                    paidTodayCountOverride:
                                        syncedPaidTodayCount,
                                    totalCountOverride: syncedTotalCount,
                                    onWaitingTap: () => _setFilter(
                                      'missed_today',
                                      scrollToCustomers: true,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 28),
                                _Reveal(
                                  index: i++,
                                  child: _SectionHeading(
                                    title: context.bi(
                                      'This month so far',
                                      'ഈ മാസം ഇതുവരെ',
                                    ),
                                    subtitle: context.bi(
                                      'Every rupee you have helped people save',
                                      'നിങ്ങൾ ആളുകളെ സമ്പാദിക്കാൻ സഹായിച്ച ഓരോ രൂപയും',
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 14),
                                _Reveal(
                                  index: i++,
                                  child: _PigmiOverviewBento(dash: dash),
                                ),
                                if (dash.limits.hasAnyLimit) ...<Widget>[
                                  const SizedBox(height: 28),
                                  _Reveal(
                                    index: i++,
                                    child: _SectionHeading(
                                      title: context.bi(
                                        'How much more you can collect',
                                        'ഇനി എത്ര തുക ശേഖരിക്കാം',
                                      ),
                                      subtitle: context.bi(
                                        'Your limits, updated as you go',
                                        'നിങ്ങളുടെ പരിധികൾ തത്സമയം പുതുക്കുന്നു',
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  _Reveal(
                                    index: i++,
                                    child: _PigmiLimitsGrid(
                                      limits: dash.limits,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 28),
                                _Reveal(
                                  index: i++,
                                  child: _SectionHeading(
                                    key: _customersSectionKey,
                                    title: context.bi(
                                      'Your customers',
                                      'നിങ്ങളുടെ ഉപഭോക്താക്കൾ',
                                    ),
                                    subtitle:
                                        '$syncedTotalCount ${context.bi('families trust you with their savings', 'കുടുംബങ്ങൾ നിങ്ങളുടെ സേവനത്തിൽ വിശ്വസിക്കുന്നു')}',
                                    actionLabel: context.l10n.history,
                                    onActionTap: () => context
                                        .push(RouteNames.pigmiHistory),
                                  ),
                                ),
                                const SizedBox(height: 14),

                                // Search
                                PigmiSearchBar(
                                  controller: _searchController,
                                  hintText: context.bi(
                                    'Find someone by name, account or phone',
                                    'പേര്, അക്കൗണ്ട് അല്ലെങ്കിൽ ഫോൺ തിരയുക',
                                  ),
                                  onChanged: (String val) {
                                    setState(() {});
                                    ref
                                        .read(
                                          pigmiCustomerSearchProvider.notifier,
                                        )
                                        .state = val;
                                  },
                                  onClear: () {
                                    _searchController.clear();
                                    setState(() {});
                                    ref
                                        .read(
                                          pigmiCustomerSearchProvider.notifier,
                                        )
                                        .state = '';
                                  },
                                ),
                                const SizedBox(height: 12),

                                // Filters
                                SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  physics: const BouncingScrollPhysics(),
                                  child: Row(
                                    children: <Widget>[
                                      _FilterChip(
                                        label: context.tr('all'),
                                        icon: Icons.apps_rounded,
                                        selected: filter.isEmpty,
                                        onTap: () => _setFilter(''),
                                      ),
                                      _FilterChip(
                                        label: context.bi(
                                          'Waiting',
                                          'കാത്തിരിക്കുന്നു',
                                        ),
                                        icon: Icons.schedule_rounded,
                                        count: syncedWaitingCount,
                                        selected: filter == 'missed_today',
                                        onTap: () => _setFilter('missed_today'),
                                      ),
                                      _FilterChip(
                                        label: context.bi(
                                          'Paid today',
                                          'ഇന്ന് നൽകി',
                                        ),
                                        icon: Icons.task_alt_rounded,
                                        count: syncedPaidTodayCount,
                                        selected: filter == 'collected_today',
                                        onTap: () =>
                                            _setFilter('collected_today'),
                                      ),
                                      _FilterChip(
                                        label: context.l10n.completed,
                                        icon: Icons.workspace_premium_outlined,
                                        selected: filter == 'completed',
                                        onTap: () => _setFilter('completed'),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 14),

                                // Customer list (normal Pigmi collection customers only)
                                customersAsync.when(
                                  loading: () => const Padding(
                                    padding: EdgeInsets.symmetric(
                                      vertical: 28,
                                    ),
                                    child: Center(
                                      child: CircularProgressIndicator(),
                                    ),
                                  ),
                                  error: (Object e, _) => ErrorRetryView(
                                    title:
                                        'Could not load assigned customers',
                                    error: e,
                                    onRetry: () => ref.invalidate(
                                      pigmiCustomersProvider,
                                    ),
                                  ),
                                  data: (PigmiCustomersPageModel page) {
                                    final List<PigmiCustomerModel>
                                        displayedCustomers =
                                        filter == 'missed_today'
                                            ? page.customers
                                                .where(_isCustomerWaitingToday)
                                                .toList()
                                            : page.customers;

                                    if (displayedCustomers.isEmpty) {
                                      return const EmptyStateView(
                                        icon: Icons.people_outline_rounded,
                                        title: 'No one here yet',
                                        message:
                                            'Add your first saver, or ask your branch admin to assign customers to you.',
                                      );
                                    }
                                    int c = 0;
                                    return Column(
                                      children: displayedCustomers
                                          .map(
                                            (PigmiCustomerModel customer) =>
                                                _Reveal(
                                              index: math.min(c++, 8),
                                              child: _CustomerCard(
                                                customer: customer,
                                                onTap: () => context.push(
                                                  RouteNames.pigmiCustomerOf(
                                                    customer
                                                        .pigmiCustomerAccountId,
                                                  ),
                                                ),
                                                onCollect: () => context.push(
                                                  '${RouteNames.pigmiCollect}?accountId=${customer.pigmiCustomerAccountId}',
                                                ),
                                              ),
                                            ),
                                          )
                                          .toList(),
                                    );
                                  },
                                ),

                                // Bottom safe spacing for floating nav bar
                                const SizedBox(height: 110),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// SHARED DECOR & MOTION
// ═════════════════════════════════════════════════════════════════════════════

/// Staggered fade + slide-up entrance.
class _Reveal extends StatelessWidget {
  const _Reveal({required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final int delay = 70 * index;
    final int total = 420 + delay;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(delay / total, 1, curve: Curves.easeOutCubic),
      builder: (BuildContext context, double t, Widget? c) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 18 * (1 - t)),
          child: c,
        ),
      ),
      child: child,
    );
  }
}

class _GlowBlob extends StatelessWidget {
  const _GlowBlob({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: <Color>[color, color.withValues(alpha: 0)],
          ),
        ),
      ),
    );
  }
}

/// Animated INR count-up text.
class _CountUpInr extends StatelessWidget {
  const _CountUpInr({required this.value, required this.style});

  final double value;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value),
      duration: const Duration(milliseconds: 1100),
      curve: Curves.easeOutExpo,
      builder: (BuildContext context, double v, _) => Text(
        InrFormatter.formatWhole(v),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: style,
      ),
    );
  }
}

/// Circular progress ring painter.
class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.trackColor,
    required this.color,
    this.stroke = 8,
    this.gradient,
  });

  final double progress;
  final Color trackColor;
  final Color color;
  final double stroke;
  final List<Color>? gradient;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = (Offset.zero & size).deflate(stroke / 2);
    final Paint track = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawArc(rect, 0, math.pi * 2, false, track);

    if (progress <= 0) return;
    final Paint arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    if (gradient != null) {
      arc.shader = SweepGradient(
        startAngle: 0,
        endAngle: math.pi * 2,
        colors: gradient!,
        transform: const GradientRotation(-math.pi / 2),
      ).createShader(rect);
    } else {
      arc.color = color;
    }
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * progress.clamp(0.0, 1.0),
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.progress != progress ||
      old.color != color ||
      old.trackColor != trackColor;
}

class _IconBadge extends StatelessWidget {
  const _IconBadge({
    required this.icon,
    required this.bg,
    required this.fg,
    this.size = 38,
  });

  final IconData icon;
  final Color bg;
  final Color fg;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(size * 0.34),
      ),
      alignment: Alignment.center,
      child: Icon(icon, size: size * 0.5, color: fg),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    super.key,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onActionTap,
  });

  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onActionTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        Container(
          width: 4,
          height: subtitle != null ? 38 : 22,
          margin: const EdgeInsets.only(right: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[AppColors.accentLime, AppColors.emerald],
            ),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: TextStyle(
                  fontFamily: 'Space Grotesk',
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                  color: context.textPrimary,
                ),
              ),
              if (subtitle != null) ...<Widget>[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    color: context.textMuted,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (actionLabel != null && onActionTap != null)
          Material(
            color: context.cardBg,
            shape: StadiumBorder(
              side: BorderSide(color: context.cardBorderColor),
            ),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: onActionTap,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      actionLabel!,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: context.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.arrow_outward_rounded,
                      size: 15,
                      color: context.textPrimary,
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

// ═════════════════════════════════════════════════════════════════════════════
// CONTINUOUS FOREST-GREEN HEADER SURFACE (#073424)
// ═════════════════════════════════════════════════════════════════════════════

class _PigmiContinuousHeaderSection extends ConsumerWidget {
  const _PigmiContinuousHeaderSection({
    required this.agent,
    required this.dash,
    required this.isRootHome,
    this.waitingCountOverride,
    this.paidTodayCountOverride,
    this.totalCountOverride,
    this.onWaitingTap,
  });

  final AgentUser? agent;
  final PigmiDashboardModel dash;
  final bool isRootHome;
  final int? waitingCountOverride;
  final int? paidTodayCountOverride;
  final int? totalCountOverride;
  final VoidCallback? onWaitingTap;

  static const List<String> _days = <String>[
    'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun',
  ];
  static const List<String> _months = <String>[
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  (String, IconData) _greeting(BuildContext context) {
    final int hour = DateTime.now().hour;
    if (hour < 12) {
      return (context.bi('Good morning', 'സുപ്രഭാതം'), Icons.wb_twilight_rounded);
    }
    if (hour < 17) {
      return (context.bi('Good afternoon', 'ശുഭ ഉച്ച'), Icons.wb_sunny_rounded);
    }
    return (context.bi('Good evening', 'ശുഭ സായാഹ്നം'), Icons.nightlight_round);
  }

  String get _today {
    final DateTime d = DateTime.now();
    return '${_days[d.weekday - 1]}, ${d.day} ${_months[d.month - 1]}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final double topInset = MediaQuery.paddingOf(context).top;
    final bool isDark = context.isDark;
    final int unread =
        ref.watch(notificationsNotifierProvider).valueOrNull?.unreadCount ??
            agent?.unreadNotificationsCount ??
            0;

    final int dueCount = waitingCountOverride ?? dash.missedTodayCount;
    final int collectedCount =
        paidTodayCountOverride ?? dash.collectedTodayCount;
    final PigmiLimitsModel limits = dash.limits;
    final bool hasDailyLimit = limits.hasDailyCollectionLimit;
    final int totalCount = totalCountOverride ?? dash.assignedCustomersCount;
    final double completionRatio = hasDailyLimit
        ? (dash.todaySubmittedAmount / limits.dailyCollectionLimit!)
            .clamp(0.0, 1.0)
        : (totalCount > 0
            ? (collectedCount / totalCount).clamp(0.0, 1.0)
            : 1.0);
    final String gaugeSublabel = hasDailyLimit ? 'of limit' : 'covered';
    final bool qrEnabled = dash.bankQr.qrEnabled;

    const Color heroInk = Colors.white;
    final Color heroMuted = Colors.white.withValues(alpha: 0.78);
    final Color heroSurface = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.white.withValues(alpha: 0.16);
    final Color heroBorder = isDark
        ? Colors.white.withValues(alpha: 0.16)
        : Colors.white.withValues(alpha: 0.28);

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0B3D1E) : null,
        gradient: isDark
            ? null
            : const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[Color(0xFF0E6330), Color(0xFF0A4D24)],
              ),
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(28),
        ),
        border: isDark
            ? const Border(
                bottom: BorderSide(color: Color(0xFF14522B)),
              )
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: <Widget>[
          // Background subtle concentric rings for visual richness
          Positioned.fill(
            child: CustomPaint(
              painter: PigmiConcentricRingsPainter(
                color: isDark
                    ? AppColors.accentLime.withValues(alpha: 0.08)
                    : Colors.white.withValues(alpha: 0.14),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20, topInset + 14, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                // 1. Greeting row
                _buildGreetingRow(
                  context,
                  ref,
                  unread,
                  isDark,
                  heroInk: heroInk,
                  heroMuted: heroMuted,
                  heroSurface: heroSurface,
                  heroBorder: heroBorder,
                ),

                const SizedBox(height: 16),

                // 2. Waiting-customer banner
                _buildWaitingBanner(
                  context,
                  dueCount,
                  collectedCount,
                  isDark,
                  onTap: onWaitingTap,
                ),

                const SizedBox(height: 18),

                // 3. Today's collection
                _buildTodaysCollectionRow(
                  context,
                  completionRatio,
                  gaugeSublabel,
                  qrEnabled,
                  isDark,
                  heroInk: heroInk,
                  heroMuted: heroMuted,
                ),

                const SizedBox(height: 18),

                // 4. Payment breakdown
                _buildPaymentBreakdownRow(context, isDark, heroInk, heroMuted),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGreetingRow(
    BuildContext context,
    WidgetRef ref,
    int unread,
    bool isDark, {
    required Color heroInk,
    required Color heroMuted,
    required Color heroSurface,
    required Color heroBorder,
  }) {
    final (String greet, IconData _) = _greeting(context);
    final String agentName = agent?.fullName.trim().isNotEmpty == true
        ? agent!.fullName.trim()
        : 'Agent';

    return Row(
      children: <Widget>[
        if (!isRootHome) ...<Widget>[
          PigmiHeaderIconButton(
            icon: Icons.arrow_back_ios_new_rounded,
            tooltip: 'Back',
            size: 48,
            iconColor: heroInk,
            backgroundColor: heroSurface,
            borderColor: heroBorder,
            onTap: () => context.safePop(RouteNames.dashboard),
          ),
          const SizedBox(width: 12),
        ],

        // Charcoal/Lime rounded-square avatar with agent's initials
        GestureDetector(
          onTap: () => context.push(RouteNames.profile),
          child: Semantics(
            label: 'Agent profile avatar',
            button: true,
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.accentLime,
                borderRadius: BorderRadius.circular(14),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: AppColors.accentLime.withValues(alpha: 0.30),
                    blurRadius: 10,
                    spreadRadius: -2,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Text(
                agent?.initials ?? 'A',
                style: const TextStyle(
                  fontFamily: 'Space Grotesk',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),

        // Greeting & Agent Name + localized date below
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                '$greet 👋',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: heroMuted,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                agentName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Space Grotesk',
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                  color: heroInk,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: <Widget>[
                  Icon(
                    Icons.calendar_today_rounded,
                    size: 13,
                    color: heroMuted,
                  ),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      _today,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: heroMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),

        // Theme toggle button in matching outlined style (at least 48dp)
        PigmiHeaderIconButton(
          icon: isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
          iconColor: heroInk,
          backgroundColor: heroSurface,
          borderColor: heroBorder,
          tooltip: isDark ? context.l10n.lightMode : context.l10n.darkMode,
          size: 48,
          onTap: () => ref.read(themeModeProvider.notifier).toggle(),
        ),
        const SizedBox(width: 8),

        // Notification bell button in matching outlined style (at least 48dp)
        PigmiHeaderIconButton(
          icon: Icons.notifications_none_rounded,
          iconColor: heroInk,
          backgroundColor: heroSurface,
          borderColor: heroBorder,
          badgeBgColor: AppColors.accentLime,
          badgeTextColor: AppColors.ink,
          tooltip: context.l10n.notifications,
          badgeCount: unread,
          size: 48,
          onTap: () => context.push(RouteNames.notifications),
        ),
      ],
    );
  }

  Widget _buildWaitingBanner(
    BuildContext context,
    int dueCount,
    int collectedCount,
    bool isDark, {
    VoidCallback? onTap,
  }) {
    final String text;
    final IconData bannerIcon;

    if (dueCount > 0) {
      bannerIcon = Icons.access_time_rounded;
      text = dueCount == 1
          ? context.bi(
              '1 customer waiting today',
              'ഇന്ന് 1 ഉപഭോക്താവ് കാത്തിരിക്കുന്നു',
            )
          : '$dueCount ${context.bi('customers waiting today', 'ഉപഭോക്താക്കൾ ഇന്ന് കാത്തിരിക്കുന്നു')}';
    } else if (collectedCount > 0) {
      bannerIcon = Icons.check_circle_rounded;
      text = context.bi(
        "Everyone's covered today. Lovely work!",
        'ഇന്നത്തെ എല്ലാവരെയും ശേഖരിച്ചു. മികച്ച പ്രകടനം!',
      );
    } else {
      bannerIcon = Icons.wb_sunny_rounded;
      text = context.bi(
        "Let's make today a good one",
        'ഇന്നത്തെ ദിവസം മികച്ചതാക്കാം',
      );
    }

    final Widget content = Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF14522B)
            : Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: <Widget>[
          Icon(
            bannerIcon,
            size: 18,
            color: isDark ? AppColors.accentLime : AppColors.ink,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : AppColors.ink,
                height: 1.2,
              ),
            ),
          ),
        ],
      ),
    );

    if (onTap != null && dueCount > 0) {
      return _PressableScale(
        onTap: onTap,
        child: content,
      );
    }
    return content;
  }

  Widget _buildTodaysCollectionRow(
    BuildContext context,
    double completionRatio,
    String gaugeSublabel,
    bool qrEnabled,
    bool isDark, {
    required Color heroInk,
    required Color heroMuted,
  }) {
    final String collectionCountText = dash.todayCollectionsCount == 1
        ? context.bi('1 collection today', 'ഇന്ന് 1 ശേഖരണം')
        : '${dash.todayCollectionsCount} ${context.bi('collections today', 'ശേഖരണങ്ങൾ ഇന്ന്')}';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        // Today's collection label, amount & count
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                context.bi("TODAY'S COLLECTION", 'ഇന്നത്തെ ശേഖരണം').toUpperCase(),
                style: TextStyle(
                  fontFamily: 'Space Grotesk',
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: heroMuted,
                ),
              ),
              const SizedBox(height: 3),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: _CountUpInr(
                  value: dash.todayVerifiedAmount,
                  style: TextStyle(
                    fontFamily: 'Space Grotesk',
                    fontSize: 34,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -1.2,
                    color: heroInk,
                    height: 1.05,
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                collectionCountText,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: heroMuted,
                ),
              ),
              if (dash.todaySubmittedAmount > 0) ...<Widget>[
                const SizedBox(height: 6),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.accentLime.withValues(alpha: 0.18)
                            : AppColors.ink,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const Icon(
                            Icons.north_east_rounded,
                            size: 11,
                            color: AppColors.accentLime,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            InrFormatter.formatWhole(dash.todaySubmittedAmount),
                            style: const TextStyle(
                              fontFamily: 'Space Grotesk',
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.accentLime,
                              fontFeatures: <FontFeature>[
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        context.bi('handed in, being verified', 'കൈമാറി, പരിശോധിക്കുന്നു'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11.5,
                          color: heroMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 12),

        // UPI ready pill & circular coverage indicator
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: qrEnabled
                    ? (isDark
                        ? AppColors.accentLime.withValues(alpha: 0.18)
                        : AppColors.ink)
                    : AppColors.danger.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: qrEnabled
                      ? (isDark
                          ? AppColors.accentLime.withValues(alpha: 0.35)
                          : AppColors.ink)
                      : AppColors.danger.withValues(alpha: 0.40),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: qrEnabled
                          ? AppColors.accentLime
                          : AppColors.danger,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    qrEnabled
                        ? context.bi('UPI ready', 'UPI തയാറാണ്')
                        : context.bi('UPI paused', 'UPI നിർത്തിവച്ചു'),
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: qrEnabled
                          ? AppColors.accentLime
                          : AppColors.danger,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            _DailyGauge(
              ratio: completionRatio,
              sublabel: gaugeSublabel,
              isDark: isDark,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPaymentBreakdownRow(
    BuildContext context,
    bool isDark,
    Color heroInk,
    Color heroMuted,
  ) {
    return Column(
      children: <Widget>[
        Container(
          height: 1,
          width: double.infinity,
          color: heroInk.withValues(alpha: 0.12),
        ),
        const SizedBox(height: 14),
        Row(
          children: <Widget>[
            _PaymentColumn(
              label: context.bi('Cash', 'പണം'),
              amount: InrFormatter.formatWhole(dash.todayCashAmount),
              dotColor: const Color(0xFF34D399),
              inkColor: heroInk,
              mutedColor: heroMuted,
            ),
            _PaymentColumnDivider(color: heroInk.withValues(alpha: 0.14)),
            _PaymentColumn(
              label: context.bi('UPI', 'UPI'),
              amount: InrFormatter.formatWhole(dash.todayUpiAmount),
              dotColor: isDark ? AppColors.accentLime : Colors.white,
              inkColor: heroInk,
              mutedColor: heroMuted,
            ),
            _PaymentColumnDivider(color: heroInk.withValues(alpha: 0.14)),
            _PaymentColumn(
              label: context.bi('Awaiting', 'കാത്തിരിക്കുന്നു'),
              amount: InrFormatter.formatWhole(dash.todayPendingAmount),
              dotColor: const Color(0xFFFBBF24),
              highlight: dash.todayPendingAmount > 0,
              inkColor: heroInk,
              mutedColor: heroMuted,
              highlightColor: const Color(0xFFFEF08A),
            ),
          ],
        ),
      ],
    );
  }
}

class _PaymentColumn extends StatelessWidget {
  const _PaymentColumn({
    required this.label,
    required this.amount,
    required this.dotColor,
    required this.inkColor,
    required this.mutedColor,
    this.highlight = false,
    this.highlightColor = const Color(0xFFFEF08A),
  });

  final String label;
  final String amount;
  final Color dotColor;
  final Color inkColor;
  final Color mutedColor;
  final bool highlight;
  final Color highlightColor;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: mutedColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              amount,
              maxLines: 1,
              style: TextStyle(
                fontFamily: 'Space Grotesk',
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: highlight ? highlightColor : inkColor,
                fontFeatures: const <FontFeature>[
                  FontFeature.tabularFigures(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentColumnDivider extends StatelessWidget {
  const _PaymentColumnDivider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 28,
      color: color,
    );
  }
}

class _DailyGauge extends StatelessWidget {
  const _DailyGauge({
    required this.ratio,
    required this.isDark,
    this.sublabel = 'covered',
  });

  final double ratio;
  final bool isDark;
  final String sublabel;

  @override
  Widget build(BuildContext context) {
    const Color inkColor = Colors.white;
    return SizedBox(
      width: 64,
      height: 64,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: ratio),
        duration: const Duration(milliseconds: 1000),
        curve: Curves.easeOutCubic,
        builder: (BuildContext context, double v, _) {
          return CustomPaint(
            painter: _RingPainter(
              progress: v,
              trackColor: Colors.white.withValues(alpha: 0.20),
              color: const Color(0xFFE5C76B),
              stroke: 5.5,
              gradient: const <Color>[
                Color(0xFFE5C76B),
                AppColors.accentLime,
                Color(0xFFB48E22),
              ],
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    '${(v * 100).round()}%',
                    style: const TextStyle(
                      fontFamily: 'Space Grotesk',
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: inkColor,
                      height: 1,
                      fontFeatures: <FontFeature>[
                        FontFeature.tabularFigures(),
                      ],
                    ),
                  ),
                  const SizedBox(height: 1.5),
                  Text(
                    sublabel,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 8.5,
                      fontWeight: FontWeight.w600,
                      color: inkColor.withValues(alpha: 0.65),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// UP NEXT — WHO TO VISIT NOW
// ═════════════════════════════════════════════════════════════════════════════

bool _isCustomerPaidToday(PigmiCustomerModel c) =>
    c.collectedToday ||
    c.todayCollectedAmount > 0 ||
    (c.daysSinceLastCollection != null && c.daysSinceLastCollection! <= 0);

bool _canCollectCustomer(PigmiCustomerModel c) =>
    c.availableCollectableBalance > 0 || c.targetAmount <= 0;

bool _isCustomerWaitingToday(PigmiCustomerModel c) =>
    !_isCustomerPaidToday(c) && _canCollectCustomer(c);

String _lastVisitText(PigmiCustomerModel c) {
  final int? d = c.daysSinceLastCollection;
  if (_isCustomerPaidToday(c)) return 'Visited today';
  if (d == null) return 'No visits yet';
  if (d <= 0) return 'Visited today';
  if (d == 1) return 'Last visit yesterday';
  return 'Last visit $d days ago';
}

class _UpNextCard extends StatelessWidget {
  const _UpNextCard({
    required this.customers,
    required this.onCollect,
    required this.onOpen,
  });

  final List<PigmiCustomerModel> customers;
  final ValueChanged<PigmiCustomerModel> onCollect;
  final ValueChanged<PigmiCustomerModel> onOpen;

  @override
  Widget build(BuildContext context) {
    if (customers.isEmpty) return const SizedBox.shrink();

    final List<PigmiCustomerModel> waiting = customers
        .where(_isCustomerWaitingToday)
        .toList()
      ..sort((PigmiCustomerModel a, PigmiCustomerModel b) {
        if (a.missedToday != b.missedToday) return a.missedToday ? -1 : 1;
        return (b.daysSinceLastCollection ?? 0)
            .compareTo(a.daysSinceLastCollection ?? 0);
      });

    if (waiting.isEmpty) return const _AllDoneCard();

    final PigmiCustomerModel next = waiting.first;
    final int others = waiting.length - 1;
    final double expected = next.dailyExpectedAmount ?? 0;

    return PigmiSurfaceCard(
      radius: 24,
      padding: EdgeInsets.zero,
      onTap: () => onOpen(next),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
            child: Row(
              children: <Widget>[
                Icon(
                  Icons.place_rounded,
                  size: 15,
                  color: context.isDark
                      ? AppColors.accentLime
                      : AppColors.harvestGoldDark,
                ),
                const SizedBox(width: 5),
                Text(
                  'Your next stop',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: context.textSecondary,
                  ),
                ),
                const Spacer(),
                if (others > 0)
                  Text(
                    others == 1 ? '+1 more waiting' : '+$others more waiting',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 11.5,
                      color: context.textMuted,
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        next.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Space Grotesk',
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.4,
                          color: context.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        expected > 0
                            ? 'Usually saves ${InrFormatter.formatWhole(expected)} · ${_lastVisitText(next)}'
                            : _lastVisitText(next),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12.5,
                          color: context.textMuted,
                        ),
                      ),
                      if ((next.address ?? '').trim().isNotEmpty) ...<Widget>[
                        const SizedBox(height: 3),
                        Text(
                          next.address!.trim(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            color: context.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: context.cardBorderColor.withValues(alpha: 0.7),
                ),
              ),
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: _SoftButton(
                    icon: Icons.call_outlined,
                    label: 'Call ${next.name}',
                    onTap: () => UrlLauncherHelper.call(next.mobile),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _SoftButton(
                    icon: Icons.payments_outlined,
                    label: 'Collect now',
                    primary: true,
                    onTap: () => onCollect(next),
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

class _SoftButton extends StatelessWidget {
  const _SoftButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.primary = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final Color bg = primary
        ? (context.isDark ? AppColors.accentLime : AppColors.ink)
        : (context.isDark
            ? Colors.white.withValues(alpha: 0.05)
            : AppColors.bg);
    final Color fg = primary
        ? (context.isDark ? AppColors.ink : Colors.white)
        : context.textPrimary;

    return _PressableScale(
      onTap: onTap,
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(icon, size: 17, color: fg),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AllDoneCard extends StatelessWidget {
  const _AllDoneCard();

  @override
  Widget build(BuildContext context) {
    return PigmiSurfaceCard(
      radius: 24,
      padding: const EdgeInsets.all(18),
      backgroundColor: context.isDark
          ? AppColors.success.withValues(alpha: 0.10)
          : const Color(0xFFEAF6EC),
      borderColor: AppColors.success.withValues(alpha: 0.25),
      child: Row(
        children: <Widget>[
          const Text('🎉', style: TextStyle(fontSize: 30)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  "You're all caught up",
                  style: TextStyle(
                    fontFamily: 'Space Grotesk',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Every customer on this list has been visited today. Time for a chai break.',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12.5,
                    height: 1.35,
                    color: context.textSecondary,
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

// ═════════════════════════════════════════════════════════════════════════════
// QUICK ACTIONS BENTO
// ═════════════════════════════════════════════════════════════════════════════

class _PigmiQuickActions extends StatelessWidget {
  const _PigmiQuickActions({required this.dueCount, required this.onDueTap});

  final int dueCount;
  final VoidCallback onDueTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 132,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // Primary CTA
          Expanded(
            flex: 11,
            child: _PressableScale(
              onTap: () => context.push(RouteNames.pigmiCollect),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: <Color>[Color(0xFFE5C76B), AppColors.accentLime],
                  ),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: AppColors.accentLime.withValues(alpha: 0.34),
                      blurRadius: 20,
                      spreadRadius: -8,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  children: <Widget>[
                    Positioned(
                      right: -18,
                      bottom: -22,
                      child: Icon(
                        Icons.qr_code_2_rounded,
                        size: 110,
                        color: AppColors.ink.withValues(alpha: 0.08),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const _IconBadge(
                            icon: Icons.qr_code_scanner_rounded,
                            bg: AppColors.ink,
                            fg: AppColors.accentLime,
                            size: 40,
                          ),
                          const Spacer(),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: <Widget>[
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    const Text(
                                      'Collect',
                                      style: TextStyle(
                                        fontFamily: 'Space Grotesk',
                                        fontSize: 19,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: -0.3,
                                        color: AppColors.ink,
                                        height: 1.1,
                                      ),
                                    ),
                                    Text(
                                      'Cash or UPI, in seconds',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.ink
                                            .withValues(alpha: 0.80),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                width: 34,
                                height: 34,
                                decoration: const BoxDecoration(
                                  color: AppColors.ink,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 18,
                                  color: AppColors.accentLime,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Secondary tiles
          Expanded(
            flex: 10,
            child: Column(
              children: <Widget>[
                Expanded(
                  child: _MiniActionTile(
                    icon: Icons.person_add_alt_1_rounded,
                    label: 'Add a customer',
                    onTap: () => context.push(RouteNames.pigmiCustomerNew),
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: _MiniActionTile(
                          icon: Icons.history_rounded,
                          label: 'History',
                          compact: true,
                          onTap: () => context.push(RouteNames.pigmiHistory),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _MiniActionTile(
                          icon: Icons.schedule_rounded,
                          label: 'Waiting',
                          compact: true,
                          badge: dueCount,
                          onTap: onDueTap,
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
    );
  }
}

class _MiniActionTile extends StatelessWidget {
  const _MiniActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.compact = false,
    this.badge = 0,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool compact;
  final int badge;

  @override
  Widget build(BuildContext context) {
    final Color iconBg = context.isDark
        ? AppColors.accentLime.withValues(alpha: 0.14)
        : AppColors.ink.withValues(alpha: 0.06);
    final Color iconFg = context.isDark ? AppColors.accentLime : AppColors.ink;

    return _PressableScale(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: context.cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: context.cardBorderColor),
        ),
        padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 12),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: <Widget>[
            if (compact)
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Icon(icon, size: 19, color: iconFg),
                  const SizedBox(height: 3),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: context.textPrimary,
                    ),
                  ),
                ],
              )
            else
              Row(
                children: <Widget>[
                  _IconBadge(icon: icon, bg: iconBg, fg: iconFg, size: 32),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Space Grotesk',
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: context.textPrimary,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.add_rounded,
                    size: 18,
                    color: context.textMuted,
                  ),
                ],
              ),
            if (badge > 0)
              Positioned(
                top: 5,
                right: 0,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                  decoration: BoxDecoration(
                    color: AppColors.warning,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    badge > 99 ? '99+' : '$badge',
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Tap target with a subtle press-down scale for a tactile, premium feel.
class _PressableScale extends StatefulWidget {
  const _PressableScale({required this.child, required this.onTap});

  final Widget child;
  final VoidCallback onTap;

  @override
  State<_PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<_PressableScale> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? 0.96 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// TODAY'S ROUTE PROGRESS
// ═════════════════════════════════════════════════════════════════════════════

class _TodayRouteCard extends StatelessWidget {
  const _TodayRouteCard({
    required this.dash,
    this.waitingCountOverride,
    this.paidTodayCountOverride,
    this.totalCountOverride,
    this.onWaitingTap,
  });

  final PigmiDashboardModel dash;
  final int? waitingCountOverride;
  final int? paidTodayCountOverride;
  final int? totalCountOverride;
  final VoidCallback? onWaitingTap;

  static String _dayMessage(int collected, int due, int total) {
    if (total == 0) return 'Add customers to plan your day';
    if (collected == 0) return 'Your first visit sets the tone';
    if (due == 0) return 'All $collected visits done. Brilliant!';
    final double r = collected / total;
    if (r < 0.5) return '$collected visited, nice start. Keep going';
    return '$collected visited, only $due left!';
  }

  @override
  Widget build(BuildContext context) {
    final int rawTotal = totalCountOverride ?? dash.assignedCustomersCount;
    final int total = math.max(rawTotal, 1);
    final int collected = paidTodayCountOverride ?? dash.collectedTodayCount;
    final int due = waitingCountOverride ?? dash.missedTodayCount;
    final int rest = math.max(total - collected - due, 0);
    final Color collectedColor =
        context.isDark ? AppColors.accentLime : AppColors.ink;
    final int pct = ((collected / total) * 100).round();

    return PigmiSurfaceCard(
      radius: 24,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              _IconBadge(
                icon: Icons.route_rounded,
                bg: context.isDark
                    ? AppColors.accentLime.withValues(alpha: 0.14)
                    : AppColors.softLimeTint,
                fg: context.isDark ? AppColors.accentLime : AppColors.ink,
                size: 36,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      "How your day is going",
                      style: TextStyle(
                        fontFamily: 'Space Grotesk',
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: context.textPrimary,
                      ),
                    ),
                    Text(
                      _dayMessage(collected, due, rawTotal),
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
              Text(
                '$pct%',
                style: TextStyle(
                  fontFamily: 'Space Grotesk',
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.6,
                  color: context.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Segmented bar
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: 1),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (BuildContext context, double t, _) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: SizedBox(
                  height: 10,
                  child: Row(
                    children: <Widget>[
                      if (collected > 0)
                        Flexible(
                          flex: math.max((collected * 1000 * t).round(), 1),
                          child: Container(color: collectedColor),
                        ),
                      if (collected > 0 && due > 0) const SizedBox(width: 3),
                      if (due > 0)
                        Flexible(
                          flex: math.max((due * 1000 * t).round(), 1),
                          child: Container(color: AppColors.warning),
                        ),
                      if ((collected > 0 || due > 0)) const SizedBox(width: 3),
                      Flexible(
                        flex: math.max(
                          (rest * 1000 +
                                  (collected + due) * 1000 * (1 - t))
                              .round(),
                          1,
                        ),
                        child: Container(color: context.cardBorderColor),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 16,
            runSpacing: 6,
            children: <Widget>[
              _LegendDot(
                color: collectedColor,
                label: 'Paid',
                value: collected,
              ),
              if (onWaitingTap != null && due > 0)
                _PressableScale(
                  onTap: onWaitingTap!,
                  child: _LegendDot(
                    color: AppColors.warning,
                    label: 'Waiting',
                    value: due,
                  ),
                )
              else
                _LegendDot(
                  color: AppColors.warning,
                  label: 'Waiting',
                  value: due,
                ),
              _LegendDot(
                color: context.cardBorderColor,
                label: 'Not due',
                value: rest,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({
    required this.color,
    required this.label,
    required this.value,
  });

  final Color color;
  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          '$label ',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 11.5,
            color: context.textMuted,
          ),
        ),
        Text(
          '$value',
          style: TextStyle(
            fontFamily: 'Space Grotesk',
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: context.textPrimary,
          ),
        ),
      ],
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// COLLECTION OVERVIEW BENTO
// ═════════════════════════════════════════════════════════════════════════════

class _PigmiOverviewBento extends StatelessWidget {
  const _PigmiOverviewBento({required this.dash});

  final PigmiDashboardModel dash;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        // Signature lime monthly card
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[Color(0xFF0E6330), Color(0xFF0A4D24)],
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: <Widget>[
              Positioned(
                right: -30,
                top: -30,
                child: Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.ink.withValues(alpha: 0.08),
                      width: 22,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        const _IconBadge(
                          icon: Icons.calendar_month_rounded,
                          bg: AppColors.accentLime,
                          fg: AppColors.ink,
                          size: 34,
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            'Saved this month',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.ink,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              const Icon(
                                Icons.verified_rounded,
                                size: 13,
                                color: AppColors.accentLime,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${dash.verifiedCount}',
                                style: const TextStyle(
                                  fontFamily: 'Space Grotesk',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: _CountUpInr(
                        value: dash.monthlyVerifiedAmount,
                        style: const TextStyle(
                          fontFamily: 'Space Grotesk',
                          fontSize: 36,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -1,
                          color: Colors.white,
                          height: 1.05,
                          fontFeatures: <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Confirmed deposits from your customers this month',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.80),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: <Widget>[
            Expanded(
              child: _OverviewBentoTile(
                icon: Icons.hourglass_bottom_rounded,
                accent: AppColors.warning,
                label: 'Being checked',
                value: InrFormatter.formatWhole(dash.pendingAmount),
                subtitle: '${dash.pendingCount} waiting for branch approval',
                emphasize: dash.pendingCount > 0,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _OverviewBentoTile(
                icon: Icons.verified_outlined,
                accent: AppColors.success,
                label: 'Saved overall',
                value: InrFormatter.formatWhole(dash.verifiedAmount),
                subtitle: 'Since you started',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _OutstandingTile(dash: dash),
      ],
    );
  }
}

class _OverviewBentoTile extends StatelessWidget {
  const _OverviewBentoTile({
    required this.icon,
    required this.accent,
    required this.label,
    required this.value,
    required this.subtitle,
    this.emphasize = false,
  });

  final IconData icon;
  final Color accent;
  final String label;
  final String value;
  final String subtitle;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    return PigmiSurfaceCard(
      radius: 22,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              _IconBadge(
                icon: icon,
                bg: accent.withValues(alpha: 0.14),
                fg: accent,
                size: 32,
              ),
              const Spacer(),
              if (emphasize)
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: accent,
                    shape: BoxShape.circle,
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: accent.withValues(alpha: 0.6),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: context.textMuted,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              style: TextStyle(
                fontFamily: 'Space Grotesk',
                fontSize: 21,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.4,
                color: context.textPrimary,
                fontFeatures: const <FontFeature>[
                  FontFeature.tabularFigures(),
                ],
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 11,
              color: context.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _OutstandingTile extends StatelessWidget {
  const _OutstandingTile({required this.dash});

  final PigmiDashboardModel dash;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.isDark ? context.cardBg : AppColors.ink,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: context.isDark ? context.cardBorderColor : AppColors.ink,
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: <Widget>[
          _IconBadge(
            icon: Icons.account_balance_wallet_rounded,
            bg: AppColors.accentLime.withValues(alpha: 0.16),
            fg: AppColors.accentLime,
            size: 42,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Still to be saved by customers',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.white.withValues(alpha: 0.65),
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    InrFormatter.formatWhole(dash.totalCustomerOutstanding),
                    style: const TextStyle(
                      fontFamily: 'Space Grotesk',
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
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
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: <Widget>[
                Text(
                  '${dash.assignedCustomersCount}',
                  style: const TextStyle(
                    fontFamily: 'Space Grotesk',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accentLime,
                    height: 1.1,
                  ),
                ),
                Text(
                  'people',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 10,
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

// ═════════════════════════════════════════════════════════════════════════════
// COLLECTION LIMITS — RADIAL GAUGES
// ═════════════════════════════════════════════════════════════════════════════

class _PigmiLimitsGrid extends StatelessWidget {
  const _PigmiLimitsGrid({required this.limits});

  final PigmiLimitsModel limits;

  double _ratio(num remaining, num total) =>
      total > 0 ? (remaining / total).clamp(0.0, 1.0).toDouble() : 0.0;

  @override
  Widget build(BuildContext context) {
    final List<Widget> tiles = <Widget>[];

    if (limits.hasPerTransactionLimit) {
      final double cap = limits.perTransactionLimit!;
      tiles.add(
        _LimitGaugeTile(
          icon: Icons.bolt_rounded,
          label: 'Per collection',
          value: InrFormatter.formatWhole(cap),
          subtitle: 'Most you can take at once',
          progress: 1.0,
        ),
      );
    }

    if (limits.hasDailyCollectionLimit) {
      final double cap = limits.dailyCollectionLimit!;
      final double remaining = limits.remainingDailyAmount ?? cap;
      tiles.add(
        _LimitGaugeTile(
          icon: Icons.today_rounded,
          label: 'Left today',
          value: InrFormatter.formatWhole(remaining),
          subtitle: 'of ${InrFormatter.formatWhole(cap)}',
          progress: _ratio(remaining, cap),
        ),
      );
    }

    if (limits.hasDailyTransactionLimit) {
      final int cap = limits.dailyTransactionLimit!;
      final int remaining = limits.remainingDailyTransactions ?? cap;
      tiles.add(
        _LimitGaugeTile(
          icon: Icons.swap_vert_rounded,
          label: 'Collections left',
          value: '$remaining',
          subtitle: 'of $cap today',
          progress: _ratio(remaining, cap),
        ),
      );
    }

    if (limits.hasMonthlyCollectionLimit) {
      final double cap = limits.monthlyCollectionLimit!;
      final double remaining = limits.remainingMonthlyAmount ?? cap;
      final String monthlySubtitle = cap == 1000000
          ? 'of ₹10L'
          : 'of ${InrFormatter.formatWhole(cap)}';
      tiles.add(
        _LimitGaugeTile(
          icon: Icons.date_range_rounded,
          label: 'Left this month',
          value: InrFormatter.formatWhole(remaining),
          subtitle: monthlySubtitle,
          progress: _ratio(remaining, cap),
        ),
      );
    }

    if (tiles.isEmpty) {
      return const SizedBox.shrink();
    }

    final List<Widget> rows = <Widget>[];
    for (int idx = 0; idx < tiles.length; idx += 2) {
      if (idx > 0) {
        rows.add(const SizedBox(height: 12));
      }
      final Widget first = tiles[idx];
      final Widget? second = idx + 1 < tiles.length ? tiles[idx + 1] : null;
      rows.add(
        Row(
          children: <Widget>[
            Expanded(child: first),
            if (second != null) ...<Widget>[
              const SizedBox(width: 12),
              Expanded(child: second),
            ],
          ],
        ),
      );
    }

    return Column(children: rows);
  }
}

class _LimitGaugeTile extends StatelessWidget {
  const _LimitGaugeTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.subtitle,
    required this.progress,
  });

  final IconData icon;
  final String label;
  final String value;
  final String subtitle;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final Color arc = progress < 0.2
        ? AppColors.danger
        : (context.isDark ? AppColors.accentLime : AppColors.ink);

    return PigmiSurfaceCard(
      radius: 22,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 46,
            height: 46,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: progress),
              duration: const Duration(milliseconds: 1000),
              curve: Curves.easeOutCubic,
              builder: (BuildContext context, double v, _) => CustomPaint(
                painter: _RingPainter(
                  progress: v,
                  trackColor: context.cardBorderColor,
                  color: arc,
                  stroke: 5,
                ),
                child: Center(
                  child: Icon(icon, size: 18, color: context.textPrimary),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: context.textMuted,
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    maxLines: 1,
                    style: TextStyle(
                      fontFamily: 'Space Grotesk',
                      fontSize: 16.5,
                      fontWeight: FontWeight.w700,
                      color: context.textPrimary,
                      fontFeatures: const <FontFeature>[
                        FontFeature.tabularFigures(),
                      ],
                    ),
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 10.5,
                    color: context.textSecondary,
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

// ═════════════════════════════════════════════════════════════════════════════
// FILTER CHIP
// ═════════════════════════════════════════════════════════════════════════════

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.count,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final Color activeBg =
        context.isDark ? AppColors.accentLime : AppColors.ink;
    final Color activeFg =
        context.isDark ? AppColors.ink : AppColors.accentLime;
    final Color fg = selected ? activeFg : context.textPrimary;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          decoration: BoxDecoration(
            color: selected ? activeBg : context.cardBg,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? activeBg : context.cardBorderColor,
            ),
            boxShadow: selected
                ? <BoxShadow>[
                    BoxShadow(
                      color: activeBg.withValues(alpha: 0.28),
                      blurRadius: 12,
                      spreadRadius: -4,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(icon, size: 15, color: fg),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
              if (count != null) ...<Widget>[
                const SizedBox(width: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(
                    color: selected
                        ? activeFg.withValues(alpha: 0.18)
                        : context.cardBorderColor.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '$count',
                    style: TextStyle(
                      fontFamily: 'Space Grotesk',
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: fg,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// CUSTOMER CARD
// ═════════════════════════════════════════════════════════════════════════════

class _CustomerCard extends StatelessWidget {
  const _CustomerCard({
    required this.customer,
    required this.onTap,
    required this.onCollect,
  });

  final PigmiCustomerModel customer;
  final VoidCallback onTap;
  final VoidCallback onCollect;

  static const List<List<Color>> _avatarGradients = <List<Color>>[
    <Color>[Color(0xFF1C3A2A), Color(0xFF10201A)],
    <Color>[Color(0xFF0F766E), Color(0xFF134E4A)],
    <Color>[Color(0xFFCA8A04), Color(0xFF92400E)],
    <Color>[Color(0xFF4338CA), Color(0xFF312E81)],
    <Color>[Color(0xFFBE123C), Color(0xFF881337)],
    <Color>[Color(0xFF0369A1), Color(0xFF0C4A6E)],
  ];

  String _initials(String name) {
    final List<String> parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((String s) => s.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'C';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final bool isCollected = _isCustomerPaidToday(customer);
    final bool isMissed = !isCollected && customer.missedToday;
    final bool canCollect = customer.availableCollectableBalance > 0 ||
        customer.targetAmount <= 0;
    final bool hasTarget = customer.targetAmount > 0;
    final double targetRatio = hasTarget
        ? (customer.totalVerifiedDeposits / customer.targetAmount)
            .clamp(0.0, 1.0)
        : 0.0;

    final Color statusColor = isCollected
        ? AppColors.success
        : isMissed
            ? AppColors.warning
            : context.textMuted;
    final String statusLabel = isCollected
        ? 'Paid today'
        : isMissed
            ? 'Waiting'
            : customer.status;
    final List<Color> grad = _avatarGradients[
        customer.name.hashCode.abs() % _avatarGradients.length];
    final Color barColor =
        context.isDark ? AppColors.accentLime : AppColors.ink;

    return PigmiSurfaceCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      radius: 22,
      borderColor:
          isMissed ? AppColors.warning.withValues(alpha: 0.35) : null,
      onTap: onTap,
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              // Avatar with status dot
              Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: grad,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      _initials(customer.name),
                      style: const TextStyle(
                        fontFamily: 'Space Grotesk',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  Positioned(
                    right: -3,
                    bottom: -3,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: isCollected
                            ? AppColors.success
                            : isMissed
                                ? AppColors.warning
                                : context.cardBorderColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: context.cardBg, width: 2.5),
                      ),
                      child: isCollected
                          ? const Icon(
                              Icons.check_rounded,
                              size: 9,
                              color: Colors.white,
                            )
                          : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            customer.name,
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
                        ),
                        const SizedBox(width: 6),
                        PigmiStatusPill(
                          label: statusLabel,
                          color: statusColor,
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: <Widget>[
                        Icon(
                          Icons.schedule_rounded,
                          size: 12,
                          color: context.textMuted,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            '${_lastVisitText(customer)}  ·  ${customer.pigmiAccountNumber}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 12,
                              color: context.textMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Collect action
              _PressableScale(
                onTap: (canCollect && !isCollected) ? onCollect : () {},
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 150),
                  opacity: (canCollect && !isCollected) ? 1 : 0.4,
                  child: Container(
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: isCollected
                          ? Colors.transparent
                          : (context.isDark
                              ? AppColors.accentLime
                              : AppColors.ink),
                      borderRadius: BorderRadius.circular(14),
                      border: isCollected
                          ? Border.all(color: context.cardBorderColor)
                          : null,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          isCollected
                              ? Icons.check_circle_rounded
                              : Icons.qr_code_scanner_rounded,
                          size: 16,
                          color: isCollected
                              ? context.textMuted
                              : (context.isDark
                                  ? AppColors.ink
                                  : AppColors.accentLime),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          isCollected ? 'Collected' : 'Collect',
                          style: TextStyle(
                            fontFamily: 'Space Grotesk',
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: isCollected
                                ? context.textMuted
                                : (context.isDark
                                    ? AppColors.ink
                                    : AppColors.accentLime),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Metrics strip
          Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            decoration: BoxDecoration(
              color: context.isDark
                  ? Colors.white.withValues(alpha: 0.03)
                  : AppColors.bg.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: <Widget>[
                Row(
                  children: <Widget>[
                    _CustomerMetric(
                      label: hasTarget ? 'Still to save' : 'Saves daily',
                      value: InrFormatter.formatWhole(
                        hasTarget
                            ? customer.outstandingBalance
                            : (customer.dailyExpectedAmount ?? 0),
                      ),
                    ),
                    _CustomerMetric(
                      label: 'Saved so far',
                      value: InrFormatter.formatWhole(
                        customer.totalVerifiedDeposits,
                      ),
                    ),
                    _CustomerMetric(
                      label: 'Today',
                      value: InrFormatter.formatWhole(
                        customer.todayCollectedAmount,
                      ),
                      alignEnd: true,
                      valueColor: customer.todayCollectedAmount > 0
                          ? AppColors.success
                          : null,
                    ),
                  ],
                ),
                if (hasTarget) ...<Widget>[
                  const SizedBox(height: 10),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: TweenAnimationBuilder<double>(
                            tween: Tween<double>(begin: 0, end: targetRatio),
                            duration: const Duration(milliseconds: 900),
                            curve: Curves.easeOutCubic,
                            builder: (BuildContext context, double v, _) =>
                                LinearProgressIndicator(
                              value: v,
                              minHeight: 5,
                              backgroundColor: context.cardBorderColor,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(barColor),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '${(targetRatio * 100).round()}% of their ${InrFormatter.formatWhole(customer.targetAmount)} goal',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: context.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CustomerMetric extends StatelessWidget {
  const _CustomerMetric({
    required this.label,
    required this.value,
    this.alignEnd = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool alignEnd;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment:
            alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 10.5,
              color: context.textMuted,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Space Grotesk',
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: valueColor ?? context.textPrimary,
              fontFeatures: const <FontFeature>[
                FontFeature.tabularFigures(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
