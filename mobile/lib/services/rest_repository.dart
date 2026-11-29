import 'dart:async'; // Gestion des opérations asynchrones et des délais d'attente.
import 'dart:convert'; // Conversion JSON et encodage UTF-8.
import 'dart:io'; // Gestion des erreurs réseau comme SocketException.

import 'package:http/http.dart' as http; // Bibliothèque pour les requêtes HTTP.

import '../models/contact.dart';
import '../models/contact_validator.dart';
import 'auth_service.dart';
import 'contact_repository.dart';
import 'exceptions.dart';

/// Dépôt distant : communique avec l'API FastAPI en utilisant un jeton JWT.
///
/// Gestion des erreurs :
/// - Réseau indisponible : ServerUnreachableException.
/// - Délai dépassé : RequestTimeoutException.
/// - HTTP 401 : déconnexion automatique et SessionExpiredException.
/// - Doublon (400/409 lors d'un ajout ou d'une modification) :
///   DuplicatePhoneException.
class RestRepository implements ContactRepository {
  /// Constructeur permettant de configurer le client HTTP,
  /// l'adresse du serveur et les fonctions liées à l'authentification.
  ///
  /// Les paramètres sont facultatifs : des valeurs par défaut
  /// sont utilisées lorsqu'ils ne sont pas fournis.
  RestRepository({
    http.Client? client,
    String? baseUrl,
    Future<String?> Function()? tokenReader,
    Future<void> Function()? onUnauthorized,
    this.timeout = const Duration(seconds: 10),
  }) : _client = client ?? http.Client(),
       _base = _contactsEndpoint(AuthService.configuredApiBaseUrl(baseUrl)),
       _tokenReader = tokenReader ?? AuthService.token,
       _onUnauthorized = onUnauthorized ?? AuthService.expireSession;

  /// Client HTTP utilisé pour envoyer les requêtes au serveur.
  final http.Client _client;

  /// Adresse complète de l'endpoint des contacts sur le backend.
  final String _base;

  /// Fonction permettant de récupérer le jeton JWT.
  final Future<String?> Function() _tokenReader;

  /// Fonction appelée lorsque le serveur retourne une erreur 401.
  final Future<void> Function() _onUnauthorized;

  /// Durée maximale autorisée pour une requête HTTP.
  /// Par défaut, elle est fixée à 10 secondes.
  final Duration timeout;

  /// Méthode privée centralisant l'envoi des requêtes HTTP.
  ///
  /// Elle reçoit une fonction qui réalise la requête souhaitée
  /// et lui transmet les en-têtes nécessaires.
  Future<http.Response> _send(
    Future<http.Response> Function(Map<String, String> headers) call,
  ) async {
    // Prépare les en-têtes HTTP communs aux requêtes.
    final headers = {
      // Indique que le contenu envoyé est au format JSON.
      'Content-Type': 'application/json',

      // Ajoute le jeton JWT dans l'en-tête Authorization.
      // Si aucun jeton n'est disponible, une chaîne vide est utilisée.
      'Authorization': 'Bearer ${await _tokenReader() ?? ''}',
    };

    // Déclare la variable qui recevra la réponse HTTP.
    final http.Response response;

    try {
      // Exécute la requête avec les en-têtes préparés.
      // timeout() limite sa durée d'exécution.
      response = await call(headers).timeout(timeout);
    } on TimeoutException {
      // Transforme un dépassement de délai en exception métier.
      throw RequestTimeoutException();
    } on SocketException {
      // Transforme une erreur de connexion réseau.
      throw ServerUnreachableException();
    } on http.ClientException {
      // Transforme également les erreurs du client HTTP.
      throw ServerUnreachableException();
    }

    // Le code HTTP 401 signifie que l'authentification
    // n'est pas acceptée par le serveur.
    if (response.statusCode == 401) {
      // Déclenche la gestion de l'expiration de session.
      await _onUnauthorized();

      // Signale que la session n'est plus valide.
      throw SessionExpiredException();
    }

    // Retourne la réponse reçue du serveur.
    return response;
  }

