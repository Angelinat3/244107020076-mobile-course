import 'package:dio/dio.dart';

String mapDioError(DioException e) {
  if (e.type == DioExceptionType.connectionTimeout ||
      e.type == DioExceptionType.receiveTimeout) {
    return 'Request timed out. Please check your connection.';
  }
  if (e.type == DioExceptionType.connectionError) {
    return 'You appear to be offline.';
  }
  final status = e.response?.statusCode;
  if (status == 401) {
    return 'Session expired. Please log in again.';
  }
  return 'Network error (${status ?? 'unknown'}). Please try again.';
}