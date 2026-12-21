/// Data models for the Agent Help & Support feature.
class SupportTicketMessage {
  const SupportTicketMessage({
    required this.id,
    required this.senderType,
    required this.senderName,
    required this.message,
    required this.isFromAdmin,
    this.readAt,
    required this.createdAt,
  });

  final int id;
  final String senderType;
  final String senderName;
  final String message;
  final bool isFromAdmin;
  final DateTime? readAt;
  final DateTime createdAt;

  factory SupportTicketMessage.fromJson(Map<String, dynamic> json) {
    final String senderType = (json['sender_type'] ?? 'agent').toString();
    return SupportTicketMessage(
      id: (json['id'] as num?)?.toInt() ?? 0,
      senderType: senderType,
      senderName: (json['sender_name'] ?? 'Support').toString(),
      message: (json['message'] ?? '').toString(),
      isFromAdmin: json['is_from_admin'] == true || senderType == 'superadmin',
      readAt: _parseDate(json['read_at']),
      createdAt: _parseDate(json['created_at']) ?? DateTime.now(),
    );
  }
}

class SupportTicket {
  const SupportTicket({
    required this.id,
    required this.ticketNumber,
    required this.subject,
    required this.category,
    required this.categoryLabel,
    required this.priority,
    required this.priorityLabel,
    required this.status,
    required this.statusLabel,
    this.lastReplyAt,
    this.lastReplyByType,
    this.lastMessagePreview,
    this.messagesCount = 0,
    this.unreadCount = 0,
    this.resolvedAt,
    this.closedAt,
    required this.createdAt,
    this.messages = const <SupportTicketMessage>[],
  });

  final int id;
  final String ticketNumber;
  final String subject;
  final String category;
  final String categoryLabel;
  final String priority;
  final String priorityLabel;
  final String status;
  final String statusLabel;
  final DateTime? lastReplyAt;
  final String? lastReplyByType;
  final String? lastMessagePreview;
  final int messagesCount;
  final int unreadCount;
  final DateTime? resolvedAt;
  final DateTime? closedAt;
  final DateTime createdAt;
  final List<SupportTicketMessage> messages;

  static const Map<String, String> categories = <String, String>{
    'general': 'General Inquiry',
    'commission': 'Commission & Payouts',
    'leads': 'Leads & Deposits',
    'pigmi': 'Pigmi Collection',
    'shares': 'Shares & Certificates',
    'account': 'Account & Profile',
    'technical': 'App / Technical Issue',
  };

  static const Map<String, String> priorities = <String, String>{
    'low': 'Low',
    'normal': 'Normal',
    'high': 'High',
    'urgent': 'Urgent',
  };

  factory SupportTicket.fromJson(Map<String, dynamic> json) {
    final String category = (json['category'] ?? 'general').toString();
    final String priority = (json['priority'] ?? 'normal').toString();
    final String status = (json['status'] ?? 'open').toString();

    final dynamic rawMessages = json['messages'];
    final List<SupportTicketMessage> parsedMessages = rawMessages is List
        ? rawMessages
            .map((dynamic item) => SupportTicketMessage.fromJson(
                Map<String, dynamic>.from(item as Map)))
            .toList()
        : <SupportTicketMessage>[];

    return SupportTicket(
      id: (json['id'] as num?)?.toInt() ?? 0,
      ticketNumber: (json['ticket_number'] ?? '').toString(),
      subject: (json['subject'] ?? '').toString(),
      category: category,
      categoryLabel:
          (json['category_label'] ?? categories[category] ?? category)
              .toString(),
      priority: priority,
      priorityLabel:
          (json['priority_label'] ?? priorities[priority] ?? priority)
              .toString(),
      status: status,
      statusLabel:
          (json['status_label'] ?? _defaultStatusLabel(status)).toString(),
      lastReplyAt: _parseDate(json['last_reply_at']),
      lastReplyByType: json['last_reply_by_type']?.toString(),
      lastMessagePreview: json['last_message_preview']?.toString(),
      messagesCount: (json['messages_count'] as num?)?.toInt() ??
          parsedMessages.length,
      unreadCount: (json['unread_count'] as num?)?.toInt() ?? 0,
      resolvedAt: _parseDate(json['resolved_at']),
      closedAt: _parseDate(json['closed_at']),
      createdAt: _parseDate(json['created_at']) ?? DateTime.now(),
      messages: parsedMessages,
    );
  }

  static String _defaultStatusLabel(String status) {
    return switch (status) {
      'open' => 'Open',
      'in_progress' => 'In Progress',
      'resolved' => 'Resolved',
      'closed' => 'Closed',
      _ => status,
    };
  }
}

class SupportTicketSummary {
  const SupportTicketSummary({
    this.total = 0,
    this.open = 0,
    this.inProgress = 0,
    this.resolved = 0,
    this.closed = 0,
    this.unreadReplies = 0,
  });

  final int total;
  final int open;
  final int inProgress;
  final int resolved;
  final int closed;
  final int unreadReplies;

  factory SupportTicketSummary.fromJson(Map<String, dynamic> json) {
    return SupportTicketSummary(
      total: (json['total'] as num?)?.toInt() ?? 0,
      open: (json['open'] as num?)?.toInt() ?? 0,
      inProgress: (json['in_progress'] as num?)?.toInt() ?? 0,
      resolved: (json['resolved'] as num?)?.toInt() ?? 0,
      closed: (json['closed'] as num?)?.toInt() ?? 0,
      unreadReplies: (json['unread_replies'] as num?)?.toInt() ?? 0,
    );
  }
}

class SupportTicketListResponse {
  const SupportTicketListResponse({
    required this.tickets,
    required this.summary,
  });

  final List<SupportTicket> tickets;
  final SupportTicketSummary summary;
}

DateTime? _parseDate(dynamic raw) {
  if (raw == null) return null;
  if (raw is DateTime) return raw;
  return DateTime.tryParse(raw.toString())?.toLocal();
}
