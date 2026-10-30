package com.aleyna.yazilimtakipmobil.service;

import com.aleyna.yazilimtakipmobil.entity.*;
import com.aleyna.yazilimtakipmobil.repository.*;
import java.util.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

@Component
public class IcerikTohumlayici implements CommandLineRunner {
  @Autowired private AlgoritmaKonusuRepository algoritmalar;
  @Autowired private AlgoritmaAlistirmasiRepository alistirmalar;
  @Autowired private YazilimTerimiRepository terimler;
  @Autowired private MulakatSorusuRepository mulakatlar;
  @Autowired private ProjeOnerisiRepository projeler;

  @Override
  @Transactional
  public void run(String... args) {
    algoritmalariEkle();
    terimleriEkle();
    mulakatlariEkle();
    projeleriEkle();
  }

  private AlgoritmaKonusu konu(
      String baslik,
      String kategori,
      String dil,
      String seviye,
      String aciklama,
      String mantik,
      String ornek,
      String zaman,
      String alan) {
    return algoritmalar.findAll().stream()
        .filter(k -> k.getBaslik().equals(baslik) && k.getProgramlamaDili().equals(dil))
        .findFirst()
        .orElseGet(
            () ->
                algoritmalar.save(
                    new AlgoritmaKonusu(
                        baslik, kategori, dil, seviye, aciklama, mantik, ornek, zaman, alan)));
  }

  private void algoritmalariEkle() {
    AlgoritmaKonusu arama =
        konu(
            "Binary Search",
            "Arama",
            "Ortak",
            "Başlangıç",
            "Sıralı koleksiyonda aranan değerin yerini her adımda arama aralığını yarıya indirerek bulur.",
            "Orta indeksi hesapla; hedef daha küçükse sol yarıya, büyükse sağ yarıya geç. Eşitse indeksi döndür.",
            "[1, 4, 7, 9, 12] içinde 9 aranır: orta 7, sağ yarıda 9 bulunur.",
            "O(log n)",
            "O(1)");
    AlgoritmaKonusu yigin =
        konu(
            "Stack (Yığın)",
            "Veri Yapısı",
            "Ortak",
            "Başlangıç",
            "Son giren elemanın ilk çıktığı LIFO veri yapısıdır.",
            "push üstten ekler, pop üstten çıkarır, peek üst elemanı gösterir.",
            "Tarayıcı geri al: son ziyaret edilen sayfa önce çıkarılır.",
            "push/pop O(1)",
            "O(n)");
    AlgoritmaKonusu ikiToplam =
        konu(
            "İki Sayının Toplamı",
            "Diziler",
            "Ortak",
            "Başlangıç",
            "Bir dizide toplamı hedef sayıya eşit iki farklı elemanın indekslerini bul.",
            "Hash map'te daha önce görülen sayıların indeksini tut. Her sayı için hedef eksi sayı tamamlayıcısını ara.",
            "[2, 7, 11, 15], hedef 9 → [0, 1].",
            "O(n)",
            "O(n)");
    konu(
        "Big O Gösterimi",
        "Analiz",
        "Ortak",
        "Başlangıç",
        "Girdi büyüdükçe çalışma süresinin veya bellek ihtiyacının nasıl arttığını yaklaşık biçimde anlatır.",
        "Sabit çarpanları ve düşük dereceli terimleri çıkar; en hızlı büyüyen terime odaklan.",
        "Tek döngü O(n), iç içe iki n döngüsü O(n²).",
        "O(1), O(log n), O(n), O(n log n), O(n²)",
        "Algoritmaya bağlı");
    konu(
        "Diziler ve İki Pointer",
        "Diziler",
        "Ortak",
        "Orta",
        "İki indeks kullanarak sıralı dizilerde çift arama veya aralığı daraltma yöntemidir.",
        "Pointer'ları uygun uçlardan başlat; koşula göre birini hareket ettir.",
        "Sıralı dizide hedef toplam ararken soldaki ve sağdaki değerin toplamını karşılaştır.",
        "Çoğu örnekte O(n)",
        "O(1)");
    konu(
        "Queue (Kuyruk)",
        "Veri Yapısı",
        "Ortak",
        "Başlangıç",
        "İlk giren elemanın ilk çıktığı FIFO veri yapısıdır.",
        "Sona ekle, baştan çıkar. İşlerin geliş sırasını korur.",
        "Yazıcı kuyruğunda ilk gönderilen belge önce basılır.",
        "enqueue/dequeue O(1)",
        "O(n)");
    konu(
        "Hash Map",
        "Veri Yapısı",
        "Ortak",
        "Orta",
        "Anahtar değer eşlemesi üzerinden ortalama sabit zamanda erişim sağlayan yapıdır.",
        "Anahtar hash fonksiyonuyla kovaya gider; çakışmalar veri yapısına göre çözülür.",
        "Kelime sayacı: kelimeyi anahtar, tekrar sayısını değer tut.",
        "Ortalama O(1), kötü O(n)",
        "O(n)");
    konu(
        "Merge Sort",
        "Sıralama",
        "Ortak",
        "Orta",
        "Diziyi parçalara ayırıp sıralı parçaları birleştiren böl ve yönet sıralamasıdır.",
        "Diziyi yarıya böl, parçaları sırala, iki sıralı parçayı karşılaştırarak birleştir.",
        "[5, 2, 8, 1] → [1, 2, 5, 8].",
        "O(n log n)",
        "O(n)");
    konu(
        "BFS ve DFS",
        "Graph",
        "Ortak",
        "Orta",
        "Grafı dolaşma yöntemleridir. BFS katman katman; DFS bir dalı derinlemesine gezer.",
        "BFS kuyruk ve ziyaret kümesi; DFS stack veya recursion ve ziyaret kümesi kullanır.",
        "Ağırlıksız grafın en kısa yolunda BFS uygundur.",
        "O(V+E)",
        "O(V)");
    konu(
        "Recursion",
        "Temel Kavramlar",
        "Ortak",
        "Başlangıç",
        "Bir fonksiyonun daha küçük bir alt problem için kendisini çağırmasıdır.",
        "Durdurma koşulu ve problemi küçülten recursive adım gerekir.",
        "Faktöriyel: n=0 ise 1, değilse n*faktöriyel(n-1).",
        "Adım sayısına bağlı",
        "Çağrı yığını O(n) olabilir");
    konu(
        "Dynamic Programming",
        "İleri Algoritmalar",
        "Ortak",
        "İleri",
        "Tekrarlanan alt problemleri kaydedip yeniden hesaplamayı önler.",
        "Durumları tanımla, geçiş bağıntısını yaz, taban durumlarını belirle; memoization veya tabulation uygula.",
        "Fibonacci değerlerini önbelleğe alarak üstel tekrarları azalt.",
        "Probleme bağlı; çoğunlukla alt problem sayısı × geçiş maliyeti",
        "O(alt problem sayısı)");
    AlgoritmaKonusu java =
        konu(
            "Dizi üzerinde dolaşma",
            "Diziler",
            "Java",
            "Başlangıç",
            "Java dizisi sabit boyutludur; ArrayList dinamik boyut sunar.",
            "For döngüsünde indeksi 0'dan uzunluk-1'e kadar ilerlet.",
            "for (int i=0; i<sayi.length; i++) { toplam += sayi[i]; }",
            "O(n)",
            "O(1)");
    konu(
        "Liste üzerinde dolaşma",
        "Diziler",
        "Python",
        "Başlangıç",
        "Python listesi sıralı ve değiştirilebilir koleksiyondur.",
        "For x in liste ile doğrudan değerleri, enumerate ile indeksleri dolaş.",
        "toplam = sum(sayilar)",
        "O(n)",
        "O(1)");
    konu(
        "Vector üzerinde dolaşma",
        "Diziler",
        "C++",
        "Başlangıç",
        "std::vector dinamik boyutlu ve bitişik bellekte tutulan koleksiyondur.",
        "Range-based for değer okur; indeks gerekirse size_t veya iterator kullan.",
        "for (int sayi : sayilar) toplam += sayi;",
        "O(n)",
        "O(1)");
    if (alistirmalar.count() == 0) {
      alistirmalar.save(
          new AlgoritmaAlistirmasi(
              arama,
              "Sıralı listede hedefi bul",
              "Artan sırada sıralanmış tam sayı dizisi ve hedef verilir. Hedefin indeksini, yoksa -1 döndür.",
              "[1,4,7,9,12], hedef=9 → 3; hedef=5 → -1",
              "Dizi sıralıdır; yinelenenler olabilir.",
              "Arama aralığının sol ve sağ sınırlarını takip et.",
              "Orta indeksi hesapla; karşılaştırmaya göre aralığın bir yarısını ele. Döngü bittiğinde hedef yoktur.",
              "Tek eleman; boş dizi; ilk/son eleman; bulunmayan hedef.",
              "Kolay"));
      alistirmalar.save(
          new AlgoritmaAlistirmasi(
              ikiToplam,
              "Hedef toplam indeksleri",
              "Tam sayı dizisinde toplamı hedefe eşit iki farklı elemanın indekslerini bul.",
              "[2,7,11,15], hedef=9 → [0,1]",
              "Aynı indeks iki kere kullanılamaz.",
              "Her sayı için hedef tamamlayıcısını daha önce gördün mü diye sor.",
              "Bir map'te görülen değer-indeks çiftlerini tut; tamamlayıcı varsa sonucu ver.",
              "Çözüm dizinin başında; çözüm sonunda; negatifler; çözüm yok.",
              "Kolay"));
      alistirmalar.save(
          new AlgoritmaAlistirmasi(
              yigin,
              "Parantez dengesi",
              "Yalnızca () karakterlerinden oluşan dizenin parantezlerinin dengeli olup olmadığını belirle.",
              "(()()) → true; (() → false",
              "Girdi 100.000 karaktere kadar olabilir.",
              "Açılan her parantez kapanana kadar eşleşmesini bekler; bir sayaç yeterli olabilir.",
              "Açılışta sayacı artır, kapanışta azalt. Sayaç hiçbir zaman negatif olmamalı ve sonda sıfır olmalı.",
              "Boş metin; yalnızca açılış; erken kapanış; iç içe çiftler.",
              "Kolay"));
    }
  }

  private void terimEkle(
      String ad,
      String kategori,
      String alan,
      String seviye,
      String tanim,
      String benzetme,
      String teknik,
      String kod,
      String kullanim,
      String yanlis,
      String alistirma,
      String simulasyon) {
    if (!terimler.existsByAd(ad))
      terimler.save(
          new YazilimTerimi(
              ad,
              kategori,
              alan,
              seviye,
              tanim,
              benzetme,
              teknik,
              kod,
              kullanim,
              yanlis,
              alistirma,
              simulasyon));
  }

