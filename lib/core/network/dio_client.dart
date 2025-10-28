import 'package:dio/dio.dart';
// Importa el paquete de reintentos
import 'package:dio_smart_retry/dio_smart_retry.dart';
import 'network_exceptions.dart';

class DioClient {
  late final Dio _dio;

  DioClient() {
    _dio = Dio(
      BaseOptions(
        baseUrl: 'https://jsonplaceholder.typicode.com',
        connectTimeout: const Duration(seconds: 5),
        receiveTimeout: const Duration(seconds: 5), // Aumentamos un poco
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _dio.interceptors.add(_createLoggingInterceptor());

    // --- AÑADE EL INTERCEPTOR DE REINTENTOS ---
    _dio.interceptors.add(RetryInterceptor(
      dio: _dio,
      logPrint: print, // Usa la función print para logs de reintentos
      retries: 3, // Número máximo de reintentos
      retryDelays: const [ // Tiempos de espera entre reintentos
        Duration(seconds: 1),
        Duration(seconds: 3),
        Duration(seconds: 5),
      ],
      // Reintentar en errores de conexión y timeouts
      retryableExtraStatuses: {
         // Puedes añadir códigos HTTP específicos si quieres, ej: status500InternalServerError
      },
      retryEvaluator: (error, attempt) async {
         // Solo reintentar en errores de conexión/timeout
         return error.isRetryable;
      }
    ));
    // --- FIN INTERCEPTOR REINTENTOS ---
  }

  InterceptorsWrapper _createLoggingInterceptor() {
    return InterceptorsWrapper(
      onRequest: (options, handler) {
        // logPrint('REQUEST[${options.method}] => PATH: ${options.path}');
        return handler.next(options);
      },
      onResponse: (response, handler) {
        // logPrint('RESPONSE[${response.statusCode}] => PATH: ${response.requestOptions.path}');
        return handler.next(response);
      },
      onError: (DioException e, handler) {
        // logPrint('ERROR[${e.response?.statusCode}] => PATH: ${e.requestOptions.path}');
        return handler.next(e);
      },
    );
  }

  Future<Response> get(String path, {Map<String, dynamic>? queryParams}) async {
    try {
      return await _dio.get(path, queryParameters: queryParams);
    } on DioException catch (e) {
      throw NetworkExceptions.fromDioError(e);
    }
  }

  Future<Response> post(String path, {required Map<String, dynamic> data}) async {
    try {
      return await _dio.post(path, data: data);
    } on DioException catch (e) {
      throw NetworkExceptions.fromDioError(e);
    }
  }

  Future<Response> put(String path, {required Map<String, dynamic> data}) async {
    try {
      return await _dio.put(path, data: data);
    } on DioException catch (e) {
      throw NetworkExceptions.fromDioError(e);
    }
  }

  Future<Response> delete(String path) async {
    try {
      return await _dio.delete(path);
    } on DioException catch (e) {
      throw NetworkExceptions.fromDioError(e);
    }
  }
}

extension DioExceptionX on DioException {
  bool get isRetryable {
    return type == DioExceptionType.connectionTimeout ||
        type == DioExceptionType.sendTimeout ||
        type == DioExceptionType.receiveTimeout ||
        type == DioExceptionType.connectionError;
  }
}
