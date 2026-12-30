import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../network/api_client.dart';

class AuthService {
  AuthService._();

  static String? _token;
  static Map<String, dynamic>? _user;

  static bool get isLoggedIn => _token != null;
  static String? get token => _token;
  static Map<String, dynamic>? get user => _user;
  static String? get userId => _user?['id']?.toString();

  /// App start pe ek baar (main() mein) chalao.
  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('auth_token');
    if (saved == null) return;

    final payload = _decodePayload(saved);
    final exp = payload?['exp'];
    final expired = exp is num &&
        DateTime.fromMillisecondsSinceEpoch(exp.toInt() * 1000)
            .isBefore(DateTime.now());

    if (payload == null || expired) {
      await prefs.remove('auth_token');
      return;
    }

    _token = saved;
    _user = {
      'id': payload['id'],
      'name': payload['name'],
      'email': payload['email'],
    };
    ApiClient.setToken(saved);
  }

  static Future<String?> signup({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final response = await ApiClient.instance.post(
        '/api/auth/signup',
        data: {'name': name, 'email': email, 'password': password},
      );
      await _saveSession(response.data);
      return null;
    } catch (e) {
      return _extractError(e);
    }
  }

  static Future<String?> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await ApiClient.instance.post(
        '/api/auth/login',
        data: {'email': email, 'password': password},
      );
      await _saveSession(response.data);
      return null;
    } catch (e) {
      return _extractError(e);
    }
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    _token = null;
    _user = null;
    ApiClient.clearToken();
  }

  static Future<void> _saveSession(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    _token = data['token'];
    _user = Map<String, dynamic>.from(data['user'] as Map);
    await prefs.setString('auth_token', _token!);
    ApiClient.setToken(_token!);
  }

  static Map<String, dynamic>? _decodePayload(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;
      final json = utf8.decode(base64Url.decode(base64Url.normalize(parts[1])));
      return Map<String, dynamic>.from(jsonDecode(json) as Map);
    } catch (_) {
      return null;
    }
  }

  static String _extractError(dynamic e) {
    try {
      return e.response?.data?['error'] ?? 'Something went wrong';
    } catch (_) {
      return 'Connection failed';
    }
  }
}