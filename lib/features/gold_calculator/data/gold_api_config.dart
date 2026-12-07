/// Configure at build time:
///   flutter run --dart-define=GOLD_API_KEY=xxxx                      (development, direct)
///   flutter build apk --dart-define=GOLD_API_BASE_URL=https://<your-worker>/api/v1   (release, via proxy)
class GoldApiConfig {
  final String baseUrl, apiKey;
  const GoldApiConfig({required this.baseUrl, required this.apiKey});

  static const fromEnv = GoldApiConfig(
    baseUrl: String.fromEnvironment('GOLD_API_BASE_URL', defaultValue: 'https://goldapi.dev/api/v1'),
    apiKey: String.fromEnvironment('GOLD_API_KEY'),
  );

  bool get isDirect => baseUrl.contains('goldapi.dev');
}
