class NotificacionModel {
  final int id;
  final String usuarioId;
  final String? ticketId;
  final String tipo;
  final String titulo;
  final String cuerpo;
  final bool leida;
  final DateTime createdAt;

  NotificacionModel({
    required this.id,
    required this.usuarioId,
    this.ticketId,
    required this.tipo,
    required this.titulo,
    required this.cuerpo,
    required this.leida,
    required this.createdAt,
  });

  NotificacionModel copyWith({
    int? id,
    String? usuarioId,
    String? ticketId,
    String? tipo,
    String? titulo,
    String? cuerpo,
    bool? leida,
    DateTime? createdAt,
  }) =>
      NotificacionModel(
        id: id ?? this.id,
        usuarioId: usuarioId ?? this.usuarioId,
        ticketId: ticketId ?? this.ticketId,
        tipo: tipo ?? this.tipo,
        titulo: titulo ?? this.titulo,
        cuerpo: cuerpo ?? this.cuerpo,
        leida: leida ?? this.leida,
        createdAt: createdAt ?? this.createdAt,
      );

  factory NotificacionModel.fromJson(Map<String, dynamic> json) =>
      NotificacionModel(
        id: json['id'] as int,
        usuarioId: json['usuarioId'] as String? ?? json['usuario_id'] as String,
        ticketId: json['ticketId'] as String? ?? json['ticket_id'] as String?,
        tipo: json['tipo'] as String,
        titulo: json['titulo'] as String,
        cuerpo: json['cuerpo'] as String,
        leida: json['leida'] as bool,
        createdAt: DateTime.parse(json['createdAt'] as String? ?? json['created_at'] as String),
      );
}
