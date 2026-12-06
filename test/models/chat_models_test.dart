import 'package:flutter_test/flutter_test.dart';
import 'package:travel_seluna_app/data/models/chat_models.dart';

void main() {
  group('ChatModels Tests', () {
    test('ChatListItem parses participants, unreadCount, and lastMessage', () {
      final json = {
        '_id': 'chat_001',
        'status': 'active',
        'participants': {
          '_id': 'user_b',
          'name': 'Bob',
          'image': 'https://example.com/bob.jpg',
        },
        'lastMessage': {
          '_id': 'msg_001',
          'text': 'Hey, are you joining the trip?',
          'type': 'text',
          'createdAt': '2026-10-01T14:30:00.000Z',
        },
        'unreadMessageCount': 2,
        'is_blocked': false,
        'is_blocked_by_you': false,
      };

      final item = ChatListItem.fromJson(json);
      expect(item.id, equals('chat_001'));
      expect(item.status, equals('active'));
      expect(item.unreadCount, equals(2));
      expect(item.other?.id, equals('user_b'));
      expect(item.other?.name, equals('Bob'));
      expect(item.lastMessage?.text, equals('Hey, are you joining the trip?'));
      expect(item.isBlocked, isFalse);
    });

    test('Message and MessagePage parsing', () {
      final pageJson = {
        'pagination': {
          'page': 1,
          'limit': 20,
          'total': 1,
          'totalPage': 1,
        },
        'data': [
          {
            '_id': 'msg_10',
            'chatId': 'chat_001',
            'sender': 'user_a',
            'text': 'See you at 5pm!',
            'type': 'text',
            'createdAt': '2026-10-02T10:00:00.000Z',
          }
        ],
      };

      final page = MessagePage.fromJson(pageJson);
      expect(page.pagination.total, equals(1));
      expect(page.messages.length, equals(1));
      expect(page.messages.first.text, equals('See you at 5pm!'));
      expect(page.messages.first.type, equals('text'));
    });
  });
}
