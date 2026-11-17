import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/app_typography.dart';
import 'package:multicred_agent/core/utils/date_period_utils.dart';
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
      leadAsync.whenData(_populateFromLead);
    }

    final List<BranchSummary> branches = ref.watch(branchesProvider);
    final List<DepositSchemeSummary> schemes =
        ref.watch(depositSchemesProvider);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        title: Text(
          isEdit ? 'Edit Lead' : 'New Lead',
          style: AppTypography.titleLarge,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Name
              _buildTextField(
                controller: _nameController,
                label: 'Customer Name *',
                hint: 'e.g. Ramesh Kumar',
                validator: (String? val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Customer name is required';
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
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 14),

              // Address
              _buildTextField(
                controller: _addressController,
                label: 'Address / Location (optional)',
                hint: 'e.g. MG Road, Bengaluru',
              ),
              const SizedBox(height: 14),

              // Branch dropdown
              _buildDropdown<int>(
                label: 'Branch',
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
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 14),

              // Status dropdown
              _buildDropdown<LeadStatus>(
                label: 'Status',
                value: _selectedStatus,
                items: LeadStatus.values
                    .map((LeadStatus s) => DropdownMenuItem<LeadStatus>(
                          value: s,
                          child: Text(s.label),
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
                  const Text(
                    'Follow-up Date',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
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
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Row(
                        children: <Widget>[
                          const Icon(Icons.calendar_today_rounded,
                              size: 18, color: AppColors.primary),
                          const SizedBox(width: 10),
                          Text(
                            _selectedFollowUpDate != null
                                ? DatePeriodUtils.formatDate(
                                    _selectedFollowUpDate!)
                                : 'Select date',
                            style: TextStyle(
                              color: _selectedFollowUpDate != null
                                  ? AppColors.textPrimary
                                  : AppColors.textMuted,
                              fontSize: 14,
                            ),
                          ),
                          const Spacer(),
                          if (_selectedFollowUpDate != null)
                            IconButton(
                              icon: const Icon(Icons.clear,
                                  size: 16, color: AppColors.textSecondary),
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
                hint: 'Add interaction notes...',
                maxLines: 3,
              ),
              const SizedBox(height: 24),

              // Submit button
              ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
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
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          validator: validator,
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle:
                const TextStyle(color: AppColors.textMuted, fontSize: 14),
            filled: true,
            fillColor: AppColors.surface,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.cardBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.cardBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.primary),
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
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<T>(
          initialValue: value,
          items: items,
          onChanged: onChanged,
          dropdownColor: AppColors.surfaceElevated,
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.surface,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.cardBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.cardBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.primary),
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
        context.pop();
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
