package com.aleyna.yazilimtakipmobil.service;

import com.aleyna.yazilimtakipmobil.entity.YazilimTerimi;
import com.aleyna.yazilimtakipmobil.repository.YazilimTerimiRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

@Component
public class EkTerimIcerigi implements CommandLineRunner {
  @Autowired private YazilimTerimiRepository repo;

  @Override
  @Transactional
  public void run(String... args) {
    ekle(
        "Class ve Object",
        "OOP",
        "Java",
        "Başlangıç",
        "Class nesnelerin ortak alan ve davranış tanımıdır; object bu tanımdan oluşturulmuş örnektir.",
        "Kurabiye kalıbı ve kalıpla yapılan kurabiye.",
        "Class tip tanımlar; new ile oluşturulan nesne bellekte o tipin örneğidir.",
        "class Kitap { String baslik; }\nKitap kitap = new Kitap();",
        "Alan modeli ve tekrar kullanılabilir davranışlarda.",
        "Class ile object aynı şey değildir.",
        "Kitap class'ından iki farklı kitap nesnesi oluştur.",
        "Tanım class; iki ayrı object farklı başlık değerleri taşır.");
    ekle(
        "Constructor",
        "OOP",
        "Java",
        "Başlangıç",
        "Nesne oluşturulurken başlangıç durumunu kuran özel metottur.",
        "Yeni bir daireye taşınırken anahtar ve sayaç teslim alma.",
        "Java constructor sınıf adıyla aynı isimdedir ve return type yazılmaz.",
        "Kitap(String baslik) { this.baslik = baslik; }",
        "Nesnenin geçerli başlangıç durumunu oluşturma.",
        "Constructor her zaman bütün alanları public biçimde açmak zorunda değildir.",
        "Banka hesabının negatif olmayan başlangıç bakiyesini doğrula.",
        "new çağrısı constructor'ı çalıştırır, alanlar atanır.");
    ekle(
        "Encapsulation",
        "OOP",
        "Java",
        "Başlangıç",
        "Nesne durumunu koruyup değişimi kontrollü metotlar üzerinden sunma ilkesidir.",
        "Kumandadan kanalı değiştirmek; televizyonun iç devresine dokunmamak.",
        "Alanlar private olabilir; public davranışlar değişmezleri doğrulayarak durumu günceller.",
        "private BigDecimal bakiye;\nvoid paraYatir(BigDecimal tutar) { ... }",
        "Geçersiz durumların nesneye yazılmasını önleme.",
        "Sadece getter/setter üretmek her zaman anlamlı kapsülleme sağlamaz.",
        "Negatif para yatırma işlemini engelleyen kural yaz.",
        "Çağrı public davranışa gelir, kural kontrol edilir, alan kontrollü güncellenir.");
    ekle(
        "Inheritance",
        "OOP",
        "Java",
        "Orta",
        "Bir sınıfın başka sınıftan durum ve davranış devralmasıdır.",
        "Ortak ekipman kullanan uzman ekip üyeleri.",
        "Java sınıfı tek sınıftan extends edebilir; interface'leri implement edebilir.",
        "class Kedi extends Hayvan { }",
        "Gerçek bir is-a ilişkisinde ortak davranışın genişletilmesi.",
        "Kod tekrarını azaltmak için her benzer sınıfa kalıtım vermek esnek tasarım üretmeyebilir.",
        "Araç ve ElektrikliArac ilişkisini is-a açısından değerlendir.",
        "Alt sınıf üst sınıfın sözleşmesine uygun davranmalıdır.");
    ekle(
        "Polymorphism",
        "OOP",
        "Java",
        "Orta",
        "Ortak bir tip üzerinden farklı somut davranışların çağrılabilmesidir.",
        "Aynı priz standardına bağlanan farklı cihazların kendi işini yapması.",
        "Interface veya üst sınıf referansı, çalışma anında gerçek nesnenin override ettiği metodu çağırabilir.",
        "Odeme yontemi = new KartOdeme(); yontemi.ode();",
        "Ödeme, bildirim veya dosya biçimi gibi değişebilir davranışlarda.",
        "Polymorphism yalnızca method overloading demek değildir.",
        "Eposta ve SMS bildirimi için ortak interface tasarla.",
        "Kod interface'i çağırır, nesnenin gerçek implementasyonu davranışı belirler.");
    ekle(
        "Abstraction ve Interface",
        "OOP",
        "Java",
        "Orta",
        "Kullanım için gerekli sözleşmeyi gösterip uygulama ayrıntılarını gizler.",
        "Aracı kullanırken direksiyon ve pedalı görmek, motor içini bilmek zorunda olmamak.",
        "Java interface metot sözleşmesi ve uygun sürümlerde varsayılan metotlar tanımlayabilir.",
        "interface Odeme { void ode(BigDecimal tutar); }",
        "Implementasyonları değiştirebilir kılma ve bağımlılıkları ayırma.",
        "Interface doğrudan her zaman daha iyi tasarım anlamına gelmez; gereksiz soyutlama ekleme.",
        "Bir rapor dışa aktarma sözleşmesi tanımla.",
        "İstemci interface'e bağlı kalır; seçilen implementasyon işi gerçekleştirir.");
    ekle(
        "Composition",
        "OOP",
        "Java",
        "Orta",
        "Bir nesnenin başka nesneleri bileşen olarak kullanarak davranış kurmasıdır.",
        "Bisikletin tekerlek ve fren parçalarının bir araya gelmesi.",
        "has-a ilişkisi; yaşam döngüsü ve sahiplik gereksinimi doğru modellenir.",
        "class Siparis { List<SiparisKalemi> kalemler; }",
        "Birbirinden bağımsız değişen nesneleri birleştirme.",
        "Her parça için zorunlu olarak kalıtım kullanmak composition alternatifi düşünülmeden yapılmamalı.",
        "Araç ve motor arasında composition uygun mu gerekçelendir.",
        "Sipariş nesnesi bileşenlerini kullanarak toplam tutarı hesaplar.");
    ekle(
        "SOLID'e giriş",
        "OOP",
        "Java",
        "İleri",
        "Nesne yönelimli tasarımı esnek tutmaya yardım eden beş tasarım ilkesidir.",
        "Bir ekibin görevleri açık uzmanlıklara ayırması.",
        "SRP, OCP, LSP, ISP, DIP; bağlama göre uygulanır ve mekanik kural değildir.",
        "Tek sınıfa rapor üretme, veritabanı yazma ve e-posta gönderme sorumlulukları yükleme.",
        "Bakım maliyetini ve değişiklik etkisini azaltma.",
        "SOLID her sınıfa interface eklemek veya sınıfları küçük parçalara bölmek demek değildir.",
        "Tek sorumluluk ilkesini sipariş servisi örneğinde uygula.",
        "Değişiklik nedenini tanımla; sorumlulukları ayır; davranış testleriyle doğrula.");
    ekle(
        "SQL JOIN",
        "SQL",
        "PostgreSQL",
        "Başlangıç",
        "İlişkili tablolardaki satırları ortak kolon koşuluyla birleştirir.",
        "İki listedeki aynı öğrenci numaralarını eşleştirmek.",
        "INNER JOIN eşleşenleri; LEFT JOIN soldaki tüm satırları ve varsa eşleşmeleri getirir.",
        "SELECT u.ad, s.tutar FROM kullanicilar u JOIN siparisler s ON s.kullanici_id=u.id;",
        "İlişkili verileri kontrollü sayıda sorguda almak.",
        "JOIN koşulunu unutmak beklenmeyen çapraz çarpım oluşturabilir.",
        "Müşteri ve sipariş tablolarını LEFT JOIN ile sorgula.",
        "Önce kullanıcı satırı seçilir; foreign key eşleşen siparişlerle yan yana getirilir.");
    ekle(
        "Transaction ve ACID",
        "SQL",
        "PostgreSQL",
        "Orta",
        "Birden çok veritabanı işlemini tek mantıksal birim olarak yürütür; ACID özellikleri güvenilirliği açıklar.",
        "Bir hesaptan para düşüp diğerine eklemenin birlikte gerçekleşmesi.",
        "Atomicity, Consistency, Isolation, Durability; transaction commit veya rollback ile biter.",
        "BEGIN; UPDATE hesap SET bakiye=bakiye-100 WHERE id=1; COMMIT;",
        "Birden çok kaydı tutarlı güncelleme.",
        "Transaction uzun tutulursa kilit ve kaynak tüketimini artırabilir.",
        "Havale işleminde hata olursa hangi değişiklikler geri alınmalı?",
        "BEGIN değişiklikleri başlatır; hata rollback, başarılı bitiş commit.");
    ekle(
        "Normalizasyon",
        "SQL",
        "PostgreSQL",
        "Orta",
        "Tablo tekrarını azaltıp güncelleme tutarsızlıklarını önlemek için veriyi ilişkili tablolara ayırma yaklaşımıdır.",
        "Aynı adresi her sipariş satırında kopyalamak yerine müşteri kaydında tutmak.",
        "Normal formlar bağımlılıkları düzenler; performans ihtiyacıyla kontrollü denormalizasyon gerekebilir.",
        "siparis(kullanici_id, tarih), kullanici(id, eposta)",
        "Tutarlılık ve veri güncelleme güvenilirliğinde.",
        "Normalizasyon her durumda mümkün olan en çok tablo demek değildir.",
        "Müşteri bilgisini her siparişe yazmanın güncelleme anomalisini açıkla.",
        "Tekrarlanan alan belirlenir, bağımsız varlığa ayrılır ve foreign key ile ilişkilendirilir.");
    ekle(
        "Prompt'a bağlam verme",
        "AI Kullanımı",
        "Genel",
        "Başlangıç",
        "Yapay zekâya hedefi, seviyeyi, kısıtları ve denediğin çözümü açıkça iletmektir.",
        "Yeni ekip arkadaşına işi, mevcut durumu ve beklenen sonucu anlatmak.",
        "Kapsamlı istem modelin yanıt alanını daraltır; gereksiz kişisel veri ve gizli anahtar gönderilmemeli.",
        "Bu Java kodundaki NullPointerException nedenini açıkla; kodu baştan yazma, önce olası nedenleri sırala.",
        "Hata ayıklama ve adım adım öğrenme.",
        "Uzun prompt tek başına doğru cevap garantilemez.",
        "Bir konuyu seviyeni belirterek açıklatacak prompt yaz.",
        "Bağlam + hedef + kısıt + denediğim yöntem → isteği netleştirir.");
    ekle(
        "AI yanıtını doğrulama",
        "AI Kullanımı",
        "Genel",
        "Başlangıç",
        "Üretilen açıklama veya kodu güvenilir kaynak, test ve akıl yürütmeyle kontrol etmektir.",
        "Haritayı tabelalar ve gerçek yol koşullarıyla karşılaştırmak.",
        "Model çıktısı olasılıksal olabilir; resmi dokümantasyon, küçük test ve sürüm bilgisiyle doğrula.",
        "AI'dan kod için test senaryoları iste; testleri yerel ortamda çalıştır.",
        "Yanlış API, varsayım ve güvenlik sorunlarını erken bulma.",
        "Kendinden emin bir ton kanıt değildir.",
        "Bir AI cevabındaki doğrulanması gereken üç iddiayı belirle.",
        "İddiayı ayır → resmi kaynakta bul → küçük örnekle doğrula → sonucu not et.");
    ekle(
        "API anahtarını koruma",
        "AI Güvenliği",
        "Backend",
        "Başlangıç",
        "Gizli API anahtarını mobil uygulama veya kaynak kod yerine backend secret yapılandırmasında tutmaktır.",
        "Kapı anahtarını herkese açık ilan yerine güvenli kasada tutmak.",
        "İstemci uygulaması incelenebilir; sır backend'de tutulur, loglanmaz ve sızarsa iptal edilip döndürülür.",
        "AI_API_KEY environment variable ile backend'e sağlanır.",
        "Üçüncü taraf servislerine sunucu üzerinden erişme.",
        "Obfuscation veya private Git deposu mobil uygulamadaki anahtarı güvenli kılmaz.",
        "Bir anahtar repoya yanlışlıkla push edilirse ilk hangi adımları atarsın?",
        "Mobil → backend kimlik doğrulama → backend secret ile AI sağlayıcısına çağrı.");
  }

  private void ekle(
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
    if (!repo.existsByAd(ad))
      repo.save(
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
}
