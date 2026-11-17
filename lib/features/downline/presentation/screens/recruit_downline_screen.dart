import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/app_typography.dart';
import 'package:multicred_agent/core/theme/theme_context.dart';
import 'package:multicred_agent/core/utils/date_period_utils.dart';
import 'package:multicred_agent/core/utils/image_upload_helper.dart';
import 'package:multicred_agent/core/utils/nav_extensions.dart';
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
  bool _isSuggestingId = false;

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
      backgroundColor: context.scaffoldBg,
      appBar: AppBar(
        backgroundColor: context.cardBg,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.safePop(RouteNames.downline),
        ),
        title: Text(
          'Recruit Agent',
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
              // Profile Photo upload section
              Center(
                child: Stack(
                  children: <Widget>[
                    CircleAvatar(
                      radius: 46,
                      backgroundColor:
                          context.primaryColor.withValues(alpha: 0.15),
                      backgroundImage: _profileImage != null
                          ? FileImage(File(_profileImage!.path))
                          : null,
                      child: _profileImage == null
                          ? Icon(
                              Icons.person_add_rounded,
                              size: 44,
                              color: context.primaryColor,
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
                          decoration: BoxDecoration(
                            color: context.primaryColor,
                            shape: BoxShape.circle,
                            border: Border.all(color: context.cardBg, width: 2),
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
                icon: Icons.person_outline_rounded,
                validator: (String? val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Full name is required';
                  }
                  if (val.trim().length < 2) {
                    return 'Name must be at least 2 characters';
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
                icon: Icons.badge_outlined,
                suffix: _isSuggestingId
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : IconButton(
                        icon: Icon(Icons.auto_fix_high_rounded,
                            color: context.primaryColor, size: 20),
                        tooltip: 'Generate ID Suggestion',
                        onPressed: () async {
                          setState(() => _isSuggestingId = true);
                          try {
                            final String name = _nameController.text.trim();
                            final String id = await ref
                                .read(downlineRepositoryProvider)
                                .suggestAgentId(
                                  name: name.isEmpty ? 'Agent' : name,
                                  joiningDate: _joiningDate,
                                );
                            if (mounted) {
                              setState(() => _agentIdController.text = id);
                            }
                          } finally {
                            if (mounted) setState(() => _isSuggestingId = false);
                          }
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
                icon: Icons.phone_outlined,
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
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                validator: (String? val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Email address is required';
                  }
                  final String v = val.trim();
                  if (!v.contains('@') || !v.contains('.')) {
                    return 'Enter a valid email address';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // Password
              _buildField(
                controller: _passwordController,
                label: 'Login Password (optional, min 6 chars)',
                hint: 'Leave blank to generate temporary password',
                icon: Icons.lock_outline_rounded,
                obscureText: true,
                validator: (String? val) {
                  if (val != null && val.isNotEmpty && val.length < 6) {
                    return 'Password must be at least 6 characters';
                  }
                  return null;
                },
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
                  Text(
                    'Joining Date',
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
                            DatePeriodUtils.formatDate(_joiningDate),
                            style: TextStyle(
                              color: context.textPrimary,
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
                icon: Icons.location_city_rounded,
              ),
              const SizedBox(height: 14),

              // Address
              _buildField(
                controller: _addressController,
                label: 'Full Address (optional)',
                hint: 'Street, door no...',
                icon: Icons.home_outlined,
                maxLines: 2,
              ),
              const SizedBox(height: 14),

              // Send Welcome Email checkbox
              CheckboxListTile(
                value: _sendWelcomeEmail,
                contentPadding: EdgeInsets.zero,
                activeColor: context.primaryColor,
                checkColor: AppColors.onPrimary,
                title: Text(
                  'Send welcome email with login credentials',
                  style: TextStyle(
                    color: context.textPrimary,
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
    IconData? icon,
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
          obscureText: obscureText,
          maxLines: maxLines,
          validator: validator,
          onChanged: onChanged,
          style: TextStyle(color: context.textPrimary, fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: context.textMuted, fontSize: 14),
            prefixIcon: icon != null
                ? Icon(icon, color: context.textSecondary, size: 18)
                : null,
            suffixIcon: suffix,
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
    String? Function(T?)? validator,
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
          validator: validator,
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
        context.safePop(RouteNames.downline);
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
