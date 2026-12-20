// Simple data model representing a flashcard in SQLite and Firestore.
class Flashcard {
  final int? id;
  final String? remoteId;
  final String language;
  final String title;
  final String codeSnippet;
  final String note;
  final int isSynced;
  final String updatedAt;

  const Flashcard({
    this.id,
    this.remoteId,
    required this.language,
    required this.title,
    required this.codeSnippet,
    required this.note,
    this.isSynced = 0,
    required this.updatedAt,
  });

  Flashcard copyWith({
    int? id,
    String? remoteId,
    String? language,
    String? title,
    String? codeSnippet,
    String? note,
    int? isSynced,
    String? updatedAt,
  }) {
    return Flashcard(
      id: id ?? this.id,
      remoteId: remoteId ?? this.remoteId,
      language: language ?? this.language,
      title: title ?? this.title,
      codeSnippet: codeSnippet ?? this.codeSnippet,
      note: note ?? this.note,
      isSynced: isSynced ?? this.isSynced,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'remote_id': remoteId,
      'language': language,
      'title': title,
      'code_snippet': codeSnippet,
      'note': note,
      'is_synced': isSynced,
      'updated_at': updatedAt,
    };
  }

  factory Flashcard.fromMap(Map<String, Object?> map) {
    return Flashcard(
      id: map['id'] as int?,
      remoteId: map['remote_id'] as String?,
      language: (map['language'] as String?) ?? 'Dart',
      title: (map['title'] as String?) ?? '',
      codeSnippet: (map['code_snippet'] as String?) ?? '',
      note: (map['note'] as String?) ?? '',
      isSynced: (map['is_synced'] as int?) ?? 0,
      updatedAt: (map['updated_at'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toFirestoreMap(String userId) {
    return {
      'userId': userId,
      'language': language,
      'title': title,
      'codeSnippet': codeSnippet,
      'note': note,
      'updatedAt': updatedAt,
    };
  }

  factory Flashcard.fromFirestore(String docId, Map<String, dynamic> data) {
    return Flashcard(
      remoteId: docId,
      language: (data['language'] as String?) ?? 'Dart',
      title: (data['title'] as String?) ?? '',
      codeSnippet: (data['codeSnippet'] as String?) ?? '',
      note: (data['note'] as String?) ?? '',
      isSynced: 1,
      updatedAt: (data['updatedAt'] as String?) ?? '',
    );
  }
}