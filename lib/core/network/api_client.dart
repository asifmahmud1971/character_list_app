import 'dart:async';
import 'dart:developer';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import '../app/app_dependency.dart';
import '../app/app_preference.dart';
import '../enum/http_method.dart';
import 'api_urls.dart';

const String applicationJson = "application/json";
const String contentType = "Content-Type";
const String accept = "Accept";

@injectable
class ApiClient {
  final AppPreferences _appPreferences;
  final Dio _dio;
  final InternetConnectionChecker _internetConnectionChecker =
      InternetConnectionChecker();

  ApiClient(this._dio) : _appPreferences = instance.get<AppPreferences>() {
    initInterceptors();
  }

  void initInterceptors() {
    _dio.options.baseUrl = ApiUrls.baseUrl;
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (!await _internetConnectionChecker.hasInternetConnection()) {
            log("No internet connection available.");
            return handler.reject(DioException(
              requestOptions: options,
              type: DioExceptionType.connectionError,
              error: 'No internet connection',
            ));
          }

          final headers = await _buildHeaders();
          options.headers.addAll(headers);

          log('Request headers ======> ${options.headers}');
          handler.next(options);
        },
        onResponse: (response, handler) {
          log('Response received: ${response.statusCode}');
          handler.next(response);
        },
        onError: (err, handler) {
          log('Status Code: ${err.response?.statusCode} Error Data: ${err.response?.data}');
          handler.next(err);
        },
      ),
    );
    _dio.interceptors.add(_RateLimitRetryInterceptor(_dio));
    _dio.interceptors.add(PrettyDioLogger());
  }

  Future<Map<String, dynamic>> _buildHeaders() async {
    final headers = {
      contentType: applicationJson,
      accept: applicationJson,
    };

    final token = _appPreferences.getToken();
    if (token != null) {
      headers["Authorization"] = "Bearer $token";
    }

    return headers;
  }

  Future<dynamic> request({
    required String url,
    required HttpMethod method,
    Map<String, dynamic>? params,
    FormData? formData,
    bool isMultipart = false,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    log('[${method.name.toUpperCase()}${isMultipart ? '-MULTIPART' : ''}] Request url ======> ${_dio.options.baseUrl}$url');
    log('Request params ======> ${isMultipart ? formData?.fields : params}');

    try {
      Response response;
      switch (method) {
        case HttpMethod.post:
          response = isMultipart && formData != null
              ? await _dio.post(url,
                  data: formData,
                  onSendProgress: onSendProgress,
                  onReceiveProgress: onReceiveProgress)
              : await _dio.post(url,
                  data: params,
                  onSendProgress: onSendProgress,
                  onReceiveProgress: onReceiveProgress);
          break;
        case HttpMethod.delete:
          response = await _dio.delete(url, data: params);
          break;
        case HttpMethod.put:
          response = isMultipart && formData != null
              ? await _dio.put(url,
                  data: formData,
                  onSendProgress: onSendProgress,
                  onReceiveProgress: onReceiveProgress)
              : await _dio.put(url,
                  data: params,
                  onSendProgress: onSendProgress,
                  onReceiveProgress: onReceiveProgress);
          break;
        case HttpMethod.get:
          response = await _dio.get(url,
              queryParameters: params,
              onReceiveProgress: onReceiveProgress);
          break;
        case HttpMethod.patch:
          response = await _dio.patch(url, data: params);
          break;
      }

      log('[$url] [${response.statusCode}] Response data: ${response.data}');
      return response.data;
    } on DioException catch (error) {
      log('DioError: $error');
      rethrow;
    } catch (error) {
      log('Error: $error');
      rethrow;
    }
  }
}

class InternetConnectionChecker {
  Future<bool> hasInternetConnection() async {
    final connectivityResult = await Connectivity().checkConnectivity();

    if (connectivityResult.contains(ConnectivityResult.none)) {
      return false;
    }

    return await _checkInternetAccess();
  }

  Future<bool> _checkInternetAccess() async {
    try {
      // Use DNS lookup instead of HTTP to avoid redirect loops (e.g. Google abuse protection).
      // Probes Google's public DNS (8.8.8.8) — always reliable, no HTTP redirects.
      final result = await InternetAddress.lookup('8.8.8.8')
          .timeout(const Duration(seconds: 5));
      return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } on SocketException catch (_) {
      return false;
    } on TimeoutException catch (_) {
      return false;
    } catch (_) {
      return false;
    }
  }
}

/// Intercepts 429 Too Many Requests responses and retries with exponential backoff.
/// Reads `retry_after` from the response body (seconds). Caps wait at 10s for UX.
class _RateLimitRetryInterceptor extends Interceptor {
  _RateLimitRetryInterceptor(this._dio);

  final Dio _dio;
  static const int _maxRetries = 3;

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final retryCount = err.requestOptions.extra['retryCount'] as int? ?? 0;

    if (err.response?.statusCode == 429 && retryCount < _maxRetries) {
      // Read retry_after from response body (default 5s, capped at 10s for UX)
      int waitSeconds = 5;
      try {
        final data = err.response?.data;
        if (data is Map && data['retry_after'] != null) {
          waitSeconds = (data['retry_after'] as num).toInt().clamp(1, 10);
        }
      } catch (_) {}

      // Exponential backoff: 5s, 10s, 10s (capped)
      final delay = Duration(seconds: (waitSeconds * (retryCount + 1)).clamp(1, 10));
      log('429 Rate limited. Retry ${retryCount + 1}/$_maxRetries after ${delay.inSeconds}s...');
      await Future.delayed(delay);

      // Clone request with incremented retry count
      final options = err.requestOptions;
      options.extra['retryCount'] = retryCount + 1;

      try {
        final response = await _dio.request<dynamic>(
          options.path,
          data: options.data,
          queryParameters: options.queryParameters,
          options: Options(
            method: options.method,
            headers: options.headers,
            extra: options.extra,
          ),
        );
        handler.resolve(response);
      } on DioException catch (retryErr) {
        handler.next(retryErr);
      }
      return;
    }

    handler.next(err);
  }
}
