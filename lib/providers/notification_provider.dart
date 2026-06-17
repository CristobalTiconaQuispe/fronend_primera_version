import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/network/api_client.dart';
import '../data/models/notificacion_model.dart';

class NotificationState {
  final List<NotificacionModel> notifications;
  final bool loading;

  const NotificationState({
    this.notifications = const [],
    this.loading = false,
  });

  NotificationState copyWith({
    List<NotificacionModel>? notifications,
    bool? loading,
  }) {
    return NotificationState(
      notifications: notifications ?? this.notifications,
      loading: loading ?? this.loading,
    );
  }

  int get unreadCount =>
      notifications.where((n) => !n.leida).length;
}

class NotificationNotifier extends StateNotifier<NotificationState> {
  final Dio _dio;

  NotificationNotifier(this._dio) : super(const NotificationState());

  Future<void> loadNotifications() async {
    state = state.copyWith(loading: true);
    try {
      final response = await _dio.get('/notificaciones');
      final list = response.data as List<dynamic>;
      state = NotificationState(
        notifications: list
            .map((e) => NotificacionModel.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    } catch (_) {
      state = state.copyWith(loading: false);
    }
  }

  void addNotification(NotificacionModel notification) {
    state = state.copyWith(
      notifications: [notification, ...state.notifications],
    );
  }

  Future<void> markAsRead(int id) async {
    try {
      await _dio.put('/notificaciones/$id/leer');
      state = state.copyWith(
        notifications: state.notifications.map((n) {
          if (n.id == id) return n.copyWith(leida: true);
          return n;
        }).toList(),
      );
    } catch (_) {}
  }

  Future<void> markAllAsRead() async {
    final ids = state.notifications
        .where((n) => !n.leida)
        .map((n) => n.id)
        .toList();
    for (final id in ids) {
      try {
        await _dio.put('/notificaciones/$id/leer');
      } catch (_) {}
    }
    state = state.copyWith(
      notifications: state.notifications
          .map((n) => n.copyWith(leida: true))
          .toList(),
    );
  }
}

final notificationProvider =
    StateNotifierProvider<NotificationNotifier, NotificationState>((ref) {
  final dio = ref.read(dioProvider);
  return NotificationNotifier(dio);
});
