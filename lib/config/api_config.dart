/// Backend taban adresi. Uygulamada adresin tanımlandığı tek yer burasıdır.
///
/// `--dart-define=API_BASE_URL=...` ile değiştirilir.
/// Android emülatöründe bilgisayara `http://10.0.2.2:8081` adresiyle ulaşılır.
const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://localhost:8081',
);
