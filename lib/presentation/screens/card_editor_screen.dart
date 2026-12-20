import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/flashcard.dart';
import '../../viewmodels/flashcard_viewmodel.dart';

// Screen for creating or editing a programming flashcard through FlashcardViewModel.
class CardEditorScreen extends StatefulWidget {
  final Flashcard? initialCard;
  final String? userId;

  const CardEditorScreen({
    super.key,
    this.initialCard,
    this.userId,
  });

  @override
  State<CardEditorScreen> createState() => _CardEditorScreenState();
}

class _CardEditorScreenState extends State<CardEditorScreen> {
  static const _languages = ['Dart', 'Kotlin', 'Python', 'Java'];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _codeController;
  late final TextEditingController _noteController;
  late String _selectedLanguage;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final card = widget.initialCard;
    _selectedLanguage =
    _languages.contains(card?.language) ? card!.language : 'Dart';
    _titleController = TextEditingController(text: card?.title ?? '');
    _codeController = TextEditingController(text: card?.codeSnippet ?? '');
    _noteController = TextEditingController(text: card?.note ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _codeController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;

    setState(() => _isSaving = true);

    final existing = widget.initialCard;
    final card = Flashcard(
      id: existing?.id,
      remoteId: existing?.remoteId,
      language: _selectedLanguage,
      title: _titleController.text.trim(),
      codeSnippet: _codeController.text.trim(),
      note: _noteController.text.trim(),
      isSynced: 0,
      updatedAt: DateTime.now().toIso8601String(),
    );

    await context
        .read<FlashcardViewModel>()
        .saveFlashcard(card, userId: widget.userId);

    if (!mounted) return;
    setState(() => _isSaving = false);
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialCard != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Flashcard' : 'New Flashcard'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<String>(
              initialValue: _selectedLanguage,
              decoration: const InputDecoration(
                labelText: 'Language',
                border: OutlineInputBorder(),
              ),
              items: _languages
                  .map((lang) => DropdownMenuItem(value: lang, child: Text(lang)))
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedLanguage = value);
                }
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Concept / Title',
                border: OutlineInputBorder(),
              ),
              validator: (value) =>
              (value == null || value.trim().isEmpty) ? 'Enter a title' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _codeController,
              maxLines: 6,
              decoration: const InputDecoration(
                labelText: 'Code Snippet',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Enter a code snippet'
                  : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _noteController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Explanation / Study Note',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
              validator: (value) =>
              (value == null || value.trim().isEmpty) ? 'Enter a note' : null,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _isSaving ? null : _submit,
              icon: _isSaving
                  ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
                  : const Icon(Icons.save_outlined),
              label: Text(isEditing ? 'Update Card' : 'Save Card'),
            ),
          ],
        ),
      ),
    );
  }
}
