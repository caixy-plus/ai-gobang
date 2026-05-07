import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/move.dart';
import '../models/stone_color.dart';
import '../services/api_service.dart';
import '../services/ws_service.dart';

final apiProvider = Provider((ref) => ApiService());
final wsProvider = Provider((ref) => WsService());

final gameProvider = StateNotifierProvider<GameNotifier, GameState>((ref) {
  return GameNotifier(ref.read(apiProvider), ref.read(wsProvider));
});

class GameState {
  final String? gameId;
  final List<List<StoneColor?>> board;
  final List<Move> moves;
  final bool isLoading;
  final String? error;

  // Analysis state
  final bool isAnalyzing;
  final double? winrate;
  final double? scoreLead;
  final List<Map<String, dynamic>> bestMoves;
  final String? aiComment;

  GameState({
    this.gameId,
    List<List<StoneColor?>>? board,
    this.moves = const [],
    this.isLoading = false,
    this.error,
    this.isAnalyzing = false,
    this.winrate,
    this.scoreLead,
    this.bestMoves = const [],
    this.aiComment,
  }) : board = board ?? List.generate(19, (_) => List.filled(19, null));

  GameState copyWith({
    String? gameId,
    List<List<StoneColor?>>? board,
    List<Move>? moves,
    bool? isLoading,
    String? error,
    bool? isAnalyzing,
    double? winrate,
    double? scoreLead,
    List<Map<String, dynamic>>? bestMoves,
    String? aiComment,
  }) =>
      GameState(
        gameId: gameId ?? this.gameId,
        board: board ?? this.board,
        moves: moves ?? this.moves,
        isLoading: isLoading ?? this.isLoading,
        error: error ?? this.error,
        isAnalyzing: isAnalyzing ?? this.isAnalyzing,
        winrate: winrate ?? this.winrate,
        scoreLead: scoreLead ?? this.scoreLead,
        bestMoves: bestMoves ?? this.bestMoves,
        aiComment: aiComment ?? this.aiComment,
      );
}

class GameNotifier extends StateNotifier<GameState> {
  final ApiService _api;
  final WsService _ws;

  GameNotifier(this._api, this._ws) : super(GameState());

  Future<void> createGame() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final game = await _api.createGame();
      state = state.copyWith(gameId: game.id, isLoading: false);
      _ws.connect(game.id, (msg) {
        if (msg['type'] == 'MOVE') {
          final move = Move.fromJson(msg['move']);
          _applyMove(move);
        }
      });
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> humanMove(int x, int y) async {
    final gid = state.gameId;
    if (gid == null) return;
    final nextColor = state.moves.length % 2 == 0 ? 'B' : 'W';
    final move = await _api.makeMove(gid, nextColor, x, y);
    _applyMove(move);
    _ws.sendMove(gid, nextColor, x, y);

    await Future.delayed(const Duration(milliseconds: 500));
    await _aiMove();
  }

  Future<void> _aiMove() async {
    final gid = state.gameId;
    if (gid == null) return;
    try {
      final move = await _api.aiMove(gid);
      _applyMove(move);
    } catch (e) {
      // AI passed or error
    }
  }

  Future<void> analyzePosition() async {
    final gid = state.gameId;
    if (gid == null) return;
    state = state.copyWith(isAnalyzing: true);
    try {
      final result = await _api.analyzePosition(gid);
      final rootInfo = result['rootInfo'] as Map<String, dynamic>?;
      final moveInfos = (result['moveInfos'] as List? ?? [])
          .cast<Map<String, dynamic>>();
      state = state.copyWith(
        isAnalyzing: false,
        winrate: rootInfo?['winrate']?.toDouble(),
        scoreLead: rootInfo?['scoreLead']?.toDouble(),
        bestMoves: moveInfos.take(3).toList(),
      );
    } catch (e) {
      state = state.copyWith(isAnalyzing: false);
    }
  }

  Future<void> requestHint() async {
    final gid = state.gameId;
    if (gid == null) return;
    state = state.copyWith(isAnalyzing: true);
    try {
      final result = await _api.hint(gid);
      state = state.copyWith(
        isAnalyzing: false,
        aiComment: result['comment'] as String?,
        winrate: (result['winrate'] as num?)?.toDouble(),
      );
    } catch (e) {
      state = state.copyWith(isAnalyzing: false);
    }
  }

  void _applyMove(Move move) {
    final newBoard = state.board.map((row) => List<StoneColor?>.from(row)).toList();
    newBoard[move.y][move.x] = move.color;
    state = state.copyWith(
      board: newBoard,
      moves: [...state.moves, move],
    );
  }

  @override
  void dispose() {
    _ws.disconnect();
    super.dispose();
  }
}
