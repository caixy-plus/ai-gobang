import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_service.dart';
import 'game_provider.dart';

final reviewProvider = StateNotifierProvider<ReviewNotifier, ReviewState>((ref) {
  return ReviewNotifier(ref.read(apiProvider));
});

class ReviewState {
  final String? gameId;
  final bool isLoading;
  final List<Map<String, dynamic>> winrateCurve;
  final List<Map<String, dynamic>> keyMoves;
  final String? summary;
  final String? report;
  final String? error;

  ReviewState({
    this.gameId,
    this.isLoading = false,
    this.winrateCurve = const [],
    this.keyMoves = const [],
    this.summary,
    this.report,
    this.error,
  });

  ReviewState copyWith({
    String? gameId,
    bool? isLoading,
    List<Map<String, dynamic>>? winrateCurve,
    List<Map<String, dynamic>>? keyMoves,
    String? summary,
    String? report,
    String? error,
  }) =>
      ReviewState(
        gameId: gameId ?? this.gameId,
        isLoading: isLoading ?? this.isLoading,
        winrateCurve: winrateCurve ?? this.winrateCurve,
        keyMoves: keyMoves ?? this.keyMoves,
        summary: summary ?? this.summary,
        report: report ?? this.report,
        error: error ?? this.error,
      );
}

class ReviewNotifier extends StateNotifier<ReviewState> {
  final ApiService _api;

  ReviewNotifier(this._api) : super(ReviewState());

  Future<void> analyze(String gameId) async {
    state = state.copyWith(isLoading: true, error: null, gameId: gameId);
    try {
      final result = await _api.analyzeGame(gameId);
      state = state.copyWith(
        isLoading: false,
        winrateCurve: (result['winrateCurve'] as List? ?? []).cast<Map<String, dynamic>>(),
        keyMoves: (result['keyMoves'] as List? ?? []).cast<Map<String, dynamic>>(),
        summary: result['summary'] as String?,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> generateReport() async {
    final gid = state.gameId;
    if (gid == null) return;
    state = state.copyWith(isLoading: true, error: null);
    try {
      final result = await _api.reviewGame(gid);
      state = state.copyWith(
        isLoading: false,
        report: result['report'] as String?,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}
