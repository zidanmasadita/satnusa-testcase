class AppException implements Exception {
  final String message;
  final bool isNetworkError;

  const AppException({required this.message, this.isNetworkError = false});
}
