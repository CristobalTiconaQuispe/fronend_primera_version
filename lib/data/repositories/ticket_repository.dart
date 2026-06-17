import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../datasources/remote/ticket_remote_datasource.dart';
import '../models/ticket_model.dart';

class TicketRepository {
  final TicketRemoteDataSource _dataSource;

  TicketRepository(this._dataSource);

  Future<List<TicketModel>> getTickets({
    int? estadoId,
    bool? urgente,
    String? tecnicoId,
    String? fechaInicio,
    String? fechaFin,
  }) async {
    return await _dataSource.getTickets(
      estadoId: estadoId,
      urgente: urgente,
      tecnicoId: tecnicoId,
      fechaInicio: fechaInicio,
      fechaFin: fechaFin,
    );
  }

  Future<List<TicketModel>> getTicketsUrgentes() async {
    return await _dataSource.getTicketsUrgentes();
  }

  Future<TicketModel> getTicket(String id) async {
    return await _dataSource.getTicket(id);
  }

  Future<TicketModel> crearTicket({
    required int categoriaId,
    required int tipoProblemaId,
    required String descripcion,
    required int prioridadId,
  }) async {
    return await _dataSource.crearTicket(
      categoriaId: categoriaId,
      tipoProblemaId: tipoProblemaId,
      descripcion: descripcion,
      prioridadId: prioridadId,
    );
  }

  Future<void> cambiarEstado(String ticketId, int estadoId,
      {String? comentario}) async {
    await _dataSource.cambiarEstado(ticketId, estadoId, comentario: comentario);
  }

}

final ticketRepositoryProvider = Provider<TicketRepository>((ref) {
  final dataSource = ref.read(ticketRemoteDataSourceProvider);
  return TicketRepository(dataSource);
});
