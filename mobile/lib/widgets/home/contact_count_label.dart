import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// Nombre de contacts affichés (pluriel géré en français et en arabe).
class ContactCountLabel extends StatelessWidget {
  const ContactCountLabel({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(start: 16, end: 16),
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: Text(
        AppLocalizations.of(context)!.contactCount(count),
        style: Theme.of(context).textTheme.bodySmall,
      ),
    ),
  );
}
