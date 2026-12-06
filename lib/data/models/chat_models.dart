import 'package:travel_seluna_app/core/network/api_envelope.dart';
import 'package:travel_seluna_app/data/models/user_models.dart';
import 'package:travel_seluna_app/utils/constants/api_constants.dart';

class ChatListItem {
  final String id;
  final String status;
  final UserMini? other;
  final Message? lastMessage;
  final int unreadCount;
  final bool isBlocked;
  final bool isBlockedByMe;

  ChatListItem({
    required this.id,
    required this.status,
    this.other,
    this.lastMessage,
    this.unreadCount = 0,
    this.isBlocked = false,
    this.isBlockedByMe = false,
  });

  factory ChatListItem.fromJson(Map<String, dynamic> j) => ChatListItem(
        id: (j['_id'] ?? j['id'] ?? '') as String,
        status: j['status'] as String? ?? 'active',
        other: j['participants'] is Map<String, dynamic>
            ? UserMini.fromJson(j['participants'] as Map<String, dynamic>)
            : (j['otherUser'] is Map<String, dynamic>
                ? UserMini.fromJson(j['otherUser'] as Map<String, dynamic>)
                : null),
        lastMessage: j['lastMessage'] is Map<String, dynamic>
            ? Message.fromJson(j['lastMessage'] as Map<String, dynamic>)
            : null,
        unreadCount: (j['unreadMessageCount'] as num?)?.toInt() ?? 0,
        isBlocked: j['is_blocked'] == true,
        isBlockedByMe: j['is_blocked_by_you'] == true,
      );
}

class Message {
  final String id;
  final String? chatId;
  final String? sender;
  final String? text;
  final String type; // text | image | document | zoom-link
  final List<String> images;
  final List<String> docs;
  final List<String> seenBy;
  final bool seen;
  final DateTime? createdAt;

  Message({
    required this.id,
    this.chatId,
    this.sender,
    this.text,
    required this.type,
    this.images = const [],
    this.docs = const [],
    this.seenBy = const [],
    this.seen = false,
    this.createdAt,
  });

  List<String> get resolvedImageUrls => images
      .map((img) => ApiConstants.resolveMediaUrl(img) ?? img)
      .toList();

  factory Message.fromJson(Map<String, dynamic> j) => Message(
        id: (j['_id'] ?? j['id'] ?? '') as String,
        chatId: j['chatId'] as String?,
        sender: j['sender'] is Map<String, dynamic>
            ? (j['sender']['_id'] ?? j['sender']['id']) as String?
            : j['sender'] as String?,
        text: j['text'] as String?,
        type: j['type'] as String? ?? 'text',
        images: (j['image'] as List?)?.map((e) => '$e').toList() ??
            ((j['images'] as List?)?.map((e) => '$e').toList() ?? []),
        docs: (j['docs'] as List?)?.map((e) => '$e').toList() ?? [],
        seenBy: (j['seenBy'] as List?)?.map((e) => '$e').toList() ?? [],
        seen: j['seen'] == true,
        createdAt: j['createdAt'] != null
            ? DateTime.tryParse(j['createdAt'].toString())
            : null,
      );
}

class MessagePage {
  final Pagination pagination;
  final List<Message> messages;

  MessagePage(this.pagination, this.messages);

  factory MessagePage.fromJson(Map<String, dynamic> j) => MessagePage(
        j['pagination'] is Map<String, dynamic>
            ? Pagination.fromJson(j['pagination'] as Map<String, dynamic>)
            : const Pagination(page: 1, limit: 30, total: 0, totalPage: 1),
        ((j['messages'] ?? j['data']) as List?)
                ?.map((e) => Message.fromJson(Map<String, dynamic>.from(e as Map)))
                .toList() ??
            [],
      );
}

class AppNotification {
  final String id;
  final String title;
  final String message;
  final String type;
  final String? referenceId;
  final bool isRead;
  final DateTime createdAt;

  AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    this.referenceId,
    required this.isRead,
    required this.createdAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> j) => AppNotification(
        id: (j['_id'] ?? j['id'] ?? '') as String,
        title: j['title'] as String? ?? '',
        message: j['message'] as String? ?? '',
        type: j['filePath'] as String? ?? (j['type'] as String? ?? 'general'),
        referenceId: j['referenceId'] as String?,
        isRead: j['isRead'] == true,
        createdAt: j['createdAt'] != null
            ? DateTime.tryParse(j['createdAt'].toString()) ?? DateTime.now()
            : DateTime.now(),
      );
}
