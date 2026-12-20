// Central helper so API and sync responses map to predictable UI messages.
class ApiResultInfo {
  final int statusCode;
  final String message;
  final bool shouldRetry;

  const ApiResultInfo({
    required this.statusCode,
    required this.message,
    required this.shouldRetry,
  });
}

ApiResultInfo mapApiStatusCode(int statusCode) {
  switch (statusCode) {
    case 100:
      return const ApiResultInfo(
        statusCode: 100,
        message: 'Server continuing request (informational).',
        shouldRetry: true,
      );
    case 200:
      return const ApiResultInfo(
        statusCode: 200,
        message: 'Synced with server successfully.',
        shouldRetry: false,
      );
    case 204:
      return const ApiResultInfo(
        statusCode: 204,
        message: 'Request succeeded with no new content.',
        shouldRetry: false,
      );
    case 400:
      return const ApiResultInfo(
        statusCode: 400,
        message: 'Bad request. Check flashcard fields before retrying.',
        shouldRetry: false,
      );
    case 500:
      return const ApiResultInfo(
        statusCode: 500,
        message: 'Server error. Changes remain saved offline.',
        shouldRetry: true,
      );
    default:
      return ApiResultInfo(
        statusCode: statusCode,
        message: 'Unexpected response ($statusCode). Kept offline copy.',
        shouldRetry: true,
      );
  }
}
