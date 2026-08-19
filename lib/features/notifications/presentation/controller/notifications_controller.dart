import 'package:get/get.dart';
import 'package:travel_seluna_app/data/models/notification_model.dart';
import 'package:travel_seluna_app/shared/controllers/base_controller.dart';

class NotificationsController extends BaseController {
  final RxList<NotificationModel> notifications = <NotificationModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadMockNotifications();
  }

  void _loadMockNotifications() {
    notifications.assignAll([
      NotificationModel(
        id: '1',
        title: 'New match with Maya Rivera! \u{1F389}',
        message: 'Maya is also travelling to Bali in August. Send a message to plan your trip together.',
        timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
        type: 'match',
        isRead: false,
      ),
      NotificationModel(
        id: '2',
        title: 'Upcoming event: Sunset Yoga',
        message: 'Santorini Sunset Yoga is happening this Thursday at 8:00 AM.',
        timestamp: DateTime.now().subtract(const Duration(hours: 3)),
        type: 'event',
        isRead: false,
      ),
      NotificationModel(
        id: '3',
        title: 'Isabella sent you a message',
        message: '"That sounds great! Let\'s meet at Café Norden."',
        timestamp: DateTime.now().subtract(const Duration(days: 1)),
        type: 'message',
        isRead: true,
      ),
    ]);
  }

  void markAllAsRead() {
    notifications.assignAll(
      notifications.map((n) => n.copyWith(isRead: true)).toList(),
    );
  }

  void markAsRead(String id) {
    final index = notifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      notifications[index] = notifications[index].copyWith(isRead: true);
    }
  }
}
