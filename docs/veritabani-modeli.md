# Veritabanı modeli

- `kullanicilar`: UUID kimlik, normalize edilmiş benzersiz e-posta, BCrypt parola hash'i, ad ve isteğe bağlı seviye/hedef.
- `ogrenme_alanlari`: tekrar kullanılabilir alan kataloğu.
- `konular`: alana sıralı bağlı konu içeriği; açıklama, seviye, ön koşul, alıştırma, proje ve kaynak alanları.
- `kullanici_ilerlemeleri`: kullanıcı-konu tekilliği olan tamamlanma kaydı. Alan değişikliği ilerlemeyi silmez. İlerleme oranı mevcut alandaki gerçek konu ve tamamlanma sayısından hesaplanır.
  - `konu_anahtari` konu başlığından Türkçe karakterleri normalize ederek türetilir. Aynı başlık farklı yol haritalarında aynı anahtara çözülür; kullanıcı başına tek ilerleme satırı tutulur.

Uygulama başlangıcında temel beş alan ve kısa başlangıç yol haritaları eklenir. Hibernate şemayı varsayılan geliştirme ayarında günceller; dağıtım için migration aracı ve üretim şema politikası ayrıca tanımlanmalıdır.

Ek öğrenme tabloları:

- `algoritma_konulari`, `algoritma_alistirmalari`: dil/kategori/seviye bilgisi, çözüm mantığı, örnek, kısıt, ipucu, test senaryosu ve karmaşıklık.
- `yazilim_terimleri`: kategori ve filtre alanlarıyla tanım, benzetme, teknik anlatım, kod örneği, alıştırma ve simülasyon adımları.
- `mulakat_sorulari`: alan/teknoloji/konu/seviye/tür filtreleri, beklenti ve örnek cevap.
- `proje_onerileri`: kullanıcı projelerinden ayrı, ortak OOP ve alan proje kataloğu.
- `kullanici_projeleri`, `proje_adimlari`: kullanıcıya ait özel proje ve adımları. Servis sorguları her işlemde sahip kullanıcı kimliğiyle sınırlandırılır; sahip olmayan kişiye kayıt bulunamadı cevabı verilir.
- `git_dersleri` ortak komut ve uygulama görevlerini; `kullanici_git_ilerlemeleri` kullanıcıya özel ders durumlarını saklar.
- `ogrenme_kaynaklari` URL tekilliği olan dış kaynak kataloğudur. Başlangıç bağlantıları resmî proje dokümantasyonlarına gider.
- `kullanici_alistirma_sonuclari`, `mulakat_cevaplari` ve `kullanici_proje_notlari` deneme/cevap/not verilerini kullanıcı ve sahip olunan proje bağlamında tutar. Alıştırma kodu çalıştırılmaz; tamamlandı durumu kullanıcının kendi beyanıdır.
- `kullanici_programlama_dilleri` ve `kullanici_onceki_konular` başlangıç profili listelerini saklar.
- `sql_senaryolari`, `sql_alistirmalari` ve `kullanici_sql_cevaplari` eğitim şemalarını, soruları ve kullanıcı yanıt metinlerini tutar. Sorgu değerlendirme/çalıştırma yoktur.
