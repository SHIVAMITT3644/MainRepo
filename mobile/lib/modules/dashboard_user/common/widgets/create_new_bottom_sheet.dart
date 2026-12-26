
import 'package:flutter/material.dart';

import '../../../../common/colors/app_colors.dart';

class CreateNewBottomSheet extends StatelessWidget {
  final VoidCallback onGatePassTap;
  final VoidCallback onDeliveryTap;
  final VoidCallback onRequestTicketTap;

  const CreateNewBottomSheet({
    super.key,
    required this.onGatePassTap,
    required this.onDeliveryTap,
    required this.onRequestTicketTap,
  });

  static Future<void> show({
    required BuildContext context,
    required VoidCallback onGatePassTap,
    required VoidCallback onDeliveryTap,
    required VoidCallback onRequestTicketTap,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      builder: (sheetContext) {
        return CreateNewBottomSheet(
          onGatePassTap: () {
            Navigator.pop(sheetContext);
            onGatePassTap();
          },
          onDeliveryTap: () {
            Navigator.pop(sheetContext);
            onDeliveryTap();
          },
          onRequestTicketTap: () {
            Navigator.pop(sheetContext);
            onRequestTicketTap();
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewPadding.bottom;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(10, 6, 10, 8 + bottomInset),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(51),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Top handle
          Container(
            width: 66,
            height: 6,
            decoration: BoxDecoration(
              color:  Colors.pink,
              borderRadius: BorderRadius.circular(10),
            ),
          ),

          const SizedBox(height: 21),

          // Heading and close button
          Row(
            children: [
              const Expanded(
                child: SizedBox(),
              ),
              const Expanded(
                flex: 3,
                child: Column(
                  children: [
                    Text(
                      'Create New',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF171717),
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Choose what you want to create.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF999999),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.primary,
                      size: 21,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Action cards
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _CreateActionCard(
                  title: 'Gate Pass',
                  description: 'Create a guest or visitor gate pass',
                  icon: Icons.qr_code_2_rounded,
                  iconColor: const Color(0xFFD63378),
                  backgroundColor: const Color(0xFFF9E5EF),
                  onTap: onGatePassTap,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _CreateActionCard(
                  title: 'Delivery',
                  description: 'Create a delivery entry pass',
                  icon: Icons.inventory_2_rounded,
                  iconColor: const Color(0xFFE98627),
                  backgroundColor: const Color(0xFFFFF0E3),
                  onTap: onDeliveryTap,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _CreateActionCard(
                  title: 'Create Ticket',
                  description: 'Report a society issue',
                  icon: Icons.description_rounded,
                  iconColor: const Color(0xFF279BCC),
                  backgroundColor: const Color(0xFFE5F3FB),
                  onTap: onRequestTicketTap,
                ),
              ),
            ],
          ),

          const SizedBox(height: 21),
        ],
      ),
    );
  }
}

class _CreateActionCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final Color iconColor;
  final Color backgroundColor;
  final VoidCallback onTap;

  const _CreateActionCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(11),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: SizedBox(
          height: 136,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 18, 8, 12),
            child: Column(
              children: [
                Container(
                  height: 44,
                  width: 44,
                  decoration: const BoxDecoration(
                    color: Color(0x55FFFFFF),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    size: 23,
                    color: iconColor,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF222222),
                  ),
                ),
                Expanded(
                  child: Text(
                    description,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF858585),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
