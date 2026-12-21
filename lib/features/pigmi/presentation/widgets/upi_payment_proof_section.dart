import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/theme_context.dart';
import 'package:multicred_agent/features/pigmi/data/services/upi_ocr_parser.dart';
import 'package:multicred_agent/features/pigmi/presentation/screens/upi_camera_capture_screen.dart';

/// Tracks captured UPI evidence, extracted OCR baselines, and manual edits
/// across any UPI collection form without duplicating state logic.
class UpiOcrAuditState {
  bool ocrCaptureUsed = false;
  String? ocrRawUtr;
  String? ocrRawDate;
  String? ocrRawTime;
  List<String> ocrWarnings = <String>[];
  DateTime? transactionDate;
  TimeOfDay? transactionTime;
  XFile? screenshot;

  void reset({TextEditingController? utrController}) {
    utrController?.clear();
    ocrCaptureUsed = false;
    ocrRawUtr = null;
    ocrRawDate = null;
    ocrRawTime = null;
    ocrWarnings = <String>[];
    transactionDate = null;
    transactionTime = null;
    screenshot = null;
  }

  void applyCapture(
    UpiPaymentCaptureOutput output,
    TextEditingController utrController,
  ) {
    screenshot = output.imageFile;
    utrController.text = output.utrNumber.trim();
    transactionDate = output.transactionDate;
    transactionTime = output.transactionTime;
    ocrCaptureUsed = output.ocrCaptureUsed;
    ocrRawUtr = output.ocrRawUtr;
    ocrRawDate = output.ocrRawDate;
    ocrRawTime = output.ocrRawTime;
    ocrWarnings = List<String>.from(output.ocrWarnings);
  }

  void attachManualImage(XFile image) {
    screenshot = image;
    ocrCaptureUsed = false;
    ocrRawUtr = null;
    ocrRawDate = null;
    ocrRawTime = null;
    ocrWarnings = <String>[];
  }

  void removeScreenshot() {
    screenshot = null;
    ocrCaptureUsed = false;
    ocrRawUtr = null;
    ocrRawDate = null;
    ocrRawTime = null;
    ocrWarnings = <String>[];
  }

  String? get apiTransactionDate => transactionDate != null
      ? UpiOcrParseResult.formatApiDate(transactionDate!)
      : null;

  String? get apiTransactionTime => transactionTime != null
      ? UpiOcrParseResult.formatApiTime(transactionTime!)
      : null;

  bool get isFutureTimestamp =>
      transactionDate != null &&
      UpiOcrParseResult.isFutureInIst(transactionDate!, transactionTime);

  /// Fields whose final values differ from the offline OCR baseline.
  List<String> computeCorrectionFields(String currentUtr) {
    if (!ocrCaptureUsed) {
      return const <String>[];
    }
    final List<String> fields = <String>[];
    final String finalUtr = currentUtr.trim();
    if (finalUtr.isNotEmpty && finalUtr != (ocrRawUtr ?? '').trim()) {
      fields.add('utr_number');
    }
    final String? finalDate = apiTransactionDate;
    if (finalDate != null && finalDate != (ocrRawDate ?? '').trim()) {
      fields.add('transaction_date');
    }
    final String? finalTime = apiTransactionTime;
    final String rawTimeHm = _hhmm(ocrRawTime);
    final String finalTimeHm = _hhmm(finalTime);
    if (finalTimeHm.isNotEmpty && finalTimeHm != rawTimeHm) {
      fields.add('transaction_time');
    }
    return fields;
  }

  bool isCorrected(String currentUtr) =>
      computeCorrectionFields(currentUtr).isNotEmpty;

  static String _hhmm(String? value) {
    if (value == null) return '';
    final String trimmed = value.trim();
    if (trimmed.length >= 5) {
      return trimmed.substring(0, 5);
    }
    return trimmed;
  }
}

/// Reusable UPI payment capture & verification section shared by all UPI
/// collection forms (Pigmi daily collection & Unified Deposit collections).
class UpiPaymentProofSection extends StatefulWidget {
  const UpiPaymentProofSection({
    super.key,
    required this.utrController,
    required this.auditState,
    required this.onChanged,
    required this.onPickGallery,
    this.onScanPayment,
    this.requireTimestamp = false,
  });

  final TextEditingController utrController;
  final UpiOcrAuditState auditState;
  final VoidCallback onChanged;
  final Future<void> Function() onPickGallery;

  /// Optional test/override hook for opening the scanner. Defaults to pushing
  /// [UpiCameraCaptureScreen].
  final Future<UpiPaymentCaptureOutput?> Function()? onScanPayment;

