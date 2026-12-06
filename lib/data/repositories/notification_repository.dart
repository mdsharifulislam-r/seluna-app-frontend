import 'package:travel_seluna_app/core/network/api_endpoint.dart';
import 'package:travel_seluna_app/data/models/notification_model.dart';
import 'package:travel_seluna_app/data/repositories/base_repository.dart';

class NotificationPage {
  const NotificationPage({required this.items, required this.unreadCount});
  final List<NotificationModel> items;
  final int unreadCount;
}

class NotificationRepository extends BaseRepository {
  /// GET /notification  ->  data: { unreadCount, data: [...] }
  Future<NotificationPage> getNotifications({int page = 1, int limit = 30}) async {
    final response = await apiClient.get(
      ApiEndpoint.notifications,
      queryParameters: {'page': page, 'limit': limit},
    );
    final body = response.data;
    final data = body is Map ? body['data'] : null;

    List<dynamic> rawList = const [];
    var unread = 0;
    if (data is Map) {
      rawList = (data['data'] as List?) ?? const [];
      unread = (data['unreadCount'] as num?)?.toInt() ?? 0;
    } else if (data is List) {
      rawList = data;
    }

    final items = rawList
        .whereType<Map>()
        .map((e) => NotificationModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    if (data is List) unread = items.where((n) => !n.isRead).length;
    return NotificationPage(items: items, unreadCount: unread);
  }

  /// PATCH /notification  (mark all as read)
  Future<void> markAllRead() async {
    await apiClient.patch(ApiEndpoint.notifications);
  }

  /// PATCH /notification/:id  (mark one as read)
  Future<void> markRead(String id) async {
    await apiClient.patch(ApiEndpoint.readNotification(id));
  }
}
