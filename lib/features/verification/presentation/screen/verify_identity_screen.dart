import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:travel_seluna_app/core/network/api_interceptor.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';
import 'package:travel_seluna_app/features/verification/presentation/controller/verification_controller.dart';
import 'package:travel_seluna_app/utils/constants/app_colors.dart';
import 'package:travel_seluna_app/utils/constants/app_icons.dart';

class VerifyIdentityScreen extends StatelessWidget {
  const VerifyIdentityScreen({super.key, this.controller});

  final VerificationController? controller;

  @override
  Widget build(BuildContext context) {
    final ctrl = controller ?? Get.find<VerificationController>();
    const colors = ThemeColor.dark;

    return Scaffold(
      backgroundColor: colors.background,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          color: colors.background,
          gradient: colors.bgGradient,
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: MediaQuery.of(context).size.height -
                    MediaQuery.of(context).padding.top -
                    MediaQuery.of(context).padding.bottom -
                    40,
              ),
              child: IntrinsicHeight(
                child: Column(
                  children: [
                    const SizedBox(height: 12),
                    // Crescent moon brand mark
                    SvgPicture.asset(
                      AppIcons.appLogo,
                      height: 36,
                    ),
                    const Spacer(),
                    Obx(() => _buildCard(context, ctrl, colors)),
                    const Spacer(),
                    const SizedBox(height: 16),
                    Text(
                      'No ID or selfie images are stored by Seluna.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: colors.textSubtle,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: ctrl.logout,
                      child: Text(
                        'Log out',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: colors.textMuted,
                        ),
                      ),
                    ),
                    // Debug builds only: lets you look around the app without Veriff.
                    if (kDebugMode)
                      TextButton(
                        onPressed: () {
                          ApiInterceptor.debugBypassIdentityGate = true;
                          Get.offAllNamed<dynamic>(AppRoutes.mainBottomNavScreen);
                        },
                        child: Text(
                          'Skip (debug only)',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: colors.primary,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCard(
    BuildContext context,
    VerificationController ctrl,
    ThemeColor colors,
  ) {
    final model = ctrl.status.value;
    final isApproved =
        ctrl.isVerifiedSuccess.value || (model?.isApproved ?? false);
    final isPolling = ctrl.isPolling.value;
    final isStarting = ctrl.isStartingSession.value;
    final isChecking = ctrl.isCheckingStatus.value;
    final isRequestingReview = ctrl.isRequestingReview.value;
    final inlineError = ctrl.inlineError.value;

    final statusKey = isApproved
        ? 'approved'
        : (model?.verificationStatus ?? 'none');
    final declineReason = model?.verificationDeclineReason;
    final canRequestManualReview =
        (model?.canRequestManualReview ?? false) &&
        !ctrl.manualReviewBlocked.value;

    final ui = _resolveStateUi(
      statusKey: statusKey,
      declineReason: declineReason,
      isPolling: isPolling,
      canRequestManualReview: canRequestManualReview,
      colors: colors,
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.border, width: 1),
        boxShadow: [
          BoxShadow(
            color: colors.primary.withValues(alpha: 0.18),
            blurRadius: 40,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 56px rounded-square surface3 shield badge
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: colors.surface3,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: colors.borderStrong, width: 1),
            ),
            child: Icon(
              isApproved ? Icons.verified_user_outlined : Icons.shield_outlined,
              color: isApproved ? colors.success : colors.primary,
              size: 28,
            ),
          ),
          const SizedBox(height: 16),

          // Status pill
          if (ui.pillLabel != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: ui.pillColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                ui.pillLabel!,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: ui.pillColor,
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],

          // Title
          Text(
            ui.title,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: colors.text,
            ),
          ),
          const SizedBox(height: 10),

          // Body message
          Text(
            ui.message,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              height: 1.5,
              color: colors.textMuted,
            ),
          ),

          if (isPolling) ...[
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: colors.warning,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Checking your verification…',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: colors.warning,
                  ),
                ),
              ],
            ),
          ],

          if (inlineError.isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: colors.danger.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: colors.danger.withValues(alpha: 0.4),
                ),
              ),
              child: Text(
                inlineError,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: colors.danger,
                ),
              ),
            ),
          ],

          if (ui.primaryLabel != null) ...[
            const SizedBox(height: 22),
            _PrimaryButton(
              label: ui.primaryLabel!,
              isLoading: ui.primaryAction == _PrimaryAction.checkStatus
                  ? isChecking
                  : isStarting,
              colors: colors,
              onPressed: () {
                if (ui.primaryAction == _PrimaryAction.checkStatus) {
                  ctrl.fetchStatus(redirectIfApproved: true);
                } else {
                  ctrl.startVerification();
                }
              },
            ),
          ],

          if (ui.secondaryLabel != null) ...[
            const SizedBox(height: 12),
            if (ui.secondaryIsDanger)
              _DangerButton(
                label: ui.secondaryLabel!,
                colors: colors,
                onPressed: () => Get.toNamed<dynamic>(AppRoutes.deleteAccount),
              )
            else
              _SecondaryButton(
                label: ui.secondaryLabel!,
                isLoading: ui.secondaryAction == _SecondaryAction.manualReview &&
                    isRequestingReview,
                colors: colors,
                onPressed: () {
                  switch (ui.secondaryAction!) {
                    case _SecondaryAction.checkStatus:
                      ctrl.fetchStatus(redirectIfApproved: true);
                    case _SecondaryAction.manualReview:
                      ctrl.requestManualReview();
                    case _SecondaryAction.contactSupport:
                      Get.toNamed<dynamic>(AppRoutes.helpSupport);
                    case _SecondaryAction.deleteAccount:
                      Get.toNamed<dynamic>(AppRoutes.deleteAccount);
                  }
                },
              ),
          ],
        ],
      ),
    );
  }

  _VerifyUiConfig _resolveStateUi({
    required String statusKey,
    required String? declineReason,
    required bool isPolling,
    required bool canRequestManualReview,
    required ThemeColor colors,
  }) {
    switch (statusKey) {
      case 'approved':
        return _VerifyUiConfig(
          title: "You're verified ✨",
          message: 'Welcome to Seluna. Taking you home…',
          pillLabel: 'Approved',
          pillColor: colors.success,
        );
      case 'pending':
        return _VerifyUiConfig(
          title: 'Verify your identity',
          message: "Verification in progress, continue when you're ready.",
          pillLabel: 'Pending',
          pillColor: colors.warning,
          primaryLabel: 'Continue verification',
          primaryAction: _PrimaryAction.startSession,
          secondaryLabel: isPolling ? null : 'Check status',
          secondaryAction: isPolling ? null : _SecondaryAction.checkStatus,
        );
      case 'review':
      case 'manual_review_requested':
        return _VerifyUiConfig(
          title: 'Under review',
          message: "Your verification is under review. We'll notify you.",
          pillLabel: 'Under review',
          pillColor: colors.warning,
          primaryLabel: 'Check status',
          primaryAction: _PrimaryAction.checkStatus,
        );
      case 'expired':
      case 'abandoned':
        return _VerifyUiConfig(
          title: 'Verification incomplete',
          message: 'Verification expired / was not finished. Please try again.',
          pillLabel: statusKey == 'expired' ? 'Expired' : 'Abandoned',
          pillColor: colors.danger,
          primaryLabel: 'Try again',
          primaryAction: _PrimaryAction.startSession,
          secondaryLabel:
              canRequestManualReview ? 'Request manual review' : null,
          secondaryAction:
              canRequestManualReview ? _SecondaryAction.manualReview : null,
        );
      case 'resubmission_requested':
        return _VerifyUiConfig(
          title: 'Resubmission required',
          message: 'Please resubmit your verification to continue.',
          pillLabel: 'Resubmission needed',
          pillColor: colors.warning,
          primaryLabel: 'Resubmit',
          primaryAction: _PrimaryAction.startSession,
          secondaryLabel:
              canRequestManualReview ? 'Request manual review' : null,
          secondaryAction:
              canRequestManualReview ? _SecondaryAction.manualReview : null,
        );
      case 'declined':
        if (declineReason == 'under_age') {
          return _VerifyUiConfig(
            title: 'Age requirement not met',
            message: 'Seluna is for members aged 18 and over.',
            pillLabel: 'Declined',
            pillColor: colors.danger,
            secondaryLabel: 'Contact support',
            secondaryAction: _SecondaryAction.contactSupport,
          );
        }
        if (declineReason == 'gender_not_eligible') {
          return _VerifyUiConfig(
            title: 'Account not eligible',
            message:
                "Seluna is a community for women only, so we couldn't verify this account.",
            pillLabel: 'Declined',
            pillColor: colors.danger,
            secondaryLabel: 'Delete account',
            secondaryAction: _SecondaryAction.deleteAccount,
            secondaryIsDanger: true,
          );
        }
        return _VerifyUiConfig(
          title: 'Verification declined',
          message:
              "We couldn't verify your ID. You can try again or request a manual review.",
          pillLabel: 'Declined',
          pillColor: colors.danger,
          primaryLabel: 'Try again',
          primaryAction: _PrimaryAction.startSession,
          secondaryLabel:
              canRequestManualReview ? 'Request manual review' : null,
          secondaryAction:
              canRequestManualReview ? _SecondaryAction.manualReview : null,
        );
      case 'none':
      default:
        return const _VerifyUiConfig(
          title: 'Verify your identity',
          message:
              "Seluna is a community for women. Confirm you're 18+ with a government ID and a selfie. Powered by Veriff.",
          primaryLabel: 'Verify identity',
          primaryAction: _PrimaryAction.startSession,
        );
    }
  }
}

