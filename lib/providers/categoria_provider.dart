import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/categoria_model.dart';
import '../data/repositories/categoria_repository.dart';

final categoriasProvider = FutureProvider<List<CategoriaModel>>((ref) async {
  final repository = ref.read(categoriaRepositoryProvider);
  return await repository.getCategorias();
});
