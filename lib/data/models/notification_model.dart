class NotificationModel {
  final String id;
  final String title;
  final String message;
  final DateTime timestamp;
  final bool isRead;

  /// UI category: match | event | message | trip | general
  final String type;

  /// Id of the related object (trip, event, chat, user), when provided.
  final String? referenceId;

  /// Optional structured payload (e.g. `{"kind": "identity_verification"}`).
  final Map<String, dynamic>? data;

  String? get kind => data?['kind']?.toString();

  NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.timestamp,
    this.isRead = false,
    required this.type,
    this.referenceId,
    this.data,
  });

  /// Backend `filePath` enum: booking|payment|general|review|referral|
  /// newssletter|imagebanner|other|trip|event|connect.
  static String _typeFromFilePath(String? filePath) {
    switch (filePath) {
      case 'connect':
        return 'match';
      case 'event':
        return 'event';
      case 'trip':
        return 'trip';
      case 'message':
        return 'message';
      default:
        return 'general';
    }
  }

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final created =
        DateTime.tryParse('${json['createdAt'] ?? ''}')?.toLocal() ??
            DateTime.now();
    return NotificationModel(
      id: '${json['_id'] ?? json['id'] ?? ''}',
      title: '${json['title'] ?? ''}',
      message: '${json['message'] ?? ''}',
      timestamp: created,
      isRead: json['isRead'] == true,
      type: _typeFromFilePath(json['filePath']?.toString()),
      referenceId: json['referenceId']?.toString(),
      data: json['data'] is Map
          ? Map<String, dynamic>.from(json['data'] as Map)
          : null,
    );
  }

  NotificationModel copyWith({
    String? id,
    String? title,
    String? message,
    DateTime? timestamp,
    bool? isRead,
    String? type,
    String? referenceId,
    Map<String, dynamic>? data,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      type: type ?? this.type,
      referenceId: referenceId ?? this.referenceId,
      data: data ?? this.data,
    );
  }
}
