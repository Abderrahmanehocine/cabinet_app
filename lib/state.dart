import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api/api_client.dart';
import 'config.dart';

final navKey = GlobalKey<NavigatorState>();
final api = ApiClient(Config.baseUrl);
final auth = AuthState();

/// État d'authentification global : jeton + profil de l'utilisateur connecté.
class AuthState extends ChangeNotifier {
  AuthState() {
    api.onUnauthorized = _expire;
  }

  static const _tokenKey = 'auth_token';

  Map<String, dynamic>? user;

  bool get isLoggedIn => user != null;
  String get role => (user?['role'] as String?) ?? '';
  bool get isAdmin => role == 'admin';
  bool get isDoctor => role == 'doctor';
  bool get isPatient => role == 'patient';
  String get name => (user?['full_name'] as String?) ?? '';

  Future<void> restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_tokenKey);
      if (saved == null) return;
      api.token = saved;
      user = Map<String, dynamic>.from(await api.get('/me') as Map);
    } catch (_) {
      api.token = null;
      user = null;
    }
  }

  Future<void> login(String email, String password) async {
    final res = await api.post(
      '/login',
      body: {'email': email, 'password': password},
    );
    await _store(res as Map);
  }

  Future<void> register(Map<String, dynamic> body) async {
    final res = await api.post('/register', body: body);
    await _store(res as Map);
  }

  Future<void> logout() async {
    try {
      await api.post('/logout');
    } catch (_) {
      /* on se déconnecte quand même en local */
    }
    await _clear();
  }

  Future<void> _store(Map res) async {
    api.token = res['token'] as String;
    user = Map<String, dynamic>.from(res['user'] as Map);
    try {
      (await SharedPreferences.getInstance()).setString(_tokenKey, api.token!);
    } catch (_) {}
    notifyListeners();
  }

  Future<void> _clear() async {
    api.token = null;
    user = null;
    try {
      (await SharedPreferences.getInstance()).remove(_tokenKey);
    } catch (_) {}
    notifyListeners();
  }

  void _expire() {
    if (user == null) return;
    navKey.currentState?.popUntil((r) => r.isFirst);
    _clear();
  }
}
