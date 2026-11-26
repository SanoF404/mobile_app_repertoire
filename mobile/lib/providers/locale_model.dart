import 'package:flutter/material.dart';

/// Langue de l'interface : français ou arabe (mise en page inversée en RTL).
class LocaleModel extends ChangeNotifier {
  Locale locale = const Locale('fr');

  void toggle() {
    locale = locale.languageCode == 'fr'
        ? const Locale('ar')
        : const Locale('fr');
    notifyListeners();
  }
}
