import 'package:flutter/material.dart';
import 'package:travel_seluna_app/utils/constants/app_colors.dart';

class VerifiedBadge extends StatelessWidget {
  const VerifiedBadge({super.key, this.size = 17});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.verified_rounded,
      color: ThemeColor.dark.primary,
      size: size,
    );
  }
}
