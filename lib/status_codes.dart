
// error status handler

import 'package:material_ui/material_ui.dart';

class StatusResult {
  final int code;
  final String label;
  final String message;
  final bool isSuccess;

  const StatusResult({
    required this.code,
    required this.label,
    required this.message,
    required this.isSuccess,
  });
}

class StatusCodes {
  static StatusResult fromCode(int code) {
    if (code >= 100 && code < 200) {
      return StatusResult(
        code: code,
        label: 'Info',
        message: _infoMessage(code),
        isSuccess: false,
      );
    }
    if (code >= 200 && code < 300) {
      return StatusResult(
        code: code,
        label: 'OK',
        message: _successMessage(code),
        isSuccess: true,
      );
    }
    if (code >= 300 && code < 400) {
      return StatusResult(
        code: code,
        label: 'Redirect',
        message: _redirectMessage(code),
        isSuccess: false,
      );
    }
    if (code >= 400 && code < 500) {
      return StatusResult(
        code: code,
        label: 'Client Error',
        message: _clientErrorMessage(code),
        isSuccess: false,
      );
    }
    if (code >= 500 && code < 600) {
      return StatusResult(
        code: code,
        label: 'Server Error',
        message: _serverErrorMessage(code),
        isSuccess: false,
      );
    }
    return StatusResult(
      code: code,
      label: 'Unknown',
      message: 'Unexpected status code ($code).',
      isSuccess: false,
    );
  }

  static String _infoMessage(int code) {
    switch (code) {
      case 100:
        return 'Continue';
      case 101:
        return 'Switching protocols';
      default:
        return 'Request in progress';
    }
  }

  static String _successMessage(int code) {
    switch (code) {
      case 200:
        return 'Request succeeded';
      case 201:
        return 'Created';
      case 204:
        return 'No content';
      default:
        return 'Completed successfully';
    }
  }

  static String _redirectMessage(int code) {
    switch (code) {
      case 301:
      case 308:
        return 'Moved permanently';
      case 302:
      case 307:
        return 'Temporary redirect';
      case 304:
        return 'Not modified (cached)';
      default:
        return 'Redirected';
    }
  }

  static String _clientErrorMessage(int code) {
    switch (code) {
      case 400:
        return 'Bad request';
      case 401:
        return 'Unauthorized';
      case 403:
        return 'Forbidden';
      case 404:
        return 'Not found';
      case 409:
        return 'Conflict';
      case 422:
        return 'Invalid input';
      case 429:
        return 'Too many requests';
      default:
        return 'Check your request';
    }
  }

  static String _serverErrorMessage(int code) {
    switch (code) {
      case 500:
        return 'Internal server error';
      case 502:
        return 'Bad gateway';
      case 503:
        return 'Service unavailable';
      case 504:
        return 'Gateway timeout';
      default:
        return 'Server problem, try again later';
    }
  }

  static void showSnackBar(BuildContext context, int code) {
    final result = fromCode(code);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${result.code} ${result.label}: ${result.message}')),
    );
  }
}