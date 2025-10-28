import 'package:dio/dio.dart';

class NetworkExceptions implements Exception {
  final String message;

  NetworkExceptions(this.message);

  static NetworkExceptions fromDioError(DioException dioError) {
    switch (dioError.type) {
      case DioExceptionType.connectionTimeout:
        return NetworkExceptions("Connection timeout with API server");
      case DioExceptionType.sendTimeout:
        return NetworkExceptions("Send timeout in connection with API server");
      case DioExceptionType.receiveTimeout:
        return NetworkExceptions("Receive timeout in connection with API server");
      case DioExceptionType.badResponse:
        return NetworkExceptions(_handleError(dioError.response!.statusCode!));
      case DioExceptionType.cancel:
        return NetworkExceptions("Request to API server was cancelled");
      case DioExceptionType.connectionError:
        return NetworkExceptions("No internet connection");
      case DioExceptionType.unknown:
        return NetworkExceptions("Unexpected error occurred");
      default:
        return NetworkExceptions("Something went wrong");
    }
  }

  static String _handleError(int statusCode) {
    switch (statusCode) {
      case 400:
        return 'Bad request';
      case 404:
        return 'The requested resource was not found';
      case 500:
        return 'Internal server error';
      default:
        return 'Oops something went wrong';
    }
  }

  @override
  String toString() => message;
}
