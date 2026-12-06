import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/dialogs/common_snackbar.dart';
import 'package:travel_seluna_app/core/network/token_manager.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';
import 'package:travel_seluna_app/data/repositories/profile_repository.dart';
import 'package:travel_seluna_app/services/storage/shared_preferences_service.dart';
import 'package:travel_seluna_app/shared/controllers/base_controller.dart';

class DeleteAccountController extends BaseController {
  final SharedPreferencesService _storage = Get.find<SharedPreferencesService>();
  final ProfileRepository _profileRepository = Get.find<ProfileRepository>();
  final TokenManager _tokenManager = Get.find<TokenManager>();
  final formKey = GlobalKey<FormState>();
  final passwordController = TextEditingController();

  Future<void> deleteAccount() async {
    final isValid = formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    try {
      await runWithLoading(() async {
        final pwd = passwordController.text.trim();
        await _profileRepository.deleteAccount(
          password: pwd.isNotEmpty ? pwd : null,
        );

        // Clear local storage and log out
        await _tokenManager.clear();
        await _storage.clearUser();
      });

      Get.offAllNamed<dynamic>(AppRoutes.authWelcome);

      CommonSnackbar.showSuccess(
        title: "Account Deleted",
        message: "Your account has been permanently removed.",
      );
    } catch (e) {
      CommonSnackbar.showError(
        title: "Error",
        message: e.toString(),
      );
    }
  }

  @override
  void onClose() {
    passwordController.dispose();
    super.onClose();
  }
}
