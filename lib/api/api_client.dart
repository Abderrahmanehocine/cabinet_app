import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../l10n.dart';

class ApiException implements Exception {
  ApiException(this.message, {this.status, this.errors = const {}});

  final String message;
  final int? status;
  final Map<String, List<String>> errors;

  @override
  String toString() => message;
}

/// Client HTTP minimal pour l'API Laravel (jeton Bearer, erreurs en français).
class ApiClient {
  ApiClient(this.baseUrl, {http.Client? client})
    : _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;
  String? token;

  /// Appelé quand le serveur répond 401 (jeton expiré ou invalide).
  void Function()? onUnauthorized;

  Uri _uri(String path, [Map<String, String>? query]) {
    final uri = Uri.parse('$baseUrl/api$path');
    return (query == null || query.isEmpty)
        ? uri
        : uri.replace(queryParameters: query);
  }

  Future<dynamic> get(String path, {Map<String, String>? query}) =>
      _send('GET', path, query: query);
  Future<dynamic> post(String path, {Object? body}) =>
      _send('POST', path, body: body ?? {});
  Future<dynamic> put(String path, {Object? body}) =>
      _send('PUT', path, body: body ?? {});
  Future<dynamic> delete(String path) => _send('DELETE', path);

  /// Récupère une liste, qu'elle soit paginée ({data: [...]}) ou non.
  Future<List<dynamic>> getList(
    String path, {
    Map<String, String>? query,
  }) async {
    final res = await get(path, query: query);
    if (res is Map && res['data'] is List) return res['data'] as List<dynamic>;
    if (res is List) return res;
    return [];
  }

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
  }) async {
    final req = http.Request(method, _uri(path, query));
    req.headers['Accept'] = 'application/json';
    req.headers['Content-Type'] = 'application/json';
    if (token != null) req.headers['Authorization'] = 'Bearer $token';
    if (body != null) req.body = jsonEncode(body);

    http.Response res;
    try {
      res = await http.Response.fromStream(
        await _client.send(req).timeout(const Duration(seconds: 20)),
      );
    } on TimeoutException {
      throw ApiException(trGlobal('Le serveur ne répond pas. Réessayez.'));
    } catch (_) {
      throw ApiException(
        trGlobal(
          'Impossible de joindre le serveur. Vérifiez la connexion et l\'adresse de l\'API.',
        ),
      );
    }

    dynamic data;
    if (res.body.isNotEmpty) {
      try {
        data = jsonDecode(utf8.decode(res.bodyBytes));
      } catch (_) {
        data = null;
      }
    }

    if (res.statusCode >= 200 && res.statusCode < 300) return data;

    if (res.statusCode == 401 && token != null) onUnauthorized?.call();
    throw _toException(res.statusCode, data);
  }

  ApiException _toException(int status, dynamic data) {
    final errors = <String, List<String>>{};
    String message = switch (status) {
      401 => trGlobal('Session expirée. Veuillez vous reconnecter.'),
      403 => trGlobal('Accès non autorisé.'),
      404 => trGlobal('Élément introuvable.'),
      429 => trGlobal('Trop de tentatives. Patientez un instant.'),
      _ => trGlobal('Erreur du serveur ({status}).', {'status': '$status'}),
    };

    if (data is Map) {
      if (data['message'] is String && (data['message'] as String).isNotEmpty) {
        message = data['message'] as String;
      }
      if (data['errors'] is Map) {
        (data['errors'] as Map).forEach((k, v) {
          errors['$k'] = (v as List).map((e) => '$e').toList();
        });
        if (errors.isNotEmpty) message = errors.values.first.first;
      }
    }
    return ApiException(message, status: status, errors: errors);
  }
}
