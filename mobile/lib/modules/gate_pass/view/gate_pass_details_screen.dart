import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../common/services/session_service.dart';
import '../../../common/utils/app_snackbar.dart';

import '../../flat/model/flat_model.dart';
import '../model/gate_pass_model.dart';

class GatePassDetailsScreen extends StatelessWidget {
  final GatePassModel pass;
  final List<FlatModel> flats;

  const GatePassDetailsScreen({
    super.key,
    required this.pass,
    required this.flats,
  });

  static const Color _pink = Color(0xFFD52B70);

  FlatModel? get _destinationFlat {
    for (final flat in flats) {
      if (flat.id == pass.flatId) {
        return flat;
      }
    }
    return null;
  }

  String _formatDate(String? value) {
    if (value == null || value.isEmpty) return '--';

    final date = DateTime.tryParse(value);
    if (date == null) return value;

    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];

    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  String _formatTime(String? value) {
    if (value == null || value.isEmpty) return '--';

    final parts = value.split(':');
    if (parts.length < 2) return value;

    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);

    if (hour == null || minute == null) return value;

    final period = hour >= 12 ? 'pm' : 'am';
    final displayHour = hour % 12 == 0 ? 12 : hour % 12;

    return '$displayHour:${minute.toString().padLeft(2, '0')} $period';
  }

  String _formatExpiry() {
    final expiry = pass.expiresAt;
    if (expiry == null) return '--';

    final localExpiry = expiry.toLocal();
    return _formatTime(
      '${localExpiry.hour.toString().padLeft(2, '0')}:'
      '${localExpiry.minute.toString().padLeft(2, '0')}',
    );
  }

  String _displayType(String? value) {
    if (value == null || value.isEmpty) return '--';
    return value.replaceAll('_', ' ').toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final flat = _destinationFlat;

    final approvalStatus =
        _displayType(pass.approvalStatus);

    final gatePassStatus =
        _displayType(pass.gatePassStatus);

    final visitorStatus = pass.accessLocation == 'lobby'
        ? 'ALLOWED IN LOBBY'
        : 'ALLOWED IN FLAT';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFFFF),
        foregroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Gate Pass Details',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 21, 22, 21),
          child: Column(
            children: [
              Text(
                'Pass Code: ${pass.passcode ?? '--'}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: _pink,
                  fontSize: 27,
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 21),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 25, 20, 25),
                decoration: BoxDecoration(
                  color: const Color(0xFFFAFAFA),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: const Color(0xFFEAEAEA),
                  ),
                ),
                child: Column(
                  children: [
                    _detailRow(
                      'Visitor Name',
                      pass.visitorName ?? '--',
                    ),
                    _detailRow(
                      'Reason',
                      pass.visitPurpose ?? '--',
                    ),
                    _detailRow(
                      'Contact Number',
                      pass.contactNumber ?? '--',
                    ),
                    _detailRow(
                      'Destination Flat',
                      flat?.flatNumber ?? '--',
                    ),
                    _detailRow(
                      'Block',
                      flat?.blockNumber == null
                          ? '--'
                          : 'Block ${flat!.blockNumber}',
                    ),
                    _detailRow(
                      'Visitor Type',
                      _displayType(pass.visitorType),
                    ),
                    _detailRow(
                      'Visit Date',
                      _formatDate(pass.visitDate),
                    ),
                    _detailRow(
                      'Visit In Time',
                      _formatTime(pass.startTime),
                    ),
                    _detailRow(
                      'Visit Out Time',
                      _formatExpiry(),
                    ),
                    _detailRow(
                      'Visitor Status',
                      visitorStatus,
                    ),
                    _detailRow(
                      'Allowed Status',
                      approvalStatus,
                    ),
                    _statusRow(gatePassStatus),
                  ],
                ),
              ),

              const SizedBox(height: 21),

              InkWell(
                borderRadius: BorderRadius.circular(17),
                onTap: _shareViaWhatsApp,
                child: Container(
                  width: double.infinity,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFF43A047),
                    borderRadius: BorderRadius.circular(11),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.green.withValues(alpha: 0.20),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.share_rounded,
                        color: Colors.white,
                        size: 21,
                      ),
                      SizedBox(width: 12),
                      Text(
                        'Share Pass via WhatsApp',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _shareViaWhatsApp() async {
    try {
      final rawNumber = pass.contactNumber ?? '';
      var phone = rawNumber.replaceAll(RegExp(r'\\D'), '');

      if (phone.startsWith('0') && phone.length == 11) {
        phone = phone.substring(1);
      }

      // Add India's country code for a 10-digit mobile number.
      if (phone.length == 10) {
        phone = '91$phone';
      }

      if (phone.isEmpty) {
        AppSnackbar.error(
          message: 'Visitor contact number is not available.',
        );
        return;
      }

      final ownerName =
          Get.find<SessionService>().currentUser.value?.name ??
              'Flat Owner';

      final message =
          'Flat Owner $ownerName has created a Gate Pass for you. '
          'Please share the passcode ${pass.passcode ?? ''} '
          'at the entry with the guard.';

      final whatsappUrl = Uri.https(
        'wa.me',
        '/$phone',
        {'text': message},
      );

      final opened = await launchUrl(
        whatsappUrl,
        mode: LaunchMode.externalApplication,
      );

      if (!opened) {
        AppSnackbar.error(
          message: 'Unable to open WhatsApp.',
        );
      }
    } catch (error) {
      AppSnackbar.error(
        message: 'Unable to share Gate Pass via WhatsApp.',
      );
      debugPrint('WhatsApp sharing error: $error');
    }
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 25),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 15,
                color: Color(0xFF333333),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 6,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusRow(String status) {
    final isActive = status == 'ACTIVE';

    return Row(
      children: [
        const Expanded(
          flex: 5,
          child: Text(
            'Status',
            style: TextStyle(
              fontSize: 15,
              color: Color(0xFF333333),
            ),
          ),
        ),
        Expanded(
          flex: 6,
          child: Align(
            alignment: Alignment.centerRight,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 15,
                vertical: 7,
              ),
              decoration: BoxDecoration(
                color: isActive
                    ? const Color(0xFFD8EFDA)
                    : const Color(0xFFFCE2E0),
                borderRadius: BorderRadius.circular(7),
              ),
              child: Text(
                status,
                style: TextStyle(
                  fontSize: 14,
                  color: isActive
                      ? const Color(0xFF438B50)
                      : const Color(0xFFC94C45),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
