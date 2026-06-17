import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/user_model.dart';

class UserCard extends StatelessWidget {
  final UserModel usuario;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const UserCard({
    super.key,
    required this.usuario,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: _rolColor.withAlpha(30),
          child: Text(
            usuario.nombres.isNotEmpty
                ? usuario.nombres[0].toUpperCase()
                : '?',
            style: TextStyle(
              color: _rolColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          usuario.nombres,
          style: AppTextStyles.subtitleSemiBold(context),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _RolTag(rolId: usuario.rolId),
                const SizedBox(width: 8),
                if (usuario.especialidadNombre.isNotEmpty)
                  Text(
                    usuario.especialidadNombre,
                    style: AppTextStyles.caption(context, color: AppColors.textTertiary(context)),
                  ),
                ],
              ),
              Text(
                '${usuario.cargo} - ${usuario.ubicacionCompleta}',
                style: AppTextStyles.caption(context, color: AppColors.textTertiary(context)),
            ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: AppColors.urgenteLight),
          onPressed: onDelete,
        ),
      ),
    );
  }

  Color get _rolColor {
    switch (usuario.rolId) {
      case 1:
        return AppColors.urgenteLight;
      case 2:
        return AppColors.primaryLight;
      default:
        return AppColors.secondaryLight;
    }
  }
}

class _RolTag extends StatelessWidget {
  final int rolId;

  const _RolTag({required this.rolId});

  @override
  Widget build(BuildContext context) {
    final color = switch (rolId) {
      1 => AppColors.urgenteLight,
      2 => AppColors.primaryLight,
      _ => AppColors.secondaryLight,
    };
    final label = switch (rolId) {
      1 => 'Admin',
      2 => 'Técnico',
      _ => 'Usuario',
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(label, style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w600)),
    );
  }
}
