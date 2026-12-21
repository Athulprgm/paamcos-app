import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:multicred_agent/core/errors/app_exception.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/theme_context.dart';
import 'package:multicred_agent/core/utils/nav_extensions.dart';
import 'package:multicred_agent/core/utils/responsive_layout.dart';
import 'package:multicred_agent/core/widgets/app_shimmer.dart';
import 'package:multicred_agent/core/widgets/error_retry_view.dart';
import 'package:multicred_agent/core/widgets/humane_ui.dart';
import 'package:multicred_agent/features/pigmi/data/models/pigmi_models.dart';
import 'package:multicred_agent/features/pigmi/presentation/widgets/pigmi_ui_widgets.dart';
import 'package:multicred_agent/features/pigmi/providers/pigmi_provider.dart';

class PigmiCustomerFormScreen extends ConsumerStatefulWidget {
  const PigmiCustomerFormScreen({super.key, this.customerId});

  /// Null for creating a new Pigmi customer; non-null for editing an existing one.
  final int? customerId;

  bool get isEditMode => customerId != null;

  @override
  ConsumerState<PigmiCustomerFormScreen> createState() =>
      _PigmiCustomerFormScreenState();
}

class _PigmiCustomerFormScreenState
    extends ConsumerState<PigmiCustomerFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _idNumberController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _pinCodeController = TextEditingController();
  final TextEditingController _dailyAmountController =
      TextEditingController(text: '100');
  final TextEditingController _targetAmountController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  DateTime? _selectedDob;
  String _selectedIdType = 'AADHAAR';
  bool _hydrated = false;
  String? _submitError;

  static const Map<String, String> _idTypeLabels = <String, String>{
    'AADHAAR': 'Aadhaar Card',
    'PAN': 'PAN Card',
    'VOTER_ID': 'Voter ID',
    'DRIVING_LICENCE': 'Driving Licence',
    'PASSPORT': 'Passport',
    'OTHER': 'Other Government ID',
  };

  static const List<String> _months = <String>[
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _dobController.dispose();
    _idNumberController.dispose();
    _addressController.dispose();
    _pinCodeController.dispose();
    _dailyAmountController.dispose();
    _targetAmountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  int? _calculateAge(DateTime? dob) {
    if (dob == null) return null;
    final DateTime now = DateTime.now();
    int age = now.year - dob.year;
    if (now.month < dob.month ||
        (now.month == dob.month && now.day < dob.day)) {
      age--;
    }
    return age < 0 ? 0 : age;
  }

  String _formatDobDisplay(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')} ${_months[d.month - 1]} ${d.year}';

  String _formatDobApi(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _pickDob() async {
    final DateTime now = DateTime.now();
    final DateTime initial = _selectedDob ?? DateTime(now.year - 25, now.month, now.day);
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(now) ? now : initial,
      firstDate: DateTime(1920),
      lastDate: now,
      helpText: 'Select date of birth',
    );
    if (picked == null) return;
    setState(() {
      _selectedDob = picked;
      _dobController.text = _formatDobDisplay(picked);
    });
  }

  void _hydrateFromCustomer(PigmiCustomerModel c) {
    if (_hydrated) return;
    _hydrated = true;
    _nameController.text = c.name;
    _mobileController.text = c.mobile;
    _emailController.text = c.email ?? '';
    if (c.dob != null && c.dob!.isNotEmpty) {
      final DateTime? parsed = DateTime.tryParse(c.dob!);
      if (parsed != null) {
        _selectedDob = parsed;
        _dobController.text = _formatDobDisplay(parsed);
      }
    }
    if (c.idType != null && _idTypeLabels.containsKey(c.idType)) {
      _selectedIdType = c.idType!;
    }
    _idNumberController.text = c.idNumber ?? '';
    _addressController.text = c.address ?? '';
    _pinCodeController.text = c.pinCode ?? '';
    if (c.dailyExpectedAmount != null && c.dailyExpectedAmount! > 0) {
      _dailyAmountController.text = c.dailyExpectedAmount!.toStringAsFixed(0);
    }
    if (c.targetAmount > 0) {
      _targetAmountController.text = c.targetAmount.toStringAsFixed(0);
    }
  }

  Future<void> _save({bool collectImmediately = false}) async {
    setState(() => _submitError = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final String dailyText = _dailyAmountController.text.trim();
    final double? dailyAmount =
        dailyText.isEmpty ? null : double.tryParse(dailyText);
    final String targetText = _targetAmountController.text.trim();
    final double? targetAmount =
        targetText.isEmpty ? null : double.tryParse(targetText);

    try {
      final PigmiCustomerMutationNotifier notifier =
          ref.read(pigmiCustomerMutationProvider.notifier);

      final String? dobApi =
          _selectedDob != null ? _formatDobApi(_selectedDob!) : null;
      final int? age = _calculateAge(_selectedDob);
      final String idNumber = _idNumberController.text.trim().toUpperCase();

      final PigmiCustomerModel saved = widget.isEditMode
          ? await notifier.updateCustomer(
              widget.customerId!,
              name: _nameController.text.trim(),
              mobile: _mobileController.text.trim(),
              dailyExpectedAmount: dailyAmount,
              targetAmount: targetAmount,
              email: _emailController.text.trim(),
              address: _addressController.text.trim(),
              pinCode: _pinCodeController.text.trim(),
              notes: _notesController.text.trim(),
              dob: dobApi,
              age: age,
              idType: idNumber.isNotEmpty ? _selectedIdType : null,
              idNumber: idNumber.isNotEmpty ? idNumber : null,
            )
          : await notifier.create(
              name: _nameController.text.trim(),
              mobile: _mobileController.text.trim(),
              dailyExpectedAmount: dailyAmount,
              targetAmount: targetAmount,
              email: _emailController.text.trim(),
              address: _addressController.text.trim(),
              pinCode: _pinCodeController.text.trim(),
              notes: _notesController.text.trim(),
              dob: dobApi,
              age: age,
              idType: idNumber.isNotEmpty ? _selectedIdType : null,
              idNumber: idNumber.isNotEmpty ? idNumber : null,
            );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.ink,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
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
                  widget.isEditMode
                      ? 'Saved changes for ${saved.name}'
                      : 'Welcome ${saved.name}! Account ${saved.pigmiAccountNumber} is ready',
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

      if (collectImmediately) {
        context.pushReplacement(
          '${RouteNames.pigmiCollect}?accountId=${saved.pigmiCustomerAccountId}',
        );
      } else {
        context.safePop(RouteNames.pigmi);
      }
    } catch (e) {
      if (!mounted) return;
      final String message = e is AppException
          ? (e.fieldErrors.values.isNotEmpty
              ? e.fieldErrors.values.join('\n')
              : e.userFriendlyMessage)
          : e.toString();
      setState(() => _submitError = message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isSaving = ref.watch(pigmiCustomerMutationProvider).isLoading;

    Widget body;
    if (widget.isEditMode) {
      final AsyncValue<PigmiCustomerDetailModel> detailAsync =
          ref.watch(pigmiCustomerDetailProvider(widget.customerId!));
      body = detailAsync.when(
        loading: () => const DetailPageSkeleton(),
        error: (Object err, _) => ErrorRetryView(
          title: 'Could not load customer details',
          error: err,
          onRetry: () =>
              ref.invalidate(pigmiCustomerDetailProvider(widget.customerId!)),
        ),
        data: (PigmiCustomerDetailModel detail) {
          _hydrateFromCustomer(detail.customer);
          return _buildForm(context, isSaving);
        },
      );
    } else {
      body = _buildForm(context, isSaving);
    }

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
                                widget.isEditMode
                                    ? 'Update customer'
                                    : 'Add a customer',
                                style: TextStyle(
                                  fontFamily: 'Space Grotesk',
                                  color: context.textPrimary,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.4,
                                  fontSize: 21,
                                ),
                              ),
                              Text(
                                widget.isEditMode
                                    ? 'Keep their phone, plan & address up to date'
                                    : 'Set up their daily savings account in a minute',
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
                      ],
                    ),
                  ),
                  Expanded(child: body),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForm(BuildContext context, bool isSaving) {
    int i = 0;
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 36),
        physics: const BouncingScrollPhysics(),
        children: <Widget>[
          // Calm Dark Hero Banner
          HumaneReveal(
            index: i++,
            child: HumaneHeroSurface(
              padding: const EdgeInsets.all(20),
              radius: 26,
              child: Row(
                children: <Widget>[
                  HumaneIconBadge(
                    icon: widget.isEditMode
                        ? Icons.manage_accounts_rounded
                        : Icons.person_add_alt_1_rounded,
                    bg: AppColors.accentLime,
                    fg: AppColors.ink,
                    size: 48,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          widget.isEditMode
                              ? 'Editing saver profile'
                              : 'Welcome a new saver',
                          style: const TextStyle(
                            fontFamily: 'Space Grotesk',
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.3,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          widget.isEditMode
                              ? 'Changes take effect immediately on their account.'
                              : 'You can collect their very first deposit right after saving.',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12.5,
                            height: 1.35,
                            color: Colors.white.withValues(alpha: 0.72),
                          ),
                        ),
                      ],
                    ),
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

          // Section 1: Who are they?
          HumaneReveal(
            index: i++,
            child: const HumaneSectionHeading(
              title: 'Who is saving?',
              subtitle: 'Their name and how to reach them',
            ),
          ),
          const SizedBox(height: 12),
          HumaneReveal(
            index: i++,
            child: PigmiSurfaceCard(
              radius: 22,
              padding: const EdgeInsets.all(18),
              child: Column(
                children: <Widget>[
                  _buildField(
                    controller: _nameController,
                    label: 'Full name *',
                    hint: 'e.g. Ramesh Kulkarni',
                    icon: Icons.person_outline_rounded,
                    validator: (String? v) =>
                        (v == null || v.trim().length < 2)
                            ? 'Please enter their name'
                            : null,
                  ),
                  const SizedBox(height: 12),
                  _buildField(
                    controller: _mobileController,
                    label: 'Phone number *',
                    hint: '10-digit mobile number',
                    icon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                    validator: (String? v) {
                      final String digits =
                          (v ?? '').replaceAll(RegExp(r'\D'), '');
                      if (digits.length < 10) {
                        return 'Enter a valid 10-digit mobile number';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildField(
                    controller: _emailController,
                    label: 'Email for receipts (optional)',
                    hint: 'customer@example.com',
                    icon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 12),
                  _buildDobField(context),
                ],
              ),
            ),
          ),

          const SizedBox(height: 22),

          // Section 1b: Identity & KYC
          HumaneReveal(
            index: i++,
            child: const HumaneSectionHeading(
              title: 'Identity verification',
              subtitle: 'Optional KYC — add an ID document if available',
            ),
          ),
          const SizedBox(height: 12),
          HumaneReveal(
            index: i++,
            child: PigmiSurfaceCard(
              radius: 22,
              padding: const EdgeInsets.all(18),
              child: Column(
                children: <Widget>[
                  DropdownButtonFormField<String>(
                    key: ValueKey<String>(_selectedIdType),
                    initialValue: _selectedIdType,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'ID card type (optional)',
                      prefixIcon: Icon(Icons.badge_outlined, size: 20),
                    ),
                    items: _idTypeLabels.entries
                        .map(
                          (MapEntry<String, String> entry) =>
                              DropdownMenuItem<String>(
                            value: entry.key,
                            child: Text(entry.value),
                          ),
                        )
                        .toList(),
                    onChanged: (String? value) {
                      if (value == null || value == _selectedIdType) return;
                      setState(() {
                        _selectedIdType = value;
                        _idNumberController.clear();
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildIdNumberField(),
                ],
              ),
            ),
          ),

          const SizedBox(height: 22),

          // Section 2: Savings plan
          HumaneReveal(
            index: i++,
            child: const HumaneSectionHeading(
              title: 'Their saving plan',
              subtitle: 'How much they plan to set aside',
            ),
          ),
          const SizedBox(height: 12),
          HumaneReveal(
            index: i++,
            child: PigmiSurfaceCard(
              radius: 22,
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _buildField(
                    controller: _dailyAmountController,
                    label: 'Usual daily saving (₹)',
                    hint: 'Leave blank if it varies each day',
                    icon: Icons.currency_rupee_rounded,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    validator: (String? v) {
                      final String text = (v ?? '').trim();
                      if (text.isEmpty) return null;
                      final double? val = double.tryParse(text);
                      if (val == null || val < 0) {
                        return 'Enter a valid amount >= ₹0';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 0,
                    runSpacing: 8,
                    children: <int>[50, 100, 200, 500].map((int amt) {
                      final bool selected =
                          _dailyAmountController.text.trim() == '$amt';
                      return HumaneFilterChip(
                        label: '₹$amt / day',
                        selected: selected,
                        onTap: () => setState(() {
                          _dailyAmountController.text = '$amt';
                        }),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  _buildField(
                    controller: _targetAmountController,
                    label: 'Savings goal in ₹ (optional)',
                    hint: 'Leave blank for open-ended daily savings',
                    icon: Icons.flag_outlined,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 22),

          // Section 3: Where to visit
          HumaneReveal(
            index: i++,
            child: const HumaneSectionHeading(
              title: 'Where to visit them',
              subtitle: 'Required address and PIN code for their account',
            ),
          ),
          const SizedBox(height: 12),
          HumaneReveal(
            index: i++,
            child: PigmiSurfaceCard(
              radius: 22,
              padding: const EdgeInsets.all(18),
              child: Column(
                children: <Widget>[
                  _buildField(
                    controller: _addressController,
                    label: 'Address or village *',
                    hint: 'House / shop name, street or village',
                    icon: Icons.location_on_outlined,
                    maxLines: 2,
                    validator: (String? v) =>
                        (v == null || v.trim().length < 5)
                            ? 'Please enter their full address'
                            : null,
                  ),
                  const SizedBox(height: 12),
                  _buildField(
                    controller: _pinCodeController,
                    label: 'PIN code *',
                    hint: '6-digit PIN code (e.g. 560001)',
                    icon: Icons.pin_drop_outlined,
                    keyboardType: TextInputType.number,
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(6),
                    ],
                    validator: (String? v) {
                      final String pin = (v ?? '').trim();
                      if (!RegExp(r'^\d{6}$').hasMatch(pin)) {
                        return 'Enter a valid 6-digit PIN code';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildField(
                    controller: _notesController,
                    label: 'Best time to visit / notes (optional)',
                    hint: 'e.g. Morning before 10 AM at their grocery shop',
                    icon: Icons.notes_rounded,
                    maxLines: 2,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 26),

          // Actions
          HumaneReveal(
            index: i++,
            child: !widget.isEditMode
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      HumaneSoftButton(
                        label: isSaving
                            ? 'Setting up account...'
                            : 'Save & collect first deposit',
                        icon: Icons.qr_code_scanner_rounded,
                        accent: true,
                        height: 54,
                        loading: isSaving,
                        onTap: () => _save(collectImmediately: true),
                      ),
                      const SizedBox(height: 12),
                      HumaneSoftButton(
                        label: 'Just save customer for now',
                        icon: Icons.check_rounded,
                        height: 50,
                        onTap: isSaving
                            ? null
                            : () => _save(collectImmediately: false),
                      ),
                    ],
                  )
                : HumaneSoftButton(
                    label: isSaving ? 'Saving changes...' : 'Save changes',
                    icon: Icons.check_rounded,
                    accent: true,
                    height: 54,
                    loading: isSaving,
                    onTap: () => _save(collectImmediately: false),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildDobField(BuildContext context) {
    final int? age = _calculateAge(_selectedDob);
    final bool isDark = context.isDark;

    return TextFormField(
      controller: _dobController,
      readOnly: true,
      onTap: _pickDob,
      decoration: InputDecoration(
        labelText: 'Date of birth (optional)',
        hintText: 'Tap to pick date of birth',
        prefixIcon: const Icon(Icons.cake_outlined, size: 20),
        suffixIcon: age != null
            ? Padding(
                padding: const EdgeInsets.only(right: 10),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.accentLime.withValues(alpha: 0.16)
                            : const Color(0xFFEAF7D8),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Age: $age yrs',
                        style: TextStyle(
                          fontFamily: 'Space Grotesk',
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? AppColors.accentLime
                              : const Color(0xFF1A5E34),
                        ),
                      ),
                    ),
                  ],
                ),
              )
            : const Icon(Icons.calendar_today_outlined, size: 18),
      ),
    );
  }

  Widget _buildIdNumberField() {
    final bool isAadhaar = _selectedIdType == 'AADHAAR';
    final String label = switch (_selectedIdType) {
      'AADHAAR' => 'Aadhaar number (optional)',
      'PAN' => 'PAN number (optional)',
      'VOTER_ID' => 'Voter ID number (optional)',
      'DRIVING_LICENCE' => 'Driving licence number (optional)',
      'PASSPORT' => 'Passport number (optional)',
      _ => 'ID card number (optional)',
    };
    final String hint = switch (_selectedIdType) {
      'AADHAAR' => '12-digit Aadhaar number',
      'PAN' => 'e.g. ABCDE1234F',
      'VOTER_ID' => 'e.g. ABC1234567',
      'DRIVING_LICENCE' => 'e.g. KL0120200001234',
      'PASSPORT' => 'e.g. A1234567',
      _ => 'Enter ID card number',
    };

    return TextFormField(
      controller: _idNumberController,
      keyboardType: isAadhaar ? TextInputType.number : TextInputType.text,
      textCapitalization: isAadhaar
          ? TextCapitalization.none
          : TextCapitalization.characters,
      inputFormatters: isAadhaar
          ? <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(12),
            ]
          : <TextInputFormatter>[
              FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9\- ]')),
              LengthLimitingTextInputFormatter(20),
            ],
      validator: (String? v) {
        final String raw = (v ?? '').trim().toUpperCase();
        if (raw.isEmpty) {
          return null;
        }
        switch (_selectedIdType) {
          case 'AADHAAR':
            if (!RegExp(r'^\d{12}$').hasMatch(raw)) {
              return 'Enter a valid 12-digit Aadhaar number';
            }
          case 'PAN':
            if (!RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]$').hasMatch(raw)) {
              return 'Enter a valid 10-character PAN (e.g. ABCDE1234F)';
            }
          case 'VOTER_ID':
            if (!RegExp(r'^[A-Z0-9]{6,15}$').hasMatch(raw)) {
              return 'Enter a valid Voter ID number';
            }
          case 'DRIVING_LICENCE':
            if (raw.length < 8) {
              return 'Enter a valid Driving Licence number';
            }
          case 'PASSPORT':
            if (!RegExp(r'^[A-Z0-9]{6,12}$').hasMatch(raw)) {
              return 'Enter a valid Passport number';
            }
          default:
            if (raw.length < 4) {
              return 'Enter a valid ID card number';
            }
        }
        return null;
      },
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: const Icon(Icons.credit_card_outlined, size: 20),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, size: 20),
      ),
    );
  }
}
