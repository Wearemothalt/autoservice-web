import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/api_exceptions.dart';
import '../core/pb_client.dart';
import '../models/app_user.dart';

class AuthNotifier extends ChangeNotifier {
  static const _kToken = 'pb_access_token';
  static const _kUser = 'pb_user_json';

  final SharedPreferences _prefs;
  final PbClient _client;
  AppUser? _user;
  String? _token;

  AuthNotifier(this._prefs, this._client);

  AppUser? get user => _user;
  String? get accessToken => _token;
  bool get isAuthenticated => _user != null;

  bool isRole(Role role) => _user != null && _user!.role == role;
  bool isAnyRole(List<Role> roles) =>
      _user != null && roles.contains(_user!.role);

  Future<void> restore() async {
    final token = _prefs.getString(_kToken);
    final raw = _prefs.getString(_kUser);
    if (token == null || raw == null) return;
    try {
      _token = token;
      _client.setToken(token);
      final map = jsonDecode(raw) as Map<String, dynamic>;
      _user = AppUser.fromJson(map);
      final res = await _client.dio.post('/collections/users/auth-refresh');
      final data = res.data as Map<String, dynamic>;
      _token = data['token'] as String;
      _client.setToken(_token);
      final rec = data['record'] as Map<String, dynamic>;
      _user = AppUser.fromJson(rec);
      await _prefs.setString(_kToken, _token!);
      await _prefs.setString(_kUser, jsonEncode(rec));
      notifyListeners();
    } catch (_) {
      await logout();
    }
  }

  Future<void> login(String login, String password) async {
    try {
      final identity =
          login.contains('@') ? login.trim() : '${login.trim()}@demo.local';
      final res = await _client.dio.post(
        '/collections/users/auth-with-password',
        data: {'identity': identity, 'password': password},
      );
      final data = res.data as Map<String, dynamic>;
      _token = data['token'] as String;
      _client.setToken(_token);
      final rec = data['record'] as Map<String, dynamic>;
      _user = AppUser.fromJson(rec);
      await _prefs.setString(_kToken, _token!);
      await _prefs.setString(_kUser, jsonEncode(rec));
      notifyListeners();
    } catch (e) {
      if (e is ApiException) rethrow;
      throw const UnauthorizedException('Неверный email или пароль');
    }
  }

  Future<void> register({
    required String login,
    required String password,
    required String displayName,
  }) async {
    try {
      final email =
          login.contains('@') ? login.trim() : '${login.trim()}@demo.local';
      await _client.dio.post('/collections/users/records', data: {
        'email': email,
        'password': password,
        'passwordConfirm': password,
        'name': displayName.trim(),
        'role': 'client',
      });
      await this.login(email, password);
    } catch (e) {
      _client.rethrowApi(e);
    }
  }

  Future<void> logout() async {
    _user = null;
    _token = null;
    _client.setToken(null);
    await _prefs.remove(_kToken);
    await _prefs.remove(_kUser);
    notifyListeners();
  }
}