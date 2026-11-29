import 'package:flutter/material.dart';

/// Gère la langue de l'interface :
/// français ou arabe.
/// Le passage à l'arabe permet également d'utiliser
/// une mise en page adaptée à l'écriture de droite à gauche (RTL).
class LocaleModel extends ChangeNotifier {
  /// Langue utilisée au démarrage de l'application.
  /// Par défaut, l'application démarre en français.
  Locale locale = const Locale('fr');

  /// Permet de basculer entre le français et l'arabe.
  void toggle() {
    // Si la langue actuelle est le français, passe à l'arabe.
    // Sinon, revient au français.
    locale = locale.languageCode == 'fr'
        ? const Locale('ar')
        : const Locale('fr');

    // Informe les widgets abonnés que la langue a changé.
    // MaterialApp peut ainsi actualiser l'interface.
    notifyListeners();
  }
}
