String normalizeBikeId(String value) => value.trim().toUpperCase();
String? validateBikeId(String? value) {
  final id = normalizeBikeId(value ?? '');
  if (!RegExp(r'^[A-Z0-9][A-Z0-9_-]{0,63}$').hasMatch(id)) {
    return 'Use 1–64 letters, numbers, hyphens or underscores. Start with a letter or number.';
  }
  return null;
}
