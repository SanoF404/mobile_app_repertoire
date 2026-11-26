import 'package:flutter_test/flutter_test.dart';
import 'package:repertoire_app/models/contact.dart';
import 'package:repertoire_app/providers/contacts_model.dart';
import 'package:repertoire_app/services/exceptions.dart';

import 'helpers.dart';

/// Dépôt dont la suppression échoue (réseau coupé au mauvais moment).
class _DeleteFails extends MemoryRepository {
  @override
  Future<void> supprimer(int id) async => throw ServerUnreachableException();
}

void main() {
  test('charger remplit la liste de Contact', () async {
    final model = ContactsModel(MemoryRepository());
    await model.charger();
    expect(model.items, hasLength(2));
    expect(model.items.first, isA<Contact>());
    expect(model.loading, isFalse);
    expect(model.error, isNull);
  });

  test('chercher ignore la casse et compare les chiffres du téléphone', () async {
    final model = ContactsModel(MemoryRepository());
    await model.charger();
    expect(model.chercher('sAmI').single.prenom, 'Sami');
    expect(model.chercher('22456789').single.prenom, 'Leila');
    expect(model.chercher('zzz'), isEmpty);
    expect(model.chercher('  '), hasLength(2));
  });

  test('ajouter refuse un numéro déjà utilisé (comparaison normalisée)', () async {
    final model = ContactsModel(MemoryRepository());
    await model.charger();
    await expectLater(
      model.ajouter(
        const Contact(nom: 'Autre', prenom: 'Sam', telephone: '+98-123-456'),
      ),
      throwsA(isA<DuplicatePhoneException>()),
    );
    expect(model.items, hasLength(2));
  });

  test('ajouter enregistre puis recharge la liste', () async {
    final model = ContactsModel(MemoryRepository());
    await model.charger();
    await model.ajouter(
      const Contact(nom: 'Mejri', prenom: 'Youssef', telephone: '55987654'),
    );
    expect(model.items, hasLength(3));
    expect(model.items.last.id, isNotNull);
  });

  test('modifier accepte de garder son propre numéro', () async {
    final model = ContactsModel(MemoryRepository());
    await model.charger();
    final sami = model.items.first;
    await model.modifier(sami.copyWith(prenom: 'Samir'));
    expect(model.parId(sami.id)!.prenom, 'Samir');
  });

  test('supprimer retire le contact', () async {
    final model = ContactsModel(MemoryRepository());
    await model.charger();
    await model.supprimer(1);
    expect(model.items.map((c) => c.id), [2]);
  });

  test('dépôt en échec : l\'erreur est exposée au lieu de planter', () async {
    final model = ContactsModel(RepoKO());
    await model.charger();
    expect(model.error, isA<ServerUnreachableException>());
    expect(model.items, isEmpty);
    expect(model.loading, isFalse);
  });

  test('supprimer restaure la liste si le dépôt échoue', () async {
    final model = ContactsModel(_DeleteFails());
    await model.charger();
    await expectLater(model.supprimer(1), throwsA(isA<ServerUnreachableException>()));
    expect(model.items, hasLength(2));
  });

  test('vider remet le modèle à zéro', () async {
    final model = ContactsModel(MemoryRepository());
    await model.charger();
    model.vider();
    expect(model.items, isEmpty);
  });
}
