import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/screen_size.dart';
import '../../../providers/auth_provider.dart';
import '../../shared/widgets/custom_app_bar.dart';
import '../widgets/category_button.dart';

class UserHomeScreen extends ConsumerWidget {
  const UserHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final isSmall = ScreenSize.isSmall(context);

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Mesa de Ayuda',
        showBack: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => context.push('/notificaciones'),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/ajustes'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(ScreenSize.horizontalPadding(context)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '¡Hola, ${user?.nombres ?? ''}!',
              style: AppTextStyles.titleBold(context),
            ),
            SizedBox(height: isSmall ? 4 : 8),
            Text(
              '¿En qué podemos ayudarte hoy?',
              style: AppTextStyles.bodyRegular(context, color: AppColors.textSecondary(context)),
            ),
            SizedBox(height: isSmall ? 16 : 24),
            Column(
              children: [
                CategoryButton(
                  title: 'SISTEMAS',
                  subtitle: 'Problemas con programas, inicio de sesión, correo...',
                  icon: Icons.computer,
                  color: AppColors.sistemasLight,
                  onTap: () => context.push('/usuario/crear-ticket/1'),
                ),
                SizedBox(height: isSmall ? 10 : 14),
                CategoryButton(
                  title: 'MANTENIMIENTO DE PC',
                  subtitle: 'La computadora no enciende, teclado, pantalla...',
                  icon: Icons.build,
                  color: AppColors.mantenimientoLight,
                  onTap: () => context.push('/usuario/crear-ticket/2'),
                ),
                SizedBox(height: isSmall ? 10 : 14),
                CategoryButton(
                  title: 'INTERNET',
                  subtitle: 'WiFi lento, no hay conexión, se cae...',
                  icon: Icons.wifi,
                  color: AppColors.internetLight,
                  onTap: () => context.push('/usuario/crear-ticket/3'),
                ),
              ],
            ),
            SizedBox(height: isSmall ? 20 : 28),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => context.push('/usuario/mis-tickets'),
                icon: const Icon(Icons.list_alt),
                label: Text(
                  'Mis Tickets',
                  style: AppTextStyles.subtitleSemiBold(context),
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
