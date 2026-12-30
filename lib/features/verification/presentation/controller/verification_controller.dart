import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/core/network/api_envelope.dart';
import 'package:travel_seluna_app/core/network/token_manager.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';
import 'package:travel_seluna_app/data/models/user_model.dart';
import 'package:travel_seluna_app/data/models/verification_models.dart';
import 'package:travel_seluna_app/data/repositories/verification_repository.dart';
import 'package:travel_seluna_app/features/verification/presentation/screen/veriff_web_view_screen.dart';
import 'package:travel_seluna_app/services/storage/shared_preferences_service.dart';
import 'package:travel_seluna_app/shared/controllers/base_controller.dart';

class VerificationController extends BaseController with WidgetsBindingObserver {
  VerificationController({
    VerificationRepository? repository,
    SharedPreferencesService? storage,
    TokenManager? tokenManager,
    Future<bool> Function(String url)? launchBrowser,
    Future<void> Function()? closeBrowser,
    this.autoLoad = true,
    this.pollInterval = const Duration(seconds: 5),
    this.maxWait = const Duration(minutes: 15),
  })  : _repositoryOverride = repository,
        _storageOverride = storage,
        _tokenManagerOverride = tokenManager,
        _launchBrowser = launchBrowser,
        _closeBrowser = closeBrowser;

  final VerificationRepository? _repositoryOverride;
  final SharedPreferencesService? _storageOverride;
  final TokenManager? _tokenManagerOverride;
  final Future<bool> Function(String url)? _launchBrowser;
  final Future<void> Function()? _closeBrowser;
  final bool autoLoad;

  /// How often the status is checked while Veriff is open or deciding.
  final Duration pollInterval;

  /// Stop checking by itself after this long; "Check status" still works.
  final Duration maxWait;

  VerificationRepository get _repository =>
      _repositoryOverride ?? Get.find<VerificationRepository>();
  SharedPreferencesService get _storage =>
      _storageOverride ?? Get.find<SharedPreferencesService>();
  TokenManager get _tokenManager =>
      _tokenManagerOverride ?? Get.find<TokenManager>();

  final Rxn<VerificationStatusModel> status = Rxn<VerificationStatusModel>();
  final RxBool isStartingSession = false.obs;
  final RxBool isCheckingStatus = false.obs;
  final RxBool isRequestingReview = false.obs;
  final RxBool isVerifiedSuccess = false.obs;
  final RxBool manualReviewBlocked = false.obs;
  final RxString inlineError = ''.obs;

  /// True from the moment Veriff's screen closes until a decision arrives:
  /// the screen shows "Checking your result" instead of the start button.
  final RxBool isWaitingForDecision = false.obs;

  /// Veriff statuses after which nothing changes without the user acting.
  static const _finalStatuses = {
    'approved',
    'declined',
    'expired',
    'abandoned',
    'resubmission_requested',
  };

  bool _awaitingVeriffResult = false;
  Timer? _pollTimer;
  DateTime? _waitStartedAt;
  bool _statusRequestInFlight = false;

