import 'tipo_problema_model.dart';

class CategoriaModel {
  final int id;
  final String nombre;
  final String icono;
  final int orden;
  final List<TipoProblemaModel> tiposProblema;

  CategoriaModel({
    required this.id,
    required this.nombre,
    required this.icono,
    required this.orden,
    required this.tiposProblema,
  });

  factory CategoriaModel.fromJson(Map<String, dynamic> json) =>
      CategoriaModel(
        id: (json['id'] as num).toInt(),
        nombre: json['nombre'] as String? ?? '',
        icono: json['icono'] as String? ?? '',
        orden: (json['orden'] as num?)?.toInt() ?? 0,
        tiposProblema: ((json['tiposProblema'] ?? json['tipos_problema'])
                    as List<dynamic>?)
                ?.map((e) =>
                    TipoProblemaModel.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
      );
}
