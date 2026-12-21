import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/theme_context.dart';
import 'package:multicred_agent/core/utils/image_upload_helper.dart';
import 'package:multicred_agent/core/utils/nav_extensions.dart';
import 'package:multicred_agent/core/utils/responsive_layout.dart';
import 'package:multicred_agent/features/auth/data/models/agent_user_model.dart';
import 'package:multicred_agent/features/auth/providers/auth_notifier.dart';
import 'package:multicred_agent/features/downline/data/models/recruit_agent_request.dart';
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
  final DateTime _joiningDate = DateTime.now();
  final bool _sendWelcomeEmail = true;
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

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isLoading = true);

    try {
      final AgentUser? currentAgent = ref.read(authNotifierProvider).valueOrNull;

      final req = RecruitAgentRequest(
        agentId: _agentIdController.text.trim().isNotEmpty
            ? _agentIdController.text.trim()
            : 'AG-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        password: _passwordController.text,
        rankId: _selectedRankId ?? 1,
        branchId: _selectedBranchId ?? currentAgent?.branch?.id ?? 1,
        place: _placeController.text.trim().isEmpty
            ? null
            : _placeController.text.trim(),
        address: _addressController.text.trim().isEmpty
            ? null
            : _addressController.text.trim(),
        joiningDate: _joiningDate,
        profileImagePath: _profileImage?.path,
        sendWelcomeEmail: _sendWelcomeEmail,
      );

      await ref.read(recruitMutationNotifierProvider.notifier).recruit(req);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Agent recruited successfully!'),
          backgroundColor: AppColors.ink,
        ),
      );
      context.safePop(RouteNames.downline);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed: $e'),
          backgroundColor: AppColors.danger,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<AgentRankSummary> ranks = ref.watch(assignableRanksProvider);
    final List<BranchSummary> branches = ref.watch(branchesProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: context.textPrimary),
          onPressed: () => context.safePop(RouteNames.downline),
        ),
        title: Text(
          'Recruit Downline Agent',
          style: TextStyle(
            fontFamily: 'Space Grotesk',
            color: context.textPrimary,
            fontWeight: FontWeight.w700,
            fontSize: 17,
          ),
        ),
      ),
      body: ResponsiveLayout.constrainWidth(
        context,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Profile Photo Picker
              Center(
                child: Column(
                  children: <Widget>[
                    GestureDetector(
                      onTap: _pickPhoto,
                      child: Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: context.cardBg,
                          shape: BoxShape.circle,
                          border: Border.all(color: context.cardBorderColor, width: 1.5),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: _profileImage != null
                            ? Image.file(
                                File(_profileImage!.path),
                                fit: BoxFit.cover,
                              )
                            : const Icon(Icons.add_a_photo_outlined,
                                color: AppColors.ink, size: 24),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Profile Photo (optional)',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        color: AppColors.muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              _buildField(
                controller: _nameController,
                label: 'Full Name *',
                hint: 'e.g. Anil Kumar',
                icon: Icons.person_outline_rounded,
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Name is required'
                    : null,
              ),
              const SizedBox(height: 14),

              _buildField(
                controller: _emailController,
                label: 'Email Address *',
                hint: 'agent@example.com',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                validator: (v) => (v == null || !v.contains('@'))
                    ? 'Valid email is required'
                    : null,
              ),
              const SizedBox(height: 14),

              _buildField(
                controller: _phoneController,
                label: 'Phone Number *',
                hint: '10-digit mobile number',
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                validator: (v) => (v == null || v.trim().length < 10)
                    ? 'Valid phone number is required'
                    : null,
              ),
              const SizedBox(height: 14),

              _buildField(
                controller: _passwordController,
                label: 'Initial Password *',
                hint: 'At least 8 characters',
                icon: Icons.lock_outline_rounded,
                validator: (v) => (v == null || v.length < 8)
                    ? 'Password must be at least 8 characters'
                    : null,
              ),
              const SizedBox(height: 14),

              _buildDropdown<int>(
                label: 'Agent Rank',
                value: _selectedRankId,
                items: ranks
                    .map((r) => DropdownMenuItem<int>(
                          value: r.id,
                          child: Text(r.name),
                        ))
                    .toList(),
                onChanged: (val) => setState(() => _selectedRankId = val),
              ),
              const SizedBox(height: 14),

              _buildDropdown<int>(
                label: 'Branch',
                value: _selectedBranchId,
                items: branches
                    .map((b) => DropdownMenuItem<int>(
                          value: b.id,
                          child: Text(b.name),
                        ))
                    .toList(),
                onChanged: (val) => setState(() => _selectedBranchId = val),
              ),
              const SizedBox(height: 14),

              _buildField(
                controller: _placeController,
                label: 'Place / City (optional)',
                hint: 'e.g. Bengaluru',
                icon: Icons.location_city_outlined,
              ),
              const SizedBox(height: 14),

              _buildField(
                controller: _addressController,
                label: 'Address (optional)',
                hint: 'Full residential address',
                icon: Icons.home_outlined,
                maxLines: 2,
              ),
              const SizedBox(height: 20),

              // Submit Button
              SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accentLime,
                    foregroundColor: AppColors.ink,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18), // 18 buttons
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.ink,
                          ),
                        )
                      : const Text(
                          'Recruit Agent',
                          style: TextStyle(
                            fontFamily: 'Space Grotesk',
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: AppColors.ink,
                          ),
                        ),
                ),
              ),
            ],
          ),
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
            color: context.textMuted,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          validator: validator,
          style: TextStyle(
            fontFamily: 'Inter',
            color: context.textPrimary,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              fontFamily: 'Inter',
              color: context.textMuted,
              fontSize: 13,
            ),
            prefixIcon: icon != null
                ? Icon(icon, color: context.textPrimary, size: 18)
                : null,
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
            fontFamily: 'Inter',
            color: context.textMuted,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<T>(
          initialValue: value,
          items: items,
          onChanged: onChanged,
          dropdownColor: context.cardBg,
          style: TextStyle(
            fontFamily: 'Inter',
            color: context.textPrimary,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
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
          ),
        ),
      ],
    );
  }
}
