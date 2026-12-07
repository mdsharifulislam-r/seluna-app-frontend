import 'dart:convert';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/dialogs/common_snackbar.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';
import 'package:travel_seluna_app/data/models/place_model.dart';
import 'package:travel_seluna_app/data/repositories/event_repository.dart';
import 'package:travel_seluna_app/features/home/presentation/controller/home_controller.dart';
import 'package:travel_seluna_app/services/storage/shared_preferences_service.dart';

/// Saved items (places, destinations, events, deals).
///
/// The backend currently has no bookmark endpoints, so saves are kept on the
/// device. Replace [_persist] / [toggle] with API calls once they exist.
class SavedController extends GetxController {
  static const _key = 'saved_items';

  final SharedPreferencesService _storage = Get.find<SharedPreferencesService>();
  final RxList<Map<String, dynamic>> items = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    final raw = _storage.getString(_key);
    if (raw != null && raw.isNotEmpty) {
      try {
        items.assignAll(
          (jsonDecode(raw) as List)
              .map((e) => Map<String, dynamic>.from(e as Map)),
        );
      } catch (_) {}
    }
  }

  static String keyFor(String type, String id) => '$type:$id';

  bool isSaved(String type, String id) =>
      items.any((i) => i['key'] == keyFor(type, id));

  /// Returns true when the item is now saved.
  bool toggle({
    required String type,
    required String id,
    required String title,
    String subtitle = '',
    String image = '',
  }) {
    final key = keyFor(type, id);
    final i = items.indexWhere((e) => e['key'] == key);
    final nowSaved = i == -1;
    if (nowSaved) {
      items.insert(0, {
        'key': key,
        'type': type,
        'id': id,
        'title': title,
        'subtitle': subtitle,
        'image': image,
      });
    } else {
      items.removeAt(i);
    }
    _persist();
    return nowSaved;
  }

  /// Opens the details page for a saved item.
  Future<void> open(Map<String, dynamic> item) async {
    final type = '${item['type']}';
    final id = '${item['id']}';
    final title = '${item['title']}';
    switch (type) {
      case 'destination':
        Get.find<HomeController>().loadDestinationDetails(title);
        break;
      case 'place':
        Get.toNamed<void>(
          AppRoutes.exploreDetails,
          arguments: PlaceModel(
            id: id,
            name: title,
            location: '${item['subtitle'] ?? ''}',
            rating: 0,
            price: '',
            imageUrl: '${item['image'] ?? ''}',
            category: 'Place',
          ),
        );
        break;
      case 'event':
        try {
          final event = await Get.find<EventRepository>().getEventDetails(id);
          Get.toNamed<void>(AppRoutes.eventDetails, arguments: event);
        } catch (_) {
          CommonSnackbar.showError(
            title: 'Could not open event',
            message: 'This event is no longer available or could not be loaded.',
          );
        }
        break;
      default:
        CommonSnackbar.showError(
          title: 'Not available',
          message: 'Details for deals are not available yet.',
        );
    }
  }

  void remove(String key) {
    items.removeWhere((e) => e['key'] == key);
    _persist();
  }

  void _persist() => _storage.setString(_key, jsonEncode(items.toList()));
}
