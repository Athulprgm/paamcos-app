import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:multicred_agent/core/errors/app_exception.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/theme_context.dart';
import 'package:multicred_agent/core/utils/image_upload_helper.dart';
import 'package:multicred_agent/core/utils/inr_formatter.dart';
import 'package:multicred_agent/core/utils/responsive_layout.dart';
import 'package:multicred_agent/core/widgets/empty_state_view.dart';
import 'package:multicred_agent/core/widgets/error_retry_view.dart';
import 'package:multicred_agent/features/pigmi/data/models/pigmi_models.dart';
import 'package:multicred_agent/features/pigmi/presentation/screens/upi_camera_capture_screen.dart';
import 'package:multicred_agent/features/pigmi/presentation/widgets/bank_qr_card.dart';
import 'package:multicred_agent/features/pigmi/presentation/widgets/upi_payment_proof_section.dart';
import 'package:multicred_agent/features/pigmi/providers/pigmi_provider.dart';

class DepositAmountCollectionScreen extends ConsumerStatefulWidget {
  const DepositAmountCollectionScreen({
    super.key,
    this.initialDepositId,
    this.initialAccount,
    this.onScanPayment,
  });

  final int? initialDepositId;
  final DepositAccountSummaryModel? initialAccount;
  final Future<UpiPaymentCaptureOutput?> Function()? onScanPayment;

  @override
  ConsumerState<DepositAmountCollectionScreen> createState() =>
      _DepositAmountCollectionScreenState();
}

