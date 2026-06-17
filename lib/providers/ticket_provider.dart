import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/ticket_model.dart';
import '../data/repositories/ticket_repository.dart';

class TicketListState {
  final List<TicketModel> tickets;
  final bool loading;
  final String? error;

  const TicketListState({
    this.tickets = const [],
    this.loading = false,
    this.error,
  });

  TicketListState copyWith({
    List<TicketModel>? tickets,
    bool? loading,
    String? error,
  }) {
    return TicketListState(
      tickets: tickets ?? this.tickets,
      loading: loading ?? this.loading,
      error: error,
    );
  }
}

class TicketListNotifier extends StateNotifier<TicketListState> {
  final TicketRepository _repository;

  TicketListNotifier(this._repository) : super(const TicketListState());

  Future<void> loadTickets({int? estadoId, bool? urgente}) async {
    state = state.copyWith(loading: true, error: null);
    try {
      final tickets = await _repository.getTickets(
        estadoId: estadoId,
        urgente: urgente,
      );
      state = TicketListState(tickets: tickets);
    } catch (e) {
      state = state.copyWith(
        loading: false,
        error: 'Error al cargar tickets',
      );
    }
  }

  Future<void> loadUrgentes() async {
    state = state.copyWith(loading: true, error: null);
    try {
      final tickets = await _repository.getTicketsUrgentes();
      state = TicketListState(tickets: tickets);
    } catch (e) {
      state = state.copyWith(
        loading: false,
        error: 'Error al cargar tickets urgentes',
      );
    }
  }

  Future<void> cambiarEstado(String ticketId, int estadoId,
      {String? comentario}) async {
    try {
      await _repository.cambiarEstado(ticketId, estadoId,
          comentario: comentario);
      await loadTickets();
    } catch (e) {
      state = state.copyWith(error: 'Error al cambiar estado');
      rethrow;
    }
  }

}

final ticketListProvider =
    StateNotifierProvider<TicketListNotifier, TicketListState>((ref) {
  final repository = ref.read(ticketRepositoryProvider);
  return TicketListNotifier(repository);
});

final ticketDetailProvider =
    FutureProvider.family.autoDispose<TicketModel, String>((ref, id) async {
  final repository = ref.read(ticketRepositoryProvider);
  return await repository.getTicket(id);
});


