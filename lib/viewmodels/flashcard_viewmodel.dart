import 'package:flutter/foundation.dart';
import '../core/network/api_status_handler.dart';
import '../data/models/flashcard.dart';
import '../data/repositories/flashcard_repository.dart';

// ViewModel managing flashcard state, filtering, CRUD, and sync feedback via Provider.
class FlashcardViewModel extends ChangeNotifier {
  final FlashcardRepository _repository;

  FlashcardViewModel({FlashcardRepository? repository})
      : _repository = repository ?? FlashcardRepository();

  List<Flashcard> _cards = [];
  String _selectedLanguage = 'All';
  bool _isLoading = false;
  bool _isSyncing = false;
  ApiResultInfo? _lastSyncResult;
  String? _errorMessage;

  List<Flashcard> get cards {
    if (_selectedLanguage == 'All') return List.unmodifiable(_cards);
    return List.unmodifiable(
      _cards.where((c) => c.language == _selectedLanguage),
    );
  }

  String get selectedLanguage => _selectedLanguage;
  bool get isLoading => _isLoading;
  bool get isSyncing => _isSyncing;
  ApiResultInfo? get lastSyncResult => _lastSyncResult;
  String? get errorMessage => _errorMessage;

  Future<void> loadFlashcards() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _cards = await _repository.getLocalFlashcards();
    } catch (e) {
      _errorMessage = 'Failed to load flashcards: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setLanguageFilter(String language) {
    _selectedLanguage = language;
    notifyListeners();
  }

  Future<void> saveFlashcard(Flashcard card, {String? userId}) async {
    _errorMessage = null;
    try {
      await _repository.saveFlashcard(card, userId: userId);
      await loadFlashcards();
    } catch (e) {
      _errorMessage = 'Failed to save flashcard: $e';
      notifyListeners();
    }
  }

  Future<void> deleteFlashcard(Flashcard card, {String? userId}) async {
    _errorMessage = null;
    try {
      await _repository.deleteFlashcard(card, userId: userId);
      await loadFlashcards();
    } catch (e) {
      _errorMessage = 'Failed to delete flashcard: $e';
      notifyListeners();
    }
  }

  Future<void> syncPending({String? userId}) async {
    _isSyncing = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _lastSyncResult = await _repository.syncPendingFlashcards(userId: userId);
      await loadFlashcards();
    } catch (e) {
      _errorMessage = 'Sync failed: $e';
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }
}