import 'package:flutter/material.dart';
import 'package:travel_seluna_app/component/layout/main_background.dart';
import 'package:travel_seluna_app/component/states/empty_state_widget.dart';

class MessageScreen extends StatelessWidget {
  const MessageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: MainBackground(
        showAppBar: true,
        title: 'Messages',
        showBack: false,
        child: Center(
          child: EmptyStateWidget(
            title: 'No Messages',
            message: 'Your conversations will appear here.',
          ),
        ),
      ),
    );
  }
}
