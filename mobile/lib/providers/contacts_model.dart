import 'package:flutter/foundation.dart';

import '../models/contact.dart';
import '../models/contact_validator.dart';
import '../services/contact_repository.dart';
import '../services/exceptions.dart';

/// État de l'écran principal.
/// Observe un ContactRepository injecté (SQLite ou REST)
/// et prévient les écrans à chaque changement.
class ContactsModel extends ChangeNotifier {
  /// Nombre maximum de contacts récupérés par page.
  static const int pageSize = 50;

  /// Constructeur : reçoit le repository utilisé pour accéder aux contacts.
  ContactsModel(this.repo);

  /// Repository injecté : il peut utiliser SQLite ou une API REST.
  final ContactRepository repo;

  /// Liste des contacts actuellement chargés.
  List<Contact> items = [];

  /// Nombre total de contacts correspondant à la recherche.
  int totalCount = 0;

  /// Indique si le chargement initial est en cours.
  bool loading = false;

  /// Indique si le chargement d'une page supplémentaire est en cours.
  bool loadingMore = false;

  /// Indique s'il reste potentiellement des contacts à récupérer.
  bool hasMore = true;

  /// Indique si le dernier chargement d'une page supplémentaire a échoué.
  bool errorOnNextPage = false;

  /// Texte de recherche actuellement demandé.
  String query = '';

  /// Texte de recherche associé aux données déjà chargées.
  String loadedQuery = '';

  /// Identifiant permettant de distinguer les différentes requêtes.
  /// Il évite qu'une ancienne réponse remplace des données plus récentes.
  int _generation = 0;

  /// Dernière erreur de chargement (null si tout va bien).
  Object? error;

  /// Charge la première page de contacts.
  ///
  /// Peut également recevoir un nouveau texte de recherche.
  Future<void> charger({String? query}) async {
    // Utilise la nouvelle recherche si elle est fournie,
    // sinon conserve la recherche actuelle.
    // trim() supprime les espaces au début et à la fin.
    final requestedQuery = (query ?? this.query).trim();

    // Détermine si le texte de recherche a changé.
    final queryChanged = requestedQuery != this.query;
    this.query = requestedQuery;

    // Incrémente le numéro de génération pour identifier cette requête.
    final generation = ++_generation;

    // Si la recherche change, les anciens résultats ne sont plus adaptés.
    if (queryChanged) {
      items = [];
      totalCount = 0;
      loadedQuery = '';
    }

    // Initialise l'état du chargement.
    loading = true;
    loadingMore = false;
    hasMore = true;
    errorOnNextPage = false;
    error = null;

    // Informe les widgets abonnés que l'état a changé.
    notifyListeners();

    try {
      // Demande au repository la première page de contacts.
      // offset: 0 signifie que l'on commence au début de la liste.
      final page = await repo.lister(
        limit: pageSize,
        offset: 0,
        query: requestedQuery,
      );

      // Ignore la réponse si une requête plus récente a été lancée.
      if (generation != _generation) return;

      // Met à jour les données avec les résultats reçus.
      items = page.contacts;
      totalCount = page.totalCount;
      loadedQuery = requestedQuery;

      // Vérifie s'il reste potentiellement d'autres pages.
      hasMore = items.length == pageSize && items.length < totalCount;
    } catch (exception) {
      // Conserve l'erreur uniquement si cette requête est toujours actuelle.
      if (generation == _generation) error = exception;
    } finally {
      // Le bloc finally est exécuté même si une exception survient.
      if (generation == _generation) {
        loading = false;
        notifyListeners();
      }
    }
  }

  /// Charge la page suivante de contacts.
  Future<void> chargerSuivant() async {
    // Empêche les chargements inutiles ou simultanés.
    // Vérifie aussi que les données correspondent à la recherche actuelle.
    if (loading || loadingMore || !hasMore || loadedQuery != query) return;

    // Conserve la génération de la requête actuelle.
    final generation = _generation;

    // L'offset correspond au nombre de contacts déjà chargés.
    final offset = items.length;

    // Active l'indicateur de chargement supplémentaire.
    loadingMore = true;
    errorOnNextPage = false;
    error = null;
    notifyListeners();

    try {
      // Récupère la page suivante auprès du repository.
      final page = await repo.lister(
        limit: pageSize,
        offset: offset,
        query: query,
      );

      // Ignore les résultats si une nouvelle recherche a été lancée.
      if (generation != _generation) return;

      // Récupère les identifiants des contacts déjà présents.
      final existingIds = items.map((contact) => contact.id).toSet();

      // Ajoute les nouveaux contacts sans réintroduire
      // ceux dont l'identifiant existe déjà dans la liste.
      items = [
        ...items,
        ...page.contacts.where((contact) => !existingIds.contains(contact.id)),
      ];

      // Actualise le nombre total de résultats.
      totalCount = page.totalCount;

      // Détermine si une autre page peut encore être disponible.
      hasMore = page.contacts.length == pageSize && items.length < totalCount;
    } catch (exception) {
      if (generation == _generation) {
        error = exception;
        errorOnNextPage = true;
      }
    } finally {
      // Termine l'indicateur de chargement si la requête est toujours actuelle.
      if (generation == _generation) {
        loadingMore = false;
        notifyListeners();
      }
    }
  }

