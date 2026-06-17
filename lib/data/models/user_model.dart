class UserModel {
  final String id;
  final String nombres;
  final String email;
  final String cargo;
  final String piso;
  final String oficina;
  final int rolId;
  final int? especialidadId;
  final bool activo;

  UserModel({
    required this.id,
    required this.nombres,
    required this.email,
    required this.cargo,
    required this.piso,
    required this.oficina,
    required this.rolId,
    this.especialidadId,
    this.activo = true,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] as String? ?? '',
        nombres: json['nombres'] as String? ?? '',
        email: json['email'] as String? ?? '',
        cargo: json['cargo'] as String? ?? '',
        piso: json['piso'] as String? ?? '',
        oficina: json['oficina'] as String? ?? '',
        rolId: (json['rolId'] as num?)?.toInt() ?? (json['rol_id'] as num?)?.toInt() ?? 3,
        especialidadId: (json['especialidadId'] as num?)?.toInt() ?? (json['especialidad_id'] as num?)?.toInt(),
        activo: json['activo'] as bool? ?? true,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'nombres': nombres,
        'email': email,
        'cargo': cargo,
        'piso': piso,
        'oficina': oficina,
        'rol_id': rolId,
        'especialidad_id': especialidadId,
        'activo': activo,
      };

  String get rolNombre {
    switch (rolId) {
      case 1:
        return 'Administrador';
      case 2:
        return 'Técnico';
      case 3:
        return 'Usuario';
      default:
        return 'Desconocido';
    }
  }

  String get especialidadNombre {
    if (especialidadId == null) return '';
    switch (especialidadId) {
      case 1:
        return 'Sistemas';
      case 2:
        return 'Mantenimiento de PC';
      case 3:
        return 'Internet';
      default:
        return '';
    }
  }

  String get ubicacionCompleta => 'Piso $piso - Oficina $oficina';
}
