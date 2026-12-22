import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/core/network/api_envelope.dart';
import 'package:travel_seluna_app/core/network/token_manager.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';
import 'package:travel_seluna_app/data/models/user_model.dart';
import 'package:travel_seluna_app/data/models/verification_models.dart';
import 'package:travel_seluna_app/data/repositories/verification_repository.dart';
import 'package:travel_seluna_app/services/launcher/url_launcher_helper.dart';
import 'package:travel_seluna_app/services/storage/shared_preferences_service.dart';
import 'package:travel_seluna_app/shared/controllers/base_controller.dart';
import 'package:url_launcher/url_launcher.dart';

class VerificationController extends BaseController with WidgetsBindingObserver {
  VerificationController({
    VerificationRepository? repository,
    SharedPreferencesService? storage,
    TokenManager? tokenManager,
    Future<bool> Function(String url)? launchBrowser,
    this.autoLoad = true,
  })  : _repositoryOverride = repository,
        _storageOverride = storage,
        _tokenManagerOverride = tokenManager,
        _launchBrowser = launchBrowser;

  final VerificationRepository? _repositoryOverride;
  final SharedPreferencesService? _storageOverride;
  final TokenManager? _tokenManagerOverride;
  final Future<bool> Function(String url)? _launchBrowser;
  final bool autoLoad;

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

  bool _awaitingVeriffReturn = false;
  bool _leftApp = false;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    if (autoLoad) {
      fetchStatus();
    }
  }

  /// The status is checked once when the screen opens and once when the user
  /// comes back from Veriff. After that only "Check status" checks again.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_awaitingVeriffReturn) return;
    if (state == AppLifecycleState.paused) {
      _leftApp = true;
    } else if (state == AppLifecycleState.resumed && _leftApp) {
      // Requiring a pause first ignores permission dialogs, which also resume.
      _awaitingVeriffReturn = false;
      _leftApp = false;
      fetchStatus(redirectIfApproved: true);
    }
  }

  Future<void> fetchStatus({bool redirectIfApproved = true}) async {
    try {
      isCheckingStatus.value = true;
      inlineError.value = '';
      final result = await _repository.getStatus();
      status.value = result;
      await _syncStoredUser(result);
      if (result.isApproved && redirectIfApproved) {
        await _handleApproved();
      }
    } on ApiException catch (e) {
      if (!e.isIdentityNotVerified) {
        inlineError.value = e.message;
      }
    } catch (_) {
      inlineError.value = 'Could not check verification status. Please try again.';
    } finally {
      isCheckingStatus.value = false;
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
      _awaitingVeriffReturn = true;
      _leftApp = false;
      final launched = _launchBrowser != null
          ? await _launchBrowser(session.url)
          : await UrlLauncherHelper.open(
              session.url,
              mode: LaunchMode.inAppBrowserView,
            );
      if (!launched) {
        _awaitingVeriffReturn = false;
        inlineError.value = "Couldn't open verification page. Please try again.";
        return;
      }
    } on ApiException catch (e) {
      _awaitingVeriffReturn = false;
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
      _awaitingVeriffReturn = false;
      inlineError.value = "Couldn't start verification. Please try again.";
    } finally {
      isStartingSession.value = false;
    }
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
    await _tokenManager.clear();
    await _storage.clearUser();
    Get.offAllNamed<dynamic>(AppRoutes.authWelcome);
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }
}
