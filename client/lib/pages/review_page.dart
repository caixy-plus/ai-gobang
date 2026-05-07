import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/review_provider.dart';
import '../widgets/winrate_chart.dart';

class ReviewPage extends ConsumerStatefulWidget {
  final String gameId;

  const ReviewPage({super.key, required this.gameId});

  @override
  ConsumerState<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends ConsumerState<ReviewPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(reviewProvider.notifier).analyze(widget.gameId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(reviewProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('赛后复盘')),
      body: state.isLoading && state.winrateCurve.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (state.error != null)
                    Text(state.error!, style: const TextStyle(color: Colors.red)),

                  // Winrate chart
                  const Text('胜率曲线', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  WinrateChart(data: state.winrateCurve),
                  const SizedBox(height: 16),

                  // Summary
                  if (state.summary != null) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(state.summary!, style: const TextStyle(fontSize: 14)),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Key moves
                  if (state.keyMoves.isNotEmpty) ...[
                    const Text('关键手', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    ...state.keyMoves.map((km) {
                      final moveNumber = (km['moveNumber'] as num).toInt();
                      final type = km['type'] as String? ?? '-';
                      final swing = ((km['swing'] as num?)?.toDouble() ?? 0) * 100;
                      final color = switch (type) {
                        'mistake' => Colors.red,
                        'inaccuracy' => Colors.orange,
                        'good' => Colors.green,
                        'brilliant' => Colors.purple,
                        _ => Colors.grey,
                      };
                      final label = switch (type) {
                        'mistake' => '失误',
                        'inaccuracy' => '缓手',
                        'good' => '好手',
                        'brilliant' => '妙手',
                        _ => type,
                      };
                      return ListTile(
                        dense: true,
                        leading: CircleAvatar(
                          backgroundColor: color,
                          radius: 14,
                          child: Text('$moveNumber', style: const TextStyle(fontSize: 11, color: Colors.white)),
                        ),
                        title: Text('$label（胜率波动 ${swing.toStringAsFixed(1)}%）'),
                      );
                    }),
                    const SizedBox(height: 16),
                  ],

                  // AI Report
                  if (state.report == null)
                    ElevatedButton.icon(
                      onPressed: state.isLoading ? null : ref.read(reviewProvider.notifier).generateReport,
                      icon: state.isLoading
                          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.article_outlined),
                      label: const Text('生成复盘报告'),
                    )
                  else ...[
                    const Text('AI 复盘报告', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(state.report!, style: const TextStyle(fontSize: 14, height: 1.5)),
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}