  /// Ajoute un nouveau contact.
  Future<void> ajouter(Contact contact) async {
    // Vérifie que le numéro de téléphone n'existe pas déjà
    // parmi les contacts actuellement chargés.
    if (_telephoneExiste(contact.telephone)) throw DuplicatePhoneException();

    // Demande au repository d'enregistrer le contact.
    await repo.ajouter(contact);

    // Recharge la liste pour afficher les données actualisées.
    await charger(query: query);
  }

  /// Modifie un contact existant.
  Future<void> modifier(Contact contact) async {
    // Vérifie que le numéro n'est pas déjà utilisé par un autre contact.
    // Le paramètre saufId permet d'exclure le contact lui-même.
    if (_telephoneExiste(contact.telephone, saufId: contact.id)) {
      throw DuplicatePhoneException();
    }

    // Transmet la modification au repository.
    await repo.modifier(contact);

    // Recharge la liste avec la recherche actuelle.
    await charger(query: query);
  }

  /// Retire le contact de la liste tout de suite (nécessaire pour Dismissible),
  /// puis le supprime dans le dépôt. En cas d'échec la liste est restaurée.
  Future<void> supprimer(int id) async {
    // Sauvegarde l'état actuel pour pouvoir le restaurer en cas d'échec.
    final avant = items;
    final avantTotal = totalCount;

    // Supprime immédiatement le contact de la liste affichée.
    // where() conserve uniquement les contacts ayant un autre identifiant.
    items = items.where((contact) => contact.id != id).toList();

    // Met à jour le nombre total si un élément a effectivement été retiré.
    if (items.length != avant.length && totalCount > 0) totalCount--;

    // Actualise immédiatement l'interface.
    notifyListeners();

    try {
      // Demande la suppression réelle au repository.
      await repo.supprimer(id);
    } catch (_) {
      // Si la suppression échoue, restaure les données précédentes.
      items = avant;
      totalCount = avantTotal;
      notifyListeners();

      // Transmet à nouveau l'erreur à l'appelant.
      rethrow;
    }
  }

  /// Vide l'état (à la déconnexion, pour ne pas montrer les contacts
  /// d'un autre compte).
  void vider() {
    // Réinitialise les données et les paramètres de recherche.
    items = [];
    totalCount = 0;
    query = '';
    loadedQuery = '';

    // Réinitialise les indicateurs de pagination et d'erreur.
    hasMore = true;
    loadingMore = false;
    errorOnNextPage = false;

    // Invalide les anciennes requêtes encore en cours.
    _generation++;

    // Réinitialise les erreurs et l'état de chargement.
    error = null;
    loading = false;

    // Informe les widgets que les données ont été réinitialisées.
    notifyListeners();
  }

  /// Recherche un contact dans les éléments actuellement chargés
  /// à partir de son identifiant.
  Contact? parId(int? id) {
    // Parcourt la liste jusqu'à trouver l'identifiant demandé.
    for (final contact in items) {
      if (contact.id == id) return contact;
    }

    // Retourne null si aucun contact ne correspond.
    return null;
  }

  /// Recherche sans tenir compte de la casse dans le nom et le prénom,
  /// et sur les chiffres du téléphone (espaces et ponctuation ignorés).
  List<Contact> chercher(String query) {
    // Nettoie le texte recherché et le convertit en minuscules.
    final texte = query.trim().toLowerCase();

    // Si la recherche est vide, retourne une copie de la liste actuelle.
    if (texte.isEmpty) return List.of(items);

    // Extrait uniquement les chiffres du texte recherché.
    final chiffres = normaliserTelephone(texte);

    // Filtre les contacts selon le nom, le prénom ou le téléphone.
    return items.where((contact) {
      // Vérifie si le texte apparaît dans l'un des champs textuels.
      final correspondTexte =
          contact.nomComplet.toLowerCase().contains(texte) ||
          contact.prenom.toLowerCase().contains(texte) ||
          contact.nom.toLowerCase().contains(texte) ||
          contact.telephone.toLowerCase().contains(texte);

      // Vérifie également la correspondance sur les chiffres du téléphone,
      // sans tenir compte des espaces et de la ponctuation.
      final correspondNumero =
          chiffres.isNotEmpty &&
          normaliserTelephone(contact.telephone).contains(chiffres);

      // Le contact est conservé si l'une des deux conditions est vraie.
      return correspondTexte || correspondNumero;
    }).toList();
  }

  /// Vérifie si un numéro de téléphone est déjà utilisé
  /// par un autre contact de la liste actuellement chargée.
  ///
  /// Le paramètre saufId permet d'exclure un contact lors d'une modification.
  bool _telephoneExiste(String telephone, {int? saufId}) {
    // Normalise le numéro à vérifier.
    final numero = normaliserTelephone(telephone);

    // Recherche un contact ayant le même numéro normalisé.
    return items.any(
      (contact) =>
          contact.id != saufId &&
          normaliserTelephone(contact.telephone) == numero,
    );
  }
}
