import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'api/api_client.dart';
import 'common/colors/app_colors.dart';
import 'common/services/session_service.dart';
import 'routes/app_pages.dart';
import 'routes/app_routes.dart';
import 'modules/delivery/service/delivery_api_service.dart';
import 'modules/gate_pass/service/gate_pass_api_service.dart';
import 'modules/flat/service/flat_api_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Register session service and restore saved login.
  final sessionService = Get.put(SessionService(), permanent: true);

  await sessionService.restoreSession();

  // Register API client after session restoration.
  Get.put(ApiClient(), permanent: true);

  // Register API services used by resident and guard features.
  Get.put(FlatApiService(), permanent: true);
  Get.put(GatePassApiService(), permanent: true);
  Get.put(DeliveryApiService(), permanent: true);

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
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
      ),
      initialRoute: AppRoutes.splash,
      getPages: AppPages.pages,
    );
  }
}