  bool get isAwaitingVeriffResult => _awaitingVeriffResult;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    if (autoLoad) {
      fetchStatus();
    }
  }

  /// While Veriff is open or deciding, the status is checked every
  /// [pollInterval] and as soon as the app is in front again.
  ///
  /// Polling is needed because:
  /// - on iOS the in-app browser (SFSafariViewController) runs inside the app,
  ///   so closing it does not pause and resume the app;
  /// - Veriff sends its decision to the backend a few seconds (sometimes
  ///   minutes) after the user finishes, so one check on return is too early.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_awaitingVeriffResult && state == AppLifecycleState.resumed) {
      _checkWhileWaiting();
    }
  }

  void _startWaitingForResult() {
    _awaitingVeriffResult = true;
    _waitStartedAt = DateTime.now();
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(pollInterval, (_) => _checkWhileWaiting());
  }

  void stopWaitingForResult() {
    _awaitingVeriffResult = false;
    isWaitingForDecision.value = false;
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  Future<void> _checkWhileWaiting() async {
    if (!_awaitingVeriffResult || _statusRequestInFlight) return;
    final started = _waitStartedAt;
    if (started != null && DateTime.now().difference(started) > maxWait) {
      stopWaitingForResult();
      return;
    }
    await fetchStatus(redirectIfApproved: true, silent: true);
  }

  Future<void> _closeVeriffBrowser() async {
    try {
      if (_closeBrowser != null) {
        await _closeBrowser();
      } else {
        closeVeriffWebView();
      }
    } catch (_) {
      // Nothing to close, or the platform cannot close it: the user can.
    }
  }

  /// [silent] skips the loading state, for background checks.
  Future<void> fetchStatus({
    bool redirectIfApproved = true,
    bool silent = false,
  }) async {
    if (_statusRequestInFlight && silent) return;
    try {
      _statusRequestInFlight = true;
      if (!silent) isCheckingStatus.value = true;
      inlineError.value = '';
      final result = await _repository.getStatus();
      status.value = result;
      await _syncStoredUser(result);
      final decided = result.isApproved ||
          _finalStatuses.contains(result.verificationStatus);
      if (decided && _awaitingVeriffResult) {
        // Veriff has decided: close its browser so the user sees the result.
        stopWaitingForResult();
        await _closeVeriffBrowser();
      }
      if (result.isApproved && redirectIfApproved) {
        await _handleApproved();
      }
    } on ApiException catch (e) {
      if (!e.isIdentityNotVerified && !silent) {
        inlineError.value = e.message;
      }
    } catch (_) {
      if (!silent) {
        inlineError.value =
            'Could not check verification status. Please try again.';
      }
    } finally {
      _statusRequestInFlight = false;
      if (!silent) isCheckingStatus.value = false;
    }
  }

  Future<void> startVerification() async {
    if (isStartingSession.value) return;
    try {
      isStartingSession.value = true;
      inlineError.value = '';
      final session = await _repository.createSession();
      if (session.url.isEmpty) {
        inlineError.value = "Couldn't start verification. Please try again.";
        return;
      }
      final launched = _launchBrowser != null
          ? await _launchBrowser(session.url)
          : openVeriffWebView(session.url, onFinished: onVeriffClosed);
      if (!launched) {
        inlineError.value = "Couldn't open verification page. Please try again.";
        return;
      }
      _startWaitingForResult();
    } on ApiException catch (e) {
      if (e.code == 'IDENTITY_ALREADY_VERIFIED' || e.statusCode == 409) {
        await fetchStatus(redirectIfApproved: true);
      } else if (e.code == 'UPSTREAM_ERROR' ||
          e.statusCode == 502 ||
          e.statusCode == 503) {
        inlineError.value = "Couldn't start verification. Please try again.";
      } else {
        inlineError.value = e.message;
      }
    } catch (_) {
      inlineError.value = "Couldn't start verification. Please try again.";
    } finally {
      isStartingSession.value = false;
    }
  }

  /// Veriff's screen closed. [completed] is true when Veriff finished and
  /// sent the user back; false when the user closed it. Check now either way;
  /// the poll keeps going because the decision can reach the backend later.
  Future<void> onVeriffClosed(bool completed) async {
    if (!_awaitingVeriffResult) return;
    isWaitingForDecision.value = completed;
    await fetchStatus(redirectIfApproved: true, silent: true);
  }

  Future<void> requestManualReview() async {
    if (isRequestingReview.value) return;
    try {
      isRequestingReview.value = true;
      inlineError.value = '';
      final updated = await _repository.requestManualReview();
      status.value = updated;
      await _syncStoredUser(updated);
      if (updated.isApproved) {
        await _handleApproved();
      }
    } on ApiException catch (e) {
      if (e.code == 'MANUAL_REVIEW_NOT_ALLOWED' ||
          e.statusCode == 400 ||
          e.statusCode == 403) {
        manualReviewBlocked.value = true;
        inlineError.value = e.message;
      } else {
        inlineError.value = e.message;
      }
    } catch (_) {
      inlineError.value = 'Could not request manual review. Please try again.';
    } finally {
      isRequestingReview.value = false;
    }
  }

  Future<void> _syncStoredUser(VerificationStatusModel model) async {
    if (!Get.isRegistered<SharedPreferencesService>() &&
        _storageOverride == null) {
      return;
    }
    final existing = _storage.getUser() ?? UserModel();
    await _storage.saveUser(
      existing.copyWith(
        identityVerified: model.identityVerified,
        ageVerified: model.ageVerified,
        verificationStatus: model.verificationStatus,
        verificationRequired: !model.isApproved,
      ),
    );
  }

  Future<void> _handleApproved() async {
    isVerifiedSuccess.value = true;
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (Get.currentRoute == AppRoutes.verifyIdentity) {
      Get.offAllNamed<dynamic>(AppRoutes.mainBottomNavScreen);
    }
  }

  Future<void> logout() async {
    stopWaitingForResult();
    await _tokenManager.clear();
    await _storage.clearUser();
    Get.offAllNamed<dynamic>(AppRoutes.authWelcome);
  }

  @override
  void onClose() {
    stopWaitingForResult();
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }
}
