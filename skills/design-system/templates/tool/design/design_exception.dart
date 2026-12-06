/// A problem with the design files that the person running the command has to fix.
class DesignException implements Exception {
  const DesignException(this.message);

  final String message;
}
