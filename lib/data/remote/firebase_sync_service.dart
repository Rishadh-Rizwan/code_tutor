
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/flashcard.dart';

// Simple Firestore wrapper for flashcards under users/{userId}/flashcards.
class FirebaseSyncService {
  final FirebaseFirestore _firestore;

  FirebaseSyncService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _cardsCol(String userId) {
    return _firestore.collection('users').doc(userId).collection('flashcards');
  }

  Stream<List<Flashcard>> watchFlashcards(String userId) {
    return _cardsCol(userId).snapshots().map(
          (snapshot) => snapshot.docs
          .map((doc) => Flashcard.fromFirestore(doc.id, doc.data()))
          .toList(),
    );
  }

  Future<List<Flashcard>> fetchFlashcards({required String userId}) async {
    final snapshot = await _cardsCol(userId).get();
    return snapshot.docs
        .map((doc) => Flashcard.fromFirestore(doc.id, doc.data()))
        .toList();
  }

  Future<String> upsertFlashcard({
    required String userId,
    required Flashcard card,
  }) async {
    final col = _cardsCol(userId);
    final payload = card.toFirestoreMap(userId);

    if (card.remoteId != null && card.remoteId!.isNotEmpty) {
      await col.doc(card.remoteId).set(payload, SetOptions(merge: true));
      return card.remoteId!;
    }

    final docRef = await col.add(payload);
    return docRef.id;
  }

  Future<void> deleteFlashcard({
    required String userId,
    required String remoteId,
  }) async {
    await _cardsCol(userId).doc(remoteId).delete();
  }
}
