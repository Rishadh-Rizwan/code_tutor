// Flashcard model + sync flags

// Represents a revision flashcard stored offline in SQLite and synced to the cloud
class Flashcard {
  final String id;
  final String language;
  final String topic;        // Front of card: question or concept title
  final String codeLine;     // Highlighted code line or key rule
  final String explanation;  // Back of card: plain-English notes
  final bool isMastered;     // Study progress flag
  final bool isSynced;       // False when created/edited offline and waiting to sync

  Flashcard({
    required this.id,
    required this.language,
    required this.topic,
    required this.codeLine,
    required this.explanation,
    this.isMastered = false,
    this.isSynced = true,
  });

  // Convert Flashcard to Map for SQLite storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'language': language,
      'topic': topic,
      'codeLine': codeLine,
      'explanation': explanation,
      'isMastered': isMastered ? 1 : 0,
      'isSynced': isSynced ? 1 : 0,
    };
  }

  // Create Flashcard from SQLite row
  factory Flashcard.fromMap(Map<String, dynamic> map) {
    return Flashcard(
      id: map['id'],
      language: map['language'],
      topic: map['topic'],
      codeLine: map['codeLine'],
      explanation: map['explanation'],
      isMastered: map['isMastered'] == 1,
      isSynced: map['isSynced'] == 1,
    );
  }

  // Convert Flashcard to JSON for Firebase Realtime DB / REST API
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'language': language,
      'topic': topic,
      'codeLine': codeLine,
      'explanation': explanation,
      'isMastered': isMastered,
    };
  }

  // Helper to return an updated copy without mutating fields directly
  Flashcard copyWith({
    String? language,
    String? topic,
    String? codeLine,
    String? explanation,
    bool? isMastered,
    bool? isSynced,
  }) {
    return Flashcard(
      id: id,
      language: language ?? this.language,
      topic: topic ?? this.topic,
      codeLine: codeLine ?? this.codeLine,
      explanation: explanation ?? this.explanation,
      isMastered: isMastered ?? this.isMastered,
      isSynced: isSynced ?? this.isSynced,
    );
  }
}
