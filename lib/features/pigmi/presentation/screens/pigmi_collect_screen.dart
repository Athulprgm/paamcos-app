import 'dart:io';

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
import 'package:multicred_agent/core/utils/nav_extensions.dart';
import 'package:multicred_agent/core/utils/responsive_layout.dart';
import 'package:multicred_agent/core/widgets/app_shimmer.dart';
import 'package:multicred_agent/core/widgets/error_retry_view.dart';
import 'package:multicred_agent/core/widgets/humane_ui.dart';
import 'package:multicred_agent/features/pigmi/data/models/pigmi_models.dart';
import 'package:multicred_agent/features/pigmi/presentation/screens/upi_camera_capture_screen.dart';
import 'package:multicred_agent/features/pigmi/presentation/widgets/pigmi_ui_widgets.dart';
import 'package:multicred_agent/features/pigmi/presentation/widgets/qr_matrix_view.dart';
import 'package:multicred_agent/features/pigmi/presentation/widgets/upi_payment_proof_section.dart';
import 'package:multicred_agent/features/pigmi/providers/pigmi_provider.dart';

class PigmiCollectScreen extends ConsumerStatefulWidget {
  const PigmiCollectScreen({
    super.key,
    this.initialAccountId,
    this.onScanPayment,
  });

  final int? initialAccountId;
  final Future<UpiPaymentCaptureOutput?> Function()? onScanPayment;

  @override
  ConsumerState<PigmiCollectScreen> createState() => _PigmiCollectScreenState();
}

