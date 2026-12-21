import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:multicred_agent/core/errors/app_exception.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/theme_context.dart';
import 'package:multicred_agent/core/utils/inr_formatter.dart';
import 'package:multicred_agent/core/utils/nav_extensions.dart';
import 'package:multicred_agent/core/utils/responsive_layout.dart';
import 'package:multicred_agent/features/shares/data/models/share_models.dart';
import 'package:multicred_agent/features/shares/providers/shares_provider.dart';

class SharePurchaseScreen extends ConsumerStatefulWidget {
  const SharePurchaseScreen({super.key});

  @override
  ConsumerState<SharePurchaseScreen> createState() =>
      _SharePurchaseScreenState();
}

class _SharePurchaseScreenState extends ConsumerState<SharePurchaseScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _sharesController =
      TextEditingController(text: '5');
  final TextEditingController _referenceController = TextEditingController();
  final TextEditingController _remarksController = TextEditingController();

  ShareHolderType _holderType = ShareHolderType.agent;
  int? _selectedCustomerId;
  String _paymentMode = 'CASH';
  DateTime _paymentDate = DateTime.now();
  late final String _idempotencyKey;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    _idempotencyKey =
        'flutter-sh-${DateTime.now().microsecondsSinceEpoch}';
  }

  @override
  void dispose() {
    _sharesController.dispose();
    _referenceController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  int _resolveMinimumShares(
    ShareSummaryModel? summary,
    List<ShareCustomerOption> customers,
  ) {
    if (_holderType == ShareHolderType.agent) {
      return summary?.shareConfig.minNextAgentShares ?? 5;
    }
    if (_selectedCustomerId != null) {
      for (final ShareCustomerOption c in customers) {
        if (c.id == _selectedCustomerId) {
          return c.minNextShares;
        }
      }
    }
    return summary?.shareConfig.minCustomerInitialShares ?? 1;
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _paymentDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null) {
      setState(() => _paymentDate = picked);
    }
  }

  Future<void> _submit() async {
    setState(() => _submitError = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (_holderType == ShareHolderType.customer &&
        _selectedCustomerId == null) {
      setState(() => _submitError = 'Please select a customer.');
      return;
    }

    final int sharesCount = int.tryParse(_sharesController.text.trim()) ?? 0;

    try {
      final ShareTransactionModel tx = await ref
          .read(sharePurchaseNotifierProvider.notifier)
          .submit(
            SharePurchaseInput(
              holderType: _holderType,
              customerId: _selectedCustomerId,
              sharesCount: sharesCount,
              paymentMode: _paymentMode,
              paymentReference: _referenceController.text.trim(),
              paymentDate: _paymentDate,
              remarks: _remarksController.text.trim(),
              idempotencyKey: _idempotencyKey,
            ),
          );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Share purchase ${tx.transactionNumber} recorded (${tx.sharesCount} shares).',
          ),
        ),
      );
      context.pushReplacement(RouteNames.shareTransaction(tx.id));
    } catch (e) {
      if (!mounted) return;
      final String message =
          e is AppException ? e.userFriendlyMessage : e.toString();
      setState(() => _submitError = message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<ShareSummaryModel> summaryAsync =
        ref.watch(shareSummaryProvider);
    final AsyncValue<List<ShareCustomerOption>> customersAsync =
        ref.watch(shareCustomersProvider);
    final AsyncValue<ShareTransactionModel?> mutationState =
        ref.watch(sharePurchaseNotifierProvider);

    final ShareSummaryModel? summary = summaryAsync.valueOrNull;
    final List<ShareCustomerOption> customers =
        customersAsync.valueOrNull ?? const <ShareCustomerOption>[];
    final int minShares = _resolveMinimumShares(summary, customers);
    final ShareCustomerOption? selectedCustomer =
        (_holderType == ShareHolderType.customer && _selectedCustomerId != null)
            ? customers
                .where((ShareCustomerOption c) => c.id == _selectedCustomerId)
                .firstOrNull
            : null;
    final bool hasPendingInitial = _holderType == ShareHolderType.agent
        ? (summary?.shareConfig.hasPendingInitialPurchase == true)
        : (selectedCustomer?.hasPendingInitialPurchase == true);
    final double sharePrice = summary?.shareConfig.shareValue ?? 100.0;
    final int enteredShares =
        int.tryParse(_sharesController.text.trim()) ?? 0;
    final double totalAmount =
        enteredShares > 0 ? enteredShares * sharePrice : 0.0;
    final List<String> paymentModes = summary?.shareConfig.paymentModes ??
        const <String>[
          'CASH',
          'BANK_TRANSFER',
          'CHEQUE',
          'ONLINE_UPI',
          'DEMAND_DRAFT',
        ];

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: context.textPrimary),
          onPressed: () => context.safePop(RouteNames.shares),
        ),
        title: Text(
          'Purchase Shares',
          style: TextStyle(
            fontFamily: 'Space Grotesk',
            fontWeight: FontWeight.w700,
            color: context.textPrimary,
          ),
        ),
      ),
      body: ResponsiveLayout.constrainWidth(
        context,
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            children: <Widget>[
              // Live Amount Preview Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.ink,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Text(
                          'CALCULATED AMOUNT',
                          style: TextStyle(
                            fontFamily: 'Space Grotesk',
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.border,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          InrFormatter.format(totalAmount),
                          style: const TextStyle(
                            fontFamily: 'Space Grotesk',
                            fontSize: 30,
                            fontWeight: FontWeight.w700,
                            color: AppColors.accentLime,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        Text(
                          '$enteredShares ${enteredShares == 1 ? 'share' : 'shares'}',
                          style: const TextStyle(
                            fontFamily: 'Space Grotesk',
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          '@ ${InrFormatter.formatWhole(sharePrice)} / share',
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            color: AppColors.border,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              if (hasPendingInitial) ...<Widget>[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.warning.withValues(alpha: 0.45),
                    ),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Icon(Icons.hourglass_top_rounded,
                          color: AppColors.warning, size: 20),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'An initial share purchase is already pending verification or approval for this shareholder. Await Super Admin approval before buying additional shares.',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.warning,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              if (_submitError != null) ...<Widget>[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.danger.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.danger.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Text(
                    _submitError!,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.danger,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Holder Type Toggle
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: context.cardBg,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: context.cardBorderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Shareholder Details',
                      style: TextStyle(
                        fontFamily: 'Space Grotesk',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: context.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SegmentedButton<ShareHolderType>(
                      segments: const <ButtonSegment<ShareHolderType>>[
                        ButtonSegment<ShareHolderType>(
                          value: ShareHolderType.agent,
                          label: Text('Myself (Agent)'),
                          icon: Icon(Icons.badge_outlined, size: 18),
                        ),
                        ButtonSegment<ShareHolderType>(
                          value: ShareHolderType.customer,
                          label: Text('Customer'),
                          icon: Icon(Icons.person_outline_rounded, size: 18),
                        ),
                      ],
                      selected: <ShareHolderType>{_holderType},
                      onSelectionChanged: (Set<ShareHolderType> val) {
                        setState(() {
                          final int prevMin =
                              _resolveMinimumShares(summary, customers);
                          _holderType = val.first;
                          final int newMin =
                              _resolveMinimumShares(summary, customers);
                          final int curr =
                              int.tryParse(_sharesController.text.trim()) ?? 0;
                          if (curr < newMin || curr == prevMin) {
                            _sharesController.text = '$newMin';
                          }
                        });
                      },
                    ),
                    if (_holderType == ShareHolderType.customer) ...<Widget>[
                      const SizedBox(height: 14),
                      DropdownButtonFormField<int>(
                        initialValue: _selectedCustomerId,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: 'Select Active Customer',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        items: customers
                            .map(
                              (ShareCustomerOption c) => DropdownMenuItem<int>(
                                value: c.id,
                                child: Text(
                                  c.hasPendingInitialPurchase
                                      ? '${c.name} (${c.customerNumber}) — Initial pending'
                                      : '${c.name} (${c.customerNumber}) — ${c.totalShares} sh',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (int? val) {
                          setState(() {
                            _selectedCustomerId = val;
                            final int newMin =
                                _resolveMinimumShares(summary, customers);
                            _sharesController.text = '$newMin';
                          });
                        },
                        validator: (int? val) {
                          if (_holderType == ShareHolderType.customer &&
                              val == null) {
                            return 'Please select a customer.';
                          }
                          return null;
                        },
                      ),
                    ],
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _sharesController,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: 'Number of Shares',
                        helperText:
                            'Minimum required: $minShares ${minShares == 1 ? 'share' : 'shares'} (${InrFormatter.format(minShares * sharePrice)})',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      validator: (String? val) {
                        final int? n = int.tryParse((val ?? '').trim());
                        if (n == null || n < 1) {
                          return 'Enter a valid number of shares.';
                        }
                        if (n < minShares) {
                          return 'Minimum required is $minShares shares.';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Payment Details
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: context.cardBg,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: context.cardBorderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Payment Details',
                      style: TextStyle(
                        fontFamily: 'Space Grotesk',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: context.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Select Payment Option:',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: context.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        ChoiceChip(
                          avatar: const Icon(Icons.qr_code_2_rounded, size: 16),
                          label: const Text('UPI'),
                          selected: _paymentMode == 'ONLINE_UPI',
                          selectedColor: AppColors.softLimeTint,
                          onSelected: (bool sel) {
                            if (sel) setState(() => _paymentMode = 'ONLINE_UPI');
                          },
                        ),
                        ChoiceChip(
                          avatar: const Icon(Icons.payments_rounded, size: 16),
                          label: const Text('Cash'),
                          selected: _paymentMode == 'CASH',
                          selectedColor: AppColors.softLimeTint,
                          onSelected: (bool sel) {
                            if (sel) setState(() => _paymentMode = 'CASH');
                          },
                        ),
                        ChoiceChip(
                          avatar: const Icon(Icons.account_balance_rounded, size: 16),
                          label: const Text('Bank Transfer'),
                          selected: _paymentMode == 'BANK_TRANSFER',
                          selectedColor: AppColors.softLimeTint,
                          onSelected: (bool sel) {
                            if (sel) setState(() => _paymentMode = 'BANK_TRANSFER');
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _paymentMode,
                      decoration: InputDecoration(
                        labelText: 'Payment Mode',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      items: paymentModes
                          .map(
                            (String m) => DropdownMenuItem<String>(
                              value: m,
                              child: Text(ShareConfigModel.paymentModeLabel(m)),
                            ),
                          )
                          .toList(),
                      onChanged: (String? val) {
                        if (val != null) {
                          setState(() => _paymentMode = val);
                        }
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _referenceController,
                      decoration: InputDecoration(
                        labelText: _paymentMode == 'CASH'
                            ? 'Payment Reference (Optional)'
                            : 'Cheque / Reference Number *',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      validator: (String? val) {
                        if (_paymentMode != 'CASH' &&
                            (val == null || val.trim().length < 3)) {
                          return 'Payment reference is required for non-cash payments.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    InkWell(
                      onTap: _pickDate,
                      borderRadius: BorderRadius.circular(14),
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: 'Payment Date',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          suffixIcon: const Icon(Icons.calendar_today_rounded),
                        ),
                        child: Text(
                          DateFormat('dd MMM yyyy').format(_paymentDate),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _remarksController,
                      maxLines: 2,
                      decoration: InputDecoration(
                        labelText: 'Remarks (Optional)',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: (mutationState.isLoading || hasPendingInitial)
                      ? null
                      : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accentLime,
                    foregroundColor: AppColors.ink,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: mutationState.isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.5),
                        )
                      : const Text(
                          'Submit Share Purchase',
                          style: TextStyle(
                            fontFamily: 'Space Grotesk',
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
