/// Build-time environment configuration for the DrDoctor client.
///
/// Override the API host at build/run time using:
/// `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5147`
abstract final class AppConfig {
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:5147',
  );

  /// Resolves a relative API media path (such as `/api/plans/{id}/thumbnail`)
  /// against [apiBaseUrl]. Returns null if [path] is null or blank.
  static String? resolveMediaUrl(String? path) {
    if (path == null) return null;
    final trimmed = path.trim();
    if (trimmed.isEmpty) return null;
    final parsed = Uri.tryParse(trimmed);
    if (parsed != null && parsed.hasScheme) {
      return trimmed;
    }
    final base = Uri.parse(apiBaseUrl);
    return base.resolve(trimmed).toString();
  }
}
