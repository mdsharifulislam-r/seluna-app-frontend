import 'package:get/get.dart';
import 'package:travel_seluna_app/data/models/notification_model.dart';
import 'package:travel_seluna_app/data/repositories/notification_repository.dart';
import 'package:travel_seluna_app/features/verification/presentation/controller/verification_controller.dart';
import 'package:travel_seluna_app/shared/controllers/base_controller.dart';
import 'package:travel_seluna_app/utils/app_log/app_log.dart';

class NotificationsController extends BaseController {
  final NotificationRepository _repository = Get.find<NotificationRepository>();

  final RxList<NotificationModel> notifications = <NotificationModel>[].obs;
  final RxInt unreadCount = 0.obs;

  @override
  void onInit() {
    super.onInit();
    loadNotifications();
  }

  Future<void> loadNotifications() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final page = await _repository.getNotifications();
      notifications.assignAll(page.items);
      unreadCount.value = page.unreadCount;

      final hasVerificationNotification = page.items.any(
        (n) => n.kind == 'identity_verification',
      );
      if (hasVerificationNotification &&
          Get.isRegistered<VerificationController>()) {
        Get.find<VerificationController>().fetchStatus(
          redirectIfApproved: true,
        );
      }
    } catch (e) {
      errorMessage.value = 'Could not load notifications.';
      AppLog.info('Notifications load failed: $e', source: 'Notifications');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> markAllAsRead() async {
    final previous = List<NotificationModel>.from(notifications);
    notifications.assignAll(
      notifications.map((n) => n.copyWith(isRead: true)).toList(),
    );
    unreadCount.value = 0;
    try {
      await _repository.markAllRead();
    } catch (_) {
      notifications.assignAll(previous);
      unreadCount.value = previous.where((n) => !n.isRead).length;
    }
  }

  Future<void> markAsRead(String id) async {
    final index = notifications.indexWhere((n) => n.id == id);
    if (index == -1 || notifications[index].isRead) return;
    final previous = notifications[index];
    notifications[index] = previous.copyWith(isRead: true);
    if (unreadCount.value > 0) unreadCount.value--;
    try {
      await _repository.markRead(id);
    } catch (_) {
      notifications[index] = previous;
      unreadCount.value++;
    }
  }
}
