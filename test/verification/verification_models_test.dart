import 'package:flutter_test/flutter_test.dart';
import 'package:travel_seluna_app/data/models/auth_models.dart';
import 'package:travel_seluna_app/data/models/notification_model.dart';
import 'package:travel_seluna_app/data/models/user_models.dart';
import 'package:travel_seluna_app/data/models/verification_models.dart';

void main() {
  group('Verification models parsing', () {
    test('VerificationStatusModel parses snake_case status payload', () {
      final model = VerificationStatusModel.fromJson({
        'verified': false,
        'identity_verified': false,
        'age_verified': false,
        'verification_status': 'declined',
        'verification_decline_reason': 'gender_not_eligible',
        'verification_provider': 'Veriff',
        'verified_at': null,
        'can_retry': true,
        'can_request_manual_review': false,
      });

      expect(model.verified, isFalse);
      expect(model.identityVerified, isFalse);
      expect(model.ageVerified, isFalse);
      expect(model.verificationStatus, 'declined');
      expect(model.verificationDeclineReason, 'gender_not_eligible');
      expect(model.verificationProvider, 'Veriff');
      expect(model.canRetry, isTrue);
      expect(model.canRequestManualReview, isFalse);
      expect(model.isApproved, isFalse);
    });

    test('AuthTokenResponse parses new verification fields on data.user', () {
      final res = AuthTokenResponse.fromJson({
        'accessToken': 'abc',
        'refreshToken': 'ref',
        'role': 'USER',
        'user': {
          '_id': 'u1',
          'name': 'Maya',
          'email': 'maya@example.com',
          'role': 'USER',
          'verified': true,
          'onboardingComplete': true,
          'profileImage': '/img.jpg',
          'identityVerified': false,
          'verificationStatus': 'none',
          'verificationRequired': true,
        },
      });

      expect(res.accessToken, 'abc');
      expect(res.refreshToken, 'ref');
      expect(res.user, isNotNull);
      expect(res.user!.verified, isTrue);
      expect(res.user!.onboardingComplete, isTrue);
      expect(res.user!.identityVerified, isFalse);
      expect(res.user!.verificationStatus, 'none');
      expect(res.user!.verificationRequired, isTrue);
    });

    test('MatchCard and NotificationModel parse identity fields', () {
      final card = MatchCard.fromJson({
        '_id': 'm1',
        'name': 'Lina',
        'identity_verified': true,
        'interests': ['Art'],
        'languages': ['English'],
      });
      expect(card.identityVerified, isTrue);

      final notif = NotificationModel.fromJson({
        '_id': 'n1',
        'title': 'Verification approved',
        'message': 'You are verified',
        'isRead': false,
        'data': {'kind': 'identity_verification'},
      });
      expect(notif.kind, 'identity_verification');
    });
  });
}
