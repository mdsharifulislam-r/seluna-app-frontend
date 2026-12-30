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
    test('does not check when the browser opens, checks on resume', () async {
      final repo = _MockVerificationRepo();
      final ctrl = VerificationController(
        repository: repo,
        autoLoad: false,
        launchBrowser: (_) async => true,
        closeBrowser: () async {},
        pollInterval: const Duration(hours: 1),
      );

      ctrl.didChangeAppLifecycleState(AppLifecycleState.resumed);
      expect(repo.statusCalls, 0, reason: 'not waiting for Veriff yet');

      await ctrl.startVerification();
      expect(repo.statusCalls, 0);
      expect(ctrl.isAwaitingVeriffResult, isTrue);

      // On iOS the in-app browser never pauses the app: resume alone counts.
      ctrl.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await Future<void>.delayed(Duration.zero);
      expect(repo.statusCalls, 1);

      ctrl.stopWaitingForResult();
    });

    test('keeps checking until Veriff decides, then closes the browser', () async {
      final repo = _MockVerificationRepo()
        ..statusResult = const VerificationStatusModel(
          verified: false,
          identityVerified: false,
          ageVerified: false,
          verificationStatus: 'pending',
          canRetry: true,
          canRequestManualReview: false,
        );
      var closed = 0;
      final ctrl = VerificationController(
        repository: repo,
        autoLoad: false,
        launchBrowser: (_) async => true,
        closeBrowser: () async => closed++,
        pollInterval: const Duration(milliseconds: 20),
      );

      await ctrl.startVerification();
      await Future<void>.delayed(const Duration(milliseconds: 70));
      expect(repo.statusCalls, greaterThanOrEqualTo(2));
      expect(ctrl.isAwaitingVeriffResult, isTrue, reason: 'still pending');
      expect(closed, 0);

      // the webhook arrives: Veriff approved
      repo.statusResult = const VerificationStatusModel(
        verified: true,
        identityVerified: true,
        ageVerified: true,
        verificationStatus: 'approved',
        canRetry: false,
        canRequestManualReview: false,
      );
      await Future<void>.delayed(const Duration(milliseconds: 1100));

      expect(ctrl.isAwaitingVeriffResult, isFalse);
      expect(closed, 1);
      expect(ctrl.isVerifiedSuccess.value, isTrue);

      final callsAfterDecision = repo.statusCalls;
      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(repo.statusCalls, callsAfterDecision, reason: 'polling stopped');
    });

    test('a decline also stops checking and closes the browser', () async {
      final repo = _MockVerificationRepo()
        ..statusResult = const VerificationStatusModel(
          verified: false,
          identityVerified: false,
          ageVerified: false,
          verificationStatus: 'declined',
          canRetry: true,
          canRequestManualReview: true,
        );
      var closed = 0;
      final ctrl = VerificationController(
        repository: repo,
        autoLoad: false,
        launchBrowser: (_) async => true,
        closeBrowser: () async => closed++,
        pollInterval: const Duration(milliseconds: 20),
      );

      await ctrl.startVerification();
      await Future<void>.delayed(const Duration(milliseconds: 60));

      expect(ctrl.isAwaitingVeriffResult, isFalse);
      expect(closed, 1);
      expect(ctrl.isVerifiedSuccess.value, isFalse);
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
