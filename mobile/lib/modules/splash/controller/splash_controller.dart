
import 'package:get/get.dart';

import '../../../common/services/session_service.dart';
import '../../../routes/app_routes.dart';

class SplashController extends GetxController {
  final SessionService _sessionService = Get.find<SessionService>();

  @override
  void onReady() {
    super.onReady();
    _navigateUser();
  }

  Future<void> _navigateUser() async {
    await Future.delayed(const Duration(seconds: 3));

    if (!_sessionService.isLoggedIn) {
      Get.offAllNamed(AppRoutes.login);
      return;
    }

    switch (_sessionService.userRole) {
      case 'admin':
      case 'flatOwner':
        Get.offAllNamed(AppRoutes.dashboardUser);
        break;

      case 'guard':
        Get.offAllNamed(AppRoutes.dashboardGuard);
        break;

      default:
        await _sessionService.clearSession();
        Get.offAllNamed(AppRoutes.login);
    }
  }
}
