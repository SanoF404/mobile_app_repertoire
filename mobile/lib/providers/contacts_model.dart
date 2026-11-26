import 'package:flutter/foundation.dart';

import '../models/contact.dart';
import '../models/contact_validator.dart';
import '../services/contact_repository.dart';
import '../services/exceptions.dart';

/// État de l'écran principal. Observe un ContactRepository injecté (SQLite ou
/// REST) et prévient les écrans à chaque changement.
class ContactsModel extends ChangeNotifier {
  ContactsModel(this.repo);

  final ContactRepository repo;
  List<Contact> items = [];
  bool loading = false;

  /// Dernière erreur de chargement (null si tout va bien).
  Object? error;

  Future<void> charger() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      items = await repo.lister();
    } catch (exception) {
      error = exception;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> ajouter(Contact contact) async {
    if (_telephoneExiste(contact.telephone)) throw DuplicatePhoneException();
    await repo.ajouter(contact);
    await charger();
  }

  Future<void> modifier(Contact contact) async {
    if (_telephoneExiste(contact.telephone, saufId: contact.id)) {
      throw DuplicatePhoneException();
    }
    await repo.modifier(contact);
    await charger();
  }

  /// Retire le contact de la liste tout de suite (nécessaire pour Dismissible),
  /// puis le supprime dans le dépôt. En cas d'échec la liste est restaurée.
  Future<void> supprimer(int id) async {
    final avant = items;
    items = items.where((contact) => contact.id != id).toList();
    notifyListeners();
    try {
      await repo.supprimer(id);
    } catch (_) {
      items = avant;
      notifyListeners();
      rethrow;
    }
  }

  /// Vide l'état (à la déconnexion, pour ne pas montrer les contacts
  /// d'un autre compte).
  void vider() {
    items = [];
    error = null;
    loading = false;
    notifyListeners();
  }

  Contact? parId(int? id) {
    for (final contact in items) {
      if (contact.id == id) return contact;
    }
    return null;
  }

  /// Recherche sans tenir compte de la casse dans le nom et le prénom, et
  /// sur les chiffres du téléphone (espaces et ponctuation ignorés).
  List<Contact> chercher(String query) {
    final texte = query.trim().toLowerCase();
    if (texte.isEmpty) return List.of(items);
    final chiffres = normaliserTelephone(texte);
    return items.where((contact) {
      final correspondTexte =
          contact.nomComplet.toLowerCase().contains(texte) ||
          contact.prenom.toLowerCase().contains(texte) ||
          contact.nom.toLowerCase().contains(texte) ||
          contact.telephone.toLowerCase().contains(texte);
      final correspondNumero =
          chiffres.isNotEmpty &&
          normaliserTelephone(contact.telephone).contains(chiffres);
      return correspondTexte || correspondNumero;
    }).toList();
  }

  bool _telephoneExiste(String telephone, {int? saufId}) {
    final numero = normaliserTelephone(telephone);
    return items.any(
      (contact) =>
          contact.id != saufId &&
          normaliserTelephone(contact.telephone) == numero,
    );
  }
}
