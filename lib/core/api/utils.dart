import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Build headers dynamically
Future<Map<String, String>> buildHeaders(
  FlutterSecureStorage storage, {
  bool auth = false,
  Map<String, String>? extra,
}) async {
  final headers = <String, String>{'Content-Type': 'application/json'};

  if (auth) {
    final token = await storage.read(key: 'token');
    if (token == null || token.isEmpty) {
      throw ArgumentError('Auth required but no token found in storage');
    }
    headers['Authorization'] = 'Bearer $token';
  }

  if (extra != null) headers.addAll(extra);
  return headers;
}

/// Build full Uri from baseUrl + path + query
Uri buildUri(String baseUrl, String path, [Map<String, dynamic>? query]) {
  final base = Uri.parse(baseUrl);
  final normalized = normalizePath(base.path, path);
  return base.replace(
    path: normalized,
    queryParameters: query?.map((k, v) => MapEntry(k, '$v')),
  );
}

/// Normalize path concatenation
String normalizePath(String a, String b) {
  a = a.replaceAll(RegExp(r'\/+$'), '');
  b = b.replaceAll(RegExp(r'^\/+'), '');
  return [a, b].where((s) => s.isNotEmpty).join('/');
}

// Normalize BASE_URL
String normalizeBaseUrl(baseUrl) {
	return (baseUrl ?? '').trimRight().replaceFirst(RegExp(r'\/+$'), '');
}