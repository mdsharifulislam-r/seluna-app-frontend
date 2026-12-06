import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/core/network/token_manager.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';

/// Sends users without a session to the welcome screen instead of letting
/// them open protected pages (e.g. via a deep link or browser URL).
class AuthMiddleware extends GetMiddleware {
  @override
  int? get priority => 1;

  @override
  RouteSettings? redirect(String? route) {
    if (TokenManager.hasSession) return null;
    return const RouteSettings(name: AppRoutes.authWelcome);
  }
}
