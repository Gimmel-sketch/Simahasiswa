import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  String? _token;

  Future<String?> get token async {
    if (_token != null) return _token;
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
    return _token;
  }

  Future<void> setToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  Future<void> clearToken() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  Future<Map<String, String>> _headers({bool withAuth = true}) async {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
    if (withAuth) {
      final t = await token;
      if (t != null) headers['Authorization'] = 'Bearer $t';
    }
    return headers;
  }

  Future<dynamic> _request(String method, String path, [Map<String, dynamic>? body]) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}$path');
    final headers = await _headers(withAuth: method != 'POST' || body != null);
    http.Response response;
    if (method == 'POST') {
      response = await http.post(uri, headers: headers, body: body != null ? jsonEncode(body) : null);
    } else {
      response = await http.get(uri, headers: headers);
    }
    return _handleResponse(response);
  }

  Future<dynamic> post(String path, Map<String, dynamic> body) => _request('POST', path, body);
  Future<dynamic> get(String path) => _request('GET', path);
  Future<dynamic> postWithAuth(String path, Map<String, dynamic> body) => _request('POST', path, body);

  dynamic _handleResponse(http.Response response) {
    final data = jsonDecode(response.body);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    }
    final msg = data is Map ? (data['message'] ?? 'Terjadi kesalahan') : 'Terjadi kesalahan';
    throw ApiException(msg, response.statusCode);
  }
}

class ApiException implements Exception {
  final String message;
  final int statusCode;
  ApiException(this.message, this.statusCode);
  @override
  String toString() => message;
}
