import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../models/ticket_model.dart';

class TicketRemoteDataSource {
  final Dio _dio;

  TicketRemoteDataSource(this._dio);

  Future<List<TicketModel>> getTickets({
    int? estadoId,
    bool? urgente,
    String? tecnicoId,
    String? fechaInicio,
    String? fechaFin,
  }) async {
    final params = <String, dynamic>{};
    if (estadoId != null) params['estado'] = estadoId;
    if (urgente != null) params['urgente'] = urgente;
    if (tecnicoId != null) params['tecnicoId'] = tecnicoId;
    if (fechaInicio != null) params['fechaInicio'] = fechaInicio;
    if (fechaFin != null) params['fechaFin'] = fechaFin;
    final response = await _dio.get('/tickets', queryParameters: params);
    final list = response.data as List<dynamic>;
    return list
        .map((e) => TicketModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<TicketModel>> getTicketsUrgentes() async {
    final response = await _dio.get('/tickets/urgentes');
    final list = response.data as List<dynamic>;
    return list
        .map((e) => TicketModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<TicketModel> getTicket(String id) async {
    final response = await _dio.get('/tickets/$id');
    return TicketModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<TicketModel> crearTicket({
    required int categoriaId,
    required int tipoProblemaId,
    required String descripcion,
    required int prioridadId,
  }) async {
    final response = await _dio.post('/tickets', data: {
      'categoria_id': categoriaId,
      'tipo_problema_id': tipoProblemaId,
      'descripcion': descripcion,
      'prioridad_id': prioridadId,
    });
    return TicketModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> cambiarEstado(String ticketId, int estadoId,
      {String? comentario}) async {
    final data = <String, dynamic>{'estado_id': estadoId};
    if (comentario != null) {
      data['comentario'] = comentario;
    }
    await _dio.put('/tickets/$ticketId/estado', data: data);
  }

}

final ticketRemoteDataSourceProvider =
    Provider<TicketRemoteDataSource>((ref) {
  final dio = ref.read(dioProvider);
  return TicketRemoteDataSource(dio);
});
