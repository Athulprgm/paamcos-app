import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:multicred_agent/core/localization/app_localizations.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/theme_context.dart';
import 'package:multicred_agent/core/utils/date_period_utils.dart';
import 'package:multicred_agent/core/utils/responsive_layout.dart';
import 'package:multicred_agent/core/widgets/app_shimmer.dart';
import 'package:multicred_agent/core/widgets/empty_state_view.dart';
import 'package:multicred_agent/core/widgets/error_retry_view.dart';
import 'package:multicred_agent/core/widgets/status_badge.dart';
import 'package:multicred_agent/features/leads/data/models/lead_filter_params.dart';
import 'package:multicred_agent/features/leads/data/models/lead_model.dart';
import 'package:multicred_agent/features/leads/providers/leads_provider.dart';

/// My Leads screen styled to match Image 6.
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
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: ResponsiveLayout.constrainWidth(
          context,
          child: Column(
            children: <Widget>[
            // Header: "My Leads" + "+ New lead" button
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    context.l10n.myLeads,
                    style: TextStyle(
                      fontFamily: 'Space Grotesk',
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: context.textPrimary,
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => context.push(RouteNames.leadsNew),
                    icon: const Icon(Icons.add_rounded, size: 18, color: AppColors.ink),
                    label: Text(
                      context.bi('New lead', 'പുതിയ ലീഡ്'),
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

            // Search Bar & Filter Icon
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: <Widget>[
                  Expanded(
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
                          'Search name or phone',
                          'പേര് അല്ലെങ്കിൽ ഫോൺ തിരയുക',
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
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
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
                  const SizedBox(width: 8),
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: context.cardBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: context.cardBorderColor),
                    ),
                    child: IconButton(
                      icon: Icon(Icons.tune_rounded, color: context.textPrimary, size: 20),
                      onPressed: () {},
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Status Filter Chips
            SizedBox(
              height: 36,
              child: ListView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: <Widget>[
                  _FilterTabChip(
                    label: context.tr('all'),
                    isSelected: params.status == null,
                    onTap: () {
                      ref.read(leadFilterParamsProvider.notifier).state =
                          params.copyWith(status: null);
                    },
                  ),
                  ...LeadStatus.values.map(
                    (LeadStatus s) => _FilterTabChip(
                      label: context.l10n.localizeStatus(s.label),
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
            const SizedBox(height: 12),

            // Main List
            Expanded(
              child: pageAsync.when(
                loading: () => const ListPageSkeleton(hasHeader: true),
                error: (Object err, _) => ErrorRetryView(
                  title: context.bi('Unable to load leads', 'ലീഡുകൾ ലോഡ് ചെയ്യാനായില്ല'),
                  error: err,
                  onRetry: () => ref.refresh(leadsListProvider),
                ),
                data: (LeadPageResult data) {
                  final List<LeadModel> leads = data.leads;

                  return RefreshIndicator(
                    color: AppColors.ink,
                    backgroundColor: AppColors.accentLime,
                    onRefresh: () async => ref.refresh(leadsListProvider),
                    child: ListView(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 16),
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      children: <Widget>[
                        if (leads.isEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 40),
                            child: EmptyStateView(
                              icon: Icons.person_search_rounded,
                              title: context.bi('No leads found', 'ലീഡുകളൊന്നും കണ്ടെത്തിയില്ല'),
                              message: params.search.isNotEmpty ||
                                      params.status != null
                                  ? context.bi(
                                      'No results matched your filters. Try clearing search or status.',
                                      'നിങ്ങളുടെ ഫിൽട്ടറുകൾക്ക് അനുയോജ്യമായ ഫലങ്ങളൊന്നുമില്ല.',
                                    )
                                  : context.bi(
                                      'Expand your member network by creating your first lead.',
                                      'നിങ്ങളുടെ ആദ്യത്തെ ലീഡ് സൃഷ്ടിച്ച് അംഗങ്ങളുടെ ശൃംഖല വികസിപ്പിക്കുക.',
                                    ),
                              actionLabel: params.search.isNotEmpty ||
                                      params.status != null
                                  ? context.bi('Reset Filters', 'ഫിൽട്ടർ നീക്കുക')
                                  : context.bi('Create Lead', 'ലീഡ് ചേർക്കുക'),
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
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.ink : AppColors.surface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: isSelected ? AppColors.ink : AppColors.border,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              color: isSelected ? Colors.white : AppColors.ink,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }
}

class _LeadListItemCard extends StatelessWidget {
  const _LeadListItemCard({required this.lead});

  final LeadModel lead;

  @override
  Widget build(BuildContext context) {
    final String location = lead.address ?? 'Satara';
    final String dateStr = DatePeriodUtils.formatDate(lead.createdAt);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: context.cardBorderColor, width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.push(RouteNames.lead(lead.id)),
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: context.isDark ? const Color(0xFF1C2722) : const Color(0xFFEBE6D9),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        lead.initials,
                        style: TextStyle(
                          fontFamily: 'Space Grotesk',
                          color: context.isDark ? AppColors.accentLime : AppColors.ink,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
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
                            style: TextStyle(
                              fontFamily: 'Space Grotesk',
                              fontWeight: FontWeight.w700,
                              fontSize: 17,
                              color: context.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            lead.mobile,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              color: context.textMuted,
                              fontWeight: FontWeight.w500,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    StatusBadge.lead(lead.status, dense: true),
                  ],
                ),
                const SizedBox(height: 12),
                Divider(height: 1, color: context.cardBorderColor),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Icon(
                          Icons.location_on_outlined,
                          size: 14,
                          color: context.textMuted,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          location,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: context.textMuted,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      dateStr,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: context.textMuted,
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