  private void terimleriEkle() {
    terimEkle(
        "HTTP isteği ve yanıtı",
        "İnternet",
        "Backend",
        "Başlangıç",
        "İstemcinin sunucuya kaynak veya işlem talebi göndermesi ve sunucunun durum kodu ile yanıt vermesidir.",
        "Restoranda sipariş (request), mutfağın siparişi hazırlayıp sonucu getirmesi (response).",
        "HTTP; metot, URL, header ve isteğe bağlı body taşır. Yanıtta status code, header ve body bulunur.",
        "GET /api/topics/4 → 200 OK",
        "Mobil uygulama ile REST servisinin iletişiminde.",
        "HTTP tek başına her iletişimde şifreleme sağlamaz; HTTPS TLS kullanır.",
        "Bir konu listesini alma ve yeni konu oluşturma için uygun HTTP metotlarını seç.",
        "1. Flutter GET gönderir. 2. Controller isteği alır. 3. Servis veriyi hazırlar. 4. JSON yanıtı ve 200 kodu döner.");
    terimEkle(
        "REST API",
        "Backend",
        "Backend",
        "Başlangıç",
        "Kaynakları URL ve standart HTTP metotları üzerinden erişilebilir kılan API tasarım yaklaşımıdır.",
        "Kütüphane kataloğundaki kitap numarasıyla belirli kitaba erişmek.",
        "Kaynak odaklı endpoint, HTTP semantiği, uygun durum kodları ve temsil biçimleri kullanır.",
        "GET /api/books/12",
        "Mobil/web istemcilerinin backend ile veri alışverişi.",
        "Her JSON döndüren servis otomatik olarak REST tasarım ilkelerini doğru uyguluyor değildir.",
        "Kitap listeleme, ekleme, güncelleme ve silme endpoint'lerini tasarla.",
        "İstemci → Controller → Service → Repository → PostgreSQL → JSON yanıt.");
    terimEkle(
        "Controller, Service, Repository",
        "Backend Mimarisi",
        "Backend",
        "Başlangıç",
        "HTTP isteğini alan, iş kurallarını çalıştıran ve kalıcı veriye erişen sorumluluk katmanlarıdır.",
        "Garson (Controller), mutfak şefi (Service), erzak kayıt defteri (Repository).",
        "Controller protokol ve DTO'yu yönetir; Service iş mantığını; Repository veri erişimini üstlenir.",
        "Controller → Service → Repository",
        "Bakımı ve test edilmesi kolay Spring uygulamalarında.",
        "Katman isimlerini kullanmak tek başına iyi ayrıştırma garantisi vermez; iş sorumlulukları net olmalı.",
        "E-posta benzersizlik kontrolünü hangi katmana koyacağını açıkla.",
        "İstek katmanları sırasıyla geçer; cevap aynı yol boyunca geri döner.");
    terimEkle(
        "Dependency Injection",
        "Backend Mimarisi",
        "Java",
        "Orta",
        "Bir nesnenin ihtiyaç duyduğu bağımlılıkların dışarıdan sağlanmasıdır.",
        "Bir marangozun kendi testeresini üretmek yerine atölyeden alması.",
        "Spring bean yaşam döngüsünü yönetir; constructor injection bağımlılıkları görünür ve test edilebilir kılar.",
        "public Servis(Repo repo) { this.repo = repo; }",
        "Servisleri gevşek bağlı tasarlama ve mock ile test etme.",
        "Dependency Injection ile Dependency Inversion aynı kavram değildir.",
        "Bir servisin repository bağımlılığını constructor üzerinden almasını göster.",
        "Spring context bean'i oluşturur, repository bean'ini constructor'a verir.");
    terimEkle(
        "Entity ve DTO",
        "Backend Mimarisi",
        "Backend",
        "Orta",
        "Entity veritabanı kalıcılığını, DTO ise API istek/yanıt sözleşmesini temsil eder.",
        "Entity depo rafındaki kayıt; DTO müşteriye sunulan bilgi fişi.",
        "DTO dış sözleşme, validation ve alan seçimi sağlar; entity persistence sağlayıcısına bağlıdır.",
        "KullaniciEntity → KullaniciCevapDTO",
        "Parola hash'ini API yanıtından uzak tutma.",
        "Entity'yi doğrudan JSON döndürmek ilişki döngüsü ve veri sızıntısı doğurabilir.",
        "Şifre alanı olmayan bir kullanıcı cevap DTO'su tasarla.",
        "Controller request DTO alır; servis entity ile çalışır; mapper cevap DTO üretir.");
    terimEkle(
        "Primary key ve Foreign key",
        "Veritabanı",
        "PostgreSQL",
        "Başlangıç",
        "Primary key satırı benzersiz tanımlar; foreign key tablolar arasında geçerli referansı korur.",
        "Kişi kimlik numarası ve siparişin bu numarayı müşteri kaydı olarak göstermesi.",
        "PK unique ve not null; FK hedef tablodaki anahtara referans verir.",
        "siparisler.musteri_id REFERENCES musteriler(id)",
        "İlişkisel veride bütünlük kuralları.",
        "Uygulama kodundaki kontrol tek başına veritabanı foreign key kısıtının yerini almaz.",
        "Sipariş-müşteri ilişkisi için anahtarları belirt.",
        "Sipariş satırı müşteri_id ile eşleşen müşteri satırına bağlanır.");
    terimEkle(
        "Index",
        "Veritabanı Performansı",
        "PostgreSQL",
        "Orta",
        "Sorgularda aranan satırlara daha hızlı erişmeye yardım eden ek veri yapısıdır.",
        "Kitabın sonunda konuya göre sayfa bulma dizini.",
        "Index okuma maliyetini azaltabilir; ek disk alanı ve yazma maliyeti getirir.",
        "CREATE INDEX idx_kullanici_eposta ON kullanicilar(eposta);",
        "Sık filtrelenen veya join yapılan kolonlar.",
        "Her kolona index eklemek her sorguyu hızlandırmaz.",
        "E-posta ile kullanıcı aramasında hangi index yararlı olur?",
        "Indexsiz tarama satırları tek tek inceler; index arama yolunu daraltır.");
    terimEkle(
        "N+1 sorgu problemi",
        "Performans",
        "Backend",
        "Orta",
        "Bir liste sorgusundan sonra listedeki her kayıt için ayrıca ilişkili veri sorgusu çalıştırılmasıdır.",
        "Bir seferde tüm menüyü istemek yerine her yemek için ayrı garsona gitmek.",
        "ORM lazy ilişkileri döngüde okunduğunda çok sayıda ek SELECT oluşabilir.",
        "Kullanıcıları al; her kullanıcı için projelerini ayrı sorgula.",
        "JPA/Hibernate listeleme endpoint'leri.",
        "EAGER yapmak her zaman çözüm değildir; gereksiz veri ve join maliyeti yaratabilir.",
        "100 kullanıcı için toplam sorgu sayısını ölç ve azaltma yaklaşımı öner.",
        "İlk sorgu kullanıcıları getirir; her kullanıcı ilişkiyi isteyince ek sorgu çıkar.");
    terimEkle(
        "Stack ve Heap belleği",
        "Bellek",
        "Java",
        "Orta",
        "Stack metot çağrıları ve yerel değerler; heap çalışma anında oluşturulan nesneler için kullanılan bellek bölgeleridir.",
        "Stack tabakları üst üste koymak, heap büyük depoda etiketli nesneleri tutmak.",
        "Nesne yerleşimi ve bellek yönetimi sanal makineye bağlı ayrıntılardır; referanslar nesnelere erişim sağlar.",
        "Kullanici k = new Kullanici();",
        "Nesne ömrü, çağrı yığını ve kaynak tüketimini anlamada.",
        "Java'da yerel değişkenlerin ve nesnelerin tüm bellek ayrıntıları tek bir basit kuralla açıklanamaz.",
        "Rekürsif çağrı derinleşince hangi risk doğar?",
        "Metot çağrıları stack frame ekler; nesne tahsisleri heap kullanabilir.");
    terimEkle(
        "Cache ve bellek ödünleşimi",
        "Performans",
        "Genel",
        "Orta",
        "Sık gereken veriyi daha hızlı erişilen yerde tutma yaklaşımıdır.",
        "Sık kullandığın kitapları masada tutmak.",
        "Cache gecikmeyi ve kaynak yükünü azaltabilir; geçersizleşme, bellek maliyeti ve tutarlılık yönetimi ister.",
        "Aynı katalog isteğini kısa süre önbelleğe al.",
        "Sık okunan ve kontrollü güncellenen veri.",
        "Cache kullanmak veri her zaman güncel kalır anlamına gelmez.",
        "Kişisel ilerleme verisinde cache invalidation ne zaman gerekir?",
        "İlk istek kaynağa gider, sonraki istek cache'den gelir; değişiklikte cache yenilenir.");
    terimEkle(
        "Aynı işi daha verimli yapmak",
        "Kod İyileştirme",
        "Genel",
        "Orta",
        "Çözümleri hız, bellek, sorgu sayısı, okunabilirlik ve güvenlik ölçütleriyle karşılaştırma pratiğidir.",
        "Aynı yere yürüyüş, bisiklet ve otobüsle gitme seçeneklerini koşula göre seçmek.",
        "Önce doğruluğu koru, darboğazı ölç, uygun veri yapısı ve algoritmayı seç; varsayımsal sayı üretme.",
        "İç içe arama O(n²); HashSet ile üyelik kontrolü ortalama O(n) toplam olabilir.",
        "Büyük liste aramaları, veritabanı ve ağ istekleri.",
        "Daha hızlı asimptotik çözüm her veri boyutunda veya her bakım maliyetinde daha iyi olmayabilir.",
        "İki çözümü zaman, bellek ve okunabilirlik bakımından karşılaştır.",
        "Ölçüm → darboğaz → alternatif → yeniden ölçüm adımları.");
    terimEkle(
        "JWT",
        "Kimlik Doğrulama",
        "Backend",
        "Orta",
        "İmzalanmış claim'leri taşıyan token formatıdır.",
        "Mühürlü kimlik kartı: içerik okunabilir olabilir ama imza değiştirilmediğini doğrular.",
        "İmza token bütünlüğünü doğrular; payload şifreli değildir. Expiration ve issuer doğrulanmalıdır.",
        "Authorization: Bearer eyJ...",
        "Stateless API erişim doğrulaması.",
        "JWT içine parola veya gizli veri koymak güvenli değildir.",
        "Access token'da tutulmaması gereken iki bilgiyi yaz.",
        "Kullanıcı token alır; API imzayı ve süresini kontrol eder; claim üzerinden kimliği tanır.");
  }

  private void soru(
      String baslik,
      String alan,
      String teknoloji,
      String konu,
      String seviye,
      String tur,
      String metin,
      String beklenti,
      String cevap) {
    if (!mulakatlar.existsByBaslikAndAlanAndTeknoloji(baslik, alan, teknoloji))
      mulakatlar.save(
          new MulakatSorusu(baslik, alan, teknoloji, konu, seviye, tur, metin, beklenti, cevap));
  }

