import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class DrawerItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final String route;
  final bool isSelected;

  const DrawerItem({
    super.key,
    required this.label,
    required this.icon,
    required this.route,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: isSelected ? Colors.white : AppColors.iconInactive(context)),
      title: Text(label, style: AppTextStyles.bodyRegular(context)),
      selected: isSelected,
      selectedTileColor: AppColors.primaryLight,
      selectedColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      onTap: () => context.push(route),
    );
  }
}
