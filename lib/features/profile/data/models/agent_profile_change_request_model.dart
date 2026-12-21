class AgentProfileChangeRequest {
  const AgentProfileChangeRequest({
    required this.id,
    required this.requestNumber,
    required this.agentId,
    this.name,
    this.phone,
    this.email,
    this.place,
    this.profileImage,
    this.emailAction,
    this.requestedChanges = const <String, dynamic>{},
    this.reason,
    this.supportingLink,
    this.isUrgent = false,
    this.status = 'pending',
    this.adminRemarks,
    this.createdAt,
  });

  final int id;
  final String requestNumber;
  final int agentId;
  final String? name;
  final String? phone;
  final String? email;
  final String? place;
  final String? profileImage;
  final String? emailAction;
  final Map<String, dynamic> requestedChanges;
  final String? reason;
  final String? supportingLink;
  final bool isUrgent;
  final String status;
  final String? adminRemarks;
  final DateTime? createdAt;

  bool get isPending => status.toLowerCase() == 'pending';
  bool get isApproved => status.toLowerCase() == 'approved';
  bool get isRejected => status.toLowerCase() == 'rejected';

  factory AgentProfileChangeRequest.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> changes = <String, dynamic>{};
    final dynamic rawChanges = json['requested_changes'];
    if (rawChanges is Map) {
      changes = Map<String, dynamic>.from(rawChanges);
    }

    DateTime? created;
    if (json['created_at'] != null) {
      created = DateTime.tryParse(json['created_at'].toString());
    }

    return AgentProfileChangeRequest(
      id: json['id'] is int ? json['id'] as int : int.tryParse(json['id'].toString()) ?? 0,
      requestNumber: (json['request_number'] ?? 'REQ-${json['id']}').toString(),
      agentId: json['agent_id'] is int
          ? json['agent_id'] as int
          : int.tryParse(json['agent_id'].toString()) ?? 0,
      name: json['name'] as String?,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      place: json['place'] as String?,
      profileImage: json['profile_image'] as String?,
      emailAction: json['email_action'] as String?,
      requestedChanges: changes,
      reason: json['reason'] as String?,
      supportingLink: json['supporting_link'] as String?,
      isUrgent: json['is_urgent'] == true ||
          json['is_urgent'] == 1 ||
          json['is_urgent'] == '1',
      status: (json['status'] ?? 'pending').toString(),
      adminRemarks: json['admin_remarks'] as String?,
      createdAt: created,
    );
  }
}
