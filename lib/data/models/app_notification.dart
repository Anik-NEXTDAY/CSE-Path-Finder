enum NotificationType {
  assignmentSubmitted,
  feedbackReceived,
  revisionRequested,
  assignmentCompleted,
  connectionRequest,
  connectionAccepted,
  verificationApproved,
  verificationRejected,
}

class AppNotification {
  final String id;
  final String recipientId; // studentId or teacherId or 'admin'
  final String title;
  final String message;
  final NotificationType type;
  final String? targetId; // assignmentId or connectionId or applicationId
  final DateTime createdAt;
  bool isRead;

  AppNotification({
    required this.id,
    required this.recipientId,
    required this.title,
    required this.message,
    required this.type,
    this.targetId,
    required this.createdAt,
    this.isRead = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'recipientId': recipientId,
        'title': title,
        'message': message,
        'type': type.name,
        'targetId': targetId,
        'createdAt': createdAt.toIso8601String(),
        'isRead': isRead,
      };

  factory AppNotification.fromJson(Map<String, dynamic> json) => AppNotification(
        id: json['id'] ?? '',
        recipientId: json['recipientId'] ?? '',
        title: json['title'] ?? '',
        message: json['message'] ?? '',
        type: NotificationType.values.firstWhere(
          (t) => t.name == json['type'],
          orElse: () => NotificationType.assignmentSubmitted,
        ),
        targetId: json['targetId'],
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'])
            : DateTime.now(),
        isRead: json['isRead'] ?? false,
      );
}
