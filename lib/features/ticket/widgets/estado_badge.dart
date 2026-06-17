import 'package:flutter/material.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class EstadoBadge extends StatelessWidget {
  final int estadoId;

  const EstadoBadge({super.key, required this.estadoId});

  Color get _color {
    switch (estadoId) {
      case 1:
        return AppColors.pendienteLight;
      case 2:
        return AppColors.progresoLight;
      case 3:
        return AppColors.resueltoLight;
      default:
        return Colors.grey;
    }
  }

  IconData get _icon {
    switch (estadoId) {
      case 1:
        return Icons.schedule;
      case 2:
        return Icons.sync;
      case 3:
        return Icons.check_circle;
      default:
        return Icons.help;
    }
  }

  String get _label => AppConstants.estadosTicket[estadoId] ?? 'Desconocido';

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _color.withAlpha(30),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_icon, size: 12, color: _color),
          const SizedBox(width: 4),
          Text(
            _label,
            style: AppTextStyles.caption(context, color: _color),
          ),
        ],
      ),
    );
  }
}
