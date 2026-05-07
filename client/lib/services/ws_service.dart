import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../config.dart';

class WsService {
  WebSocketChannel? _channel;

  void connect(String gameId, void Function(Map<String, dynamic>) onMessage) {
    _channel = WebSocketChannel.connect(Uri.parse('$kWsBaseUrl/$gameId'));
    _channel!.stream.listen((data) {
      onMessage(jsonDecode(data));
    });
  }

  void sendMove(String gameId, String color, int x, int y) {
    _channel?.sink.add(jsonEncode({
      'type': 'MOVE',
      'color': color,
      'x': x,
      'y': y,
    }));
  }

  void disconnect() {
    _channel?.sink.close();
    _channel = null;
  }
}
