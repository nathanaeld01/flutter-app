import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import 'modules/auth.dart';
import 'modules/projects.dart';
import 'utils.dart'; // <-- import utils

class Api {
  final String baseUrl;
  final http.Client _client;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Api({String? baseUrl, http.Client? client})
    : baseUrl = normalizeBaseUrl(baseUrl ?? dotenv.env['BASE_URL']),
      _client = client ?? http.Client() {
    if (this.baseUrl.isEmpty) {
      throw ArgumentError('BASE_URL missing — pass baseUrl or set it in .env');
    }
  }

  Future<void> close() async => _client.close();

  // ---------- HTTP methods ---------- //
  Future<http.Response> get(
    String path, {
    bool auth = false,
    Map<String, dynamic>? query,
    Map<String, String>? extraHeaders,
  }) async => _client.get(
    buildUri(baseUrl, path, query),
    headers: await buildHeaders(_storage, auth: auth, extra: extraHeaders),
  );

  Future<http.Response> post(
    String path, {
    bool auth = false,
    Map<String, dynamic>? body,
    Map<String, dynamic>? query,
    Map<String, String>? extraHeaders,
  }) async => _client.post(
    buildUri(baseUrl, path, query),
    headers: await buildHeaders(_storage, auth: auth, extra: extraHeaders),
    body: body == null ? null : jsonEncode(body),
  );

  Future<http.Response> put(
    String path, {
    bool auth = false,
    Map<String, dynamic>? body,
    Map<String, dynamic>? query,
    Map<String, String>? extraHeaders,
  }) async => _client.put(
    buildUri(baseUrl, path, query),
    headers: await buildHeaders(_storage, auth: auth, extra: extraHeaders),
    body: body == null ? null : jsonEncode(body),
  );

  Future<http.Response> delete(
    String path, {
    bool auth = false,
    Map<String, dynamic>? query,
    Map<String, String>? extraHeaders,
  }) async => _client.delete(
    buildUri(baseUrl, path, query),
    headers: await buildHeaders(_storage, auth: auth, extra: extraHeaders),
  );

  // ---------- JSON helpers ---------- //
  Future<Map<String, dynamic>> getJson(
    String path, {
    bool auth = false,
    Map<String, dynamic>? query,
    Map<String, String>? extraHeaders,
  }) async => _decodeJson(
    await get(path, auth: auth, query: query, extraHeaders: extraHeaders),
    'GET',
    path,
  );

  Future<Map<String, dynamic>> postJson(
    String path, {
    bool auth = false,
    Map<String, dynamic>? body,
    Map<String, dynamic>? query,
    Map<String, String>? extraHeaders,
  }) async => _decodeJson(
    await post(path, auth: auth, body: body, query: query, extraHeaders: extraHeaders),
    'POST',
    path,
  );

  Map<String, dynamic> _decodeJson(http.Response res, String method, String path) {
    if (res.statusCode >= 400) {
      throw HttpException('$method $path failed [${res.statusCode}]: ${res.body}');
    }
    if (res.body.isEmpty) return <String, dynamic>{};
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  // ---------- Modules ---------- //
  AuthApi get auth => AuthApi(this);
  ProjectsApi get projects => ProjectsApi(this);
}

class HttpException implements Exception {
  final String message;
  HttpException(this.message);
  @override
  String toString() => 'HttpException: $message';
}
