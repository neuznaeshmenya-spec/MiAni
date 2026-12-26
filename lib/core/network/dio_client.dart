import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:miani/core/config/app_config.dart';

/// Shared HTTP client factory with retry on transient 429/5xx errors.
class DioClient {
  DioClient({String? proxyBaseUrl})
      : _proxyBaseUrl = AppConfig.normalizeProxyUrl(proxyBaseUrl) {
    dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 12),
        receiveTimeout: const Duration(seconds: 20),
        headers: {
          'Accept': 'application/json',
          // Browsers forbid setting custom User-Agent via CORS XHR.
          if (!kIsWeb) 'User-Agent': 'MiAni/1.0 (personal anime tracker)',
        },
      ),
    );
    dio.interceptors.add(_RetryInterceptor(dio));
  }

  late final Dio dio;
  final String _proxyBaseUrl;

  String get proxyBaseUrl => _proxyBaseUrl;

  /// Wraps a target URL through the optional Cloudflare Worker proxy.
  ///
  /// The Worker expects `?url=<encoded_target_url>` for CORS-restricted APIs.
  String wrapWithProxy(String targetUrl, {bool onlyOnWeb = true}) {
    if (_proxyBaseUrl.isEmpty) return targetUrl;
    if (onlyOnWeb && !kIsWeb) return targetUrl;
    final encoded = Uri.encodeQueryComponent(targetUrl);
    return '$_proxyBaseUrl/proxy?url=$encoded';
  }
}

class _RetryInterceptor extends Interceptor {
  _RetryInterceptor(this._dio);

  final Dio _dio;
  static const int _maxRetries = 2;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final status = err.response?.statusCode;
    final retryable = status == 429 || (status != null && status >= 500);
    final attempt = (err.requestOptions.extra['retry_attempt'] as int?) ?? 0;

    if (!retryable || attempt >= _maxRetries) {
      handler.next(err);
      return;
    }

    final delayMs = status == 429 ? 900 * (attempt + 1) : 400 * (attempt + 1);
    await Future<void>.delayed(Duration(milliseconds: delayMs));

    final opts = err.requestOptions;
    opts.extra['retry_attempt'] = attempt + 1;
    try {
      final response = await _dio.fetch<dynamic>(opts);
      handler.resolve(response);
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }
}
