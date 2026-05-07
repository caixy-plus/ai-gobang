import 'package:dio/dio.dart';
import '../config.dart';
import '../models/game.dart';
import '../models/move.dart';

class ApiService {
  final Dio _dio = Dio(BaseOptions(baseUrl: kApiBaseUrl));

  Future<Game> createGame({String black = 'human', String white = 'katago'}) async {
    final resp = await _dio.post('/games', data: {'blackPlayer': black, 'whitePlayer': white});
    return Game.fromJson(resp.data);
  }

  Future<List<Move>> getMoves(String gameId) async {
    final resp = await _dio.get('/games/$gameId/moves');
    return (resp.data as List).map((e) => Move.fromJson(e)).toList();
  }

  Future<Move> makeMove(String gameId, String color, int x, int y) async {
    final resp = await _dio.post('/games/$gameId/moves', data: {'color': color, 'x': x, 'y': y});
    return Move.fromJson(resp.data);
  }

  Future<Move> aiMove(String gameId) async {
    final resp = await _dio.post('/games/$gameId/ai-move');
    if (resp.data is Map && resp.data['move'] == 'pass') {
      throw Exception('AI passed');
    }
    return Move.fromJson(resp.data);
  }

  Future<Map<String, dynamic>> analyzePosition(String gameId) async {
    final resp = await _dio.post('/analyze/position', data: {'gameId': gameId});
    return resp.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> hint(String gameId) async {
    final resp = await _dio.post('/teaching/hint', data: {'gameId': gameId});
    return resp.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> analyzeGame(String gameId) async {
    final resp = await _dio.post('/analyze/game', data: {'gameId': gameId});
    return resp.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> reviewGame(String gameId) async {
    final resp = await _dio.post('/teaching/review', data: {'gameId': gameId});
    return resp.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> chat(String gameId, String message) async {
    final resp = await _dio.post('/teaching/chat', data: {'gameId': gameId, 'message': message});
    return resp.data as Map<String, dynamic>;
  }

  Future<List<dynamic>> listCourses({String? type, String? difficulty}) async {
    final resp = await _dio.get('/courses', queryParameters: {
      if (type != null) 'type': type,
      if (difficulty != null) 'difficulty': difficulty,
    });
    return resp.data as List<dynamic>;
  }

  Future<Map<String, dynamic>> getCourse(String id) async {
    final resp = await _dio.get('/courses/$id');
    return resp.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> submitCourse(String id, List<Map<String, dynamic>> moves) async {
    final resp = await _dio.post('/courses/$id/submit', data: {'moves': moves});
    return resp.data as Map<String, dynamic>;
  }
}
