class AppConstants {
  static const String appName = 'Mesa de Ayuda';

  static const Map<int, String> roles = {
    1: 'admin',
    2: 'tecnico',
    3: 'usuario',
  };

  static const Map<int, String> especialidades = {
    1: 'sistemas',
    2: 'mantenimiento_computadoras',
    3: 'internet',
  };

  static const Map<int, String> estadosTicket = {
    1: 'Pendiente',
    2: 'En Progreso',
    3: 'Resuelto',
  };

  static const Map<int, String> prioridades = {
    1: 'Normal',
    2: 'Urgente',
  };
}
