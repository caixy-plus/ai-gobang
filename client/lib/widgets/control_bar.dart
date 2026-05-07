import 'package:flutter/material.dart';

class ControlBar extends StatelessWidget {
  final int moveCount;
  final VoidCallback onPass;
  final VoidCallback onResign;

  const ControlBar({
    super.key,
    required this.moveCount,
    required this.onPass,
    required this.onResign,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Text('手数: $moveCount'),
          ElevatedButton(onPressed: onPass, child: const Text('停一手')),
          ElevatedButton(onPressed: onResign, child: const Text('认输')),
        ],
      ),
    );
  }
}