  private void mulakatlariEkle() {
    soru(
        "HashMap nasıl çalışır?",
        "Backend",
        "Java",
        "Hash Map",
        "Orta",
        "Kavramsal",
        "Java HashMap'te anahtar-değer erişiminin ana hatları ve çakışmalar nasıl ele alınır?",
        "Hash, bucket, eşitlik/hashCode sözleşmesi ve ortalama/kötü durum karmaşıklığı.",
        "Anahtarın hashCode değeri bucket seçimine yardım eder; equals aynı anahtarı belirler. Çakışmalar bucket içinde çözülür. Ortalama erişim O(1), çakışma ve dağılıma göre kötüleşebilir.");
    soru(
        "Binary search önkoşulu nedir?",
        "Genel",
        "Algoritmalar",
        "Binary Search",
        "Başlangıç",
        "Algoritma",
        "Binary search hangi koşulda doğru çalışır ve karmaşıklığı nedir?",
        "Sıralı aralık, her adımda yarıya indirme ve O(log n) zaman açıklanmalı.",
        "Arama aralığı sıralı olmalıdır. Orta elemanla karşılaştırıp bir yarıyı eler; zaman O(log n), iteratif sürümün ek alanı O(1)'dir.");
    soru(
        "SQL index ödünleşimi nedir?",
        "Backend",
        "PostgreSQL",
        "Index",
        "Orta",
        "SQL",
        "Index sorgu performansını nasıl etkiler ve maliyeti nedir?",
        "Okuma hızını ve disk/yazma maliyetini birlikte değerlendirmeli.",
        "Uygun index filtre ve join okumalarını hızlandırabilir; depolama kullanır ve insert/update/delete işlemlerine bakım maliyeti ekler. Sorgu planıyla ölçmek gerekir.");
    soru(
        "Controller ve Service sorumlulukları",
        "Backend",
        "Spring Boot",
        "Katmanlı Mimari",
        "Başlangıç",
        "Kavramsal",
        "Spring uygulamasında Controller ile Service sorumluluklarını nasıl ayırırsınız?",
        "HTTP/DTO sınırı ve iş kurallarının test edilebilir servis katmanında bulunması.",
        "Controller HTTP isteğini doğrular ve servis çağırır; iş kuralları Service içinde yürür. Repository veri erişiminden sorumludur.");
    soru(
        "JWT payload gizli midir?",
        "Backend",
        "Spring Security",
        "JWT",
        "Orta",
        "Kavramsal",
        "JWT payload'ındaki bilgiler gizli midir, hangi doğrulamalar yapılmalıdır?",
        "Base64URL ile kodlanmanın şifreleme olmadığı, imza ve exp kontrolü.",
        "Payload genellikle okunabilir biçimde kodlanmıştır, gizli değildir. İmza, issuer, audience ihtiyacı ve expiration doğrulanmalı; hassas sır konulmamalıdır.");
    soru(
        "İki toplam çözümünü iyileştir",
        "Algoritmalar",
        "Java",
        "Hash Map",
        "Orta",
        "Algoritma Problemi",
        "Dizide hedef toplamı veren iki farklı indeks bulun. Basit yaklaşım ve daha hızlı yaklaşımın maliyetlerini karşılaştır.",
        "İç içe arama O(n²), hash tabanlı yaklaşım ortalama O(n), ek bellek O(n) tartışılmalı.",
        "Her sayı için tamamlayıcıyı HashMap'te ara; yoksa mevcut sayıyı ekle. Ortalama O(n) zaman ve O(n) ek alan kullanır. Dizi çok küçükse basit çift döngü daha kolay olabilir.");
    soru(
        "N+1 nasıl fark edilir?",
        "Backend",
        "JPA",
        "Performans",
        "Orta",
        "Hata Bulma",
        "Bir liste endpoint'i kayıt sayısı arttıkça çok sayıda SELECT çalıştırıyor. Nasıl teşhis ve çözüm yaklaşımları uygularsınız?",
        "SQL log/istatistik, fetch join/entity graph/projection ve gereksiz EAGER'dan kaçınma.",
        "SQL loglarını veya sorgu metriklerini kayıt sayısıyla karşılaştırırım. Gerekli ilişkiler için projection, fetch join veya EntityGraph seçer; sayfalama ve veri miktarını kontrol ederim.");
    soru(
        "Encapsulation neden kullanılır?",
        "Backend",
        "Java",
        "OOP",
        "Başlangıç",
        "Kavramsal",
        "Encapsulation ne sağlar? Banka hesabı örneğiyle açıklayın.",
        "Durumun doğrudan değişime kapatılması ve kuralların metotlarla uygulanması.",
        "Bakiye private tutulur; para çekme metodu yeterli bakiye ve pozitif miktarı doğrular. Böylece nesne geçerli durumunu korur.");
    javaMulakatSorulariEkle();
    pythonMulakatSorulariEkle();
    reactMulakatSorulariEkle();
    springMulakatSorulariEkle();
  }

