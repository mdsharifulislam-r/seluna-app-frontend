import 'package:get/get.dart';
import 'package:travel_seluna_app/data/models/event_model.dart';
import 'package:travel_seluna_app/shared/controllers/base_controller.dart';
import 'package:travel_seluna_app/utils/constants/app_string.dart';

class EventsController extends BaseController {
  final RxInt selectedMainTab = 0.obs; // 0: Discover, 1: Going, 2: My events
  final RxString selectedCategory = AppString.allLabel.obs;

  final RxList<EventModel> events = <EventModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadMockEvents();
  }

  void _loadMockEvents() {
    events.assignAll([
      EventModel(
        id: '1',
        title: 'Ubud coworking hour',
        location: 'Ubud',
        date: 'Aug 24, 2026',
        timeRange: '9:30 AM \u2013 12:00 PM',
        fullAddress: 'Hubud, Campuhan \u00B7 Ubud \u00B7 Indonesia',
        description: 'Quiet laptops, then a walk to lunch. Come if you\'re working remotely in Ubud this week.',
        imageUrl: 'https://images.unsplash.com/photo-1517248135467-4c7ed9d42c77?w=800',
        attendees: [
          AttendeeModel(id: 'a1', name: 'Ava Laurent', location: 'New York', imageUrl: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=100'),
          AttendeeModel(id: 'a2', name: 'Freja Olsen', location: 'Aarhus', imageUrl: 'https://images.unsplash.com/photo-1524504388940-b1c1722653e1?w=100'),
          AttendeeModel(id: 'a3', name: 'Isabella Chen', location: 'Berlin', imageUrl: 'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=100'),
        ],
        attendeeCount: 5,
        maxAttendees: 8,
        languages: ['English'],
        category: 'COWORKING',
        hostName: 'Nina Costa',
        hostImageUrl: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=100',
        isMyEvent: false,
      ),
      EventModel(
        id: '2',
        title: 'Nyhavn morning coffee',
        location: 'Copenhagen',
        date: 'Aug 23, 2026',
        timeRange: '10:00 AM \u2013 11:30 AM',
        fullAddress: 'Nyhavn harbour, by the yellow houses \u00B7 Copenhagen \u00B7 Denmark',
        description: 'Slow Saturday coffee on the canal with other women in town \u2014 then a walk toward the harbour baths if the sun stays out.',
        imageUrl: 'https://images.unsplash.com/photo-1513364776144-60967b0f800f?w=800',
        attendees: [
          AttendeeModel(id: 'a1', name: 'Ava Laurent', location: 'New York', imageUrl: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=100'),
          AttendeeModel(id: 'a2', name: 'Freja Olsen', location: 'Aarhus', imageUrl: 'https://images.unsplash.com/photo-1524504388940-b1c1722653e1?w=100'),
          AttendeeModel(id: 'a3', name: 'Isabella Chen', location: 'Berlin', imageUrl: 'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=100'),
          AttendeeModel(id: 'a4', name: 'Maya Rivera', location: 'London', imageUrl: 'https://images.unsplash.com/photo-1524504388940-b1c1722653e1?w=100'),
          AttendeeModel(id: 'a5', name: 'Sophie Martin', location: 'Paris', imageUrl: 'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=100'),
        ],
        attendeeCount: 5,
        maxAttendees: 8,
        languages: ['English', 'Danish'],
        category: 'COFFEE',
        isMyEvent: true,
      ),
      EventModel(
        id: '3',
        title: 'Seminyak dinner table',
        location: 'Seminyak',
        date: 'Aug 26, 2026',
        timeRange: '7:00 PM \u2013 9:00 PM',
        fullAddress: 'Motel Mexicola \u00B7 Seminyak \u00B7 Indonesia',
        description: 'Tacos, margaritas and good company. Let\'s grab dinner together!',
        imageUrl: 'https://images.unsplash.com/photo-1555215695-3004980ad54e?w=800',
        attendees: [
          AttendeeModel(id: 'a1', name: 'Ava Laurent', location: 'New York', imageUrl: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=100'),
        ],
        attendeeCount: 9,
        maxAttendees: 10,
        languages: ['English'],
        category: 'DINNER',
        hostName: 'Ava Laurent',
        hostImageUrl: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=100',
        isMyEvent: false,
      ),
    ]);
  }

  void changeMainTab(int index) {
    selectedMainTab.value = index;
  }

  void changeCategory(String category) {
    selectedCategory.value = category;
  }

  void toggleBookmark(String id) {
    final index = events.indexWhere((e) => e.id == id);
    if (index != -1) {
      events[index] = events[index].copyWith(isBookmarked: !events[index].isBookmarked);
    }
  }

  List<EventModel> get filteredEvents {
    List<EventModel> baseList;
    if (selectedMainTab.value == 0) {
      baseList = events;
    } else if (selectedMainTab.value == 1) {
      baseList = events.where((e) => !e.isMyEvent).toList(); // Simulating "Going"
    } else {
      baseList = events.where((e) => e.isMyEvent).toList();
    }

    if (selectedCategory.value == AppString.allLabel) return baseList;
    return baseList
        .where((e) => e.category.toLowerCase() == selectedCategory.value.toLowerCase())
        .toList();
  }

  void deleteEvent(String id) {
    events.removeWhere((e) => e.id == id);
  }
}
