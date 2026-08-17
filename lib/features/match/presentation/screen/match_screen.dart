import 'package:flutter/material.dart';
import 'package:travel_seluna_app/component/layout/main_background.dart';
import 'package:travel_seluna_app/component/layout/common_text.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class MatchScreen extends StatelessWidget {
  const MatchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: MainBackground(
        showAppBar: false,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.explore_outlined,
                size: 64,
                color: Color(0xFFAC7E5D),
              ),
              const SizedBox(height: 16),
              CommonText(
                "Match Screen",
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: context.appColors.white,
              ),
              const SizedBox(height: 8),
              CommonText(
                "Find women planning similar trips like yours.",
                fontSize: 14,
                color: context.appColors.textSecondary,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
