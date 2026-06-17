import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../core/config/api_config.dart';
import '../../core/services/biometric_service.dart';
import '../../core/theme/theme_provider.dart';
import '../../data/datasources/remote/auth_remote_datasource.dart';
import '../../data/models/user_model.dart';

class AuthRepository {
  final AuthRemoteDataSource _dataSource;
  final FlutterSecureStorage _storage;
  final BiometricService _biometricService;

  AuthRepository(this._dataSource, this._storage, this._biometricService);

  Future<Map<String, dynamic>> login(String email, String password) async {
    final result = await _dataSource.login(email, password);
    final token = result['token'] as String;
    final user = UserModel.fromJson(
        result['usuario'] as Map<String, dynamic>);

    await _storage.write(key: ApiConfig.authTokenKey, value: token);
    await _storage.write(
        key: ApiConfig.userDataKey, value: jsonEncode(user.toJson()));

    return {'token': token, 'usuario': user};
  }

  Future<UserModel?> getSavedUser() async {
    final data = await _storage.read(key: ApiConfig.userDataKey);
    if (data == null) return null;
    return UserModel.fromJson(jsonDecode(data) as Map<String, dynamic>);
  }

  Future<String?> getToken() async {
    return await _storage.read(key: ApiConfig.authTokenKey);
  }

  Future<bool> isBiometricEnabled() async {
    final value = await _storage.read(key: ApiConfig.biometricKey);
    return value == 'true';
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    await _storage.write(
        key: ApiConfig.biometricKey, value: enabled.toString());
  }

  Future<bool> canUseBiometric() async {
    return await _biometricService.canCheckBiometrics() &&
        await _biometricService.isDeviceSupported();
  }

  Future<BiometricAuthResult> authenticateWithBiometric() async {
    return await _biometricService.authenticate();
  }

  Future<void> logoutKeepBiometric() async {
    await _storage.delete(key: ApiConfig.authTokenKey);
    await _storage.delete(key: ApiConfig.userDataKey);
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final dataSource = ref.read(authRemoteDataSourceProvider);
  final storage = ref.read(secureStorageProvider);
  final biometricService = ref.read(biometricServiceProvider);
  return AuthRepository(dataSource, storage, biometricService);
});

final biometricServiceProvider = Provider<BiometricService>((ref) {
  return BiometricService();
});