  private void javaMulakatSorulariEkle() {
    javaSoru("Java nedir?", "Java Temelleri", "Başlangıç", "Java'yı ve kullanıldığı alanları tanımlayın.", "Genel amaçlı, nesne yönelimli ve JVM'de çalışan dil olduğunu açıklamalı.", "Java genel amaçlı, sınıf tabanlı bir dildir. Bytecode'a derlenir ve JVM üzerinde çalışır; backend, kurumsal uygulamalar ve Android gibi alanlarda kullanılır.");
    javaSoru("Java programlama dilinin özellikleri nelerdir?", "Java Temelleri", "Başlangıç", "Java'nın öne çıkan özelliklerini ve yararlarını açıklayın.", "Tip güvenliği, nesne yönelimi, taşınabilirlik, bellek yönetimi ve ekosistem gibi özellikler belirtilmeli.", "Java statik tip denetimi ve nesne yönelimli tasarım sunar. Bytecode uyumlu JVM'lerde taşınabilir; garbage collector bellek yönetimine yardım eder. Standart kütüphanesi ve eşzamanlılık araçları geniştir.");
    javaSoru("JVM nedir?", "JVM", "Başlangıç", "JVM'in bytecode çalıştırmadaki görevini açıklayın.", "Sınıf yükleme/doğrulama, bytecode çalıştırma ve runtime hizmetlerine değinmeli.", "JVM Java bytecode'unu çalıştıran sanal makinedir. Sınıfları yükleyip doğrular, kodu yorumlayabilir veya JIT ile derleyebilir; garbage collection gibi çalışma zamanı hizmetleri sağlar.");
    javaSoru("Java yüksek performansı nasıl sağlar?", "JVM", "Orta", "Java uygulamalarının performansına katkı veren mekanizmalar nelerdir?", "JIT ve runtime optimizasyonlarını açıklamalı, performansın iş yüküne bağlı olduğunu belirtmeli.", "JVM sık kullanılan kodu JIT ile makine koduna derleyip çalışma anında optimize edebilir. Sonuç donanım, JVM, uygulama ve iş yüküne bağlıdır; Java her koşulda en hızlı dil değildir.");
    javaSoru("Java'da pointer'lar neden kullanılmaz?", "Bellek Yönetimi", "Orta", "Java'nın ham pointer aritmetiği sunmamasının nedenlerini açıklayın.", "Bellek güvenliği ve referans/pointer farkı açıklanmalı.", "Java geliştiriciye ham bellek adresi ve pointer aritmetiği sunmaz. Nesnelere referanslarla erişilir; bu tasarım geçersiz bellek erişimi riskini azaltır ve bellek yönetimini JVM'e bırakır.");
    javaSoru("JIT derleyicisi nedir?", "JVM", "Orta", "JIT'in JVM içindeki rolünü açıklayın.", "Çalışma zamanında sıcak kodu makine koduna çevirmesi ve optimize etmesi belirtilmeli.", "JIT, JVM'in sık kullanılan bytecode bölümlerini çalışma sırasında yerel makine koduna derlemesidir. Çalışma profiline göre optimizasyon yaparak tekrarlanan işlemleri hızlandırabilir.");
    javaSoru("Java IDE'leri nedir?", "Geliştirme Araçları", "Başlangıç", "IDE kavramını ve Java IDE örneklerini açıklayın.", "Kod, derleme/çalıştırma, hata ayıklama ve proje yönetimi özellikleri verilmeli.", "IDE; kod yazma, çalıştırma, derleme ve hata ayıklama araçlarını birleştirir. IntelliJ IDEA, Eclipse ve NetBeans Java için kullanılan örneklerdir. IDE zorunlu değildir.");
    javaSoru("ClassLoader nedir?", "JVM", "Orta", "ClassLoader'ın görevini ve sınıfları yükleme sürecini açıklayın.", "Bytecode'u JVM'e yükleme ve parent delegation yaklaşımı belirtilmeli.", "ClassLoader sınıf bytecode'unu bulup JVM'e yükler. Standart yükleyiciler genellikle önce üst yükleyiciye danışan parent delegation düzenini izler. Farklı yükleyicilerin yüklediği aynı isimli sınıflar JVM'de farklı türler olabilir.");
    javaSoru("JVM, JRE ve JDK arasındaki farklar nelerdir?", "Java Platformu", "Başlangıç", "JVM, JRE ve JDK rollerini karşılaştırın.", "JVM çalıştırma, JRE runtime, JDK geliştirme araçları ilişkisi kurulmalı.", "JVM bytecode'u çalıştırır. JRE terimi JVM ve çalıştırma kütüphanelerini ifade eder. JDK geliştirme araçlarını ve runtime bileşenlerini içerir. Güncel dağıtımlarda JRE her zaman ayrı paketlenmeyebilir.");
    javaSoru("Java platformdan bağımsız mıdır?", "Java Platformu", "Başlangıç", "'Bir kez yaz, her yerde çalıştır' ifadesinin koşullarını açıklayın.", "Bytecode ve uyumlu JVM'ler yanında native bağımlılıklar gibi sınırlar belirtilmeli.", "Bytecode uyumlu JVM bulunan farklı sistemlerde çalışabilir; bu Java'ya taşınabilirlik kazandırır. JVM sürümü, işletim sistemine özgü kütüphaneler ve native bağımlılıklar taşınabilirliği sınırlayabilir.");
    javaSoru("Type casting nedir?", "Tipler", "Başlangıç", "Primitive ve nesne referansları için casting'i örnekleyin.", "Daraltıcı primitive dönüşüm ve referans cast'i ayrıştırılmalı.", "Casting bir değeri başka tipe dönüştürür. `double x = 5.8; int n = (int) x;` dönüşümünde kesir atılır. Uymayan alt sınıf cast'i çalışma anında ClassCastException oluşturabilir.");
    javaSoru("Nesne (object) nedir?", "OOP", "Başlangıç", "Nesneyi sınıf, durum ve davranış ilişkisiyle tanımlayın.", "Nesnenin sınıf örneği olduğu; alan ve metotlarla temsil edildiği söylenmeli.", "Nesne, bir sınıfın çalışma zamanında oluşturulan örneğidir. Alanları durumunu, metotları davranışını tanımlar. Değişkende genellikle nesnenin kendisi değil ona erişen referans bulunur.");
    javaSoru("Java'da sınıf (class) nedir?", "OOP", "Başlangıç", "Sınıfın nesne oluşturmadaki rolünü açıklayın.", "Ortak durum ve davranışı tanımlayan tür/şablon olarak açıklanmalı.", "Sınıf, nesnelerin ortak durumunu ve davranışını tanımlayan bir türdür. Örneğin `Kullanici` ad alanı ve `girisYap` metodu tanımlayabilir; `new Kullanici()` örnek üretir.");
    javaSoru("Statik yöntemler ve değişkenler nelerdir?", "OOP", "Orta", "static üyelerin sınıf ve nesneyle ilişkisini açıklayın.", "Sınıfa ait olma, nesnesiz erişim ve this/instance erişim kısıtı belirtilmeli.", "`static` üye sınıfla ilişkilidir; her nesne için ayrı kopya oluşturulmaz. Statik metot sınıf adıyla çağrılır, `this` kullanamaz ve örnek alanlara doğrudan erişemez.");
    javaSoru("Java constructor nedir?", "OOP", "Başlangıç", "Constructor'ın görevini ve metottan farkını açıklayın.", "Sınıf adı, dönüş tipi olmaması, nesne kurulumu ve varsayılan constructor koşulu doğru olmalı.", "Constructor nesne oluşturulurken başlangıç durumunu kurar; sınıf adıyla aynıdır ve dönüş tipi yazılmaz. Hiç constructor tanımlanmazsa derleyici varsayılan parametresiz constructor sağlar.");
    javaSoru("Java'da Singleton ne demektir?", "Tasarım Kalıpları", "Orta", "Singleton'ın amacını, güvenli uygulamasını ve sakıncalarını açıklayın.", "Tek örnek, thread safety ve global durum/test edilebilirlik maliyeti ele alınmalı.", "Singleton tek bir örnek ve ortak erişim noktası sağlar. Java'da enum veya holder yaklaşımı güvenlidir. Global durum yaratıp test ve bağımlılık yönetimini zorlaştırabileceği için dikkatle kullanılmalıdır.");
    javaSoru("equals() ve == arasındaki fark nedir?", "OOP", "Başlangıç", "Primitive ve nesne karşılaştırmalarında `==` ile `equals()` farkını açıklayın.", "Değer, referans kimliği, mantıksal eşitlik ve hashCode sözleşmesi ayrılmalı.", "Primitive tiplerde `==` değer karşılaştırır. Nesnelerde `==` aynı nesne olup olmadığını, `equals()` mantıksal eşitliği karşılaştırır. equals override edilirse hashCode sözleşmesi de korunmalıdır.");
    javaSoru("Java'da super anahtar kelimesi nedir?", "OOP", "Orta", "super'ın üst sınıf üyelerine ve constructor'ına erişimde kullanımını açıklayın.", "Üst sınıf üyesi ve constructor çağrısı; ilk ifade olma kuralı belirtilmeli.", "`super`, üst sınıfın üyelerine erişir veya `super(...)` ile constructor'ını çağırır. Constructor çağrısı ilk ifade olmalıdır. Açıkça çağrılmazsa uygun parametresiz üst sınıf constructor'ı kullanılır.");
    javaSoru("HashSet, LinkedHashSet ve TreeSet nedir?", "Koleksiyonlar", "Orta", "Üç Set uygulamasını tekillik ve sıralama özellikleriyle karşılaştırın.", "HashSet sırasız, LinkedHashSet ekleme sıralı, TreeSet karşılaştırmaya göre sıralı açıklanmalı.", "Üçü de tekrarsız eleman tutar. HashSet sıra garantisi vermez; LinkedHashSet ekleme sırasını korur; TreeSet doğal sıra veya Comparator'a göre sıralar.");
    javaSoru("HashSet ve TreeSet arasındaki farklar nelerdir?", "Koleksiyonlar", "Orta", "HashSet ve TreeSet'i sıralama, mekanizma ve maliyet açısından karşılaştırın.", "Hash/equals ve ortalama O(1); sıralı ağaç ve O(log n) işlemler belirtilmeli.", "HashSet hashCode/equals kullanır, sıralama garantisi vermez ve temel işlemleri ortalama O(1)'dir. TreeSet karşılaştırmayla sıralı tutar; arama, ekleme ve silme genellikle O(log n)'dir.");
    javaSoru("HashSet, LinkedHashSet ve TreeSet ne zaman kullanılır?", "Koleksiyonlar", "Orta", "Sırasız tekillik, ekleme sırası ve sıralı dolaşma senaryolarında seçim yapın.", "Her koleksiyonu gereksinimle eşleştirmeli ve sıralama maliyetini anmalı.", "Yalnız tekillik ve üyelik kontrolü için HashSet; ekleme sırası gerekiyorsa LinkedHashSet; sıralı dolaşma veya aralık işlemleri gerekiyorsa TreeSet seçerim.");
    javaSoru("Java Reflection nedir?", "JVM", "Orta", "Reflection'ın çalışma anında sınıf ve üyeleri incelemedeki rolünü açıklayın.", "Runtime metadata, framework kullanımı ve kapsülleme/güvenlik/performance maliyeti anılmalı.", "Reflection çalışma anında sınıf bilgilerini, alanları, metotları ve constructor'ları incelemeyi sağlar. Framework'ler bunu dependency injection ve serialization için kullanabilir. Kapsüllemeyi zayıflatabilir ve ek karmaşıklık/maliyet getirebilir.");
    javaSoru("Java'da synchronization nedir?", "Eşzamanlılık", "Orta", "Paylaşılan durum için synchronization'ın sağladıklarını ve çözmediği riskleri anlatın.", "Kritik bölüm, kilit/görünürlük ve deadlock/performance riskleri belirtilmeli.", "Synchronization paylaşılan duruma eşzamanlı erişimi kilitler ve bellek görünürlüğü kurallarını destekler. Deadlock ve performans sorunlarını otomatik çözmez; kilit kapsamı dikkatle tasarlanmalıdır.");
    javaSoru("Java'da break ifadesi nedir?", "Kontrol Akışı", "Başlangıç", "break'in döngü ve switch içindeki etkisini açıklayın.", "En yakın döngü/switch'ten çıkış ve etiketli break anılmalı.", "`break` en yakın döngüden veya switch'ten çıkar. Etiketli break iç içe döngülerde belirli dış döngüyü sonlandırabilir.");
    javaSoru("Java'da continue ifadesi nedir?", "Kontrol Akışı", "Başlangıç", "continue'nin döngü yinelemesine etkisini açıklayın.", "Mevcut yinelemenin kalanını atlayıp sonraki adıma geçmesi söylenmeli.", "`continue` mevcut yinelemenin kalanını atlar ve sonraki yinelemeye geçer. for döngüsünde önce güncelleme ifadesi, ardından koşul çalışır.");
    javaSoru("Sonsuz döngü nedir?", "Kontrol Akışı", "Başlangıç", "Sonsuz döngünün oluşma nedenini, geçerli kullanımını ve riskini açıklayın.", "Koşulun sonlanmaması, kasıtlı olay döngüsü ve kaynak tüketimi belirtilmeli.", "Döngü koşulu hiç false olmazsa sonsuz döngü oluşur. Olay döngülerinde kontrollü biçimde kullanılabilir; yanlışlıkla oluştuğunda CPU tüketebilir. Koşul güncellenmeli ve çıkış yolu düşünülmelidir.");
    javaSoru("Java String Pool nedir?", "Bellek Yönetimi", "Orta", "String havuzunun amacını literal ve `new String` üzerinden anlatın.", "Literal paylaşımı, immutable String ve metin karşılaştırmasında equals kullanımı belirtilmeli.", "String Pool aynı literal değerlerin paylaşılmasına yardım eder; String immutable olduğu için bu güvenlidir. `new String` yeni nesne oluşturabilir. Metin eşitliği için `==` değil `equals()` kullanılır.");
    javaSoru("Java'da OOP nedir?", "OOP", "Başlangıç", "Nesne yönelimli programlamayı Java sınıf ve nesneleri üzerinden açıklayın.", "Durum ve davranışın nesnelerde modellenmesi ve sorumluluk ayrımı anlatılmalı.", "OOP, programı durum ve davranışı birlikte taşıyan nesneler ve ilişkileriyle modelleme yaklaşımıdır. Java'da sınıflar bu nesnelerin yapısını tanımlar; doğru tasarım sorumlulukları ayırmaya yardım eder.");
    javaSoru("OOP'nin dört temel prensibi nelerdir?", "OOP", "Başlangıç", "Encapsulation, abstraction, inheritance ve polymorphism'i açıklayın.", "Dört ilke birbirinden ayrılmalı ve doğru tanımlanmalı.", "Encapsulation durumu ve kuralları korur; abstraction gerekli sözleşmeyi gösterip ayrıntıyı saklar; inheritance davranışı üst sınıftan alır; polymorphism aynı sözleşmenin farklı türlerde farklı davranmasını sağlar.");
    javaSoru("Java erişim belirleyicileri nelerdir?", "OOP", "Başlangıç", "public, protected, package-private ve private düzeylerini açıklayın.", "Paket ve alt sınıf erişim sınırları doğru tarif edilmeli.", "public her yerden erişilebilir; protected aynı paket ve alt sınıflardan erişilebilir; package-private yalnız aynı pakettedir ve anahtar sözcük gerektirmez; private yalnız tanımlandığı sınıfta görünür.");
    javaSoru("this() ve super() arasındaki fark nedir?", "OOP", "Orta", "Constructor içinde this() ve super() çağrılarının farkını açıklayın.", "Aynı sınıf constructor'ı ile üst sınıf constructor'ı ve ilk ifade kuralı belirtilmeli.", "`this(...)` aynı sınıftaki başka constructor'ı, `super(...)` üst sınıf constructor'ını çağırır. İkisi de ilk ifade olmalıdır; bu nedenle aynı constructor'da birlikte kullanılamaz.");
    javaSoru("Method overloading ve overriding nedir?", "OOP", "Orta", "Overloading ile overriding'i imza, kalıtım ve seçim zamanı açısından karşılaştırın.", "Farklı parametre imzası/derleme zamanı ile alt sınıfta override/çalışma zamanı dispatch ayrılmalı.", "Overloading aynı metot adını farklı parametre listeleriyle kullanır ve çağrı derleme zamanında seçilir. Overriding alt sınıfın uyumlu üst sınıf metodunu yeniden tanımlamasıdır; gerçek nesne türüne göre çalışma zamanında seçilir.");
  }

  private void javaSoru(String baslik, String konu, String seviye, String metin, String beklenti, String cevap) {
    dilSoru("Java", baslik, konu, seviye, metin, beklenti, cevap);
  }

