import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/app_typography.dart';
import 'package:multicred_agent/core/utils/date_period_utils.dart';
import 'package:multicred_agent/core/utils/image_upload_helper.dart';
import 'package:multicred_agent/features/downline/data/models/recruit_agent_request.dart';
import 'package:multicred_agent/features/downline/data/repositories/downline_repository.dart';
import 'package:multicred_agent/features/downline/providers/downline_provider.dart';
import 'package:multicred_agent/features/lookups/data/models/agent_rank_model.dart';
import 'package:multicred_agent/features/lookups/data/models/branch_model.dart';
import 'package:multicred_agent/features/lookups/providers/lookups_provider.dart';

class RecruitDownlineScreen extends ConsumerStatefulWidget {
  const RecruitDownlineScreen({super.key});

  @override
  ConsumerState<RecruitDownlineScreen> createState() =>
      _RecruitDownlineScreenState();
}

class _RecruitDownlineScreenState extends ConsumerState<RecruitDownlineScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _agentIdController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _passwordController;
  late final TextEditingController _placeController;
  late final TextEditingController _addressController;

  int? _selectedRankId;
  int? _selectedBranchId;
  DateTime _joiningDate = DateTime.now();
  bool _sendWelcomeEmail = true;
  XFile? _profileImage;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _agentIdController = TextEditingController();
    _emailController = TextEditingController();
    _phoneController = TextEditingController();
    _passwordController = TextEditingController();
    _placeController = TextEditingController();
    _addressController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _agentIdController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _placeController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _suggestIdIfNeeded() async {
    final String name = _nameController.text.trim();
    if (name.isNotEmpty && _agentIdController.text.isEmpty) {
      try {
        final String id = await ref
            .read(downlineRepositoryProvider)
            .suggestAgentId(name: name, joiningDate: _joiningDate);
        if (mounted && _agentIdController.text.isEmpty) {
          setState(() {
            _agentIdController.text = id;
          });
        }
      } catch (_) {}
    }
  }

  Future<void> _pickPhoto() async {
    try {
      final XFile? file = await ImageUploadHelper.pickValidatedSquareImage();
      if (file != null) {
        setState(() => _profileImage = file);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<AgentRankSummary> assignableRanks =
        ref.watch(assignableRanksProvider);
    final List<BranchSummary> branches = ref.watch(branchesProvider);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        title: Text('Recruit Agent', style: AppTypography.titleLarge),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Profile Photo upload section
              Center(
                child: Stack(
                  children: <Widget>[
                    CircleAvatar(
                      radius: 44,
                      backgroundColor:
                          AppColors.primary.withValues(alpha: 0.15),
                      backgroundImage: _profileImage != null
                          ? FileImage(File(_profileImage!.path))
                          : null,
                      child: _profileImage == null
                          ? const Icon(
                              Icons.person_add_rounded,
                              size: 44,
                              color: AppColors.primary,
                            )
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: InkWell(
                        onTap: _pickPhoto,
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.camera_alt_rounded,
                            size: 16,
                            color: AppColors.onPrimary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Full Name
              _buildField(
                controller: _nameController,
                label: 'Full Name *',
                hint: 'e.g. Anand Sharma',
                validator: (String? val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Full name is required';
                  }
                  return null;
                },
                onChanged: (_) => _suggestIdIfNeeded(),
              ),
              const SizedBox(height: 14),

              // Agent ID
              _buildField(
                controller: _agentIdController,
                label: 'Agent ID / Code *',
                hint: 'e.g. MC-261101',
                suffix: IconButton(
                  icon: const Icon(Icons.refresh_rounded,
                      color: AppColors.primary, size: 20),
                  onPressed: () async {
                    final String name = _nameController.text.trim();
                    final String id = await ref
                        .read(downlineRepositoryProvider)
                        .suggestAgentId(
                          name: name.isEmpty ? 'Agent' : name,
                          joiningDate: _joiningDate,
                        );
                    if (mounted) setState(() => _agentIdController.text = id);
                  },
                ),
                validator: (String? val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Agent ID is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // Phone
              _buildField(
                controller: _phoneController,
                label: 'Mobile Phone *',
                hint: '10-digit mobile number',
                keyboardType: TextInputType.phone,
                validator: (String? val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Phone number is required';
                  }
                  final String digits = val.replaceAll(RegExp(r'\D'), '');
                  if (digits.length < 10) {
                    return 'Enter a valid 10-digit phone number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // Email
              _buildField(
                controller: _emailController,
                label: 'Email Address *',
                hint: 'agent@example.com',
                keyboardType: TextInputType.emailAddress,
                validator: (String? val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Email address is required';
                  }
                  if (!val.contains('@')) return 'Enter a valid email address';
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // Password
              _buildField(
                controller: _passwordController,
                label: 'Login Password (optional, min 6 chars)',
                hint: 'Leave blank to generate temporary password',
                obscureText: true,
              ),
              const SizedBox(height: 14),

              // Rank dropdown
              _buildDropdown<int>(
                label: 'Assigned Rank *',
                value: _selectedRankId,
                items: assignableRanks
                    .map((AgentRankSummary r) => DropdownMenuItem<int>(
                          value: r.id,
                          child: Text('${r.name} (L${r.level})'),
                        ))
                    .toList(),
                onChanged: (int? val) => setState(() => _selectedRankId = val),
                validator: (int? val) {
                  if (val == null) return 'Please select an agent rank';
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // Branch dropdown
              _buildDropdown<int>(
                label: 'Branch (Leave blank for Free Field)',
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

              // Joining Date
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text(
                    'Joining Date',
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
                        initialDate: _joiningDate,
                        firstDate: now.subtract(const Duration(days: 365)),
                        lastDate: now.add(const Duration(days: 30)),
                      );
                      if (picked != null) {
                        setState(() => _joiningDate = picked);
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
                            DatePeriodUtils.formatDate(_joiningDate),
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Place
              _buildField(
                controller: _placeController,
                label: 'City / Town / Place (optional)',
                hint: 'e.g. Mysore',
              ),
              const SizedBox(height: 14),

              // Address
              _buildField(
                controller: _addressController,
                label: 'Full Address (optional)',
                hint: 'Street, door no...',
                maxLines: 2,
              ),
              const SizedBox(height: 14),

              // Send Welcome Email checkbox
              CheckboxListTile(
                value: _sendWelcomeEmail,
                contentPadding: EdgeInsets.zero,
                activeColor: AppColors.primary,
                checkColor: AppColors.onPrimary,
                title: const Text(
                  'Send welcome email with login credentials',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                  ),
                ),
                onChanged: (bool? val) {
                  setState(() => _sendWelcomeEmail = val ?? true);
                },
              ),
              const SizedBox(height: 24),

              // Submit Button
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
                    : const Text(
                        'Onboard Downline Agent',
                        style: TextStyle(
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

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    int maxLines = 1,
    Widget? suffix,
    String? Function(String?)? validator,
    ValueChanged<String>? onChanged,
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
          obscureText: obscureText,
          maxLines: maxLines,
          validator: validator,
          onChanged: onChanged,
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle:
                const TextStyle(color: AppColors.textMuted, fontSize: 14),
            suffixIcon: suffix,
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
    String? Function(T?)? validator,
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
          validator: validator,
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

    final RecruitAgentRequest request = RecruitAgentRequest(
      name: _nameController.text.trim(),
      agentId: _agentIdController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      password: _passwordController.text.trim().isNotEmpty
          ? _passwordController.text.trim()
          : null,
      rankId: _selectedRankId!,
      branchId: _selectedBranchId,
      joiningDate: _joiningDate,
      place: _placeController.text.trim().isNotEmpty
          ? _placeController.text.trim()
          : null,
      address: _addressController.text.trim().isNotEmpty
          ? _addressController.text.trim()
          : null,
      profileImagePath: _profileImage?.path,
      sendWelcomeEmail: _sendWelcomeEmail,
    );

    try {
      await ref
          .read(recruitMutationNotifierProvider.notifier)
          .recruit(request);
      if (mounted) {
        context.pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Agent onboarded successfully! Status: PENDING'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Onboarding failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
