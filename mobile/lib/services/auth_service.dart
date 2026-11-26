import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../routes/route_names.dart';
import 'exceptions.dart';

/// Connexion, inscription et stockage sécurisé du jeton JWT.
class AuthService {
  AuthService._();

  static const _storage = FlutterSecureStorage();
  static const _timeout = Duration(seconds: 10);

  /// Adresse de l'API. L'émulateur Android joint le PC via 10.0.2.2.
  /// Pour Windows ou Chrome : --dart-define=API_URL=http://127.0.0.1:8000
  static const String baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://10.0.2.2:8000',
  );

  /// Permet de changer d'écran depuis un service (déconnexion sur 401).
  static final navigatorKey = GlobalKey<NavigatorState>();

  static Future<void> login(String email, String password) => _authenticate(
    '/login',
    {'username': email, 'password': password},
    form: true,
  );

  static Future<void> signup(String email, String password) =>
      _authenticate('/signup', {'email': email, 'password': password});

  static Future<void> _authenticate(
    String path,
    Map<String, String> body, {
    bool form = false,
  }) async {
    final http.Response response;
    try {
      response = await http
          .post(
            Uri.parse('$baseUrl$path'),
            headers: {
              'Content-Type': form
                  ? 'application/x-www-form-urlencoded'
                  : 'application/json',
            },
            body: form ? body : jsonEncode(body),
          )
          .timeout(_timeout);
    } on TimeoutException {
      throw RequestTimeoutException();
    } on SocketException {
      throw ServerUnreachableException();
    } on http.ClientException {
      throw ServerUnreachableException();
    }

    Object? data;
    try {
      data = jsonDecode(utf8.decode(response.bodyBytes));
    } catch (_) {
      data = null;
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final detail = data is Map ? data['detail'] : null;
      throw ApiException(detail is String ? detail : 'Connexion impossible');
    }
    final token = data is Map ? data['access_token'] : null;
    if (token is! String) throw ApiException('Réponse invalide du serveur');
    await _storage.write(key: 'jwt', value: token);
  }

  static Future<String?> token() => _storage.read(key: 'jwt');

  static Future<void> logout() => _storage.delete(key: 'jwt');

  /// Appelée sur une réponse 401 : supprime le jeton puis renvoie vers
  /// l'écran de connexion en vidant la pile de navigation.
  static Future<void> expireSession() async {
    await logout();
    navigatorKey.currentState?.pushNamedAndRemoveUntil(RouteNames.login, (_) => false);
  }
}
