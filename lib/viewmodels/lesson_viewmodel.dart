// Lessons list & filter state

import 'package:flutter/material.dart';
import '../models/lesson_model.dart';

// Provides programming lessons and search/language filter state
class LessonViewModel extends ChangeNotifier {
  String _selectedLanguage = 'All';
  String _searchQuery = '';

  String get selectedLanguage => _selectedLanguage;
  String get searchQuery => _searchQuery;

  // Built-in lessons so lessons work reliably offline & during demos
  final List<Lesson> _allLessons = [
    Lesson(
      id: 'dart_1',
      language: 'Dart',
      title: 'Null Safety & Final Variables',
      summary: 'Learn how Dart prevents null reference crashes using ?, !, and final.',
      explanation:
      'Dart enforces sound null safety. Non-nullable variables cannot hold null unless declared with ?. Use final for values assigned once at runtime.',
      keyLines: [
        'String? nullableName; // Can hold null',
        'final String appName = "CodeTutor"; // Assigned once',
        'print(nullableName ?? "Guest"); // Default fallback operator',
      ],
    ),
    Lesson(
      id: 'dart_2',
      language: 'Dart',
      title: 'Async & Future Error Handling',
      summary: 'Handle API calls cleanly using async, await, and try-catch blocks.',
      explanation:
      'Network requests return a Future. Always wrap await calls in try-catch so offline errors or 500 server errors never crash the UI.',
      keyLines: [
        'Future<void> fetchData() async { ... }',
        'try { final res = await http.get(url); } catch (e) { ... }',
      ],
    ),
    Lesson(
      id: 'py_1',
      language: 'Python',
      title: 'List Comprehensions & Dictionaries',
      summary: 'Write concise Python loops and fast key-value lookups.',
      explanation:
      'List comprehensions create transformed lists in one readable line, while dictionaries map unique keys to values in O(1) time.',
      keyLines: [
        'squares = [x * x for x in range(5)]',
        'user = {"name": "Rishii", "role": "Student"}',
        'email = user.get("email", "Not provided")',
      ],
    ),
    Lesson(
      id: 'java_1',
      language: 'Java',
      title: 'OOP Encapsulation & Interfaces',
      summary: 'Protect class fields with private access and clean getters.',
      explanation:
      'Encapsulation hides internal state using private fields and exposes controlled public methods, making code modular and safe.',
      keyLines: [
        'private String cardId; // Hidden internal state',
        'public interface Syncable { void sync(); }',
      ],
    ),
  ];

  List<String> get languages => ['All', 'Dart', 'Python', 'Java'];

  List<Lesson> get filteredLessons {
    return _allLessons.where((lesson) {
      final matchesLang =
          _selectedLanguage == 'All' || lesson.language == _selectedLanguage;
      final matchesQuery = _searchQuery.isEmpty ||
          lesson.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          lesson.summary.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesLang && matchesQuery;
    }).toList();
  }

  void setLanguage(String language) {
    _selectedLanguage = language;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }
}
