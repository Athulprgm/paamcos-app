import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multicred_agent/core/config/app_env.dart';
import 'package:multicred_agent/core/errors/api_error_mapper.dart';
import 'package:multicred_agent/core/network/api_endpoints.dart';
import 'package:multicred_agent/core/network/dio_provider.dart';
import 'package:multicred_agent/features/support/data/models/support_ticket_model.dart';

/// Repository for Agent Help & Support ticket API endpoints.
class SupportRepository {
  SupportRepository({required this.dio, required this.ref});

  final Dio dio;
  final Ref ref;

  static final List<SupportTicket> _mockTickets = <SupportTicket>[
    SupportTicket(
      id: 1,
      ticketNumber: 'SUP-2026-0001',
      subject: 'Commission payout clarification for FD deposit',
      category: 'commission',
      categoryLabel: 'Commission & Payouts',
      priority: 'normal',
      priorityLabel: 'Normal',
      status: 'in_progress',
      statusLabel: 'In Progress',
      lastReplyAt: DateTime.now().subtract(const Duration(hours: 2)),
      lastReplyByType: 'superadmin',
      lastMessagePreview:
          'We have checked your FD commission entry. It is approved and queued for payout.',
      messagesCount: 2,
      unreadCount: 1,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      messages: <SupportTicketMessage>[
        SupportTicketMessage(
          id: 1,
          senderType: 'agent',
          senderName: 'Agent',
          message:
              'Hello Support, please confirm when my FD commission for last week will be marked payable.',
          isFromAdmin: false,
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
        ),
        SupportTicketMessage(
          id: 2,
          senderType: 'superadmin',
          senderName: 'Super Admin',
          message:
              'We have checked your FD commission entry. It is approved and queued for payout.',
          isFromAdmin: true,
          createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        ),
      ],
    ),
  ];

  Future<SupportTicketListResponse> listTickets({
    String status = 'all',
    String? search,
  }) async {
    if (AppEnv.isMockMode(ref)) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      final List<SupportTicket> filtered = _mockTickets.where((SupportTicket t) {
        final bool statusOk = status == 'all' || t.status == status;
        final String q = (search ?? '').trim().toLowerCase();
        final bool searchOk = q.isEmpty ||
            t.subject.toLowerCase().contains(q) ||
            t.ticketNumber.toLowerCase().contains(q);
        return statusOk && searchOk;
      }).toList();

      return SupportTicketListResponse(
        tickets: filtered,
        summary: SupportTicketSummary(
          total: _mockTickets.length,
          open: _mockTickets.where((SupportTicket t) => t.status == 'open').length,
          inProgress: _mockTickets
              .where((SupportTicket t) => t.status == 'in_progress')
              .length,
          resolved: _mockTickets
              .where((SupportTicket t) => t.status == 'resolved')
              .length,
          closed: _mockTickets
              .where((SupportTicket t) => t.status == 'closed')
              .length,
          unreadReplies: _mockTickets.fold<int>(
              0, (int sum, SupportTicket t) => sum + t.unreadCount),
        ),
      );
    }

