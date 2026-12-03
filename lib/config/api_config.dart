/// Backend taban adresi.
///
/// Derleme sırasında `--dart-define=API_BASE_URL=...` ile değiştirilir.
/// Varsayılan değer, Android emülatöründen bilgisayardaki backend'e erişir.
const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://10.0.2.2:8080',
);
