import 'package:http/http.dart' as http;
import '../api.dart';

class ProjectsApi {
  final Api api;
  final String baseUrl = "/projects";

  ProjectsApi(this.api);

  Future<http.Response> projects() {
    return api.get('$baseUrl/', auth: true);
  }
}
