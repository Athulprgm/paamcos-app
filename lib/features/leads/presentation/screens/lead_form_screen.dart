import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/app_typography.dart';
import 'package:multicred_agent/core/theme/theme_context.dart';
import 'package:multicred_agent/core/utils/date_period_utils.dart';
import 'package:multicred_agent/core/utils/nav_extensions.dart';
import 'package:multicred_agent/core/widgets/app_shimmer.dart';
import 'package:multicred_agent/core/widgets/status_badge.dart';
import 'package:multicred_agent/features/leads/data/models/lead_model.dart';
import 'package:multicred_agent/features/leads/providers/leads_provider.dart';
import 'package:multicred_agent/features/lookups/data/models/branch_model.dart';
import 'package:multicred_agent/features/lookups/data/models/deposit_scheme_model.dart';
import 'package:multicred_agent/features/lookups/providers/lookups_provider.dart';

class LeadFormScreen extends ConsumerStatefulWidget {
  const LeadFormScreen({super.key, this.leadId});

  final int? leadId;

  @override
  ConsumerState<LeadFormScreen> createState() => _LeadFormScreenState();
}

class _LeadFormScreenState extends ConsumerState<LeadFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _mobileController;
  late final TextEditingController _emailController;
  late final TextEditingController _addressController;
  late final TextEditingController _amountController;
  late final TextEditingController _notesController;

  int? _selectedBranchId;
  int? _selectedSchemeId;
  LeadStatus _selectedStatus = LeadStatus.newLead;
  DateTime? _selectedFollowUpDate;
  bool _isLoading = false;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _mobileController = TextEditingController();
    _emailController = TextEditingController();
    _addressController = TextEditingController();
    _amountController = TextEditingController();
    _notesController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _populateFromLead(LeadModel lead) {
    if (_initialized) return;
    _initialized = true;
    _nameController.text = lead.name;
    _mobileController.text = lead.mobile;
    _emailController.text = lead.email ?? '';
    _addressController.text = lead.address ?? '';
    _amountController.text =
        lead.expectedAmount > 0 ? lead.expectedAmount.toStringAsFixed(0) : '';
    _notesController.text = lead.notes ?? '';
    _selectedBranchId = lead.branch?.id;
    _selectedSchemeId = lead.interestedScheme?.id;
    _selectedStatus = lead.status;
    _selectedFollowUpDate = lead.followUpDate;
  }

  @override
  Widget build(BuildContext context) {
    final bool isEdit = widget.leadId != null;

    if (isEdit) {
      final AsyncValue<LeadModel> leadAsync =
          ref.watch(leadDetailProvider(widget.leadId!));
      if (leadAsync.isLoading && !_initialized) {
        return Scaffold(
          backgroundColor: context.scaffoldBg,
          appBar: AppBar(
            backgroundColor: context.cardBg,
            title: Text('Edit Lead', style: AppTypography.titleLarge),
          ),
          body: const DetailPageSkeleton(),
        );
      }
      leadAsync.whenData(_populateFromLead);
    }

    final List<BranchSummary> branches = ref.watch(branchesProvider);
    final List<DepositSchemeSummary> schemes =
        ref.watch(depositSchemesProvider);

    return Scaffold(
      backgroundColor: context.scaffoldBg,
      appBar: AppBar(
        backgroundColor: context.cardBg,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.safePop(RouteNames.leads),
        ),
        title: Text(
          isEdit ? 'Edit Lead' : 'New Lead',
          style: AppTypography.titleLarge.copyWith(
            color: context.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Customer Name
              _buildTextField(
                controller: _nameController,
                label: 'Customer Name *',
                hint: 'e.g. Ramesh Kumar',
                icon: Icons.person_outline_rounded,
                validator: (String? val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Customer name is required';
                  }
                  if (val.trim().length < 2) {
                    return 'Name must be at least 2 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // Mobile
              _buildTextField(
                controller: _mobileController,
                label: 'Mobile Number *',
                hint: '10-digit mobile number',
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                validator: (String? val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Mobile number is required';
                  }
                  final String digits = val.replaceAll(RegExp(r'\D'), '');
                  if (digits.length < 10) {
                    return 'Enter a valid 10-digit mobile number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // Email
              _buildTextField(
                controller: _emailController,
                label: 'Email Address (optional)',
                hint: 'customer@example.com',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                validator: (String? val) {
                  if (val != null && val.trim().isNotEmpty) {
                    final String v = val.trim();
                    if (!v.contains('@') || !v.contains('.')) {
                      return 'Enter a valid email address';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // Address
              _buildTextField(
                controller: _addressController,
                label: 'Address / Location (optional)',
                hint: 'e.g. MG Road, Bengaluru',
                icon: Icons.location_on_outlined,
              ),
              const SizedBox(height: 14),

              // Branch dropdown
              _buildDropdown<int>(
                label: 'Branch (optional)',
                value: _selectedBranchId,
                items: branches
                    .map((BranchSummary b) => DropdownMenuItem<int>(
                          value: b.id,
                          child: Text(b.name),
                        ))
                    .toList(),
                onChanged: (int? val) =>
                    setState(() => _selectedBranchId = val),
              ),
              const SizedBox(height: 14),

              // Deposit Scheme dropdown
              _buildDropdown<int>(
                label: 'Interested Scheme',
                value: _selectedSchemeId,
                items: schemes
                    .map((DepositSchemeSummary s) => DropdownMenuItem<int>(
                          value: s.id,
                          child: Text('${s.name} (${s.code})'),
                        ))
                    .toList(),
                onChanged: (int? val) =>
                    setState(() => _selectedSchemeId = val),
              ),
              const SizedBox(height: 14),

              // Expected Deposit Amount
              _buildTextField(
                controller: _amountController,
                label: 'Expected Deposit Amount (₹)',
                hint: 'e.g. 50000',
                icon: Icons.currency_rupee_rounded,
                keyboardType: TextInputType.number,
                validator: (String? val) {
                  if (val != null && val.trim().isNotEmpty) {
                    final double? amt = double.tryParse(val.trim());
                    if (amt == null || amt < 0) {
                      return 'Enter a valid positive amount';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // Status dropdown
              _buildDropdown<LeadStatus>(
                label: 'Status',
                value: _selectedStatus,
                items: LeadStatus.values
                    .map((LeadStatus s) => DropdownMenuItem<LeadStatus>(
                          value: s,
                          child: Row(
                            children: <Widget>[
                              Icon(s.icon, size: 16, color: s.color),
                              const SizedBox(width: 8),
                              Text(s.label),
                            ],
                          ),
                        ))
                    .toList(),
                onChanged: (LeadStatus? val) {
                  if (val != null) setState(() => _selectedStatus = val);
                },
              ),
              const SizedBox(height: 14),

              // Follow up date picker
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Follow-up Date',
                    style: TextStyle(
                      color: context.textSecondary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: () async {
                      final DateTime now = DateTime.now();
                      final DateTime? picked = await showDatePicker(
                        context: context,
                        initialDate: _selectedFollowUpDate ?? now,
                        firstDate: now.subtract(const Duration(days: 30)),
                        lastDate: now.add(const Duration(days: 365)),
                      );
                      if (picked != null) {
                        setState(() => _selectedFollowUpDate = picked);
                      }
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 14),
                      decoration: BoxDecoration(
                        color: context.cardBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: context.cardBorderColor),
                      ),
                      child: Row(
                        children: <Widget>[
                          Icon(Icons.calendar_today_rounded,
                              size: 18, color: context.primaryColor),
                          const SizedBox(width: 10),
                          Text(
                            _selectedFollowUpDate != null
                                ? DatePeriodUtils.formatDate(
                                    _selectedFollowUpDate!)
                                : 'Select follow-up date',
                            style: TextStyle(
                              color: _selectedFollowUpDate != null
                                  ? context.textPrimary
                                  : context.textMuted,
                              fontSize: 14,
                            ),
                          ),
                          const Spacer(),
                          if (_selectedFollowUpDate != null)
                            IconButton(
                              icon: Icon(Icons.clear,
                                  size: 16, color: context.textSecondary),
                              onPressed: () => setState(
                                  () => _selectedFollowUpDate = null),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Notes
              _buildTextField(
                controller: _notesController,
                label: 'Notes / Remarks',
                hint: 'Add interaction notes or customer requirements...',
                icon: Icons.notes_rounded,
                maxLines: 3,
              ),
              const SizedBox(height: 24),

              // Submit button
              ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.primaryColor,
                  foregroundColor: AppColors.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.onPrimary,
                        ),
                      )
                    : Text(
                        isEdit ? 'Save Changes' : 'Create Lead',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    IconData? icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: TextStyle(
            color: context.textSecondary,
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          validator: validator,
          style: TextStyle(color: context.textPrimary, fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: context.textMuted, fontSize: 14),
            prefixIcon: icon != null
                ? Icon(icon, color: context.textSecondary, size: 18)
                : null,
            filled: true,
            fillColor: context.cardBg,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: context.cardBorderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: context.cardBorderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: context.primaryColor),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown<T>({
    required String label,
    required T? value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: TextStyle(
            color: context.textSecondary,
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<T>(
          initialValue: value,
          items: items,
          onChanged: onChanged,
          dropdownColor: context.cardBg,
          style: TextStyle(color: context.textPrimary, fontSize: 14),
          decoration: InputDecoration(
            filled: true,
            fillColor: context.cardBg,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: context.cardBorderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: context.cardBorderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: context.primaryColor),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final double amount = double.tryParse(_amountController.text.trim()) ?? 0.0;
    final LeadFormInput input = LeadFormInput(
      name: _nameController.text.trim(),
      mobile: _mobileController.text.trim(),
      email: _emailController.text.trim().isNotEmpty
          ? _emailController.text.trim()
          : null,
      address: _addressController.text.trim().isNotEmpty
          ? _addressController.text.trim()
          : null,
      branchId: _selectedBranchId,
      interestedSchemeId: _selectedSchemeId,
      expectedAmount: amount,
      status: _selectedStatus,
      followUpDate: _selectedFollowUpDate,
      notes: _notesController.text.trim().isNotEmpty
          ? _notesController.text.trim()
          : null,
    );

    try {
      if (widget.leadId != null) {
        await ref
            .read(leadMutationNotifierProvider.notifier)
            .updateLead(widget.leadId!, input);
      } else {
        await ref
            .read(leadMutationNotifierProvider.notifier)
            .createLead(input);
      }

      if (mounted) {
        context.safePop(RouteNames.leads);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.leadId != null
                  ? 'Lead updated successfully'
                  : 'Lead created successfully',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Submission failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
