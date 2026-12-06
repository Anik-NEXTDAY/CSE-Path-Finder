class AuditLogEntry {
  final String id;
  final String action;
  final String actorId;
  final String actorName;
  final String? targetId;
  final String? targetName;
  final DateTime timestamp;
  final String details;

  AuditLogEntry({
    required this.id,
    required this.action,
    required this.actorId,
    required this.actorName,
    this.targetId,
    this.targetName,
    required this.timestamp,
    required this.details,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'action': action,
        'actorId': actorId,
        'actorName': actorName,
        'targetId': targetId,
        'targetName': targetName,
        'timestamp': timestamp.toIso8601String(),
        'details': details,
      };

  factory AuditLogEntry.fromJson(Map<String, dynamic> json) => AuditLogEntry(
        id: json['id'] ?? '',
        action: json['action'] ?? '',
        actorId: json['actorId'] ?? '',
        actorName: json['actorName'] ?? '',
        targetId: json['targetId'],
        targetName: json['targetName'],
        timestamp: json['timestamp'] != null
            ? DateTime.parse(json['timestamp'])
            : DateTime.now(),
        details: json['details'] ?? '',
      );
}
