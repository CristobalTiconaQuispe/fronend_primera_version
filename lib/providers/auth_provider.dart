import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/user_model.dart';
import '../data/repositories/auth_repository.dart';

enum AuthStatus { unauthenticated, authenticated, loading, biometricPrompt }

class AuthState {
  final AuthStatus status;
  final UserModel? user;
  final String? token;
  final String? error;

  const AuthState({
    this.status = AuthStatus.unauthenticated,
    this.user,
    this.token,
    this.error,
  });

  AuthState copyWith({
    AuthStatus? status,
    UserModel? user,
    String? token,
    String? error,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      token: token ?? this.token,
      error: error,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repository;

  AuthNotifier(this._repository) : super(const AuthState()) {
    _checkSavedSession();
  }

  Future<void> _checkSavedSession() async {
    final token = await _repository.getToken();
    if (token != null) {
      final user = await _repository.getSavedUser();
      if (user != null) {
        final biometricEnabled = await _repository.isBiometricEnabled();
        if (biometricEnabled) {
          final canUse = await _repository.canUseBiometric();
          if (canUse) {
            final result = await _repository.authenticateWithBiometric();
            if (result.success) {
              state = AuthState(user: user, token: token, status: AuthStatus.authenticated);
              return;
            }
          }
          state = AuthState(user: user, token: token, status: AuthStatus.unauthenticated);
          return;
        }
        state = AuthState(user: user, token: token, status: AuthStatus.authenticated);
      }
    }
  }

  Future<void> login(String email, String password) async {
    state = state.copyWith(status: AuthStatus.loading, error: null);
    try {
      final result = await _repository.login(email, password);
      final user = result['usuario'] as UserModel;
      final token = result['token'] as String;

      final canUse = await _repository.canUseBiometric();
      final isEnabled = await _repository.isBiometricEnabled();
      if (canUse && !isEnabled) {
        state = AuthState(
          status: AuthStatus.biometricPrompt,
          user: user,
          token: token,
        );
        return;
      }

      state = AuthState(
        status: AuthStatus.authenticated,
        user: user,
        token: token,
      );
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        error: 'Error al iniciar sesión. Verifica tus credenciales.',
      );
    }
  }

  Future<String?> tryBiometricLogin() async {
    final canUse = await _repository.canUseBiometric();
    if (!canUse) return 'La biometría no está disponible en este dispositivo.';
    final result = await _repository.authenticateWithBiometric();
    if (result.success) {
      final user = await _repository.getSavedUser();
      final token = await _repository.getToken();
      if (user != null && token != null) {
        state = AuthState(
          status: AuthStatus.authenticated,
          user: user,
          token: token,
        );
        return null;
      }
      return 'No se encontró una sesión guardada. Inicia sesión manualmente.';
    }
    return result.errorMessage ?? 'No se pudo verificar tu huella. Intenta de nuevo.';
  }

  Future<void> enableBiometric() async {
    await _repository.setBiometricEnabled(true);
  }

  Future<void> disableBiometric() async {
    await _repository.setBiometricEnabled(false);
  }

  Future<bool> canUseBiometric() async {
    return await _repository.canUseBiometric();
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  void completeLogin() {
    final user = state.user;
    final token = state.token;
    if (user != null && token != null) {
      state = AuthState(
        status: AuthStatus.authenticated,
        user: user,
        token: token,
      );
    }
  }

  Future<void> logout() async {
    await _repository.logoutKeepBiometric();
    final isBiometric = await _repository.isBiometricEnabled();
    if (isBiometric) {
      final user = await _repository.getSavedUser();
      final token = await _repository.getToken();
      if (user != null && token != null) {
        state = AuthState(user: user, token: token, status: AuthStatus.unauthenticated);
        return;
      }
    }
    state = const AuthState();
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final repository = ref.read(authRepositoryProvider);
  return AuthNotifier(repository);
});

final currentUserProvider = Provider<UserModel?>((ref) {
  return ref.watch(authProvider).user;
});

final biometricEnabledProvider = FutureProvider<bool>((ref) async {
  final repository = ref.read(authRepositoryProvider);
  return await repository.isBiometricEnabled();
});
