// Firebase Realtime DB / REST API using built-in HttpClient + StatusCodes

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import '../models/flashcard_model.dart';
import '../status_codes.dart';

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

class ApiSyncService {
  // Replace with your Firebase Realtime Database URL (keep trailing slash removed)
  static const String baseUrl = 'https://code-tutor-default-rtdb.firebaseio.com';

  String _formatStatusMessage(int code) {
    final StatusResult status = StatusCodes.fromCode(code);
    return '${status.code} ${status.label}: ${status.message}';
  }

  Future<({int statusCode, String body})> _sendJsonRequest({
    required String method,
    required Uri uri,
    Map<String, dynamic>? payload,
  }) async {
    final HttpClient client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 6);

    try {
      final HttpClientRequest request = await client.openUrl(method, uri);
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');

      if (payload != null) {
        request.write(jsonEncode(payload));
      }

      final HttpClientResponse response =
      await request.close().timeout(const Duration(seconds: 6));
      final String body = await response.transform(utf8.decoder).join();

      return (statusCode: response.statusCode, body: body);
    } finally {
      client.close(force: true);
    }
  }

  // CREATE / UPDATE flashcard in Firebase Realtime Database (PUT)
  Future<ApiResponse<Flashcard>> pushFlashcard(Flashcard card) async {
    try {
      final Uri uri = Uri.parse('$baseUrl/flashcards/${card.id}.json');
      final res = await _sendJsonRequest(
        method: 'PUT',
        uri: uri,
        payload: card.toJson(),
      );

      final bool ok = res.statusCode >= 200 && res.statusCode < 300;
      return ApiResponse<Flashcard>(
        statusCode: res.statusCode,
        message: _formatStatusMessage(res.statusCode),
        data: ok ? card.copyWith(isSynced: true) : null,
      );
    } catch (_) {
      return ApiResponse<Flashcard>(
        statusCode: 0,
        message: 'Offline Mode: Saved locally and queued for sync.',
      );
    }
  }

  // READ all flashcards from Firebase Realtime Database (GET)
  Future<ApiResponse<List<Flashcard>>> fetchRemoteFlashcards() async {
    try {
      final Uri uri = Uri.parse('$baseUrl/flashcards.json');
      final res = await _sendJsonRequest(method: 'GET', uri: uri);

      if (res.statusCode >= 200 && res.statusCode < 300) {
        final dynamic decoded = jsonDecode(res.body);
        if (decoded == null) {
          return ApiResponse<List<Flashcard>>(
            statusCode: res.statusCode,
            message: '${res.statusCode} OK: No cloud cards yet.',
            data: <Flashcard>[],
          );
        }

        final List<Flashcard> cards = <Flashcard>[];
        (decoded as Map<String, dynamic>).forEach((String key, dynamic value) {
          final Map<String, dynamic> map =
          value is Map<String, dynamic> ? value : <String, dynamic>{};
          cards.add(
            Flashcard(
              id: (map['id'] ?? key).toString(),
              language: (map['language'] ?? 'General').toString(),
              topic: (map['topic'] ?? '').toString(),
              codeLine: (map['codeLine'] ?? '').toString(),
              explanation: (map['explanation'] ?? '').toString(),
              isMastered: map['isMastered'] == true,
              isSynced: true,
            ),
          );
        });

        return ApiResponse<List<Flashcard>>(
          statusCode: res.statusCode,
          message: _formatStatusMessage(res.statusCode),
          data: cards,
        );
      }

      return ApiResponse<List<Flashcard>>(
        statusCode: res.statusCode,
        message: _formatStatusMessage(res.statusCode),
      );
    } catch (_) {
      return ApiResponse<List<Flashcard>>(
        statusCode: 0,
        message: 'Offline Mode: Showing locally saved flashcards.',
      );
    }
  }

  // DELETE flashcard from Firebase Realtime Database (DELETE)
  Future<ApiResponse<void>> deleteRemoteFlashcard(String id) async {
    try {
      final Uri uri = Uri.parse('$baseUrl/flashcards/$id.json');
      final res = await _sendJsonRequest(method: 'DELETE', uri: uri);
      return ApiResponse<void>(
        statusCode: res.statusCode,
        message: _formatStatusMessage(res.statusCode),
      );
    } catch (_) {
      return ApiResponse<void>(
        statusCode: 0,
        message: 'Offline: Deleted locally (will sync when online).',
      );
    }
  }

  // Demo helper to test/verify 100, 200, 400, and 500 status handling
  ApiResponse<String> simulateHttpStatus(int code) {
    return ApiResponse<String>(
      statusCode: code,
      message: _formatStatusMessage(code),
    );
  }
}