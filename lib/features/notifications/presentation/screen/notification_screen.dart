import 'package:flutter/material.dart';
import 'package:travel_seluna_app/component/layout/main_background.dart';
import 'package:travel_seluna_app/component/states/empty_state_widget.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: MainBackground(
        showAppBar: true,
        title: 'Notifications',
        showBack: true,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: EmptyStateWidget(
            title: 'No notifications',
            message:
                'Push and in-app notifications can be connected through NotificationService.',
          ),
        ),
      ),
    );
  }
}
