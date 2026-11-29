import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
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

  @visibleForTesting
  static Future<bool> Function(bool revokeRemote)? logoutOverrideForTesting;

  /// Adresse de l'API. L'émulateur Android joint le PC via 10.0.2.2.
  /// Pour Windows ou Chrome : --dart-define=API_URL=http://127.0.0.1:8000
  static const String baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://10.0.2.2:8000',
  );
  static const bool allowInsecureLocalApi = bool.fromEnvironment(
    'ALLOW_INSECURE_LOCAL_API',
    defaultValue: true,
  );

  /// Validates the API origin before credentials or tokens can be sent.
  static Uri validateApiBaseUrl(
    String value, {
    required bool debug,
    bool allowInsecureLocal = false,
  }) {
    final uri = Uri.tryParse(value);
    final localHosts = {'localhost', '127.0.0.1', '::1', '10.0.2.2'};
    final isLocalHttp =
        uri != null &&
        uri.scheme == 'http' &&
        localHosts.contains(uri.host.toLowerCase());
    final valid =
        uri != null &&
        uri.hasAuthority &&
        uri.host.isNotEmpty &&
        uri.userInfo.isEmpty &&
        uri.query.isEmpty &&
        uri.fragment.isEmpty &&
        (uri.scheme == 'https' || (debug && allowInsecureLocal && isLocalHttp));
    if (!valid) {
      throw ApiException(
        'Configuration API invalide : utilisez une URL HTTPS. HTTP est réservé au développement local explicitement autorisé.',
        code: 'configuration_error',
      );
    }
    return uri;
  }

  /// Validates the configured origin for every REST request.
  static Uri configuredApiBaseUrl([String? value]) => validateApiBaseUrl(
    value ?? baseUrl,
    debug: kDebugMode,
    allowInsecureLocal: allowInsecureLocalApi,
  );

  /// Permet de changer d'écran depuis un service (déconnexion sur 401).
  static final navigatorKey = GlobalKey<NavigatorState>();

  static Future<void> login(String email, String password) => _authenticate(
    '/login',
    {'username': email, 'password': password},
    form: true,
  );

  static Future<void> signup(
    String email,
    String password, {
    required String prenom,
    required String nom,
  }) => _authenticate('/signup', {
    'email': email,
    'password': password,
    'prenom': prenom,
    'nom': nom,
  });

  static Future<void> _authenticate(
    String path,
    Map<String, String> body, {
    bool form = false,
  }) async {
    final http.Response response;
    try {
      final apiUri = configuredApiBaseUrl();
      response = await http
          .post(
            apiUri.resolve(path),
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
      final code =
          response.headers['x-error-code'] ??
          (response.statusCode == 422
              ? 'invalid_input'
              : response.statusCode == 401
              ? 'invalid_credentials'
              : response.statusCode == 409
              ? 'email_already_used'
              : 'server_error');
      throw ApiException(
        detail is String ? detail : 'Authentication request failed',
        code: code,
      );
    }
    final token = data is Map ? data['access_token'] : null;
    if (token is! String) throw ApiException('Réponse invalide du serveur');
    await _storage.write(key: 'jwt', value: token);
  }

  static Future<String?> token() => _storage.read(key: 'jwt');

  static Future<bool> logout({bool revokeRemote = true}) {
    final override = logoutOverrideForTesting;
    if (override != null) return override(revokeRemote);
    return _logoutImpl(
      revokeRemote: revokeRemote,
      readToken: token,
      deleteToken: () => _storage.delete(key: 'jwt'),
      apiUrl: configuredApiBaseUrl,
      sendRequest: (uri, headers) =>
          http.post(uri, headers: headers).timeout(_timeout),
    );
  }

  @visibleForTesting
  static Future<bool> logoutWith({
    required bool revokeRemote,
    required Future<String?> Function() readToken,
    required Future<void> Function() deleteToken,
    required Uri Function() apiUrl,
    required Future<http.Response> Function(Uri, Map<String, String>)
    sendRequest,
  }) => _logoutImpl(
    revokeRemote: revokeRemote,
    readToken: readToken,
    deleteToken: deleteToken,
    apiUrl: apiUrl,
    sendRequest: sendRequest,
  );

  static Future<bool> _logoutImpl({
    required bool revokeRemote,
    required Future<String?> Function() readToken,
    required Future<void> Function() deleteToken,
    required Uri Function() apiUrl,
    required Future<http.Response> Function(Uri, Map<String, String>)
    sendRequest,
  }) async {
    var serverConfirmed = false;
    try {
      if (revokeRemote) {
        final currentToken = await readToken();
        if (currentToken != null && currentToken.isNotEmpty) {
          final response = await sendRequest(apiUrl().resolve('/logout'), {
            'Authorization': 'Bearer $currentToken',
          });
          serverConfirmed = response.statusCode == 204;
        }
      }
    } catch (_) {
      // Local logout must still be attempted if the server cannot be reached.
    } finally {
      await deleteToken();
    }
    return serverConfirmed;
  }

  /// Appelée sur une réponse 401 : supprime le jeton puis renvoie vers
  /// l'écran de connexion en vidant la pile de navigation.
  static Future<void> expireSession() async {
    await _storage.delete(key: 'jwt');
    navigatorKey.currentState?.pushNamedAndRemoveUntil(
      RouteNames.login,
      (_) => false,
    );
  }
}
