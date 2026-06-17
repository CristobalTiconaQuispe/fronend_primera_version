import 'package:local_auth/error_codes.dart' as auth_errors;
import 'package:local_auth/local_auth.dart';

class BiometricAuthResult {
  final bool success;
  final String? errorMessage;

  const BiometricAuthResult({
    required this.success,
    this.errorMessage,
  });
}

class BiometricService {
  final LocalAuthentication _auth = LocalAuthentication();

  Future<bool> canCheckBiometrics() async {
    try {
      return await _auth.canCheckBiometrics;
    } catch (_) {
      return false;
    }
  }

  Future<bool> isDeviceSupported() async {
    try {
      return await _auth.isDeviceSupported();
    } catch (_) {
      return false;
    }
  }

  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _auth.getAvailableBiometrics();
    } catch (_) {
      return [];
    }
  }

  Future<BiometricAuthResult> authenticate() async {
    try {
      await _auth.authenticate(
        localizedReason: 'Escanea tu huella para iniciar sesión',
        options: const AuthenticationOptions(
          biometricOnly: false,
          stickyAuth: true,
        ),
      );
      return const BiometricAuthResult(success: true);
    } on Exception catch (e) {
      final message = _mapError(e);
      return BiometricAuthResult(success: false, errorMessage: message);
    }
  }

  String _mapError(Exception error) {
    final code = error.toString();
    if (code.contains(auth_errors.notAvailable)) {
      return 'La huella digital no está disponible en este dispositivo.';
    }
    if (code.contains(auth_errors.notEnrolled)) {
      return 'No hay huellas registradas en el dispositivo. Registra una en Ajustes.';
    }
    if (code.contains(auth_errors.lockedOut)) {
      return 'Demasiados intentos. Espera un momento e intenta de nuevo.';
    }
    if (code.contains(auth_errors.permanentlyLockedOut)) {
      return 'La huella fue bloqueada. Usa tu PIN/patrón para desbloquear.';
    }
    if (code.contains(auth_errors.passcodeNotSet)) {
      return 'Tu dispositivo no tiene un PIN/patrón de seguridad configurado.';
    }
    return 'No se pudo verificar tu huella. Intenta de nuevo.';
  }
}
