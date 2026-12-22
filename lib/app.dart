import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/loading/global_loader.dart';
import 'package:travel_seluna_app/core/bindings/dependency_injection.dart';
import 'package:travel_seluna_app/core/config/app_config.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';
import 'package:travel_seluna_app/core/theme/app_theme.dart';
import 'package:travel_seluna_app/utils/app_log/logger.dart';

class StarterApp extends StatelessWidget {
  final AppConfig config;

  const StarterApp({super.key, required this.config});

  @override
  Widget build(BuildContext context) {
    Get.put<AppConfig>(config, permanent: true);
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return AnnotatedRegion(
          value: const SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.dark,
            statusBarBrightness: Brightness.light,
          ),
          child: GetMaterialApp(
            defaultTransition: Transition.cupertino,
            title: config.appName,
            debugShowCheckedModeBanner: false,
            // Sizes already follow the screen through ScreenUtil. Limit the
            // phone's font setting so large values cannot break the layout.
            builder: (context, child) => MediaQuery.withClampedTextScaling(
              minScaleFactor: 0.9,
              maxScaleFactor: 1.1,
              child: GlobalLoader(child: child!),
            ),
            initialBinding: DependencyInjection(),
            initialRoute: AppRoutes.splash,
            getPages: AppRoutes.instance.routes,
            unknownRoute: AppRoutes.instance.unknownRoute,
            theme: AppTheme.light,
            darkTheme: AppTheme.light,
            themeMode: ThemeMode.light,
            routingCallback: (routing) {
              if (routing != null && routing.current.isNotEmpty) {
                if (routing.isDialog == true || routing.isBottomSheet == true) {
                  return;
                }
                if (routing.isBack == true) {
                  NavigationLogger.logPop(routing.current, routing.previous);
                } else {
                  NavigationLogger.logPush(routing.current, routing.previous);
                }
              }
            },
          ),
        );
      },
    );
  }
}
