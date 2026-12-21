import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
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
import 'package:multicred_agent/core/widgets/status_badge.dart';
import 'package:multicred_agent/features/shares/data/models/share_models.dart';
import 'package:multicred_agent/features/shares/providers/shares_provider.dart';

class MySharesScreen extends ConsumerStatefulWidget {
  const MySharesScreen({super.key});

  @override
  ConsumerState<MySharesScreen> createState() => _MySharesScreenState();
}

class _MySharesScreenState extends ConsumerState<MySharesScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<ShareSummaryModel> summaryAsync =
        ref.watch(shareSummaryProvider);
    final AsyncValue<ShareTransactionsPageResult> txAsync =
        ref.watch(shareTransactionsProvider);
    final ShareHolderType? selectedHolderType =
        ref.watch(shareHolderTypeFilterProvider);
    final ShareTransactionStatus? selectedStatus =
        ref.watch(shareStatusFilterProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Container(
            decoration: BoxDecoration(
              color: context.cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: context.cardBorderColor),
            ),
            child: IconButton(
              icon: Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 18,
                color: context.textPrimary,
              ),
              onPressed: () => context.safePop(RouteNames.dashboard),
            ),
          ),
        ),
        title: Text(
          context.l10n.myShares,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: 'Space Grotesk',
            color: context.textPrimary,
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: ElevatedButton.icon(
              onPressed: () => context.push(RouteNames.sharesPurchase),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(
                context.bi('Buy Shares', 'ഷെയർ വാങ്ങുക'),
                style: const TextStyle(
                  fontFamily: 'Space Grotesk',
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accentLime,
                foregroundColor: AppColors.ink,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              ),
            ),
          ),
        ],
      ),
      body: ResponsiveLayout.constrainWidth(
        context,
        child: RefreshIndicator(
          color: AppColors.ink,
          backgroundColor: AppColors.accentLime,
          onRefresh: () async {
            ref.invalidate(shareSummaryProvider);
            ref.invalidate(shareTransactionsProvider);
          },
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            children: <Widget>[
              // 1. Shareholding Hero Card & KPIs
              summaryAsync.when(
                loading: () => const DetailPageSkeleton(),
                error: (Object err, _) => ErrorRetryView(
                  title: context.bi(
                    'Unable to load share summary',
                    'ഷെയർ വിവരങ്ങൾ ലോഡ് ചെയ്യാനായില്ല',
                  ),
                  error: err,
                  onRetry: () => ref.refresh(shareSummaryProvider),
                ),
                data: (ShareSummaryModel summary) =>
                    _ShareHeroSummary(summary: summary),
              ),
              const SizedBox(height: 20),

              // 2. Search & Filters
              TextField(
                controller: _searchController,
                onChanged: (String val) {
                  ref.read(shareSearchQueryProvider.notifier).state = val;
                },
                decoration: InputDecoration(
                  hintText: context.bi(
                    'Search Txn #, Receipt #, Cert #, or Holder...',
                    'ഇടപാട് #, രസീത് #, സർട്ടിഫിക്കറ്റ് #, പേര് തിരയുക...',
                  ),
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded),
                          onPressed: () {
                            _searchController.clear();
                            ref
                                .read(shareSearchQueryProvider.notifier)
                                .state = '';
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: context.cardBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide(color: context.cardBorderColor),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide(color: context.cardBorderColor),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Holder Type & Status Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: <Widget>[
                    _FilterChipPill(
                      label: context.bi('All Holders', 'എല്ലാ ഉടമകളും'),
                      selected: selectedHolderType == null,
                      onTap: () => ref
                          .read(shareHolderTypeFilterProvider.notifier)
                          .state = null,
                    ),
                    const SizedBox(width: 8),
                    _FilterChipPill(
                      label: context.l10n.myShares,
                      selected: selectedHolderType == ShareHolderType.agent,
                      onTap: () => ref
                          .read(shareHolderTypeFilterProvider.notifier)
                          .state = ShareHolderType.agent,
                    ),
                    const SizedBox(width: 8),
                    _FilterChipPill(
                      label: context.bi('Customers', 'ഉപഭോക്താക്കൾ'),
                      selected: selectedHolderType == ShareHolderType.customer,
                      onTap: () => ref
                          .read(shareHolderTypeFilterProvider.notifier)
                          .state = ShareHolderType.customer,
                    ),
                    const SizedBox(width: 12),
                    ...ShareTransactionStatus.values.map(
                      (ShareTransactionStatus s) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: _FilterChipPill(
                          label: context.l10n.localizeStatus(s.label),
                          selected: selectedStatus == s,
                          onTap: () {
                            ref
                                .read(shareStatusFilterProvider.notifier)
                                .state = selectedStatus == s ? null : s;
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // 3. Transaction History Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Expanded(
                    child: Text(
                      context.bi('Share Transactions', 'ഷെയർ ഇടപാടുകൾ'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Space Grotesk',
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: context.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '₹100 / Share',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: context.textMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // 4. Transactions List
              txAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (Object err, _) => ErrorRetryView(
                  title: context.bi(
                    'Unable to load transactions',
                    'ഇടപാടുകൾ ലോഡ് ചെയ്യാനായില്ല',
                  ),
                  error: err,
                  onRetry: () => ref.refresh(shareTransactionsProvider),
                ),
                data: (ShareTransactionsPageResult page) {
                  if (page.transactions.isEmpty) {
                    return EmptyStateView(
                      icon: Icons.pie_chart_outline_rounded,
                      title: 'No share transactions found',
                      message:
                          'Record an initial share purchase (min. 5 shares for Agents, 1 share for Customers) to get started.',
                      actionLabel: 'Buy Shares',
                      onAction: () => context.push(RouteNames.sharesPurchase),
                    );
                  }

                  return Column(
                    children: page.transactions
                        .map(
                          (ShareTransactionModel tx) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _ShareTransactionCard(tx: tx),
                          ),
                        )
                        .toList(),
                  );
                },
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShareHeroSummary extends StatelessWidget {
  const _ShareHeroSummary({required this.summary});

  final ShareSummaryModel summary;

  @override
  Widget build(BuildContext context) {
    final ShareKpisModel kpis = summary.kpis;
    final String accountNo =
        summary.account?.shareAccountNumber.isNotEmpty == true
            ? summary.account!.shareAccountNumber
            : 'Pending Initial Allotment';

    return Column(
      children: <Widget>[
        // Dark Hero Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: AppColors.ink,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accentLime,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        accountNo,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    Text(
                      '₹${summary.shareConfig.shareValue.toStringAsFixed(0)} / share',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.border,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'APPROVED SHARE CAPITAL',
                style: TextStyle(
                  fontFamily: 'Space Grotesk',
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.border,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                InrFormatter.format(kpis.totalShareCapital),
                style: const TextStyle(
                  fontFamily: 'Space Grotesk',
                  fontSize: 34,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Text(
                      '${kpis.totalShares} Approved Shares',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.accentLime,
                      ),
                    ),
                    Text(
                      'Min next: ${summary.shareConfig.minNextAgentShares} sh',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        color: AppColors.border,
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
              child: _ShareKpiTile(
                label: 'Pending Requests',
                value: '${kpis.pendingPurchasesCount}',
                sub: InrFormatter.formatWhole(kpis.pendingPurchasesAmount),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ShareKpiTile(
                label: 'Certificates',
                value: '${kpis.certificatesCount}',
                sub:
                    '${kpis.introducedCustomerShareholders} Customer holders',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ShareKpiTile extends StatelessWidget {
  const _ShareKpiTile({
    required this.label,
    required this.value,
    required this.sub,
  });

  final String label;
  final String value;
  final String sub;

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
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: context.textMuted,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Space Grotesk',
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: context.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            sub,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 11,
              color: context.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChipPill extends StatelessWidget {
  const _FilterChipPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.ink : context.cardBg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? AppColors.ink : context.cardBorderColor,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : context.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _ShareTransactionCard extends StatelessWidget {
  const _ShareTransactionCard({required this.tx});

  final ShareTransactionModel tx;

  @override
  Widget build(BuildContext context) {
    final DateFormat df = DateFormat('dd MMM yyyy');
    final String dateText =
        tx.paymentDate != null ? df.format(tx.paymentDate!) : '—';

    return InkWell(
      onTap: () => context.push(RouteNames.shareTransaction(tx.id)),
      borderRadius: BorderRadius.circular(22),
      child: Container(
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
                Expanded(
                  child: Text(
                    tx.transactionNumber,
                    style: TextStyle(
                      fontFamily: 'Space Grotesk',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: context.textPrimary,
                    ),
                  ),
                ),
                StatusBadge.shareTransaction(tx.status, dense: true),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        tx.holderName,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: context.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${tx.holderType.label} • ${tx.purchaseType} • $dateText',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          color: context.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Text(
                      InrFormatter.format(tx.amount),
                      style: TextStyle(
                        fontFamily: 'Space Grotesk',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: context.textPrimary,
                      ),
                    ),
                    Text(
                      '${tx.sharesCount} ${tx.sharesCount == 1 ? 'share' : 'shares'}',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: context.textMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      OutlinedButton.icon(
                        onPressed: () =>
                            context.push(RouteNames.shareReceiptOf(tx.id)),
                        icon: const Icon(Icons.receipt_long_rounded, size: 15),
                        label: const Text('Receipt'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: context.textPrimary,
                          side: BorderSide(color: context.cardBorderColor),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          textStyle: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (tx.hasInvoice)
                        OutlinedButton.icon(
                          onPressed: () =>
                              context.push(RouteNames.shareInvoiceOf(tx.id)),
                          icon: const Icon(Icons.description_outlined, size: 15),
                          label: const Text('Invoice'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: context.textPrimary,
                            side: BorderSide(color: context.cardBorderColor),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            textStyle: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      if (tx.hasCertificate)
                        ElevatedButton.icon(
                          onPressed: () => context
                              .push(RouteNames.shareCertificateOf(tx.id)),
                          icon: const Icon(Icons.workspace_premium_rounded,
                              size: 15),
                          label: const Text('Certificate'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.ink,
                            foregroundColor: AppColors.accentLime,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            textStyle: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: context.textMuted,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