    try {
      final Response<dynamic> response = await dio.get<dynamic>(
        ApiEndpoints.supportTickets,
        queryParameters: <String, dynamic>{
          if (status.isNotEmpty && status != 'all') 'status': status,
          if (search != null && search.trim().isNotEmpty)
            'search': search.trim(),
        },
      );
      final Map<String, dynamic> body =
          Map<String, dynamic>.from(response.data as Map);
      final List<dynamic> list = (body['data'] as List<dynamic>?) ?? <dynamic>[];
      final Map<String, dynamic> summaryMap = body['summary'] is Map
          ? Map<String, dynamic>.from(body['summary'] as Map)
          : <String, dynamic>{};

      return SupportTicketListResponse(
        tickets: list
            .map((dynamic item) => SupportTicket.fromJson(
                Map<String, dynamic>.from(item as Map)))
            .toList(),
        summary: SupportTicketSummary.fromJson(summaryMap),
      );
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  Future<SupportTicket> createTicket({
    required String subject,
    required String category,
    required String priority,
    required String message,
  }) async {
    if (AppEnv.isMockMode(ref)) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      final int nextId = _mockTickets.length + 1;
      final DateTime now = DateTime.now();
      final SupportTicket created = SupportTicket(
        id: nextId,
        ticketNumber: 'SUP-${now.year}-${nextId.toString().padLeft(4, '0')}',
        subject: subject.trim(),
        category: category,
        categoryLabel: SupportTicket.categories[category] ?? category,
        priority: priority,
        priorityLabel: SupportTicket.priorities[priority] ?? priority,
        status: 'open',
        statusLabel: 'Open',
        lastReplyAt: now,
        lastReplyByType: 'agent',
        lastMessagePreview: message.trim(),
        messagesCount: 1,
        unreadCount: 0,
        createdAt: now,
        messages: <SupportTicketMessage>[
          SupportTicketMessage(
            id: 1,
            senderType: 'agent',
            senderName: 'You',
            message: message.trim(),
            isFromAdmin: false,
            createdAt: now,
          ),
        ],
      );
      _mockTickets.insert(0, created);
      return created;
    }

    try {
      final Response<dynamic> response = await dio.post<dynamic>(
        ApiEndpoints.supportTickets,
        data: <String, dynamic>{
          'subject': subject.trim(),
          'category': category,
          'priority': priority,
          'message': message.trim(),
        },
      );
      final Map<String, dynamic> body =
          Map<String, dynamic>.from(response.data as Map);
      final Map<String, dynamic> payload =
          Map<String, dynamic>.from((body['data'] ?? body) as Map);
      return SupportTicket.fromJson(payload);
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  Future<SupportTicket> getTicket(int id) async {
    if (AppEnv.isMockMode(ref)) {
      await Future<void>.delayed(const Duration(milliseconds: 200));
      final int idx = _mockTickets.indexWhere((SupportTicket t) => t.id == id);
      if (idx == -1) {
        throw Exception('Support ticket not found');
      }
      final SupportTicket current = _mockTickets[idx];
      final SupportTicket read = SupportTicket(
        id: current.id,
        ticketNumber: current.ticketNumber,
        subject: current.subject,
        category: current.category,
        categoryLabel: current.categoryLabel,
        priority: current.priority,
        priorityLabel: current.priorityLabel,
        status: current.status,
        statusLabel: current.statusLabel,
        lastReplyAt: current.lastReplyAt,
        lastReplyByType: current.lastReplyByType,
        lastMessagePreview: current.lastMessagePreview,
        messagesCount: current.messagesCount,
        unreadCount: 0,
        resolvedAt: current.resolvedAt,
        closedAt: current.closedAt,
        createdAt: current.createdAt,
        messages: current.messages,
      );
      _mockTickets[idx] = read;
      return read;
    }

    try {
      final Response<dynamic> response = await dio.get<dynamic>(
        ApiEndpoints.supportTicketById(id),
      );
      final Map<String, dynamic> body =
          Map<String, dynamic>.from(response.data as Map);
      final Map<String, dynamic> payload =
          Map<String, dynamic>.from((body['data'] ?? body) as Map);
      return SupportTicket.fromJson(payload);
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }

  Future<SupportTicket> replyToTicket({
    required int ticketId,
    required String message,
  }) async {
    if (AppEnv.isMockMode(ref)) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      final int idx =
          _mockTickets.indexWhere((SupportTicket t) => t.id == ticketId);
      if (idx == -1) {
        throw Exception('Support ticket not found');
      }
      final SupportTicket current = _mockTickets[idx];
      final DateTime now = DateTime.now();
      final List<SupportTicketMessage> updatedMessages = <SupportTicketMessage>[
        ...current.messages,
        SupportTicketMessage(
          id: current.messages.length + 1,
          senderType: 'agent',
          senderName: 'You',
          message: message.trim(),
          isFromAdmin: false,
          createdAt: now,
        ),
      ];
      final String nextStatus =
          (current.status == 'resolved' || current.status == 'closed')
              ? 'open'
              : current.status;
      final SupportTicket updated = SupportTicket(
        id: current.id,
        ticketNumber: current.ticketNumber,
        subject: current.subject,
        category: current.category,
        categoryLabel: current.categoryLabel,
        priority: current.priority,
        priorityLabel: current.priorityLabel,
        status: nextStatus,
        statusLabel: nextStatus == 'open' ? 'Open' : current.statusLabel,
        lastReplyAt: now,
        lastReplyByType: 'agent',
        lastMessagePreview: message.trim(),
        messagesCount: updatedMessages.length,
        unreadCount: 0,
        createdAt: current.createdAt,
        messages: updatedMessages,
      );
      _mockTickets[idx] = updated;
      return updated;
    }

    try {
      final Response<dynamic> response = await dio.post<dynamic>(
        ApiEndpoints.supportTicketReply(ticketId),
        data: <String, dynamic>{
          'message': message.trim(),
        },
      );
      final Map<String, dynamic> body =
          Map<String, dynamic>.from(response.data as Map);
      final Map<String, dynamic> payload =
          Map<String, dynamic>.from((body['data'] ?? body) as Map);
      return SupportTicket.fromJson(payload);
    } catch (e) {
      throw ApiErrorMapper.fromObject(e);
    }
  }
}

final supportRepositoryProvider = Provider<SupportRepository>((ref) {
  return SupportRepository(
    dio: ref.watch(dioProvider),
    ref: ref,
  );
});