class _DepositAmountCollectionScreenState
    extends ConsumerState<DepositAmountCollectionScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _amountCtrl = TextEditingController();
  final TextEditingController _utrCtrl = TextEditingController();
  final TextEditingController _remarksCtrl = TextEditingController();

  int? _selectedDepositId;
  int? _hydratedDepositId;
  String _paymentMethod = 'UPI_QR';
  String _collectionMode = 'CURRENT';
  int _installmentCount = 1;
  final UpiOcrAuditState _ocrAudit = UpiOcrAuditState();
  bool _submitting = false;
  bool _loadingQr = false;
  bool _usePrefilledQr = true;
  int _qrRequestId = 0;
  Timer? _qrDebounce;
  PigmiBankQrModel? _qrModel;
  String? _submitError;
  int _activeSectionIndex = 0; // 0: Collect, 1: Full Details, 2: History
  bool _showPaymentsTab = false;
  late String _idempotencyKey;

  void _resetAttemptTokens([int? depositId]) {
    final int targetId = depositId ?? _selectedDepositId ?? 0;
    _idempotencyKey =
        'flutter-dep-$targetId-${DateTime.now().microsecondsSinceEpoch}';
  }

  @override
  void initState() {
    super.initState();
    _selectedDepositId = widget.initialDepositId;
    _resetAttemptTokens(
      widget.initialDepositId ?? widget.initialAccount?.depositId,
    );
    if (widget.initialAccount != null) {
      _hydrateFromSummary(widget.initialAccount!);
    }
  }

  @override
  void dispose() {
    _qrDebounce?.cancel();
    _amountCtrl.dispose();
    _utrCtrl.dispose();
    _remarksCtrl.dispose();
    super.dispose();
  }

  void _hydrateFromSummary(DepositAccountSummaryModel account) {
    if (_hydratedDepositId == account.depositId) return;
    _hydratedDepositId = account.depositId;
    final double suggested = account.outstandingBalance <= 0
        ? 0.0
        : (account.nextDueAmount > 0
            ? account.nextDueAmount
            : account.installmentAmount);
    _amountCtrl.text = suggested > 0 ? suggested.toStringAsFixed(2) : '';
    if (account.overdueAmount > 0) {
      _collectionMode = 'OVERDUE';
    } else if (account.isOneTime) {
      _collectionMode = 'ONE_TIME';
    } else {
      _collectionMode = 'CURRENT';
    }
    _installmentCount = 1;
    _ocrAudit.reset(utrController: _utrCtrl);
    _remarksCtrl.clear();
    _submitError = null;
    _loadQr(account.depositNumber);
  }

  void _selectDeposit(DepositAccountSummaryModel account) {
    final bool accountChanged = _selectedDepositId != account.depositId;
    setState(() {
      _selectedDepositId = account.depositId;
      _hydratedDepositId = null;
      if (accountChanged) {
        _resetAttemptTokens(account.depositId);
      }
    });
    _hydrateFromSummary(account);
    ref.invalidate(depositDetailProvider(account.depositId));
  }

  void _scheduleQrLoad([String? depositNumber]) {
    _qrDebounce?.cancel();
    _qrDebounce = Timer(
      const Duration(milliseconds: 250),
      () => _loadQr(depositNumber),
    );
  }

  Future<void> _loadQr([String? depositNumber]) async {
    if (_paymentMethod != 'UPI_QR') return;
    final int requestId = ++_qrRequestId;
    final double? amt = double.tryParse(_amountCtrl.text.trim());
    setState(() => _loadingQr = true);
    try {
      final PigmiBankQrModel qr = await ref
          .read(pigmiRepositoryProvider)
          .fetchBankQr(
            amount: (amt != null && amt > 0) ? amt : null,
            note: depositNumber != null ? 'Deposit $depositNumber' : null,
          );
      if (mounted && requestId == _qrRequestId) {
        setState(() {
          _qrModel = qr;
          _usePrefilledQr =
              (qr.qrMatrix != null && qr.qrMatrix!.isNotEmpty);
          _loadingQr = false;
        });
      }
    } catch (_) {
      if (mounted && requestId == _qrRequestId) {
        setState(() => _loadingQr = false);
      }
    }
  }

  void _showError(String message) {
    setState(() => _submitError = message);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        backgroundColor: AppColors.danger,
        content: Text(
          message,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  String _formatError(Object error) {
    if (error is AppException) {
      return error.fieldErrors.values.isNotEmpty
          ? error.fieldErrors.values.join('\n')
          : error.userFriendlyMessage;
    }
    return error.toString();
  }

  Future<void> _pickScreenshot(ImageSource source) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? picked = await picker.pickImage(
        source: source,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
      );
      if (picked == null) return;
      await ImageUploadHelper.validate(picked);
      if (mounted) {
        setState(() {
          _ocrAudit.attachManualImage(picked);
          _submitError = null;
        });
      }
    } catch (e) {
      if (mounted) {
        _showError(_formatError(e));
      }
    }
  }

  Future<void> _submit(DepositAccountSummaryModel account) async {
    setState(() => _submitError = null);
    if (!(_formKey.currentState?.validate() ?? false)) {
      _showError('Please fix the highlighted fields before submitting.');
      return;
    }
    final bool isCompletedThisMonth = !account.allowsCollection ||
        (account.nextDueAmount <= 0 &&
            account.overdueAmount <= 0 &&
            !account.isOneTime);
    if (isCompletedThisMonth) {
      _showError(
        'Payment for this month is already completed. Nothing more is due until next month.',
      );
      return;
    }

    if (_paymentMethod != 'CASH') {
      final String cleanUtr = _utrCtrl.text.trim();
      if (cleanUtr.isNotEmpty && !RegExp(r'^\d{12}$').hasMatch(cleanUtr)) {
        _showError('UTR must be exactly 12 digits (0-9) or leave blank');
        return;
      }
      if (_ocrAudit.isFutureTimestamp) {
        _showError('Transaction date and time cannot be in the future (IST).');
        return;
      }
    }

    setState(() => _submitting = true);
    try {
      final double amount = double.parse(_amountCtrl.text.trim());
      final String rawUtr = _utrCtrl.text.trim();
      final bool isCash = _paymentMethod == 'CASH';
      final String? utrNumber =
          (!isCash && rawUtr.isNotEmpty) ? rawUtr : null;
      final List<String> correctionFields =
          _ocrAudit.computeCorrectionFields(rawUtr);
      final DepositCollectionSubmissionModel result = await ref
          .read(pigmiRepositoryProvider)
          .submitDepositCollection(
            depositId: account.depositId,
            amount: amount,
            paymentMethod: _paymentMethod,
            utrNumber: utrNumber,
            collectionMode: _collectionMode,
            installmentCount: _installmentCount,
            remarks: _remarksCtrl.text.trim(),
            idempotencyKey: _idempotencyKey,
            screenshot: _ocrAudit.screenshot,
            transactionDate: isCash ? null : _ocrAudit.apiTransactionDate,
            transactionTime: isCash ? null : _ocrAudit.apiTransactionTime,
            ocrCaptureUsed: !isCash && _ocrAudit.ocrCaptureUsed,
            ocrRawUtr: isCash ? null : _ocrAudit.ocrRawUtr,
            ocrRawDate: isCash ? null : _ocrAudit.ocrRawDate,
            ocrRawTime: isCash ? null : _ocrAudit.ocrRawTime,
            ocrCorrected: !isCash && correctionFields.isNotEmpty,
            ocrCorrectionFields: isCash ? null : correctionFields,
            ocrWarnings: isCash ? null : _ocrAudit.ocrWarnings,
          );

      _resetAttemptTokens(account.depositId);
      _ocrAudit.reset();

      ref.invalidate(pigmiDashboardProvider);
      ref.invalidate(allAuthorizedDepositsProvider);
      ref.invalidate(pigmiAuthorizedDepositsProvider);
      ref.invalidate(depositCollectionHistoryProvider);
      ref.invalidate(depositDetailProvider(account.depositId));

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          backgroundColor: AppColors.ink,
          content: Row(
            children: <Widget>[
              const Icon(
                Icons.check_circle_rounded,
                color: AppColors.accentLime,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Recorded ${InrFormatter.formatWhole(amount)} from ${result.customerName} (${result.collectionNumber})',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
      context.pushReplacement(
        RouteNames.pigmiDepositCollectionOf(result.id),
        extra: result,
      );
    } catch (e) {
      if (!mounted) return;
      _showError(_formatError(e));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _openCustomerPicker(
    List<DepositAccountSummaryModel> deposits,
    List<AuthorizedSchemeModel> schemes,
  ) async {
    final DepositAccountSummaryModel? picked =
        await showModalBottomSheet<DepositAccountSummaryModel>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext ctx) => _DepositCustomerPickerSheet(
        deposits: deposits,
        schemes: schemes,
        selectedDepositId: _selectedDepositId,
      ),
    );
    if (picked != null && mounted) {
      _selectDeposit(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<DepositAccountSummaryModel>> depositsAsync =
        ref.watch(allAuthorizedDepositsProvider);
    final AsyncValue<List<AuthorizedSchemeModel>> schemesAsync =
        ref.watch(pigmiAuthorizedSchemesProvider);
    final AsyncValue<PigmiDashboardModel> dashAsync =
        ref.watch(pigmiDashboardProvider);

    final PigmiLimitsModel? limits = dashAsync.valueOrNull?.limits;
    final bool allowCash = limits?.allowCash ?? true;
    final bool allowUpi = limits?.allowUpi ?? true;

    if (!allowUpi && allowCash && _paymentMethod == 'UPI_QR') {
      _paymentMethod = 'CASH';
    } else if (!allowCash && allowUpi && _paymentMethod == 'CASH') {
      _paymentMethod = 'UPI_QR';
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Deposits Amount Collection'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Refresh all data',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              ref.invalidate(allAuthorizedDepositsProvider);
              ref.invalidate(pigmiAuthorizedSchemesProvider);
              ref.invalidate(pigmiDashboardProvider);
              ref.invalidate(depositCollectionHistoryProvider);
              if (_selectedDepositId != null) {
                ref.invalidate(depositDetailProvider(_selectedDepositId!));
              }
            },
          ),
        ],
      ),
      body: ResponsiveLayout.constrainWidth(
        context,
        maxWidth: 760,
        child: depositsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (Object err, _) => ErrorRetryView(
            title: 'Unable to load deposit accounts',
            error: err,
            onRetry: () {
              ref.invalidate(allAuthorizedDepositsProvider);
              ref.invalidate(pigmiAuthorizedSchemesProvider);
            },
          ),
          data: (List<DepositAccountSummaryModel> deposits) {
            final List<AuthorizedSchemeModel> schemes =
                schemesAsync.valueOrNull ?? const <AuthorizedSchemeModel>[];

            DepositAccountSummaryModel? selectedSummary = widget.initialAccount;
            if (_selectedDepositId != null) {
              for (final DepositAccountSummaryModel d in deposits) {
                if (d.depositId == _selectedDepositId) {
                  selectedSummary = d;
                  break;
                }
              }
            }

            final AsyncValue<DepositDetailModel>? detailAsync =
                _selectedDepositId != null
                    ? ref.watch(depositDetailProvider(_selectedDepositId!))
                    : null;

            final DepositDetailModel? detail = detailAsync?.valueOrNull;
            final DepositAccountSummaryModel? activeAccount =
                detail?.summary ?? selectedSummary;

            if (activeAccount != null &&
                _hydratedDepositId != activeAccount.depositId) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) _hydrateFromSummary(activeAccount);
              });
            }

            final List<DepositAccountSummaryModel> customerDeposits =
                activeAccount == null
                    ? const <DepositAccountSummaryModel>[]
                    : deposits
                        .where(
                          (DepositAccountSummaryModel d) =>
                              d.customerId == activeAccount.customerId,
                        )
                        .toList();

            return RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(allAuthorizedDepositsProvider);
                ref.invalidate(pigmiAuthorizedSchemesProvider);
                ref.invalidate(pigmiDashboardProvider);
                ref.invalidate(depositCollectionHistoryProvider);
                if (_selectedDepositId != null) {
                  ref.invalidate(depositDetailProvider(_selectedDepositId!));
                }
              },
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                children: <Widget>[
                  _buildOverviewStrip(
                    context,
                    deposits: deposits,
                    schemes: schemes,
                    dash: dashAsync.valueOrNull,
                  ),
                  const SizedBox(height: 12),
                  _buildCustomerSelectorCard(
                    context,
                    deposits: deposits,
                    schemes: schemes,
                    activeAccount: activeAccount,
                    customerDeposits: customerDeposits,
                  ),
                  if (_selectedDepositId == null) ...<Widget>[
                    const SizedBox(height: 16),
                    _buildQuickDueCustomers(context, deposits),
                  ] else ...<Widget>[
                    if (detailAsync != null && detailAsync.isLoading && detail == null)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: LinearProgressIndicator(),
                      ),
                    if (detailAsync != null && detailAsync.hasError && detail == null)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: ErrorRetryView(
                          title: 'Failed to fetch full customer deposit data',
                          error: detailAsync.error!,
                          onRetry: () => ref.invalidate(
                            depositDetailProvider(_selectedDepositId!),
                          ),
                        ),
                      ),
                    if (activeAccount != null) ...<Widget>[
                      const SizedBox(height: 12),
                      _buildSelectedAmountSummaryBanner(
                        context,
                        account: activeAccount,
                      ),
                      const SizedBox(height: 12),
                      _buildSectionSwitcher(
                        context,
                        submissionsCount: detail?.submissions.length ?? 0,
                        paymentsCount: detail?.paymentHistory.length ?? 0,
                      ),
                      const SizedBox(height: 12),
                      if (_activeSectionIndex == 0)
                        _buildCollectionFormCard(
                          context,
                          account: activeAccount,
                          allowCash: allowCash,
                          allowUpi: allowUpi,
                        )
                      else if (_activeSectionIndex == 1)
                        _buildCustomerAndSchemeDetailsCard(
                          context,
                          account: activeAccount,
                          detail: detail,
                        )
                      else if (detail != null)
                        _buildCustomerHistoryCard(context, detail)
                      else
                        const Card(
                          margin: EdgeInsets.zero,
                          child: Padding(
                            padding: EdgeInsets.all(20),
                            child: Center(child: CircularProgressIndicator()),
                          ),
                        ),
                    ],
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSelectedAmountSummaryBanner(
    BuildContext context, {
    required DepositAccountSummaryModel account,
  }) {
    final bool hasOverdue = account.overdueAmount > 0;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: <Widget>[
            _miniStat(
              context,
              'Installment',
              InrFormatter.format(account.installmentAmount),
            ),
            _miniStat(
              context,
              'Next Due',
              InrFormatter.format(
                account.outstandingBalance <= 0
                    ? 0.0
                    : (account.nextDueAmount > 0
                        ? account.nextDueAmount
                        : account.installmentAmount),
              ),
              valueColor: account.outstandingBalance > 0 && account.isDueToday
                  ? AppColors.warning
                  : null,
            ),
            _miniStat(
              context,
              hasOverdue ? 'Overdue' : 'Paid',
              hasOverdue
                  ? InrFormatter.format(account.overdueAmount)
                  : InrFormatter.format(account.totalPaidAmount),
              valueColor: hasOverdue ? AppColors.danger : AppColors.success,
            ),
            _miniStat(
              context,
              'Outstanding',
              InrFormatter.format(account.outstandingBalance),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionSwitcher(
    BuildContext context, {
    required int submissionsCount,
    required int paymentsCount,
  }) {
    final int historyTotal = submissionsCount + paymentsCount;
    return SegmentedButton<int>(
      segments: <ButtonSegment<int>>[
        const ButtonSegment<int>(
          value: 0,
          label: Text('Collect'),
          icon: Icon(Icons.payments_outlined, size: 18),
        ),
        const ButtonSegment<int>(
          value: 1,
          label: Text('Full Details'),
          icon: Icon(Icons.info_outline_rounded, size: 18),
        ),
        ButtonSegment<int>(
          value: 2,
          label: Text(historyTotal > 0 ? 'History ($historyTotal)' : 'History'),
          icon: const Icon(Icons.history_rounded, size: 18),
        ),
      ],
      selected: <int>{_activeSectionIndex},
      onSelectionChanged: (Set<int> selected) {
        setState(() => _activeSectionIndex = selected.first);
      },
    );
  }

  Widget _buildOverviewStrip(
    BuildContext context, {
    required List<DepositAccountSummaryModel> deposits,
    required List<AuthorizedSchemeModel> schemes,
    PigmiDashboardModel? dash,
  }) {
    final int dueTodayCount =
        deposits.where((DepositAccountSummaryModel d) => d.isDueToday).length;
    final int overdueCount = deposits
        .where((DepositAccountSummaryModel d) => d.overdueAmount > 0)
        .length;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: <Widget>[
            _miniStat(context, 'Accounts', '${deposits.length}'),
            _miniStat(context, 'Schemes', '${schemes.length}'),
            _miniStat(
              context,
              'Due Today',
              '$dueTodayCount',
              valueColor: dueTodayCount > 0 ? AppColors.warning : null,
            ),
            _miniStat(
              context,
              'Overdue',
              '$overdueCount',
              valueColor: overdueCount > 0 ? AppColors.danger : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _miniStat(
    BuildContext context,
    String label,
    String value, {
    Color? valueColor,
  }) {
    return Expanded(
      child: Column(
        children: <Widget>[
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: valueColor ?? context.textPrimary,
                ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: context.textSecondary,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerSelectorCard(
    BuildContext context, {
    required List<DepositAccountSummaryModel> deposits,
    required List<AuthorizedSchemeModel> schemes,
    required DepositAccountSummaryModel? activeAccount,
    required List<DepositAccountSummaryModel> customerDeposits,
  }) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Expanded(
                  child: Text(
                    'Select Customer & Deposit',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
                if (activeAccount != null)
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _selectedDepositId = null;
                        _hydratedDepositId = null;
                        _amountCtrl.clear();
                        _ocrAudit.reset(utrController: _utrCtrl);
                        _remarksCtrl.clear();
                        _submitError = null;
                        _resetAttemptTokens(0);
                      });
                    },
                    child: const Text('Clear'),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: deposits.isEmpty
                  ? null
                  : () => _openCustomerPicker(deposits, schemes),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: context.cardBorderColor),
                ),
                child: Row(
                  children: <Widget>[
                    const Icon(Icons.person_search_rounded),
                    const SizedBox(width: 12),
                    Expanded(
                      child: activeAccount == null
                          ? Text(
                              deposits.isEmpty
                                  ? 'No assigned deposit accounts found'
                                  : 'Tap to search & select customer...',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(color: context.textSecondary),
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  activeAccount.customerName,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${activeAccount.customerMobile} • ${activeAccount.schemeName} (${activeAccount.depositNumber})',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(color: context.textSecondary),
                                ),
                              ],
                            ),
                    ),
                    const Icon(Icons.keyboard_arrow_down_rounded),
                  ],
                ),
              ),
            ),
            if (customerDeposits.length > 1) ...<Widget>[
              const SizedBox(height: 10),
              Text(
                'Customer Deposit Accounts (${customerDeposits.length})',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: context.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: customerDeposits.map((DepositAccountSummaryModel d) {
                  final bool isSelected = d.depositId == activeAccount?.depositId;
                  return ChoiceChip(
                    label: Text('${d.schemeName} (${d.depositNumber})'),
                    selected: isSelected,
                    onSelected: (_) => _selectDeposit(d),
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildQuickDueCustomers(
    BuildContext context,
    List<DepositAccountSummaryModel> deposits,
  ) {
    if (deposits.isEmpty) {
      return const EmptyStateView(
        icon: Icons.account_balance_wallet_outlined,
        title: 'No Deposit Customers Assigned',
        message:
            'Deposit collection customers assigned to you by Head Office will appear here.',
      );
    }

    final List<DepositAccountSummaryModel> prioritized =
        List<DepositAccountSummaryModel>.from(deposits)
          ..sort((DepositAccountSummaryModel a, DepositAccountSummaryModel b) {
            if (a.overdueAmount > 0 && b.overdueAmount <= 0) return -1;
            if (b.overdueAmount > 0 && a.overdueAmount <= 0) return 1;
            if (a.isDueToday && !b.isDueToday) return -1;
            if (b.isDueToday && !a.isDueToday) return 1;
            return a.customerName.compareTo(b.customerName);
          });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Head Office Assigned Customers (${deposits.length})',
          style: Theme.of(context)
              .textTheme
              .titleSmall
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        ...prioritized.map((DepositAccountSummaryModel account) {
          final bool isFullyPaid = account.outstandingBalance <= 0;
          final bool hasOverdue = !isFullyPaid && account.overdueAmount > 0;
          final double displayDueAmount = isFullyPaid
              ? 0.0
              : (account.nextDueAmount > 0
                  ? account.nextDueAmount
                  : account.installmentAmount);
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              onTap: () => _selectDeposit(account),
              leading: CircleAvatar(
                backgroundColor: (hasOverdue
                        ? AppColors.danger
                        : account.isDueToday && !isFullyPaid
                            ? AppColors.warning
                            : AppColors.success)
                    .withValues(alpha: 0.14),
                child: Icon(
                  Icons.account_balance_outlined,
                  color: hasOverdue
                      ? AppColors.danger
                      : account.isDueToday && !isFullyPaid
                          ? AppColors.warning
                          : AppColors.success,
                ),
              ),
              title: Text(
                account.customerName,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                '${account.schemeName} • ${account.depositNumber}\nInstallment: ${InrFormatter.format(account.installmentAmount)} • Outstanding: ${InrFormatter.format(account.outstandingBalance)}',
              ),
              isThreeLine: true,
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text(
                    InrFormatter.format(displayDueAmount),
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: isFullyPaid ? AppColors.success : null,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isFullyPaid
                        ? 'PAID'
                        : hasOverdue
                            ? 'OVERDUE'
                            : account.isDueToday
                                ? 'DUE TODAY'
                                : account.status,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: isFullyPaid
                          ? AppColors.success
                          : hasOverdue
                              ? AppColors.danger
                              : account.isDueToday
                                  ? AppColors.warning
                                  : AppColors.success,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildCustomerAndSchemeDetailsCard(
    BuildContext context, {
    required DepositAccountSummaryModel account,
    required DepositDetailModel? detail,
  }) {
    final bool hasOverdue = account.overdueAmount > 0;
    final String tenureText = detail != null && detail.tenure > 0
        ? '${detail.tenure} ${detail.tenureUnit}'
        : '-';
    final String interestText = detail != null && detail.interestRate > 0
        ? '${detail.interestRate.toStringAsFixed(2)}% p.a.'
        : '-';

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
                        'Cust No: ${account.customerNumber.isNotEmpty ? account.customerNumber : '-'} • ${account.customerMobile}',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: context.textSecondary),
                      ),
                      if (detail?.customerEmail != null &&
                          detail!.customerEmail!.isNotEmpty)
                        Text(
                          detail.customerEmail!,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: context.textSecondary),
                        ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
            const Divider(height: 20),
            Wrap(
              spacing: 16,
              runSpacing: 12,
              children: <Widget>[
                _detailItem(context, 'Deposit No', account.depositNumber),
                _detailItem(
                  context,
                  'Scheme',
                  '${account.schemeName}${detail != null && detail.schemeCode.isNotEmpty ? ' (${detail.schemeCode})' : ''}',
                ),
                _detailItem(context, 'Frequency', account.frequency),
                _detailItem(context, 'Tenure', tenureText),
                _detailItem(context, 'Interest Rate', interestText),
                _detailItem(
                  context,
                  'Installment',
                  InrFormatter.format(account.installmentAmount),
                ),
                _detailItem(
                  context,
                  'Total Paid',
                  InrFormatter.format(account.totalPaidAmount),
                ),
                _detailItem(
                  context,
                  'Outstanding',
                  InrFormatter.format(account.outstandingBalance),
                ),
                _detailItem(
                  context,
                  'Installments',
                  '${account.paidInstallmentsCount}/${account.totalInstallmentsCount} paid (${account.pendingInstallmentsCount} pending)',
                ),
                _detailItem(
                  context,
                  'Next Due',
                  account.nextDueDate != null
                      ? '${account.nextDueDate} (${InrFormatter.format(account.nextDueAmount)})'
                      : 'No pending due',
                ),
                if (account.overdueAmount > 0)
                  _detailItem(
                    context,
                    'Overdue',
                    '${InrFormatter.format(account.overdueAmount)} (${account.overdueInstallmentsCount} inst.)',
                    valueColor: AppColors.danger,
                  ),
                if (account.pendingVerificationAmount > 0)
                  _detailItem(
                    context,
                    'Pending Verification',
                    InrFormatter.format(account.pendingVerificationAmount),
                    valueColor: AppColors.warning,
                  ),
                if (detail?.startDate != null)
                  _detailItem(context, 'Start Date', detail!.startDate!),
                if (account.maturityDate != null)
                  _detailItem(
                    context,
                    'Maturity',
                    '${account.maturityDate} (${InrFormatter.format(account.maturityAmount)})',
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailItem(
    BuildContext context,
    String label,
    String value, {
    Color? valueColor,
  }) {
    return SizedBox(
      width: 150,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: context.textSecondary,
                ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: valueColor ?? context.textPrimary,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildCollectionFormCard(
    BuildContext context, {
    required DepositAccountSummaryModel account,
    required bool allowCash,
    required bool allowUpi,
  }) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'Collect Deposit Amount',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _collectionMode,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Collection Type'),
                items: const <DropdownMenuItem<String>>[
                  DropdownMenuItem(value: 'CURRENT', child: Text('Current Due')),
                  DropdownMenuItem(value: 'OVERDUE', child: Text('Overdue')),
                  DropdownMenuItem(value: 'ADVANCE', child: Text('Advance')),
                  DropdownMenuItem(value: 'PARTIAL', child: Text('Partial')),
                  DropdownMenuItem(
                    value: 'MULTIPLE',
                    child: Text('Multiple Installments'),
                  ),
                  DropdownMenuItem(
                    value: 'ONE_TIME',
                    child: Text('One-Time Deposit'),
                  ),
                ],
                onChanged: (String? val) {
                  if (val == null) return;
                  setState(() {
                    _collectionMode = val;
                    if (val == 'MULTIPLE' && account.installmentAmount > 0) {
                      _amountCtrl.text =
                          (account.installmentAmount * _installmentCount)
                              .toStringAsFixed(2);
                    }
                  });
                },
              ),
              if (_collectionMode == 'MULTIPLE') ...<Widget>[
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    const Text('Installment Count'),
                    Row(
                      children: <Widget>[
                        IconButton(
                          onPressed: _installmentCount > 1
                              ? () {
                                  setState(() {
                                    _installmentCount--;
                                    if (account.installmentAmount > 0) {
                                      _amountCtrl.text =
                                          (account.installmentAmount *
                                                  _installmentCount)
                                              .toStringAsFixed(2);
                                    }
                                  });
                                  _loadQr(account.depositNumber);
                                }
                              : null,
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                        Text(
                          '$_installmentCount',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            setState(() {
                              _installmentCount++;
                              if (account.installmentAmount > 0) {
                                _amountCtrl.text = (account.installmentAmount *
                                        _installmentCount)
                                    .toStringAsFixed(2);
                              }
                            });
                            _loadQr(account.depositNumber);
                          },
                          icon: const Icon(Icons.add_circle_outline),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              TextFormField(
                controller: _amountCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Collection Amount (₹)',
                  prefixText: '₹ ',
                ),
                validator: (String? v) {
                  final double? amt = double.tryParse((v ?? '').trim());
                  if (amt == null || amt <= 0) {
                    return 'Enter a valid amount greater than 0';
                  }
                  return null;
                },
                onChanged: (_) => _scheduleQrLoad(account.depositNumber),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: <Widget>[
                  if (account.nextDueAmount > 0)
                    ActionChip(
                      label: Text(
                        'Next Due (${InrFormatter.format(account.nextDueAmount)})',
                      ),
                      onPressed: () {
                        _amountCtrl.text =
                            account.nextDueAmount.toStringAsFixed(2);
                        _loadQr(account.depositNumber);
                      },
                    ),
                  if (account.installmentAmount > 0)
                    ActionChip(
                      label: Text(
                        '1x (${InrFormatter.format(account.installmentAmount)})',
                      ),
                      onPressed: () {
                        _amountCtrl.text =
                            account.installmentAmount.toStringAsFixed(2);
                        _loadQr(account.depositNumber);
                      },
                    ),
                  if (account.overdueAmount > 0)
                    ActionChip(
                      label: Text(
                        'Overdue (${InrFormatter.format(account.overdueAmount)})',
                      ),
                      onPressed: () {
                        _amountCtrl.text =
                            account.overdueAmount.toStringAsFixed(2);
                        setState(() => _collectionMode = 'OVERDUE');
                        _loadQr(account.depositNumber);
                      },
                    ),
                  if (account.outstandingBalance > 0)
                    ActionChip(
                      label: Text(
                        'Full (${InrFormatter.format(account.outstandingBalance)})',
                      ),
                      onPressed: () {
                        _amountCtrl.text =
                            account.outstandingBalance.toStringAsFixed(2);
                        _loadQr(account.depositNumber);
                      },
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Payment Mode',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: <ButtonSegment<String>>[
                  if (allowUpi)
                    const ButtonSegment<String>(
                      value: 'UPI_QR',
                      label: Text('UPI QR'),
                      icon: Icon(Icons.qr_code_2_rounded),
                    ),
                  if (allowCash)
                    const ButtonSegment<String>(
                      value: 'CASH',
                      label: Text('Cash'),
                      icon: Icon(Icons.payments_outlined),
                    ),
                ],
                selected: <String>{_paymentMethod},
                onSelectionChanged: (Set<String> s) {
                  setState(() => _paymentMethod = s.first);
                  if (s.first == 'UPI_QR') {
                    _loadQr(account.depositNumber);
                  }
                },
              ),
              if (!account.allowsCollection ||
                  (!account.isOneTime &&
                      account.nextDueAmount <= 0 &&
                      account.overdueAmount <= 0)) ...<Widget>[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: AppColors.success.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: <Widget>[
                      const Icon(Icons.check_circle_rounded,
                          color: AppColors.success),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          account.outstandingBalance <= 0
                              ? 'Deposit is fully paid. No further payments due.'
                              : 'Payment for this month is already completed. Next payment is due next month.',
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w600,
                            color: AppColors.success,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (_paymentMethod == 'UPI_QR' &&
                  account.allowsCollection &&
                  (account.isOneTime ||
                      account.nextDueAmount > 0 ||
                      account.overdueAmount > 0)) ...<Widget>[
                const SizedBox(height: 14),
                if (_loadingQr)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(12),
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (_qrModel != null)
                  BankQrCard(
                    qr: _qrModel!,
                    amount: double.tryParse(_amountCtrl.text.trim()),
                    usePrefilledQr: _usePrefilledQr,
                    onToggleMode: (bool prefilled) {
                      setState(() => _usePrefilledQr = prefilled);
                    },
                  ),
                const SizedBox(height: 12),
                UpiPaymentProofSection(
                  utrController: _utrCtrl,
                  auditState: _ocrAudit,
                  onChanged: () => setState(() {
                    _submitError = null;
                  }),
                  onPickGallery: () => _pickScreenshot(ImageSource.gallery),
                  onScanPayment: (account.allowsCollection &&
                          (account.isOneTime ||
                              account.nextDueAmount > 0 ||
                              account.overdueAmount > 0))
                      ? widget.onScanPayment
                      : null,
                ),
              ],
              const SizedBox(height: 12),
              TextFormField(
                controller: _remarksCtrl,
                decoration:
                    const InputDecoration(labelText: 'Remarks (Optional)'),
                maxLines: 2,
              ),
              if (_submitError != null) ...<Widget>[
                const SizedBox(height: 10),
                Text(
                  _submitError!,
                  style: const TextStyle(
                    color: AppColors.danger,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: (_submitting ||
                        !account.allowsCollection ||
                        (!account.isOneTime &&
                            account.nextDueAmount <= 0 &&
                            account.overdueAmount <= 0))
                    ? null
                    : () => _submit(account),
                icon: _submitting
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check_circle_outline_rounded),
                label: Text(
                  _submitting
                      ? 'Submitting...'
                      : (!account.allowsCollection ||
                              (!account.isOneTime &&
                                  account.nextDueAmount <= 0 &&
                                  account.overdueAmount <= 0))
                          ? 'Paid For This Month'
                          : 'Submit Deposit Collection',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCustomerHistoryCard(
    BuildContext context,
    DepositDetailModel detail,
  ) {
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
                  child: ChoiceChip(
                    label: Text(
                      'Submissions (${detail.submissions.length})',
                    ),
                    selected: !_showPaymentsTab,
                    onSelected: (_) =>
                        setState(() => _showPaymentsTab = false),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ChoiceChip(
                    label: Text(
                      'Payment History (${detail.paymentHistory.length})',
                    ),
                    selected: _showPaymentsTab,
                    onSelected: (_) => setState(() => _showPaymentsTab = true),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (!_showPaymentsTab) ...<Widget>[
              if (detail.submissions.isEmpty)
                Text(
                  'No submissions recorded for this deposit yet.',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: context.textSecondary),
                )
              else
                ...detail.submissions.map(
                  (DepositCollectionSubmissionModel s) => ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      '${s.collectionNumber} • ${InrFormatter.format(s.amount)}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      '${s.collectionDate ?? ''} • ${s.paymentMethod} (${s.collectionMode})',
                    ),
                    trailing: Text(
                      s.status.label,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        color: s.status == PigmiCollectionStatus.verified
                            ? AppColors.success
                            : s.status == PigmiCollectionStatus.rejected
                                ? AppColors.danger
                                : AppColors.warning,
                      ),
                    ),
                  ),
                ),
            ] else ...<Widget>[
              if (detail.paymentHistory.isEmpty)
                Text(
                  'No verified payment ledger entries yet.',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: context.textSecondary),
                )
              else
                ...detail.paymentHistory.map(
                  (DepositPaymentHistoryModel p) => ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      '${p.paymentNumber} • ${InrFormatter.format(p.amount)}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      '${p.paymentDate ?? ''} • ${p.paymentMethod}${p.referenceNumber.isNotEmpty ? ' • ${p.referenceNumber}' : ''}',
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DepositCustomerPickerSheet extends StatefulWidget {
  const _DepositCustomerPickerSheet({
    required this.deposits,
    required this.schemes,
    this.selectedDepositId,
  });

  final List<DepositAccountSummaryModel> deposits;
  final List<AuthorizedSchemeModel> schemes;
  final int? selectedDepositId;

  @override
  State<_DepositCustomerPickerSheet> createState() =>
      _DepositCustomerPickerSheetState();
}

class _DepositCustomerPickerSheetState
    extends State<_DepositCustomerPickerSheet> {
  final TextEditingController _searchCtrl = TextEditingController();
  int? _schemeFilterId;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String query = _searchCtrl.text.trim().toLowerCase();
    final List<DepositAccountSummaryModel> filtered =
        widget.deposits.where((DepositAccountSummaryModel d) {
      if (_schemeFilterId != null && d.schemeId != _schemeFilterId) {
        return false;
      }
      if (query.isEmpty) return true;
      return d.customerName.toLowerCase().contains(query) ||
          d.customerMobile.toLowerCase().contains(query) ||
          d.customerNumber.toLowerCase().contains(query) ||
          d.depositNumber.toLowerCase().contains(query) ||
          d.schemeName.toLowerCase().contains(query);
    }).toList();

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.82,
      child: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Expanded(
                  child: Text(
                    'Select Customer / Deposit Account',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _searchCtrl,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'Search name, mobile, customer no, deposit no...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.clear_rounded),
                      )
                    : null,
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          if (widget.schemes.isNotEmpty) ...<Widget>[
            const SizedBox(height: 8),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: const Text('All'),
                      selected: _schemeFilterId == null,
                      onSelected: (_) => setState(() => _schemeFilterId = null),
                    ),
                  ),
                  ...widget.schemes.map(
                    (AuthorizedSchemeModel s) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(s.name),
                        selected: _schemeFilterId == s.id,
                        onSelected: (_) =>
                            setState(() => _schemeFilterId = s.id),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 8),
          Expanded(
            child: filtered.isEmpty
                ? const Center(child: Text('No matching customers found.'))
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (BuildContext context, int index) {
                      final DepositAccountSummaryModel item = filtered[index];
                      final bool selected =
                          item.depositId == widget.selectedDepositId;
                      final bool isFullyPaid = item.outstandingBalance <= 0;
                      final double displayDueAmount = isFullyPaid
                          ? 0.0
                          : (item.nextDueAmount > 0
                              ? item.nextDueAmount
                              : item.installmentAmount);
                      return ListTile(
                        selected: selected,
                        onTap: () => Navigator.of(context).pop(item),
                        leading: CircleAvatar(
                          child: Text(
                            item.customerName.isNotEmpty
                                ? item.customerName[0].toUpperCase()
                                : 'C',
                          ),
                        ),
                        title: Text(
                          item.customerName,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          '${item.customerMobile} • ${item.schemeName} (${item.depositNumber})',
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: <Widget>[
                            Text(
                              InrFormatter.format(displayDueAmount),
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: isFullyPaid ? AppColors.success : null,
                              ),
                            ),
                            if (isFullyPaid)
                              const Text(
                                'PAID',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: AppColors.success,
                                  fontWeight: FontWeight.w700,
                                ),
                              )
                            else if (item.overdueAmount > 0)
                              const Text(
                                'OVERDUE',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: AppColors.danger,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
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
