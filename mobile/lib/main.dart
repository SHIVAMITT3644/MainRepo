
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'api/api_client.dart';
import 'common/colors/app_colors.dart';
import 'common/services/session_service.dart';
import 'routes/app_pages.dart';
import 'routes/app_routes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Register session service and restore saved login.
  final sessionService = Get.put(
    SessionService(),
    permanent: true,
  );

  await sessionService.restoreSession();

  // Register API client after session restoration.
  Get.put(ApiClient(), permanent: true);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mera Ghar',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
        ),
      ),
      initialRoute: AppRoutes.splash,
      getPages: AppPages.pages,
    );
  }
}
