import 'dart:io';
import 'package:dio/dio.dart';
import 'package:travel_seluna_app/core/network/api_endpoint.dart';
import 'package:travel_seluna_app/data/repositories/image_part.dart';
import 'package:travel_seluna_app/data/models/chat_models.dart';
import 'package:travel_seluna_app/data/repositories/base_repository.dart';

class ChatRepository extends BaseRepository {
  /// Open or create 1:1 chat: POST /chat/:otherUserId
  Future<String> openChat(String otherUserId) async {
    final response = await apiClient.post(ApiEndpoint.openChat(otherUserId));
    final resBody = response.data;
    if (resBody is Map && resBody['data'] is Map) {
      return (resBody['data']['_id'] ?? resBody['data']['id'] ?? '') as String;
    }
    return '';
  }

  /// Get chats list: GET /chat
  Future<List<ChatListItem>> getChatList({
    int page = 1,
    int limit = 20,
    String? searchTerm,
  }) async {
    final query = <String, dynamic>{'page': page, 'limit': limit};
    if (searchTerm != null && searchTerm.trim().isNotEmpty) {
      query['searchTerm'] = searchTerm.trim();
    }

    final response = await apiClient.get(
      ApiEndpoint.chatList,
      queryParameters: query,
    );

    final resBody = response.data;
    final list = resBody is Map ? (resBody['data'] as List?) : null;
    return list
            ?.map((e) => ChatListItem.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList() ??
        [];
  }

  /// Get messages in a chat: GET /message/:chatId
  Future<MessagePage> getMessages(
    String chatId, {
    int page = 1,
    int limit = 30,
  }) async {
    final response = await apiClient.get(
      ApiEndpoint.messageHistory(chatId),
      queryParameters: {'page': page, 'limit': limit},
    );

    final resBody = response.data;
    final data = resBody is Map ? resBody['data'] : null;
    if (data is Map<String, dynamic>) {
      return MessagePage.fromJson(data);
    }
    return MessagePage.fromJson(const {});
  }

  /// Send message (text, image, doc): POST /message
  Future<void> sendMessage({
    required String chatId,
    String? text,
    String type = 'text',
    List<File> images = const [],
    List<File> docs = const [],
  }) async {
    if (images.isEmpty && docs.isEmpty) {
      // Send as JSON
      await apiClient.post(
        ApiEndpoint.sendMessage,
        data: {
          'chatId': chatId,
          'type': type,
          if (text != null) 'text': text,
        },
      );
    } else {
      // Send as Multipart
      final formData = FormData();
      formData.fields.addAll([
        MapEntry('chatId', chatId),
        MapEntry('type', type),
        if (text != null) MapEntry('text', text),
      ]);

      for (final img in images) {
        final fileName = img.path.split('/').last.split('\\').last;
        formData.files.add(
          MapEntry(
            'image',
            await imagePart(File(img.path)),
          ),
        );
      }

      for (final doc in docs) {
        final fileName = doc.path.split('/').last.split('\\').last;
        formData.files.add(
          MapEntry(
            'doc',
            await MultipartFile.fromFile(doc.path, filename: fileName),
          ),
        );
      }

      await apiClient.multipartUpload(
        ApiEndpoint.sendMessage,
        formData: formData,
      );
    }
  }

  /// Get unread message count total: GET /chat/unread-counts
  Future<int> getUnreadCount() async {
    try {
      final response = await apiClient.get(ApiEndpoint.unreadChatCount);
      final resBody = response.data;
      if (resBody is Map && resBody['data'] is num) {
        return (resBody['data'] as num).toInt();
      }
    } catch (_) {}
    return 0;
  }

  /// Delete chat for caller: DELETE /chat/:id
  Future<void> deleteChat(String chatId) async {
    await apiClient.delete(ApiEndpoint.deleteChat(chatId));
  }
}
