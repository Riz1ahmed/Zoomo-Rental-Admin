class BikeException implements Exception {
  final String message;
  const BikeException(this.message);
  @override
  String toString() => message;
}
