import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/theme_context.dart';
import 'package:multicred_agent/features/pigmi/data/services/upi_ocr_parser.dart';
import 'package:multicred_agent/features/pigmi/data/services/upi_ocr_service.dart';
import 'package:permission_handler/permission_handler.dart';

/// Output returned to the UPI collection form after scanning & reviewing
/// a customer's UPI payment success screen.
class UpiPaymentCaptureOutput {
  const UpiPaymentCaptureOutput({
    required this.imageFile,
    required this.utrNumber,
    required this.transactionDate,
    required this.transactionTime,
    required this.ocrCaptureUsed,
    this.ocrRawUtr,
    this.ocrRawDate,
    this.ocrRawTime,
    this.ocrCorrected = false,
    this.ocrCorrectionFields = const <String>[],
    this.ocrWarnings = const <String>[],
  });

  final XFile imageFile;
  final String utrNumber;
  final DateTime? transactionDate;
  final TimeOfDay? transactionTime;
  final bool ocrCaptureUsed;
  final String? ocrRawUtr;
  final String? ocrRawDate;
  final String? ocrRawTime;
  final bool ocrCorrected;
  final List<String> ocrCorrectionFields;
  final List<String> ocrWarnings;
}

class UpiCameraCaptureScreen extends StatefulWidget {
  const UpiCameraCaptureScreen({
    super.key,
    this.ocrService,
  });

  final UpiOcrService? ocrService;

  @override
  State<UpiCameraCaptureScreen> createState() => _UpiCameraCaptureScreenState();
}

