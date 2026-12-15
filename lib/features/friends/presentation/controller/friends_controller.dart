import 'package:get/get.dart';
import 'package:travel_seluna_app/data/repositories/match_repository.dart';
import 'package:travel_seluna_app/data/repositories/profile_repository.dart';
import 'package:travel_seluna_app/data/repositories/trip_repository.dart';
import 'package:travel_seluna_app/utils/constants/api_constants.dart';

class FriendsController extends GetxController {
  final MatchRepository _matchRepository = Get.find<MatchRepository>();
  final TripRepository _tripRepository = Get.find<TripRepository>();
  final ProfileRepository _profileRepository = Get.find<ProfileRepository>();

  // Connected friends list
  final friends = <Map<String, String>>[].obs;

  // Suggested friends list
  final suggestedFriends = <Map<String, String>>[].obs;

  // Connection requests list
  final connectionRequests = <Map<String, String>>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadFriends();
    loadConnectionRequests();
    loadSuggestedFriends();
  }

  Future<void> loadFriends() async {
    try {
      final list = await _profileRepository.getFriends();
      if (list.isNotEmpty) {
        final mapped = list.map((f) => <String, String>{
          'id': f.id,
          'userId': f.friendId,
          'name': f.name,
          'location': f.location,
          'avatar': f.avatar,
          'identity_verified': f.identityVerified.toString(),
        }).toList();
        friends.assignAll(mapped);
      }
    } catch (_) {}
  }

  Future<void> loadConnectionRequests() async {
    try {
      final reqs = await _matchRepository.getConnectionRequests();
      if (reqs.isNotEmpty) {
        final mapped = reqs.map((r) {
          final loc = r.city != null && r.country != null
              ? '${r.city}, ${r.country}'
              : (r.city ?? r.country ?? 'Traveler');
          return {
            'id': r.id,
            'userId': r.from.id,
            'name': r.from.name ?? 'Traveler',
            'location': loc,
            'avatar': r.from.resolvedImageUrl ??
                'https://i.ibb.co/z5YHLV9/profile.png',
          };
        }).toList();
        connectionRequests.assignAll(mapped);
      }
    } catch (_) {}
  }

  Future<void> loadSuggestedFriends() async {
    try {
      final travelers = await _tripRepository.getRecentTravelers();
      if (travelers.isNotEmpty) {
        final mapped = travelers.map((t) {
          final fromLoc = (t['from_city'] ?? '').toString();
          final toLoc = (t['to_city'] ?? '').toString();
          final locStr = fromLoc.isNotEmpty && toLoc.isNotEmpty
              ? '$fromLoc → $toLoc'
              : (toLoc.isNotEmpty ? toLoc : fromLoc);
          final rawImg = t['image']?.toString();
          return <String, String>{
            'userId': (t['_id'] ?? '').toString(),
            'name': (t['name'] ?? 'Traveler').toString(),
            'location': locStr.isNotEmpty ? locStr : 'Exploring',
            'avatar': ApiConstants.resolveMediaUrl(rawImg) ??
                'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=200',
            'identity_verified': (t['identity_verified'] == true).toString(),
          };
        }).toList();
        suggestedFriends.assignAll(mapped);
      }
    } catch (_) {}
  }

  int get connectionRequestCount => connectionRequests.length;

  Future<void> acceptRequest(int index) async {
    if (index < connectionRequests.length) {
      final request = connectionRequests[index];
      final reqId = request['id'];
      if (reqId != null) {
        _matchRepository.respondConnectionRequest(reqId, accept: true);
      }
      friends.add(request);
      connectionRequests.removeAt(index);
    }
  }

  Future<void> declineRequest(int index) async {
    if (index < connectionRequests.length) {
      final request = connectionRequests[index];
      final reqId = request['id'];
      if (reqId != null) {
        _matchRepository.respondConnectionRequest(reqId, accept: false);
      }
      connectionRequests.removeAt(index);
    }
  }

  Future<void> connectSuggested(int index) async {
    if (index < suggestedFriends.length) {
      final suggested = suggestedFriends[index];
      final targetUserId = suggested['userId'];
      if (targetUserId != null && targetUserId.isNotEmpty) {
        _matchRepository.act(targetUserId, connect: true);
      }
      friends.add(suggested);
      suggestedFriends.removeAt(index);
    }
  }
}
