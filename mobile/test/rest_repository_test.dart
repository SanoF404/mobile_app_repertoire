import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:repertoire_app/models/contact.dart';
import 'package:repertoire_app/services/exceptions.dart';
import 'package:repertoire_app/services/rest_repository.dart';

const _json = {'content-type': 'application/json; charset=utf-8'};

RestRepository _repo(
  Future<http.Response> Function(http.Request) handler, {
  Future<void> Function()? onUnauthorized,
  Duration timeout = const Duration(milliseconds: 100),
}) => RestRepository(
  client: MockClient(handler),
  baseUrl: 'http://api.test',
  tokenReader: () async => 'tok',
  onUnauthorized: onUnauthorized ?? () async {},
  timeout: timeout,
);

void main() {
  test('lister envoie le jeton Bearer et lit les contacts', () async {
    final repo = _repo((request) async {
      expect(request.url.toString(), 'http://api.test/personnes');
      expect(request.headers['Authorization'], 'Bearer tok');
      return http.Response(
        jsonEncode([
          {'id': 1, 'nom': 'Trabelsi', 'prenom': 'Sami', 'telephone': '98123456'},
        ]),
        200,
        headers: _json,
      );
    });
    final contacts = await repo.lister();
    expect(contacts.single.nomComplet, 'Sami Trabelsi');
  });

  test('401 : déconnexion automatique puis SessionExpiredException', () async {
    var expired = false;
    final repo = _repo(
      (_) async => http.Response('{"detail":"Jeton invalide"}', 401, headers: _json),
      onUnauthorized: () async => expired = true,
    );
    await expectLater(repo.lister(), throwsA(isA<SessionExpiredException>()));
    expect(expired, isTrue);
  });

  test('réseau coupé : ServerUnreachableException', () async {
    final repo = _repo((_) async => throw const SocketException('down'));
    await expectLater(repo.lister(), throwsA(isA<ServerUnreachableException>()));
  });

  test('délai dépassé : RequestTimeoutException', () async {
    final repo = _repo((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      return http.Response('[]', 200, headers: _json);
    }, timeout: const Duration(milliseconds: 50));
    await expectLater(repo.lister(), throwsA(isA<RequestTimeoutException>()));
  });

  test('ajouter : succès renvoie le contact avec son id', () async {
    final repo = _repo((request) async {
      expect(request.method, 'POST');
      return http.Response(
        jsonEncode({'id': 9, 'nom': 'Ali', 'prenom': 'Sami', 'telephone': '98123456'}),
        201,
        headers: _json,
      );
    });
    final saved = await repo.ajouter(
      const Contact(nom: 'Ali', prenom: 'Sami', telephone: '98123456'),
    );
    expect(saved.id, 9);
  });

  test('ajouter : doublon (400) -> DuplicatePhoneException', () async {
    final repo = _repo(
      (_) async =>
          http.Response('{"detail":"Ce numéro existe déjà"}', 400, headers: _json),
    );
    await expectLater(
      repo.ajouter(const Contact(nom: 'A', prenom: 'B', telephone: '98123456')),
      throwsA(isA<DuplicatePhoneException>()),
    );
  });

  test('autre erreur serveur : ApiException avec le message detail', () async {
    final repo = _repo(
      (_) async => http.Response('{"detail":"Contact introuvable"}', 404, headers: _json),
    );
    await expectLater(
      repo.supprimer(5),
      throwsA(isA<ApiException>().having((e) => e.message, 'message', 'Contact introuvable')),
    );
  });

  test('supprimer : 204 sans contenu est un succès', () async {
    final repo = _repo((request) async {
      expect(request.method, 'DELETE');
      expect(request.url.path, '/personnes/5');
      return http.Response('', 204);
    });
    await repo.supprimer(5);
  });
}
