import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart';

import 'package:repertoire_app/l10n/app_localizations.dart';
import 'package:repertoire_app/l10n/error_messages.dart';
import 'package:repertoire_app/models/contact_validator.dart';
import 'package:repertoire_app/services/exceptions.dart';

void main() {
  test('les codes API donnent des messages français localisés', () async {
    final strings = await AppLocalizations.delegate.load(const Locale('fr'));
    expect(
      strings.messageFor(
        ApiException('French backend text', code: 'invalid_credentials'),
      ),
      'Adresse e-mail ou mot de passe incorrect.',
    );
  });

  test('les codes API donnent des messages arabes localisés', () async {
    final strings = await AppLocalizations.delegate.load(const Locale('ar'));
    expect(
      strings.messageFor(
        ApiException('French backend text', code: 'invalid_credentials'),
      ),
      'البريد الإلكتروني أو كلمة المرور غير صحيحة.',
    );
  });

  test('les erreurs de validation API sont localisées', () async {
    final strings = await AppLocalizations.delegate.load(const Locale('fr'));
    expect(
      strings.messageFor(ApiException('backend detail', code: 'invalid_input')),
      strings.invalidInput,
    );
  });

  test('new contact and response errors have localized messages', () async {
    final french = await AppLocalizations.delegate.load(const Locale('fr'));
    expect(
      french.messageFor(
        InvalidContactException(ContactValidationIssue.nameTooLong),
      ),
      french.nameTooLong,
    );
    expect(
      french.messageFor(InvalidApiResponseException()),
      french.invalidResponse,
    );

    final arabic = await AppLocalizations.delegate.load(const Locale('ar'));
    expect(
      arabic.messageFor(InvalidApiResponseException()),
      arabic.invalidResponse,
    );
  });
}
