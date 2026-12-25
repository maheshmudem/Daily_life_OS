import 'package:dio/dio.dart';

abstract class NetworkInfo {
  Future<bool> get isConnected;
}

/// Real reachability check against the configured local/remote Daily Life OS
/// backend `/health` endpoint. Returns `false` cleanly when offline or when no
/// server is configured, keeping the app 100% functional offline-first.
class NetworkInfoImpl implements NetworkInfo {
  final String? serverBaseUrl;
  final Dio _probeDio;

  NetworkInfoImpl({this.serverBaseUrl, Dio? dio})
    : _probeDio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(milliseconds: 1500),
              receiveTimeout: const Duration(milliseconds: 1500),
            ),
          );

  @override
  Future<bool> get isConnected async {
    final base = serverBaseUrl?.trim();
    if (base == null || base.isEmpty) return false;
    final normalized = base.endsWith('/')
        ? base.substring(0, base.length - 1)
        : base;
    try {
      final response = await _probeDio.get<Object?>('$normalized/health');
      final status = response.statusCode ?? 0;
      return status >= 200 && status < 300;
    } catch (_) {
      return false;
    }
  }
}
