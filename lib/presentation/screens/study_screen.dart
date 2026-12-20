import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/flashcard_viewmodel.dart';
import '../widgets/flip_flashcard.dart';

// Focused study view for stepping through filtered flashcards using PageView.
class StudyScreen extends StatefulWidget {
  const StudyScreen({super.key});

  @override
  State<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends State<StudyScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int index, int total) {
    if (index < 0 || index >= total) return;
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<FlashcardViewModel>(
      builder: (context, vm, _) {
        final cards = vm.cards;

        return Scaffold(
          appBar: AppBar(
            title: Text('Study Mode (${vm.selectedLanguage})'),
          ),
          body: cards.isEmpty
              ? const Center(
            child: Text('No cards available for this language filter.'),
          )
              : Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Card ${_currentIndex + 1} of ${cards.length}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      cards[_currentIndex].isSynced == 1
                          ? 'Synced'
                          : 'Pending Sync',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: cards.length,
                  onPageChanged: (index) {
                    setState(() => _currentIndex = index);
                  },
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: FlipFlashcard(card: cards[index]),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _currentIndex > 0
                          ? () => _goToPage(_currentIndex - 1, cards.length)
                          : null,
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('Previous'),
                    ),
                    FilledButton.icon(
                      onPressed: _currentIndex < cards.length - 1
                          ? () => _goToPage(_currentIndex + 1, cards.length)
                          : null,
                      icon: const Icon(Icons.arrow_forward),
                      label: const Text('Next'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}