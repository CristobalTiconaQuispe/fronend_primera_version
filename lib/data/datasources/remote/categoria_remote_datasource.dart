import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../models/categoria_model.dart';

class CategoriaRemoteDataSource {
  final Dio _dio;

  CategoriaRemoteDataSource(this._dio);

  Future<List<CategoriaModel>> getCategorias() async {
    final response = await _dio.get('/categorias');
    final list = response.data as List<dynamic>;
    return list
        .map((e) => CategoriaModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}

final categoriaRemoteDataSourceProvider =
    Provider<CategoriaRemoteDataSource>((ref) {
  final dio = ref.read(dioProvider);
  return CategoriaRemoteDataSource(dio);
});
