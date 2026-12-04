# CodeAtlas Mobil (`codeatlas_mobile`)

CodeAtlas, yazılım öğrenme ve gelişim takip platformudur. Bu depo platformun Flutter
arayüzüdür. Backend (Spring Boot, AI koçu uçları dahil) ayrı depodadır: `DevCompass`.
Uygulama yalnızca backend'in REST API'sine bağlanır; veritabanına veya AI sağlayıcısına
doğrudan erişmez ve AI anahtarı içermez.

**Durum:** karşılama, giriş/kayıt, Ana Sayfa, Keşfet (arama, alan detayı, alan
seçimi), Yol Haritalarım (liste, zaman çizelgesi, PDF indirme), konu detayı ve konu
tamamlama, profil özeti ve çıkış hazır. AI Koçu "Yakında" yer tutucusudur.

PDF indirme için backend'de `PDF_FONT_PATH` ayarlı olmalıdır; dosya İndirilenler
klasörüne kaydedilir.

## Backend adresi

Tek tanım yeri [`lib/config/api_config.dart`](lib/config/api_config.dart) dosyasıdır.
Varsayılan `http://localhost:8081`; `--dart-define=API_BASE_URL=...` ile değiştirilir.
Android emülatöründe `http://10.0.2.2:8081` verilmelidir.

## Çalıştırma (Windows)

Bir kez yapılacak hazırlık:

1. Windows **Geliştirici Modu** açık olmalı (`start ms-settings:developers`).
2. **Visual Studio 2022** içinde "Desktop development with C++" iş yükü ve
   "C++ ATL" bileşeni kurulu olmalı. `flutter doctor` ile kontrol edin.

Backend 8081'de çalışırken:

```powershell
flutter pub get
flutter run -d windows
```

Backend'de CORS ayarı olmadığı için web hedefinde (`-d chrome`) API istekleri engellenir.
Android release derlemesinden önce ana `AndroidManifest.xml` dosyasına `INTERNET` izni
eklenmelidir.

## Kontrol

```powershell
flutter analyze
flutter test
```

Testler sahte sunucu kullanır; backend'in çalışması gerekmez.

## Yapı

```
lib/
  config/        backend adresi
  core/          theme, network, router, widgets
  features/      <özellik>/data ve <özellik>/presentation
```

Tasarım kuralları: [`docs/TASARIM.md`](docs/TASARIM.md). Yazı tipi Roboto
(Apache 2.0, lisans: `assets/fonts/roboto_license.txt`).
