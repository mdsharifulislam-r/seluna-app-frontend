import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/dialogs/common_snackbar.dart';
import 'package:travel_seluna_app/core/network/api_envelope.dart';
import 'package:travel_seluna_app/core/network/token_manager.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';
import 'package:travel_seluna_app/data/models/auth_models.dart';
import 'package:travel_seluna_app/data/models/user_model.dart';
import 'package:travel_seluna_app/data/repositories/auth_repository.dart';
import 'package:travel_seluna_app/data/repositories/profile_repository.dart';
import 'package:travel_seluna_app/services/storage/shared_preferences_service.dart';
import 'package:travel_seluna_app/shared/controllers/base_controller.dart';
import 'package:travel_seluna_app/component/pickers/common_country_picker.dart';
import 'package:travel_seluna_app/utils/app_log/app_log.dart';
import 'package:image_picker/image_picker.dart';

class AuthController extends BaseController {
  final AuthRepository _authRepository = Get.find<AuthRepository>();
  final ProfileRepository _profileRepository = Get.find<ProfileRepository>();
  final SharedPreferencesService _storage = Get.find<SharedPreferencesService>();
  final TokenManager _tokenManager = Get.find<TokenManager>();

  List<String> tabList = ['All', 'new', 'old'];

  RxBool loginLoading = false.obs;

  final loginFormKey = GlobalKey<FormState>();
  final registerFormKey = GlobalKey<FormState>();
  final forgotPasswordFormKey = GlobalKey<FormState>();
  final otpFormKey = GlobalKey<FormState>();
  final changePasswordFormKey = GlobalKey<FormState>();
  final resetPasswordFormKey = GlobalKey<FormState>();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final nameController = TextEditingController();
  final otpController = TextEditingController();

  final currentPasswordTEController = TextEditingController();
  final newPasswordTEController = TextEditingController();
  final confirmNewPasswordTEController = TextEditingController();

  final RxBool isSwitchOn = false.obs;
  final RxInt currentTabIndex = 0.obs;

  final phoneController = TextEditingController();
  final RxDouble appRating = 5.0.obs;
  final RxBool obscurePassword = true.obs;

  /// Resets email/password inputs shared between login and sign-up.
  void clearCredentialFields() {
    emailController.clear();
    passwordController.clear();
    confirmNewPasswordTEController.clear();
  }
  /// Clears everything typed or picked during login / sign-up / onboarding.
  /// The controller is permanent, so call this when a session ends.
  void resetSession() {
    emailController.clear();
    passwordController.clear();
    nameController.clear();
    otpController.clear();
    phoneController.clear();
    currentPasswordTEController.clear();
    newPasswordTEController.clear();
    confirmNewPasswordTEController.clear();
    obscurePassword.value = true;
    selectedImages.clear();
    selectedCountry.value = null;
    selectedDate.value = null;
  }

  final Rxn<CountryModel> selectedCountry = Rxn<CountryModel>();
  final Rxn<DateTime> selectedDate = Rxn<DateTime>();
  final RxList<File> selectedImages = <File>[].obs;
  final ImagePicker _picker = ImagePicker();

  String? currentUserId;
  String? resetToken;
  String? registeredEmail;

