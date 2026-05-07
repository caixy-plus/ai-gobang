import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/course_provider.dart';
import 'problem_page.dart';

class CoursePage extends ConsumerStatefulWidget {
  const CoursePage({super.key});

  @override
  ConsumerState<CoursePage> createState() => _CoursePageState();
}

class _CoursePageState extends ConsumerState<CoursePage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(courseProvider.notifier).loadCourses());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(courseProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('题库练习')),
      body: state.isLoading && state.courses.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: state.courses.length,
              itemBuilder: (context, index) {
                final c = state.courses[index];
                final title = c['title'] as String? ?? '无标题';
                final type = c['type'] as String? ?? '-';
                final difficulty = c['difficulty'] as String? ?? '-';
                final tags = (c['tags'] as List? ?? []).cast<String>();
                final id = c['id'] as String? ?? '';

                final typeLabel = switch (type) {
                  'life_death' => '死活',
                  'joseki' => '定式',
                  'tesuji' => '手筋',
                  _ => type,
                };
                final diffLabel = switch (difficulty) {
                  'beginner' => '入门',
                  'intermediate' => '中级',
                  'advanced' => '高级',
                  _ => difficulty,
                };

                return ListTile(
                  title: Text(title),
                  subtitle: Wrap(
                    spacing: 6,
                    children: [
                      Chip(label: Text(typeLabel), visualDensity: VisualDensity.compact),
                      Chip(label: Text(diffLabel), visualDensity: VisualDensity.compact),
                      ...tags.map((t) => Chip(label: Text(t), visualDensity: VisualDensity.compact)),
                    ],
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => ProblemPage(courseId: id)),
                    );
                  },
                );
              },
            ),
    );
  }
}
