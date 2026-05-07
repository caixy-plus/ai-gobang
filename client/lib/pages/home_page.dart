import 'package:flutter/material.dart';
import 'course_page.dart';
import 'game_page.dart';
import 'review_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final gameIdController = TextEditingController();

    return Scaffold(
      appBar: AppBar(title: const Text('AI 指导棋')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const GamePage()),
                );
              },
              child: const Text('开始对弈'),
            ),
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 16),
            const Text('复盘', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              controller: gameIdController,
              decoration: const InputDecoration(
                hintText: '输入对局 ID',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () {
                final id = gameIdController.text.trim();
                if (id.isNotEmpty) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => ReviewPage(gameId: id)),
                  );
                }
              },
              child: const Text('查看复盘'),
            ),
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CoursePage()),
                );
              },
              child: const Text('题库练习'),
            ),
          ],
        ),
      ),
    );
  }
}
