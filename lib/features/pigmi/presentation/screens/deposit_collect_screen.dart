import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:multicred_agent/core/errors/app_exception.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/utils/image_upload_helper.dart';
import 'package:multicred_agent/core/utils/inr_formatter.dart';
import 'package:multicred_agent/features/pigmi/data/models/pigmi_models.dart';
import 'package:multicred_agent/features/pigmi/presentation/screens/upi_camera_capture_screen.dart';
import 'package:multicred_agent/features/pigmi/presentation/widgets/bank_qr_card.dart';
import 'package:multicred_agent/features/pigmi/presentation/widgets/upi_payment_proof_section.dart';
import 'package:multicred_agent/features/pigmi/providers/pigmi_provider.dart';

class DepositCollectScreen extends ConsumerStatefulWidget {
  const DepositCollectScreen({
    super.key,
    required this.depositId,
    this.initialAccount,
    this.onScanPayment,
  });

  final int depositId;
  final DepositAccountSummaryModel? initialAccount;
  final Future<UpiPaymentCaptureOutput?> Function()? onScanPayment;

  @override
  ConsumerState<DepositCollectScreen> createState() =>
      _DepositCollectScreenState();
}

class _DepositCollectScreenState extends ConsumerState<DepositCollectScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _amountCtrl = TextEditingController();
  final TextEditingController _utrCtrl = TextEditingController();
  final TextEditingController _remarksCtrl = TextEditingController();

  String _paymentMethod = 'UPI_QR';
  String _collectionMode = 'CURRENT';
  final int _installmentCount = 1;
  final UpiOcrAuditState _ocrAudit = UpiOcrAuditState();
  bool _submitting = false;
  bool _usePrefilledQr = true;
  int _qrRequestId = 0;
  Timer? _qrDebounce;
  PigmiBankQrModel? _qrModel;
  late String _idempotencyKey;

  void _resetAttemptTokens() {
    _idempotencyKey =
        'flutter-dep-${widget.depositId}-${DateTime.now().microsecondsSinceEpoch}';
  }

  @override
  void initState() {
    super.initState();
    _resetAttemptTokens();
    if (widget.initialAccount != null) {
      final double suggested = widget.initialAccount!.outstandingBalance <= 0
          ? 0.0
          : (widget.initialAccount!.nextDueAmount > 0
              ? widget.initialAccount!.nextDueAmount
              : widget.initialAccount!.installmentAmount);
      _amountCtrl.text = suggested > 0 ? suggested.toStringAsFixed(2) : '';
      if (widget.initialAccount!.overdueAmount > 0) {
        _collectionMode = 'OVERDUE';
      } else if (widget.initialAccount!.isOneTime) {
        _collectionMode = 'ONE_TIME';
      }
    }
    _loadQr();
  }

  void _scheduleQrLoad() {
    _qrDebounce?.cancel();
    _qrDebounce = Timer(const Duration(milliseconds: 250), _loadQr);
  }

  Future<void> _loadQr() async {
    final int requestId = ++_qrRequestId;
    try {
      final double? amt = double.tryParse(_amountCtrl.text.trim());
      final PigmiBankQrModel qr = await ref
          .read(pigmiRepositoryProvider)
          .fetchBankQr(
            amount: (amt != null && amt > 0) ? amt : null,
            note: widget.initialAccount != null
                ? 'Deposit ${widget.initialAccount!.depositNumber}'
                : null,
          );
      if (mounted && requestId == _qrRequestId) {
        setState(() {
          _qrModel = qr;
          _usePrefilledQr =
              (qr.qrMatrix != null && qr.qrMatrix!.isNotEmpty);
        });
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _qrDebounce?.cancel();
    _amountCtrl.dispose();
    _utrCtrl.dispose();
    _remarksCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickScreenshot() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? picked = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (picked == null) return;
      await ImageUploadHelper.validate(picked);
      if (mounted) {
        setState(() => _ocrAudit.attachManualImage(picked));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final DepositAccountSummaryModel? acct = widget.initialAccount;
    if (acct != null &&
        (!acct.allowsCollection ||
            (!acct.isOneTime &&
                acct.nextDueAmount <= 0 &&
                acct.overdueAmount <= 0))) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Payment for this month is already completed. Nothing more is due until next month.',
          ),
        ),
      );
      return;
    }

    if (_paymentMethod != 'CASH') {
      final String cleanUtr = _utrCtrl.text.trim();
      if (cleanUtr.isNotEmpty && !RegExp(r'^\d{12}$').hasMatch(cleanUtr)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('UTR must be exactly 12 digits (0-9) or leave blank'),
          ),
        );
        return;
      }
      if (_ocrAudit.isFutureTimestamp) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Transaction date and time cannot be in the future (IST).',
            ),
          ),
        );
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
            depositId: widget.depositId,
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

      _resetAttemptTokens();
      _ocrAudit.reset();

      ref.invalidate(pigmiDashboardProvider);
      ref.invalidate(pigmiAuthorizedDepositsProvider);
      ref.invalidate(depositCollectionHistoryProvider);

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
      final String message = e is AppException
          ? (e.fieldErrors.values.isNotEmpty
              ? e.fieldErrors.values.join('\n')
              : e.userFriendlyMessage)
          : e.toString();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(message),
          backgroundColor: AppColors.danger,
        ),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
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
      appBar: AppBar(title: const Text('Collect Deposit Payment')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            if (widget.initialAccount != null)
              Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        widget.initialAccount!.customerName,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${widget.initialAccount!.schemeName} • ${widget.initialAccount!.depositNumber}',
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Installment: ${InrFormatter.format(widget.initialAccount!.installmentAmount)}   |   Outstanding: ${InrFormatter.format(widget.initialAccount!.outstandingBalance)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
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
                    value: 'MULTIPLE', child: Text('Multiple Installments')),
                DropdownMenuItem(
                    value: 'ONE_TIME', child: Text('One-Time Deposit')),
              ],
              onChanged: (String? val) {
                if (val != null) setState(() => _collectionMode = val);
              },
            ),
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
              onChanged: (_) => _scheduleQrLoad(),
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
              },
            ),
            if (widget.initialAccount != null &&
                (!widget.initialAccount!.allowsCollection ||
                    (!widget.initialAccount!.isOneTime &&
                        widget.initialAccount!.nextDueAmount <= 0 &&
                        widget.initialAccount!.overdueAmount <= 0))) ...<Widget>[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: AppColors.success.withValues(alpha: 0.3)),
                ),
                child: const Row(
                  children: <Widget>[
                    Icon(Icons.check_circle_rounded, color: AppColors.success),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Payment for this month is already completed. Next payment is due next month.',
                        style: TextStyle(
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
                (widget.initialAccount == null ||
                    (widget.initialAccount!.allowsCollection &&
                        (widget.initialAccount!.isOneTime ||
                            widget.initialAccount!.nextDueAmount > 0 ||
                            widget.initialAccount!.overdueAmount > 0)))) ...<Widget>[
              const SizedBox(height: 16),
              if (_qrModel != null)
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
                onChanged: () => setState(() {}),
                onPickGallery: _pickScreenshot,
                onScanPayment: (widget.initialAccount == null ||
                        (widget.initialAccount!.allowsCollection &&
                            (widget.initialAccount!.isOneTime ||
                                widget.initialAccount!.nextDueAmount > 0 ||
                                widget.initialAccount!.overdueAmount > 0)))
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
            const SizedBox(height: 20),
            FilledButton(
              onPressed: (_submitting ||
                      (widget.initialAccount != null &&
                          (!widget.initialAccount!.allowsCollection ||
                              (!widget.initialAccount!.isOneTime &&
                                  widget.initialAccount!.nextDueAmount <= 0 &&
                                  widget.initialAccount!.overdueAmount <= 0))))
                  ? null
                  : _submit,
              child: _submitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text((widget.initialAccount != null &&
                          (!widget.initialAccount!.allowsCollection ||
                              (!widget.initialAccount!.isOneTime &&
                                  widget.initialAccount!.nextDueAmount <= 0 &&
                                  widget.initialAccount!.overdueAmount <= 0)))
                      ? 'Paid For This Month'
                      : 'Submit Collection'),
            ),
          ],
        ),
      ),
    );
  }
}
