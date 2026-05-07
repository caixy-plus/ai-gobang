import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_service.dart';
import 'game_provider.dart';

final courseProvider = StateNotifierProvider<CourseNotifier, CourseState>((ref) {
  return CourseNotifier(ref.read(apiProvider));
});

class CourseState {
  final bool isLoading;
  final List<Map<String, dynamic>> courses;
  final Map<String, dynamic>? selectedCourse;
  final bool? lastSubmissionCorrect;
  final String? lastExplanation;
  final String? error;

  CourseState({
    this.isLoading = false,
    this.courses = const [],
    this.selectedCourse,
    this.lastSubmissionCorrect,
    this.lastExplanation,
    this.error,
  });

  CourseState copyWith({
    bool? isLoading,
    List<Map<String, dynamic>>? courses,
    Map<String, dynamic>? selectedCourse,
    bool? lastSubmissionCorrect,
    String? lastExplanation,
    String? error,
  }) =>
      CourseState(
        isLoading: isLoading ?? this.isLoading,
        courses: courses ?? this.courses,
        selectedCourse: selectedCourse ?? this.selectedCourse,
        lastSubmissionCorrect: lastSubmissionCorrect ?? this.lastSubmissionCorrect,
        lastExplanation: lastExplanation ?? this.lastExplanation,
        error: error ?? this.error,
      );
}

class CourseNotifier extends StateNotifier<CourseState> {
  final ApiService _api;

  CourseNotifier(this._api) : super(CourseState());

  Future<void> loadCourses({String? type, String? difficulty}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final result = await _api.listCourses(type: type, difficulty: difficulty);
      state = state.copyWith(
        isLoading: false,
        courses: result.cast<Map<String, dynamic>>(),
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> selectCourse(String id) async {
    state = state.copyWith(isLoading: true, error: null, lastSubmissionCorrect: null, lastExplanation: null);
    try {
      final course = await _api.getCourse(id);
      state = state.copyWith(isLoading: false, selectedCourse: course);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> submit(List<Map<String, dynamic>> moves) async {
    final course = state.selectedCourse;
    if (course == null) return;
    final id = course['id'] as String?;
    if (id == null) return;
    state = state.copyWith(isLoading: true, error: null);
    try {
      final result = await _api.submitCourse(id, moves);
      state = state.copyWith(
        isLoading: false,
        lastSubmissionCorrect: result['correct'] as bool?,
        lastExplanation: result['explanation'] as String?,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}
