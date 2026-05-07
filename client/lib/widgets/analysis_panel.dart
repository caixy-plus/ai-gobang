import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/game_provider.dart';

class AnalysisPanel extends ConsumerWidget {
  const AnalysisPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameProvider);
    final notifier = ref.read(gameProvider.notifier);

    final winrate = state.winrate;
    final blackPct = winrate != null ? (winrate * 100).clamp(0.0, 100.0) : 50.0;
    final whitePct = 100.0 - blackPct;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Winrate bar
          if (winrate != null) ...[
            const Text('胜率', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Row(
                children: [
                  Expanded(
                    flex: blackPct.round(),
                    child: Container(
                      height: 12,
                      color: Colors.black87,
                    ),
                  ),
                  Expanded(
                    flex: whitePct.round(),
                    child: Container(
                      height: 12,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '黑 ${blackPct.toStringAsFixed(1)}%  /  白 ${whitePct.toStringAsFixed(1)}%',
              style: const TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 8),
          ],

          // Best moves
          if (state.bestMoves.isNotEmpty) ...[
            const Text('AI 推荐', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              children: state.bestMoves.map((m) {
                final move = m['move'] as String? ?? '-';
                final wr = ((m['winrate'] as num?)?.toDouble() ?? 0.5) * 100;
                return Chip(
                  label: Text('$move (${wr.toStringAsFixed(1)}%)'),
                  backgroundColor: Colors.blue.shade50,
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
          ],

          // AI comment
          if (state.aiComment != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                state.aiComment!,
                style: const TextStyle(fontSize: 14),
              ),
            ),
            const SizedBox(height: 8),
          ],

          // Action buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton.icon(
                onPressed: state.isAnalyzing ? null : notifier.analyzePosition,
                icon: state.isAnalyzing
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.analytics, size: 18),
                label: const Text('分析局面'),
              ),
              ElevatedButton.icon(
                onPressed: state.isAnalyzing ? null : notifier.requestHint,
                icon: const Icon(Icons.lightbulb_outline, size: 18),
                label: const Text('请求提示'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
