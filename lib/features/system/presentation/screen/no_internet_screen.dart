import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/app_bar/common_app_bar.dart';
import 'package:travel_seluna_app/component/layout/common_scaffold.dart';
import 'package:travel_seluna_app/component/states/no_internet_widget.dart';
import 'package:travel_seluna_app/features/system/presentation/controller/system_controller.dart';

class NoInternetScreen extends StatelessWidget {
  const NoInternetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SystemController>();
    return CommonScaffold(
      appBar: const CommonAppBar(title: 'No internet'),
      body: NoInternetWidget(onRetry: controller.retryConnection),
    );
  }
}
