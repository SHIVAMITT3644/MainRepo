import 'package:get/get.dart';
import '../../../common/services/session_service.dart';
import '../../../routes/app_routes.dart';
import '../../announcement/model/announcement_model.dart';
import '../../announcement/service/announcement_service.dart';
import '../../society/model/society_model.dart';
import '../../society/service/society_service.dart';

class DashboardUserController extends GetxController {
  final SessionService _sessionService = Get.find<SessionService>();

  final AnnouncementService _announcementService =
      AnnouncementService();

  final SocietyService _societyService = SocietyService();

  final Rxn<Society> society = Rxn<Society>();

  final RxList<Announcement> announcements = <Announcement>[].obs;

  final isLoadingSociety = false.obs;
  final isLoadingAnnouncements = false.obs;
  final isLoggingOut = false.obs;

  String get userName => _sessionService.currentUser.value?.name ?? 'Resident';

  String? get societyId => _sessionService.societyId;

  Announcement? get latestAnnouncement =>
      announcements.isNotEmpty ? announcements.first : null;

  bool get showViewAll => announcements.length > 1;

  @override
  void onInit() {
    super.onInit();
    loadDashboard();
  }

  Future<void> loadDashboard() async {
    await Future.wait([
      loadSociety(),
      loadAnnouncements(),
    ]);
  }

  Future<void> loadSociety() async {
    final id = societyId;

    if (id == null || id.isEmpty) return;

    try {
      isLoadingSociety.value = true;
      society.value = await _societyService.getSocietyById(id);
    } catch (e) {
      society.value = null;
    } finally {
      isLoadingSociety.value = false;
    }
  }

  Future<void> loadAnnouncements() async {
    final id = societyId;

    if (id == null || id.isEmpty) return;

    try {
      isLoadingAnnouncements.value = true;

      final result = await _announcementService.getAnnouncements(
        societyId: id,
      );

      announcements.assignAll(result);
    } catch (e) {
      announcements.clear();
    } finally {
      isLoadingAnnouncements.value = false;
    }
  }

  Future<void> logout() async {
    if (isLoggingOut.value) return;

    try {
      isLoggingOut.value = true;
      await _sessionService.clearSession();

      Get.offAllNamed(AppRoutes.login);
    } finally {
      isLoggingOut.value = false;
    }
  }
}
