import 'package:get/get.dart';

class FriendsController extends GetxController {
  // Connected friends list
  final friends = <Map<String, String>>[
    {
      'name': 'Ava Laurent',
      'location': 'New York, USA',
      'avatar': 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=200',
    },
    {
      'name': 'Isabella Chen',
      'location': 'Berlin, Germany',
      'avatar': 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=200',
    },
  ].obs;

  // Suggested friends list
  final suggestedFriends = <Map<String, String>>[
    {
      'name': 'Maya Rivera',
      'location': 'London → Bali',
      'avatar': 'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=200',
    },
    {
      'name': 'Maya Rivera',
      'location': 'London → Bali',
      'avatar': 'https://images.unsplash.com/photo-1529626455594-4ff0802cfb7e?w=200',
    },
  ].obs;

  // Connection requests list
  final connectionRequests = <Map<String, String>>[
    {
      'name': 'Sophie Martin',
      'location': 'Paris, France',
      'avatar': 'https://images.unsplash.com/photo-1488426862026-3ee34a7d66df?w=200',
    },
    {
      'name': 'Emma Thompson',
      'location': 'Sydney, Australia',
      'avatar': 'https://images.unsplash.com/photo-1531746020798-e6953c6e8e04?w=200',
    },
  ].obs;

  int get connectionRequestCount => connectionRequests.length;

  void acceptRequest(int index) {
    if (index < connectionRequests.length) {
      final request = connectionRequests[index];
      friends.add(request);
      connectionRequests.removeAt(index);
    }
  }

  void declineRequest(int index) {
    if (index < connectionRequests.length) {
      connectionRequests.removeAt(index);
    }
  }

  void connectSuggested(int index) {
    if (index < suggestedFriends.length) {
      final suggested = suggestedFriends[index];
      friends.add(suggested);
      suggestedFriends.removeAt(index);
    }
  }
}
