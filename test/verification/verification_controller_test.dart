import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/core/network/api_envelope.dart';
import 'package:travel_seluna_app/data/models/verification_models.dart';
import 'package:travel_seluna_app/data/repositories/verification_repository.dart';
import 'package:travel_seluna_app/features/verification/presentation/controller/verification_controller.dart';

class _MockVerificationRepo extends VerificationRepository {
  VerificationStatusModel statusResult = const VerificationStatusModel(
    verified: false,
    identityVerified: false,
    ageVerified: false,
    verificationStatus: 'none',
    canRetry: true,
    canRequestManualReview: false,
  );
  ApiException? sessionError;
  ApiException? reviewError;
  int statusCalls = 0;

  @override
  Future<VerificationStatusModel> getStatus() async {
    statusCalls++;
    return statusResult;
  }

  @override
  Future<VerificationSessionModel> createSession({String? returnUrl}) async {
    if (sessionError != null) throw sessionError!;
    return const VerificationSessionModel(
      url: 'https://magic.veriff.me/v/test',
      sessionId: 'sess-123',
    );
  }

  @override
  Future<VerificationStatusModel> requestManualReview() async {
    if (reviewError != null) throw reviewError!;
    return statusResult;
  }
}

void main() {
  setUp(() {
    Get.testMode = true;
  });

  tearDown(() {
    Get.reset();
  });

  group('VerificationController error and state handling', () {
    test('checks once on return from Veriff, not when the browser opens', () async {
      final repo = _MockVerificationRepo();
      final ctrl = VerificationController(
        repository: repo,
        autoLoad: false,
        launchBrowser: (_) async => true,
      );

      await ctrl.startVerification();
      expect(repo.statusCalls, 0);

      // A permission dialog resumes without pausing and must not count.
      ctrl.didChangeAppLifecycleState(AppLifecycleState.resumed);
      expect(repo.statusCalls, 0);

      ctrl.didChangeAppLifecycleState(AppLifecycleState.paused);
      ctrl.didChangeAppLifecycleState(AppLifecycleState.resumed);
      ctrl.didChangeAppLifecycleState(AppLifecycleState.paused);
      ctrl.didChangeAppLifecycleState(AppLifecycleState.resumed);
      expect(repo.statusCalls, 1);
    });

    test('409 IDENTITY_ALREADY_VERIFIED refreshes status and sets verified', () async {
      final repo = _MockVerificationRepo()
        ..sessionError = ApiException(
          statusCode: 409,
          code: 'IDENTITY_ALREADY_VERIFIED',
          message: 'Already verified',
        )
        ..statusResult = const VerificationStatusModel(
          verified: true,
          identityVerified: true,
          ageVerified: true,
          verificationStatus: 'approved',
          canRetry: false,
          canRequestManualReview: false,
        );

      final ctrl = VerificationController(
        repository: repo,
        autoLoad: false,
      );

      await ctrl.startVerification();

      expect(ctrl.status.value?.isApproved, isTrue);
      expect(ctrl.isVerifiedSuccess.value, isTrue);
      expect(ctrl.inlineError.value, isEmpty);
    });

    test('503 UPSTREAM_ERROR sets retryable error message', () async {
      final repo = _MockVerificationRepo()
        ..sessionError = ApiException(
          statusCode: 503,
          code: 'UPSTREAM_ERROR',
          message: 'Veriff unavailable',
        );

      final ctrl = VerificationController(
        repository: repo,
        autoLoad: false,
      );

      await ctrl.startVerification();

      expect(
        ctrl.inlineError.value,
        "Couldn't start verification. Please try again.",
      );
    });

    test('403 MANUAL_REVIEW_NOT_ALLOWED hides manual review button and shows message', () async {
      final repo = _MockVerificationRepo()
        ..reviewError = ApiException(
          statusCode: 403,
          code: 'MANUAL_REVIEW_NOT_ALLOWED',
          message: 'Manual review is not available for this account.',
        );

      final ctrl = VerificationController(
        repository: repo,
        autoLoad: false,
      );

      await ctrl.requestManualReview();

      expect(ctrl.manualReviewBlocked.value, isTrue);
      expect(
        ctrl.inlineError.value,
        'Manual review is not available for this account.',
      );
    });
  });
}
