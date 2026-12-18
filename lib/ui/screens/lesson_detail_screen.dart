// Screen 3: Read lesson & save line to flashcard

// lib/ui/screens/lesson_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/lesson_model.dart';
import '../../viewmodels/flashcard_viewmodel.dart';

class LessonDetailScreen extends StatelessWidget {
  final Lesson lesson;

  const LessonDetailScreen({super.key, required this.lesson});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(lesson.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Chip(label: Text(lesson.language)),
          const SizedBox(height: 12),
          Text(lesson.explanation, style: const TextStyle(fontSize: 16, height: 1.4)),
          const SizedBox(height: 20),
          const Text('Save Key Lines as Flashcards', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ...lesson.keyLines.map((String line) {
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                title: Text(line, style: const TextStyle(fontFamily: 'monospace', fontSize: 13)),
                trailing: IconButton(
                  icon: const Icon(Icons.bookmark_add_outlined),
                  onPressed: () async {
                    await context.read<FlashcardViewModel>().saveFlashcard(
                      language: lesson.language,
                      topic: lesson.title,
                      codeLine: line,
                      explanation: lesson.summary,
                    );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Saved to offline flashcards.')),
                      );
                    }
                  },
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
