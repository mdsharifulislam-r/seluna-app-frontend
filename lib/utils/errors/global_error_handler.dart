import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/core/network/api_envelope.dart';
import 'package:travel_seluna_app/utils/errors/app_exception.dart';
import 'package:travel_seluna_app/utils/app_log/app_log.dart';
import 'package:travel_seluna_app/services/dialog/dialog_service.dart';

class GlobalErrorHandler extends GetxService {
  static void onFlutterError(FlutterErrorDetails details) {
    FlutterError.presentError(details);
    record(details.exception, details.stack);
  }

  static bool onPlatformError(Object error, StackTrace stackTrace) {
    record(error, stackTrace);
    return true;
  }

  static void record(Object error, StackTrace? stackTrace) {
    AppLog.error(error.toString(), error: error, stackTrace: stackTrace);
  }

  void showError(Object error) {
    if (error is ApiException && error.isIdentityNotVerified) {
      return;
    }
    final message = error is AppException
        ? error.message
        : 'Something went wrong. Please try again.';
    if (Get.isRegistered<DialogService>()) {
      Get.find<DialogService>().showError(message: message);
    } else {
      Get.snackbar('Error', message, snackPosition: SnackPosition.BOTTOM);
    }
  }
}
