import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:multicred_agent/core/localization/app_localizations.dart';
import 'package:multicred_agent/core/router/route_names.dart';
import 'package:multicred_agent/core/theme/app_colors.dart';
import 'package:multicred_agent/core/utils/nav_extensions.dart';
import 'package:multicred_agent/core/utils/responsive_layout.dart';
import 'package:multicred_agent/features/support/data/models/support_ticket_model.dart';
import 'package:multicred_agent/features/support/data/repositories/support_repository.dart';
import 'package:multicred_agent/features/support/providers/support_providers.dart';

/// Conversation view for a single Help & Support ticket where the agent can
/// view Super Admin replies and send follow-up messages.
class SupportTicketDetailScreen extends ConsumerStatefulWidget {
  const SupportTicketDetailScreen({super.key, required this.ticketId});

  final int ticketId;

  @override
  ConsumerState<SupportTicketDetailScreen> createState() =>
      _SupportTicketDetailScreenState();
}

class _SupportTicketDetailScreenState
    extends ConsumerState<SupportTicketDetailScreen> {
  final TextEditingController _replyController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _sending = false;

  @override
  void dispose() {
    _replyController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendReply() async {
    final String text = _replyController.text.trim();
    if (text.isEmpty || _sending) return;

    setState(() => _sending = true);
    try {
      await ref.read(supportRepositoryProvider).replyToTicket(
            ticketId: widget.ticketId,
            message: text,
          );
      _replyController.clear();
      ref.invalidate(supportTicketDetailProvider(widget.ticketId));
      ref.invalidate(supportTicketsProvider);

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent + 120,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
          );
        }
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to send reply: $e'),
          backgroundColor: AppColors.danger,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _sending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color cardBg = isDark ? const Color(0xFF101815) : AppColors.surface;
    final Color cardBorder =
        isDark ? const Color(0xFF1C2722) : AppColors.border;
    final Color primaryText = isDark ? Colors.white : AppColors.ink;
    final Color mutedText =
        isDark ? const Color(0xFF9AA8A2) : AppColors.muted;
    final Color inputBg = isDark ? const Color(0xFF080D0B) : AppColors.bg;

    final AsyncValue<SupportTicket> ticketAsync =
        ref.watch(supportTicketDetailProvider(widget.ticketId));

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
              onPressed: () => context.safePop(RouteNames.support),
            ),
          ),
        ),
        title: Text(
          ticketAsync.valueOrNull?.ticketNumber ??
              context.bi('Support Ticket', 'സപ്പോർട്ട് ടിക്കറ്റ്'),
          style: TextStyle(
            fontFamily: 'Space Grotesk',
            color: primaryText,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        actions: <Widget>[
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: primaryText),
            onPressed: () =>
                ref.invalidate(supportTicketDetailProvider(widget.ticketId)),
          ),
        ],
      ),
      body: SafeArea(
        child: ResponsiveLayout.constrainWidth(
          context,
          child: ticketAsync.when(
            loading: () => const Center(
              child: CircularProgressIndicator(color: AppColors.accentLime),
            ),
            error: (Object err, StackTrace _) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(Icons.error_outline_rounded,
                        size: 48, color: AppColors.danger),
                    const SizedBox(height: 12),
                    Text(
                      err.toString(),
                      textAlign: TextAlign.center,
                      style: TextStyle(color: mutedText),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => ref.invalidate(
                          supportTicketDetailProvider(widget.ticketId)),
                      child: Text(context.l10n.retry),
                    ),
                  ],
                ),
              ),
            ),
            data: (SupportTicket ticket) {
              final DateFormat fmt = DateFormat('dd MMM, hh:mm a');
              final Color statusColor = switch (ticket.status) {
                'open' => const Color(0xFFD97706),
                'in_progress' => const Color(0xFF2563EB),
                'resolved' => const Color(0xFF16A34A),
                _ => mutedText,
              };

              return Column(
                children: <Widget>[
                  // Ticket Header Summary
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: cardBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          ticket.subject,
                          style: TextStyle(
                            fontFamily: 'Space Grotesk',
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: primaryText,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: <Widget>[
                            _MetaPill(
                              label: context.l10n.localizeStatus(ticket.statusLabel),
                              bg: statusColor.withValues(alpha: 0.14),
                              fg: statusColor,
                            ),
                            _MetaPill(
                              label: ticket.categoryLabel,
                              bg: isDark
                                  ? const Color(0xFF1C2722)
                                  : const Color(0xFFEBE6D9),
                              fg: primaryText,
                            ),
                            _MetaPill(
                              label: '${ticket.priorityLabel} Priority',
                              bg: isDark
                                  ? const Color(0xFF1C2722)
                                  : const Color(0xFFF3F4F6),
                              fg: mutedText,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Conversation Thread
                  Expanded(
                    child: RefreshIndicator(
                      color: AppColors.accentLime,
                      onRefresh: () async {
                        ref.invalidate(
                            supportTicketDetailProvider(widget.ticketId));
                      },
                      child: ListView.builder(
                        controller: _scrollController,
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        itemCount: ticket.messages.length,
                        itemBuilder: (BuildContext context, int index) {
                          final SupportTicketMessage msg =
                              ticket.messages[index];
                          final bool isAdmin = msg.isFromAdmin;

                          return Align(
                            alignment: isAdmin
                                ? Alignment.centerLeft
                                : Alignment.centerRight,
                            child: Container(
                              constraints: BoxConstraints(
                                maxWidth:
                                    MediaQuery.of(context).size.width * 0.78,
                              ),
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: isAdmin ? cardBg : AppColors.ink,
                                borderRadius: BorderRadius.only(
                                  topLeft: const Radius.circular(18),
                                  topRight: const Radius.circular(18),
                                  bottomLeft:
                                      Radius.circular(isAdmin ? 4 : 18),
                                  bottomRight:
                                      Radius.circular(isAdmin ? 18 : 4),
                                ),
                                border: isAdmin
                                    ? Border.all(color: cardBorder)
                                    : null,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      if (isAdmin) ...<Widget>[
                                        const Icon(
                                          Icons.verified_user_rounded,
                                          size: 14,
                                          color: Color(0xFF16A34A),
                                        ),
                                        const SizedBox(width: 4),
                                      ],
                                      Text(
                                        isAdmin
                                            ? '${msg.senderName} • Super Admin'
                                            : 'You',
                                        style: TextStyle(
                                          fontFamily: 'Space Grotesk',
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: isAdmin
                                              ? primaryText
                                              : AppColors.accentLime,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    msg.message,
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 13.5,
                                      height: 1.4,
                                      color:
                                          isAdmin ? primaryText : Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    fmt.format(msg.createdAt),
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 10.5,
                                      color: isAdmin
                                          ? mutedText
                                          : const Color(0xFFB5C7BD),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  // Reply Composer
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                    decoration: BoxDecoration(
                      color: cardBg,
                      border: Border(top: BorderSide(color: cardBorder)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        Expanded(
                          child: TextField(
                            controller: _replyController,
                            minLines: 1,
                            maxLines: 4,
                            textInputAction: TextInputAction.newline,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 14,
                              color: primaryText,
                            ),
                            decoration: InputDecoration(
                              hintText: (ticket.status == 'resolved' ||
                                      ticket.status == 'closed')
                                  ? 'Reply to reopen ticket...'
                                  : 'Write a reply to Super Admin...',
                              hintStyle: TextStyle(
                                color: mutedText,
                                fontSize: 13,
                              ),
                              filled: true,
                              fillColor: inputBg,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(18),
                                borderSide: BorderSide(color: cardBorder),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(18),
                                borderSide: BorderSide(color: cardBorder),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        SizedBox(
                          height: 44,
                          width: 44,
                          child: ElevatedButton(
                            onPressed: _sending ? null : _sendReply,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.ink,
                              foregroundColor: AppColors.accentLime,
                              padding: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: _sending
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.accentLime,
                                    ),
                                  )
                                : const Icon(Icons.send_rounded, size: 19),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({
    required this.label,
    required this.bg,
    required this.fg,
  });

  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}
