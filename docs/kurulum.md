# Backend kurulumu

Gereksinimler: Java 17+, Maven Wrapper, PostgreSQL.

1. `ytakip_db` isimli PostgreSQL veritabanı oluştur.
2. `.env.example` dosyasını `.env` olarak kopyalayıp `DB_URL`, `DB_USERNAME`, `DB_PASSWORD`, `JWT_SECRET` ve `PDF_FONT_PATH` değerlerini yerel ortamına göre doldur. Spring Boot proje kökündeki `.env` dosyasını yükler. `JWT_SECRET` en az 32 UTF-8 byte olmalıdır. `PDF_FONT_PATH`, Türkçe karakterleri destekleyen TTF/OTF dosyasını göstermelidir.
3. Yeni/boş veritabanında Flyway, `src/main/resources/db/migration` altındaki sürümlü SQL dosyalarını uygulama açılışında çalıştırır. Geliştirme için `./mvnw spring-boot:run` çalıştır.
4. Testler için `./mvnw test` çalıştır.

## Mevcut veritabanını Flyway'e alma

Uygulamanın daha önce kullandığı ve Hibernate tarafından oluşturulmuş veritabanlarında tablolar zaten bulunduğu için, ilk açılıştan önce yedek alın ve mevcut şemanın entity'lerle uyumlu olduğunu doğrulayın. Sonra yalnızca bu mevcut veritabanına bağlanan çalışma ortamında `FLYWAY_BASELINE_ON_MIGRATE=true` ile uygulamayı bir kez başlatın. Flyway mevcut şemayı V1 olarak kaydeder ve V2'yi çalıştırır. Başarılı açılıştan sonra ayarı tekrar `false` yapın. Bu adım mevcut verileri silmez; yine de yedek almadan uygulamayın.

Yeni/boş veritabanında baseline ayarını açmayın: Flyway V1 ve V2'yi baştan uygular. Dağıtımda `JPA_DDL_AUTO=validate` kullanın; şema değişikliklerini yeni `V3__...sql`, `V4__...sql` dosyalarıyla yönetin. Eski migration dosyalarını değiştirmeyin.

Varsayılan veritabanı bağlantısı yerel geliştirme içindir. Dağıtımda gizli değerleri ortam değişkeni veya secret manager ile ver; `JPA_DDL_AUTO=validate` kullanıp şemayı migration ile yönet.

PDFBox Apache License 2.0 lisanslıdır. Font lisansı seçilen fonta bağlıdır; dağıtımda kullanma hakkı olan font seçilmelidir. Uygulama işletim sistemi fontunu PDF içine gömer.

AI koçunu açmak için `AI_API_KEY` ve sağlayıcının desteklediği `AI_MODEL` değerini tanımlayın. OpenAI uyumlu farklı servis için `AI_BASE_URL` belirtilebilir. Ayarlar yoksa AI endpoint'i isteği sahte yanıtla karşılamaz ve 503 döndürür.

Dağıtım ortamında `.env` dosyası kullanmak yerine `JWT_SECRET` ve `DB_PASSWORD` değerlerini secret manager veya güvenli ortam değişkenlerinden ver. `.env` dosyası `.gitignore` içindedir ve repoya eklenmemelidir.