  private void pythonMulakatSorulariEkle() {
    dilSoru("Python", "Python programlama dilinin özellikleri nelerdir?", "Python Temelleri", "Başlangıç", "Python'ın temel özelliklerini kısaca açıklayın.", "Okunabilir sözdizimi, dinamik tip sistemi, yüksek seviyeli oluşu, çok amaçlı kullanım ve geniş kütüphane ekosistemi açıklanmalı.", "Python okunabilir sözdizimine sahip, yüksek seviyeli ve dinamik tipli, genel amaçlı bir dildir. Otomasyon, web, veri analizi ve yapay zekâ gibi alanlarda geniş kütüphane ekosistemiyle kullanılır.");
    dilSoru("Python'un öne çıkan özellikleri nelerdir?", "Python Temelleri", "Başlangıç", "Python'ı öne çıkaran özellikleri ve bunların kullanımına etkisini anlatın.", "Okunabilirlik, çoklu paradigma, taşınabilirlik, kütüphaneler ve yorumlanan çalışma modeli gibi özellikler belirtilmeli.", "Python okunabilir sözdizimi, geniş standart ve üçüncü taraf kütüphaneleri, otomatik bellek yönetimi ve nesne yönelimli/fonksiyonel/prosedürel tarzları desteklemesiyle öne çıkar. Yaygın uygulamada kaynak kodu bytecode'a çevrilip sanal makinede çalıştırılır.");
    dilSoru("PYTHONPATH nedir?", "Python Ortamı", "Orta", "PYTHONPATH ortam değişkeninin amacını ve dikkat edilmesi gereken noktayı açıklayın.", "Modül arama yoluna dizin eklediği, import davranışını etkilediği ve gereksiz ayarların isim çakışması yaratabileceği anlatılmalı.", "PYTHONPATH, Python'ın import sırasında modül aradığı yerlere ek dizinler tanımlayan ortam değişkenidir. Proje ortamını yanlışlıkla değiştirebilir veya modül isimlerini çakıştırabilir; çoğu projede sanal ortam ve paket kurulumu tercih edilir.");
    dilSoru("Pozitif ve negatif indeksler nedir?", "Koleksiyonlar", "Başlangıç", "Python dizileri ve listelerinde pozitif ve negatif indeksleri açıklayın.", "0'dan başlayan indeks ve sondan -1 ile erişim; sınır dışı erişim belirtilmeli.", "Pozitif indeks 0'dan başlayarak baştan sayar; negatif indeks sondan sayar ve -1 son elemandır. Örneğin `liste[-1]` son öğeyi verir. Geçersiz indeks IndexError oluşturur.");
    dilSoru("Python'da bir dosya nasıl silinir?", "Dosya İşlemleri", "Başlangıç", "Python'da dosya silmek için hangi yöntemleri kullanırsınız?", "os.remove veya pathlib.Path.unlink ve dosyanın yokluğu/izin hataları ele alınmalı.", "`Path('notlar.txt').unlink()` veya `os.remove('notlar.txt')` dosyayı siler. Dosya yoksa FileNotFoundError oluşabilir; silmeden önce gerçekten dosya olduğundan emin olmak ve uygun hataları ele almak gerekir.");
    dilSoru("Python'da bir liste nasıl tersine çevrilir?", "Koleksiyonlar", "Başlangıç", "Bir listeyi yerinde ve yeni liste oluşturarak tersine çevirme yollarını açıklayın.", "reverse() yerinde değiştirir; slicing veya reversed yeni görünüm/iterasyon sağlar ayrımı yapılmalı.", "`liste.reverse()` listeyi yerinde değiştirir ve None döndürür. `liste[::-1]` ters sırada yeni liste oluşturur. `reversed(liste)` ise ters yönde dolaşan iterator verir.");
    dilSoru("Python en çok ne için kullanılır?", "Python Temelleri", "Başlangıç", "Python'ın yaygın kullanım alanlarını ve neden tercih edildiğini örnekleyin.", "Web/backend, veri analizi, yapay zekâ, otomasyon/test ve eğitim gibi alanlar; kullanımın gereksinime göre değiştiği anlatılmalı.", "Python web/backend geliştirme, veri analizi, makine öğrenmesi, otomasyon, test ve eğitimde yaygındır. Okunabilirliği ve kütüphaneleri geliştirmeyi hızlandırır; performans veya mobil/yerel dağıtım gereksinimleri başka teknoloji seçimini etkileyebilir.");
    dilSoru("Python büyük/küçük harfe duyarlı mı?", "Python Temelleri", "Başlangıç", "Python'da büyük/küçük harf duyarlılığını bir örnekle açıklayın.", "Tanımlayıcıların case-sensitive olduğu, değişken ve fonksiyon adlarının farklı sayıldığı belirtilmeli.", "Evet. Tanımlayıcılar büyük/küçük harfe duyarlıdır; `isim`, `Isim` ve `ISIM` farklı adlardır. Anahtar kelimelerin yazımı da belirlenmiş biçimde kullanılmalıdır.");
    dilSoru("Python'da birden çok kod satırına yorum nasıl yapılır?", "Python Temelleri", "Başlangıç", "Python'da çok satırlı açıklama eklemenin doğru yöntemini anlatın.", "Her satıra # yazılması; üç tırnaklı metnin yorum sözdizimi olmadığı ve docstring olarak kullanıldığı açıklanmalı.", "Her satırın başına `#` koymak standart yorum yöntemidir. Üç tırnaklı metinler teknik olarak yorum değil string literal'dır; modül, sınıf veya fonksiyonun ilk ifadesi olduğunda docstring olarak kullanılır.");
    dilSoru("Python'da // operatörü nedir?", "Operatörler", "Başlangıç", "// operatörünün bölme sonucuna etkisini örnekle açıklayın.", "Aşağı yuvarlayarak taban bölme yaptığı, negatif sayılarda sıfıra değil eksi sonsuza doğru yuvarladığı belirtilmeli.", "`//` taban bölme operatörüdür: `7 // 2` sonucu 3'tür. Sonuç aşağı doğru yuvarlanır; bu yüzden `-7 // 2` sonucu -4 olur.");
    dilSoru("Python'da != operatörü ne anlama gelir?", "Operatörler", "Başlangıç", "!= operatörünün neyi sınadığını örnekleyin.", "Eşit olmama karşılaştırması ve boolean sonuç belirtilmeli.", "`!=` iki değerin eşit olmadığını sınar ve boolean sonuç üretir. Örneğin `yas != 18` ifadesi yaş 18 değilse True olur.");
    dilSoru("Python'da += ne işe yarar?", "Operatörler", "Başlangıç", "+= atama operatörünü sayı ve değiştirilebilir koleksiyon örneğiyle açıklayın.", "Bileşik atama, önceki değere ekleme ve mutability davranışına dikkat edilmeli.", "`x += 2`, x'in mevcut değerine 2 ekleyip sonucu yeniden atar; sayılarda `x = x + 2` ile denktir. Listelerde `liste += [3]` listeyi genişletebilir.");
    dilSoru("Python tuple nedir?", "Koleksiyonlar", "Başlangıç", "Tuple'ın özelliklerini, oluşturulmasını ve kullanımını açıklayın.", "Sıralı ve değiştirilemez oluşu, virgülle oluşturulması ve tek elemanlı tuple'da virgül belirtilmeli.", "Tuple sıralı ve değiştirilemez bir koleksiyondur; `koordinat = (3, 5)` gibi oluşturulur. Tek elemanlı tuple için `(3,)` yazılır. Sabit kayıt benzeri verilerde kullanılabilir.");
    dilSoru("Python'da liste ve tuple arasındaki fark nedir?", "Koleksiyonlar", "Başlangıç", "List ve tuple'ı değiştirilebilirlik ve kullanım açısından karşılaştırın.", "List mutable, tuple immutable; ikisinin de sıralı olabildiği ve tuple içindeki değişebilir nesne nüansı belirtilmeli.", "List köşeli parantezle yazılır ve elemanları değiştirilebilir; tuple genellikle parantezle/virgülle oluşturulur ve yapısı değiştirilemez. Tuple içindeki bir liste gibi değişebilir nesnenin içeriği yine değişebilir.");
    dilSoru("Python ne tür bir dildir: programlama mı, komut dosyası mı?", "Python Temelleri", "Başlangıç", "Python'ın programlama dili ve scripting bağlamındaki yerini açıklayın.", "İkisinin birbirini dışlamadığı, genel amaçlı dil olduğu ve scripting için de kullanıldığı belirtilmeli.", "Python genel amaçlı bir programlama dilidir ve komut dosyaları yazmak için de kullanılır. 'Scripting dili' kullanım biçimini anlatır; Python yalnızca betik yazmaya özgü değildir.");
    dilSoru("Dict, list ve set nedir?", "Koleksiyonlar", "Başlangıç", "Python dict, list ve set koleksiyonlarının veri düzenini ve kullanımını karşılaştırın.", "Dict anahtar-değer, list sıralı/değiştirilebilir, set benzersiz eleman; sıralama garantileri doğru ele alınmalı.", "`dict` anahtar-değer eşlemesi tutar; `list` sıralı ve değiştirilebilir öğe dizisidir; `set` benzersiz öğeleri tutar. Anahtar araması için dict, konum ve sıra için list, üyelik/tekrarsızlık için set uygundur.");
    dilSoru(".py ve .pyc dosyaları arasındaki fark nedir?", "Python Ortamı", "Orta", "Python kaynak dosyası .py ile bytecode cache .pyc dosyasını ayırın.", "Okunabilir kaynak kodu ve derlenmiş bytecode önbelleği; .pyc'nin kaynak yerine geçmediği belirtilmeli.", "`.py` okunabilir Python kaynak kodudur. `.pyc`, Python'ın oluşturabildiği bytecode önbelleğidir; import'u hızlandırmaya yardım eder. Kaynak kodun yerine geçmez ve Python sürümüne bağlı olabilir.");
    dilSoru("Python'da slicing nedir?", "Koleksiyonlar", "Başlangıç", "Dilimleme sözdizimini ve başlangıç/bitiş/adım sınırlarını açıklayın.", "`dizi[start:stop:step]`, stop'ın dahil olmaması, negatif adım ve yeni sonuç belirtilmeli.", "Slicing `dizi[start:stop:step]` biçimiyle bir aralığı alır; stop indeksi dahil değildir. Örneğin `sayilar[1:5:2]` 1. indeksten başlayıp 5'e gelmeden ikişer ilerler. Negatif adım ters yönde dolaşabilir.");
    dilSoru("__init__ nedir ve ne işe yarar?", "OOP", "Başlangıç", "__init__ metodunun nesne oluşturma sürecindeki görevini açıklayın.", "Nesne başlatma, self, otomatik çağrılma ve teknik olarak __new__ ile farkı doğru anlatılmalı.", "`__init__`, yeni nesne oluşturulduktan sonra örneğin alanlarını başlatan özel metottur; ilk parametresi genellikle `self` olur ve çağrıda doğrudan yazılmaz. Nesneyi oluşturan mekanizma `__new__` metodudur.");
    dilSoru("Python'da lambda fonksiyonu nedir?", "Fonksiyonlar", "Orta", "Lambda ifadesinin sözdizimini, sınırını ve uygun kullanımını açıklayın.", "Tek ifadeli anonim fonksiyon olduğu; çok satırlı fonksiyon yerine geçmediği belirtilmeli.", "`lambda`, tek bir ifadeden sonuç döndüren kısa anonim fonksiyon üretir. Örneğin `lambda x: x * 2`. Basit callback veya sıralama anahtarında kullanışlıdır; karmaşık mantık için `def` daha okunaklıdır.");
    dilSoru("[::-1] ne yapar?", "Koleksiyonlar", "Başlangıç", "Bir string veya listede [::-1] diliminin sonucunu açıklayın.", "Adımın -1 olduğu, ters yönde yeni bir sonuç ürettiği ve desteklenen slicing tiplerine bağlı olduğu belirtilmeli.", "`[::-1]` başlangıç ve bitişi varsayılan bırakıp adımı -1 yapar; string veya list gibi slice destekleyen dizileri ters sırada yeni bir değer olarak üretir.");
    dilSoru("Python'da break, continue ve pass nedir?", "Kontrol Akışı", "Başlangıç", "break, continue ve pass ifadelerinin farklı etkilerini örnekleyin.", "break döngüyü bitirir, continue sonraki yinelemeye geçer, pass hiçbir işlem yapmadan yer tutar.", "`break` döngüyü sonlandırır; `continue` o yinelemenin kalanını atlayıp yenisine geçer; `pass` hiçbir işlem yapmaz ve henüz yazılmamış bloklar için sözdizimsel yer tutucu olabilir.");
    dilSoru("Python'da help() ve dir() ne işe yarar?", "Geliştirme Araçları", "Başlangıç", "help() ve dir() fonksiyonlarını etkileşimli incelemede açıklayın.", "help dokümantasyonu, dir ad/öznitelik listesi verdiği ve çıktının nesneye göre değiştiği söylenmeli.", "`help(nesne)` nesne veya modül hakkında dokümantasyon gösterir. `dir(nesne)` erişilebilir ad ve özniteliklerin listesini verir; keşif için yararlıdır ama tek başına tam dokümantasyon değildir.");
    dilSoru("Python'da dosyalar nasıl silinebilir?", "Dosya İşlemleri", "Başlangıç", "Bir Python dosyasını silme yöntemini ve hata durumlarını anlatın.", "pathlib veya os yöntemi, dosya bulunmaması ve izin hatalarına değinmeli.", "`pathlib.Path('veri.txt').unlink()` veya `os.remove('veri.txt')` dosyayı siler. Dosyanın bulunmaması ya da izin sorunu istisna doğurabilir; gerekirse bu durumlar kontrollü ele alınır.");
    dilSoru("Bir Python listesine eleman nasıl eklenir?", "Koleksiyonlar", "Başlangıç", "append, extend ve insert metotlarının farkını açıklayın.", "Tek eleman, iterable elemanlarını ekleme ve belirli indekse ekleme ayrımı yapılmalı.", "`append(x)` tek öğeyi sona ekler; `extend(iterable)` iterable içindeki öğeleri ayrı ayrı ekler; `insert(i, x)` öğeyi belirtilen indekse yerleştirir.");
    dilSoru("Python split metodu nedir?", "String İşlemleri", "Başlangıç", "str.split() metodunun ayraç ve maxsplit davranışını açıklayın.", "String'i parçalara ayırıp list döndürdüğü; varsayılan boşluk davranışı ve verilen ayraç belirtilmeli.", "`split()` bir string'i parçalara ayırıp list döndürür. `'elma,armut'.split(',')` iki öğe verir. Ayraç belirtilmezse ardışık boşluklar tek ayraç gibi ele alınır; `maxsplit` parça sayısını sınırlar.");
    dilSoru("Python'da boş bir sınıf nasıl oluşturulur?", "OOP", "Başlangıç", "Gövdesi henüz yazılmamış bir Python sınıfı tanımlamanın sözdizimini gösterin.", "class bloğunda pass kullanımı ve sınıf adlandırması belirtilmeli.", "`class BosSinif:\n    pass` biçiminde sınıf tanımlanabilir. `pass` blok sözdizimini tamamlar; daha sonra alan ve metotlar eklenebilir.");
  }

