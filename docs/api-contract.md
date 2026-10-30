# Backend API sözleşmesi

Tüm JSON cevapları `basari`, `mesaj`, `veri` alanlarını taşır. PDF uç noktası ham `application/pdf` dosyası döndürür. Kimlik doğrulamalı isteklerde `Authorization: Bearer <token>` kullanılır.

## Kayıt ve giriş

`POST /api/auth/register` — 201

```json
{"ad":"Ada","eposta":"ada@example.com","sifre":"guclu-sifre-123"}
```

`POST /api/auth/login` — 200. Başarılı sonuçta `veri.token`, `veri.tokenTuru` ve güvenli kullanıcı özeti döner. Parola veya hash cevapta bulunmaz.

## Öğrenme alanları ve yol haritası

`GET /api/areas` — herkese açık alan listesi. Her kayıt `kategori` alanı taşır; Java ve Python kayıtları `Programlama Dilleri` kategorisinde, React kaydı `Frontend Geliştirme` kategorisindedir. Yanıttaki `sira` alanına göre Android Geliştirme 1., Backend Geliştirme 2., Frontend Geliştirme 3. sıradadır. Konular da alan içinde ön koşula göre sıralanır.

`GET /api/roadmaps/{alanId}` — Bearer token gerekir. Kullanıcının gerçek konu ilerlemesi ve alan bilgilerini döndürür. Konuların tamamlanmamış olması varsayılan durumdur.

`PUT /api/progress/topics/{konuId}` — Bearer token gerekir.

```json
{"tamamlandi":true}
```

Aynı kullanıcı ve konu için tek ilerleme kaydı güncellenir.

`GET /api/roadmaps/{alanId}/pdf?kapsam=hepsi` — Bearer token gerekir. `kapsam` değerleri `hepsi`, `kalan`, `tamamlanan`, `konu` olabilir. `konu` filtresi ayrıca `konuId` alır. Güncel yol haritasını kullanıcının kendi ilerlemesiyle PDF olarak üretir ve `Content-Disposition: attachment` ile indirir. `PDF_FONT_PATH` ile Türkçe karakter destekleyen TTF/OTF yazı tipi verilmelidir. Genel ilerleme özeti filtrelenmiş PDF'de de alanın tamamı üzerinden hesaplanır.

## Hata cevapları

JSON hata biçimi `{"basari":false,"mesaj":"...","veri":null}`. Doğrulama hatalarında `veri` alanı alan adı/hata mesajı eşlemesidir. Beklenen kodlar: 400 doğrulama, 401 oturum, 404 bulunamayan kaynak, 409 yinelenen e-posta.

## Algoritmalar ve veri yapıları

- `GET /api/algorithms/topics?dil=Java&kategori=Diziler&seviye=Başlangıç`
- `GET /api/algorithms/languages` — C++, Python, Java, JavaScript ve C seçenekleri.
- `GET /api/algorithms/exercises?konuId=1` — çözüm varsayılan olarak gizlidir. Kullanıcı çözümünü görmek istediğinde `cozumGoster=true` ekleyebilir.
- `POST /api/algorithms/exercises/{id}/attempts` — `{"cevap":"...", "tamamlandi":false}` denemesini hesaba kaydeder. Kod çalıştırılmaz ve otomatik değerlendirme yapılmaz.
- `GET /api/me/exercise-results` — oturum açan kullanıcının son cevapları ve deneme sayıları.

Konu cevapları çalışma mantığı, örnek, zaman ve alan karmaşıklığını içerir. İçerik değerlendirme/çalıştırma altyapısı sunmaz; çözümler ve test senaryoları öğretici metin olarak gösterilir.

## Yazılım terimleri

`GET /api/terms?kategori=Performans&alan=Backend&seviye=Orta`

Terim cevapları tanım, benzetme, teknik açıklama, örnek, kullanım, yaygın yanlış anlama, alıştırma ve adım adım simülasyon metni taşır.

## Mülakat

`GET /api/interview-questions/languages` programlama dili menüsü için soru kataloğunda içerik bulunan dilleri döndürür. Dil seçildikten sonra:

`GET /api/interview-questions?alan=Backend&teknoloji=Java&konu=OOP&seviye=Başlangıç&soruTuru=Kavramsal`

Örneğin Python soruları için `GET /api/interview-questions?alan=Programlama%20Dilleri&teknoloji=Python` çağrılır.
React soruları için `GET /api/interview-questions?alan=Frontend&teknoloji=React` çağrılır.
Spring soruları için `GET /api/interview-questions?alan=Backend&teknoloji=Spring` çağrılır.

Örnek cevap varsayılan olarak gizlidir. Kullanıcı istediğinde `cevapGoster=true` ile cevap yaklaşımını isteyebilir.

JWT ile `POST /api/interview-questions/{id}/answers` cevap kaydeder; `GET /api/me/interview-answers` yalnızca kullanıcının kendi cevap geçmişini verir.

## Projeler

`GET /api/projects?alan=OOP&seviye=Başlangıç` herkese açık proje fikirlerini listeler. Önerilerde sınıf tasarımı, geliştirme adımları ve test senaryoları bulunur.

JWT gerekir:

