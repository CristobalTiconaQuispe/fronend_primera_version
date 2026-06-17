import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../shared/widgets/custom_app_bar.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final user = ref.watch(currentUserProvider);
    final biometricAsync = ref.watch(biometricEnabledProvider);

    return Scaffold(
      appBar: CustomAppBar(title: 'Ajustes'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (user != null) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: AppColors.primaryLight.withAlpha(30),
                    child: Text(
                      user.nombres.isNotEmpty ? user.nombres[0].toUpperCase() : '?',
                      style: const TextStyle(
                        color: AppColors.primaryLight,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user.nombres, style: AppTextStyles.subtitleSemiBold(context)),
                        Text(
                          '${user.rolNombre} - ${user.cargo}',
                          style: AppTextStyles.caption(context, color: AppColors.textSecondary(context)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
          _SeccionTitulo(titulo: 'Apariencia'),
          const SizedBox(height: 8),
          _OpcionRadio(
            icon: Icons.light_mode,
            titulo: 'Claro',
            selected: themeMode == AppThemeMode.light,
            onTap: () => ref.read(themeModeProvider.notifier).setThemeMode(AppThemeMode.light),
          ),
          _OpcionRadio(
            icon: Icons.dark_mode,
            titulo: 'Oscuro',
            selected: themeMode == AppThemeMode.dark,
            onTap: () => ref.read(themeModeProvider.notifier).setThemeMode(AppThemeMode.dark),
          ),
          _OpcionRadio(
            icon: Icons.settings_brightness,
            titulo: 'Seguir sistema',
            selected: themeMode == AppThemeMode.system,
            onTap: () => ref.read(themeModeProvider.notifier).setThemeMode(AppThemeMode.system),
          ),
          const SizedBox(height: 24),
          _SeccionTitulo(titulo: 'Seguridad'),
          const SizedBox(height: 8),
          _OpcionConToggle(
            icon: Icons.fingerprint,
            titulo: 'Inicio rápido con huella',
            value: biometricAsync.valueOrNull ?? false,
            onChanged: (v) async {
              if (v) {
                final error = await ref.read(authProvider.notifier).tryBiometricLogin();
                if (error == null) {
                  ref.read(authProvider.notifier).enableBiometric();
                } else if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(error),
                      backgroundColor: AppColors.urgenteLight,
                    ),
                  );
                }
              } else {
                ref.read(authProvider.notifier).disableBiometric();
              }
              ref.invalidate(biometricEnabledProvider);
            },
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () async {
                await ref.read(authProvider.notifier).logout();
                if (context.mounted) context.go('/login');
              },
              icon: const Icon(Icons.logout, color: AppColors.urgenteLight),
              label: const Text('Cerrar sesión', style: TextStyle(color: AppColors.urgenteLight)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.urgenteLight),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SeccionTitulo extends StatelessWidget {
  final String titulo;
  const _SeccionTitulo({required this.titulo});

  @override
  Widget build(BuildContext context) {
    return Text(titulo, style: AppTextStyles.subtitleSemiBold(context));
  }
}

class _OpcionRadio extends StatelessWidget {
  final IconData icon;
  final String titulo;
  final bool selected;
  final VoidCallback onTap;

  const _OpcionRadio({
    required this.icon,
    required this.titulo,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: selected ? Theme.of(context).colorScheme.primary : null),
      title: Text(titulo),
      trailing: selected
          ? Icon(Icons.check_circle, color: Theme.of(context).colorScheme.primary)
          : Icon(Icons.circle_outlined, color: AppColors.iconInactive(context)),
    );
  }
}

class _OpcionConToggle extends StatelessWidget {
  final IconData icon;
  final String titulo;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _OpcionConToggle({
    required this.icon,
    required this.titulo,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(titulo),
      trailing: Switch(value: value, onChanged: onChanged),
    );
  }
}
