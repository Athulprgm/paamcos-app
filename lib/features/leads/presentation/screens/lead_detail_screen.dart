import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:multicred_agent/core/errors/app_exception.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/theme_context.dart';
import 'package:multicred_agent/core/utils/nav_extensions.dart';
import 'package:multicred_agent/core/utils/responsive_layout.dart';
import 'package:multicred_agent/core/utils/url_launcher_helper.dart';
import 'package:multicred_agent/core/widgets/app_shimmer.dart';
import 'package:multicred_agent/core/widgets/error_retry_view.dart';
import 'package:multicred_agent/features/leads/data/models/lead_model.dart';
import 'package:multicred_agent/features/leads/providers/leads_provider.dart';

class LeadDetailScreen extends ConsumerWidget {
  const LeadDetailScreen({super.key, required this.leadId});

  final int leadId;

  void _showUpdateStatusModal(BuildContext context, WidgetRef ref, LeadModel lead) {
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: context.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: _UpdateStatusSheetContent(lead: lead),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<LeadModel> leadAsync =
        ref.watch(leadDetailProvider(leadId));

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
          'Lead',
          style: TextStyle(
            fontFamily: 'Space Grotesk',
            color: context.textPrimary,
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
        actions: <Widget>[
          leadAsync.maybeWhen(
            data: (LeadModel lead) => Container(
              margin: const EdgeInsets.only(right: 16),
              decoration: BoxDecoration(
                color: context.cardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: context.cardBorderColor),
              ),
              child: IconButton(
                icon: Icon(Icons.edit_outlined,
                    size: 20, color: context.textPrimary),
                tooltip: 'Edit Lead',
                onPressed: () => context.push(RouteNames.leadEditOf(lead.id)),
              ),
            ),
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
      body: leadAsync.when(
        loading: () => const DetailPageSkeleton(),
        error: (Object err, _) => ErrorRetryView(
          title: 'Unable to load lead details',
          error: err,
          onRetry: () => ref.refresh(leadDetailProvider(leadId)),
        ),
        data: (LeadModel lead) {
          final String addedDate = DateFormat('d MMM yyyy').format(lead.createdAt);

          return ResponsiveLayout.constrainWidth(
            context,
            child: Column(
            children: <Widget>[
              Expanded(
                child: RefreshIndicator(
                  color: AppColors.ink,
                  backgroundColor: AppColors.accentLime,
                  onRefresh: () async => ref.refresh(leadDetailProvider(leadId)),
                  child: ListView(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                    children: <Widget>[
                      // Card 1: Avatar, Name, Mobile, Badge & Buttons
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: context.cardBg,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: context.cardBorderColor, width: 1),
                        ),
                        child: Column(
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Container(
                                  width: 60,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    color: context.isDark ? const Color(0xFF1C2722) : const Color(0xFFEBE6D9),
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    lead.initials.isNotEmpty
                                        ? lead.initials
                                        : 'MJ',
                                    style: TextStyle(
                                      fontFamily: 'Space Grotesk',
                                      color: context.isDark ? AppColors.accentLime : AppColors.ink,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 20,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        lead.name,
                                        style: TextStyle(
                                          fontFamily: 'Space Grotesk',
                                          fontWeight: FontWeight.w700,
                                          color: context.textPrimary,
                                          fontSize: 20,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        lead.mobile,
                                        style: TextStyle(
                                          fontFamily: 'Inter',
                                          color: context.textMuted,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.accentLime,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    lead.status.label,
                                    style: const TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.ink,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            // Action buttons row (Call & WhatsApp)
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: () =>
                                        UrlLauncherHelper.call(lead.mobile),
                                    style: OutlinedButton.styleFrom(
                                      backgroundColor: AppColors.surface,
                                      foregroundColor: AppColors.ink,
                                      side: const BorderSide(
                                          color: AppColors.ink, width: 1),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 12),
                                    ),
                                    child: const Text(
                                      'Call',
                                      style: TextStyle(
                                        fontFamily: 'Space Grotesk',
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.ink,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: () =>
                                        UrlLauncherHelper.whatsapp(lead.mobile),
                                    style: OutlinedButton.styleFrom(
                                      backgroundColor: AppColors.surface,
                                      foregroundColor: AppColors.ink,
                                      side: const BorderSide(
                                          color: AppColors.ink, width: 1),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 12),
                                    ),
                                    child: const Text(
                                      'WhatsApp',
                                      style: TextStyle(
                                        fontFamily: 'Space Grotesk',
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.ink,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Card 2: Details List (Location, Product interest, Added, Notes)
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: context.cardBg,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: context.cardBorderColor, width: 1),
                        ),
                        child: Column(
                          children: <Widget>[
                            _InfoRow(
                                label: 'Location',
                                value: lead.address ?? 'Satara'),
                            Divider(height: 24, color: context.cardBorderColor),
                            _InfoRow(
                                label: 'Product interest',
                                value: lead.interestedScheme?.name ?? '—'),
                            Divider(height: 24, color: context.cardBorderColor),
                            _InfoRow(label: 'Added', value: addedDate),
                            Divider(height: 24, color: context.cardBorderColor),
                            _InfoRow(
                                label: 'Notes',
                                value: (lead.notes?.isNotEmpty == true)
                                    ? lead.notes!
                                    : '—'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Section: Status timeline
                      Text(
                        'Status timeline',
                        style: TextStyle(
                          fontFamily: 'Space Grotesk',
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: context.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Dynamic Vertical Timeline
                      _StatusTimelineList(lead: lead),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),

              // Bottom Sticky Update Status Button
              Padding(
                padding: const EdgeInsets.all(20),
                child: SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: () => _showUpdateStatusModal(context, ref, lead),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accentLime,
                      foregroundColor: AppColors.ink,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: const Text(
                      'Update status',
                      style: TextStyle(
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
        );
      },
    ),
  );
}
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: context.textMuted,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Space Grotesk',
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: context.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _StatusTimelineList extends StatelessWidget {
  const _StatusTimelineList({required this.lead});

  final LeadModel lead;

  @override
  Widget build(BuildContext context) {
    final String createdDateStr = DateFormat('d MMM').format(lead.createdAt);
    final String followUpDateStr = lead.followUpDate != null
        ? DateFormat('d MMM').format(lead.followUpDate!)
        : '';

    final List<_TimelineItem> items = <_TimelineItem>[];

    // Current status (active stage)
    items.add(
      _TimelineItem(
        title: lead.status.label,
        date: followUpDateStr.isNotEmpty ? followUpDateStr : createdDateStr,
        isLime: true,
      ),
    );

    // Follow-up node (if followUpDate exists and status is not newLead)
    if (lead.followUpDate != null && lead.status != LeadStatus.newLead) {
      items.add(
        _TimelineItem(
          title: 'Follow-up',
          date: followUpDateStr,
          isLime: false,
        ),
      );
    }

    // Lead added node (always present)
    items.add(
      _TimelineItem(
        title: 'Lead added',
        date: createdDateStr,
        isLime: false,
      ),
    );

    return Column(
      children: List<Widget>.generate(items.length, (int i) {
        final _TimelineItem item = items[i];
        final bool isLast = i == items.length - 1;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SizedBox(
              width: 32,
              child: Column(
                children: <Widget>[
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: item.isLime
                          ? AppColors.accentLime
                          : (context.isDark ? Colors.white38 : AppColors.ink),
                      shape: BoxShape.circle,
                    ),
                    child: item.isLime
                        ? Center(
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppColors.ink,
                                shape: BoxShape.circle,
                              ),
                            ),
                          )
                        : null,
                  ),
                  if (!isLast)
                    Container(
                      width: 2,
                      height: 36,
                      color: context.isDark ? context.cardBorderColor : AppColors.ink,
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      item.title,
                      style: TextStyle(
                        fontFamily: 'Space Grotesk',
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: context.textPrimary,
                      ),
                    ),
                    Text(
                      item.date,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        color: context.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _TimelineItem {
  const _TimelineItem({
    required this.title,
    required this.date,
    required this.isLime,
  });

  final String title;
  final String date;
  final bool isLime;
}

/// Dynamic Bottom Sheet to quickly update lead status from detail screen.
class _UpdateStatusSheetContent extends ConsumerStatefulWidget {
  const _UpdateStatusSheetContent({required this.lead});

  final LeadModel lead;

  @override
  ConsumerState<_UpdateStatusSheetContent> createState() =>
      __UpdateStatusSheetContentState();
}

class __UpdateStatusSheetContentState
    extends ConsumerState<_UpdateStatusSheetContent> {
  late LeadStatus _selectedStatus;
  DateTime? _followUpDate;
  late final TextEditingController _noteController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.lead.status;
    _followUpDate = widget.lead.followUpDate;
    _noteController = TextEditingController();
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickFollowUpDate() async {
    final DateTime now = DateTime.now();
    final DateTime initial = _followUpDate ?? now;
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 3650)),
    );
    if (picked != null) {
      setState(() => _followUpDate = picked);
    }
  }

  Future<void> _submit() async {
    setState(() => _isLoading = true);
    try {
      await ref.read(leadMutationNotifierProvider.notifier).quickStatus(
            widget.lead.id,
            _selectedStatus,
            followUpDate: _followUpDate,
            note: _noteController.text.trim().isEmpty
                ? null
                : _noteController.text.trim(),
          );

      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lead status updated to ${_selectedStatus.label}'),
          backgroundColor: AppColors.ink,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      final String errorMessage =
          e is AppException ? e.userFriendlyMessage : '$e';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Update failed: $errorMessage'),
          backgroundColor: AppColors.danger,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                'Update Lead Status',
                style: TextStyle(
                  fontFamily: 'Space Grotesk',
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: context.textPrimary,
                ),
              ),
              IconButton(
                icon: Icon(Icons.close_rounded, color: context.textMuted),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Status Selector Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: LeadStatus.values.map((LeadStatus s) {
                final bool isSelected = s == _selectedStatus;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedStatus = s),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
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
                        s.label,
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
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),

          // Follow up date selector
          GestureDetector(
            onTap: _pickFollowUpDate,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: context.cardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: context.cardBorderColor),
              ),
              child: Row(
                children: <Widget>[
                  Icon(Icons.calendar_today_rounded,
                      size: 18, color: context.textMuted),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _followUpDate != null
                          ? 'Follow-up: ${DateFormat('yyyy-MM-dd').format(_followUpDate!)}'
                          : 'Set next follow-up date (optional)',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14,
                        color: _followUpDate != null
                            ? context.textPrimary
                            : context.textMuted,
                      ),
                    ),
                  ),
                  if (_followUpDate != null)
                    GestureDetector(
                      onTap: () => setState(() => _followUpDate = null),
                      child: Icon(Icons.close_rounded,
                          size: 18, color: context.textMuted),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Optional Note input
          TextField(
            controller: _noteController,
            style: TextStyle(
              fontFamily: 'Inter',
              color: context.textPrimary,
              fontSize: 14,
            ),
            decoration: InputDecoration(
              hintText: 'Add note / remark (optional)',
              hintStyle: TextStyle(
                fontFamily: 'Inter',
                color: context.textMuted,
                fontSize: 14,
              ),
              filled: true,
              fillColor: context.cardBg,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: context.cardBorderColor),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: context.cardBorderColor),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                    color: context.isDark ? AppColors.accentLime : AppColors.ink,
                    width: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Save Button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accentLime,
                foregroundColor: AppColors.ink,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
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
                      'Save Status',
                      style: TextStyle(
                        fontFamily: 'Space Grotesk',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
