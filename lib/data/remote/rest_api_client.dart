import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/network/api_status_handler.dart';

// Simple REST client wrapper with clear status messages.
class RestApiClient {
  final String baseUrl;
  final http.Client _client;

  RestApiClient({
    required this.baseUrl,
    http.Client? client,
  }) : _client = client ?? http.Client();

  Future<ApiResultInfo> getFlashcards() async {
    return _send(() => _client.get(_uri('/flashcards')));
  }

  Future<ApiResultInfo> createFlashcard(Map<String, dynamic> body) async {
    return _send(
          () => _client.post(
        _uri('/flashcards'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      ),
    );
  }

  Future<ApiResultInfo> updateFlashcard(
      String id,
      Map<String, dynamic> body,
      ) async {
    return _send(
          () => _client.put(
        _uri('/flashcards/$id'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      ),
    );
  }

  Future<ApiResultInfo> deleteFlashcard(String id) async {
    return _send(() => _client.delete(_uri('/flashcards/$id')));
  }

  Uri _uri(String path) {
    final cleanBase =
    baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;
    return Uri.parse('$cleanBase$path');
  }

  Future<ApiResultInfo> _send(Future<http.Response> Function() request) async {
    try {
      final response = await request().timeout(const Duration(seconds: 10));
      final ok = response.statusCode >= 200 && response.statusCode < 300;
      final retry = response.statusCode >= 500 || response.statusCode == 429;
      return ApiResultInfo(
        statusCode: response.statusCode,
        shouldRetry: retry,
        message: ok
            ? 'Request succeeded.'
            : 'Server returned ${response.statusCode}.',
      );
    } on TimeoutException {
      return ApiResultInfo(
        statusCode: 408,
        shouldRetry: true,
        message: 'Request timed out.',
      );
    } catch (e) {
      return ApiResultInfo(
        statusCode: 503,
        shouldRetry: true,
        message: 'Network error: $e',
      );
    }
  }
}