  private void dilSoru(String dil, String baslik, String konu, String seviye, String metin, String beklenti, String cevap) {
    soru(baslik, "Programlama Dilleri", dil, konu, seviye, "Kavramsal", metin, beklenti, cevap);
  }

  private void dilSoru(String baslik, String konu, String seviye, String metin, String beklenti, String cevap) {
    dilSoru("Python", baslik, konu, seviye, metin, beklenti, cevap);
  }

  private void reactMulakatSorulariEkle() {
    reactSoru("React nedir?", "React Temelleri", "Başlangıç", "React'ı ve arayüz geliştirmedeki rolünü tanımlayın.", "Bileşen tabanlı kullanıcı arayüzü geliştirme kütüphanesi olduğu söylenmeli.", "React, JavaScript ile bileşen tabanlı kullanıcı arayüzleri oluşturmak için kullanılan bir kütüphanedir. Arayüzü bileşenlerin girdilerine ve durumuna göre tanımlamayı sağlar.");
    reactSoru("React ne işe yarar?", "React Temelleri", "Başlangıç", "React'ın hangi problemleri çözmeye yardımcı olduğunu açıklayın.", "Etkileşimli arayüzü bileşenlere ayırma, veriye göre güncelleme ve yeniden kullanım açıklanmalı.", "React; sayfa arayüzünü yeniden kullanılabilir bileşenlere ayırmaya ve kullanıcı etkileşimleriyle değişen görünümü yönetmeye yardım eder. React DOM, web arayüzünü tarayıcı DOM'una bağlar.");
    reactSoru("React bileşenleri nedir?", "Bileşenler", "Başlangıç", "Bir React bileşenini ve bileşen oluşturmanın yaygın yolunu açıklayın.", "Arayüzün bağımsız ve yeniden kullanılabilir parçası; güncel uygulamalarda fonksiyon bileşenleri belirtilmeli.", "Bileşen, arayüzün başlık, kart veya form gibi bağımsız bir parçasını tanımlar. Güncel React uygulamalarında çoğunlukla props alan ve JSX döndüren fonksiyon bileşenleri kullanılır.");
    reactSoru("React event handling nedir?", "Olaylar", "Başlangıç", "React'te bir tıklama olayını nasıl ele alırsınız?", "onClick gibi camelCase prop'a fonksiyon verildiği ve fonksiyonun çağrılmayıp referansının verildiği belirtilmeli.", "React'te olay işleyicisi JSX'te `onClick={handleClick}` gibi camelCase prop ile fonksiyon olarak verilir. `onClick={handleClick()}` yazmak fonksiyonu render sırasında çağırır; genellikle istenen bu değildir.");
    reactSoru("JSX nedir?", "JSX", "Başlangıç", "JSX'i ve JavaScript ile ilişkisini açıklayın.", "JavaScript içinde UI tanımlamayı sağlayan sözdizimi uzantısı; normal HTML veya string olmadığı belirtilmeli.", "JSX, JavaScript içinde HTML'e benzeyen sözdizimiyle React arayüzünü tanımlamayı sağlayan bir uzantıdır. Derleme aracı bunu JavaScript ifadelerine dönüştürür.");
    reactSoru("Tarayıcılar JSX'i neden okuyamaz?", "JSX", "Başlangıç", "Tarayıcıda JSX kullanmadan önce hangi dönüşüm yapılır ve neden?", "JSX'in tarayıcı JavaScript sözdizimi olmaması ve build aşamasında dönüştürülmesi açıklanmalı.", "Tarayıcılar standart JavaScript'i çalıştırır; JSX ayrı bir sözdizimidir. Babel veya benzeri build araçları JSX'i tarayıcının çalıştırabileceği JavaScript'e dönüştürür.");
    reactSoru("React Sanal DOM nedir?", "Render ve DOM", "Orta", "Sanal DOM terimini React bağlamında açıklayın.", "Bellekteki UI tanımı/React element ağacı ve gerçek DOM'dan ayrımı; resmi API olmadığı not edilmeli.", "Sanal DOM, React'ın arayüzü bellekte temsil etmesini anlatmak için kullanılan yaygın bir terimdir. JSX'ten oluşan React elementleri tarayıcının gerçek DOM düğümleri değildir; React bu tanımları kullanarak ekrandaki arayüzü yönetir.");
    reactSoru("React Sanal DOM nasıl çalışır?", "Render ve DOM", "Orta", "Bir state değişikliğinden sonra React arayüzü nasıl günceller?", "Bileşenlerin yeniden render edilmesi, önceki/yeni UI tanımlarının uzlaştırılması ve gerekli DOM değişikliklerinin commit edilmesi belirtilmeli.", "State veya props değişince React ilgili bileşenleri yeniden çalıştırıp yeni arayüz tanımını hesaplar. Önceki sonuçla uzlaştırıp gerekli değişiklikleri DOM'a uygular. Render aşamasında hesap yapılır; DOM güncellemeleri commit aşamasında yapılır.");
    reactSoru("Gerçek DOM ile Sanal DOM arasındaki farklar nelerdir?", "Render ve DOM", "Orta", "Tarayıcı DOM'u ile React'ın bellek içi UI tanımlarını karşılaştırın.", "Gerçek DOM'un tarayıcı nesne ağacı; React tanımlarının hafif JS yapıları olduğu ve her zaman otomatik daha hızlı denemeyeceği belirtilmeli.", "Gerçek DOM tarayıcının belge ağacıdır ve ekranda gösterilen sayfayı temsil eder. React elementleri ise JavaScript'teki UI tanımlarıdır. React değişiklikleri uzlaştırıp DOM'a uygular; bu yaklaşım her iş yükünde elle DOM kodundan kesin hızlı olduğu anlamına gelmez.");
    reactSoru("React'te hatalar nasıl ayıklanır?", "Hata Ayıklama", "Başlangıç", "Bir React arayüzündeki hatayı bulmak için kullanacağınız araç ve adımları anlatın.", "Tarayıcı console/network, React DevTools, hata mesajları, küçük tekrar üretilebilir örnek ve testlerden bahsetmeli.", "Önce hatayı tekrar üretip tarayıcı console ve network sekmesini incelerim. React DevTools ile bileşen ağacını, props ve state'i kontrol eder; hata mesajı ve stack trace'i izlerim. Sorunu küçültüp testle doğrularım; render kaynaklı alt ağaç hatalarında error boundary kullanabilirim.");
    reactSoru("Arayüz geliştirirken React kullanmanın avantajları nelerdir?", "React Temelleri", "Başlangıç", "React'ın ekip ve proje geliştirmesine sağlayabileceği yararları ve sınırlarını açıklayın.", "Bileşenleştirme, deklaratif UI, ekosistem ve test edilebilirlik yanında öğrenme/ekosistem maliyeti dengeli anlatılmalı.", "Bileşenlere ayırma, tekrar kullanım, veriye bağlı deklaratif görünüm ve geniş araç ekosistemi önemli yararlardır. Buna karşılık JavaScript ve ek araçları öğrenmek gerekir; her küçük veya statik sayfa için React zorunlu değildir.");
    reactSoru("Redux nedir?", "Durum Yönetimi", "Orta", "Redux'ın amacını ve React ile ilişkisini açıklayın.", "Harici öngörülebilir global state yönetim kütüphanesi olduğu; React zorunlu parçası olmadığı söylenmeli.", "Redux, uygulama genelinde paylaşılan durumu öngörülebilir güncellemelerle yönetmeye yarayan bir kütüphanedir. React'in zorunlu parçası değildir; React-Redux bağlantı katmanı sağlar. Küçük uygulamalarda yerel state yeterli olabilir.");
    reactSoru("React'te Flux kavramı nedir?", "Durum Yönetimi", "Orta", "Flux mimarisindeki tek yönlü veri akışını açıklayın.", "Action, dispatcher, store, view akışı ve Redux ile aynı şey olmadığı belirtilmeli.", "Flux, verinin tek yönde aktığı bir mimari yaklaşımdır: kullanıcı olayı action üretir, dispatcher action'ı store'lara iletir, store durumu günceller ve view yeniden çizilir. Redux bu fikirlerden etkilenmiştir ancak Flux ile birebir aynı değildir.");
    reactSoru("React Router nedir?", "Yönlendirme", "Başlangıç", "React Router'ın tarayıcı navigasyonundaki görevini açıklayın.", "URL ile görünüm/route eşleme, istemci tarafı gezinme ve ek kütüphane olduğu belirtilmeli.", "React Router, React uygulamasında URL'leri bileşenlerle eşleyip sayfa yenilemeden istemci tarafı gezinme sağlamaya yarayan bir yönlendirme kütüphanesidir. React çekirdeğine dahil değildir.");
    reactSoru("React'te <> </> etiketleri ne işe yarar?", "JSX", "Başlangıç", "Kısa fragment sözdiziminin amacını açıklayın.", "Birden fazla JSX öğesini ek DOM düğümü üretmeden gruplayabildiği belirtilmeli.", "`<>...</>` kısa Fragment sözdizimidir. Bir bileşenden birden fazla JSX öğesi döndürmeyi, fazladan div gibi DOM düğümü oluşturmadan sağlar.");
    reactSoru("Birden fazla satırlı JSX nasıl yazılır?", "JSX", "Başlangıç", "return içinde çok satırlı JSX yazarken parantez ve kök öğe kullanımını açıklayın.", "Parantezle okunaklı çok satırlı ifade ve tek kök/Fragment gereksinimi anılmalı.", "Çok satırlı JSX'i `return (` ve `);` arasına yazarım. Dönen kardeş öğeleri tek kapsayıcı altında toplarım veya Fragment kullanırım. JavaScript değişkenini JSX içinde `{}` ile yerleştiririm.");
    reactSoru("React'te render() işlevinin amacı nedir?", "Bileşenler", "Orta", "Class component içindeki render metodunun ne döndürdüğünü ve sınırlarını açıklayın.", "Props/state/context'e göre UI tanımı döndürmesi, saf olması ve side effect yapmaması belirtilmeli; function component dönüşünden ayrılmalı.", "Class component'teki `render()` props, state ve context'e göre ekranda gösterilecek React düğümünü döndürür; DOM'u doğrudan değiştirmez ve yan etki çalıştırmamalıdır. Fonksiyon bileşenleri görünümü fonksiyonun dönüş değeriyle tanımlar.");
    reactSoru("StrictMode nedir?", "Hata Ayıklama", "Orta", "React StrictMode'un geliştirme ortamında yaptığı kontrolleri açıklayın.", "Geliştirmeye özel ek kontroller, render/effect cleanup hatalarını ortaya çıkarma ve production davranışına etkisiz oluşu belirtilmeli.", "`<StrictMode>`, geliştirme ortamında bileşenlerdeki yaygın hataları bulmaya yardımcı olan ek kontrolleri açar. Bazı render ve Effect akışları ek kez çalıştırılabilir; bu eksik cleanup ve saf olmayan render sorunlarını görünür kılar. Production'da bu ek kontroller çalışmaz.");
    reactSoru("İki veya daha fazla bileşen nasıl bir araya getirilebilir?", "Bileşenler", "Başlangıç", "Bileşen composition ve children kullanımıyla arayüzü birleştirmeyi açıklayın.", "Bileşeni JSX içinde kullanma, props/children ile veri ve içerik geçirme anlatılmalı.", "Bir bileşeni diğerinin JSX'i içinde kullanarak composition yaparım. Veri props ile, iç içerik ise çoğunlukla `children` prop'u ile aktarılır. Böylece üst bileşen düzeni, alt bileşenler belirli parçaları üstlenir.");
    reactSoru("Props ve State nedir?", "Bileşenler", "Başlangıç", "Props ve state'in kaynağını ve değiştirilebilirlik farkını açıklayın.", "Props üst bileşenden gelen salt okunur girdi; state bileşenin güncellenebilir belleği olarak açıklanmalı.", "Props, üst bileşenin alt bileşene verdiği salt okunur girdilerdir. State ise bileşenin zaman içinde değişen verisidir. State setter ile güncellenir ve React'in yeniden render etmesini sağlar.");
    reactSoru("Bir bileşenin durumu nasıl güncellenir?", "State", "Başlangıç", "Fonksiyon ve class bileşenlerinde state güncelleme yöntemini açıklayın.", "useState setter veya setState; doğrudan mutasyon yapmama ve önceki değere bağlı güncelleme belirtilmeli.", "Fonksiyon bileşeninde `useState` ile alınan setter'ı, class bileşeninde `setState` kullanırım. State'i doğrudan değiştirmem; önceki değere bağlı güncellemede fonksiyon biçimli setter kullanırım.");
    reactSoru("React'te Arrow function nedir ve nasıl kullanılır?", "JavaScript Temelleri", "Başlangıç", "Arrow function sözdizimini ve event handler olarak kullanımını açıklayın.", "Kısa fonksiyon sözdizimi, lexical this ve handler'a fonksiyon referansı verme örneği belirtilmeli.", "Arrow function `const ikiyleCarp = x => x * 2` gibi kısa fonksiyon tanımlar. `onClick={() => kaydet(id)}` biçiminde event handler olarak kullanılabilir. `this` değerini çevre kapsamdan alır; her fonksiyon için uygun değildir.");
    reactSoru("Stateful ve stateless component nedir?", "Bileşenler", "Orta", "Stateful ve stateless terimlerini açıklayın ve modern function component'lerle ilişkisini belirtin.", "Tarihsel/işlemsel ayrım; function component'lerin hook'larla state tutabildiği belirtilmeli.", "Stateful bileşen kendi state'ini yönetir; stateless bileşen çoğunlukla props alıp görünüm üretir. Bu terimler tarihsel bir ayrımdır: function component'ler de Hook'larla state kullanabilir.");
    reactSoru("React bileşenlerinin yaşam döngüleri nelerdir?", "Yaşam Döngüsü", "Orta", "Mount, update ve unmount aşamalarını; class ve function component yaklaşımını açıklayın.", "Mount/update/unmount kavramları, class lifecycle metotları ve function component Effect cleanup ilişkisi anlatılmalı.", "Yaşam döngüsü genellikle mount (eklenme), update (güncellenme) ve unmount (kaldırılma) aşamalarıyla anlatılır. Class bileşenlerinde ilgili lifecycle metotları vardır. Function bileşenlerinde Effect'ler dış sistemlerle senkronizasyon ve cleanup için kullanılır; birebir lifecycle callback gibi düşünülmemelidir.");
    reactSoru("React'te event nedir?", "Olaylar", "Başlangıç", "React arayüzündeki event kavramını ve handler bağlantısını açıklayın.", "Kullanıcı/tarayıcı etkileşimi ve JSX handler prop'u belirtilmeli.", "Event; tıklama, yazı girişi veya form gönderimi gibi bir etkileşim bildirimidir. React'te `onClick` veya `onChange` gibi prop'lara handler fonksiyonu vererek karşılık üretirim.");
    reactSoru("React'te kod nasıl modüler hale getirilir?", "Modülerlik", "Başlangıç", "React uygulamasını bileşen ve JavaScript modülleriyle düzenlemeyi açıklayın.", "Tek sorumluluklu dosya/modüller, named/default export-import ve gerektiğinde hook/util ayırma belirtilmeli.", "Arayüz parçalarını ayrı bileşenlere, tekrar kullanılan davranışı custom Hook'lara, saf yardımcıları ayrı modüllere ayırırım. `export`/`import` ile paylaşır; her dosyaya tek bir sorumluluk vermeye çalışırım.");
    reactSoru("React'te formlar nasıl oluşturulur?", "Formlar", "Başlangıç", "Controlled ve uncontrolled form alanlarını ve submit akışını açıklayın.", "onSubmit/preventDefault, value/onChange kontrollü alan ve ref/defaultValue uncontrolled ayrımı belirtilmeli.", "Formu `<form onSubmit={handleSubmit}>` ile kurup submit'te `event.preventDefault()` kullanabilirim. Controlled input'ta value state'ten, onChange güncellemesinden gelir; uncontrolled input değerini DOM tutar ve ref veya FormData ile okunabilir.");
  }

