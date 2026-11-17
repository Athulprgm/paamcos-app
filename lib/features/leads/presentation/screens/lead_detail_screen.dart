import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/theme/app_typography.dart';
import 'package:multicred_agent/core/utils/date_period_utils.dart';
import 'package:multicred_agent/core/utils/url_launcher_helper.dart';
import 'package:multicred_agent/core/widgets/error_retry_view.dart';
import 'package:multicred_agent/core/widgets/inr_text.dart';
import 'package:multicred_agent/core/widgets/status_badge.dart';
import 'package:multicred_agent/features/leads/data/models/lead_model.dart';
import 'package:multicred_agent/features/leads/providers/leads_provider.dart';

class LeadDetailScreen extends ConsumerWidget {
  const LeadDetailScreen({super.key, required this.leadId});

  final int leadId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<LeadModel> leadAsync =
        ref.watch(leadDetailProvider(leadId));

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        title: Text('Lead Details', style: AppTypography.titleLarge),
        actions: <Widget>[
          leadAsync.maybeWhen(
            data: (LeadModel lead) => IconButton(
              icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
              onPressed: () => context.push(RouteNames.leadEditOf(lead.id)),
            ),
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
      body: leadAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (Object err, _) => ErrorRetryView(
          title: 'Unable to load lead details',
          error: err,
          onRetry: () => ref.refresh(leadDetailProvider(leadId)),
        ),
        data: (LeadModel lead) {
          final DateFormat dateFmt = DateFormat('dd MMM yyyy, hh:mm a');

          return RefreshIndicator(
            color: AppColors.primary,
            backgroundColor: AppColors.surface,
            onRefresh: () async => ref.refresh(leadDetailProvider(leadId)),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                // Header card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.cardBorderLime),
                  ),
                  child: Column(
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          CircleAvatar(
                            radius: 26,
                            backgroundColor:
                                AppColors.primary.withValues(alpha: 0.15),
                            child: Text(
                              lead.initials,
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  lead.name,
                                  style: AppTypography.titleLarge.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  lead.mobile,
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          StatusBadge.lead(lead.status),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Action buttons
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () =>
                                  UrlLauncherHelper.call(lead.mobile),
                              icon: const Icon(Icons.call_rounded, size: 18),
                              label: const Text('Call'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.primary,
                                side: const BorderSide(color: AppColors.primary),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () =>
                                  _showStatusChangeDialog(context, ref, lead),
                              icon: const Icon(Icons.sync_alt_rounded, size: 18),
                              label: const Text('Status'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: AppColors.onPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Details grid
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Text(
                        'Lead Information',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _DetailRow(
                        label: 'Interested Scheme',
                        value: lead.interestedScheme?.name ?? 'Not specified',
                      ),
                      _DetailRow(
                        label: 'Expected Deposit',
                        customValue: InrText(
                          lead.expectedAmount,
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      _DetailRow(
                        label: 'Assigned Branch',
                        value: lead.branch?.name ?? 'Not assigned',
                      ),
                      if (lead.email != null && lead.email!.isNotEmpty)
                        _DetailRow(
                          label: 'Email',
                          value: lead.email!,
                        ),
                      if (lead.address != null && lead.address!.isNotEmpty)
                        _DetailRow(
                          label: 'Address',
                          value: lead.address!,
                        ),
                      _DetailRow(
                        label: 'Follow-up Date',
                        customValue: lead.followUpDate != null
                            ? Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Text(
                                    DatePeriodUtils.formatDate(
                                        lead.followUpDate!),
                                    style: TextStyle(
                                      color: lead.isOverdue
                                          ? AppColors.danger
                                          : (lead.isDueToday
                                              ? AppColors.warning
                                              : AppColors.textPrimary),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  if (lead.isOverdue)
                                    const Text(
                                      ' (Overdue)',
                                      style: TextStyle(
                                        color: AppColors.danger,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                ],
                              )
                            : const Text(
                                'None scheduled',
                                style:
                                    TextStyle(color: AppColors.textSecondary),
                              ),
                      ),
                      _DetailRow(
                        label: 'Created On',
                        value: dateFmt.format(lead.createdAt.toLocal()),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Notes section
                if (lead.notes != null && lead.notes!.isNotEmpty) ...<Widget>[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Text(
                          'Notes & Activity',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          lead.notes!,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Converted Customer details if available
                if (lead.convertedCustomer != null) ...<Widget>[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.success),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Row(
                          children: <Widget>[
                            Icon(Icons.check_circle_rounded,
                                color: AppColors.success, size: 20),
                            SizedBox(width: 8),
                            Text(
                              'Converted Customer',
                              style: TextStyle(
                                color: AppColors.success,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        _DetailRow(
                          label: 'Customer Code',
                          value: lead.convertedCustomer!.customerCode,
                        ),
                        _DetailRow(
                          label: 'Customer Name',
                          value: lead.convertedCustomer!.name,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Delete action (if permitted)
                if (lead.canDelete)
                  OutlinedButton.icon(
                    onPressed: () => _showDeleteConfirmDialog(context, ref, lead),
                    icon: const Icon(Icons.delete_outline_rounded,
                        color: AppColors.danger),
                    label: const Text(
                      'Delete Lead',
                      style: TextStyle(color: AppColors.danger),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.danger),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showStatusChangeDialog(
      BuildContext context, WidgetRef ref, LeadModel lead) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surfaceElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Change Lead Status',
                  style: AppTypography.titleMedium,
                ),
                const SizedBox(height: 16),
                ...LeadStatus.values.map(
                  (LeadStatus s) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      s.label,
                      style: TextStyle(
                        color: s == lead.status
                            ? AppColors.primary
                            : AppColors.textPrimary,
                        fontWeight: s == lead.status
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                    trailing: s == lead.status
                        ? const Icon(Icons.check, color: AppColors.primary)
                        : null,
                    onTap: () async {
                      Navigator.pop(ctx);
                      try {
                        await ref
                            .read(leadMutationNotifierProvider.notifier)
                            .quickStatus(lead.id, s);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text('Status updated to ${s.label}')),
                          );
                        }
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Failed: $e')),
                          );
                        }
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showDeleteConfirmDialog(
      BuildContext context, WidgetRef ref, LeadModel lead) {
    showDialog<void>(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          backgroundColor: AppColors.surfaceElevated,
          title: const Text('Delete Lead?'),
          content: Text('Are you sure you want to delete "${lead.name}"?'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(ctx);
                try {
                  await ref
                      .read(leadMutationNotifierProvider.notifier)
                      .deleteLead(lead.id);
                  if (context.mounted) {
                    context.pop();
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Delete failed: $e')),
                    );
                  }
                }
              },
              child: const Text(
                'Delete',
                style: TextStyle(color: AppColors.danger),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    this.value,
    this.customValue,
  });

  final String label;
  final String? value;
  final Widget? customValue;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: customValue ??
                Text(
                  value ?? '',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
          ),
        ],
      ),
    );
  }
}
