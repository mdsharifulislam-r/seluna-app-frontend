import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/main_bottom_nav/main_bottom_nav_bar.dart';
import 'package:travel_seluna_app/component/layout/common_drawer.dart';
import 'package:travel_seluna_app/component/layout/common_scaffold.dart';
import 'package:travel_seluna_app/features/home/presentation/screen/home_screen.dart';
import 'package:travel_seluna_app/features/match/presentation/screen/match_screen.dart';
import 'package:travel_seluna_app/features/trips/presentation/screen/trips_screen.dart';
import 'package:travel_seluna_app/features/events/presentation/screen/events_screen.dart';
import 'package:travel_seluna_app/features/message/presentation/screen/message_screen.dart';
import 'package:travel_seluna_app/component/main_bottom_nav/main_bottom_nav_controller.dart';

class MainBottomNavScreen extends GetView<MainBottomNavController> {
  const MainBottomNavScreen({super.key});

  static const List<Widget> _screens = [
    HomeScreen(),
    MatchScreen(),
    TripsScreen(),
    EventsScreen(),
    MessageScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return CommonScaffold(
      safeArea: false,
      scaffoldKey: controller.scaffoldKey,
      drawer: const CommonDrawer(),
      bottomNavigationBar: const MainBottomNavBar(),
      body: Obx(
        () => IndexedStack(
          index: controller.currentIndex.value,
          children: _screens,
        ),
      ),
    );
  }
}
