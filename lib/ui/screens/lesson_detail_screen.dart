// Screen 3: Read lesson & save line to flashcard

// lib/ui/screens/lesson_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/language_guides.dart';
import '../../models/lesson_model.dart';
import '../../viewmodels/flashcard_viewmodel.dart';
import 'flashcard_form_screen.dart';

class LessonDetailScreen extends StatelessWidget {
  final Lesson lesson;

  const LessonDetailScreen({super.key, required this.lesson});

  @override
  Widget build(BuildContext context) {
    final LanguageGuide guide = guideForLanguage(lesson.language);

    return Scaffold(
      appBar: AppBar(title: Text(lesson.title)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute<Widget>(builder: (_) => const FlashcardFormScreen()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Card'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: <Widget>[
          Chip(label: Text(lesson.language)),
          const SizedBox(height: 12),
          Text(guide.heading, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(guide.intro, style: const TextStyle(fontSize: 15, height: 1.45)),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => openLearnUrl(context, guide.learnUrl),
            icon: const Icon(Icons.open_in_new),
            label: Text('Learn ${guide.name} (${guide.learnUrl})'),
          ),
          const SizedBox(height: 16),
          const Text('Key Features', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          ...guide.features.asMap().entries.map((entry) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text('${entry.key + 1}. ${entry.value}'),
            );
          }),
          const SizedBox(height: 14),
          Text('Where is ${guide.name} Used?', style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          ...guide.uses.map((u) => Text('- $u')),
          const SizedBox(height: 14),
          Text('Simple ${guide.name} Program', style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF111827),
              borderRadius: BorderRadius.circular(8),
            ),
            child: SelectableText(
              guide.sampleCode,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 13, color: Colors.white),
            ),
          ),
          const SizedBox(height: 6),
          Text('Output: ${guide.sampleOutput}'),
          const SizedBox(height: 14),
          const Text('Advantages', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          ...guide.advantages.map((a) => Text('- $a')),
          const SizedBox(height: 14),
          const Text('Conclusion', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(guide.conclusion),
          const SizedBox(height: 20),
          const Text('Lesson Notes', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(lesson.explanation, style: const TextStyle(fontSize: 15, height: 1.4)),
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