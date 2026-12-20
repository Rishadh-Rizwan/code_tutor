import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/flashcard.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/flashcard_viewmodel.dart';
import '../widgets/flip_flashcard.dart';

// Primary deck and flashcard overview screen backed by Provider and FlashcardViewModel.
class DecksScreen extends StatefulWidget {
  final String? userId;
  final VoidCallback onOpenAddCard;
  final void Function(Flashcard card) onOpenEditCard;
  final VoidCallback onOpenStudyMode;
  final VoidCallback onOpenSyncStatus;
  final VoidCallback? onOpenLanguageNotes;

  const DecksScreen({
    super.key,
    this.userId,
    required this.onOpenAddCard,
    required this.onOpenEditCard,
    required this.onOpenStudyMode,
    required this.onOpenSyncStatus,
    this.onOpenLanguageNotes,
  });

  @override
  State<DecksScreen> createState() => _DecksScreenState();
}

class _DecksScreenState extends State<DecksScreen> {
  static const _languages = ['All', 'Dart', 'Kotlin', 'Python', 'Java'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<FlashcardViewModel>().loadFlashcards();
    });
  }

  Future<void> _confirmAndDelete(
      BuildContext context,
      FlashcardViewModel vm,
      Flashcard card,
      ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Flashcard'),
        content: Text('Delete "${card.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await vm.deleteFlashcard(card, userId: widget.userId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<FlashcardViewModel>(
      builder: (context, vm, _) {
        final syncResult = vm.lastSyncResult;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Code_Tutor Decks'),
            actions: [
              if (widget.onOpenLanguageNotes != null)
                IconButton(
                  tooltip: 'Language Notes',
                  icon: const Icon(Icons.menu_book_outlined),
                  onPressed: widget.onOpenLanguageNotes,
                ),
              IconButton(
                tooltip: 'Study Mode',
                icon: const Icon(Icons.style_outlined),
                onPressed: widget.onOpenStudyMode,
              ),
              IconButton(
                tooltip: 'Sync Status',
                icon: vm.isSyncing
                    ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Icon(Icons.sync),
                onPressed: vm.isSyncing
                    ? null
                    : () => vm.syncPending(userId: widget.userId),
              ),
              PopupMenuButton<String>(
                tooltip: 'More',
                onSelected: (value) {
                  if (value == 'diagnostics') {
                    widget.onOpenSyncStatus();
                  } else if (value == 'logout') {
                    context.read<AuthViewModel>().logout();
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'diagnostics',
                    child: Text('Sync diagnostics'),
                  ),
                  PopupMenuItem(
                    value: 'logout',
                    child: Text('Log out'),
                  ),
                ],
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: widget.onOpenAddCard,
            icon: const Icon(Icons.add),
            label: const Text('New Card'),
          ),
          body: Column(
            children: [
              SizedBox(
                height: 52,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  itemCount: _languages.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final lang = _languages[index];
                    return ChoiceChip(
                      label: Text(lang),
                      selected: vm.selectedLanguage == lang,
                      onSelected: (_) => vm.setLanguageFilter(lang),
                    );
                  },
                ),
              ),
              if (syncResult != null)
                MaterialBanner(
                  content: Text(syncResult.message),
                  actions: [
                    TextButton(
                      onPressed: widget.onOpenSyncStatus,
                      child: const Text('Details'),
                    ),
                  ],
                ),
              if (vm.errorMessage != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: Text(
                    vm.errorMessage!,
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ),
              Expanded(
                child: _buildBody(context, vm),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, FlashcardViewModel vm) {
    if (vm.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (vm.cards.isEmpty) {
      return const Center(
        child: Text('No flashcards yet. Tap "New Card" to add one.'),
      );
    }

    return RefreshIndicator(
      onRefresh: () => vm.loadFlashcards(),
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: vm.cards.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final card = vm.cards[index];
          return SizedBox(
            height: 280,
            child: FlipFlashcard(
              key: ValueKey(card.id ?? '${card.title}_${card.updatedAt}'),
              card: card,
              onEdit: () => widget.onOpenEditCard(card),
              onDelete: () => _confirmAndDelete(context, vm, card),
            ),
          );
        },
      ),
    );
  }
}