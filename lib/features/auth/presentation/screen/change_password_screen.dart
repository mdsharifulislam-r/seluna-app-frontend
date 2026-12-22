import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/app_bar/common_app_bar.dart';
import 'package:travel_seluna_app/component/button/common_button.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/component/layout/main_background.dart';
import 'package:travel_seluna_app/component/text_field/common_text_field.dart';
import 'package:travel_seluna_app/features/auth/presentation/controller/auth_controller.dart';
import 'package:travel_seluna_app/utils/constants/app_string.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';
import 'package:travel_seluna_app/utils/extensions/screen_extensions.dart';
import 'package:travel_seluna_app/utils/helper/validators.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final controller = Get.find<AuthController>();

  @override
  void initState() {
    super.initState();
    // The controller lives for the whole app, so start with empty fields.
    controller.currentPasswordTEController.clear();
    controller.newPasswordTEController.clear();
    controller.confirmNewPasswordTEController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: MainBackground(
        showAppBar: true,
        showBack: true,
        title: AppString.changePassword,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Form(
            key: controller.changePasswordFormKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                24.height,
                CommonText(AppString.currentPassword),
                10.height,

                CommonTextField(
                  filled: false,
                  hint: "Enter Current Password",
                  controller: controller.currentPasswordTEController,
                  obscureText: true,
                  validator: (value) =>
                      Validators.required(value, field: 'Current Password'),
                ),

                14.height,

                CommonText(AppString.newPassword),
                10.height,

                CommonTextField(
                  filled: false,
                  hint: "Enter New Password",
                  controller: controller.newPasswordTEController,
                  obscureText: true,
                  validator: (value) {
                    final error = Validators.password(value);
                    if (error != null) return error;
                    if (value == controller.currentPasswordTEController.text) {
                      return 'Choose a password different from the current one';
                    }
                    return null;
                  },
                ),
                14.height,

                CommonText(AppString.confirmNewPassword),
                10.height,
                CommonTextField(
               filled: false,
                  hint: "Confirm New Password",
                  controller: controller.confirmNewPasswordTEController,
                  obscureText: true,
                  validator: (value) {
                    final requiredError = Validators.required(
                      value,
                      field: 'Confirm Password',
                    );
                    if (requiredError != null) return requiredError;
                    if (value != controller.newPasswordTEController.text) {
                      return "Passwords do not match";
                    }
                    return null;
                  },
                ),

                30.height,

                Obx(
                  () => CommonButton(
                    buttonWidth: double.maxFinite,
                    isLoading: controller.isLoading.value,
                    onTap: () {
                      controller.changePassword();
                    },
                    titleText: AppString.changePassword,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