- `GET /api/my-projects`
- `POST /api/my-projects` — `ad`, `alan`, `seviye`, isteğe bağlı açıklama/teknoloji/hedef/GitHub URL ve `durum` (`PLANLANIYOR`, `DEVAM_EDIYOR`, `TAMAMLANDI`).
- `PUT /api/my-projects/{id}`
- `DELETE /api/my-projects/{id}`
- `GET|POST /api/my-projects/{id}/steps`
- `PATCH /api/my-projects/{id}/steps/{adimId}?tamamlandi=true`
- `GET|POST /api/my-projects/{id}/notes`
- `DELETE /api/my-projects/{id}/notes/{notId}`

Başka kullanıcıya ait proje istekleri 404 döner; proje kimliğinin varlığını açığa çıkarmaz.

## Git ve GitHub eğitimi

JWT gerekir. `GET /api/git/lessons` kullanıcının ders listesini, komut açıklamalarını, sıradaki uygulama görevini ve kişisel tamamlanma durumunu verir. `PUT /api/git/lessons/{dersId}/progress?tamamlandi=true` kullanıcının durumunu günceller. Dersler `git init` ve `git clone` ile başlar; branch, merge conflict, push/pull ve GitHub Pull Request görevlerine ilerler.

## Kaynaklar

`GET /api/resources?alan=Backend&teknoloji=Java&seviye=Başlangıç` resmî dokümantasyon başta olmak üzere konu ve seviye etiketli kaynakları döndürür. Başlangıç kataloğu Git, GitHub, Java, Python, C++, Flutter, Spring Boot, PostgreSQL ve MDN bağlantılarını içerir.

## AI koçu

`POST /api/ai/coach`, `/api/ai/study-plan` ve `/api/ai/prompt-review` JWT ile korunur. OpenAI uyumlu Chat Completions servisine backend üzerinden istek gönderir. `AI_API_KEY` ve `AI_MODEL` tanımlı değilse sahte cevap üretmeden `503` döner. Bağlantı zaman aşımı 5 saniye, yanıt bekleme sınırı 30 saniyedir. AI kullanma becerisi dersleri `GET /api/terms?kategori=AI Kullanımı` ve güvenlik dersi `kategori=AI Güvenliği` ile alınabilir.

## Profil ve ana sayfa

- `GET /api/users/me` kullanıcı profilini döndürür.
- `PUT /api/users/me/preferences` ile `{ "seviye":"Başlangıç", "egitimAsamasi":"UNIVERSITE_1", "hedef":"İş bulmak", "aktifAlanId":1, "haftalikDakika":300 }` tercihleri güncellenir. `egitimAsamasi` isteğe bağlıdır; `MESLEK_LISESI`, `UNIVERSITE_HAZIRLIK`, `UNIVERSITE_1`–`UNIVERSITE_4`, `MEZUN`, `DIGER` değerlerini alır. Öğrenme seviyesi ile eğitim aşaması ayrı tutulur.
- Tercih isteğinde ayrıca isteğe bağlı `bildigiDiller` ve `oncekiKonular` listeleri gönderilebilir.
- `GET /api/dashboard` seçili alan, gerçek ilerleme yüzdesi, tamamlanan/toplam konular, son çalışılan ve sıradaki konu, devam eden proje sayısı ve seçili alana uyan en fazla dört önerilen kaynağı döndürür. Alan seçilmemişse konu yüzdesi 0, toplam konu 0 ve önerilen kaynaklar boş liste olur.
- `GET /api/topics/{konuId}` kişiye özel tamamlanma bilgisiyle konu detayını; `GET /api/progress` ortak konu anahtarlarına göre tekrar sayılmamış genel ilerlemeyi döndürür.
- `GET /api/topics/{konuId}/learning-cycle` JWT ile konu ayrıntısını, ilişkili algoritma alıştırmalarını, eşleşen kaynakları, konuya bağlı proje önerilerini ve ilgili mülakat sorularını birleştirir. Katalogda konuya özel proje bulunmazsa konu içeriğinden mini proje ve kontrol senaryoları üretir. Çözüm ve örnek mülakat cevapları bu akışta gizlidir.
- AI çalışma planı isteğinde isteğe bağlı `egitimAsamasi` gönderilebilir; modelin açıklama ve plan temposunu kullanıcının eğitim bağlamına göre uyarlamak için isteme eklenir.
- Dashboard cevabındaki `kisiselCalismaOnerisi`, profil seviyesi, haftalık çalışma süresi, bilinen ilk programlama dili ve sıradaki tamamlanmamış konudan oluşturulur; AI sağlayıcısına istek göndermez.
- PDF yol haritası, konu metinlerine ek olarak eşleşen kaynak URL'lerini ve alan/seviye/konu ile uyuşan yapılandırılmış proje adımlarını içerir.

## SQL öğrenme ve senaryolar

- `GET /api/sql/scenarios` örnek şema ve açıklamaları verir.
- `GET /api/sql/scenarios/{id}/exercises` problem, beklenen kolonlar, ipucu ve test notlarını getirir; örnek çözüm varsayılan olarak gizlidir. `cozumGoster=true` ile açılır.
- JWT ile `POST /api/sql/exercises/{id}/answers` gövdesindeki `{ "sorgu":"SELECT ..." }` metnini kullanıcı hesabına kaydeder; `GET /api/sql/my-answers` kendi yanıtlarını döndürür.

SQL ifadeleri hiçbir endpoint'te çalıştırılmaz. Eğitim ortamı yalnızca şema ve cevap metnini saklar; uygulamanın PostgreSQL veritabanına sorgu göndermez.
