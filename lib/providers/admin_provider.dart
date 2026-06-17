import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/ticket_repository.dart';
import '../data/repositories/user_repository.dart';

class DashboardStats {
  final int totalUsuarios;
  final int totalTecnicos;
  final int tecnicosSistemas;
  final int tecnicosMantenimiento;
  final int tecnicosInternet;
  final int pendientes;
  final int enProgreso;
  final int resueltos;
  final int urgentes;

  const DashboardStats({
    required this.totalUsuarios,
    required this.totalTecnicos,
    required this.tecnicosSistemas,
    required this.tecnicosMantenimiento,
    required this.tecnicosInternet,
    required this.pendientes,
    required this.enProgreso,
    required this.resueltos,
    required this.urgentes,
  });
}

final dashboardStatsProvider =
    FutureProvider.autoDispose<DashboardStats>((ref) async {
  final userRepo = ref.read(userRepositoryProvider);
  final ticketRepo = ref.read(ticketRepositoryProvider);

  final users = await userRepo.getUsuarios();
  final tickets = await ticketRepo.getTickets();

  return DashboardStats(
    totalUsuarios: users.where((u) => u.rolId == 3 && u.activo).length,
    totalTecnicos: users.where((u) => u.rolId == 2 && u.activo).length,
    tecnicosSistemas: users.where((u) => u.rolId == 2 && u.activo && u.especialidadId == 1).length,
    tecnicosMantenimiento: users.where((u) => u.rolId == 2 && u.activo && u.especialidadId == 2).length,
    tecnicosInternet: users.where((u) => u.rolId == 2 && u.activo && u.especialidadId == 3).length,
    pendientes: tickets.where((t) => t.estadoId == 1).length,
    enProgreso: tickets.where((t) => t.estadoId == 2).length,
    resueltos: tickets.where((t) => t.estadoId == 3).length,
    urgentes:
        tickets.where((t) => t.prioridadId == 2 && t.estadoId != 3).length,
  );
});
