import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/dialogs/common_snackbar.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';
import 'package:travel_seluna_app/data/models/user_model.dart';
import 'package:travel_seluna_app/data/repositories/auth_repository.dart';
import 'package:travel_seluna_app/services/storage/shared_preferences_service.dart';
import 'package:travel_seluna_app/shared/controllers/base_controller.dart';
import 'package:travel_seluna_app/component/pickers/common_country_picker.dart';
import 'package:travel_seluna_app/utils/app_log/app_log.dart';
import 'package:image_picker/image_picker.dart';

class AuthController extends BaseController {
  final AuthRepository _authRepository = Get.find<AuthRepository>();
  final SharedPreferencesService _storage =
      Get.find<SharedPreferencesService>();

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
  final Rxn<CountryModel> selectedCountry = Rxn<CountryModel>();
  final Rxn<DateTime> selectedDate = Rxn<DateTime>();
  final RxList<File> selectedImages = <File>[].obs;
  final ImagePicker _picker = ImagePicker();

  Future<void> pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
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
    AppLog.info("Form validation status: $isValid");

    if (isValid) {
      try {
        await runWithLoading(() async {
          // Simulate network call loading state
          await Future<void>.delayed(const Duration(milliseconds: 1500));

          // Save mock user details locally
          final user = UserModel(
            id: '123',
            name: emailController.text
                .trim()
                .split('@')
                .first
                .capitalizeFirst,
            email: emailController.text.trim(),
            token: 'hello-i-am-dummy-jwt-token',
          );
          debugPrint("--> [Login] Saving User to Storage: ${user.toJson()}");
          await _storage.saveUser(user);
        });

        debugPrint(
          "--> [Login] Read back user from Storage: ${_storage
              .getUser()
              ?.toJson()}",
        );

        Get.offAllNamed<dynamic>(AppRoutes.mainBottomNavScreen);
      } catch (error) {
        CommonSnackbar.showError(title: 'Error', message: error.toString());
      }
    }
  }

  Future<void> submitRegister() async {
    debugPrint("--> [Register] submitRegister button clicked");
    try {
      /* await runWithLoading(
        () => _authRepository.register(
          name: nameController.text.trim(),
          email: emailController.text.trim(),
          password: passwordController.text,
        ),
      ); */

      // Save registered user details locally
      final nameFallback = nameController.text.trim().isEmpty
          ? (emailController.text.trim().split('@').first.capitalizeFirst ?? 'User')
          : nameController.text.trim();

      final user = UserModel(
        id: '124',
        name: nameFallback,
        email: emailController.text.trim(),
        token: 'dummy_jwt_token_register',
      );
      debugPrint("--> [Register] Saving User to Storage: ${user.toJson()}");
      await _storage.saveUser(user);
      debugPrint(
        "--> [Register] Read back user from Storage: ${_storage.getUser()?.toJson()}",
      );

      Get.offAllNamed(AppRoutes.mainBottomNavScreen);
    } catch (error) {
      CommonSnackbar.showError(title: 'Error', message: error.toString());
    }
  }

  Future<void> changePassword() async {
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
      await runWithLoading(
        () => _authRepository.changePassword(
          currentPassword: currentPasswordTEController.text,
          newPassword: newPasswordTEController.text,
        ),
      );

      CommonSnackbar.showSuccess(
        title: "Success",
        message: "Password changed successfully",
      );

      // Clear fields
      currentPasswordTEController.clear();
      newPasswordTEController.clear();
      confirmNewPasswordTEController.clear();

      Get.back();
    } catch (error) {
      CommonSnackbar.showError(title: "Error", message: error.toString());
    }
  }

  void submitForgotPassword() {
    if (forgotPasswordFormKey.currentState?.validate() ?? false) {
      Get.toNamed(
        AppRoutes.otpVerification,
        arguments: {'from': 'forgot_password'},
      );
    }
  }

  void verifyOtp() {
    if (otpFormKey.currentState?.validate() ?? false) {
      final String from = (Get.arguments?['from'] as String?) ?? 'forgot_password';
      if (from == 'register') {
        Get.offNamed(AppRoutes.onboardingName);
      } else {
        Get.offNamed(AppRoutes.resetPassword);
      }
    }
  }

  void submitResetPassword() {
    final isValid = resetPasswordFormKey.currentState?.validate() ?? false;
    if (isValid) {
      if (newPasswordTEController.text.trim() !=
          confirmNewPasswordTEController.text.trim()) {
        CommonSnackbar.showError(
          title: "Validation Error",
          message: "Passwords do not match",
        );
        return;
      }
      newPasswordTEController.clear();
      confirmNewPasswordTEController.clear();
      CommonSnackbar.showSuccess(
        title: "Success",
        message: "Password reset successfully",
      );
      Get.offAllNamed(AppRoutes.login);
    }
  }

  void _validate(GlobalKey<FormState> key, String nextRoute) {
    if (key.currentState?.validate() ?? false) {
      Get.offAllNamed(nextRoute);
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
