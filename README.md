# Yazılım Öğrenme Uygulaması — Backend

Spring Boot 4.1.2, Java 17+, Spring Data JPA, PostgreSQL, Spring Security JWT ve Maven Wrapper kullanır.

## Çalıştırma

- PostgreSQL'de `ytakip_db` veritabanı oluşturun.
- `.env.example` dosyasını `.env` olarak kopyalayıp yerel değerleri doldurun. Spring Boot bu dosyayı başlangıçta yükler. En az 32 byte `JWT_SECRET` ve Türkçe uyumlu `PDF_FONT_PATH` gereklidir.
- `./mvnw spring-boot:run`
- API sözleşmesi: [docs/api-contract.md](docs/api-contract.md)
- Veri modeli: [docs/veritabani-modeli.md](docs/veritabani-modeli.md)
- Kurulum: [docs/kurulum.md](docs/kurulum.md)

## İlk sürümde bulunanlar

JWT ile kayıt/giriş, BCrypt parola hash'i, herkese açık alan kataloğu, başlangıç öğrenme yolları, kullanıcıya özel konu ilerlemesi, ilerleme yüzdesi ve güncel yol haritasını PDF olarak indirme.

Başlangıç öğrenme yolları `BaslangicIcerigi` üzerinden yüklenir. Ek modül içerikleri `IcerikTohumlayici` ve `GitBaslangicIcerigi` üzerinden eklenir. Uygulama mobil istemci içermez; Flutter uygulaması henüz oluşturulmamıştır.

## Ek öğrenme modülleri

Algoritma/veri yapısı kataloğu, pratik görevler, yazılım terimleri ve adım anlatımlı simülasyon metinleri, konu bazlı mülakat soruları ve OOP proje önerileri başlangıçta yüklenir. Proje önerileri genel katalogdur; `/api/my-projects` kayıtları ise JWT kullanıcısına özel tutulur. Algoritma kodları uygulama içinde çalıştırılmaz ve gerçek kod değerlendirmesi yapılmaz.

Profil tercihleri, ana sayfa özeti, kullanıcıya özel Git ders ilerlemesi, konuya göre filtrelenebilir kaynak kataloğu ve yapılandırılabilir AI koçu da API kapsamındadır. AI sağlayıcı anahtarı/modeli tanımlanmadan endpoint gerçek yanıt üretmez.

Kariyer yollarının sıralaması ve kaynak yaklaşımı için [öğrenme yolu notlarına](docs/ogrenme-yollari.md) bakın. Backend, Frontend, Android, React, Java, Python, Yapay Zekâ/Makine Öğrenmesi ve Veri Mühendisliği rotaları sunulur; uygulama başlarken konu sırası güncellenir ve kullanıcı ilerlemesi korunur.

Öğrenme profili eğitim aşamasını (meslek lisesi, üniversite hazırlık ve 1–4. sınıf, mezun veya diğer) isteğe bağlı saklar; bu değer teknik öğrenme seviyesinden ayrıdır. Veri Analistliği rotası Excel/SQL ve Python değişkenlerinden başlayıp istatistik, görselleştirme, BI ve portföy projelerine ilerler. AI/ML rotası Python/SQL/EDA temellerinden klasik ML, derin öğrenme, CV/NLP, LLM/RAG, fine-tuning ve MLOps'a ilerler. Uygulama kodu/SQL çalıştırmaz; öğrenme ve proje adımları kullanıcının ilerlemesini takip eder.
