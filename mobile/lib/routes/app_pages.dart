import 'package:get/get.dart';

import '../modules/splash/view/splash_screen.dart';
import '../modules/auth/view/login_screen.dart';
import '../modules/auth/controller/login_controller.dart';
import '../modules/dashboard_user/view/dashboard_user_screen.dart';
import '../modules/guardApp/dashboard_guard/view/dashboard_guard_screen.dart';
import '../modules/announcement/view/announcements_screen.dart';
import '../modules/delivery/view/delivery_form_screen.dart';

import 'app_routes.dart';

class AppPages {
  AppPages._();

  static final List<GetPage> pages = [
    GetPage(name: AppRoutes.splash, page: () => const SplashScreen()),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<LoginController>(() => LoginController());
      }),
    ),
    GetPage(name: AppRoutes.dashboardUser, page: () => DashboardUserScreen()),
    GetPage(name: AppRoutes.dashboardGuard, page: () => DashboardGuardScreen()),
    GetPage(name: AppRoutes.announcements, page: () => AnnouncementsScreen()),
    GetPage(
      name: AppRoutes.createDelivery,
      page: () => const DeliveryFormScreen(),
    ),
  ];
}
