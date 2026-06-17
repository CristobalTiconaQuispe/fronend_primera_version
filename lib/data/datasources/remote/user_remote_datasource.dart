import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../models/user_model.dart';

class UserRemoteDataSource {
  final Dio _dio;

  UserRemoteDataSource(this._dio);

  Future<List<UserModel>> getUsuarios({int? rolId, int? especialidadId}) async {
    final params = <String, dynamic>{};
    if (rolId != null) {
      const roles = {1: 'admin', 2: 'tecnico', 3: 'usuario'};
      params['rol'] = roles[rolId];
    }
    if (especialidadId != null) params['especialidad'] = especialidadId;
    final response = await _dio.get('/usuarios', queryParameters: params);
    final list = response.data as List<dynamic>;
    return list
        .map((e) => UserModel.fromJson(e as Map<String, dynamic>))
        .toList();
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
    final response = await _dio.post('/usuarios', data: {
      'nombres': nombres,
      'email': email,
      'password': password,
      'cargo': cargo,
      'piso': piso,
      'oficina': oficina,
      'rol_id': rolId,
      'especialidad_id': especialidadId,
    });
    return UserModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> editarUsuario(String id,
      {String? nombres,
      String? cargo,
      String? piso,
      String? oficina,
      bool? activo}) async {
    final data = <String, dynamic>{};
    if (nombres != null) data['nombres'] = nombres;
    if (cargo != null) data['cargo'] = cargo;
    if (piso != null) data['piso'] = piso;
    if (oficina != null) data['oficina'] = oficina;
    if (activo != null) data['activo'] = activo;
    await _dio.put('/usuarios/$id', data: data);
  }

  Future<void> desactivarUsuario(String id) async {
    await _dio.delete('/usuarios/$id');
  }
}

final userRemoteDataSourceProvider = Provider<UserRemoteDataSource>((ref) {
  final dio = ref.read(dioProvider);
  return UserRemoteDataSource(dio);
});
