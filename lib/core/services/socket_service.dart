import 'package:socket_io_client/socket_io_client.dart' as io;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/api_config.dart';

class SocketService {
  io.Socket? _socket;
  bool _connected = false;

  bool get isConnected => _connected;

  void connect(String token) {
    disconnect();
    _socket = io.io(
      ApiConfig.baseUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .enableForceNew()
          .setExtraHeaders({'Authorization': 'Bearer $token'})
          .build(),
    );

    _socket!.onConnect((_) {
      _connected = true;
    });

    _socket!.onDisconnect((_) {
      _connected = false;
    });

    _socket!.connect();
  }

  void onNuevoTicket(void Function(dynamic data) callback) {
    _socket?.on('nuevo_ticket', callback);
  }

  void onTicketActualizado(void Function(dynamic data) callback) {
    _socket?.on('ticket_actualizado', callback);
  }

  void disconnect() {
    _socket?.disconnect();
    _socket = null;
    _connected = false;
  }
}

final socketServiceProvider = Provider<SocketService>((ref) {
  return SocketService();
});
