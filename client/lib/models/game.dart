class Game {
  final String id;
  final String blackPlayer;
  final String whitePlayer;
  final String status;

  Game({
    required this.id,
    required this.blackPlayer,
    required this.whitePlayer,
    required this.status,
  });

  factory Game.fromJson(Map<String, dynamic> json) => Game(
        id: json['id'] as String,
        blackPlayer: json['blackPlayer'] as String,
        whitePlayer: json['whitePlayer'] as String,
        status: json['status'] as String,
      );
}
