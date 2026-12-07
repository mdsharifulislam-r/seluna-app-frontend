import 'dart:convert';
import 'package:get/get.dart';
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

  void remove(String key) {
    items.removeWhere((e) => e['key'] == key);
    _persist();
  }

  void _persist() => _storage.setString(_key, jsonEncode(items.toList()));
}
