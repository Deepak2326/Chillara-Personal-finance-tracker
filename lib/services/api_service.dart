import 'package:dio/dio.dart';
import '../config/app_config.dart';
import '../models/transaction.dart';
import '../utils/logger.dart';

/// API service for communicating with the FastAPI backend.
/// Phase 1: local-only. This class is ready for when the backend is live.
class ApiService {
  late final Dio _dio;

  ApiService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: '${AppConfig.apiBaseUrl}/api/${AppConfig.apiVersion}',
        connectTimeout: AppConfig.connectionTimeout,
        receiveTimeout: AppConfig.apiTimeout,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        Logger.info('→ ${options.method} ${options.path}', tag: 'API');
        return handler.next(options);
      },
      onResponse: (response, handler) {
        Logger.info('← ${response.statusCode} ${response.requestOptions.path}',
            tag: 'API');
        return handler.next(response);
      },
      onError: (error, handler) {
        Logger.error(
          '✗ ${error.response?.statusCode} ${error.requestOptions.path}',
          tag: 'API',
          error: error.message,
        );
        return handler.next(error);
      },
    ));
  }

  void setAuthToken(String token) =>
      _dio.options.headers['Authorization'] = 'Bearer $token';

  void clearAuthToken() =>
      _dio.options.headers.remove('Authorization');

  // ── Transactions ─────────────────────────────────────────

  Future<List<Transaction>> getTransactions({
    int? year,
    int? month,
    String? type,
  }) async {
    try {
      final response = await _dio.get('/transactions', queryParameters: {
        if (year != null && month != null)
          'start_date': DateTime(year, month, 1).toIso8601String().split('T').first,
        if (year != null && month != null)
          'end_date': DateTime(year, month + 1, 0).toIso8601String().split('T').first,
        if (type != null) 'transaction_type': type,
      });
      final Map<String, dynamic> body = response.data as Map<String, dynamic>;
      final List<dynamic> data = body['items'] as List<dynamic>;
      return data
          .map((j) => Transaction.fromJson(j as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Transaction> createTransaction(Transaction t) async {
    try {
      final response = await _dio.post('/transactions', data: t.toJson());
      return Transaction.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Transaction> updateTransaction(Transaction t) async {
    try {
      final response =
          await _dio.patch('/transactions/${t.id}', data: t.toJson());
      return Transaction.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> deleteTransaction(String id) async {
    try {
      await _dio.delete('/transactions/$id');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ── Auth ─────────────────────────────────────────────────

  Future<Map<String, dynamic>> loginWithFirebaseToken(
      String idToken) async {
    try {
      final response = await _dio.post('/auth/firebase',
          data: {'id_token': idToken});
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ── Error handler ─────────────────────────────────────────

  Exception _handleError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
        return Exception('Connection timed out. Please try again.');
      case DioExceptionType.connectionError:
        return Exception(
            'No internet connection. Please check your network.');
      case DioExceptionType.badResponse:
        final code = e.response?.statusCode;
        final msg =
            e.response?.data?['detail'] ?? 'Something went wrong';
        if (code == 401) {
          return Exception('Session expired. Please login again.');
        }
        return Exception(msg.toString());
      default:
        return Exception('An unexpected error occurred.');
    }
  }
}
