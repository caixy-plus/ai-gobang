import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/game_provider.dart';
import '../widgets/analysis_panel.dart';
import '../widgets/board_painter.dart';
import '../widgets/chat_panel.dart';
import '../widgets/control_bar.dart';

class GamePage extends ConsumerWidget {
  const GamePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameProvider);
    final notifier = ref.read(gameProvider.notifier);

    if (gameState.gameId == null && !gameState.isLoading) {
      WidgetsBinding.instance.addPostFrameCallback((_) => notifier.createGame());
    }

    return Scaffold(
      appBar: AppBar(title: const Text('AI 指导棋')),
      body: Column(
        children: [
          if (gameState.isLoading) const LinearProgressIndicator(),
          if (gameState.error != null)
            Text(gameState.error!, style: const TextStyle(color: Colors.red)),
          Expanded(
            child: AspectRatio(
              aspectRatio: 1,
              child: GestureDetector(
                onTapUp: (details) {
                  if (gameState.gameId == null) return;
                  final size = context.size ?? Size.zero;
                  final cell = size.width / 19;
                  final x = (details.localPosition.dx / cell).floor();
                  final y = (details.localPosition.dy / cell).floor();
                  if (x >= 0 && x < 19 && y >= 0 && y < 19) {
                    if (gameState.board[y][x] == null) {
                      notifier.humanMove(x, y);
                    }
                  }
                },
                child: CustomPaint(
                  painter: BoardPainter(board: gameState.board),
                  size: Size.infinite,
                ),
              ),
            ),
          ),
          ControlBar(
            moveCount: gameState.moves.length,
            onPass: () {},
            onResign: () {},
          ),
          const AnalysisPanel(),
        ],
      ),
      floatingActionButton: gameState.gameId != null
          ? FloatingActionButton(
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => ChatPanel(gameId: gameState.gameId!),
                );
              },
              child: const Icon(Icons.chat_bubble_outline),
            )
          : null,
    );
  }
}
