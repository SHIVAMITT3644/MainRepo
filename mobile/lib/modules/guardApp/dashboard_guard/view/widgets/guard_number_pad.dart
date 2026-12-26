import 'package:flutter/material.dart';

import '../../../../../common/colors/app_colors.dart';

class GuardNumberPad extends StatelessWidget {
  final ValueChanged<String> onDigit;
  final VoidCallback onDelete;
  final VoidCallback onClear;
  final bool enabled;

  const GuardNumberPad({
    super.key,
    required this.onDigit,
    required this.onDelete,
    required this.onClear,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    const digits = [
      '1', '2', '3',
      '4', '5', '6',
      '7', '8', '9',
    ];

    return SizedBox(
      width: 280,
      child: Column(
        children: [
          for (var row = 0; row < 3; row++)
            Padding(
              padding: const EdgeInsets.only(bottom: 13),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (var column = 0; column < 3; column++)
                    _NumberKey(
                      label: digits[row * 3 + column],
                      enabled: enabled,
                      onTap: () => onDigit(digits[row * 3 + column]),
                    ),
                ],
              ),
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _NumberKey(
                label: 'C',
                enabled: enabled,
                onTap: onClear,
              ),
              _NumberKey(
                label: '0',
                enabled: enabled,
                onTap: () => onDigit('0'),
              ),
              _NumberKey(
                icon: Icons.backspace_outlined,
                enabled: enabled,
                onTap: onDelete,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NumberKey extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onTap;
  final bool enabled;

  const _NumberKey({
    this.label = '',
    this.icon,
    required this.onTap,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          height: 57,
          width: 82,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: AppColors.border),
          ),
          child: icon != null
              ? Icon(
                  icon,
                  color: AppColors.textPrimary,
                  size: 22,
                )
              : Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 21,
                    fontWeight: FontWeight.w600,
                  ),
                ),
        ),
      ),
    );
  }
}