  /// Décode le corps d'une réponse HTTP au format JSON.
  ///
  /// utf8.decode() convertit les octets en texte.
  /// jsonDecode() transforme ensuite le texte JSON en objet Dart.
  ///
  /// Si la réponse ne contient pas un JSON valide,
  /// une InvalidApiResponseException est déclenchée.
  dynamic _decode(http.Response response) {
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } catch (_) {
      throw InvalidApiResponseException();
    }
  }

  /// Transforme une réponse HTTP en exception adaptée à l'application.
  ///
  /// Le code d'erreur peut provenir de l'en-tête X-Error-Code.
  /// Des codes par défaut sont également définis selon le statut HTTP.
  ///
  /// Never indique que cette méthode ne retourne jamais normalement :
  /// elle déclenche toujours une exception.
  Never _fail(http.Response response, {bool duplicateOnConflict = false}) {
    // Détermine le code d'erreur à partir de la réponse du serveur.
    final code =
        response.headers['x-error-code'] ??
        (response.statusCode == 422
            ? 'invalid_input'
            : response.statusCode == 404
            ? 'contact_not_found'
            : duplicateOnConflict &&
                  (response.statusCode == 400 || response.statusCode == 409)
            ? 'duplicate_phone'
            : 'server_error');

    // Transforme l'erreur de doublon en exception métier.
    if (code == 'duplicate_phone') {
      throw DuplicatePhoneException();
    }

    // Transforme l'erreur de contact introuvable.
    if (code == 'contact_not_found') throw ContactNotFoundException();

    // Variable destinée à récupérer le détail du message d'erreur.
    String? detail;

    try {
      // Décode le corps de la réponse pour récupérer le champ detail.
      final data = _decode(response);

      // Vérifie que la réponse est une Map avant de lire detail.
      detail = data is Map ? data['detail'] as String? : null;
    } on InvalidApiResponseException {
      // Ignore un corps de réponse invalide.
      // Le code HTTP et le code d'erreur restent exploitables.
    } on TypeError {
      // Ignore un champ detail qui ne possède pas le type attendu.
    }

    // Déclenche une exception API contenant le message et le code d'erreur.
    throw ApiException(
      detail is String ? detail : 'Server request failed',
      code: code,
    );
  }

  /// Convertit une réponse HTTP en objet Contact.
  ///
  /// Vérifie que la réponse contient une Map et un identifiant entier
  /// avant de construire l'objet Contact.
  Contact _contact(http.Response response) {
    try {
      // Décode les données JSON reçues.
      final data = _decode(response);

      // Vérifie la structure minimale attendue de la réponse.
      if (data is! Map || data['id'] is! int) {
        throw InvalidApiResponseException();
      }

      // Convertit les données reçues en Map<String, dynamic>
      // puis construit l'objet Contact.
      return Contact.fromJson(Map<String, dynamic>.from(data));
    } on InvalidApiResponseException {
      // Transmet l'exception sans la remplacer.
      rethrow;
    } catch (_) {
      // Transforme les autres erreurs de conversion
      // en erreur de réponse API invalide.
      throw InvalidApiResponseException();
    }
  }

  /// Vérifie les données d'un contact avant leur envoi au serveur.
  void _validate(Contact contact) {
    // Utilise le validateur commun du modèle Contact.
    final issue = validateContact(
      nom: contact.nom,
      prenom: contact.prenom,
      telephone: contact.telephone,
    );

    // Si une erreur est détectée, déclenche une exception adaptée.
    if (issue != null) throw InvalidContactException(issue);
  }

  /// Récupère une page de contacts depuis l'API FastAPI.
  @override
  Future<ContactPage> lister({
    required int limit,
    required int offset,
    required String query,
  }) async {
    // Prépare les paramètres de la requête HTTP.
    final queryParameters = <String, String>{
      // Nombre maximal de contacts à récupérer.
      'limit': '$limit',

      // Position à partir de laquelle récupérer les contacts.
      'offset': '$offset',

      // Ajoute le paramètre q uniquement si la recherche n'est pas vide.
      if (query.trim().isNotEmpty) 'q': query.trim(),
    };

    // Construit l'URL avec ses paramètres de recherche.
    final uri = Uri.parse(_base).replace(queryParameters: queryParameters);

    // Envoie une requête GET au serveur.
    final response = await _send((h) => _client.get(uri, headers: h));

    // Vérifie que le serveur a retourné le statut HTTP 200.
    if (response.statusCode != 200) _fail(response);

    try {
      // Décode la réponse JSON.
      final data = _decode(response);

      // La réponse attendue doit être une liste de contacts.
      if (data is! List) throw InvalidApiResponseException();

      // Convertit chaque élément de la liste JSON en objet Contact.
      final contacts = data.map((item) {
        // Vérifie que chaque élément est une Map
        // contenant un identifiant entier.
        if (item is! Map || item['id'] is! int) {
          throw InvalidApiResponseException();
        }

        // Convertit les données JSON en objet Contact.
        return Contact.fromJson(Map<String, dynamic>.from(item));
      }).toList();

      // Récupère le nombre total de résultats depuis l'en-tête HTTP.
      // Si cet en-tête est absent ou invalide, utilise offset + contacts.length.
      final totalCount =
          int.tryParse(response.headers['x-total-count'] ?? '') ??
          offset + contacts.length;

      // Retourne les contacts et le nombre total de résultats.
      return ContactPage(contacts: contacts, totalCount: totalCount);
    } on InvalidApiResponseException {
      // Transmet l'erreur de structure ou de format sans la remplacer.
      rethrow;
    } catch (_) {
      // Transforme les autres erreurs de conversion en erreur API invalide.
      throw InvalidApiResponseException();
    }
  }

  /// Ajoute un nouveau contact dans la base de données distante.
  @override
  Future<Contact> ajouter(Contact contact) async {
    // Vérifie les champs du contact avant l'envoi.
    _validate(contact);

    // Envoie une requête POST contenant les données du contact.
    final response = await _send(
      (h) => _client.post(
        Uri.parse(_base),
        headers: h,

        // Transforme l'objet Contact en JSON.
        body: jsonEncode(contact.toJson()),
      ),
    );

    // Les statuts 200 et 201 indiquent une réponse acceptée
    // pour cette opération dans l'implémentation actuelle.
    if (response.statusCode != 200 && response.statusCode != 201) {
      // Active la reconnaissance des erreurs de doublon 400/409.
      _fail(response, duplicateOnConflict: true);
    }

    // Convertit la réponse du serveur en objet Contact.
    return _contact(response);
  }

  /// Modifie un contact existant dans la base de données distante.
  @override
  Future<Contact> modifier(Contact contact) async {
    // Vérifie les données avant leur envoi.
    _validate(contact);

    // Envoie une requête PUT à l'adresse correspondant à l'identifiant.
    final response = await _send(
      (h) => _client.put(
        Uri.parse('$_base/${contact.id}'),
        headers: h,

        // Convertit les données du contact en JSON.
        body: jsonEncode(contact.toJson()),
      ),
    );

    // Le statut attendu pour cette opération est HTTP 200.
    if (response.statusCode != 200) _fail(response, duplicateOnConflict: true);

    // Retourne le contact modifié par le serveur.
    return _contact(response);
  }

  /// Supprime un contact distant à partir de son identifiant.
  @override
  Future<void> supprimer(int id) async {
    // Envoie une requête DELETE à l'endpoint du contact.
    final response = await _send(
      (h) => _client.delete(Uri.parse('$_base/$id'), headers: h),
    );

    // Les statuts 200 et 204 sont acceptés pour la suppression.
    // 204 signifie que la suppression a réussi sans corps de réponse.
    if (response.statusCode != 200 && response.statusCode != 204) {
      _fail(response);
    }
  }
}

/// Construit l'endpoint utilisé pour accéder aux contacts.
///
/// Récupère le chemin de l'URL de base, supprime les slashs
/// à la fin, puis ajoute /personnes.
///
/// Exemple :
/// URL de base : https://serveur.com/api
/// Endpoint    : https://serveur.com/api/personnes
String _contactsEndpoint(Uri apiBase) {
  // Supprime les slashs terminaux du chemin de l'URL.
  final prefix = apiBase.path.replaceAll(RegExp(r'/+$'), '');

  // Construit et retourne l'adresse finale de l'endpoint.
  return apiBase.replace(path: '$prefix/personnes').toString();
}
