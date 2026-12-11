# CodeAtlas uçtan uca testler (Playwright)

Testler **gerçek backend'e** karşı çalışır.

## Gerekenler

- Node.js 20+ ve npm
- Flutter (`flutter` komutu PATH'te olmalı; arayüz testleri web derlemesi yapar)
- Backend `http://localhost:8081` adresinde açık (DevCompass: `./mvnw spring-boot:run`)
- PDF testi için backend'de `PDF_FONT_PATH` ayarlı olmalı

Backend kapalıysa testler başlamadan "Backend'e ulaşılamıyor" hatası verir.
Farklı adres için: `API_BASE_URL` ortam değişkeni.

## Kurulum (bir kez)

```powershell
cd e2e
npm install
npx playwright install chromium
```

## Çalıştırma

| Komut | Ne yapar |
|---|---|
| `npm run test:api` | Yalnızca API testleri (derleme gerekmez) |
| `npm run test:ui` | Flutter web'i derler (birkaç dakika), arayüz testini koşar |
| `npm test` | Derler, hepsini koşar |
| `npm run typecheck` | TypeScript tip denetimi |

Rapor: `npx playwright show-report`. Arayüz testinin her adımının ekran görüntüsü
rapora eklidir ve `test-results/` altında durur.

## Güvenlik notu: `--disable-web-security`

Backend'de CORS ayarı yoktur; tarayıcıdan farklı porttaki API'ye istek engellenir.
Bu yüzden **yalnızca arayüz testinin açtığı** Playwright Chromium penceresi
`--disable-web-security` ile başlatılır (`playwright.config.ts`).

- Günlük kullandığın tarayıcıyı bu bayrakla açma.
- Uygulamanın web olarak yayınlanabileceği anlamına gelmez; web yayını için
  backend'de CORS ayarı gerekir.
- Hedef platform Windows'tur; web derlemesi yalnızca test içindir.

## Test derlemesi

`npm run build:web`, uygulamayı `build/e2e-web` klasörüne
`--dart-define=E2E=true` ile derler. Bu ayar web'de erişilebilirlik ağacını
(semantics) açar; Playwright ekranı bu ağaçtan okur. Windows derlemesini etkilemez.

## Test verisi

Her test `e2e-…@example.com` biçiminde yeni bir kullanıcı oluşturur. Backend'de
hesap silme ucu olmadığı için bu kayıtlar veritabanında kalır; testleri yalnızca
geliştirme veritabanına karşı çalıştır.
