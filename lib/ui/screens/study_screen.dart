// Screen 6: Study mode using CustomFlipCard

// lib/ui/screens/study_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/flashcard_model.dart';
import '../../viewmodels/flashcard_viewmodel.dart';
import '../widgets/custom_flip_card.dart';

class StudyScreen extends StatelessWidget {
  const StudyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final FlashcardViewModel cardsVm = context.watch<FlashcardViewModel>();
    final List<Flashcard> cards = cardsVm.flashcards;

    if (cards.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Study Deck')),
        body: const Center(child: Text('Add flashcards to start studying.')),
      );
    }

    final Flashcard current = cards[cardsVm.currentStudyIndex % cards.length];

    return Scaffold(
      appBar: AppBar(
        title: Text('Study (${(cardsVm.currentStudyIndex % cards.length) + 1}/${cards.length})'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: <Widget>[
            Expanded(
              child: CustomFlipCard(
                card: current,
                isFlipped: cardsVm.isCardFlipped,
                onTap: () => context.read<FlashcardViewModel>().toggleFlip(),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => context.read<FlashcardViewModel>().toggleMastered(current),
                    icon: Icon(current.isMastered ? Icons.check_circle : Icons.check_circle_outline),
                    label: Text(current.isMastered ? 'Mastered' : 'Mark Mastered'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => context.read<FlashcardViewModel>().nextStudyCard(),
                    icon: const Icon(Icons.arrow_forward),
                    label: const Text('Next Card'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
