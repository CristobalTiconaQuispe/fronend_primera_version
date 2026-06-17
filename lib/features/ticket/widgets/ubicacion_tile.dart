import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class UbicacionTile extends StatelessWidget {
  final String piso;
  final String oficina;

  const UbicacionTile({
    super.key,
    required this.piso,
    required this.oficina,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.primaryLight.withAlpha(15),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.location_on_outlined, size: 18, color: AppColors.primaryLight),
          const SizedBox(width: 6),
          Text(
            'Piso $piso - Oficina $oficina',
            style: AppTextStyles.labelMedium(context, color: AppColors.primaryLight),
          ),
        ],
      ),
    );
  }
}
