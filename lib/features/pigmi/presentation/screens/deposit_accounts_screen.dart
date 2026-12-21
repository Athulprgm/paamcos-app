import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/theme_context.dart';
import 'package:multicred_agent/core/utils/inr_formatter.dart';
import 'package:multicred_agent/core/widgets/empty_state_view.dart';
import 'package:multicred_agent/core/widgets/error_retry_view.dart';
import 'package:multicred_agent/features/pigmi/data/models/pigmi_models.dart';
import 'package:multicred_agent/features/pigmi/providers/pigmi_provider.dart';

class DepositAccountsScreen extends ConsumerStatefulWidget {
  const DepositAccountsScreen({super.key});

  @override
  ConsumerState<DepositAccountsScreen> createState() =>
      _DepositAccountsScreenState();
}

class _DepositAccountsScreenState extends ConsumerState<DepositAccountsScreen> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<AuthorizedSchemeModel>> schemesAsync =
        ref.watch(pigmiAuthorizedSchemesProvider);
    final AsyncValue<List<DepositAccountSummaryModel>> depositsAsync =
        ref.watch(pigmiAuthorizedDepositsProvider);
    final int? selectedSchemeId = ref.watch(depositSchemeFilterProvider);
    final String? selectedDueStatus = ref.watch(depositDueStatusFilterProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Deposit Scheme Collections'),
        actions: <Widget>[
          TextButton.icon(
            onPressed: () => context.push(RouteNames.depositsCollection),
            icon: const Icon(Icons.payments_outlined, size: 18),
            label: const Text('Deposit Collect'),
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              ref.invalidate(pigmiAuthorizedSchemesProvider);
              ref.invalidate(pigmiAuthorizedDepositsProvider);
            },
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Search by customer name, mobile or deposit no...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _searchCtrl.clear();
                          ref.read(depositSearchProvider.notifier).state = '';
                          setState(() {});
                        },
                      )
                    : null,
              ),
              onChanged: (String v) {
                ref.read(depositSearchProvider.notifier).state = v;
                setState(() {});
              },
            ),
          ),
          schemesAsync.when(
            data: (List<AuthorizedSchemeModel> schemes) {
              if (schemes.isEmpty) return const SizedBox.shrink();
              return SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: const Text('All Schemes'),
                        selected: selectedSchemeId == null,
                        onSelected: (_) => ref
                            .read(depositSchemeFilterProvider.notifier)
                            .state = null,
                      ),
                    ),
                    ...schemes.map(
                      (AuthorizedSchemeModel s) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(s.name),
                          selected: selectedSchemeId == s.id,
                          onSelected: (_) => ref
                              .read(depositSchemeFilterProvider.notifier)
                              .state = s.id,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
            loading: () => const SizedBox(height: 44),
            error: (_, __) => const SizedBox.shrink(),
          ),
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: <(String?, String)>[
                (null, 'All'),
                ('due_today', 'Due Today'),
                ('overdue', 'Overdue'),
                ('upcoming', 'Upcoming'),
              ].map(((String?, String) item) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(item.$2),
                    selected: selectedDueStatus == item.$1,
                    onSelected: (_) => ref
                        .read(depositDueStatusFilterProvider.notifier)
                        .state = item.$1,
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: depositsAsync.when(
              data: (List<DepositAccountSummaryModel> list) {
                if (list.isEmpty) {
                  return const EmptyStateView(
                    icon: Icons.account_balance_wallet_outlined,
                    title: 'No Assigned Deposit Accounts',
                    message:
                        'Assigned deposit accounts for your authorized schemes will appear here.',
                  );
                }
                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(pigmiAuthorizedDepositsProvider);
                  },
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (BuildContext context, int idx) {
                      return _DepositAccountCard(account: list[idx]);
                    },
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (Object err, _) => ErrorRetryView(
                error: err,
                onRetry: () => ref.invalidate(pigmiAuthorizedDepositsProvider),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DepositAccountCard extends StatelessWidget {
  const _DepositAccountCard({required this.account});

  final DepositAccountSummaryModel account;

  @override
  Widget build(BuildContext context) {
    final bool hasOverdue = account.overdueAmount > 0;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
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
                        account.customerName,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${account.schemeName} • ${account.depositNumber}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: context.textSecondary,
                            ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: (hasOverdue ? AppColors.danger : AppColors.success)
                        .withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    hasOverdue ? 'OVERDUE' : account.status,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: hasOverdue ? AppColors.danger : AppColors.success,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 18),
            Row(
              children: <Widget>[
                _metric(
                  context,
                  'Installment (${account.frequency})',
                  InrFormatter.format(account.installmentAmount),
                ),
                _metric(
                  context,
                  'Paid / Pending',
                  '${account.paidInstallmentsCount} / ${account.pendingInstallmentsCount}',
                ),
                _metric(
                  context,
                  'Outstanding',
                  InrFormatter.format(account.outstandingBalance),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      account.nextDueDate != null
                          ? 'Next Due: ${account.nextDueDate}'
                          : 'No pending due date',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    if (hasOverdue)
                      Text(
                        'Overdue: ${InrFormatter.format(account.overdueAmount)}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.danger,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 38),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  onPressed: (account.allowsCollection &&
                          (account.isOneTime ||
                              account.nextDueAmount > 0 ||
                              account.overdueAmount > 0))
                      ? () => context.pushNamed(
                            RouteNames.pigmiDepositCollect,
                            pathParameters: <String, String>{
                              'id': account.depositId.toString(),
                            },
                            extra: account,
                          )
                      : null,
                  icon: const Icon(Icons.payments_outlined, size: 16),
                  label: Text((account.allowsCollection &&
                          (account.isOneTime ||
                              account.nextDueAmount > 0 ||
                              account.overdueAmount > 0))
                      ? 'Deposit Collect'
                      : 'Completed'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _metric(BuildContext context, String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: Theme.of(context)
                .textTheme
                .labelSmall
                ?.copyWith(color: context.textSecondary),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
