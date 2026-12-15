// Programming lesson structure

// Represents a programming lesson learners can read and clip lines from
class Lesson {
  final String id;
  final String language; // e.g., Dart, Python, Java
  final String title;
  final String summary;
  final String explanation;
  final List<String> keyLines; // Important code/concept lines users can save as flashcards

  Lesson({
    required this.id,
    required this.language,
    required this.title,
    required this.summary,
    required this.explanation,
    required this.keyLines,
  });

  factory Lesson.fromJson(Map<String, dynamic> json) {
    return Lesson(
      id: json['id'] ?? '',
      language: json['language'] ?? 'General',
      title: json['title'] ?? '',
      summary: json['summary'] ?? '',
      explanation: json['explanation'] ?? '',
      keyLines: List<String>.from(json['keyLines'] ?? []),
    );
  }
}