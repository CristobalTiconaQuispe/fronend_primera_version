class TipoProblemaModel {
  final int id;
  final int categoriaId;
  final String nombreInterno;
  final String nombreMostrar;

  TipoProblemaModel({
    required this.id,
    required this.categoriaId,
    required this.nombreInterno,
    required this.nombreMostrar,
  });

  factory TipoProblemaModel.fromJson(Map<String, dynamic> json) =>
      TipoProblemaModel(
        id: (json['id'] as num).toInt(),
        categoriaId: (json['categoriaId'] as num?)?.toInt() ?? 0,
        nombreInterno: json['nombreInterno'] as String? ?? '',
        nombreMostrar: json['nombreMostrar'] as String? ?? '',
      );
}
