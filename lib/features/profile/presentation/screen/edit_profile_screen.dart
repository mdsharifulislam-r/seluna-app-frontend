import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/button/common_button.dart';
import 'package:travel_seluna_app/component/text_field/common_text_field.dart';
import 'package:travel_seluna_app/component/layout/main_background.dart';
import 'package:travel_seluna_app/core/theme/app_spacing.dart';
import 'package:travel_seluna_app/utils/helper/validators.dart';
import 'package:travel_seluna_app/features/profile/presentation/controller/profile_controller.dart';

class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProfileController>();

    return Scaffold(
      body: MainBackground(
        showAppBar: true,
        title: 'Edit profile',
        showBack: true,
        child: Form(
          key: controller.formKey,
          child: ListView(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            children: [
              CommonTextField(
                label: 'Name',
                controller: controller.nameController,
                validator: (value) => Validators.required(value, field: 'Name'),
                prefixIcon: Icons.person_outline,
              ),
              SizedBox(height: AppSpacing.md.h),
              CommonTextField(
                label: 'Email',
                controller: controller.emailController,
                validator: Validators.email,
                prefixIcon: Icons.email_outlined,
              ),
              SizedBox(height: AppSpacing.lg.h),
              CommonButton(titleText: "Update", onTap: controller.saveProfile),
            ],
          ),
        ),
      ),
    );
  }
}
