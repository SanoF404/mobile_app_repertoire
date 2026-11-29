import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../l10n/error_messages.dart';
import '../models/contact_validator.dart';
import '../models/password_validator.dart';
import '../providers/contacts_model.dart';
import '../routes/route_names.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/auth/login_link.dart';
import '../widgets/auth/sign_up_error_dialog.dart';
import '../widgets/auth/sign_up_header.dart';
import '../widgets/auth/sign_up_submit_button.dart';
import '../widgets/common/neumorphic_text_field.dart';

/// Création de compte : l'API renvoie directement un jeton JWT. L'écran garde
/// les champs et la validation ; l'affichage est délégué aux widgets de
/// lib/widgets/auth.
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  // Crée l'état associé à l'écran d'inscription.
  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

// Contient les champs, les états et la logique d'inscription.
class _SignUpScreenState extends State<SignUpScreen> {
  // Contrôleur du champ prénom.
  final _firstName = TextEditingController();

  // Contrôleur du champ nom.
  final _lastName = TextEditingController();

  // Contrôleur du champ adresse e-mail.
  final _email = TextEditingController();

  // Contrôleur du champ mot de passe.
  final _password = TextEditingController();

  // Contrôleur du champ de confirmation du mot de passe.
  final _confirmation = TextEditingController();

  // Indique si une requête d'inscription est en cours.
  bool _isLoading = false;

  // Détermine si le mot de passe doit être masqué.
  bool _obscurePassword = true;

  // Détermine si la confirmation du mot de passe doit être masquée.
  bool _obscureConfirmation = true;

  // Libère les ressources des cinq contrôleurs lorsque l'écran est détruit.
  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  // Gère toutes les étapes de validation et d'inscription.
  Future<void> _handleSignUp() async {
    // Récupère les messages traduits dans la langue actuelle.
    final strings = AppLocalizations.of(context)!;

    // Récupère l'e-mail sans les espaces au début et à la fin.
    final email = _email.text.trim();

    // Récupère le mot de passe sans supprimer ses espaces.
    final password = _password.text;

    // Vérifie que les cinq champs contiennent une valeur.
    if ([
      _firstName.text.trim(),
      _lastName.text.trim(),
      email,
      password,
      _confirmation.text,
    ].any((value) => value.isEmpty)) {
      showSignUpErrorDialog(context, strings.fillAllFields);
      return;
    }

    // Vérifie que le prénom et le nom ne dépassent pas la longueur maximale.
    // runes.length compte les points de code Unicode.
    if (_firstName.text.trim().runes.length > maxContactNameLength ||
        _lastName.text.trim().runes.length > maxContactNameLength) {
      showSignUpErrorDialog(context, strings.nameTooLong);
      return;
    }

    // Effectue une vérification simple du format de l'adresse e-mail.
    if (!email.contains('@') || !email.contains('.')) {
      showSignUpErrorDialog(context, strings.invalidEmail);
      return;
    }

    // Vérifie la longueur et la validité Unicode du nouveau mot de passe.
    final passwordIssue = validateNewPassword(password);

    // Si une erreur est détectée, sélectionne le message correspondant.
    if (passwordIssue != null) {
      final message = switch (passwordIssue) {
        PasswordValidationIssue.tooShort => strings.passwordTooShort,
        PasswordValidationIssue.tooLong => strings.passwordTooLong,
        PasswordValidationIssue.invalidUnicode =>
          strings.passwordInvalidUnicode,
      };

      // Affiche l'erreur et arrête le processus d'inscription.
      showSignUpErrorDialog(context, message);
      return;
    }

    // Vérifie que les deux mots de passe sont identiques.
    if (password != _confirmation.text) {
      showSignUpErrorDialog(context, strings.passwordsMismatch);
      return;
    }

    // Récupère le modèle des contacts sans écouter ses changements.
    final model = context.read<ContactsModel>();

    // Récupère le navigateur pour effectuer la redirection après inscription.
    final navigator = Navigator.of(context);

    // Active l'état de chargement.
    setState(() => _isLoading = true);

    try {
      // Envoie les informations de création du compte à l'API.
      // AuthService gère la requête et le stockage du JWT reçu.
      await AuthService.signup(
        email,
        password,
        prenom: _firstName.text.trim(),
        nom: _lastName.text.trim(),
      );

      // Vide les anciennes données de contacts présentes en mémoire.
      model.vider();

      // Ouvre l'écran principal et supprime les anciennes routes.
      navigator.pushNamedAndRemoveUntil(RouteNames.home, (_) => false);
    } catch (error) {
      // Affiche une erreur traduite si l'inscription échoue.
      // mounted vérifie que l'écran existe toujours.
      if (mounted) showSignUpErrorDialog(context, strings.messageFor(error));
    } finally {
      // Désactive le chargement, même si une erreur est survenue.
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Récupère les textes traduits.
    final strings = AppLocalizations.of(context)!;

    return Scaffold(
      // Barre supérieure avec le titre de création de compte.
      appBar: AppBar(
        title: Text(strings.createAccount),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.navy,
        elevation: 0,
      ),

      // Évite que le contenu passe sous les éléments système du téléphone.
      body: SafeArea(
        // Autorise le défilement si le formulaire dépasse la hauteur disponible.
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 18),

          // Organise verticalement les composants du formulaire.
          child: Column(
            children: [
              // En-tête de l'écran d'inscription.
              const SignUpHeader(),

              const SizedBox(height: 28),

              // Champ de saisie du prénom.
              NeumorphicTextField(
                controller: _firstName,
                hintText: strings.firstName,
                icon: Icons.person_outline,
                textCapitalization: TextCapitalization.words,
              ),

              const SizedBox(height: 18),

              // Champ de saisie du nom.
              NeumorphicTextField(
                controller: _lastName,
                hintText: strings.lastName,
                icon: Icons.badge_outlined,
                textCapitalization: TextCapitalization.words,
              ),

              const SizedBox(height: 18),

              // Champ de saisie de l'adresse e-mail.
              NeumorphicTextField(
                controller: _email,
                hintText: strings.emailAddress,
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                ltr: true,
              ),

              const SizedBox(height: 18),

              // Champ de saisie du mot de passe.
              NeumorphicTextField(
                controller: _password,
                hintText: strings.password,
                icon: Icons.lock_outline,
                obscureText: _obscurePassword,
                ltr: true,

                // Inverse la visibilité du premier mot de passe.
                onToggleVisibility: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
              ),

              const SizedBox(height: 18),

              // Champ de confirmation du mot de passe.
              NeumorphicTextField(
                controller: _confirmation,
                hintText: strings.confirmPassword,
                icon: Icons.lock_outline,
                obscureText: _obscureConfirmation,
                ltr: true,

                // Inverse indépendamment la visibilité de la confirmation.
                onToggleVisibility: () => setState(
                  () => _obscureConfirmation = !_obscureConfirmation,
                ),
              ),

              const SizedBox(height: 30),

              // Bouton qui déclenche le processus d'inscription.
              SignUpSubmitButton(
                isLoading: _isLoading,
                onPressed: _handleSignUp,
              ),

              const SizedBox(height: 12),

              // Lien permettant de revenir à l'écran de connexion.
              const LoginLink(),
            ],
          ),
        ),
      ),
    );
  }
}
