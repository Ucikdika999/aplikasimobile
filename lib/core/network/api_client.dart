import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/app_constants.dart';

/// Backward-compatible Riverpod provider pointing to [NexedApiClient.dio].
final apiClientProvider = Provider<Dio>((ref) => NexedApiClient.dio);

class NexedApiClient {
  NexedApiClient._();

  static final FlutterSecureStorage _storage = const FlutterSecureStorage();

  static final Dio dio = _createDio();

  static Dio _createDio() {
    final instance = Dio(
      BaseOptions(
        baseUrl: AppConstants.apiBaseUrl,
        connectTimeout: const Duration(seconds: 12),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    instance.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          try {
            final token = await _storage.read(key: AppConstants.tokenKey);
            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          } catch (_) {
            // Safe fallback if secure storage is unavailable
          }
          handler.next(options);
        },
      ),
    );

    return instance;
  }

  static Future<void> saveToken(String token) async {
    try {
      await _storage.write(key: AppConstants.tokenKey, value: token);
    } catch (_) {}
  }

  static Future<String?> readToken() async {
    try {
      return await _storage.read(key: AppConstants.tokenKey);
    } catch (_) {
      return null;
    }
  }

  static Future<void> clearSession() async {
    try {
      await _storage.delete(key: AppConstants.tokenKey);
      await _storage.delete(key: AppConstants.userKey);
    } catch (_) {}
  }
}