  /// Whether transaction date & time are strictly required before submission.
  final bool requireTimestamp;

  @override
  State<UpiPaymentProofSection> createState() => _UpiPaymentProofSectionState();
}

class _UpiPaymentProofSectionState extends State<UpiPaymentProofSection> {
  Future<void> _handleScanPayment() async {
    UpiPaymentCaptureOutput? result;
    if (widget.onScanPayment != null) {
      result = await widget.onScanPayment!();
    } else {
      result = await Navigator.of(context).push<UpiPaymentCaptureOutput>(
        MaterialPageRoute<UpiPaymentCaptureOutput>(
          builder: (_) => const UpiCameraCaptureScreen(),
        ),
      );
    }
    if (!mounted || result == null) return;
    widget.auditState.applyCapture(result, widget.utrController);
    widget.onChanged();
  }

  Future<void> _pickTransactionDate() async {
    final DateTime istNow = UpiOcrParseResult.nowIst();
    final DateTime todayIst = DateTime(istNow.year, istNow.month, istNow.day);
    final DateTime initial =
        widget.auditState.transactionDate ?? todayIst;
    final DateTime clampedInitial =
        initial.isAfter(todayIst) ? todayIst : initial;

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: clampedInitial,
      firstDate: DateTime(2020),
      lastDate: todayIst,
      helpText: 'Select Transaction Date (IST)',
    );
    if (!mounted || picked == null) return;

    if (UpiOcrParseResult.isFutureInIst(
      picked,
      widget.auditState.transactionTime,
    )) {
      _showFutureError();
      return;
    }

