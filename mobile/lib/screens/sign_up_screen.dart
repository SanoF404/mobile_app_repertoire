import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../l10n/error_messages.dart';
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

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmation = true;

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _handleSignUp() async {
    final strings = AppLocalizations.of(context)!;
    final email = _email.text.trim();
    final password = _password.text;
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
    if (!email.contains('@') || !email.contains('.')) {
      showSignUpErrorDialog(context, strings.invalidEmail);
      return;
    }
    if (password.length < 8) {
      showSignUpErrorDialog(context, strings.passwordTooShort);
      return;
    }
    if (password != _confirmation.text) {
      showSignUpErrorDialog(context, strings.passwordsMismatch);
      return;
    }
    final model = context.read<ContactsModel>();
    final navigator = Navigator.of(context);
    setState(() => _isLoading = true);
    try {
      await AuthService.signup(email, password);
      model.vider();
      navigator.pushNamedAndRemoveUntil(RouteNames.home, (_) => false);
    } catch (error) {
      if (mounted) showSignUpErrorDialog(context, strings.messageFor(error));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(strings.createAccount),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.navy,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 18),
          child: Column(
            children: [
              const SignUpHeader(),
              const SizedBox(height: 28),
              NeumorphicTextField(
                controller: _firstName,
                hintText: strings.firstName,
                icon: Icons.person_outline,
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 18),
              NeumorphicTextField(
                controller: _lastName,
                hintText: strings.lastName,
                icon: Icons.badge_outlined,
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 18),
              NeumorphicTextField(
                controller: _email,
                hintText: strings.emailAddress,
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                ltr: true,
              ),
              const SizedBox(height: 18),
              NeumorphicTextField(
                controller: _password,
                hintText: strings.password,
                icon: Icons.lock_outline,
                obscureText: _obscurePassword,
                ltr: true,
                onToggleVisibility: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
              ),
              const SizedBox(height: 18),
              NeumorphicTextField(
                controller: _confirmation,
                hintText: strings.confirmPassword,
                icon: Icons.lock_outline,
                obscureText: _obscureConfirmation,
                ltr: true,
                onToggleVisibility: () => setState(
                  () => _obscureConfirmation = !_obscureConfirmation,
                ),
              ),
              const SizedBox(height: 30),
              SignUpSubmitButton(
                isLoading: _isLoading,
                onPressed: _handleSignUp,
              ),
              const SizedBox(height: 12),
              const LoginLink(),
            ],
          ),
        ),
      ),
    );
  }
}
