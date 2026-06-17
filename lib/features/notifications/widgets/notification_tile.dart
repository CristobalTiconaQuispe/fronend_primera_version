import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/notificacion_model.dart';

class NotificationTile extends StatelessWidget {
  final NotificacionModel notificacion;
  final VoidCallback onTap;

  const NotificationTile({
    super.key,
    required this.notificacion,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: _iconColor.withAlpha(25),
        child: Icon(_tipoIcon, color: _iconColor, size: 20),
      ),
      title: Text(
        notificacion.titulo,
        style: AppTextStyles.bodyRegular(context).copyWith(
          fontWeight: notificacion.leida ? FontWeight.w400 : FontWeight.w600,
        ),
      ),
      subtitle: Text(
        notificacion.cuerpo,
        style: AppTextStyles.caption(context, color: AppColors.textSecondary(context)),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: notificacion.leida
          ? null
          : Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                color: AppColors.primaryLight,
                shape: BoxShape.circle,
              ),
            ),
    );
  }

  IconData get _tipoIcon {
    switch (notificacion.tipo) {
      case 'nuevo_ticket':
        return Icons.assignment_add;
      case 'cambio_estado':
        return Icons.update;
      case 'asignacion':
        return Icons.person_add;
      default:
        return Icons.notifications;
    }
  }

  Color get _iconColor {
    switch (notificacion.tipo) {
      case 'nuevo_ticket':
        return AppColors.urgenteLight;
      case 'cambio_estado':
        return AppColors.resueltoLight;
      case 'asignacion':
        return AppColors.primaryLight;
      default:
        return Colors.grey;
    }
  }
}
