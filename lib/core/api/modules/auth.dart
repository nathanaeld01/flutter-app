import 'package:http/http.dart' as http;
import '../api.dart';

class AuthApi {
  final Api api;
  final String baseUrl = "/auth";

  AuthApi(this.api);

  Future<http.Response> login(String username, String password) {
    return api.post(
      '$baseUrl/login',
      body: {'username': username, 'password': password},
    );
  }
}
