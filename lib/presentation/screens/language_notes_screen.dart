import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/models/flashcard.dart';
import '../../data/models/language_guide.dart';
import '../../viewmodels/flashcard_viewmodel.dart';

class LanguageNotesScreen extends StatefulWidget {
  final String initialLanguageId;
  final String? userId;

  const LanguageNotesScreen({
    super.key,
    this.initialLanguageId = 'java',
    this.userId,
  });

  @override
  State<LanguageNotesScreen> createState() => _LanguageNotesScreenState();
}

class _LanguageNotesScreenState extends State<LanguageNotesScreen> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    final idx = kLanguageGuides.indexWhere((g) => g.id == widget.initialLanguageId);
    _selectedIndex = idx >= 0 ? idx : 0;
  }

  LanguageGuide get _current => kLanguageGuides[_selectedIndex];

  Future<void> _openOfficialDocs(String url) async {
    final uri = Uri.parse(url);
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open browser. Link: $url')),
      );
    }
  }

  Future<void> _showAddFlashcardSheet() async {
    final guide = _current;
    final frontController = TextEditingController();
    final backController = TextEditingController(
      text: 'Official docs: ${guide.officialUrl}',
    );
    final formKey = GlobalKey<FormState>();
    bool isSaving = false;

    try {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (sheetContext) {
          return StatefulBuilder(
            builder: (modalContext, setModalState) {
              return Padding(
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 16,
                  bottom: MediaQuery.of(modalContext).viewInsets.bottom + 16,
                ),
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        '${guide.emoji} Add ${guide.name} Flashcard',
                        style: Theme.of(modalContext).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: frontController,
                        decoration: const InputDecoration(
                          labelText: 'Question / Concept (Front)',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter a question or concept';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: backController,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          labelText: 'Answer / Notes (Back)',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter an answer';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      FilledButton.icon(
                        onPressed: isSaving
                            ? null
                            : () async {
                          if (!formKey.currentState!.validate()) return;
                          setModalState(() => isSaving = true);
                          try {
                            final vm = context.read<FlashcardViewModel>();
                            final card = Flashcard(
                              language: guide.name,
                              title: frontController.text.trim(),
                              codeSnippet: guide.sampleCode,
                              note: backController.text.trim(),
                              isSynced: 0,
                              updatedAt: DateTime.now().toIso8601String(),
                            );

                            await vm.saveFlashcard(
                              card,
                              userId: widget.userId,
                            );
                            if (vm.errorMessage != null) {
                              throw Exception(vm.errorMessage);
                            }

                            if (sheetContext.mounted) {
                              Navigator.of(sheetContext).pop();
                            }
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Flashcard saved to ${guide.name}'),
                                ),
                              );
                            }
                          } catch (e) {
                            if (modalContext.mounted) {
                              setModalState(() => isSaving = false);
                            }
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Failed to save: $e')),
                              );
                            }
                          }
                        },
                        icon: isSaving
                            ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                            : const Icon(Icons.save),
                        label: Text(isSaving ? 'Saving...' : 'Save Flashcard'),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      );
    } finally {
      frontController.dispose();
      backController.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final guide = _current;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Language Notes'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddFlashcardSheet,
        icon: const Icon(Icons.add),
        label: const Text('Add Flashcard'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(kLanguageGuides.length, (index) {
                final item = kLanguageGuides[index];
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text('${item.emoji} ${item.name}'),
                    selected: index == _selectedIndex,
                    onSelected: (_) => setState(() => _selectedIndex = index),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Image.asset(
                guide.assetPath,
                width: 48,
                height: 48,
                errorBuilder: (_, __, ___) => const Icon(Icons.code, size: 48),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '${guide.emoji} A Brief Introduction to ${guide.name}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(guide.summary),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => _openOfficialDocs(guide.officialUrl),
            icon: const Icon(Icons.open_in_new),
            label: Text(
              'Official Learning: ${guide.officialUrl}',
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 16),
          _BulletCard(title: 'Key Features', items: guide.features),
          _BulletCard(title: 'Where Is ${guide.name} Used?', items: guide.uses),
          _BulletCard(title: 'Advantages', items: guide.advantages),
          const SizedBox(height: 8),
          Text(
            'Simple ${guide.name} Program',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: SelectableText(
              guide.sampleCode,
              style: const TextStyle(fontFamily: 'monospace'),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Output',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 4),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.secondaryContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              guide.outputText,
              style: const TextStyle(fontFamily: 'monospace'),
            ),
          ),
        ],
      ),
    );
  }
}

class _BulletCard extends StatelessWidget {
  final String title;
  final List<String> items;

  const _BulletCard({
    required this.title,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            ...items.map(
                  (item) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• '),
                    Expanded(child: Text(item)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}