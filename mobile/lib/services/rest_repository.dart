import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/contact.dart';
import 'auth_service.dart';
import 'contact_repository.dart';
import 'exceptions.dart';

/// Dépôt distant : parle à l'API FastAPI avec le jeton JWT.
/// - réseau coupé  -> ServerUnreachableException
/// - délai dépassé -> RequestTimeoutException
/// - HTTP 401      -> déconnexion automatique + SessionExpiredException
/// - doublon (400/409 à l'ajout ou la modification) -> DuplicatePhoneException
class RestRepository implements ContactRepository {
  RestRepository({
    http.Client? client,
    String? baseUrl,
    Future<String?> Function()? tokenReader,
    Future<void> Function()? onUnauthorized,
    this.timeout = const Duration(seconds: 10),
  }) : _client = client ?? http.Client(),
       _base = '${baseUrl ?? AuthService.baseUrl}/personnes',
       _tokenReader = tokenReader ?? AuthService.token,
       _onUnauthorized = onUnauthorized ?? AuthService.expireSession;

  final http.Client _client;
  final String _base;
  final Future<String?> Function() _tokenReader;
  final Future<void> Function() _onUnauthorized;
  final Duration timeout;

  Future<http.Response> _send(
    Future<http.Response> Function(Map<String, String> headers) call,
  ) async {
    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${await _tokenReader() ?? ''}',
    };
    final http.Response response;
    try {
      response = await call(headers).timeout(timeout);
    } on TimeoutException {
      throw RequestTimeoutException();
    } on SocketException {
      throw ServerUnreachableException();
    } on http.ClientException {
      throw ServerUnreachableException();
    }
    if (response.statusCode == 401) {
      await _onUnauthorized();
      throw SessionExpiredException();
    }
    return response;
  }

  dynamic _decode(http.Response response) {
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } catch (_) {
      return null;
    }
  }

  Never _fail(http.Response response, {bool duplicateOnConflict = false}) {
    if (duplicateOnConflict &&
        (response.statusCode == 400 || response.statusCode == 409)) {
      throw DuplicatePhoneException();
    }
    final data = _decode(response);
    final detail = data is Map ? data['detail'] : null;
    throw ApiException(detail is String ? detail : 'Erreur serveur');
  }

  Contact _contact(http.Response response) =>
      Contact.fromJson(Map<String, dynamic>.from(_decode(response) as Map));

  @override
  Future<List<Contact>> lister() async {
    final response = await _send((h) => _client.get(Uri.parse(_base), headers: h));
    if (response.statusCode != 200) _fail(response);
    return (_decode(response) as List)
        .map((item) => Contact.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  @override
  Future<Contact> ajouter(Contact contact) async {
    final response = await _send(
      (h) => _client.post(
        Uri.parse(_base),
        headers: h,
        body: jsonEncode(contact.toJson()),
      ),
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      _fail(response, duplicateOnConflict: true);
    }
    return _contact(response);
  }

  @override
  Future<Contact> modifier(Contact contact) async {
    final response = await _send(
      (h) => _client.put(
        Uri.parse('$_base/${contact.id}'),
        headers: h,
        body: jsonEncode(contact.toJson()),
      ),
    );
    if (response.statusCode != 200) _fail(response, duplicateOnConflict: true);
    return _contact(response);
  }

  @override
  Future<void> supprimer(int id) async {
    final response = await _send(
      (h) => _client.delete(Uri.parse('$_base/$id'), headers: h),
    );
    if (response.statusCode != 200 && response.statusCode != 204) {
      _fail(response);
    }
  }
}
