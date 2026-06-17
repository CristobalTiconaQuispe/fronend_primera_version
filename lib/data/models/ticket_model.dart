import '../../core/constants/app_constants.dart';

class TicketModel {
  final String id;
  final String usuarioId;
  final String? tecnicoId;
  final int categoriaId;
  final int tipoProblemaId;
  final int prioridadId;
  final int estadoId;
  final String descripcion;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? usuarioNombre;
  final String? usuarioCargo;
  final String? usuarioPiso;
  final String? usuarioOficina;
  final String? categoriaNombre;
  final String? tipoProblemaNombre;
  final String? tecnicoNombre;

  TicketModel({
    required this.id,
    required this.usuarioId,
    this.tecnicoId,
    required this.categoriaId,
    required this.tipoProblemaId,
    required this.prioridadId,
    required this.estadoId,
    required this.descripcion,
    required this.createdAt,
    required this.updatedAt,
    this.usuarioNombre,
    this.usuarioCargo,
    this.usuarioPiso,
    this.usuarioOficina,
    this.categoriaNombre,
    this.tipoProblemaNombre,
    this.tecnicoNombre,
  });

  factory TicketModel.fromJson(Map<String, dynamic> json) => TicketModel(
        id: json['id'] as String,
        usuarioId: json['usuarioId'] as String? ?? json['usuario_id'] as String,
        tecnicoId: json['tecnicoId'] as String? ?? json['tecnico_id'] as String?,
        categoriaId: (json['categoriaId'] as num? ?? json['categoria_id'] as num).toInt(),
        tipoProblemaId: (json['tipoProblemaId'] as num? ?? json['tipo_problema_id'] as num).toInt(),
        prioridadId: (json['prioridadId'] as num? ?? json['prioridad_id'] as num).toInt(),
        estadoId: (json['estadoId'] as num? ?? json['estado_id'] as num).toInt(),
        descripcion: json['descripcion'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String? ?? json['created_at'] as String),
        updatedAt: DateTime.parse(json['updatedAt'] as String? ?? json['updated_at'] as String),
        usuarioNombre: json['usuarioNombre'] as String? ?? json['usuario_nombre'] as String? ?? _fromNested(json, 'usuario', 'nombres'),
        usuarioCargo: json['usuarioCargo'] as String? ?? json['usuario_cargo'] as String? ?? _fromNested(json, 'usuario', 'cargo'),
        usuarioPiso: json['usuarioPiso'] as String? ?? json['usuario_piso'] as String? ?? _fromNested(json, 'usuario', 'piso'),
        usuarioOficina: json['usuarioOficina'] as String? ?? json['usuario_oficina'] as String? ?? _fromNested(json, 'usuario', 'oficina'),
        categoriaNombre: json['categoriaNombre'] as String? ?? json['categoria_nombre'] as String? ?? _fromNested(json, 'categoria', 'nombre'),
        tipoProblemaNombre: json['tipoProblemaNombre'] as String? ?? json['tipo_problema_nombre'] as String? ?? _fromNested(json, 'tipoProblema', 'nombreMostrar'),
        tecnicoNombre: json['tecnicoNombre'] as String? ?? json['tecnico_nombre'] as String? ?? _fromNested(json, 'tecnico', 'nombres'),
      );

  static String? _fromNested(Map<String, dynamic> json, String nestedKey, String fieldKey) {
    final nested = json[nestedKey] as Map<String, dynamic>?;
    return nested?[fieldKey] as String?;
  }

  bool get esUrgente => prioridadId == 2;

  String get estadoNombre => AppConstants.estadosTicket[estadoId] ?? 'Desconocido';

  String get ubicacionCompleta {
    if (usuarioPiso == null || usuarioOficina == null) return '';
    return 'Piso $usuarioPiso - Oficina $usuarioOficina';
  }
}
