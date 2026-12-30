import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/data/models/verification_models.dart';
import 'package:travel_seluna_app/data/repositories/verification_repository.dart';
import 'package:travel_seluna_app/features/verification/presentation/controller/verification_controller.dart';
import 'package:travel_seluna_app/features/verification/presentation/screen/verify_identity_screen.dart';

class _FakeVerificationRepo extends VerificationRepository {
  @override
  Future<VerificationStatusModel> getStatus() async =>
      const VerificationStatusModel(
        verified: false,
        identityVerified: false,
        ageVerified: false,
        verificationStatus: 'none',
        canRetry: true,
        canRequestManualReview: false,
      );
}

VerificationStatusModel _status(
  String state, {
  String? reason,
  bool canRetry = true,
  bool canReview = false,
}) {
  return VerificationStatusModel(
    verified: state == 'approved',
    identityVerified: state == 'approved',
    ageVerified: state == 'approved',
    verificationStatus: state,
    verificationDeclineReason: reason,
    canRetry: canRetry,
    canRequestManualReview: canReview,
  );
}

Widget _wrap(VerificationController controller) {
  return GetMaterialApp(
    home: VerifyIdentityScreen(controller: controller),
  );
}

void main() {
  setUp(() {
    Get.testMode = true;
  });

  tearDown(() {
    Get.reset();
  });

  group('VerifyIdentityScreen states', () {
    testWidgets('renders none state with Verify identity button and disclaimer', (tester) async {
      final ctrl = VerificationController(
        repository: _FakeVerificationRepo(),
        autoLoad: false,
      );
      ctrl.status.value = _status('none');

      await tester.pumpWidget(_wrap(ctrl));
      await tester.pump();

      expect(find.text('Verify your identity'), findsOneWidget);
      expect(find.text('Verify identity'), findsOneWidget);
      expect(
        find.text('No ID or selfie images are stored by Seluna.'),
        findsOneWidget,
      );
      expect(find.text('Log out'), findsOneWidget);
    });

    testWidgets('renders pending state with Continue verification and Check status', (tester) async {
      final ctrl = VerificationController(
        repository: _FakeVerificationRepo(),
        autoLoad: false,
      );
      ctrl.status.value = _status('pending');

      await tester.pumpWidget(_wrap(ctrl));
      await tester.pump();

      expect(
        find.text("Verification in progress, continue when you're ready."),
        findsOneWidget,
      );
      expect(find.text('Continue verification'), findsOneWidget);
      expect(find.text('Check status'), findsOneWidget);
    });

    testWidgets('renders review and manual_review_requested states', (tester) async {
      final ctrl = VerificationController(
        repository: _FakeVerificationRepo(),
        autoLoad: false,
      );
      ctrl.status.value = _status('manual_review_requested');

      await tester.pumpWidget(_wrap(ctrl));
      await tester.pump();

      expect(
        find.text("Your verification is under review. We'll notify you."),
        findsOneWidget,
      );
      expect(find.text('Check status'), findsOneWidget);
    });

    testWidgets('renders expired state with Request manual review only when allowed', (tester) async {
      final ctrl = VerificationController(
        repository: _FakeVerificationRepo(),
        autoLoad: false,
      );
      ctrl.status.value = _status('expired', canReview: false);

      await tester.pumpWidget(_wrap(ctrl));
      await tester.pump();

      expect(find.text('Try again'), findsOneWidget);
      expect(find.text('Request manual review'), findsNothing);

      ctrl.status.value = _status('expired', canReview: true);
      await tester.pump();
      expect(find.text('Request manual review'), findsOneWidget);
    });

    testWidgets('renders resubmission_requested state', (tester) async {
      final ctrl = VerificationController(
        repository: _FakeVerificationRepo(),
        autoLoad: false,
      );
      ctrl.status.value = _status('resubmission_requested', canReview: true);

      await tester.pumpWidget(_wrap(ctrl));
      await tester.pump();

      expect(
        find.text('Please resubmit your verification to continue.'),
        findsOneWidget,
      );
      expect(find.text('Resubmit'), findsOneWidget);
      expect(find.text('Request manual review'), findsOneWidget);
    });

    testWidgets('renders declined + veriff_declined state', (tester) async {
      final ctrl = VerificationController(
        repository: _FakeVerificationRepo(),
        autoLoad: false,
      );
      ctrl.status.value = _status(
        'declined',
        reason: 'veriff_declined',
        canReview: true,
      );

      await tester.pumpWidget(_wrap(ctrl));
      await tester.pump();

      expect(
        find.text(
          "We couldn't verify your ID. You can try again or request a manual review.",
        ),
        findsOneWidget,
      );
      expect(find.text('Try again'), findsOneWidget);
      expect(find.text('Request manual review'), findsOneWidget);
    });

    testWidgets('renders declined + under_age state with Contact support and no retry', (tester) async {
      final ctrl = VerificationController(
        repository: _FakeVerificationRepo(),
        autoLoad: false,
      );
      ctrl.status.value = _status('declined', reason: 'under_age', canReview: true);

      await tester.pumpWidget(_wrap(ctrl));
      await tester.pump();

      expect(
        find.text('Seluna is for members aged 18 and over.'),
        findsOneWidget,
      );
      expect(find.text('Contact support'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
      expect(find.text('Request manual review'), findsNothing);
    });

    testWidgets('renders declined + gender_not_eligible with Delete account only', (tester) async {
      final ctrl = VerificationController(
        repository: _FakeVerificationRepo(),
        autoLoad: false,
      );
      ctrl.status.value = _status(
        'declined',
        reason: 'gender_not_eligible',
        canRetry: false,
        canReview: false,
      );

      await tester.pumpWidget(_wrap(ctrl));
      await tester.pump();

      expect(
        find.text(
          "Seluna is a community for women only, so we couldn't verify this account.",
        ),
        findsOneWidget,
      );
      expect(find.text('Delete account'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
      expect(find.text('Request manual review'), findsNothing);
    });

    testWidgets('renders approved state', (tester) async {
      final ctrl = VerificationController(
        repository: _FakeVerificationRepo(),
        autoLoad: false,
      );
      ctrl.status.value = _status('approved');

      await tester.pumpWidget(_wrap(ctrl));
      await tester.pump();

      expect(find.text("You're verified ✨"), findsOneWidget);
    });

    testWidgets('shows "Checking your result" after Veriff finishes', (tester) async {
      final ctrl = VerificationController(
        repository: _FakeVerificationRepo(),
        autoLoad: false,
      );
      ctrl.status.value = _status('pending');
      ctrl.isWaitingForDecision.value = true;

      await tester.pumpWidget(_wrap(ctrl));
      await tester.pump();

      expect(find.text('Checking your result'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.text('Continue verification'), findsNothing);
    });

    testWidgets("shows Veriff's decline reason", (tester) async {
      final ctrl = VerificationController(
        repository: _FakeVerificationRepo(),
        autoLoad: false,
      );
      ctrl.status.value = _status('declined', reason: 'veriff_declined')
          .copyWith(
        verificationDeclineDetail:
            'The document has expired. Please use a valid ID.',
      );

      await tester.pumpWidget(_wrap(ctrl));
      await tester.pump();

      expect(find.text('Verification declined'), findsOneWidget);
      expect(
        find.text('The document has expired. Please use a valid ID.'),
        findsOneWidget,
      );
      expect(find.text('Try again'), findsOneWidget);
    });
  });
}
