import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/app.dart';
import 'package:travel_seluna_app/core/config/app_config.dart';
import 'package:travel_seluna_app/utils/errors/global_error_handler.dart';
import 'package:travel_seluna_app/core/network/api_client.dart';
import 'package:travel_seluna_app/core/network/socket_client.dart';
import 'package:travel_seluna_app/core/network/token_manager.dart';
import 'package:travel_seluna_app/services/firebase/firebase_service.dart';
import 'package:travel_seluna_app/services/storage/secure_storage_service.dart';
import 'package:travel_seluna_app/services/storage/shared_preferences_service.dart';

Future<void> main() async {
  await runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      FlutterError.onError = GlobalErrorHandler.onFlutterError;
      PlatformDispatcher.instance.onError = GlobalErrorHandler.onPlatformError;

      await SharedPreferencesService.init();
      await FirebaseService.init();

      const appConfig = AppConfig();
      final secureStorage = SecureStorageService();
      final tokenManager = TokenManager(secureStorage);
      Get.put(secureStorage, permanent: true);
      Get.put(tokenManager, permanent: true);
      await tokenManager.restore();

      // Initialize Global Network Clients
      ApiClient.instance.init(config: appConfig, tokenManager: tokenManager);

      // Initialize Global Socket Client (connect to a base URL or specific endpoint)
      SocketClient.instance.init(url: appConfig.apiSocketUrl);

      runApp(const StarterApp(config: appConfig));
    },
    (error, stackTrace) {
      GlobalErrorHandler.record(error, stackTrace);
      if (Get.isRegistered<GlobalErrorHandler>()) {
        Get.find<GlobalErrorHandler>().showError(error);
      }
    },
  );
}
