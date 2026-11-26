import 'package:flutter/material.dart';

import '../models/contact.dart';

/// Pastille ronde avec l'initiale du prénom (liste et détail).
class ContactAvatar extends StatelessWidget {
  const ContactAvatar({
    super.key,
    required this.contact,
    this.radius,
    this.fontSize,
  });

  final Contact contact;
  final double? radius;
  final double? fontSize;

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: radius,
    child: Text(
      contact.prenom.isEmpty ? '?' : contact.prenom[0].toUpperCase(),
      style: fontSize == null ? null : TextStyle(fontSize: fontSize),
    ),
  );
}
