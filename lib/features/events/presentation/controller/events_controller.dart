import 'package:get/get.dart';
import 'package:travel_seluna_app/features/saved/presentation/controller/saved_controller.dart';
import 'package:travel_seluna_app/component/dialogs/common_snackbar.dart';
import 'package:travel_seluna_app/data/models/event_model.dart';
import 'package:travel_seluna_app/data/repositories/event_repository.dart';
import 'package:travel_seluna_app/services/storage/shared_preferences_service.dart';
import 'package:travel_seluna_app/shared/controllers/base_controller.dart';
import 'package:travel_seluna_app/utils/constants/app_string.dart';

class EventsController extends BaseController {
  final EventRepository _eventRepository = Get.find<EventRepository>();
  final SharedPreferencesService _storage = Get.find<SharedPreferencesService>();

  final RxInt selectedMainTab = 0.obs; // 0: Discover, 1: Going, 2: My events
  final RxString selectedCategory = AppString.allLabel.obs;

  final RxList<EventModel> events = <EventModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadEvents();
  }

  String? get currentUserId => _storage.getUser()?.id;

  Future<void> loadEvents() async {
    try {
      await runWithLoading(() async {
        List<EventModel> loaded = [];
        final cat = selectedCategory.value == AppString.allLabel
            ? null
            : selectedCategory.value;

        if (selectedMainTab.value == 0) {
          loaded = await _eventRepository.getDiscoverEvents(
            category: cat,
            currentUserId: currentUserId,
          );
        } else if (selectedMainTab.value == 1) {
          loaded = await _eventRepository.getGoingEvents(
            currentUserId: currentUserId,
          );
        } else {
          loaded = await _eventRepository.getMyEvents(
            currentUserId: currentUserId,
          );
        }

        events.assignAll(loaded);
      });
    } catch (e) {
      // Fallback: don't crash UI on network error
    }
  }

  void changeMainTab(int index) {
    selectedMainTab.value = index;
    loadEvents();
  }

  void changeCategory(String category) {
    selectedCategory.value = category;
    loadEvents();
  }

  void toggleBookmark(String id) {
    final index = events.indexWhere((e) => e.id == id);
    if (index != -1) {
      final e = events[index];
      final now = Get.find<SavedController>().toggle(
        type: 'event',
        id: e.id,
        title: e.title,
        subtitle: e.location,
        image: e.imageUrl,
      );
      events[index] = e.copyWith(isBookmarked: now);
      CommonSnackbar.showSuccess(
        title: now ? 'Saved' : 'Removed',
        message: now ? '${e.title} added to Saved' : '${e.title} removed from Saved',
      );
    }
  }

  List<EventModel> get filteredEvents {
    if (selectedCategory.value == AppString.allLabel) return events;
    return events
        .where((e) => e.category.toLowerCase() == selectedCategory.value.toLowerCase())
        .toList();
  }

  Future<void> deleteEvent(String id) async {
    try {
      await runWithLoading(() async {
        await _eventRepository.deleteEvent(id);
        events.removeWhere((e) => e.id == id);
        CommonSnackbar.showSuccess(
          title: "Event Deleted",
          message: "The event has been successfully removed.",
        );
      });
    } catch (e) {
      CommonSnackbar.showError(title: "Delete Failed", message: e.toString());
    }
  }

  Future<void> joinEvent(String id) async {
    try {
      await runWithLoading(() async {
        await _eventRepository.joinEvent(id);
        CommonSnackbar.showSuccess(
          title: "Joined!",
          message: "You have successfully RSVP'd to this event.",
        );
        loadEvents();
      });
    } catch (e) {
      CommonSnackbar.showError(title: "Join Failed", message: e.toString());
    }
  }

  Future<void> leaveEvent(String id) async {
    try {
      await runWithLoading(() async {
        await _eventRepository.leaveEvent(id);
        CommonSnackbar.showSuccess(
          title: "Left Event",
          message: "You have left this event.",
        );
        loadEvents();
      });
    } catch (e) {
      CommonSnackbar.showError(title: "Leave Failed", message: e.toString());
    }
  }
}
