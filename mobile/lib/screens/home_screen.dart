import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/contacts_model.dart';
import '../routes/route_names.dart';
import '../services/auth_service.dart';
import '../widgets/home/add_contact_button.dart';
import '../widgets/home/contact_count_label.dart';
import '../widgets/home/contact_search_field.dart';
import '../widgets/home/contacts_error_banner.dart';
import '../widgets/home/home_app_bar.dart';
import '../widgets/home/home_content.dart';

/// Écran principal : recherche, liste, suppression par glissement.
/// Il garde seulement l'état de la recherche ; l'affichage est délégué aux
/// widgets de lib/widgets/home.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.canLogout = true});

  /// Faux en mode SQLite local, où il n'y a pas de compte.
  final bool canLogout;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ContactsModel>().charger();
    });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _logout() async {
    final model = context.read<ContactsModel>();
    final navigator = Navigator.of(context);
    await AuthService.logout();
    model.vider();
    navigator.pushNamedAndRemoveUntil(RouteNames.login, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<ContactsModel>();
    final contacts = model.chercher(_search.text);

    return Scaffold(
      appBar: HomeAppBar(canLogout: widget.canLogout, onLogout: _logout),
      floatingActionButton: const AddContactButton(),
      body: Column(
        children: [
          ContactSearchField(
            controller: _search,
            onChanged: (_) => setState(() {}),
          ),
          if (model.items.isNotEmpty) ContactCountLabel(count: contacts.length),
          if (model.loading && model.items.isNotEmpty)
            const LinearProgressIndicator(),
          if (model.error != null && model.items.isNotEmpty)
            ContactsErrorBanner(error: model.error!, onRetry: model.charger),
          Expanded(
            child: HomeContent(
              model: model,
              contacts: contacts,
              isSearching: _search.text.isNotEmpty,
            ),
          ),
        ],
      ),
    );
  }
}
