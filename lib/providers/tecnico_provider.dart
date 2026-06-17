import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/ticket_model.dart';
import '../data/repositories/ticket_repository.dart';
import 'auth_provider.dart';

class TecnicoDashboardStats {
  final int pendientes;
  final int enProgreso;
  final int resueltos;
  final int urgentes;
  final int asignadosAMi;
  final int atendidos;

  const TecnicoDashboardStats({
    required this.pendientes,
    required this.enProgreso,
    required this.resueltos,
    required this.urgentes,
    required this.asignadosAMi,
    required this.atendidos,
  });
}

final tecnicoDashboardStatsProvider =
    FutureProvider.autoDispose<TecnicoDashboardStats>((ref) async {
  final repo = ref.read(ticketRepositoryProvider);
  final userId = ref.read(currentUserProvider)?.id;

  final calls = <Future<List<TicketModel>>>[
    repo.getTickets(estadoId: 1),
    repo.getTickets(estadoId: 2),
    repo.getTickets(estadoId: 3),
    repo.getTickets(urgente: true),
  ];

  if (userId != null) {
    calls.add(repo.getTickets(tecnicoId: userId));
  }

  final results = await Future.wait(calls);

  final pendientes = results[0].length;
  final enProgreso = results[1].length;
  final resueltos = results[2].length;
  final urgentes = results[3].length;

  int asignadosAMi = 0;
  int atendidos = 0;
  if (userId != null && results.length > 4) {
    final misTickets = results[4];
    asignadosAMi = misTickets.length;
    atendidos = misTickets.where((t) => t.estadoId >= 2).length;
  }

  return TecnicoDashboardStats(
    pendientes: pendientes,
    enProgreso: enProgreso,
    resueltos: resueltos,
    urgentes: urgentes,
    asignadosAMi: asignadosAMi,
    atendidos: atendidos,
  );
});
