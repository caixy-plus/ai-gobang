import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'pages/home_page.dart';

void main() {
  runApp(const ProviderScope(child: AiGobangApp()));
}

class AiGobangApp extends StatelessWidget {
  const AiGobangApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI 指导棋',
      theme: ThemeData(primarySwatch: Colors.brown),
      home: const HomePage(),
    );
  }
}
