import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_service.dart';
import 'game_provider.dart';

final chatProvider = StateNotifierProvider<ChatNotifier, List<ChatMessage>>((ref) {
  return ChatNotifier(ref.read(apiProvider));
});

class ChatMessage {
  final String role;
  final String content;

  ChatMessage({required this.role, required this.content});
}

class ChatNotifier extends StateNotifier<List<ChatMessage>> {
  final ApiService _api;

  ChatNotifier(this._api) : super([]);

  Future<void> send(String gameId, String message) async {
    state = [...state, ChatMessage(role: 'user', content: message)];
    try {
      final result = await _api.chat(gameId, message);
      final reply = result['reply'] as String? ?? '...';
      state = [...state, ChatMessage(role: 'assistant', content: reply)];
    } catch (e) {
      state = [...state, ChatMessage(role: 'assistant', content: '请求失败，请稍后重试。')];
    }
  }
}
