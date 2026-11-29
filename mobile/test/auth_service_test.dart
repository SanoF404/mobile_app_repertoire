import 'package:http/http.dart' as http;
import 'package:flutter_test/flutter_test.dart';
import 'package:repertoire_app/l10n/app_localizations_ar.dart';
import 'package:repertoire_app/l10n/app_localizations_fr.dart';
import 'package:repertoire_app/l10n/error_messages.dart';
import 'package:repertoire_app/services/auth_service.dart';
import 'package:repertoire_app/services/exceptions.dart';

void main() {
  group('AuthService.validateApiBaseUrl', () {
    test('accepts HTTPS in debug and release', () {
      expect(
        AuthService.validateApiBaseUrl(
          'https://contacts.example.com',
          debug: true,
        ).scheme,
        'https',
      );
      expect(
        AuthService.validateApiBaseUrl(
          'https://contacts.example.com',
          debug: false,
        ).scheme,
        'https',
      );
    });

    test(
      'accepts HTTP for listed local hosts only with explicit debug opt-in',
      () {
        for (final host in ['localhost', '127.0.0.1', '::1', '10.0.2.2']) {
          expect(
            AuthService.validateApiBaseUrl(
              host == '::1' ? 'http://[::1]:8000' : 'http://$host:8000',
              debug: true,
              allowInsecureLocal: true,
            ).scheme,
            'http',
          );
        }
      },
    );

    test('rejects HTTP without opt-in, for remote hosts, and in release', () {
      for (final options in [
        (url: 'http://localhost:8000', debug: true, allow: false),
        (url: 'http://api.example.com', debug: true, allow: true),
        (url: 'http://10.0.2.2:8000', debug: false, allow: true),
      ]) {
        expect(
          () => AuthService.validateApiBaseUrl(
            options.url,
            debug: options.debug,
            allowInsecureLocal: options.allow,
          ),
          throwsA(isA<ApiException>()),
        );
      }
    });

    test('rejects malformed URLs and URLs containing credentials', () {
      for (final url in ['not-a-url', 'https://user:pass@example.com']) {
        expect(
          () => AuthService.validateApiBaseUrl(url, debug: true),
          throwsA(isA<ApiException>()),
        );
      }
    });
  });

  test('configuration errors are translated in French and Arabic', () {
    final error = ApiException('invalid API URL', code: 'configuration_error');
    expect(AppLocalizationsFr().messageFor(error), contains('HTTPS'));
    expect(AppLocalizationsAr().messageFor(error), contains('HTTPS'));
    expect(
      AppLocalizationsAr().messageFor(error),
      isNot('Une erreur est survenue.'),
    );
    expect(AppLocalizationsFr().logoutServerNotConfirmed, contains('serveur'));
    expect(AppLocalizationsAr().logoutServerNotConfirmed, contains('الخادم'));
  });

  group('AuthService.logout', () {
    test(
      'envoie le Bearer token et supprime le token local après succès',
      () async {
        var deleted = false;
        final confirmed = await AuthService.logoutWith(
          revokeRemote: true,
          readToken: () async => 'opaque-token',
          deleteToken: () async => deleted = true,
          apiUrl: () => Uri.parse('https://api.example.test'),
          sendRequest: (uri, headers) async {
            expect(uri.path, '/logout');
            expect(headers['Authorization'], 'Bearer opaque-token');
            return http.Response('', 204);
          },
        );
        expect(confirmed, isTrue);
        expect(deleted, isTrue);
      },
    );

    test('supprime le token local après une erreur réseau sans confirmer la révocation', () async {
      var deleted = false;
      final confirmed = await AuthService.logoutWith(
        revokeRemote: true,
        readToken: () async => 'opaque-token',
        deleteToken: () async => deleted = true,
        apiUrl: () => Uri.parse('https://api.example.test'),
        sendRequest: (_, _) async => throw Exception('offline'),
      );
      expect(confirmed, isFalse);
      expect(deleted, isTrue);
    });

    test('une réponse 401 ne prétend pas que le serveur a confirmé', () async {
      var deleted = false;
      final confirmed = await AuthService.logoutWith(
        revokeRemote: true,
        readToken: () async => 'expired-token',
        deleteToken: () async => deleted = true,
        apiUrl: () => Uri.parse('https://api.example.test'),
        sendRequest: (_, _) async => http.Response('', 401),
      );
      expect(confirmed, isFalse);
      expect(deleted, isTrue);
    });

    test(
      'mode local : efface localement sans lire le token ni appeler le réseau',
      () async {
        var deleted = false;
        final confirmed = await AuthService.logoutWith(
          revokeRemote: false,
          readToken: () async => throw StateError('must not read'),
          deleteToken: () async => deleted = true,
          apiUrl: () => throw StateError('must not build URL'),
          sendRequest: (_, _) async =>
              throw StateError('must not call network'),
        );
        expect(confirmed, isFalse);
        expect(deleted, isTrue);
      },
    );
  });
}
