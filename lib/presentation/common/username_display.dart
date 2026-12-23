import 'package:flutter/material.dart';

import 'rental_design.dart';

String usernameDisplay(String username) {
  final name = username.trim().replaceFirst(RegExp(r'^@+'), '');
  return name.isEmpty ? '' : '@$name';
}

const usernameTextStyle = TextStyle(
  color: RentalDesign.muted,
  fontSize: 12,
  fontWeight: FontWeight.w400,
  fontStyle: FontStyle.italic,
);

/// Structured identity keeps the person's name separate from their username.
class RiderIdentity {
  final String name;
  final String username;
  final bool deleted;
  const RiderIdentity(this.name, this.username, {this.deleted = false});

  String get handle => usernameDisplay(username);
  String get label => [
    if (name.isNotEmpty) name,
    if (handle.isNotEmpty) handle,
    if (deleted) '(deleted rider)',
  ].join(' ');
}

class RiderIdentityText extends StatelessWidget {
  final RiderIdentity identity;
  final String prefix;
  final TextStyle? style;
  final int? maxLines;
  const RiderIdentityText({
    super.key,
    required this.identity,
    this.prefix = '',
    this.style,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      style: style,
      children: [
        if (prefix.isNotEmpty) TextSpan(text: prefix),
        if (identity.name.isNotEmpty) TextSpan(text: identity.name),
        if (identity.handle.isNotEmpty)
          TextSpan(
            text: '${identity.name.isNotEmpty ? ' ' : ''}${identity.handle}',
            style: usernameTextStyle,
          ),
        if (identity.deleted) const TextSpan(text: ' (deleted rider)'),
      ],
    ),
    maxLines: maxLines,
    overflow: maxLines == null ? null : TextOverflow.ellipsis,
  );
}
