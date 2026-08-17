import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/app_bar/common_app_bar.dart';
import 'package:travel_seluna_app/component/button/common_button.dart';
import 'package:travel_seluna_app/component/card/common_card.dart';
import 'package:travel_seluna_app/component/layout/common_scaffold.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/core/theme/app_spacing.dart';
import 'package:travel_seluna_app/features/home/presentation/controller/home_controller.dart';
import 'package:travel_seluna_app/component/main_bottom_nav/main_bottom_nav_controller.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class HomeScreen extends GetView<HomeController> {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CommonScaffold(
      appBar: CommonAppBar(
        centerTitle: true,
        titleColor: context.appColors.primary,
        title: 'Home',
        showBack: false,
        leading: IconButton(
          icon: Icon(Icons.menu, color: context.appColors.primary),
          onPressed: () {
            Get.find<MainBottomNavController>().openDrawer();
          },
        ),
      ),
      body: ListView(
        padding: EdgeInsets.all(AppSpacing.lg),
        children: [
          CommonButton(
            buttonColor: context.appColors.primary,
            titleText: "This Is Button",
          ),
          SizedBox(height: AppSpacing.md),
          CommonCard(
            color: context.appColors.border,
            child: CommonText(
              "Welcome to GetX Template",
              color: context.appColors.text,
            ),
          ),
        ],
      ),
    );
  }
}
