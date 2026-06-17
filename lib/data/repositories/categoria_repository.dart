import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../datasources/remote/categoria_remote_datasource.dart';
import '../models/categoria_model.dart';

class CategoriaRepository {
  final CategoriaRemoteDataSource _dataSource;

  CategoriaRepository(this._dataSource);

  Future<List<CategoriaModel>> getCategorias() async {
    return await _dataSource.getCategorias();
  }
}

final categoriaRepositoryProvider = Provider<CategoriaRepository>((ref) {
  final dataSource = ref.read(categoriaRemoteDataSourceProvider);
  return CategoriaRepository(dataSource);
});
