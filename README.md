# CodeAtlas Mobil (`codeatlas_mobile`)

CodeAtlas, yazılım öğrenme ve gelişim takip platformudur. Bu depo platformun Flutter
arayüzüdür. Backend (Spring Boot, AI koçu dahil) ayrı depodadır: `DevCompass`.
Uygulama yalnızca backend'in REST API'sine bağlanır; veritabanına veya AI sağlayıcısına
doğrudan erişmez ve AI anahtarı içermez.

**Durum:** Flutter başlangıç iskeleti. Ekranlar ve API bağlantısı henüz yazılmadı.

## Backend adresi

Adres [`lib/config/api_config.dart`](lib/config/api_config.dart) içindeki `apiBaseUrl`
sabitinden okunur. Kod değiştirmeden `--dart-define=API_BASE_URL=...` ile ayarlanır.

| Çalıştığı yer | Adres |
|---|---|
| Android emülatörü (varsayılan) | `http://10.0.2.2:8080` |
| iOS simülatörü, Windows, Chrome | `http://localhost:8080` |
| Gerçek telefon (aynı ağda) | `http://<bilgisayarın-IP-adresi>:8080` |
| Üretim | `https://...` |

Notlar:

- Backend'de CORS ayarı yoktur; Chrome (Flutter Web) hedefinde API istekleri engellenir.
- Android release derlemesinde ağ erişimi için `android/app/src/main/AndroidManifest.xml`
  dosyasına `INTERNET` izni eklenmelidir.

## Çalıştırma

Gereksinim: Flutter 3.44 veya uyumlu sürüm. Backend'i çalıştırma adımları `DevCompass`
deposundadır.

```powershell
flutter pub get
flutter devices
flutter run                                   # Android emülatörü, varsayılan adres
flutter run -d windows --dart-define=API_BASE_URL=http://localhost:8080
flutter run --dart-define=API_BASE_URL=http://192.168.1.20:8080   # gerçek telefon
```

Kontrol ve derleme:

```powershell
flutter analyze
flutter test
flutter build apk --dart-define=API_BASE_URL=https://api.ornek.com
```