enum _PrimaryAction { startSession, checkStatus }

enum _SecondaryAction {
  checkStatus,
  manualReview,
  contactSupport,
  deleteAccount,
}

class _VerifyUiConfig {
  final String title;
  final String message;
  final String? pillLabel;
  final Color pillColor;
  final String? primaryLabel;
  final _PrimaryAction? primaryAction;
  final String? secondaryLabel;
  final _SecondaryAction? secondaryAction;
  final bool secondaryIsDanger;

  const _VerifyUiConfig({
    required this.title,
    required this.message,
    this.pillLabel,
    this.pillColor = Colors.transparent,
    this.primaryLabel,
    this.primaryAction,
    this.secondaryLabel,
    this.secondaryAction,
    this.secondaryIsDanger = false,
  });
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({
    required this.label,
    required this.isLoading,
    required this.colors,
    required this.onPressed,
  });

  final String label;
  final bool isLoading;
  final ThemeColor colors;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: colors.primaryButtonGradient,
          borderRadius: BorderRadius.circular(14),
        ),
        child: ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            disabledBackgroundColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: isLoading
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: colors.onPrimary,
                  ),
                )
              : Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: colors.onPrimary,
                  ),
                ),
        ),
      ),
    );
  }
}

class _SecondaryButton extends StatelessWidget {
  const _SecondaryButton({
    required this.label,
    required this.isLoading,
    required this.colors,
    required this.onPressed,
  });

  final String label;
  final bool isLoading;
  final ThemeColor colors;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton(
        onPressed: isLoading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: colors.surfaceSecondary,
          side: BorderSide(color: colors.border, width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: isLoading
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: colors.text,
                ),
              )
            : Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: colors.text,
                ),
              ),
      ),
    );
  }
}

class _DangerButton extends StatelessWidget {
  const _DangerButton({
    required this.label,
    required this.colors,
    required this.onPressed,
  });

  final String label;
  final ThemeColor colors;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.transparent,
          side: BorderSide(color: colors.danger, width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: colors.danger,
          ),
        ),
      ),
    );
  }
}
