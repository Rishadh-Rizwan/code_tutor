// Screen 2: Language/Lesson explorer

// lib/ui/screens/lessons_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/lesson_model.dart';
import '../../viewmodels/lesson_viewmodel.dart';
import 'lesson_detail_screen.dart';

class LessonsScreen extends StatelessWidget {
  const LessonsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final LessonViewModel lessonVm = context.watch<LessonViewModel>();
    final List<Lesson> lessons = lessonVm.filteredLessons;

    return Scaffold(
      appBar: AppBar(title: const Text('Lessons')),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: TextField(
              onChanged: (String v) => context.read<LessonViewModel>().setSearchQuery(v),
              decoration: const InputDecoration(
                hintText: 'Search lessons...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: lessonVm.languages.map((String lang) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(lang),
                    selected: lessonVm.selectedLanguage == lang,
                    onSelected: (_) => context.read<LessonViewModel>().setLanguage(lang),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: lessons.isEmpty
                ? const Center(child: Text('No matching lessons.'))
                : ListView.builder(
              itemCount: lessons.length,
              itemBuilder: (BuildContext context, int i) {
                final Lesson lesson = lessons[i];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: ListTile(
                    title: Text(lesson.title),
                    subtitle: Text('${lesson.language} • ${lesson.summary}'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute<Widget>(
                          builder: (_) => LessonDetailScreen(lesson: lesson),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
