
import '../../core/network/api_status_handler.dart';
import '../local/flashcard_db.dart';
import '../models/flashcard.dart';
import '../remote/firebase_sync_service.dart';

// Coordinates local SQLite storage and Firestore sync.
class FlashcardRepository {
  final FlashcardDb _db;
  final FirebaseSyncService? _firebaseSync;

  FlashcardRepository({
    FlashcardDb? db,
    FirebaseSyncService? firebaseSync,
  })  : _db = db ?? FlashcardDb.instance,
        _firebaseSync = firebaseSync;

  Future<List<Flashcard>> getLocalFlashcards() {
    return _db.getAllFlashcards();
  }

  Future<void> saveFlashcard(Flashcard card, {String? userId}) async {
    // Save locally first so offline edits always succeed.
    final localCard = card.copyWith(
      isSynced: 0,
      updatedAt: DateTime.now().toIso8601String(),
    );

    final savedId = await _db.upsertFlashcard(localCard);
    final id = localCard.id ?? savedId;

    // Try pushing to Firestore if a userId and sync service are available.
    if (_firebaseSync != null && userId != null && userId.isNotEmpty) {
      try {
        final remoteId = await _firebaseSync!.upsertFlashcard(
          userId: userId,
          card: localCard.copyWith(id: id),
        );

        await _db.markAsSynced(id, remoteId: remoteId);
      } catch (_) {
        // Leave isSynced = 0 so syncPending retries later.
      }
    }
  }

  Future<void> deleteFlashcard(Flashcard card, {String? userId}) async {
    if (card.id != null) {
      await _db.deleteFlashcardById(card.id!);
    }

    final remoteId = card.remoteId;
    if (remoteId == null || remoteId.isEmpty) return;

    if (_firebaseSync == null || userId == null || userId.isEmpty) {
      await _db.addPendingDelete(remoteId);
      return;
    }

    try {
      await _firebaseSync!.deleteFlashcard(
        userId: userId,
        remoteId: remoteId,
      );
    } catch (_) {
      // Queue remote delete for the next sync run.
      await _db.addPendingDelete(remoteId);
    }
  }

  Future<ApiResultInfo> syncPendingFlashcards({String? userId}) async {
    if (_firebaseSync == null) {
      return ApiResultInfo(
        statusCode: 503,
        shouldRetry: false,
        message: 'Cloud sync service is not configured.',
      );
    }

    if (userId == null || userId.isEmpty) {
      return ApiResultInfo(
        statusCode: 400,
        shouldRetry: false,
        message: 'Missing user ID for cloud sync.',
      );
    }

    int deletedCount = 0;
    int uploadedCount = 0;

    try {
      // 1. Flush queued deletes first.
      final pendingDeletes = await _db.getPendingDeletes();

      for (final row in pendingDeletes) {
        final queueId = row['id'] as int;
        final remoteId = row['remote_id'] as String;

        await _firebaseSync!.deleteFlashcard(
          userId: userId,
          remoteId: remoteId,
        );

        await _db.removePendingDelete(queueId);
        deletedCount++;
      }

      // 2. Push local cards that are not synced yet.
      final unsynced = await _db.getUnsyncedFlashcards();

      for (final card in unsynced) {
        final remoteId = await _firebaseSync!.upsertFlashcard(
          userId: userId,
          card: card,
        );

        if (card.id != null) {
          await _db.markAsSynced(card.id!, remoteId: remoteId);
        }

        uploadedCount++;
      }

      // 3. Pull remote cards and update local only if remote is newer.
      final remoteCards = await _firebaseSync!.fetchFlashcards(
        userId: userId,
      );

      final localCards = await _db.getAllFlashcards();

      final localByRemoteId = <String, Flashcard>{
        for (final c in localCards)
          if (c.remoteId != null && c.remoteId!.isNotEmpty) c.remoteId!: c,
      };

      for (final remote in remoteCards) {
        final rId = remote.remoteId;
        if (rId == null || rId.isEmpty) continue;

        final existing = localByRemoteId[rId];

        if (existing == null) {
          await _db.upsertFlashcard(remote.copyWith(isSynced: 1));
        } else if (existing.isSynced == 1 &&
            _isRemoteNewer(existing.updatedAt, remote.updatedAt)) {
          await _db.upsertFlashcard(
            remote.copyWith(id: existing.id, isSynced: 1),
          );
        }
      }

      return ApiResultInfo(
        statusCode: 200,
        shouldRetry: false,
        message: 'Synced $uploadedCount card(s), removed $deletedCount.',
      );
    } catch (e) {
      return ApiResultInfo(
        statusCode: 500,
        shouldRetry: true,
        message: 'Sync error: $e',
      );
    }
  }

  bool _isRemoteNewer(String localUpdatedAt, String remoteUpdatedAt) {
    final localTime = DateTime.tryParse(localUpdatedAt);
    final remoteTime = DateTime.tryParse(remoteUpdatedAt);

    if (localTime == null || remoteTime == null) return false;

    return remoteTime.isAfter(localTime);
  }
}
