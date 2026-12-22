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
);
