import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/repositories/auth_repository.dart';

Future<bool> showEnableBiometricDialog(BuildContext context, WidgetRef ref) async {
  final biometricService = ref.read(biometricServiceProvider);
  final canUse = await biometricService.canCheckBiometrics() && await biometricService.isDeviceSupported();
  if (!canUse) return false;
  if (!context.mounted) return false;

  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('¿Activar huella digital?'),
      content: const Text(
        '¿Quieres usar la huella que ya tienes registrada en tu celular para iniciar sesión rápidamente?',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Ahora no'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          style: TextButton.styleFrom(foregroundColor: AppColors.primaryLight),
          child: const Text('Activar'),
        ),
      ],
    ),
  );

  if (result == true && context.mounted) {
    final authResult = await biometricService.authenticate();
    if (authResult.success) {
      await ref.read(authRepositoryProvider).setBiometricEnabled(true);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Huella digital activada correctamente'),
            backgroundColor: AppColors.resueltoLight,
          ),
        );
      }
      return true;
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(authResult.errorMessage ?? 'No se pudo verificar tu huella. Intenta de nuevo.'),
          backgroundColor: AppColors.urgenteLight,
        ),
      );
    }
  }
  return false;
}
