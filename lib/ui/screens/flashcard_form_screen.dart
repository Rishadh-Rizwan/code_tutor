// Screen 5: Create/Edit flashcard with validation

// lib/ui/screens/flashcard_form_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/flashcard_model.dart';
import '../../viewmodels/flashcard_viewmodel.dart';

class FlashcardFormScreen extends StatefulWidget {
  final Flashcard? existingCard;

  const FlashcardFormScreen({super.key, this.existingCard});

  @override
  State<FlashcardFormScreen> createState() => _FlashcardFormScreenState();
}

class _FlashcardFormScreenState extends State<FlashcardFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _languageController;
  late final TextEditingController _topicController;
  late final TextEditingController _codeController;
  late final TextEditingController _explanationController;

  @override
  void initState() {
    super.initState();
    _languageController = TextEditingController(text: widget.existingCard?.language ?? 'Dart');
    _topicController = TextEditingController(text: widget.existingCard?.topic ?? '');
    _codeController = TextEditingController(text: widget.existingCard?.codeLine ?? '');
    _explanationController = TextEditingController(text: widget.existingCard?.explanation ?? '');
  }

  @override
  void dispose() {
    _languageController.dispose();
    _topicController.dispose();
    _codeController.dispose();
    _explanationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isEditing = widget.existingCard != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Flashcard' : 'New Flashcard')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            TextFormField(
              controller: _languageController,
              decoration: const InputDecoration(labelText: 'Language', border: OutlineInputBorder()),
              validator: (String? v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _topicController,
              decoration: const InputDecoration(labelText: 'Topic', border: OutlineInputBorder()),
              validator: (String? v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _codeController,
              decoration: const InputDecoration(labelText: 'Code Line', border: OutlineInputBorder()),
              validator: (String? v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _explanationController,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Explanation', border: OutlineInputBorder()),
              validator: (String? v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () async {
                if (!_formKey.currentState!.validate()) return;
                await context.read<FlashcardViewModel>().saveFlashcard(
                  existingId: widget.existingCard?.id,
                  language: _languageController.text.trim(),
                  topic: _topicController.text.trim(),
                  codeLine: _codeController.text.trim(),
                  explanation: _explanationController.text.trim(),
                  isMastered: widget.existingCard?.isMastered ?? false,
                );
                if (context.mounted) Navigator.pop(context);
              },
              child: Text(isEditing ? 'Update Flashcard' : 'Save Flashcard'),
            ),
          ],
        ),
      ),
    );
  }
}
