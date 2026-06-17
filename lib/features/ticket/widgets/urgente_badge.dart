import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class UrgenteBadge extends StatelessWidget {
  const UrgenteBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.urgenteLight.withAlpha(25),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.urgenteLight, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.warning_amber_rounded, size: 12, color: AppColors.urgenteLight),
          const SizedBox(width: 3),
          Text(
            'URGENTE',
            style: AppTextStyles.caption(context, color: AppColors.urgenteLight),
          ),
        ],
      ),
    );
  }
}
