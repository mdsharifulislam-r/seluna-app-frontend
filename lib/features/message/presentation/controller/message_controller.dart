import 'package:get/get.dart';

class MessageController extends GetxController {
  final recentMatches = <Map<String, String>>[
    {
      'name': 'Maya',
      'avatar': 'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=200',
      'hasStory': 'true',
    },
    {
      'name': 'Ava',
      'avatar': 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=200',
      'hasStory': 'false',
    },
    {
      'name': 'Isabella',
      'avatar': 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=200',
      'hasStory': 'false',
    },
    {
      'name': 'Emma',
      'avatar': 'https://images.unsplash.com/photo-1531746020798-e6953c6e8e04?w=200',
      'hasStory': 'false',
    },
  ].obs;

  final chats = <Map<String, dynamic>>[
    {
      'name': 'Maya R.',
      'lastMessage': 'Hey! Are you still planning for Bali?',
      'time': '1h',
      'unreadCount': 2,
      'avatar': 'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=200',
    },
    {
      'name': 'Ava L.',
      'lastMessage': 'Sure! Let\'s discuss the itinerary.',
      'time': 'Sun',
      'unreadCount': 0,
      'avatar': 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=200',
    },
    {
      'name': 'Isabella K.',
      'lastMessage': 'That sounds great!',
      'time': 'Thu',
      'unreadCount': 0,
      'avatar': 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=200',
    },
    {
      'name': 'Emma T.',
      'lastMessage': 'Let me know the details.',
      'time': 'Wed',
      'unreadCount': 0,
      'avatar': 'https://images.unsplash.com/photo-1531746020798-e6953c6e8e04?w=200',
    },
  ].obs;

  final messages = <Map<String, dynamic>>[
    {
      'text': 'Hi! I saw you are planning a trip to Bali soon?',
      'time': '2:52 PM',
      'isMe': false,
    },
    {
      'text': 'Yes, I will be in Ubud from Aug 15!',
      'time': '3:22 PM',
      'isMe': true,
    },
    {
      'text': 'Hey! Are you still planning for Bali?',
      'time': '3:52 PM',
      'isMe': false,
    },
  ].obs;
}
