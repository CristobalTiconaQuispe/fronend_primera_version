import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../datasources/remote/user_remote_datasource.dart';
import '../models/user_model.dart';

class UserRepository {
  final UserRemoteDataSource _dataSource;

  UserRepository(this._dataSource);

  Future<List<UserModel>> getUsuarios(
      {int? rolId, int? especialidadId}) async {
    return await _dataSource.getUsuarios(rolId: rolId, especialidadId: especialidadId);
  }

  Future<UserModel> crearUsuario({
    required String nombres,
    required String email,
    required String password,
    required String cargo,
    required String piso,
    required String oficina,
    required int rolId,
    int? especialidadId,
  }) async {
    return await _dataSource.crearUsuario(
      nombres: nombres,
      email: email,
      password: password,
      cargo: cargo,
      piso: piso,
      oficina: oficina,
      rolId: rolId,
      especialidadId: especialidadId,
    );
  }

  Future<void> editarUsuario(String id,
      {String? nombres,
      String? cargo,
      String? piso,
      String? oficina,
      bool? activo}) async {
    await _dataSource.editarUsuario(id,
        nombres: nombres,
        cargo: cargo,
        piso: piso,
        oficina: oficina,
        activo: activo);
  }

  Future<void> desactivarUsuario(String id) async {
    await _dataSource.desactivarUsuario(id);
  }
}

final userRepositoryProvider = Provider<UserRepository>((ref) {
  final dataSource = ref.read(userRemoteDataSourceProvider);
  return UserRepository(dataSource);
});
