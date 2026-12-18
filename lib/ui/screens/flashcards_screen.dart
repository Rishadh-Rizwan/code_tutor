// Screen 4: Flashcard list (Read/Update/Delete)

// lib/ui/screens/flashcards_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/flashcard_model.dart';
import '../../viewmodels/flashcard_viewmodel.dart';
import 'flashcard_form_screen.dart';

class FlashcardsScreen extends StatelessWidget {
  const FlashcardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final FlashcardViewModel cardsVm = context.watch<FlashcardViewModel>();
    final List<Flashcard> cards = cardsVm.flashcards;

    return Scaffold(
      appBar: AppBar(title: const Text('Offline Flashcards')),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute<Widget>(builder: (_) => const FlashcardFormScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: (String v) => context.read<FlashcardViewModel>().setSearchQuery(v),
              decoration: const InputDecoration(
                hintText: 'Search flashcards...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: cards.isEmpty
                ? const Center(child: Text('No flashcards yet. Tap + to add one.'))
                : ListView.builder(
              itemCount: cards.length,
              itemBuilder: (BuildContext context, int i) {
                final Flashcard card = cards[i];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: ListTile(
                    title: Text(card.topic),
                    subtitle: Text(
                      '${card.language} • ${card.isSynced ? "Synced" : "Offline Pending"}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        IconButton(
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute<Widget>(
                                builder: (_) => FlashcardFormScreen(existingCard: card),
                              ),
                            );
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () =>
                              context.read<FlashcardViewModel>().deleteFlashcard(card.id),
                        ),
                      ],
                    ),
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
