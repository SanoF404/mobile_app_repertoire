import '../models/contact.dart';

/// Contrat des dépôts de contacts. ContactsModel ne dépend que de lui :
/// SQLite (local) et REST (FastAPI) sont interchangeables.
abstract interface class ContactRepository {
  Future<List<Contact>> lister();
  Future<Contact> ajouter(Contact contact);
  Future<Contact> modifier(Contact contact);
  Future<void> supprimer(int id);
}
