import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../l10n/error_messages.dart';
import '../providers/contacts_model.dart';
import '../routes/route_names.dart';
import '../services/auth_service.dart';
import '../widgets/auth/auth_language_button.dart';
import '../widgets/auth/brand_header.dart';
import '../widgets/auth/directory_illustration.dart';
import '../widgets/auth/neumorphic_submit_button.dart';
import '../widgets/auth/sign_up_link.dart';
import '../widgets/auth/welcome_heading.dart';
import '../widgets/common/neumorphic_text_field.dart';

/// Écran de connexion Peopleo : l'API renvoie un jeton JWT, stocké de façon
/// sécurisée par AuthService. L'écran garde les champs et la validation ;
/// l'affichage est délégué aux widgets de lib/widgets/auth.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  // Crée l'état associé à cet écran.
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

// Contient les données et les méthodes qui peuvent évoluer pendant la connexion.
class _LoginScreenState extends State<LoginScreen> {
  // Contrôleur permettant de récupérer le texte saisi dans le champ e-mail.
  final _email = TextEditingController();

  // Contrôleur permettant de récupérer le mot de passe saisi.
  final _password = TextEditingController();

  // Indique si le mot de passe est masqué.
  bool _hidePassword = true;

  // Indique si une requête de connexion est en cours.
  bool _isLoading = false;

  // Libère les ressources des contrôleurs lorsque l'écran est détruit.
  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  // Affiche un message temporaire en bas de l'écran.
  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // Gère le processus de connexion de l'utilisateur.
  Future<void> _signIn() async {
    // Récupère les textes traduits dans la langue actuelle.
    final strings = AppLocalizations.of(context)!;

    // Récupère l'e-mail saisi et supprime les espaces au début et à la fin.
    final email = _email.text.trim();

    // Vérifie que les deux champs sont renseignés.
    if (email.isEmpty || _password.text.isEmpty) {
      _showMessage(strings.fillBothFields);
      return;
    }

    // Vérification simple du format de l'adresse e-mail.
    if (!email.contains('@') || !email.contains('.')) {
      _showMessage(strings.invalidEmail);
      return;
    }

    // Récupère le modèle des contacts sans s'abonner à ses changements.
    final model = context.read<ContactsModel>();

    // Récupère le navigateur pour effectuer la navigation après la connexion.
    final navigator = Navigator.of(context);

    // Active l'état de chargement et provoque la reconstruction de l'écran.
    setState(() => _isLoading = true);

    try {
      // Envoie les identifiants à l'API via le service d'authentification.
      // Si la connexion réussit, AuthService stocke le jeton JWT.
      await AuthService.login(email, _password.text);

      // Vide les anciennes données de contacts présentes en mémoire.
      model.vider();

      // Ouvre l'écran principal et supprime les anciennes routes de navigation.
      navigator.pushNamedAndRemoveUntil(RouteNames.home, (_) => false);
    } catch (error) {
      // Si une erreur survient, vérifie que l'écran existe encore
      // avant d'afficher le message traduit.
      if (mounted) _showMessage(strings.messageFor(error));
    } finally {
      // Désactive l'indicateur de chargement si l'écran existe toujours.
      // Cette instruction est exécutée même si une exception est levée.
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Récupère les textes traduits pour l'interface.
    final strings = AppLocalizations.of(context)!;

    return Scaffold(
      // Évite que le contenu soit placé sous la barre système du téléphone.
      body: SafeArea(
        // Permet de connaître la hauteur disponible pour organiser le contenu.
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            // Définit une marge horizontale de 34 pixels logiques.
            padding: const EdgeInsets.symmetric(horizontal: 34),

            // Garantit une hauteur minimale correspondant à l'espace disponible.
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),

              // Organise verticalement les composants de connexion.
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Bouton permettant de changer la langue de l'application.
                  const AuthLanguageButton(),

                  const SizedBox(height: 10),

                  // Logo et nom de l'application.
                  const BrandHeader(),

                  const SizedBox(height: 34),

                  // Illustration décorative du répertoire.
                  const DirectoryIllustration(),

                  const SizedBox(height: 36),

                  // Titre de bienvenue.
                  const WelcomeHeading(),

                  const SizedBox(height: 38),

                  // Champ de saisie de l'adresse e-mail.
                  NeumorphicTextField(
                    controller: _email,
                    hintText: strings.emailAddress,
                    icon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    ltr: true,
                  ),

                  const SizedBox(height: 28),

                  // Champ de saisie du mot de passe.
                  NeumorphicTextField(
                    controller: _password,
                    hintText: strings.password,
                    icon: Icons.lock_outline,
                    obscureText: _hidePassword,
                    ltr: true,

                    // Inverse l'état de visibilité du mot de passe.
                    onToggleVisibility: () =>
                        setState(() => _hidePassword = !_hidePassword),
                  ),

                  const SizedBox(height: 38),

                  // Bouton de connexion avec indicateur de chargement.
                  Center(
                    child: NeumorphicSubmitButton(
                      label: strings.signIn,
                      isLoading: _isLoading,
                      onPressed: _signIn,
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Lien permettant d'accéder à l'écran d'inscription.
                  const Center(child: SignUpLink()),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