class _UpiCameraCaptureScreenState extends State<UpiCameraCaptureScreen>
    with WidgetsBindingObserver {
  final GlobalKey<FormState> _reviewFormKey = GlobalKey<FormState>();
  final TextEditingController _utrCtrl = TextEditingController();
  late final UpiOcrService _ocrService;

  CameraController? _controller;
  bool _initializingCamera = true;
  bool _permissionDenied = false;
  bool _permissionPermanentlyDenied = false;
  String? _cameraError;
  bool _flashOn = false;
  bool _capturing = false;
  bool _scanningOcr = false;

  UpiOcrScanResult? _scanResult;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  String? _rawApiDate;
  String? _rawApiTime;
  String? _rawUtr;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ocrService = widget.ocrService ?? UpiOcrService();
    _initCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    _utrCtrl.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final CameraController? cam = _controller;
    if (cam == null || !cam.value.isInitialized) return;
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      cam.dispose();
      _controller = null;
    } else if (state == AppLifecycleState.resumed && _scanResult == null) {
      _initCamera();
    }
  }

  Future<void> _initCamera() async {
    setState(() {
      _initializingCamera = true;
      _cameraError = null;
      _permissionDenied = false;
      _permissionPermanentlyDenied = false;
    });

    try {
      final PermissionStatus perm = await Permission.camera.request();
      if (!mounted) return;
      if (perm.isPermanentlyDenied || perm.isRestricted) {
        setState(() {
          _initializingCamera = false;
          _permissionDenied = true;
          _permissionPermanentlyDenied = true;
        });
        return;
      }
      if (!perm.isGranted) {
        setState(() {
          _initializingCamera = false;
          _permissionDenied = true;
        });
        return;
      }

      final List<CameraDescription> cameras = await availableCameras();
      if (!mounted) return;
      if (cameras.isEmpty) {
        setState(() {
          _initializingCamera = false;
          _cameraError =
              'No camera hardware detected on this device. You can upload a payment screenshot from your gallery instead.';
        });
        return;
      }

      final CameraDescription backCam = cameras.firstWhere(
        (CameraDescription c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      final CameraController ctrl = CameraController(
        backCam,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      await ctrl.initialize();
      if (!mounted) {
        await ctrl.dispose();
        return;
      }
      await _controller?.dispose();
      setState(() {
        _controller = ctrl;
        _initializingCamera = false;
        _flashOn = false;
      });
    } on CameraException catch (e) {
      if (!mounted) return;
      final bool denied = e.code.toLowerCase().contains('access') ||
          e.code.toLowerCase().contains('permission');
      setState(() {
        _initializingCamera = false;
        _permissionDenied = denied;
        _cameraError = denied
            ? null
            : 'Unable to start camera (${e.description ?? e.code}). You can pick an image from Gallery instead.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _initializingCamera = false;
        _cameraError =
            'Camera unavailable right now. Please choose a screenshot from Gallery or enter details manually.';
      });
    }
  }

  Future<void> _toggleFlash() async {
    final CameraController? cam = _controller;
    if (cam == null || !cam.value.isInitialized) return;
    try {
      final FlashMode next = _flashOn ? FlashMode.off : FlashMode.torch;
      await cam.setFlashMode(next);
      if (mounted) setState(() => _flashOn = !_flashOn);
    } catch (_) {}
  }

  Future<void> _capturePhoto() async {
    final CameraController? cam = _controller;
    if (cam == null || !cam.value.isInitialized || _capturing) return;
    setState(() => _capturing = true);
    try {
      final XFile file = await cam.takePicture();
      if (_flashOn) {
        try {
          await cam.setFlashMode(FlashMode.off);
        } catch (_) {}
      }
      if (!mounted) return;
      await _processCapturedImage(file);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to capture photo: $e'),
          backgroundColor: AppColors.danger,
        ),
      );
    } finally {
      if (mounted) setState(() => _capturing = false);
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? picked = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1800,
        maxHeight: 1800,
        imageQuality: 92,
      );
      if (picked == null || !mounted) return;
      await _processCapturedImage(picked);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not open gallery image: $e'),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  Future<void> _processCapturedImage(XFile file) async {
    setState(() {
      _scanningOcr = true;
      _scanResult = UpiOcrScanResult(
        imageFile: file,
        parsed: const UpiOcrParseResult(),
      );
    });

    try {
      final UpiOcrScanResult result = await _ocrService.scanImage(file);
      if (!mounted) return;

      _rawUtr = result.parsed.utrNumber;
      _rawApiDate = result.parsed.formattedApiDate;
      _rawApiTime = result.parsed.formattedApiTime;

      _utrCtrl.text = result.parsed.utrNumber ?? '';
      _selectedDate = result.parsed.transactionDate;
      _selectedTime = result.parsed.transactionTime;

      setState(() {
        _scanResult = result;
        _scanningOcr = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _scanningOcr = false;
        _scanResult = UpiOcrScanResult(
          imageFile: file,
          parsed: const UpiOcrParseResult(
            warnings: <String>[
              'Could not read text from the image. Please enter UTR, date and time manually.',
            ],
          ),
          ocrFailed: true,
          errorMessage: e.toString(),
        );
      });
    }
  }

  Future<void> _retake() async {
    setState(() {
      _scanResult = null;
      _scanningOcr = false;
      _utrCtrl.clear();
      _selectedDate = null;
      _selectedTime = null;
      _rawUtr = null;
      _rawApiDate = null;
      _rawApiTime = null;
    });
    if (_controller == null || !(_controller?.value.isInitialized ?? false)) {
      await _initCamera();
    }
  }

  Future<void> _pickDate() async {
    final DateTime nowIst = UpiOcrParseResult.nowIst();
    final DateTime todayIst = DateTime(nowIst.year, nowIst.month, nowIst.day);
    final DateTime initial = (_selectedDate != null &&
            !_selectedDate!.isAfter(todayIst))
        ? _selectedDate!
        : todayIst;

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020, 1, 1),
      lastDate: todayIst,
      helpText: 'Select UPI Transaction Date (IST)',
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final DateTime nowIst = UpiOcrParseResult.nowIst();
    final TimeOfDay initial = _selectedTime ??
        TimeOfDay(hour: nowIst.hour, minute: nowIst.minute);
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: initial,
      helpText: 'Select UPI Transaction Time (IST)',
    );
    if (picked != null && mounted) {
      setState(() => _selectedTime = picked);
    }
  }

  void _applyToForm() {
    if (_scanResult == null) return;
    if (!(_reviewFormKey.currentState?.validate() ?? false)) return;

    if (_selectedTime != null && _selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select Transaction Date when time is set.'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    if (_selectedDate != null &&
        UpiOcrParseResult.isFutureInIst(_selectedDate!, _selectedTime)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Transaction date and time cannot be in the future (IST).',
          ),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    final String finalUtr = _utrCtrl.text.trim();
    final String? finalDate = _selectedDate != null
        ? UpiOcrParseResult.formatApiDate(_selectedDate!)
        : null;
    final String? finalTime = _selectedTime != null
        ? UpiOcrParseResult.formatApiTime(_selectedTime!)
        : null;

    final List<String> correctedFields = <String>[];
    if (finalUtr.isNotEmpty && (_rawUtr ?? '') != finalUtr) {
      correctedFields.add('utr_number');
    }
    if (finalDate != null && (_rawApiDate ?? '') != finalDate) {
      correctedFields.add('transaction_date');
    }
    if (finalTime != null &&
        (_rawApiTime == null ||
            _rawApiTime!.substring(0, 5) != finalTime.substring(0, 5))) {
      correctedFields.add('transaction_time');
    }

    Navigator.of(context).pop(
      UpiPaymentCaptureOutput(
        imageFile: _scanResult!.imageFile,
        utrNumber: finalUtr,
        transactionDate: _selectedDate,
        transactionTime: _selectedTime,
        ocrCaptureUsed: true,
        ocrRawUtr: _rawUtr,
        ocrRawDate: _rawApiDate,
        ocrRawTime: _rawApiTime,
        ocrCorrected: correctedFields.isNotEmpty,
        ocrCorrectionFields: correctedFields,
        ocrWarnings: _scanResult!.parsed.warnings,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_scanResult != null) {
      return _buildPreviewAndReviewScaffold(context);
    }
    return _buildCameraScaffold(context);
  }

  Widget _buildCameraScaffold(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text(
          'Scan UPI Payment',
          style: TextStyle(
            fontFamily: 'Space Grotesk',
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: <Widget>[
          if (_controller != null && _controller!.value.isInitialized)
            IconButton(
              tooltip: _flashOn ? 'Turn off flash' : 'Turn on flash',
              onPressed: _toggleFlash,
              icon: Icon(
                _flashOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: _initializingCamera
            ? const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    CircularProgressIndicator(color: AppColors.accentLime),
                    SizedBox(height: 14),
                    Text(
                      'Starting camera...',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              )
            : _permissionDenied || _cameraError != null
                ? _buildCameraFallbackView(context)
                : _buildLiveCameraView(context),
      ),
    );
  }

  Widget _buildCameraFallbackView(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: AppColors.ink,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                _permissionDenied
                    ? Icons.no_photography_outlined
                    : Icons.videocam_off_outlined,
                color: AppColors.accentLime,
                size: 48,
              ),
              const SizedBox(height: 14),
              Text(
                _permissionDenied
                    ? 'Camera Permission Required'
                    : 'Camera Unavailable',
                style: const TextStyle(
                  fontFamily: 'Space Grotesk',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                _permissionDenied
                    ? 'Allow camera access to scan the customer\'s UPI payment success screen, or pick an existing screenshot from your gallery.'
                    : (_cameraError ??
                        'Unable to open camera. Pick a payment screenshot from your gallery instead.'),
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  color: Colors.white70,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              if (_permissionDenied) ...<Widget>[
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _permissionPermanentlyDenied
                        ? openAppSettings
                        : _initCamera,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.accentLime,
                      foregroundColor: AppColors.ink,
                    ),
                    icon: Icon(
                      _permissionPermanentlyDenied
                          ? Icons.settings_outlined
                          : Icons.camera_alt_rounded,
                    ),
                    label: Text(
                      _permissionPermanentlyDenied
                          ? 'Open App Settings'
                          : 'Grant Camera Access',
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _pickFromGallery,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white30),
                  ),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Choose Screenshot from Gallery'),
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text(
                  'Enter Details Manually',
                  style: TextStyle(color: Colors.white70),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLiveCameraView(BuildContext context) {
    final CameraController cam = _controller!;
    return Column(
      children: <Widget>[
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: GestureDetector(
                  onTapUp: (TapUpDetails details) async {
                    final RenderBox? box =
                        context.findRenderObject() as RenderBox?;
                    if (box == null) return;
                    final Offset local = box.globalToLocal(details.globalPosition);
                    final double dx =
                        (local.dx / box.size.width).clamp(0.0, 1.0);
                    final double dy =
                        (local.dy / box.size.height).clamp(0.0, 1.0);
                    try {
                      await cam.setFocusPoint(Offset(dx, dy));
                    } catch (_) {}
                  },
                  child: CameraPreview(cam),
                ),
              ),
              IgnorePointer(
                child: Container(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 32,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: AppColors.accentLime.withValues(alpha: 0.85),
                      width: 2,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 14,
                left: 24,
                right: 24,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'Align GPay / PhonePe / Paytm / BHIM receipt in frame',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
          color: Colors.black,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              IconButton.filledTonal(
                tooltip: 'Choose from Gallery',
                onPressed: _capturing ? null : _pickFromGallery,
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white12,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.photo_library_outlined),
              ),
              GestureDetector(
                onTap: _capturing ? null : _capturePhoto,
                child: Container(
                  width: 74,
                  height: 74,
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.accentLime, width: 3),
                  ),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: _capturing
                        ? const Padding(
                            padding: EdgeInsets.all(18),
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: AppColors.ink,
                            ),
                          )
                        : const Icon(
                            Icons.camera_alt_rounded,
                            color: AppColors.ink,
                            size: 28,
                          ),
                  ),
                ),
              ),
              IconButton.filledTonal(
                tooltip: 'Enter Manually',
                onPressed: () => Navigator.of(context).pop(),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white12,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.edit_note_rounded),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPreviewAndReviewScaffold(BuildContext context) {
    final UpiOcrScanResult result = _scanResult!;
    final bool hasWarnings =
        result.isBlurry || result.ocrFailed || result.parsed.warnings.isNotEmpty;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          'Verify Scanned Payment',
          style: TextStyle(
            fontFamily: 'Space Grotesk',
            fontWeight: FontWeight.w700,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: _retake,
        ),
      ),
      body: Form(
        key: _reviewFormKey,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: <Widget>[
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Container(
                color: Colors.black,
                height: 230,
                child: InteractiveViewer(
                  child: Image.file(
                    File(result.imageFile.path),
                    width: double.infinity,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _scanningOcr ? null : _retake,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Retake Photo'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _scanningOcr ? null : _pickFromGallery,
                    icon: const Icon(Icons.photo_library_outlined),
                    label: const Text('Pick Another'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_scanningOcr)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: context.cardBg,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: context.cardBorderColor),
                ),
                child: const Row(
                  children: <Widget>[
                    SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    ),
                    SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        'Reading Transaction Date, Time & 12-digit UTR offline...',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else ...<Widget>[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: (hasWarnings ? AppColors.warning : AppColors.success)
                      .withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: (hasWarnings ? AppColors.warning : AppColors.success)
                        .withValues(alpha: 0.45),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(
                      hasWarnings
                          ? Icons.warning_amber_rounded
                          : Icons.check_circle_rounded,
                      color:
                          hasWarnings ? AppColors.warning : AppColors.success,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            hasWarnings
                                ? 'Review & Correct Details'
                                : 'Details Extracted via Offline OCR',
                            style: TextStyle(
                              fontFamily: 'Space Grotesk',
                              fontWeight: FontWeight.w700,
                              color: context.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            hasWarnings
                                ? result.parsed.warnings.join('\n')
                                : 'Confirm the 12-digit UTR, date and time match the receipt photo.',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 12.5,
                              color: context.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _utrCtrl,
                keyboardType: TextInputType.number,
                maxLength: 12,
                inputFormatters: <TextInputFormatter>[
                  FilteringTextInputFormatter.digitsOnly,
                ],
                decoration: const InputDecoration(
                  labelText: '12-Digit UTR / UPI Reference Number (Optional)',
                  hintText: 'e.g. 405192837465 (or leave blank)',
                  prefixIcon: Icon(Icons.tag_rounded),
                  counterText: '',
                ),
                validator: (String? val) {
                  final String clean = (val ?? '').trim();
                  if (clean.isEmpty) return null;
                  if (!RegExp(r'^\d{12}$').hasMatch(clean)) {
                    return 'Enter an exact 12-digit numeric UTR or leave blank';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: InkWell(
                      onTap: _pickDate,
                      borderRadius: BorderRadius.circular(14),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Transaction Date (IST)',
                          prefixIcon: Icon(Icons.calendar_today_rounded),
                        ),
                        child: Text(
                          _selectedDate != null
                              ? DateFormat('dd MMM yyyy').format(_selectedDate!)
                              : 'Tap to select',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: _selectedDate != null
                                ? context.textPrimary
                                : context.textMuted,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: InkWell(
                      onTap: _pickTime,
                      borderRadius: BorderRadius.circular(14),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Transaction Time (IST)',
                          prefixIcon: Icon(Icons.access_time_rounded),
                        ),
                        child: Text(
                          _selectedTime != null
                              ? _selectedTime!.format(context)
                              : 'Tap to select',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: _selectedTime != null
                                ? context.textPrimary
                                : context.textMuted,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              FilledButton.icon(
                onPressed: _applyToForm,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.accentLime,
                  foregroundColor: AppColors.ink,
                  minimumSize: const Size(double.infinity, 54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                icon: const Icon(Icons.check_circle_outline_rounded),
                label: const Text(
                  'Use Scanned Details',
                  style: TextStyle(
                    fontFamily: 'Space Grotesk',
                    fontWeight: FontWeight.w700,
                    fontSize: 15.5,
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
