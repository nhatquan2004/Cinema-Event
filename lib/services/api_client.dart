// lib/services/api_client.dart
// ✅ FIXED - Remove debugPrint errors

import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiClient {
  late Dio _dio;

  // ✅ Backend URL
  static const String baseUrl = 'https://api.oguricap.food';
  static const String _tokenKey = 'auth_token';

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  ApiClient() {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        // ✅ CRITICAL: Content-Type must be application/json
        contentType: 'application/json',
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'User-Agent': 'MovieTicketApp/1.0',
        },
      ),
    );

    // ✅ Add interceptors
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) => _onRequest(options, handler),
        onResponse: (response, handler) => _onResponse(response, handler),
        onError: (error, handler) => _onError(error, handler),
      ),
    );
  }

  Future<void> _onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      // ✅ Add auth token if available
      final token = await _secureStorage.read(key: _tokenKey);
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
        if (kDebugMode) {
          print('🔑 Token: ${token.substring(0, 20)}...');
        }
      } else {
        if (kDebugMode) {
          print('⚠️ No token found!');
        }
      }

      // ✅ Ensure Content-Type is set
      options.headers['Content-Type'] = 'application/json';

      if (kDebugMode) {
        print('📤 REQUEST: ${options.method} ${options.path}');
        if (options.data != null) {
          print('   Data: ${options.data}');
        }
      }

      handler.next(options);
    } catch (e) {
      if (kDebugMode) {
        print('❌ REQUEST ERROR: $e');
      }
      handler.next(options);
    }
  }

  void _onResponse(
    Response response,
    ResponseInterceptorHandler handler,
  ) {
    if (kDebugMode) {
      print(
          '✅ RESPONSE: ${response.statusCode} ${response.requestOptions.path}');
    }
    handler.next(response);
  }

  Future<void> _onError(
    DioException error,
    ErrorInterceptorHandler handler,
  ) async {
    if (kDebugMode) {
      print('❌ ERROR: ${error.type}');
      print('   Status: ${error.response?.statusCode}');
      print('   Message: ${error.message}');
    }

    if (error.response?.statusCode == 401) {
      if (kDebugMode) {
        print('⚠️ Unauthorized - Token expired');
      }
      await _secureStorage.delete(key: _tokenKey);
    }

    handler.next(error);
  }

  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      return await _dio.get(
        path,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onReceiveProgress: onReceiveProgress,
      );
    } on DioException {
      rethrow;
    }
  }

  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      // ✅ Ensure data is properly formatted
      return await _dio.post(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );
    } on DioException {
      rethrow;
    }
  }

  Future<Response> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      return await _dio.put(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );
    } on DioException {
      rethrow;
    }
  }

  Future<Response> patch(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      return await _dio.patch(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );
    } on DioException {
      rethrow;
    }
  }

  Future<Response> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.delete(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException {
      rethrow;
    }
  }

  String handleError(DioException error) {
    String errorMessage = 'Lỗi không xác định';

    if (error.type == DioExceptionType.connectionTimeout) {
      errorMessage = 'Timeout kết nối - Vui lòng kiểm tra mạng';
    } else if (error.type == DioExceptionType.receiveTimeout) {
      errorMessage = 'Timeout nhận dữ liệu - Server phản hồi chậm';
    } else if (error.type == DioExceptionType.sendTimeout) {
      errorMessage = 'Timeout gửi dữ liệu';
    } else if (error.type == DioExceptionType.badResponse) {
      final statusCode = error.response?.statusCode;
      final responseData = error.response?.data;
      
      switch (statusCode) {
        case 400:
          // Handle both string and object error formats
          if (responseData is Map) {
            if (responseData.containsKey('detail')) {
              final detail = responseData['detail'];
              if (detail is Map && detail.containsKey('details')) {
                errorMessage = detail['details'] ?? 'Yêu cầu không hợp lệ';
              } else if (detail is String) {
                errorMessage = detail;
              } else {
                errorMessage = 'Yêu cầu không hợp lệ';
              }
            } else if (responseData.containsKey('details')) {
              errorMessage = responseData['details'] ?? 'Yêu cầu không hợp lệ';
            } else {
              errorMessage = 'Yêu cầu không hợp lệ';
            }
          } else if (responseData is String) {
            errorMessage = responseData;
          } else {
            errorMessage = 'Yêu cầu không hợp lệ';
          }
          break;
        case 401:
          errorMessage = 'Chưa đăng nhập hoặc token hết hạn';
          break;
        case 403:
          errorMessage = 'Không có quyền truy cập';
          break;
        case 404:
          errorMessage = 'Không tìm thấy dữ liệu';
          break;
        case 409:
          errorMessage = responseData is Map 
              ? (responseData['detail'] ?? 'Dữ liệu đã tồn tại')
              : 'Dữ liệu đã tồn tại';
          break;
        case 422:
          errorMessage = responseData is Map
              ? (responseData['detail'] ?? 'Dữ liệu không hợp lệ')
              : 'Dữ liệu không hợp lệ';
          break;
        case 429:
          errorMessage = 'Quá nhiều yêu cầu - Vui lòng thử lại sau';
          break;
        case 500:
          errorMessage = 'Lỗi server';
          break;
        case 502:
          errorMessage = 'Server không khả dụng';
          break;
        case 503:
          errorMessage = 'Server đang bảo trì';
          break;
        default:
          errorMessage = 'Lỗi $statusCode: ${error.message}';
      }
    } else if (error.type == DioExceptionType.unknown) {
      if (error.error is SocketException) {
        errorMessage = 'Không có kết nối mạng';
      } else {
        errorMessage = error.message ?? 'Lỗi không xác định';
      }
    } else if (error.type == DioExceptionType.cancel) {
      errorMessage = 'Yêu cầu đã bị hủy';
    }

    return errorMessage;
  }

  void setBaseUrl(String url) {
    _dio.options.baseUrl = url;
  }

  Dio get dioInstance => _dio;

  Future<bool> checkConnectivity() async {
    try {
      final response = await _dio.get(
        '/ping',
        options: Options(
          sendTimeout: const Duration(seconds: 5),
          receiveTimeout: const Duration(seconds: 5),
        ),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
