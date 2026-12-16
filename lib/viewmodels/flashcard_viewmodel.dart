// Flashcards CRUD, study mode & offline/online sync

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import '../models/flashcard_model.dart';
import '../services/api_sync_service.dart';
import '../services/local_db_service.dart';

// Core ViewModel managing Flashcard CRUD, Study Flip State, Offline SQLite, and Online Sync
class FlashcardViewModel extends ChangeNotifier {
  final LocalDbService _localDb = LocalDbService();
  final ApiSyncService _apiSync = ApiSyncService();

  List<Flashcard> _flashcards = [];
  bool _isOnline = true;
  bool _isLoading = false;
  String _statusBanner = 'Ready';
  int _lastHttpStatus = 200;

  // Study screen state (managed here instead of setState)
  int _currentStudyIndex = 0;
  bool _isCardFlipped = false;
  String _searchQuery = '';

  List<Flashcard> get flashcards {
    if (_searchQuery.isEmpty) return _flashcards;
    return _flashcards
        .where((c) =>
    c.topic.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        c.codeLine.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        c.language.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
  }

  bool get isOnline => _isOnline;
  bool get isLoading => _isLoading;
  String get statusBanner => _statusBanner;
  int get lastHttpStatus => _lastHttpStatus;
  int get currentStudyIndex => _currentStudyIndex;
  bool get isCardFlipped => _isCardFlipped;

  int get totalCount => _flashcards.length;
  int get masteredCount => _flashcards.where((c) => c.isMastered).length;
  int get unsyncedCount => _flashcards.where((c) => !c.isSynced).length;

  FlashcardViewModel() {
    init();
  }

  // Load offline SQLite flashcards immediately, then check connectivity
  Future<void> init() async {
    await checkConnectivity();
    await loadLocalFlashcards();
  }

  Future<void> checkConnectivity() async {
    final results = await Connectivity().checkConnectivity();
    _isOnline = !results.contains(ConnectivityResult.none);
    notifyListeners();
  }

  // READ from local SQLite database (works 100% offline)
  Future<void> loadLocalFlashcards() async {
    _isLoading = true;
    notifyListeners();

    _flashcards = await _localDb.getFlashcards();
    if (_flashcards.isEmpty) {
      // Seed 2 starter flashcards on first launch so Study Mode is ready immediately
      final starter = Flashcard(
        id: 'card_welcome_1',
        language: 'Dart',
        topic: 'Provider State Management',
        codeLine: 'context.watch<FlashcardViewModel>().flashcards',
        explanation: 'Rebuilds UI automatically when notifyListeners() is called—no setState needed.',
        isSynced: false,
      );
      await _localDb.saveFlashcard(starter);
      _flashcards = [starter];
    }

    _isLoading = false;
    notifyListeners();
  }

  // CREATE or UPDATE flashcard (saves offline first, then syncs online if available)
  Future<void> saveFlashcard({
    String? existingId,
    required String language,
    required String topic,
    required String codeLine,
    required String explanation,
    bool isMastered = false,
  }) async {
    await checkConnectivity();
    final id = existingId ?? 'card_${DateTime.now().millisecondsSinceEpoch}';

    // Save locally first with isSynced = false
    Flashcard card = Flashcard(
      id: id,
      language: language,
      topic: topic,
      codeLine: codeLine,
      explanation: explanation,
      isMastered: isMastered,
      isSynced: false,
    );
    await _localDb.saveFlashcard(card);

    // Attempt online sync if connected
    if (_isOnline) {
      _lastHttpStatus = 100;
      _statusBanner = '100 Continue: Uploading flashcard...';
      notifyListeners();

      final response = await _apiSync.pushFlashcard(card);
      _lastHttpStatus = response.statusCode;
      _statusBanner = response.message;

      if (response.isSuccess && response.data != null) {
        card = response.data!;
        await _localDb.saveFlashcard(card);
      }
    } else {
      _lastHttpStatus = 0;
      _statusBanner = 'Offline Mode: Saved to local SQLite database.';
    }

    await loadLocalFlashcards();
  }

  // DELETE flashcard locally and remotely
  Future<void> deleteFlashcard(String id) async {
    await _localDb.deleteFlashcard(id);
    if (_currentStudyIndex >= _flashcards.length - 1 && _currentStudyIndex > 0) {
      _currentStudyIndex--;
    }

    await checkConnectivity();
    if (_isOnline) {
      final response = await _apiSync.deleteRemoteFlashcard(id);
      _lastHttpStatus = response.statusCode;
      _statusBanner = response.message;
    } else {
      _statusBanner = 'Offline: Removed locally.';
    }

    await loadLocalFlashcards();
  }

  // SYNC all pending offline flashcards with Realtime Database
  Future<void> syncAllNow() async {
    await checkConnectivity();
    if (!_isOnline) {
      _lastHttpStatus = 0;
      _statusBanner = 'Offline: Cannot sync without internet connection.';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _lastHttpStatus = 100;
    _statusBanner = '100 Continue: Synchronizing offline flashcards...';
    notifyListeners();

    for (final card in _flashcards.where((c) => !c.isSynced)) {
      final res = await _apiSync.pushFlashcard(card);
      _lastHttpStatus = res.statusCode;
      _statusBanner = res.message;
      if (res.isSuccess) {
        await _localDb.saveFlashcard(card.copyWith(isSynced: true));
      }
    }

    await loadLocalFlashcards();
  }

  // Trigger HTTP status simulation (100, 200, 400, 500) for testing & report screenshots
  void testHttpStatusCode(int code) {
    final res = _apiSync.simulateHttpStatus(code);
    _lastHttpStatus = res.statusCode;
    _statusBanner = res.message;
    notifyListeners();
  }

  // Search filter for Flashcards list
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  // Study mode controls (replaces setState in StudyScreen)
  void toggleFlip() {
    _isCardFlipped = !_isCardFlipped;
    notifyListeners();
  }

  void nextStudyCard() {
    if (_flashcards.isEmpty) return;
    _isCardFlipped = false;
    _currentStudyIndex = (_currentStudyIndex + 1) % _flashcards.length;
    notifyListeners();
  }

  Future<void> toggleMastered(Flashcard card) async {
    await saveFlashcard(
      existingId: card.id,
      language: card.language,
      topic: card.topic,
      codeLine: card.codeLine,
      explanation: card.explanation,
      isMastered: !card.isMastered,
    );
  }
}
