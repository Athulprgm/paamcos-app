import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:multicred_agent/core/localization/app_localizations.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/theme_context.dart';
import 'package:multicred_agent/core/utils/inr_formatter.dart';
import 'package:multicred_agent/core/utils/nav_extensions.dart';
import 'package:multicred_agent/core/utils/responsive_layout.dart';
import 'package:multicred_agent/core/widgets/app_shimmer.dart';
import 'package:multicred_agent/core/widgets/empty_state_view.dart';
import 'package:multicred_agent/core/widgets/error_retry_view.dart';
import 'package:multicred_agent/features/career/data/models/promotion_progress_model.dart';
import 'package:multicred_agent/features/career/providers/career_provider.dart';

/// Lead-wise Promotion Contribution Statement displaying exact server-calculated credits.
class PromotionStatementScreen extends ConsumerStatefulWidget {
  const PromotionStatementScreen({super.key});

  @override
  ConsumerState<PromotionStatementScreen> createState() =>
      _PromotionStatementScreenState();
}

class _PromotionStatementScreenState
    extends ConsumerState<PromotionStatementScreen> {
  String? _contributionType;
  String? _schemeType;
  String? _status;
  int _page = 1;

  PromotionStatementFilter get _filter => PromotionStatementFilter(
        contributionType: _contributionType,
        schemeType: _schemeType,
        status: _status,
        page: _page,
      );

  @override
  Widget build(BuildContext context) {
    final AsyncValue<PromotionContributionsPageModel> stmtAsync =
        ref.watch(promotionContributionsProvider(_filter));

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: context.textPrimary),
          onPressed: () => context.safePop(RouteNames.career),
        ),
        title: Text(
          context.bi(
            'Promotion Statement',
            'പ്രൊമോഷൻ സ്റ്റേറ്റ്മെന്റ്',
          ),
          style: TextStyle(
            fontFamily: 'Space Grotesk',
            color: context.textPrimary,
            fontWeight: FontWeight.w700,
            fontSize: 17,
          ),
        ),
      ),
      body: ResponsiveLayout.constrainWidth(
        context,
        child: Column(
          children: <Widget>[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: <Widget>[
                  _FilterChip(
                    label: context.bi('All', 'എല്ലാം'),
                    selected: _contributionType == null &&
                        _schemeType == null &&
                        _status == null,
                    onTap: () => setState(() {
                      _contributionType = null;
                      _schemeType = null;
                      _status = null;
                      _page = 1;
                    }),
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: context.bi('Personal', 'വ്യക്തിഗതം'),
                    selected: _contributionType == 'personal',
                    onTap: () => setState(() {
                      _contributionType =
                          _contributionType == 'personal' ? null : 'personal';
                      _page = 1;
                    }),
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: context.bi('Team', 'ടീം'),
                    selected: _contributionType == 'downline',
                    onTap: () => setState(() {
                      _contributionType =
                          _contributionType == 'downline' ? null : 'downline';
                      _page = 1;
                    }),
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'FD',
                    selected: _schemeType == 'FD',
                    onTap: () => setState(() {
                      _schemeType = _schemeType == 'FD' ? null : 'FD';
                      _page = 1;
                    }),
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'RD',
                    selected: _schemeType == 'RD',
                    onTap: () => setState(() {
                      _schemeType = _schemeType == 'RD' ? null : 'RD';
                      _page = 1;
                    }),
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: context.bi('Credited', 'ക്രെഡിറ്റ്'),
                    selected: _status == 'credited',
                    onTap: () => setState(() {
                      _status = _status == 'credited' ? null : 'credited';
                      _page = 1;
                    }),
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: context.bi('Reversed', 'റദ്ദാക്കിയത്'),
                    selected: _status == 'reversed',
                    onTap: () => setState(() {
                      _status = _status == 'reversed' ? null : 'reversed';
                      _page = 1;
                    }),
                  ),
                ],
              ),
            ),
            Expanded(
              child: stmtAsync.when(
                loading: () => const DetailPageSkeleton(),
                error: (Object err, _) => ErrorRetryView(
                  title: context.bi(
                    'Unable to load contribution statement',
                    'സ്റ്റേറ്റ്മെന്റ് ലോഡ് ചെയ്യാനായില്ല',
                  ),
                  error: err,
                  onRetry: () =>
                      ref.refresh(promotionContributionsProvider(_filter)),
                ),
                data: (PromotionContributionsPageModel pageData) {
                  if (pageData.items.isEmpty) {
                    return EmptyStateView(
                      icon: Icons.receipt_long_outlined,
                      title: context.bi(
                        'No promotion contributions yet',
                        'പ്രൊമോഷൻ വിഹിതങ്ങൾ ഒന്നുമില്ല',
                      ),
                      message: context.bi(
                        'Verified converted leads and approved deposits appear here.',
                        'പരിശോധിച്ച നിക്ഷേപങ്ങൾ ഇവിടെ ദൃശ്യമാകും.',
                      ),
                    );
                  }

                  return RefreshIndicator(
                    color: AppColors.ink,
                    backgroundColor: AppColors.accentLime,
                    onRefresh: () async => ref.refresh(
                      promotionContributionsProvider(_filter).future,
                    ),
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                      children: <Widget>[
                        _StatementSummaryBanner(data: pageData),
                        const SizedBox(height: 12),
                        for (final PromotionContributionItemModel item
                            in pageData.items) ...<Widget>[
                          _ContributionTile(item: item),
                          const SizedBox(height: 10),
                        ],
                        if (pageData.lastPage > 1)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              TextButton(
                                onPressed: _page > 1
                                    ? () => setState(() => _page--)
                                    : null,
                                child: Text(context.bi('Previous', 'മുമ്പ്')),
                              ),
                              Text(
                                'Page ${pageData.currentPage} / ${pageData.lastPage}',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 12,
                                  color: context.textSecondary,
                                ),
                              ),
                              TextButton(
                                onPressed: _page < pageData.lastPage
                                    ? () => setState(() => _page++)
                                    : null,
                                child: Text(context.bi('Next', 'അടുത്തത്')),
                              ),
                            ],
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.accentLime,
      labelStyle: TextStyle(
        fontFamily: 'Inter',
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: selected ? AppColors.ink : context.textPrimary,
      ),
    );
  }
}

class _StatementSummaryBanner extends StatelessWidget {
  const _StatementSummaryBanner({required this.data});

  final PromotionContributionsPageModel data;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                context.bi('CREDITED TOTAL', 'ആകെ ക്രെഡിറ്റ്'),
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 10,
                  letterSpacing: 0.6,
                  fontWeight: FontWeight.w600,
                  color: AppColors.border,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                InrFormatter.format(data.totalAchievedAmount),
                style: const TextStyle(
                  fontFamily: 'Space Grotesk',
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(
                '${data.eligibleLeadCount} leads • ${data.total} entries',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  color: AppColors.accentLime,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${data.progressPercentage.toStringAsFixed(1)}% of ${InrFormatter.compact(data.requiredTargetAmount)}',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 11,
                  color: AppColors.border,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ContributionTile extends StatelessWidget {
  const _ContributionTile({required this.item});

  final PromotionContributionItemModel item;

  @override
  Widget build(BuildContext context) {
    final String dateText = item.transactionDate != null
        ? DateFormat('dd MMM yyyy').format(item.transactionDate!)
        : '—';
    final Color statusColor =
        item.isReversed ? AppColors.danger : AppColors.success;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.cardBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      item.customerName,
                      style: TextStyle(
                        fontFamily: 'Space Grotesk',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: context.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${item.leadReference ?? item.depositNumber} • ${item.schemeName} (${item.tenureDisplay})',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        color: context.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  item.status.toUpperCase(),
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              _KvCol(
                label: context.bi('Eligible Deposit', 'യോഗ്യമായ തുക'),
                value: InrFormatter.format(item.eligibleDepositAmount),
              ),
              _KvCol(
                label: context.bi('Weight %', 'വെയ്റ്റേജ് %'),
                value: '${item.appliedWeightagePercentage.toStringAsFixed(0)}%',
              ),
              _KvCol(
                label: context.bi('Credit', 'ക്രെഡിറ്റ്'),
                value: InrFormatter.format(item.creditedAmount),
                emphasize: true,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: <Widget>[
              _MetaBadge(
                item.isPersonal
                    ? 'Personal'
                    : 'Team (L${item.downlineDepth})',
              ),
              _MetaBadge('Verify: ${item.verificationStatus}'),
              _MetaBadge('Date: $dateText'),
              _MetaBadge('Rule v${item.ruleVersion}'),
              if (item.isRankOverride) const _MetaBadge('Rank Override'),
            ],
          ),
          if (item.reversalReason != null &&
              item.reversalReason!.isNotEmpty) ...<Widget>[
            const SizedBox(height: 8),
            Text(
              'Reason: ${item.reversalReason}',
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 11.5,
                color: AppColors.danger,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _KvCol extends StatelessWidget {
  const _KvCol({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 10.5,
            color: context.textSecondary,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Space Grotesk',
            fontSize: emphasize ? 14 : 12.5,
            fontWeight: FontWeight.w700,
            color: emphasize ? AppColors.success : context.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _MetaBadge extends StatelessWidget {
  const _MetaBadge(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: context.cardBorderColor.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 10.5,
          color: context.textSecondary,
        ),
      ),
    );
  }
}