  private void reactSoru(String baslik, String konu, String seviye, String metin, String beklenti, String cevap) {
    soru(baslik, "Frontend", "React", konu, seviye, "Kavramsal", metin, beklenti, cevap);
  }

  private void springMulakatSorulariEkle() {
    springSoru("Spring Framework nedir?", "Spring Temelleri", "Başlangıç", "Spring Framework'ü ve Java uygulamalarındaki amacını açıklayın.", "Kurumsal Java uygulamaları için modüler framework olduğu; IoC/DI ve web/data gibi yetenekleri sunduğu belirtilmeli.", "Spring Framework, Java uygulamalarının bileşenlerini yapılandırma ve bir araya getirme, web katmanı, transaction ve entegrasyon gibi ihtiyaçlarını karşılayan modüler bir framework'tür. IoC container temel parçalarındandır.");
    springSoru("Spring yapılandırma dosyası nedir?", "Yapılandırma", "Başlangıç", "Spring'e bean ve uygulama ayarlarının nasıl bildirildiğini açıklayın.", "XML, Java @Configuration/@Bean ve annotation tarama biçimlerini; application.properties'in genel uygulama ayarlarını tuttuğu ayrımıyla belirtmeli.", "Spring yapılandırması container'a hangi bean'leri oluşturup nasıl bağlayacağını bildiren metadata'dır. XML, Java `@Configuration`/`@Bean` sınıfları ve component annotation'ları kullanılabilir. Spring Boot'taki `application.properties` çoğunlukla dış uygulama ayarlarını taşır; bean tanımıyla aynı kavram değildir.");
    springSoru("Bir projede birden fazla Spring yapılandırma dosyası olabilir mi?", "Yapılandırma", "Başlangıç", "Birden fazla Spring yapılandırmasını hangi amaçlarla kullanabilirsiniz?", "Birden çok configuration class/XML kaynağı, import/profil ve modüler organizasyon belirtmeli.", "Evet. Yapılandırma farklı modüllere, ortam profillerine veya sorumluluklara ayrılabilir. Java yapılandırmaları `@Import` ile birleştirilebilir; XML ve Java kaynakları da uygun biçimde aynı context'e yüklenebilir.");
    springSoru("Spring'in farklı bileşenleri nelerdir?", "Spring Temelleri", "Başlangıç", "Spring Framework'ün ana bileşen gruplarını örnekleyin.", "Core Container, AOP, data access/transaction, web MVC ve test; ek projelerle framework modüllerini ayırmalı.", "Spring Framework içinde Core Container (Core, Beans, Context, SpEL), AOP, veri erişimi ve transaction, web/MVC ve test modülleri bulunur. Spring Security gibi bazı yetenekler Spring ekosisteminde ayrı projelerdir.");
    springSoru("Spring Security nedir?", "Güvenlik", "Başlangıç", "Spring Security'nin uygulamadaki görevini açıklayın.", "Kimlik doğrulama, yetkilendirme ve yaygın web saldırılarına karşı koruma; Spring Framework çekirdeğiyle ayrı proje olduğu belirtilmeli.", "Spring Security, Spring uygulamalarına kimlik doğrulama ve yetkilendirme ekleyen ayrı bir projedir. Ayrıca CSRF gibi yaygın saldırılara karşı savunma mekanizmaları sunar; erişim kuralları uygulamanın ihtiyacına göre yapılandırılır.");
    springSoru("Spring IoC Container nedir?", "IoC ve DI", "Başlangıç", "Spring IoC container'ın BeanFactory ve ApplicationContext ilişkisini açıklayın.", "Bean üretimi/yapılandırması ve ApplicationContext'in yaygın yüksek seviyeli container olduğu söylenmeli.", "IoC container bean'leri oluşturur, yapılandırır ve bağımlılıklarını bağlar. `BeanFactory` temel container sözleşmesidir; `ApplicationContext` mesaj çözümleme, event ve kaynak erişimi gibi ek yeteneklerle yaygın kullanılan üst arayüzdür.");
    springSoru("Spring'de Dependency Injection nedir?", "IoC ve DI", "Başlangıç", "Dependency Injection'ı Spring bean'leri üzerinden açıklayın.", "Bağımlılıkları sınıfın kendisinin üretmesi yerine container'ın dışarıdan sağlaması ve loose coupling anlatılmalı.", "Dependency Injection, bir sınıfın ihtiyaç duyduğu nesnelerin sınıf içinde oluşturulması yerine dışarıdan verilmesidir. Spring container uyumlu bean'i enjekte eder; bu, bileşenleri daha gevşek bağlı ve test edilebilir yapar.");
    springSoru("Spring MVC'de Dependency Injection türleri nelerdir?", "IoC ve DI", "Orta", "Constructor, setter ve field injection'ı karşılaştırıp hangisini tercih ettiğinizi açıklayın.", "Bu türlerin MVC'ye özel olmadığı; constructor'ın zorunlu bağımlılıklara önerildiği, setter'ın opsiyonel bağımlılıklara uygun olduğu belirtilmeli.", "Spring MVC'ye özel ayrı DI türleri yoktur. Constructor injection zorunlu bağımlılıkları görünür ve nesneyi tam kurulmuş kılar; genellikle tercih edilir. Setter injection opsiyonel bağımlılıklara uygundur. Field injection mümkündür ama test edilebilirlik ve değişmezlik açısından daha az tercih edilir.");
    springSoru("IoC container ne işe yarar ve faydaları nelerdir?", "IoC ve DI", "Başlangıç", "IoC container'ın bean yaşam döngüsü ve bağımlılıklardaki görevini anlatın.", "Oluşturma, bağlama, yaşam döngüsü yönetimi ve gevşek bağlılık/test edilebilirlik faydaları belirtilmeli.", "Container bean'leri oluşturur, konfigürasyonlarını uygular, bağımlılıklarını enjekte eder ve yaşam döngülerini yönetir. Uygulama sınıflarının birbirini doğrudan üretme ihtiyacını azaltarak değişim ve test etmeyi kolaylaştırır.");
    springSoru("Kaç çeşit IoC container vardır?", "IoC ve DI", "Orta", "Spring'de IoC container denince hangi temel arayüz aileleri kastedilir?", "BeanFactory ve ApplicationContext; bunların container 구현ları ve ApplicationContext'in genişletilmiş işlevleri anılmalı.", "Temel olarak `BeanFactory` ve onun daha kapsamlı arayüzü olan `ApplicationContext` anılır. Bunlar tek tek sabit iki uygulama değildir; `ClassPathXmlApplicationContext` ve `AnnotationConfigApplicationContext` gibi farklı implementasyonları vardır.");
    springSoru("Spring @Controller nedir?", "Spring MVC", "Başlangıç", "@Controller anotasyonunun Spring MVC'deki görevini açıklayın.", "Web controller bileşeni olarak algılanması, request mapping metotları ve varsayılan view çözümleme ilişkisi anlatılmalı.", "`@Controller`, sınıfın Spring MVC web katmanında istekleri karşılayan bir bileşen olduğunu belirtir. Mapping anotasyonlu metotları HTTP isteklerini işler; String dönüş çoğunlukla view adı olarak yorumlanabilir.");
    springSoru("Spring @RestController nedir?", "Spring MVC", "Başlangıç", "@RestController ile @Controller farkını açıklayın.", "@Controller + @ResponseBody birleşimi, dönüşün response body/message converter ile yazılması anlatılmalı.", "`@RestController`, `@Controller` ve `@ResponseBody` bileşimidir. Metot dönüşleri varsayılan olarak view adı değil HTTP response body içeriği olarak message converter'larla yazılır; JSON API'lerinde yaygındır.");
    springSoru("Spring @ResponseStatus nedir?", "Spring MVC", "Orta", "@ResponseStatus anotasyonunu hangi amaçlarla kullanırsınız?", "Handler veya exception için HTTP status eşleme; body/response kontrolü sınırları belirtilmeli.", "`@ResponseStatus`, bir controller handler'ı veya exception ile belirli HTTP durum kodunu eşleştirmeye yarar. Daha ayrıntılı hata gövdesi ve header yönetimi gerektiğinde `ResponseEntity` veya exception handler tercih edilebilir.");
    springSoru("Spring @RequestParam nedir?", "Spring MVC", "Başlangıç", "@RequestParam ile query parametresi veya form parametresi nasıl alınır?", "İstek parametresini metot argümanına bağlama, required/defaultValue ve tip dönüşümü açıklanmalı.", "`@RequestParam`, HTTP isteğindeki query/form parametresini handler metodunun parametresine bağlar. `required` zorunluluğu, `defaultValue` varsayılanı belirler; Spring uygun temel tür dönüşümlerini yapabilir.");
    springSoru("Spring @Autowired nedir?", "IoC ve DI", "Başlangıç", "@Autowired'ın bean bağımlılığını çözme biçimini ve tek constructor kuralını açıklayın.", "Tür üzerinden eşleştirme; tek constructor için anotasyonun gerekmemesi ve çoklu adaylarda Qualifier/Primary belirtilmeli.", "`@Autowired`, Spring'e bir bean bağımlılığını uygun bean ile çözmesini söyler; constructor, setter veya field üzerinde kullanılabilir. Tek constructor varsa güncel Spring'de anotasyon gerekmez. Birden çok aday varsa `@Qualifier` veya `@Primary` ile seçim netleştirilir.");
    springSoru("Spring Interceptor nedir?", "Spring MVC", "Orta", "HandlerInterceptor'ın isteğin işlenme aşamalarındaki rolünü açıklayın.", "preHandle, postHandle, afterCompletion noktaları ve interceptor'ın servlet filter'dan farkı kabaca anlatılmalı.", "Spring MVC `HandlerInterceptor`, eşleşen controller handler'ı öncesinde, sonrasında ve tamamlanınca işlem yapmaya yarar (`preHandle`, `postHandle`, `afterCompletion`). Uygun kesişen işler için kullanılır; güvenlik sınırını tek başına onunla kurmak yerine Spring Security tercih edilir.");
    springSoru("context:annotation-config ile context:component-scan arasındaki fark nedir?", "Yapılandırma", "Orta", "Bu iki XML etiketinin bean kaydı ve annotation işleme bakımından farkını açıklayın.", "annotation-config'in mevcut bean'lerde annotation processor'larını etkinleştirmesi; component-scan'in paketi tarayıp bean kaydetmesi ve annotation-config'i örtük etkinleştirmesi belirtilmeli.", "`<context:annotation-config>` tanımlanmış bean'lerde `@Autowired` gibi anotasyonları işleyen altyapıyı etkinleştirir; sınıfları paketlerden bulup bean olarak kaydetmez. `<context:component-scan>` belirtilen paketleri tarar, bileşenleri kaydeder ve annotation-config işlevini de örtük olarak etkinleştirir.");
    springSoru("Spring @Qualifier nedir?", "IoC ve DI", "Orta", "Aynı türden birden fazla bean bulunduğunda @Qualifier nasıl kullanılır?", "Tür adaylarını daraltıp istenen bean/qualifier seçtiği; bean adının tek başına ana semantiği olmadığı anlatılmalı.", "Aynı türde birden fazla bean varsa `@Qualifier` enjeksiyon noktasındaki adayları daraltır. Örneğin constructor parametresine `@Qualifier('emailSender')` ekleyerek hangi bean'in verilmesini istediğimi belirtirim.");
  }

