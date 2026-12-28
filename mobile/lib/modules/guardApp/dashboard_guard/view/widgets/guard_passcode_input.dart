import 'package:flutter/material.dart';

import '../../../../../common/colors/app_colors.dart';

class GuardPasscodeInput extends StatelessWidget {
  final String passcode;

  const GuardPasscodeInput({
    super.key,
    required this.passcode,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 8.0;
        final boxWidth = ((constraints.maxWidth - (spacing * 5)) / 6)
            .clamp(0.0, 45.0);

        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(6, (index) {
            final hasDigit = index < passcode.length;
            final isCurrent =
                index == passcode.length && passcode.length < 6;

            return Padding(
              padding: EdgeInsets.only(
                right: index == 5 ? 0 : spacing,
              ),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeInOut,
                height: 58,
                width: boxWidth,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: hasDigit ? AppColors.softPink : AppColors.white,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(
                    color: isCurrent
                        ? AppColors.primary
                        : hasDigit
                            ? AppColors.primary.withValues(alpha: 0.45)
                            : AppColors.border,
                    width: isCurrent ? 2 : 1.2,
                  ),
                  boxShadow: isCurrent
                      ? [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.12),
                            blurRadius: 10,
                            spreadRadius: 1,
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  hasDigit ? passcode[index] : '',
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
