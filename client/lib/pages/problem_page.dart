import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/stone_color.dart';
import '../providers/course_provider.dart';
import '../widgets/board_painter.dart';

class ProblemPage extends ConsumerStatefulWidget {
  final String courseId;

  const ProblemPage({super.key, required this.courseId});

  @override
  ConsumerState<ProblemPage> createState() => _ProblemPageState();
}

class _ProblemPageState extends ConsumerState<ProblemPage> {
  late List<List<StoneColor?>> _board;
  final List<Map<String, dynamic>> _moves = [];

  @override
  void initState() {
    super.initState();
    _board = List.generate(19, (_) => List.filled(19, null));
    Future.microtask(() {
      ref.read(courseProvider.notifier).selectCourse(widget.courseId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(courseProvider);
    final course = state.selectedCourse;

    return Scaffold(
      appBar: AppBar(title: Text(course?['title'] as String? ?? '题目')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (state.isLoading && course == null)
              const Center(child: CircularProgressIndicator()),
            if (course != null) ...[
              Text(
                course['explanation'] as String? ?? '请落子作答',
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 16),
            ],
            // Interactive board
            AspectRatio(
              aspectRatio: 1,
              child: GestureDetector(
                onTapUp: (details) {
                  if (state.lastSubmissionCorrect != null) return;
                  final size = context.size ?? Size.zero;
                  final cell = size.width / 19;
                  final x = (details.localPosition.dx / cell).floor();
                  final y = (details.localPosition.dy / cell).floor();
                  if (x >= 0 && x < 19 && y >= 0 && y < 19) {
                    if (_board[y][x] == null) {
                      _placeStone(x, y);
                    }
                  }
                },
                child: CustomPaint(
                  painter: BoardPainter(board: _board),
                  size: Size.infinite,
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Move list
            if (_moves.isNotEmpty)
              Wrap(
                spacing: 8,
                children: _moves.asMap().entries.map((e) {
                  final move = e.value;
                  final color = move['color'] as String;
                  final x = (move['x'] as num).toInt();
                  final y = (move['y'] as num).toInt();
                  final label = '${e.key + 1}. $color(${x + 1},${y + 1})';
                  return Chip(
                    label: Text(label, style: const TextStyle(fontSize: 12)),
                    visualDensity: VisualDensity.compact,
                  );
                }).toList(),
              ),
            const SizedBox(height: 12),
            // Actions
            Row(
              children: [
                ElevatedButton(
                  onPressed: _moves.isEmpty || state.isLoading
                      ? null
                      : () => ref.read(courseProvider.notifier).submit(_moves),
                  child: const Text('提交作答'),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: _resetBoard,
                  child: const Text('重置'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Result
            if (state.lastSubmissionCorrect != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: state.lastSubmissionCorrect!
                      ? Colors.green.shade50
                      : Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: state.lastSubmissionCorrect!
                        ? Colors.green
                        : Colors.red,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.lastSubmissionCorrect! ? '回答正确!' : '回答错误',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: state.lastSubmissionCorrect!
                            ? Colors.green.shade800
                            : Colors.red.shade800,
                      ),
                    ),
                    if (state.lastExplanation != null) ...[
                      const SizedBox(height: 4),
                      Text(state.lastExplanation!),
                    ],
                  ],
                ),
              ),
            ],
            if (state.error != null)
              Text(state.error!, style: const TextStyle(color: Colors.red)),
          ],
        ),
      ),
    );
  }

  void _placeStone(int x, int y) {
    final color = _moves.length % 2 == 0 ? StoneColor.black : StoneColor.white;
    setState(() {
      _board[y][x] = color;
      _moves.add({'color': color == StoneColor.black ? 'B' : 'W', 'x': x, 'y': y});
    });
  }

  void _resetBoard() {
    setState(() {
      _board = List.generate(19, (_) => List.filled(19, null));
      _moves.clear();
    });
    ref.read(courseProvider.notifier).loadCourses();
  }
}