  private void springSoru(String baslik, String konu, String seviye, String metin, String beklenti, String cevap) {
    soru(baslik, "Backend", "Spring", konu, seviye, "Kavramsal", metin, beklenti, cevap);
  }

  private void proje(
      String ad,
      String alan,
      String seviye,
      String aciklama,
      String siniflar,
      String testler,
      String adimlar) {
    if (!projeler.existsByBaslik(ad))
      projeler.save(new ProjeOnerisi(ad, alan, seviye, aciklama, siniflar, testler, adimlar));
  }

  private void projeleriEkle() {
    proje(
        "Banka Hesapları Simülasyonu",
        "OOP ve Java",
        "Başlangıç",
        "Hesap oluşturma, para yatırma ve çekme işlemlerini kurallarla yöneten konsol uygulaması.",
        "BankaHesabi: iban, bakiye; Musteri: hesaplar; IslemKaydi: tarih, tür, tutar. Bakiye private; yatır/çek metotları.",
        "Negatif tutar reddedilir; yetersiz bakiye çekimi reddedilir; geçerli para yatırma bakiyeyi artırır.",
        "1) Sınıf sorumluluklarını çiz. 2) Constructor ve encapsulation ekle. 3) İşlem metotlarını yaz. 4) Birim testleri ekle.");
    proje(
        "Kütüphane Yönetimi",
        "OOP ve Java",
        "Orta",
        "Kitap, üye ve ödünç alma işlemlerini modelleyen uygulama.",
        "Kitap, Uye, OduncIslemi ve KutuphaneServisi; ödünç ilişkisini composition ile modelle.",
        "Mevcut olmayan kitap ödünç verilemez; iade edilen kitap tekrar müsait olur; aynı kitap iki kez açık ödünçte olamaz.",
        "1) Alan modelini kur. 2) Ödünç/iade kurallarını uygula. 3) Hatalı durumları test et. 4) Kalıcılık ekle.");
    proje(
        "Öğrenci ve Ders Yönetimi",
        "OOP",
        "Başlangıç",
        "Öğrencilerin derslere kaydı ve notların takibi.",
        "Ogrenci, Ders, Kayit; çoktan çoğa ilişkiyi kayıt sınıfıyla temsil et.",
        "Aynı öğrenci aynı derse iki kez kaydolamaz; not izin verilen aralıkta olmalıdır.",
        "1) Sınıfları tanımla. 2) Kayıt ilişkisini kur. 3) Not doğrulamasını ekle. 4) Özet raporu üret.");
    proje(
        "E-Ticaret Sipariş Modeli",
        "OOP ve Backend",
        "Orta",
        "Ürün sepeti ve sipariş oluşturmayı modelle.",
        "Urun, Sepet, SepetKalemi, Siparis, SiparisKalemi; composition ile sipariş anındaki fiyatı koru.",
        "Stok yoksa sipariş verilmez; miktar pozitif olmalı; sipariş toplamı satır toplamlarıyla eşleşmeli.",
        "1) Ürün ve sepeti kur. 2) Fiyat snapshot'ı tasarla. 3) Sipariş kurallarını ekle. 4) transaction senaryosunu test et.");
    proje(
        "Araç Kiralama Sistemi",
        "OOP",
        "Orta",
        "Araç uygunluğunu tarihlere göre izleyen kiralama uygulaması.",
        "Arac, Musteri, Kiralama, RezervasyonServisi; durum değişiklikleri servis kurallarıyla yapılır.",
        "Çakışan tarih aralığı reddedilir; bitiş başlangıçtan sonra olmalı; kiradaki araç yeniden atanamaz.",
        "1) Tarih aralığı modelle. 2) Uygunluk kuralını yaz. 3) Kirala/iade akışı kur. 4) Sınır tarihleri test et.");
    proje(
        "Hastane Randevu Sistemi",
        "OOP ve Backend",
        "Orta",
        "Doktor, hasta ve zaman aralığı ilişkilerini yönet.",
        "Doktor, Hasta, Randevu; randevu durumu enum ve servis doğrulaması.",
        "Doktorun aynı saatte iki randevusu olamaz; geçmiş zamana randevu oluşturma kuralı belirlenmeli.",
        "1) Varlıkları modelle. 2) Takvim uygunluğunu kontrol et. 3) İptal akışını ekle. 4) Çakışma testleri yaz.");
    proje(
        "Görev Yönetimi API",
        "Backend ve OOP",
        "Başlangıç",
        "Kullanıcıların görev açıp durum takibi yapmasını sağlayan REST API.",
        "Kullanici, Gorev, GorevDurumu; Controller-Service-Repository ayrımı.",
        "Boş başlık reddedilir; kullanıcı yalnızca kendi görevini görebilir; geçersiz durum geçişi engellenir.",
        "1) DTO ve entity oluştur. 2) CRUD API ekle. 3) sahiplik kontrolü kur. 4) validation ve entegrasyon testi yaz.");
  }
}
