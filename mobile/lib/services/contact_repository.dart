// Importe le modèle Contact pour pouvoir utiliser le type Contact
// dans les méthodes du dépôt et dans la classe ContactPage.
import '../models/contact.dart';

/// Définit le contrat que doivent respecter les dépôts de contacts.
///
/// ContactsModel dépend uniquement de cette interface.
/// Les deux implémentations possibles sont :
/// - SQLiteRepository : stockage local dans SQLite.
/// - RestRepository : communication avec l'API FastAPI.
///
/// Cette abstraction permet de changer la source de données
/// sans modifier la logique principale de gestion des contacts.
abstract interface class ContactRepository {
  /// Récupère une page de contacts selon les paramètres fournis.
  ///
  /// limit : nombre maximum de contacts à récupérer.
  /// offset : position à partir de laquelle commencer la récupération.
  /// query : texte utilisé pour filtrer les contacts.
  ///
  /// Retourne un Future<ContactPage>, car la récupération
  /// des données peut prendre du temps.
  Future<ContactPage> lister({
    required int limit,
    required int offset,
    required String query,
  });

  /// Ajoute un contact dans la source de données.
  ///
  /// Retourne le contact enregistré, éventuellement avec son identifiant.
  Future<Contact> ajouter(Contact contact);

  /// Modifie un contact existant.
  ///
  /// Retourne le contact après sa modification.
  Future<Contact> modifier(Contact contact);

  /// Supprime un contact à partir de son identifiant.
  ///
  /// Future<void> signifie que l'opération est asynchrone
  /// et qu'elle ne retourne aucune donnée.
  Future<void> supprimer(int id);
}

/// Représente une page de résultats de contacts.
///
/// Cette classe regroupe :
/// - la liste des contacts récupérés pour la page actuelle ;
/// - le nombre total de contacts correspondant à la recherche.
class ContactPage {
  /// Constructeur constant : les deux paramètres sont obligatoires.
  const ContactPage({required this.contacts, required this.totalCount});

  /// Liste des contacts récupérés dans la page actuelle.
  final List<Contact> contacts;

  /// Nombre total de contacts correspondant aux critères de recherche,
  /// indépendamment du nombre de contacts récupérés dans cette page.
  final int totalCount;
}
