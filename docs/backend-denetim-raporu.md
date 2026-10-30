# Yazılım Öğrenme Uygulaması

## Backend Denetim Raporu

**Tarih:** 30 Ekim 2026  
**Kapsam:** Spring Boot backend ve PostgreSQL entegrasyonu. Flutter kullanıcı arayüzü bu denetimin dışındadır.

## Genel durum

Backend'in çekirdek akışları çalışır durumdadır; ancak proje ana promptundaki tüm işlevler henüz tamamlanmamıştır. Yol haritası içeriklerinin derinliği ve seviyeye göre kişiselleştirilmesi başlıca eksiklerdir.

## Tamamlanan backend özellikleri

- E-posta ve parola ile kayıt/giriş, BCrypt parola hash'i ve JWT doğrulaması.
- Yerel PostgreSQL bağlantısı: `ytakip_db`. Geliştirme parolası ve JWT anahtarı Git'e eklenmeyen `.env` dosyasından yüklenir.
- Öğrenme alanları ve başlangıç yol haritaları; kullanıcı profili, tercihleri ve konu ilerlemesi.
- Ortak konuların alanlar arasında tekrar sayılmaması için kullanıcı bazlı ilerleme kaydı.
- Algoritma ve veri yapısı içerikleri ile Java, Python ve C++ örnekleri; kod çalıştırılmadığı açıkça belirtilir.
- Yazılım terimleri, adım adım simülasyon metinleri, mülakat soruları ve örnek cevaplar.
- Git/GitHub dersleri ve kullanıcıya özel ders ilerlemesi.
- Kullanıcıya özel projeler, proje adımları ve notlar; sahiplik kontrolleri.
- SQL eğitim senaryoları ve cevap kaydı. Kullanıcı SQL'i uygulama veritabanında çalıştırılmaz.
- İsteğe bağlı AI koçu endpoint'leri. Sağlayıcı ayarı yoksa sahte cevap yerine `503` döner.
- Güncel kullanıcı ilerlemesini içeren PDF yol haritası ve tümü/kalan/tamamlanan/tek konu seçenekleri.
- API, veritabanı ve kurulum belgeleri.

## Eksik veya kısmi backend özellikleri

### Kişiselleştirilmiş öğrenme yolu

Kullanıcı seviyesi ve hedefi profilde saklanıyor; ancak seçilen alana göre seviye ve hedefi dikkate alan ayrı bir yol haritası üretilmiyor. Alan başına başlangıç içeriği kısa; bazı alanlarda ortak Git konusu dâhil yaklaşık beş konu bulunuyor.

### Konular arası öğrenme döngüsü

Konu kayıtlarında alıştırma, proje ve kaynak alanları var; fakat her yol haritası konusu, kendi yapılandırılmış alıştırmalarına, proje adımlarına, kaynak bağlantılarına ve mülakat sorularına tam olarak bağlanmış değil. Konu anlatımı → alıştırma → proje adımı → değerlendirme akışı tamamlanmalı.

### İçerik kapsamı

Algoritma, veri yapıları, diller ve alan yol haritaları istenen genişlikte değil. Başlangıç algoritma alıştırmalarının sayısı sınırlı. OOP proje önerileri mevcut olsa da Java/Python/C++ için seviyelere ayrılmış, adımları ve testleriyle tam bir OOP öğrenme yolu bulunmuyor.

### Ana sayfa önerisi

Dashboard ilerleme, sıradaki konu ve kaynak önerileri veriyor. Kullanıcıya özel AI çalışma önerisi dashboard cevabında henüz bulunmuyor.

### PDF ayrıntıları

PDF yol haritası oluşturulabiliyor; ancak konuya bağlı proje adımları ve kaynak URL'leri yapılandırılmış biçimde eklenmiyor. Güvenilir tahmin üretilecek veri olmadığından çalışma süresi gösterilmiyor. Mobilde indirme konumu, önizleme ve paylaşım akışı UI kapsamındadır ve bu projede yoktur.

### Veritabanı sürümleme

Geliştirme ayarında Hibernate `ddl-auto=update` kullanılıyor. Üretim veritabanı şeması için Flyway veya Liquibase migration'ları henüz eklenmemiştir.

### Güvenli değerlendirme ve AI sağlayıcısı

Kod çalıştırma/değerlendirme ve SQL sorgusu çalıştırma altyapısı yoktur. Bu nedenle çözümler yalnızca kullanıcı beyanı olarak saklanır; uygulama veritabanında sorgu çalıştırılmaz. Canlı AI sağlayıcı çağrısı için `AI_API_KEY` ve `AI_MODEL` tanımlanmalıdır; sağlayıcıyla canlı bağlantı bu denetimde doğrulanmadı.

## Doğrulama durumu

- Temiz derleme ve otomatik testler: **15 test başarılı, hata yok.**
- PostgreSQL: uygulama yerel veritabanına bağlanarak başarıyla başlatıldı.
- AI sağlayıcı testi: anahtar/model olmadığı için canlı çağrı doğrulanmadı.
- Flutter Android/iOS indirme, önizleme ve paylaşım testleri: UI kapsam dışında olduğu için yapılmadı.

## Sonraki uygulama güncellemesi

- Beş öğrenme alanının başlangıç rotalarına orta/ileri seviye konular eklendi; yeni konuların ön koşul, uygulama görevi ve proje adımı metinleri konuya özel hale getirildi.
- `GET /api/topics/{konuId}/learning-cycle` eklendi. Konu ayrıntısı, ilgili kaynaklar, proje önerileri ve mülakat sorularını bir araya getirir; katalogda eşleşen proje yoksa konuya özel mini proje ve test senaryoları sunar.
- Dashboard cevabına profil seviyesi ve haftalık süreye göre kişisel çalışma önerisi eklendi.
- PDF'ye eşleşen kaynak URL'leri ile konu/seviye uyumlu proje adımları eklendi.
- Uygulama kaynakları `./mvnw -q -DskipTests compile` ile derlendi; bu güncellemede testler çalıştırılmadı.

Flyway/Liquibase şema sürümlemesi bu güncellemede eklenmedi; güvenli dağıtım için her tabloyu kapsayan başlangıç şeması ve mevcut veritabanı için baseline ayrıca hazırlanmalıdır. Kod/SQL çalıştırma altyapısı eklenmedi, kullanıcı yanıtları metin olarak saklanıyor. Dashboard önerisi kural tabanlıdır; canlı AI bağlantısı sağlayıcı anahtarı ve model yapılandırması ister. PDF indirme, önizleme ve paylaşımın mobil arayüz akışı backend deposunun kapsamı dışındadır.

## Önerilen sonraki işler

1. Migration altyapısı ekleyip mevcut şemayı migration'lara taşımak.
2. Alan ve seviye bazlı yol haritalarını genişletmek; ön koşul ilişkilerini yapılandırılmış hâle getirmek.
3. Konu, alıştırma, proje adımı, kaynak ve mülakat sorusu ilişkilerini kurmak; öğrenme döngüsünü API üzerinden tamamlamak.
4. Algoritma, OOP ve diğer alanların konu/alıştırma kataloglarını gereksinim kapsamına yaklaştırmak.
5. Kişiselleştirilmiş öneri akışını ve PDF'ye yapılandırılmış kaynak/proje ayrıntılarını eklemek.
6. Flutter arayüzü tamamlandığında Android ve iOS dosya indirme/paylaşma akışlarını uçtan uca test etmek.