  Future<void> pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85, // Ensures valid JPEG output
      );
      if (image != null) {
        selectedImages.add(File(image.path));
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
    }
  }

  void removeImage(int index) {
    if (index >= 0 && index < selectedImages.length) {
      selectedImages.removeAt(index);
    }
  }

  Future<void> submitLogin() async {
    debugPrint("--> [Login] submitLogin button clicked");
    AppLog.info("Login Button Clicked");

    if (isLoading.value) return;

    final isValid = loginFormKey.currentState?.validate() ?? false;
    if (!isValid) return;

    try {
      await runWithLoading(() async {
        final authRes = await _authRepository.login(
          email: emailController.text.trim(),
          password: passwordController.text,
        );

        if (authRes.accessToken.isNotEmpty) {
          await _tokenManager.saveTokens(
            accessToken: authRes.accessToken,
            refreshToken: authRes.refreshToken,
          );
          // Baseline save immediately so app restart stays logged in even if getProfile fails
          final baseUser = UserModel(
            id: authRes.user?.id,
            email: authRes.user?.email ?? emailController.text.trim(),
            name: authRes.user?.name ??
                emailController.text.trim().split('@').first.capitalizeFirst,
            token: authRes.accessToken,
            profileImage: authRes.user?.resolvedImageUrl,
            identityVerified: authRes.user?.identityVerified ?? false,
            verificationStatus: authRes.user?.verificationStatus ?? 'none',
            verificationRequired: authRes.user?.verificationRequired ?? false,
          );
          await _storage.saveUser(baseUser);
        }

        var needsIdentityVerification =
            authRes.user?.verificationRequired ?? false;

        // Fetch full profile data
        try {
          final profile = await _profileRepository.getProfile();
          currentUserId = profile.id;
          final isFullyVerified =
              profile.identityVerified && profile.ageVerified;
          if (!isFullyVerified && (authRes.user?.verificationRequired ?? true)) {
            needsIdentityVerification = authRes.user?.verificationRequired ??
                !isFullyVerified;
          } else if (isFullyVerified) {
            needsIdentityVerification = false;
          }

          final user = UserModel(
            id: profile.id,
            name: profile.name ??
                emailController.text.trim().split('@').first.capitalizeFirst,
            email: profile.email,
            token: authRes.accessToken,
            profileImage: profile.resolvedImageUrl,
            identityVerified: profile.identityVerified,
            ageVerified: profile.ageVerified,
            verificationStatus: profile.verificationStatus,
            verificationRequired: needsIdentityVerification,
          );
          await _storage.saveUser(user);

          if (!profile.isOnboardingCompleted) {
            Get.offAllNamed(AppRoutes.onboardingName);
            return;
          }
        } catch (e) {
          debugPrint("Profile fetch error after login: $e");
          if (authRes.user != null && !authRes.user!.onboardingComplete) {
            Get.offAllNamed(AppRoutes.onboardingName);
            return;
          }
        }

        if (needsIdentityVerification) {
          Get.offAllNamed(AppRoutes.verifyIdentity);
          return;
        }

        Get.offAllNamed(AppRoutes.mainBottomNavScreen);
      });
    } on ApiException catch (error) {
      if (error.isUnverifiedAccount) {
        registeredEmail = emailController.text.trim();
        CommonSnackbar.showWarning(
          title: "Account Unverified",
          message: error.message,
        );
        Get.toNamed(
          AppRoutes.otpVerification,
          arguments: {'from': 'register', 'email': registeredEmail},
        );
      } else {
        CommonSnackbar.showError(
          title: 'Login Error',
          message: error.toString(),
        );
      }
    } catch (error) {
      CommonSnackbar.showError(title: 'Error', message: error.toString());
    }
  }

  Future<void> submitRegister() async {
    debugPrint("--> [Register] submitRegister button clicked");
    if (isLoading.value) return;

    final isValid = registerFormKey.currentState?.validate() ?? false;
    if (!isValid) return;

    try {
      await runWithLoading(() async {
        final email = await _authRepository.register(
          email: emailController.text.trim(),
          password: passwordController.text,
          name: nameController.text.trim().isNotEmpty
              ? nameController.text.trim()
              : null,
        );
        registeredEmail = email;
        Get.toNamed(
          AppRoutes.otpVerification,
          arguments: {'from': 'register', 'email': email},
        );
      });
    } on ApiException catch (error) {
      if (error.isUnverifiedAccount) {
        registeredEmail = emailController.text.trim();
        Get.toNamed(
          AppRoutes.otpVerification,
          arguments: {'from': 'register', 'email': registeredEmail},
        );
      } else if (error.statusCode == 409) {
        CommonSnackbar.showWarning(
          title: 'Account Exists',
          message: 'An account with this email already exists. Please log in.',
        );
      } else {
        CommonSnackbar.showError(
          title: 'Registration Error',
          message: error.message,
        );
      }
    } catch (error) {
      CommonSnackbar.showError(title: 'Error', message: error.toString());
    }
  }

  Future<void> submitForgotPassword() async {
    if (forgotPasswordFormKey.currentState?.validate() ?? false) {
      try {
        await runWithLoading(() async {
          await _authRepository.forgotPassword(emailController.text.trim());
          Get.toNamed(
            AppRoutes.otpVerification,
            arguments: {
              'from': 'forgot_password',
              'email': emailController.text.trim(),
            },
          );
        });
      } on ApiException catch (e) {
        CommonSnackbar.showError(title: 'Error', message: e.message);
      } catch (e) {
        CommonSnackbar.showError(title: 'Error', message: e.toString());
      }
    }
  }

  Future<void> resendOtp() async {
    final email = (Get.arguments?['email'] as String?) ??
        (registeredEmail ?? emailController.text.trim());
    if (email.isEmpty) return;

    try {
      final res = await _authRepository.resendOtp(email);
      final msg = res['message'] ??
          'A new one-time passcode has been sent to your email.';
      CommonSnackbar.showSuccess(
        title: "Code Sent",
        message: msg.toString(),
      );
    } on ApiException catch (e) {
      if (e.statusCode == 429) {
        CommonSnackbar.showWarning(
          title: "Cooldown Active",
          message: e.message,
        );
      } else {
        CommonSnackbar.showError(title: "Error", message: e.message);
      }
    } catch (e) {
      CommonSnackbar.showError(title: "Error", message: e.toString());
    }
  }

  Future<void> verifyOtp() async {
    if (otpFormKey.currentState?.validate() ?? false) {
      final String from =
          (Get.arguments?['from'] as String?) ?? 'forgot_password';
      final String email = (Get.arguments?['email'] as String?) ??
          (registeredEmail ?? emailController.text.trim());

      final int code = int.tryParse(otpController.text.trim()) ?? 0;
      if (code < 1000 || code > 9999) {
        CommonSnackbar.showError(
          title: "Invalid Code",
          message: "Please enter a valid 4-digit verification code.",
        );
        return;
      }

      try {
        await runWithLoading(() async {
          final result = await _authRepository.verifyOtp(
            email: email,
            code: code,
          );

          if (from == 'register') {
            if (result is VerifyEmailData) {
              currentUserId = result.id;
              if (result.accessToken != null &&
                  result.accessToken!.isNotEmpty) {
                await _tokenManager.saveTokens(
                  accessToken: result.accessToken!,
                  refreshToken: result.refreshToken,
                );
              }
            }
            Get.offNamed(AppRoutes.onboardingName);
          } else {
            if (result is String) {
              resetToken = result;
            }
            Get.offNamed(AppRoutes.resetPassword);
          }
        });
      } on ApiException catch (e) {
        CommonSnackbar.showError(
          title: "Verification Failed",
          message: e.toString(),
        );
      } catch (e) {
        CommonSnackbar.showError(title: "Error", message: e.toString());
      }
    }
  }

  Future<void> submitOnboarding({
    List<String> travelStyles = const [],
    List<String> interests = const [],
  }) async {
    var userId = currentUserId ?? _storage.getUser()?.id ?? '';

    // A second tap while the photos upload would send onboarding twice.
    if (isLoading.value) return;

    if (selectedImages.length < 2) {
      CommonSnackbar.showError(
        title: "Photos required",
        message: "Please add at least 2 photos before finishing setup.",
      );
      Get.until((r) => r.settings.name == AppRoutes.onboardingPhotos);
      return;
    }

    try {
      await runWithLoading(() async {
        // The server only accepts the id that matches the signed-in token.
        if (userId.isEmpty) userId = (await _profileRepository.getProfile()).id;

        final authRes = await _authRepository.completeOnboarding(
          userId: userId,
          name: nameController.text.trim().isNotEmpty
              ? nameController.text.trim()
              : (emailController.text.trim().split('@').first.capitalizeFirst ?? 'User'),
          interests: interests.isNotEmpty
              ? interests
              : ['Cafes', 'Culture', 'Beach'],
          travelStyles: travelStyles,
          gallery: selectedImages,
        );

        if (authRes.accessToken.isNotEmpty) {
          await _tokenManager.saveTokens(
            accessToken: authRes.accessToken,
            refreshToken: authRes.refreshToken,
          );
          // Baseline save immediately so app restart stays logged in even if getProfile fails
          final baseUser = UserModel(
            id: authRes.user?.id,
            email: authRes.user?.email ?? emailController.text.trim(),
            name: authRes.user?.name ??
                emailController.text.trim().split('@').first.capitalizeFirst,
            token: authRes.accessToken,
            profileImage: authRes.user?.resolvedImageUrl,
            identityVerified: authRes.user?.identityVerified ?? false,
            verificationStatus: authRes.user?.verificationStatus ?? 'none',
            verificationRequired: authRes.user?.verificationRequired ?? true,
          );
          await _storage.saveUser(baseUser);
        }

        var needsIdentityVerification =
            authRes.user?.verificationRequired ?? true;

        // Fetch and cache updated profile
        try {
          final profile = await _profileRepository.getProfile();
          final isFullyVerified =
              profile.identityVerified && profile.ageVerified;
          needsIdentityVerification =
              authRes.user?.verificationRequired ?? !isFullyVerified;
          if (isFullyVerified) needsIdentityVerification = false;
          final user = UserModel(
            id: profile.id,
            name: profile.name ?? nameController.text.trim(),
            email: profile.email,
            token: authRes.accessToken,
            profileImage: profile.resolvedImageUrl,
            identityVerified: profile.identityVerified,
            ageVerified: profile.ageVerified,
            verificationStatus: profile.verificationStatus,
            verificationRequired: needsIdentityVerification,
          );
          await _storage.saveUser(user);
        } catch (_) {}

        if (needsIdentityVerification) {
          Get.offAllNamed(AppRoutes.verifyIdentity);
          return;
        }

        Get.offAllNamed(AppRoutes.mainBottomNavScreen);
      });
    } on ApiException catch (e) {
      // The server already has this profile, so carry on. Splash sends the
      // user to identity verification or Home as appropriate.
      if (e.message.toLowerCase().contains('already completed')) {
        Get.offAllNamed<dynamic>(AppRoutes.splash);
        return;
      }
      CommonSnackbar.showError(
        title: "Onboarding Error",
        message: e.toString(),
      );
    } catch (e) {
      CommonSnackbar.showError(title: "Error", message: e.toString());
    }
  }

  Future<void> submitResetPassword() async {
    final isValid = resetPasswordFormKey.currentState?.validate() ?? false;
    if (!isValid) return;

    if (newPasswordTEController.text.trim() !=
        confirmNewPasswordTEController.text.trim()) {
      CommonSnackbar.showError(
        title: "Validation Error",
        message: "Passwords do not match",
      );
      return;
    }

    try {
      await runWithLoading(() async {
        await _authRepository.resetPassword(
          resetToken: resetToken ?? '',
          newPassword: newPasswordTEController.text.trim(),
          confirmPassword: confirmNewPasswordTEController.text.trim(),
        );

        newPasswordTEController.clear();
        confirmNewPasswordTEController.clear();
        CommonSnackbar.showSuccess(
          title: "Success",
          message: "Password reset successfully. Please log in.",
        );
        Get.offAllNamed(AppRoutes.login);
      });
    } on ApiException catch (e) {
      CommonSnackbar.showError(title: "Error", message: e.toString());
    } catch (e) {
      CommonSnackbar.showError(title: "Error", message: e.toString());
    }
  }

  Future<void> changePassword() async {
    if (isLoading.value) return;
    final isValid = changePasswordFormKey.currentState?.validate() ?? false;
    if (!isValid) return;

    if (newPasswordTEController.text.trim() !=
        confirmNewPasswordTEController.text.trim()) {
      CommonSnackbar.showError(
        title: "Validation Error",
        message: "Password Doesn't match",
      );
      return;
    }

    try {
      await runWithLoading(() async {
        await _authRepository.changePassword(
          currentPassword: currentPasswordTEController.text,
          newPassword: newPasswordTEController.text,
          confirmPassword: confirmNewPasswordTEController.text,
        );

        currentPasswordTEController.clear();
        newPasswordTEController.clear();
        confirmNewPasswordTEController.clear();

        // Leave the screen first: Get.back() with a message already showing
        // only closes the message.
        Get.back<void>();
        CommonSnackbar.showSuccess(
          title: "Success",
          message: "Password changed successfully",
        );
      });
    } on ApiException catch (error) {
      CommonSnackbar.showError(
        title: "Change Password Failed",
        message: error.toString(),
      );
    } catch (error) {
      CommonSnackbar.showError(title: "Error", message: error.toString());
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    nameController.dispose();
    otpController.dispose();
    currentPasswordTEController.dispose();
    newPasswordTEController.dispose();
    confirmNewPasswordTEController.dispose();
    super.onClose();
  }
}
