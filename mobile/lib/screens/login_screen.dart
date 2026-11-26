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

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _hidePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _signIn() async {
    final strings = AppLocalizations.of(context)!;
    final email = _email.text.trim();
    if (email.isEmpty || _password.text.isEmpty) {
      _showMessage(strings.fillBothFields);
      return;
    }
    if (!email.contains('@') || !email.contains('.')) {
      _showMessage(strings.invalidEmail);
      return;
    }
    final model = context.read<ContactsModel>();
    final navigator = Navigator.of(context);
    setState(() => _isLoading = true);
    try {
      await AuthService.login(email, _password.text);
      model.vider();
      navigator.pushNamedAndRemoveUntil(RouteNames.home, (_) => false);
    } catch (error) {
      if (mounted) _showMessage(strings.messageFor(error));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 34),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AuthLanguageButton(),
                  const SizedBox(height: 10),
                  const BrandHeader(),
                  const SizedBox(height: 34),
                  const DirectoryIllustration(),
                  const SizedBox(height: 36),
                  const WelcomeHeading(),
                  const SizedBox(height: 38),
                  NeumorphicTextField(
                    controller: _email,
                    hintText: strings.emailAddress,
                    icon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    ltr: true,
                  ),
                  const SizedBox(height: 28),
                  NeumorphicTextField(
                    controller: _password,
                    hintText: strings.password,
                    icon: Icons.lock_outline,
                    obscureText: _hidePassword,
                    ltr: true,
                    onToggleVisibility: () =>
                        setState(() => _hidePassword = !_hidePassword),
                  ),
                  const SizedBox(height: 38),
                  Center(
                    child: NeumorphicSubmitButton(
                      label: strings.signIn,
                      isLoading: _isLoading,
                      onPressed: _signIn,
                    ),
                  ),
                  const SizedBox(height: 30),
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
