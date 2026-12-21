import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:multicred_agent/core/localization/app_localizations.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/utils/nav_extensions.dart';
import 'package:multicred_agent/core/utils/responsive_layout.dart';
import 'package:multicred_agent/features/support/data/models/support_ticket_model.dart';
import 'package:multicred_agent/features/support/data/repositories/support_repository.dart';
import 'package:multicred_agent/features/support/providers/support_providers.dart';

/// Help & Support tickets screen where agents can submit inquiries and view
/// replies from Super Admin.
class SupportTicketsScreen extends ConsumerWidget {
  const SupportTicketsScreen({super.key});

  Future<void> _openCreateTicketSheet(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final SupportTicket? created = await showModalBottomSheet<SupportTicket>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: isDark ? const Color(0xFF101815) : AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext ctx) => const _CreateSupportTicketSheet(),
    );

    if (created != null && context.mounted) {
      ref.invalidate(supportTicketsProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Ticket ${created.ticketNumber} submitted.'),
          backgroundColor: AppColors.ink,
        ),
      );
      context.push(RouteNames.supportTicketOf(created.id));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color cardBg = isDark ? const Color(0xFF101815) : AppColors.surface;
    final Color cardBorder =
        isDark ? const Color(0xFF1C2722) : AppColors.border;
    final Color primaryText = isDark ? Colors.white : AppColors.ink;
    final Color mutedText =
        isDark ? const Color(0xFF9AA8A2) : AppColors.muted;

    final String activeStatus = ref.watch(supportStatusFilterProvider);
    final AsyncValue<SupportTicketListResponse> ticketsAsync =
        ref.watch(supportTicketsProvider);

    final bool canPop = context.canPop();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: canPop
            ? Padding(
                padding: const EdgeInsets.only(left: 12),
                child: Container(
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: cardBorder),
                  ),
                  child: IconButton(
                    icon: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 18,
                      color: primaryText,
                    ),
                    onPressed: () => context.safePop(RouteNames.dashboard),
                  ),
                ),
              )
            : null,
        title: Text(
          context.l10n.helpSupport,
          style: TextStyle(
            fontFamily: 'Space Grotesk',
            color: primaryText,
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: TextButton.icon(
              onPressed: () => _openCreateTicketSheet(context, ref),
              style: TextButton.styleFrom(
                backgroundColor: AppColors.ink,
                foregroundColor: AppColors.accentLime,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                shape: const StadiumBorder(),
              ),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(
                context.bi('New Ticket', 'പുതിയ ടിക്കറ്റ്'),
                style: const TextStyle(
                  fontFamily: 'Space Grotesk',
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ResponsiveLayout.constrainWidth(
          context,
          child: RefreshIndicator(
            color: AppColors.accentLime,
            onRefresh: () async {
              ref.invalidate(supportTicketsProvider);
            },
            child: ticketsAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.accentLime),
              ),
              error: (Object err, StackTrace _) => ListView(
                padding: const EdgeInsets.all(24),
                children: <Widget>[
                  const SizedBox(height: 80),
                  const Icon(Icons.error_outline_rounded,
                      size: 48, color: AppColors.danger),
                  const SizedBox(height: 12),
                  Text(
                    context.bi(
                      'Unable to load support tickets',
                      'സപ്പോർട്ട് ടിക്കറ്റുകൾ ലോഡ് ചെയ്യാനായില്ല',
                    ),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Space Grotesk',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: primaryText,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    err.toString(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      color: mutedText,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: ElevatedButton(
                      onPressed: () => ref.invalidate(supportTicketsProvider),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.ink,
                        foregroundColor: Colors.white,
                        shape: const StadiumBorder(),
                      ),
                      child: Text(context.l10n.retry),
                    ),
                  ),
                ],
              ),
              data: (SupportTicketListResponse data) {
                return ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 116),
                  children: <Widget>[
                    // Hero Support Banner
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppColors.ink,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: AppColors.accentLime,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.support_agent_rounded,
                              color: AppColors.ink,
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  context.bi(
                                    'Direct Super Admin Support',
                                    'നേരിട്ടുള്ള സൂപ്പർ അഡ്മിൻ സഹായം',
                                  ),
                                  style: const TextStyle(
                                    fontFamily: 'Space Grotesk',
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  data.summary.unreadReplies > 0
                                      ? '${data.summary.unreadReplies} ${context.bi(data.summary.unreadReplies == 1 ? 'new reply waiting for you' : 'new replies waiting for you', 'പുതിയ മറുപടി നിങ്ങളെ കാത്തിരിക്കുന്നു')}'
                                      : context.bi(
                                          'Raise a ticket for commissions, Pigmi, leads, or account help.',
                                          'കമ്മീഷൻ, പിഗ്മി, ലീഡുകൾ, അക്കൗണ്ട് സഹായം എന്നിവയ്ക്കായി ടിക്കറ്റ് നൽകുക.',
                                        ),
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 12,
                                    color: Color(0xFFB5C7BD),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Filter Chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: <Widget>[
                          _StatusFilterChip(
                            label: '${context.tr('all')} (${data.summary.total})',
                            selected: activeStatus == 'all',
                            isDark: isDark,
                            onTap: () => ref
                                .read(supportStatusFilterProvider.notifier)
                                .state = 'all',
                          ),
                          const SizedBox(width: 8),
                          _StatusFilterChip(
                            label: '${context.tr('open')} (${data.summary.open})',
                            selected: activeStatus == 'open',
                            isDark: isDark,
                            onTap: () => ref
                                .read(supportStatusFilterProvider.notifier)
                                .state = 'open',
                          ),
                          const SizedBox(width: 8),
                          _StatusFilterChip(
                            label: '${context.tr('inProgress')} (${data.summary.inProgress})',
                            selected: activeStatus == 'in_progress',
                            isDark: isDark,
                            onTap: () => ref
                                .read(supportStatusFilterProvider.notifier)
                                .state = 'in_progress',
                          ),
                          const SizedBox(width: 8),
                          _StatusFilterChip(
                            label: '${context.tr('resolved')} (${data.summary.resolved})',
                            selected: activeStatus == 'resolved',
                            isDark: isDark,
                            onTap: () => ref
                                .read(supportStatusFilterProvider.notifier)
                                .state = 'resolved',
                          ),
                          const SizedBox(width: 8),
                          _StatusFilterChip(
                            label: '${context.tr('closed')} (${data.summary.closed})',
                            selected: activeStatus == 'closed',
                            isDark: isDark,
                            onTap: () => ref
                                .read(supportStatusFilterProvider.notifier)
                                .state = 'closed',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    if (data.tickets.isEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 40),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: cardBorder),
                        ),
                        child: Column(
                          children: <Widget>[
                            Icon(
                              Icons.chat_bubble_outline_rounded,
                              size: 44,
                              color: mutedText,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              context.bi('No support tickets yet', 'സപ്പോർട്ട് ടിക്കറ്റുകളൊന്നുമില്ല'),
                              style: TextStyle(
                                fontFamily: 'Space Grotesk',
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: primaryText,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              context.bi(
                                'Tap "New Ticket" below to message Super Admin support.',
                                'സൂപ്പർ അഡ്മിൻ സഹായത്തിനായി താഴെ "പുതിയ ടിക്കറ്റ്" ടാപ്പ് ചെയ്യുക.',
                              ),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 13,
                                color: mutedText,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ...data.tickets.map((SupportTicket ticket) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _SupportTicketCard(
                            ticket: ticket,
                            isDark: isDark,
                            onTap: () async {
                              await context.push(
                                RouteNames.supportTicketOf(ticket.id),
                              );
                              ref.invalidate(supportTicketsProvider);
                            },
                          ),
                        );
                      }),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusFilterChip extends StatelessWidget {
  const _StatusFilterChip({
    required this.label,
    required this.selected,
    required this.isDark,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color bg = selected
        ? AppColors.ink
        : (isDark ? const Color(0xFF101815) : AppColors.surface);
    final Color fg = selected
        ? AppColors.accentLime
        : (isDark ? Colors.white : AppColors.ink);
    final Color border = selected
        ? AppColors.ink
        : (isDark ? const Color(0xFF1C2722) : AppColors.border);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: fg,
          ),
        ),
      ),
    );
  }
}

class _SupportTicketCard extends StatelessWidget {
  const _SupportTicketCard({
    required this.ticket,
    required this.isDark,
    required this.onTap,
  });

  final SupportTicket ticket;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color cardBg = isDark ? const Color(0xFF101815) : AppColors.surface;
    final Color cardBorder =
        isDark ? const Color(0xFF1C2722) : AppColors.border;
    final Color primaryText = isDark ? Colors.white : AppColors.ink;
    final Color mutedText =
        isDark ? const Color(0xFF9AA8A2) : AppColors.muted;

    final Color statusColor = switch (ticket.status) {
      'open' => const Color(0xFFD97706),
      'in_progress' => const Color(0xFF2563EB),
      'resolved' => const Color(0xFF16A34A),
      _ => mutedText,
    };

    final DateFormat fmt = DateFormat('dd MMM, hh:mm a');
    final DateTime displayDate = ticket.lastReplyAt ?? ticket.createdAt;

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: ticket.unreadCount > 0 ? AppColors.accentLime : cardBorder,
          width: ticket.unreadCount > 0 ? 1.5 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Text(
                      ticket.ticketNumber,
                      style: TextStyle(
                        fontFamily: 'Space Grotesk',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: mutedText,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        ticket.statusLabel,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: statusColor,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (ticket.unreadCount > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.danger,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${ticket.unreadCount} new',
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  ticket.subject,
                  style: TextStyle(
                    fontFamily: 'Space Grotesk',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: primaryText,
                  ),
                ),
                if (ticket.lastMessagePreview != null &&
                    ticket.lastMessagePreview!.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 4),
                  Text(
                    ticket.lastMessagePreview!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      color: mutedText,
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    Icon(Icons.folder_outlined, size: 14, color: mutedText),
                    const SizedBox(width: 4),
                    Text(
                      ticket.categoryLabel,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        color: mutedText,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      fmt.format(displayDate),
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        color: mutedText,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CreateSupportTicketSheet extends ConsumerStatefulWidget {
  const _CreateSupportTicketSheet();

  @override
  ConsumerState<_CreateSupportTicketSheet> createState() =>
      _CreateSupportTicketSheetState();
}

class _CreateSupportTicketSheetState
    extends ConsumerState<_CreateSupportTicketSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();

  String _category = 'general';
  String _priority = 'normal';
  bool _submitting = false;

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _submitting = true);
    try {
      final SupportTicket ticket =
          await ref.read(supportRepositoryProvider).createTicket(
                subject: _subjectController.text.trim(),
                category: _category,
                priority: _priority,
                message: _messageController.text.trim(),
              );
      if (!mounted) return;
      Navigator.of(context).pop(ticket);
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not submit ticket: $e'),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color primaryText = isDark ? Colors.white : AppColors.ink;
    final Color mutedText =
        isDark ? const Color(0xFF9AA8A2) : AppColors.muted;
    final Color inputBg = isDark ? const Color(0xFF080D0B) : AppColors.bg;
    final Color cardBorder =
        isDark ? const Color(0xFF1C2722) : AppColors.border;

    final EdgeInsets viewInsets = MediaQuery.of(context).viewInsets;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, viewInsets.bottom + 24),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: cardBorder,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'New Support Ticket',
                style: TextStyle(
                  fontFamily: 'Space Grotesk',
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: primaryText,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Your request goes directly to Super Admin support.',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  color: mutedText,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _subjectController,
                style: TextStyle(color: primaryText, fontSize: 14),
                decoration: InputDecoration(
                  labelText: 'Subject',
                  hintText: 'e.g., Commission not reflecting for FD',
                  filled: true,
                  fillColor: inputBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: cardBorder),
                  ),
                ),
                validator: (String? v) {
                  if (v == null || v.trim().length < 3) {
                    return 'Please enter a subject (at least 3 characters).';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _category,
                      isExpanded: true,
                      dropdownColor:
                          isDark ? const Color(0xFF101815) : AppColors.surface,
                      style: TextStyle(color: primaryText, fontSize: 13),
                      decoration: InputDecoration(
                        labelText: 'Category',
                        filled: true,
                        fillColor: inputBg,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: cardBorder),
                        ),
                      ),
                      items: SupportTicket.categories.entries
                          .map((MapEntry<String, String> e) =>
                              DropdownMenuItem<String>(
                                value: e.key,
                                child: Text(e.value,
                                    overflow: TextOverflow.ellipsis),
                              ))
                          .toList(),
                      onChanged: (String? v) {
                        if (v != null) setState(() => _category = v);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _priority,
                      isExpanded: true,
                      dropdownColor:
                          isDark ? const Color(0xFF101815) : AppColors.surface,
                      style: TextStyle(color: primaryText, fontSize: 13),
                      decoration: InputDecoration(
                        labelText: 'Priority',
                        filled: true,
                        fillColor: inputBg,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: cardBorder),
                        ),
                      ),
                      items: SupportTicket.priorities.entries
                          .map((MapEntry<String, String> e) =>
                              DropdownMenuItem<String>(
                                value: e.key,
                                child: Text(e.value),
                              ))
                          .toList(),
                      onChanged: (String? v) {
                        if (v != null) setState(() => _priority = v);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _messageController,
                maxLines: 4,
                style: TextStyle(color: primaryText, fontSize: 14),
                decoration: InputDecoration(
                  labelText: 'Describe your issue',
                  hintText: 'Share relevant details so we can help quickly...',
                  alignLabelWithHint: true,
                  filled: true,
                  fillColor: inputBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: cardBorder),
                  ),
                ),
                validator: (String? v) {
                  if (v == null || v.trim().length < 5) {
                    return 'Please enter at least 5 characters.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: _submitting ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.ink,
                    foregroundColor: AppColors.accentLime,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: _submitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.accentLime,
                          ),
                        )
                      : const Icon(Icons.send_rounded, size: 18),
                  label: Text(
                    _submitting ? 'Submitting...' : 'Submit Support Ticket',
                    style: const TextStyle(
                      fontFamily: 'Space Grotesk',
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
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
}
