// Firebase Realtime DB / REST API + HTTP

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/flashcard_model.dart';

// Result wrapper so ViewModels always get clear status codes and user-friendly messages
class ApiResponse<T> {
  final int statusCode;
  final String message;
  final T? data;

  ApiResponse({
    required this.statusCode,
    required this.message,
    this.data,
  });

  bool get isSuccess => statusCode >= 200 && statusCode < 300;
}

// Handles communication with Firebase Realtime Database (REST API) and HTTP status codes
class ApiSyncService {
  // Replace with your Firebase Realtime Database URL (keep trailing slash removed)
  static const String baseUrl = 'https://code-tutor-default-rtdb.firebaseio.com';

  // Helper to interpret HTTP status codes (100, 200, 400, 500) clearly for UI display
  String _mapStatusMessage(int code) {
    if (code >= 100 && code < 200) {
      return '100 Continue: Request received, syncing with server...';
    } else if (code == 200 || code == 201) {
      return '200 OK: Synced successfully with Realtime Database.';
    } else if (code == 400) {
      return '400 Bad Request: Invalid flashcard data sent to server.';
    } else if (code >= 500) {
      return '500 Server Error: Cloud database is currently unavailable.';
    }
    return 'HTTP $code: Unexpected response from server.';
  }

  // CREATE / UPDATE flashcard in Firebase Realtime Database (PUT)
  Future<ApiResponse<Flashcard>> pushFlashcard(Flashcard card) async {
    try {
      final url = Uri.parse('$baseUrl/flashcards/${card.id}.json');
      final response = await http
          .put(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(card.toJson()),
      )
          .timeout(const Duration(seconds: 6));

      return ApiResponse<Flashcard>(
        statusCode: response.statusCode,
        message: _mapStatusMessage(response.statusCode),
        data: response.statusCode == 200 ? card.copyWith(isSynced: true) : null,
      );
    } catch (e) {
      // Network failure or timeout: card remains safely stored offline in SQLite
      return ApiResponse<Flashcard>(
        statusCode: 0,
        message: 'Offline Mode: Saved locally and queued for sync.',
      );
    }
  }

  // READ all flashcards from Firebase Realtime Database (GET)
  Future<ApiResponse<List<Flashcard>>> fetchRemoteFlashcards() async {
    try {
      final url = Uri.parse('$baseUrl/flashcards.json');
      final response = await http.get(url).timeout(const Duration(seconds: 6));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded == null) {
          return ApiResponse(statusCode: 200, message: '200 OK: No cloud cards yet.', data: []);
        }
        final List<Flashcard> cards = [];
        (decoded as Map<String, dynamic>).forEach((key, value) {
          cards.add(Flashcard(
            id: value['id'] ?? key,
            language: value['language'] ?? 'General',
            topic: value['topic'] ?? '',
            codeLine: value['codeLine'] ?? '',
            explanation: value['explanation'] ?? '',
            isMastered: value['isMastered'] ?? false,
            isSynced: true,
          ));
        });
        return ApiResponse(
          statusCode: 200,
          message: _mapStatusMessage(200),
          data: cards,
        );
      }

      return ApiResponse(
        statusCode: response.statusCode,
        message: _mapStatusMessage(response.statusCode),
      );
    } catch (e) {
      return ApiResponse(
        statusCode: 0,
        message: 'Offline Mode: Showing locally saved flashcards.',
      );
    }
  }

  // DELETE flashcard from Firebase Realtime Database (DELETE)
  Future<ApiResponse<void>> deleteRemoteFlashcard(String id) async {
    try {
      final url = Uri.parse('$baseUrl/flashcards/$id.json');
      final response = await http.delete(url).timeout(const Duration(seconds: 6));
      return ApiResponse(
        statusCode: response.statusCode,
        message: _mapStatusMessage(response.statusCode),
      );
    } catch (e) {
      return ApiResponse(
        statusCode: 0,
        message: 'Offline: Deleted locally (will sync when online).',
      );
    }
  }

  // Demo helper to test/verify 100, 200, 400, and 500 status handling during Viva/Testing
  ApiResponse<String> simulateHttpStatus(int code) {
    return ApiResponse<String>(
      statusCode: code,
      message: _mapStatusMessage(code),
    );
  }
}
