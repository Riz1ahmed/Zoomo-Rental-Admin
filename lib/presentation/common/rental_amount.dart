/// Display existing numeric monetary values as euros without changing stored
/// amounts, precision, input text or pre-existing currency notation.
String formatEuroAmount(String amount) {
  final value = amount.trim();
  if (RegExp(r'^[-+]?\d+(?:[.,]\d+)?$').hasMatch(value)) return '€$value';
  return amount;
}
