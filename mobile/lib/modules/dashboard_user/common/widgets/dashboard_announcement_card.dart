
import 'package:flutter/material.dart';

import '../../../../common/colors/app_colors.dart';
import '../../../announcement/model/announcement_model.dart';
import 'app_container_card.dart';

class DashboardAnnouncementCard extends StatelessWidget {
  final Announcement announcement;
  final bool compact;

  const DashboardAnnouncementCard({
    super.key,
    required this.announcement,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return AppContainerCard(
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: AppColors.softPink,
                child: Icon(
                  Icons.campaign_rounded,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  announcement.title ?? 'Announcement',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            announcement.content ?? '',
            maxLines: compact ? 2 : null,
            overflow: compact ? TextOverflow.ellipsis : null,
            style: const TextStyle(
              fontSize: 14,
              height: 1.5,
              color: AppColors.textSecondary,
            ),
          ),
          if (announcement.createdAt != null) ...[
            const SizedBox(height: 12),
            Text(
              '${announcement.createdAt!.day.toString().padLeft(2, '0')}/'
              '${announcement.createdAt!.month.toString().padLeft(2, '0')}/'
              '${announcement.createdAt!.year}',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.hint,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
