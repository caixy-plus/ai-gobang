import 'stone_color.dart';

class Move {
  final String id;
  final int moveNumber;
  final StoneColor color;
  final int x;
  final int y;

  Move({
    required this.id,
    required this.moveNumber,
    required this.color,
    required this.x,
    required this.y,
  });

  factory Move.fromJson(Map<String, dynamic> json) => Move(
        id: json['id'] as String,
        moveNumber: json['moveNumber'] as int,
        color: StoneColorExt.fromApi(json['color'] as String),
        x: json['x'] as int,
        y: json['y'] as int,
      );
}
