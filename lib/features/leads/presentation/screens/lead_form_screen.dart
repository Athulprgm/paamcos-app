import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multicred_agent/core/errors/app_exception.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/theme_context.dart';
import 'package:multicred_agent/core/utils/nav_extensions.dart';
import 'package:multicred_agent/core/utils/responsive_layout.dart';
import 'package:multicred_agent/core/widgets/app_shimmer.dart';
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
  late final TextEditingController _locationController;
  late final TextEditingController _expectedAmountController;
  late final TextEditingController _notesController;

  LeadStatus _selectedStatus = LeadStatus.newLead;
  int? _selectedSchemeId;
  int? _selectedBranchId;
  DateTime? _followUpDate;
  bool _isLoading = false;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _mobileController = TextEditingController();
    _emailController = TextEditingController();
    _locationController = TextEditingController();
    _expectedAmountController = TextEditingController();
    _notesController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _locationController.dispose();
    _expectedAmountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _populateFromLead(LeadModel lead) {
    if (_initialized) return;
    _initialized = true;
    _nameController.text = lead.name;
    _mobileController.text = lead.mobile;
    _emailController.text = lead.email ?? '';
    _locationController.text = lead.address ?? '';
    _expectedAmountController.text = lead.expectedAmount > 0
        ? (lead.expectedAmount == lead.expectedAmount.roundToDouble()
            ? lead.expectedAmount.toInt().toString()
            : lead.expectedAmount.toString())
        : '';
    _notesController.text = lead.notes ?? '';
    _selectedStatus = lead.status;
    _selectedSchemeId = lead.interestedScheme?.id;
    _selectedBranchId = lead.branch?.id;
    _followUpDate = lead.followUpDate;
  }

  Future<void> _pickFollowUpDate() async {
    final DateTime now = DateTime.now();
    final DateTime initial = _followUpDate ?? now;
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 3650)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.ink,
              onPrimary: Colors.white,
              surface: AppColors.surface,
              onSurface: AppColors.ink,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _followUpDate = picked);
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isLoading = true);

    try {
      final double expectedAmount =
          double.tryParse(_expectedAmountController.text.trim()) ?? 0.0;

      final input = LeadFormInput(
        name: _nameController.text.trim(),
        mobile: _mobileController.text.trim(),
        email: _emailController.text.trim().isEmpty
            ? null
            : _emailController.text.trim(),
        address: _locationController.text.trim().isEmpty
            ? null
            : _locationController.text.trim(),
        branchId: _selectedBranchId,
        interestedSchemeId: _selectedSchemeId,
        expectedAmount: expectedAmount,
        status: _selectedStatus,
        followUpDate: _followUpDate,
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
      );

      if (widget.leadId != null) {
        await ref
            .read(leadMutationNotifierProvider.notifier)
            .updateLead(widget.leadId!, input);
      } else {
        await ref
            .read(leadMutationNotifierProvider.notifier)
            .createLead(input);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.leadId != null
              ? 'Lead updated successfully.'
              : 'Lead created successfully.'),
          backgroundColor: AppColors.ink,
        ),
      );
      context.safePop(RouteNames.leads);
    } catch (e) {
      if (!mounted) return;
      final String errorMessage =
          e is AppException ? e.userFriendlyMessage : '$e';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed: $errorMessage'),
          backgroundColor: AppColors.danger,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteLead() async {
    if (widget.leadId == null) return;
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Lead'),
        content: const Text('Are you sure you want to delete this lead?'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await ref
          .read(leadMutationNotifierProvider.notifier)
          .deleteLead(widget.leadId!);
      if (!mounted) return;
      context.safePop(RouteNames.leads);
    } catch (e) {
      if (!mounted) return;
      final String errorMessage =
          e is AppException ? e.userFriendlyMessage : '$e';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Delete failed: $errorMessage'),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isEdit = widget.leadId != null;
    final List<DepositSchemeSummary> schemes = ref.watch(depositSchemesProvider);
    final List<BranchSummary> branches = ref.watch(branchesProvider);

    if (isEdit) {
      final AsyncValue<LeadModel> leadAsync =
          ref.watch(leadDetailProvider(widget.leadId!));
      if (leadAsync.isLoading && !_initialized) {
        return Scaffold(
          backgroundColor: AppColors.bg,
          appBar: AppBar(
            backgroundColor: AppColors.bg,
            title: const Text('Edit lead',
                style: TextStyle(
                    fontFamily: 'Space Grotesk',
                    fontWeight: FontWeight.w700,
                    fontSize: 20,
                    color: AppColors.ink)),
          ),
          body: const DetailPageSkeleton(),
        );
      }
      leadAsync.whenData(_populateFromLead);
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Container(
            decoration: BoxDecoration(
              color: context.cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: context.cardBorderColor),
            ),
            child: IconButton(
              icon: Icon(Icons.arrow_back_ios_new_rounded,
                  size: 18, color: context.textPrimary),
              onPressed: () => context.safePop(RouteNames.leads),
            ),
          ),
        ),
        title: Text(
          isEdit ? 'Edit lead' : 'New lead',
          style: TextStyle(
            fontFamily: 'Space Grotesk',
            color: context.textPrimary,
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
      ),
      body: SafeArea(
        child: ResponsiveLayout.constrainWidth(
          context,
          child: Column(
          children: <Widget>[
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      _buildFormField(
                        controller: _nameController,
                        label: 'Full name *',
                        hint: 'Enter lead full name',
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Enter full name'
                            : null,
                      ),
                      const SizedBox(height: 16),

                      _buildFormField(
                        controller: _mobileController,
                        label: 'Phone number *',
                        hint: '10-digit phone number',
                        keyboardType: TextInputType.phone,
                        validator: (v) {
                          if (v == null || v.trim().length < 10) {
                            return 'Enter a valid 10-digit phone number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      _buildFormField(
                        controller: _emailController,
                        label: 'Email address',
                        hint: 'e.g. name@example.com',
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 16),

                      _buildFormField(
                        controller: _locationController,
                        label: 'Location / Address',
                        hint: 'Village, town or address',
                      ),
                      const SizedBox(height: 16),

                      _buildFormField(
                        controller: _expectedAmountController,
                        label: 'Expected deposit amount (₹)',
                        hint: 'e.g. 50000',
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 16),

                      // Dynamic Scheme Dropdown
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Text(
                            'Product / Scheme interest',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppColors.muted,
                            ),
                          ),
                          const SizedBox(height: 6),
                          DropdownButtonFormField<int?>(
                            initialValue: _selectedSchemeId,
                            dropdownColor: context.cardBg,
                            hint: Text('Select product / scheme',
                                style: TextStyle(
                                    fontFamily: 'Inter',
                                    color: context.textMuted,
                                    fontSize: 14)),
                            icon: Icon(Icons.keyboard_arrow_down_rounded,
                                color: context.textPrimary),
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: context.cardBg,
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 14),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(18),
                                borderSide: BorderSide(color: context.cardBorderColor),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(18),
                                borderSide: BorderSide(color: context.cardBorderColor),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(18),
                                borderSide: BorderSide(
                                    color: context.isDark ? AppColors.accentLime : AppColors.ink, width: 1.5),
                              ),
                            ),
                            items: <DropdownMenuItem<int?>>[
                              DropdownMenuItem<int?>(
                                value: null,
                                child: Text('None / General Inquiry',
                                    style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 14,
                                        color: context.textMuted)),
                              ),
                              ...schemes.map((s) => DropdownMenuItem<int?>(
                                    value: s.id,
                                    child: Text('${s.name} (${s.displayType})',
                                        style: TextStyle(
                                            fontFamily: 'Inter',
                                            fontSize: 14,
                                            color: context.textPrimary)),
                                  )),
                            ],
                            onChanged: (v) => setState(() => _selectedSchemeId = v),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Dynamic Branch Dropdown
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Assigned branch *',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: context.textMuted,
                            ),
                          ),
                          const SizedBox(height: 6),
                          DropdownButtonFormField<int?>(
                            initialValue: _selectedBranchId,
                            dropdownColor: context.cardBg,
                            hint: Text('Select branch',
                                style: TextStyle(
                                    fontFamily: 'Inter',
                                    color: context.textMuted,
                                    fontSize: 14)),
                            icon: Icon(Icons.keyboard_arrow_down_rounded,
                                color: context.textPrimary),
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: context.cardBg,
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 14),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(18),
                                borderSide: BorderSide(color: context.cardBorderColor),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(18),
                                borderSide: BorderSide(color: context.cardBorderColor),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(18),
                                borderSide: BorderSide(
                                    color: context.isDark ? AppColors.accentLime : AppColors.ink, width: 1.5),
                              ),
                            ),
                            validator: (v) =>
                                v == null ? 'Please select a branch' : null,
                            items: branches
                                .map((b) => DropdownMenuItem<int?>(
                                      value: b.id,
                                      child: Text(
                                          b.code != null
                                              ? '${b.name} (${b.code})'
                                              : b.name,
                                          style: TextStyle(
                                              fontFamily: 'Inter',
                                              fontSize: 14,
                                              color: context.textPrimary)),
                                    ))
                                .toList(),
                            onChanged: (v) =>
                                setState(() => _selectedBranchId = v),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Follow-up Date Field
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Text(
                            'Next follow-up date',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppColors.muted,
                            ),
                          ),
                          const SizedBox(height: 6),
                          GestureDetector(
                            onTap: _pickFollowUpDate,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 14),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Row(
                                children: <Widget>[
                                  const Icon(Icons.calendar_today_rounded,
                                      size: 18, color: AppColors.ink),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      _followUpDate != null
                                          ? '${_followUpDate!.year}-${_followUpDate!.month.toString().padLeft(2, '0')}-${_followUpDate!.day.toString().padLeft(2, '0')}'
                                          : 'Select follow-up date',
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 14,
                                        color: _followUpDate != null
                                            ? AppColors.ink
                                            : AppColors.muted,
                                      ),
                                    ),
                                  ),
                                  if (_followUpDate != null)
                                    GestureDetector(
                                      onTap: () =>
                                          setState(() => _followUpDate = null),
                                      child: const Icon(
                                        Icons.close_rounded,
                                        size: 18,
                                        color: AppColors.muted,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      _buildFormField(
                        controller: _notesController,
                        label: 'Notes / Remarks',
                        hint: 'Add details or follow-up notes',
                        maxLines: 3,
                      ),
                      const SizedBox(height: 24),

                      // STATUS Segment Selector
                      const Text(
                        'LEAD STATUS',
                        style: TextStyle(
                          fontFamily: 'Space Grotesk',
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.muted,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: <Widget>[
                            _StatusOptionPill(
                              label: 'New',
                              isSelected: _selectedStatus == LeadStatus.newLead,
                              onTap: () => setState(() =>
                                  _selectedStatus = LeadStatus.newLead),
                            ),
                            const SizedBox(width: 8),
                            _StatusOptionPill(
                              label: 'Contacted',
                              isSelected: _selectedStatus == LeadStatus.contacted,
                              onTap: () => setState(() =>
                                  _selectedStatus = LeadStatus.contacted),
                            ),
                            const SizedBox(width: 8),
                            _StatusOptionPill(
                              label: 'Interested',
                              isSelected: _selectedStatus == LeadStatus.interested,
                              onTap: () => setState(() =>
                                  _selectedStatus = LeadStatus.interested),
                            ),
                            const SizedBox(width: 8),
                            _StatusOptionPill(
                              label: 'Converted',
                              isSelected: _selectedStatus == LeadStatus.converted,
                              onTap: () => setState(() =>
                                  _selectedStatus = LeadStatus.converted),
                            ),
                            const SizedBox(width: 8),
                            _StatusOptionPill(
                              label: 'Lost',
                              isSelected:
                                  _selectedStatus == LeadStatus.notInterested,
                              onTap: () => setState(() =>
                                  _selectedStatus = LeadStatus.notInterested),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      if (isEdit) ...<Widget>[
                        // Delete lead button
                        GestureDetector(
                          onTap: _deleteLead,
                          child: const Text(
                            'Delete lead',
                            style: TextStyle(
                              fontFamily: 'Space Grotesk',
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.danger,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ],
                  ),
                ),
              ),
            ),

            // Bottom Sticky Save Button
            Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accentLime,
                    foregroundColor: AppColors.ink,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.ink,
                          ),
                        )
                      : Text(
                          isEdit ? 'Save changes' : 'Save lead',
                          style: const TextStyle(
                            fontFamily: 'Space Grotesk',
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }

  Widget _buildFormField({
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
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: context.textMuted,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          validator: validator,
          style: TextStyle(
            fontFamily: 'Space Grotesk',
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: context.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              fontFamily: 'Inter',
              color: context.textMuted,
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
            filled: true,
            fillColor: context.cardBg,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(color: context.cardBorderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(color: context.cardBorderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(color: context.isDark ? AppColors.accentLime : AppColors.ink, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
            ),
            errorStyle: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              color: AppColors.danger,
            ),
          ),
        ),
      ],
    );
  }
}

class _StatusOptionPill extends StatelessWidget {
  const _StatusOptionPill({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? (context.isDark ? AppColors.accentLime : AppColors.ink)
              : context.cardBg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: isSelected
                ? (context.isDark ? AppColors.accentLime : AppColors.ink)
                : context.cardBorderColor,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Space Grotesk',
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: isSelected
                ? (context.isDark ? AppColors.ink : Colors.white)
                : context.textPrimary,
          ),
        ),
      ),
    );
  }
}