    widget.auditState.transactionDate = picked;
    widget.onChanged();
  }

  Future<void> _pickTransactionTime() async {
    final DateTime istNow = UpiOcrParseResult.nowIst();
    final TimeOfDay initial = widget.auditState.transactionTime ??
        TimeOfDay(hour: istNow.hour, minute: istNow.minute);
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: initial,
      helpText: 'Select Transaction Time (IST)',
    );
    if (!mounted || picked == null) return;

    final DateTime effectiveDate = widget.auditState.transactionDate ??
        DateTime(istNow.year, istNow.month, istNow.day);
    if (UpiOcrParseResult.isFutureInIst(effectiveDate, picked)) {
      _showFutureError();
      return;
    }

    widget.auditState.transactionDate ??= effectiveDate;
    widget.auditState.transactionTime = picked;
    widget.onChanged();
  }

  void _showFutureError() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Transaction date and time cannot be in the future (IST).',
        ),
        backgroundColor: AppColors.danger,
      ),
    );
  }

  void _openPreviewModal(XFile file) {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return Dialog(
          backgroundColor: Colors.black,
          insetPadding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  icon: const Icon(Icons.close_rounded, color: Colors.white),
                ),
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 460),
                child: InteractiveViewer(
                  child: Image.file(
                    File(file.path),
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Padding(
                      padding: EdgeInsets.all(32),
                      child: Icon(
                        Icons.broken_image_outlined,
                        color: Colors.white54,
                        size: 56,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final UpiOcrAuditState audit = widget.auditState;
    final XFile? screenshot = audit.screenshot;
    final List<String> corrections =
        audit.computeCorrectionFields(widget.utrController.text);
    final bool hasFutureError = audit.isFutureTimestamp;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        // Primary Scan Payment CTA
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.limeAccent.withValues(
              alpha: context.isDark ? 0.12 : 0.16,
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.limeAccent.withValues(alpha: 0.45),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.ink,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.document_scanner_rounded,
                      color: AppColors.accentLime,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Offline UPI Receipt Scanner (Optional)',
                          style: TextStyle(
                            fontFamily: 'Space Grotesk',
                            fontWeight: FontWeight.w700,
                            fontSize: 13.5,
                            color: context.textPrimary,
                          ),
                        ),
                        Text(
                          'Captures photo & extracts Date, Time & 12-digit UTR offline (GPay, PhonePe, Paytm, BHIM).',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 11.5,
                            color: context.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                key: const Key('scan_payment_button'),
                onPressed: _handleScanPayment,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.ink,
                  foregroundColor: AppColors.accentLime,
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.qr_code_scanner_rounded, size: 20),
                label: Text(
                  screenshot == null ? 'Scan Payment' : 'Retake / Scan Payment',
                  style: const TextStyle(
                    fontFamily: 'Space Grotesk',
                    fontWeight: FontWeight.w700,
                    fontSize: 14.5,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: widget.onPickGallery,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 40),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.photo_library_outlined, size: 18),
                label: const Text(
                  'Upload From Gallery',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),

        if (screenshot != null) ...<Widget>[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: context.surfaceElevatedColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: context.cardBorderColor),
            ),
            child: Row(
              children: <Widget>[
                InkWell(
                  onTap: () => _openPreviewModal(screenshot),
                  borderRadius: BorderRadius.circular(10),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      width: 64,
                      height: 64,
                      child: Image.file(
                        File(screenshot.path),
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: AppColors.ink.withValues(alpha: 0.08),
                          child: const Icon(
                            Icons.receipt_long_rounded,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                    ),
                  ),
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
                              'Payment Evidence Attached',
                              style: TextStyle(
                                fontFamily: 'Space Grotesk',
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                                color: context.textPrimary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (audit.ocrCaptureUsed) ...<Widget>[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: (corrections.isNotEmpty
                                        ? AppColors.warning
                                        : AppColors.success)
                                    .withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                corrections.isNotEmpty ? 'OCR Edited' : 'OCR',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: corrections.isNotEmpty
                                      ? AppColors.warning
                                      : AppColors.success,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        screenshot.name,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: context.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: <Widget>[
                          GestureDetector(
                            onTap: () => _openPreviewModal(screenshot),
                            child: Text(
                              'Preview',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: context.primaryColor,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          GestureDetector(
                            onTap: _handleScanPayment,
                            child: Text(
                              'Retake',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: context.primaryColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Remove photo',
                  onPressed: () {
                    audit.removeScreenshot();
                    widget.onChanged();
                  },
                  icon: const Icon(Icons.close_rounded, size: 18),
                ),
              ],
            ),
          ),
        ],

        if (audit.ocrWarnings.isNotEmpty) ...<Widget>[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.warning.withValues(alpha: 0.45),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Icon(
                  Icons.warning_amber_rounded,
                  size: 18,
                  color: AppColors.warning,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    audit.ocrWarnings.join(' '),
                    style: TextStyle(
                      fontSize: 12,
                      color: context.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 14),
        TextFormField(
          key: const Key('upi_utr_field'),
          controller: widget.utrController,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          keyboardType: TextInputType.number,
          maxLength: 12,
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.digitsOnly,
          ],
          onChanged: (_) => widget.onChanged(),
          decoration: const InputDecoration(
            labelText: '12-Digit UPI Reference / UTR (Optional)',
            hintText: 'Enter 12-digit UTR or leave blank',
            prefixIcon: Icon(Icons.tag_rounded, size: 20),
            counterText: '',
          ),
          validator: (String? val) {
            final String clean = (val ?? '').trim();
            if (clean.isEmpty) {
              return null;
            }
            if (!RegExp(r'^\d{12}$').hasMatch(clean)) {
              return 'UTR must be exactly 12 digits (0-9) or leave blank';
            }
            return null;
          },
        ),
        const SizedBox(height: 12),
        Row(
          children: <Widget>[
            Expanded(
              child: InkWell(
                key: const Key('upi_transaction_date_picker'),
                onTap: _pickTransactionDate,
                borderRadius: BorderRadius.circular(14),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: widget.requireTimestamp
                        ? 'Txn Date (IST) *'
                        : 'Txn Date (IST)',
                    prefixIcon: const Icon(
                      Icons.calendar_today_rounded,
                      size: 18,
                    ),
                  ),
                  child: Text(
                    audit.transactionDate != null
                        ? DateFormat('dd MMM yyyy')
                            .format(audit.transactionDate!)
                        : 'Tap to set',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: audit.transactionDate != null
                          ? context.textPrimary
                          : context.textMuted,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: InkWell(
                key: const Key('upi_transaction_time_picker'),
                onTap: _pickTransactionTime,
                borderRadius: BorderRadius.circular(14),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: widget.requireTimestamp
                        ? 'Txn Time (IST) *'
                        : 'Txn Time (IST)',
                    prefixIcon: const Icon(
                      Icons.access_time_rounded,
                      size: 18,
                    ),
                  ),
                  child: Text(
                    audit.transactionTime != null
                        ? audit.transactionTime!.format(context)
                        : 'Tap to set',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: audit.transactionTime != null
                          ? context.textPrimary
                          : context.textMuted,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
          ],
        ),
        if (hasFutureError) ...<Widget>[
          const SizedBox(height: 8),
          const Text(
            'Transaction date and time cannot be in the future (IST).',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.danger,
            ),
          ),
        ],
        const SizedBox(height: 6),
        Text(
          'UPI payments remain Pending until an admin verifies actual bank credit.',
          style: TextStyle(
            fontSize: 11.5,
            color: context.textSecondary,
          ),
        ),
      ],
    );
  }
}