class _PigmiCollectScreenState extends ConsumerState<PigmiCollectScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _utrController = TextEditingController();
  final TextEditingController _remarksController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  int? _selectedAccountId;
  String _paymentMode = 'UPI'; // 'UPI' or 'CASH'
  bool _allowAdvance = false;
  bool _initialHydrated = false;
  bool _showQrStep = false;
  bool _usePrefilledQr = false;
  bool _loadingQr = false;
  PigmiBankQrModel? _bankQr;
  final UpiOcrAuditState _ocrAudit = UpiOcrAuditState();
  String? _submitError;
  late String _idempotencyKey;

  void _resetAttemptTokens() {
    _idempotencyKey =
        'flutter-pigmi-${DateTime.now().microsecondsSinceEpoch}';
  }

  @override
  void initState() {
    super.initState();
    _selectedAccountId = widget.initialAccountId;
    _resetAttemptTokens();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _amountController.dispose();
    _utrController.dispose();
    _remarksController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  String _formatError(Object e) {
    if (e is AppException) {
      return e.fieldErrors.values.isNotEmpty
          ? e.fieldErrors.values.join('\n')
          : e.userFriendlyMessage;
    }
    return e.toString();
  }

  void _showError(String message) {
    setState(() => _submitError = message);
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    }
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

  PigmiCustomerModel? _findCustomer(List<PigmiCustomerModel> customers) {
    if (_selectedAccountId == null) return null;
    for (final PigmiCustomerModel c in customers) {
      if (c.pigmiCustomerAccountId == _selectedAccountId) return c;
    }
    return null;
  }

  void _onPaymentModeChanged(String mode) {
    if (_paymentMode == mode) return;
    setState(() {
      _paymentMode = mode;
      _submitError = null;
      if (mode == 'CASH') {
        _showQrStep = false;
      }
    });
  }

  void _addQuickAmount(double value, {bool overwrite = false}) {
    final double current = overwrite
        ? 0.0
        : (double.tryParse(_amountController.text.trim()) ?? 0.0);
    final double newTotal = current + value;
    setState(() {
      _amountController.text = newTotal.toStringAsFixed(0);
      _showQrStep = false;
    });
  }

  Future<void> _loadBankQr(double amount, PigmiCustomerModel customer) async {
    setState(() {
      _loadingQr = true;
      _submitError = null;
    });
    try {
      final PigmiBankQrModel qr = await ref
          .read(pigmiRepositoryProvider)
          .fetchBankQr(
            amount: amount,
            note: 'Pigmi ${customer.pigmiAccountNumber}',
          );
      if (!mounted) return;
      setState(() {
        _bankQr = qr;
        _showQrStep = true;
        _usePrefilledQr = (qr.qrMatrix != null && qr.qrMatrix!.isNotEmpty);
        _loadingQr = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadingQr = false);
      _showError(_formatError(e));
    }
  }

  Future<void> _pickScreenshot(ImageSource source) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? picked = await picker.pickImage(
        source: source,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 90,
      );
      if (picked == null) return;
      await ImageUploadHelper.validate(picked);
      if (!mounted) return;
      setState(() {
        _ocrAudit.attachManualImage(picked);
        _submitError = null;
      });
    } catch (e) {
      if (!mounted) return;
      _showError(_formatError(e));
    }
  }

  Future<void> _submit(PigmiCustomerModel customer) async {
    setState(() => _submitError = null);
    if (!(_formKey.currentState?.validate() ?? false)) {
      _showError('Please fix the highlighted fields above.');
      return;
    }

    final double amount =
        double.tryParse(_amountController.text.trim()) ?? 0.0;
    if (amount <= 0) {
      _showError('Please enter an amount greater than ₹0.');
      return;
    }

    final bool isAdvanceMode = _allowAdvance ||
        customer.targetAmount <= 0 ||
        amount > customer.availableCollectableBalance;

    if (customer.collectedToday && !isAdvanceMode) {
      _showError(
        'Daily collection for ${customer.name} has already been completed today. Multiple collections on a single day are not permitted.',
      );
      return;
    }

    if (_paymentMode == 'UPI') {
      final String cleanUtr = _utrController.text.trim();
      if (cleanUtr.isNotEmpty && !RegExp(r'^\d{12}$').hasMatch(cleanUtr)) {
        _showError('UTR must be exactly 12 digits (0-9) or leave blank');
        return;
      }
      if (_ocrAudit.isFutureTimestamp) {
        _showError('Transaction date and time cannot be in the future (IST).');
        return;
      }
    }

    final String rawUtr = _utrController.text.trim();
    final String? utr = rawUtr.isNotEmpty ? rawUtr : null;
    final List<String> correctionFields =
        _ocrAudit.computeCorrectionFields(rawUtr);
    final bool allowAdvance = _allowAdvance ||
        customer.targetAmount <= 0 ||
        amount > customer.availableCollectableBalance;

    try {
      final String emailToUse = _emailController.text.trim();

      final PigmiCollectionModel created =
          await ref.read(pigmiSubmitNotifierProvider.notifier).submit(
                pigmiCustomerAccountId: customer.pigmiCustomerAccountId,
                customerId: customer.customerId,
                amount: amount,
                utrNumber: utr,
                paymentMethod: _paymentMode,
                allowAdvance: allowAdvance,
                customerEmail: emailToUse.isNotEmpty ? emailToUse : null,
                sendEmail: true,
                remarks: _remarksController.text.trim(),
                idempotencyKey: _idempotencyKey,
                screenshot: _ocrAudit.screenshot,
                transactionDate: _paymentMode == 'UPI'
                    ? _ocrAudit.apiTransactionDate
                    : null,
                transactionTime: _paymentMode == 'UPI'
                    ? _ocrAudit.apiTransactionTime
                    : null,
                ocrCaptureUsed: _paymentMode == 'UPI' && _ocrAudit.ocrCaptureUsed,
                ocrRawUtr: _paymentMode == 'UPI' ? _ocrAudit.ocrRawUtr : null,
                ocrRawDate: _paymentMode == 'UPI' ? _ocrAudit.ocrRawDate : null,
                ocrRawTime: _paymentMode == 'UPI' ? _ocrAudit.ocrRawTime : null,
                ocrCorrected:
                    _paymentMode == 'UPI' && correctionFields.isNotEmpty,
                ocrCorrectionFields:
                    _paymentMode == 'UPI' ? correctionFields : null,
                ocrWarnings:
                    _paymentMode == 'UPI' ? _ocrAudit.ocrWarnings : null,
              );

      _resetAttemptTokens();
      _ocrAudit.reset();

      if (!mounted) return;
      final String emailMsg =
          (created.status == PigmiCollectionStatus.verified &&
                  emailToUse.isNotEmpty)
              ? ' · invoice sent to $emailToUse'
              : '';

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
                  'Recorded ${InrFormatter.formatWhole(amount)} from ${customer.name} (${created.collectionNumber})$emailMsg',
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
      context.pushReplacement(RouteNames.pigmiCollectionOf(created.id));
    } catch (e) {
      if (!mounted) return;
      _showError(_formatError(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<PigmiCustomersPageModel> customersAsync =
        ref.watch(pigmiAllCustomersProvider);
    final bool isSubmitting = ref.watch(pigmiSubmitNotifierProvider).isLoading;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: <Widget>[
          Positioned(
            top: -120,
            left: -80,
            child: HumaneGlowBlob(
              size: 300,
              color: AppColors.accentLime
                  .withValues(alpha: context.isDark ? 0.08 : 0.18),
            ),
          ),
          SafeArea(
            bottom: false,
            child: ResponsiveLayout.constrainWidth(
              context,
              child: Column(
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                    child: Row(
                      children: <Widget>[
                        PigmiHeaderIconButton(
                          icon: Icons.arrow_back_ios_new_rounded,
                          tooltip: 'Back',
                          onTap: () => context.safePop(RouteNames.pigmi),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'Collect a saving',
                                style: TextStyle(
                                  fontFamily: 'Space Grotesk',
                                  color: context.textPrimary,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.4,
                                  fontSize: 21,
                                ),
                              ),
                              Text(
                                'Cash or UPI, recorded in seconds',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  color: context.textMuted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: customersAsync.when(
                      loading: () => const DetailPageSkeleton(),
                      error: (Object e, _) => ErrorRetryView(
                        title: 'Could not load your customers',
                        error: e,
                        onRetry: () => ref.invalidate(pigmiAllCustomersProvider),
                      ),
                      data: (PigmiCustomersPageModel page) {
                        final List<PigmiCustomerModel> customers =
                            page.customers;
                        final PigmiCustomerModel? selectedCustomer =
                            _findCustomer(customers);

                        if (!_initialHydrated && selectedCustomer != null) {
                          _initialHydrated = true;
                          if (selectedCustomer.dailyExpectedAmount != null &&
                              selectedCustomer.dailyExpectedAmount! > 0 &&
                              _amountController.text.isEmpty) {
                            _amountController.text = selectedCustomer
                                .dailyExpectedAmount!
                                .toStringAsFixed(0);
                          }
                          if (selectedCustomer.email != null &&
                              selectedCustomer.email!.isNotEmpty &&
                              _emailController.text.isEmpty) {
                            _emailController.text = selectedCustomer.email!;
                          }
                        }

                        int idx = 0;
                        final PigmiDashboardModel? dash =
                            ref.watch(pigmiDashboardProvider).valueOrNull;
                        final PigmiLimitsModel limits = page.limits.hasAnyLimit
                            ? page.limits
                            : (dash?.limits ?? page.limits);
                        final String limitPillLabel = limits
                                .hasDailyCollectionLimit
                            ? 'Left today: ${InrFormatter.formatWhole(limits.remainingDailyAmount ?? limits.dailyCollectionLimit!)}'
                            : limits.hasPerTransactionLimit
                                ? 'Max ${InrFormatter.formatWhole(limits.perTransactionLimit!)} / txn'
                                : limits.hasMonthlyCollectionLimit
                                    ? 'Left month: ${InrFormatter.formatWhole(limits.remainingMonthlyAmount ?? limits.monthlyCollectionLimit!)}'
                                    : limits.hasDailyTransactionLimit
                                        ? '${limits.remainingDailyTransactions ?? limits.dailyTransactionLimit!} txns left'
                                        : 'No Daily Limit';
                        final String dailyHeading = limits
                                .hasDailyCollectionLimit
                            ? 'Left Today'
                            : limits.hasMonthlyCollectionLimit
                                ? 'Left This Month'
                                : 'Daily Collection';
                        final String dailyValue = limits.hasDailyCollectionLimit
                            ? InrFormatter.formatWhole(
                                limits.remainingDailyAmount ??
                                    limits.dailyCollectionLimit!,
                              )
                            : limits.hasMonthlyCollectionLimit
                                ? InrFormatter.formatWhole(
                                    limits.remainingMonthlyAmount ??
                                        limits.monthlyCollectionLimit!,
                                  )
                                : 'Uncapped';
                        final String? dailySub = limits.hasDailyCollectionLimit
                            ? 'of ${InrFormatter.formatWhole(limits.dailyCollectionLimit!)} limit'
                            : limits.hasMonthlyCollectionLimit
                                ? 'of ${InrFormatter.formatWhole(limits.monthlyCollectionLimit!)} limit'
                                : null;
                        final String rightHeading = limits
                                .hasPerTransactionLimit
                            ? 'Per Collection'
                            : limits.hasDailyTransactionLimit
                                ? 'Txns Left Today'
                                : (limits.effectiveMaxCollectableNow != null &&
                                        limits.effectiveMaxCollectableNow! > 0)
                                    ? 'Max Collectable'
                                    : 'Deposit Mode';
                        final String rightValue = limits.hasPerTransactionLimit
                            ? InrFormatter.formatWhole(
                                limits.perTransactionLimit!,
                              )
                            : limits.hasDailyTransactionLimit
                                ? '${limits.remainingDailyTransactions ?? limits.dailyTransactionLimit!} / ${limits.dailyTransactionLimit!}'
                                : (limits.effectiveMaxCollectableNow != null &&
                                        limits.effectiveMaxCollectableNow! > 0)
                                    ? InrFormatter.formatWhole(
                                        limits.effectiveMaxCollectableNow!,
                                      )
                                    : 'Flexible';

                        return Form(
                          key: _formKey,
                          child: ListView(
                            controller: _scrollController,
                            padding: const EdgeInsets.fromLTRB(20, 14, 20, 44),
                            physics: const BouncingScrollPhysics(),
                            children: <Widget>[
                              // Calm Hero Banner with Live Headroom
                              HumaneReveal(
                                index: idx++,
                                child: HumaneHeroSurface(
                                  padding: const EdgeInsets.all(20),
                                  radius: 26,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Row(
                                        children: <Widget>[
                                          HumaneGlassPill(
                                            label: _paymentMode == 'UPI'
                                                ? 'UPI / Bank QR'
                                                : 'Cash handover',
                                            dotColor: AppColors.accentLime,
                                          ),
                                          const Spacer(),
                                          Flexible(
                                            child: HumaneGlassPill(
                                              icon: limits.hasAnyLimit
                                                  ? Icons.speed_rounded
                                                  : Icons.all_inclusive_rounded,
                                              label: limitPillLabel,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 16),
                                      Row(
                                        children: <Widget>[
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: <Widget>[
                                                Text(
                                                  dailyHeading,
                                                  style: TextStyle(
                                                    fontFamily: 'Inter',
                                                    fontSize: 11.5,
                                                    color: Colors.white
                                                        .withValues(
                                                      alpha: 0.68,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(height: 3),
                                                FittedBox(
                                                  fit: BoxFit.scaleDown,
                                                  alignment:
                                                      Alignment.centerLeft,
                                                  child: Text(
                                                    dailyValue,
                                                    style: const TextStyle(
                                                      fontFamily:
                                                          'Space Grotesk',
                                                      fontSize: 24,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                ),
                                                if (dailySub != null) ...<Widget>[
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    dailySub,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontFamily: 'Inter',
                                                      fontSize: 11,
                                                      color: Colors.white
                                                          .withValues(
                                                        alpha: 0.65,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                          ),
                                          Container(
                                            width: 1,
                                            height: 36,
                                            margin: const EdgeInsets.symmetric(
                                              horizontal: 14,
                                            ),
                                            color: Colors.white
                                                .withValues(alpha: 0.14),
                                          ),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: <Widget>[
                                                Text(
                                                  rightHeading,
                                                  style: TextStyle(
                                                    fontFamily: 'Inter',
                                                    fontSize: 11.5,
                                                    color: Colors.white
                                                        .withValues(
                                                      alpha: 0.68,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(height: 3),
                                                FittedBox(
                                                  fit: BoxFit.scaleDown,
                                                  alignment:
                                                      Alignment.centerLeft,
                                                  child: Text(
                                                    rightValue,
                                                    style: const TextStyle(
                                                      fontFamily:
                                                          'Space Grotesk',
                                                      fontSize: 24,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color:
                                                          AppColors.accentLime,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              const SizedBox(height: 20),

                              if (_submitError != null) ...<Widget>[
                                PigmiErrorBanner(message: _submitError!),
                                const SizedBox(height: 16),
                              ],

                              // STEP 1: Who are you collecting from?
                              HumaneReveal(
                                index: idx++,
                                child: const _StepHeader(
                                  stepNumber: '1',
                                  title: 'Who is paying?',
                                  subtitle: 'Pick their Pigmi savings account',
                                ),
                              ),
                              const SizedBox(height: 10),
                              HumaneReveal(
                                index: idx++,
                                child: DropdownButtonFormField<int>(
                                  initialValue: customers.any(
                                    (PigmiCustomerModel c) =>
                                        c.pigmiCustomerAccountId ==
                                        _selectedAccountId,
                                  )
                                      ? _selectedAccountId
                                      : null,
                                  isExpanded: true,
                                  dropdownColor: context.cardBg,
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    color: context.textPrimary,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                  decoration: InputDecoration(
                                    filled: true,
                                    fillColor: context.cardBg,
                                    prefixIcon: Icon(
                                      Icons.person_search_rounded,
                                      color: context.textMuted,
                                      size: 20,
                                    ),
                                    hintText: 'Choose a customer...',
                                  ),
                                  items: customers
                                      .map(
                                        (PigmiCustomerModel c) =>
                                            DropdownMenuItem<int>(
                                          value: c.pigmiCustomerAccountId,
                                          child: Text(
                                            c.targetAmount > 0
                                                ? '${c.name} (${c.pigmiAccountNumber}) — ${InrFormatter.format(c.availableCollectableBalance)}'
                                                : '${c.name} (${c.pigmiAccountNumber}) — Open Daily',
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (int? val) {
                                    setState(() {
                                      if (_selectedAccountId != val) {
                                        _resetAttemptTokens();
                                      }
                                      _selectedAccountId = val;
                                      _showQrStep = false;
                                      _allowAdvance = false;
                                      _submitError = null;
                                      final PigmiCustomerModel? found =
                                          _findCustomer(customers);
                                      if (found?.dailyExpectedAmount != null &&
                                          found!.dailyExpectedAmount! > 0) {
                                        _amountController.text = found
                                            .dailyExpectedAmount!
                                            .toStringAsFixed(0);
                                      } else {
                                        _amountController.clear();
                                      }
                                      _emailController.text =
                                          found?.email ?? '';
                                    });
                                  },
                                  validator: (int? val) => val == null
                                      ? 'Please pick a customer'
                                      : null,
                                ),
                              ),

                              if (selectedCustomer != null) ...<Widget>[
                                const SizedBox(height: 12),
                                _CustomerSummaryCard(
                                  customer: selectedCustomer,
                                ),
                              ],

                              const SizedBox(height: 24),

                              // STEP 2: How much?
                              HumaneReveal(
                                index: idx++,
                                child: const _StepHeader(
                                  stepNumber: '2',
                                  title: 'How much are they saving?',
                                  subtitle: 'Type an amount or tap a quick add',
                                ),
                              ),
                              const SizedBox(height: 10),
                              HumaneReveal(
                                index: idx++,
                                child: PigmiSurfaceCard(
                                  radius: 22,
                                  padding: const EdgeInsets.all(18),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      TextFormField(
                                        controller: _amountController,
                                        keyboardType: const TextInputType
                                            .numberWithOptions(decimal: true),
                                        style: TextStyle(
                                          fontFamily: 'Space Grotesk',
                                          fontSize: 32,
                                          fontWeight: FontWeight.w700,
                                          color: context.textPrimary,
                                          fontFeatures: const <FontFeature>[
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                        decoration: InputDecoration(
                                          prefixIcon: Padding(
                                            padding: const EdgeInsets.only(
                                              left: 16,
                                              right: 8,
                                            ),
                                            child: Text(
                                              '₹',
                                              style: TextStyle(
                                                fontFamily: 'Space Grotesk',
                                                fontSize: 32,
                                                fontWeight: FontWeight.w700,
                                                color: context.isDark
                                                    ? AppColors.accentLime
                                                    : AppColors.ink,
                                              ),
                                            ),
                                          ),
                                          prefixIconConstraints:
                                              const BoxConstraints(
                                            minWidth: 0,
                                            minHeight: 0,
                                          ),
                                          hintText: '0',
                                          hintStyle: TextStyle(
                                            fontFamily: 'Space Grotesk',
                                            fontSize: 32,
                                            fontWeight: FontWeight.w700,
                                            color: context.textMuted
                                                .withValues(alpha: 0.4),
                                          ),
                                          filled: true,
                                          fillColor: context.isDark
                                              ? const Color(0xFF0B1310)
                                              : AppColors.bg,
                                          border: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(18),
                                            borderSide: BorderSide(
                                              color: context.cardBorderColor,
                                            ),
                                          ),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(18),
                                            borderSide: BorderSide(
                                              color: context.cardBorderColor,
                                            ),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(18),
                                            borderSide: BorderSide(
                                              color: context.isDark
                                                  ? AppColors.accentLime
                                                  : AppColors.ink,
                                              width: 1.5,
                                            ),
                                          ),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                            horizontal: 16,
                                            vertical: 16,
                                          ),
                                        ),
                                        onChanged: (_) {
                                          if (_showQrStep) {
                                            setState(() => _showQrStep = false);
                                          }
                                        },
                                        validator: (String? val) {
                                          final double? amt = double.tryParse(
                                            (val ?? '').trim(),
                                          );
                                          if (amt == null || amt <= 0) {
                                            return 'Enter an amount greater than ₹0';
                                          }
                                          if (selectedCustomer != null &&
                                              selectedCustomer.targetAmount >
                                                  0 &&
                                              !_allowAdvance &&
                                              amt >
                                                  selectedCustomer
                                                      .availableCollectableBalance) {
                                            return 'More than remaining goal (${InrFormatter.format(selectedCustomer.availableCollectableBalance)}). Tick Advance below to allow.';
                                          }
                                          return null;
                                        },
                                      ),
                                      if (selectedCustomer != null)
                                        _AmountInsightBanner(
                                          customer: selectedCustomer,
                                          enteredText: _amountController.text,
                                          allowAdvance: _allowAdvance,
                                          onAdvanceChanged: (bool v) =>
                                              setState(() => _allowAdvance = v),
                                        ),
                                      const SizedBox(height: 14),
                                      Text(
                                        'Quick add',
                                        style: TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: context.textMuted,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: <Widget>[
                                          if (selectedCustomer
                                                      ?.dailyExpectedAmount !=
                                                  null &&
                                              selectedCustomer!
                                                      .dailyExpectedAmount! >
                                                  0)
                                            HumanePressable(
                                              onTap: () => _addQuickAmount(
                                                selectedCustomer
                                                    .dailyExpectedAmount!,
                                                overwrite: true,
                                              ),
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 12,
                                                  vertical: 8,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: AppColors.accentLime,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                    999,
                                                  ),
                                                ),
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: <Widget>[
                                                    const Icon(
                                                      Icons.star_rounded,
                                                      size: 14,
                                                      color: AppColors.ink,
                                                    ),
                                                    const SizedBox(width: 4),
                                                    Text(
                                                      'Usual ₹${selectedCustomer.dailyExpectedAmount!.toStringAsFixed(0)}',
                                                      style: const TextStyle(
                                                        fontFamily:
                                                            'Space Grotesk',
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        fontSize: 12,
                                                        color: AppColors.ink,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          _QuickAmountPill(
                                            label: '+₹100',
                                            onTap: () => _addQuickAmount(100),
                                          ),
                                          _QuickAmountPill(
                                            label: '+₹500',
                                            onTap: () => _addQuickAmount(500),
                                          ),
                                          _QuickAmountPill(
                                            label: '+₹1,000',
                                            onTap: () => _addQuickAmount(1000),
                                          ),
                                          _QuickAmountPill(
                                            label: '+₹2,000',
                                            onTap: () => _addQuickAmount(2000),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              const SizedBox(height: 24),

                              // STEP 3: How are they paying?
                              HumaneReveal(
                                index: idx++,
                                child: const _StepHeader(
                                  stepNumber: '3',
                                  title: 'How are they paying?',
                                  subtitle: 'Scan UPI QR or take cash in hand',
                                ),
                              ),
                              const SizedBox(height: 10),
                              HumaneReveal(
                                index: idx++,
                                child: Row(
                                  children: <Widget>[
                                    Expanded(
                                      child: _PaymentOptionCard(
                                        title: 'UPI / Bank QR',
                                        subtitle: 'GPay, PhonePe, Paytm',
                                        icon: Icons.qr_code_2_rounded,
                                        isSelected: _paymentMode == 'UPI',
                                        onTap: () =>
                                            _onPaymentModeChanged('UPI'),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: _PaymentOptionCard(
                                        title: 'Cash in hand',
                                        subtitle: 'Physical handover',
                                        icon: Icons.payments_outlined,
                                        isSelected: _paymentMode == 'CASH',
                                        onTap: () =>
                                            _onPaymentModeChanged('CASH'),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 16),

                              if (selectedCustomer != null &&
                                  selectedCustomer.collectedToday &&
                                  !_allowAdvance) ...<Widget>[
                                HumaneNote(
                                  emoji: '✅',
                                  title: 'Daily collection completed today',
                                  message:
                                      'Daily collection of ${InrFormatter.format(selectedCustomer.todayCollectedAmount)} has already been recorded for ${selectedCustomer.name} today.',
                                  tone: HumaneNoteTone.success,
                                ),
                                const SizedBox(height: 16),
                              ],

                              // STEP 4: Mode-Specific Flow
                              if (_paymentMode == 'UPI') ...<Widget>[
                                if (!_showQrStep)
                                  HumaneSoftButton(
                                    label: _loadingQr
                                        ? 'Getting bank QR...'
                                        : 'Show UPI QR to scan',
                                    icon: Icons.qr_code_scanner_rounded,
                                    primary: true,
                                    height: 52,
                                    loading: _loadingQr,
                                    onTap: (selectedCustomer == null ||
                                            (selectedCustomer.collectedToday &&
                                                !_allowAdvance))
                                        ? null
                                        : () {
                                            final double? amt = double.tryParse(
                                              _amountController.text.trim(),
                                            );
                                            if (amt == null || amt <= 0) {
                                              _showError(
                                                'Please enter an amount greater than ₹0.',
                                              );
                                              return;
                                            }
                                            if (selectedCustomer.targetAmount >
                                                    0 &&
                                                !_allowAdvance &&
                                                amt >
                                                    selectedCustomer
                                                        .availableCollectableBalance) {
                                              _showError(
                                                'Amount exceeds remaining goal (${InrFormatter.format(selectedCustomer.availableCollectableBalance)}). Tick Advance above to allow.',
                                              );
                                              return;
                                            }
                                            _loadBankQr(
                                              amt,
                                              selectedCustomer,
                                            );
                                          },
                                  ),
                                if (_showQrStep &&
                                    _bankQr != null &&
                                    selectedCustomer != null &&
                                    !(selectedCustomer.collectedToday && !_allowAdvance))
                                  _BankQrDisplayCard(
                                    qr: _bankQr!,
                                    amount: double.tryParse(
                                          _amountController.text.trim(),
                                        ) ??
                                        0.0,
                                    usePrefilledQr: _usePrefilledQr,
                                    onToggleMode: (bool prefilled) {
                                      setState(
                                        () => _usePrefilledQr = prefilled,
                                      );
                                    },
                                  ),
                                const SizedBox(height: 14),
                                UpiPaymentProofSection(
                                  utrController: _utrController,
                                  auditState: _ocrAudit,
                                  onChanged: () => setState(() {
                                    _submitError = null;
                                  }),
                                  onPickGallery: () =>
                                      _pickScreenshot(ImageSource.gallery),
                                  onScanPayment: (selectedCustomer != null &&
                                          selectedCustomer.collectedToday &&
                                          !_allowAdvance)
                                      ? null
                                      : widget.onScanPayment,
                                ),
                              ] else ...<Widget>[
                                const HumaneNote(
                                  emoji: '🤝',
                                  title: 'Friendly reminder for cash',
                                  message:
                                      'Hand the customer a signed slip or voucher so both of you have peace of mind.',
                                  tone: HumaneNoteTone.warning,
                                ),
                                const SizedBox(height: 14),
                                _ImageUploadBox(
                                  title: 'Cash slip photo (optional)',
                                  subtitle:
                                      'Snap a quick photo of the slip or voucher',
                                  image: _ocrAudit.screenshot,
                                  onPickCamera: () =>
                                      _pickScreenshot(ImageSource.camera),
                                  onPickGallery: () =>
                                      _pickScreenshot(ImageSource.gallery),
                                  onRemove: () => setState(
                                    () => _ocrAudit.removeScreenshot(),
                                  ),
                                ),
                              ],

                              const SizedBox(height: 16),

                              // Optional Notes & Receipt Email Card
                              PigmiSurfaceCard(
                                radius: 22,
                                padding: const EdgeInsets.all(18),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      'Receipt & notes',
                                      style: TextStyle(
                                        fontFamily: 'Space Grotesk',
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w700,
                                        color: context.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    TextFormField(
                                      controller: _emailController,
                                      keyboardType: TextInputType.emailAddress,
                                      decoration: const InputDecoration(
                                        labelText:
                                            'Customer email for invoice (optional)',
                                        hintText: 'customer@example.com',
                                        prefixIcon: Icon(
                                          Icons.email_outlined,
                                          size: 20,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    TextFormField(
                                      controller: _remarksController,
                                      maxLines: 2,
                                      decoration: const InputDecoration(
                                        labelText: 'Short note (optional)',
                                        hintText: 'e.g. Collected at their shop',
                                        prefixIcon: Icon(
                                          Icons.notes_rounded,
                                          size: 20,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 26),

                              // Primary Submit CTA
                              HumaneSoftButton(
                                label: isSubmitting
                                    ? 'Recording collection...'
                                    : (selectedCustomer != null &&
                                            selectedCustomer.collectedToday &&
                                            !_allowAdvance)
                                        ? 'Already collected today'
                                        : selectedCustomer != null
                                            ? 'Record ${_paymentMode == 'CASH' ? 'cash' : 'UPI'} from ${selectedCustomer.name}'
                                            : 'Record ${_paymentMode == 'CASH' ? 'cash' : 'UPI'} collection',
                                icon: (selectedCustomer != null &&
                                        selectedCustomer.collectedToday &&
                                        !_allowAdvance)
                                    ? Icons.check_circle_rounded
                                    : (_paymentMode == 'CASH'
                                        ? Icons.payments_rounded
                                        : Icons.check_circle_outline_rounded),
                                accent: !(selectedCustomer != null &&
                                    selectedCustomer.collectedToday &&
                                    !_allowAdvance),
                                height: 56,
                                loading: isSubmitting,
                                onTap: (selectedCustomer == null ||
                                        (selectedCustomer.collectedToday &&
                                            !_allowAdvance))
                                    ? null
                                    : () => _submit(selectedCustomer),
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
          ),
        ],
      ),
    );
  }
}

class _StepHeader extends StatelessWidget {
  const _StepHeader({
    required this.stepNumber,
    required this.title,
    required this.subtitle,
  });

  final String stepNumber;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(11),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[AppColors.accentLime, AppColors.emerald],
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            stepNumber,
            style: const TextStyle(
              fontFamily: 'Space Grotesk',
              color: AppColors.ink,
              fontWeight: FontWeight.w700,
              fontSize: 13.5,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: TextStyle(
                  fontFamily: 'Space Grotesk',
                  fontSize: 16.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                  color: context.textPrimary,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  color: context.textMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AmountInsightBanner extends StatelessWidget {
  const _AmountInsightBanner({
    required this.customer,
    required this.enteredText,
    required this.allowAdvance,
    required this.onAdvanceChanged,
  });

  final PigmiCustomerModel customer;
  final String enteredText;
  final bool allowAdvance;
  final ValueChanged<bool> onAdvanceChanged;

  @override
  Widget build(BuildContext context) {
    final double entered = double.tryParse(enteredText.trim()) ?? 0.0;
    final double? expected = customer.dailyExpectedAmount;
    String? tag;
    Color tagColor = AppColors.success;

    if (entered > 0 && expected != null && expected > 0) {
      if (entered < expected) {
        tag = 'Less than usual (${InrFormatter.format(expected)})';
        tagColor = AppColors.warning;
      } else if (entered > expected) {
        tag =
            'Extra +${InrFormatter.format(entered - expected)} above usual daily';
        tagColor = AppColors.info;
      } else {
        tag = 'Matches their usual daily saving';
        tagColor = AppColors.success;
      }
    }

    final bool needsAdvanceToggle = customer.targetAmount > 0 &&
        entered > customer.availableCollectableBalance;

    if (tag == null && !needsAdvanceToggle) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (tag != null) ...<Widget>[
          const SizedBox(height: 10),
          PigmiStatusPill(label: tag, color: tagColor),
        ],
        if (needsAdvanceToggle) ...<Widget>[
          const SizedBox(height: 8),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            activeColor: AppColors.ink,
            checkColor: AppColors.accentLime,
            value: allowAdvance,
            onChanged: (bool? v) => onAdvanceChanged(v ?? false),
            title: Text(
              'Count this as an advance saving beyond their goal',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: context.textPrimary,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _QuickAmountPill extends StatelessWidget {
  const _QuickAmountPill({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return HumanePressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
        decoration: BoxDecoration(
          color: context.isDark ? const Color(0xFF0B1310) : AppColors.bg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: context.cardBorderColor),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Space Grotesk',
            fontWeight: FontWeight.w700,
            fontSize: 12.5,
            color: context.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _CustomerSummaryCard extends StatelessWidget {
  const _CustomerSummaryCard({required this.customer});

  final PigmiCustomerModel customer;

  @override
  Widget build(BuildContext context) {
    return PigmiSurfaceCard(
      radius: 22,
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              HumaneAvatar(
                name: customer.name,
                size: 44,
                statusColor: customer.collectedToday
                    ? AppColors.success
                    : customer.missedToday
                        ? AppColors.warning
                        : null,
                statusIcon:
                    customer.collectedToday ? Icons.check_rounded : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      customer.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Space Grotesk',
                        fontWeight: FontWeight.w700,
                        fontSize: 15.5,
                        color: context.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${customer.pigmiAccountNumber} · ${customer.mobile}',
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
              PigmiStatusPill(
                label: customer.collectedToday
                    ? 'Paid today'
                    : customer.missedToday
                        ? 'Waiting'
                        : customer.status,
                color: customer.collectedToday
                    ? AppColors.success
                    : customer.missedToday
                        ? AppColors.warning
                        : AppColors.success,
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Divider(
              height: 1,
              color: context.cardBorderColor.withValues(alpha: 0.7),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              _StatCol(
                label: customer.targetAmount > 0
                    ? 'Still to save'
                    : 'Saved so far',
                value: InrFormatter.format(
                  customer.targetAmount > 0
                      ? customer.outstandingBalance
                      : customer.totalVerifiedDeposits,
                ),
                valueColor: context.textPrimary,
              ),
              if (customer.pendingAmount > 0)
                _StatCol(
                  label: 'Being checked',
                  value: InrFormatter.format(customer.pendingAmount),
                  valueColor: AppColors.warning,
                ),
              _StatCol(
                label: customer.targetAmount > 0
                    ? 'Can collect'
                    : 'Saves daily',
                value: customer.targetAmount > 0
                    ? InrFormatter.format(customer.availableCollectableBalance)
                    : (customer.dailyExpectedAmount != null
                        ? InrFormatter.format(customer.dailyExpectedAmount!)
                        : 'Flexible'),
                valueColor: AppColors.success,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatCol extends StatelessWidget {
  const _StatCol({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 11,
            color: context.textMuted,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Space Grotesk',
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: valueColor,
            fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _PaymentOptionCard extends StatelessWidget {
  const _PaymentOptionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color cardBg = isSelected
        ? (context.isDark ? AppColors.accentLime : AppColors.ink)
        : context.cardBg;
    final Color primaryFg = isSelected
        ? (context.isDark ? AppColors.ink : Colors.white)
        : context.textPrimary;
    final Color secondaryFg = isSelected
        ? (context.isDark
            ? AppColors.ink.withValues(alpha: 0.72)
            : Colors.white.withValues(alpha: 0.72))
        : context.textMuted;
    final Color iconBoxBg = isSelected
        ? (context.isDark ? AppColors.ink : AppColors.accentLime)
        : (context.isDark ? const Color(0xFF0B1310) : AppColors.bg);
    final Color iconFg = isSelected
        ? (context.isDark ? AppColors.accentLime : AppColors.ink)
        : context.textPrimary;

    return HumanePressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isSelected ? cardBg : context.cardBorderColor,
            width: 1,
          ),
          boxShadow: isSelected
              ? <BoxShadow>[
                  BoxShadow(
                    color: cardBg.withValues(alpha: 0.25),
                    blurRadius: 16,
                    spreadRadius: -6,
                    offset: const Offset(0, 8),
                  ),
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                HumaneIconBadge(
                  icon: icon,
                  bg: iconBoxBg,
                  fg: iconFg,
                  size: 38,
                ),
                Icon(
                  isSelected
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: isSelected
                      ? (context.isDark ? AppColors.ink : AppColors.accentLime)
                      : context.textMuted,
                  size: 20,
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              title,
              style: TextStyle(
                fontFamily: 'Space Grotesk',
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: primaryFg,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 11.5,
                color: secondaryFg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BankQrDisplayCard extends StatelessWidget {
  const _BankQrDisplayCard({
    required this.qr,
    required this.amount,
    required this.usePrefilledQr,
    required this.onToggleMode,
  });

  final PigmiBankQrModel qr;
  final double amount;
  final bool usePrefilledQr;
  final ValueChanged<bool> onToggleMode;

  @override
  Widget build(BuildContext context) {
    final bool hasStatic = qr.qrImageUrl != null && qr.qrImageUrl!.isNotEmpty;
    final bool hasMatrix = qr.qrMatrix != null && qr.qrMatrix!.isNotEmpty;

    return PigmiSurfaceCard(
      radius: 24,
      padding: const EdgeInsets.all(20),
      child: Column(
        children: <Widget>[
          Text(
            qr.bankName.isNotEmpty ? qr.bankName : 'Bank UPI QR',
            style: TextStyle(
              fontFamily: 'Space Grotesk',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: context.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            amount > 0 ? InrFormatter.format(amount) : 'Any UPI Amount',
            style: TextStyle(
              fontFamily: 'Space Grotesk',
              fontSize: amount > 0 ? 28 : 18,
              fontWeight: FontWeight.w700,
              color: amount > 0 ? AppColors.success : context.textSecondary,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
          if (hasStatic && hasMatrix) ...<Widget>[
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                HumaneFilterChip(
                  label: 'Static QR',
                  selected: !usePrefilledQr,
                  onTap: () => onToggleMode(false),
                ),
                HumaneFilterChip(
                  label: 'Amount prefilled',
                  selected: usePrefilledQr,
                  onTap: () => onToggleMode(true),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          if (!usePrefilledQr && hasStatic)
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: context.cardBorderColor),
              ),
              child: Image.network(
                qr.qrImageUrl!,
                height: 210,
                width: 210,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => hasMatrix
                    ? QrMatrixView(matrix: qr.qrMatrix!)
                    : const Icon(Icons.qr_code_2_rounded, size: 120),
              ),
            )
          else if (hasMatrix)
            QrMatrixView(matrix: qr.qrMatrix!)
          else
            const Icon(Icons.qr_code_2_rounded, size: 120),
          const SizedBox(height: 12),
          Text(
            amount <= 0
                ? 'Ask them to scan and enter the payment amount.'
                : usePrefilledQr
                    ? 'Ask them to scan — ${InrFormatter.format(amount)} fills in automatically.'
                    : 'Ask them to scan and enter ${InrFormatter.format(amount)}.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              color: context.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _ImageUploadBox extends StatelessWidget {
  const _ImageUploadBox({
    required this.title,
    required this.subtitle,
    required this.image,
    required this.onPickCamera,
    required this.onPickGallery,
    required this.onRemove,
  });

  final String title;
  final String subtitle;
  final XFile? image;
  final VoidCallback onPickCamera;
  final VoidCallback onPickGallery;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return PigmiSurfaceCard(
      radius: 22,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: TextStyle(
              fontFamily: 'Space Grotesk',
              fontWeight: FontWeight.w700,
              fontSize: 15,
              color: context.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              color: context.textMuted,
            ),
          ),
          const SizedBox(height: 12),
          if (image != null) ...<Widget>[
            Stack(
              children: <Widget>[
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.file(
                    File(image!.path),
                    height: 170,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const SizedBox(
                      height: 100,
                      child: Center(
                        child: Icon(Icons.broken_image_outlined),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: onRemove,
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.ink.withValues(alpha: 0.78),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
          Row(
            children: <Widget>[
              Expanded(
                child: HumaneSoftButton(
                  label: 'Camera',
                  icon: Icons.camera_alt_outlined,
                  height: 44,
                  onTap: onPickCamera,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: HumaneSoftButton(
                  label: 'Gallery',
                  icon: Icons.photo_library_outlined,
                  height: 44,
                  onTap: onPickGallery,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
