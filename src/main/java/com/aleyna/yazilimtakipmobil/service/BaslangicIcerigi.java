package com.aleyna.yazilimtakipmobil.service;

import com.aleyna.yazilimtakipmobil.entity.*;
import com.aleyna.yazilimtakipmobil.repository.*;
import java.util.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

@Component
public class BaslangicIcerigi implements CommandLineRunner {
  @Autowired private OgrenmeAlaniRepository alanlar;
  @Autowired private KonuRepository konular;

  @Override
  @Transactional
  public void run(String... args) {
    Map<String, List<String[]>> icerik = new LinkedHashMap<>();
    icerik.put(
        "Backend Geliştirme",
        List.of(
            konu("Programlama Temelleri", "Değişken, koşul, döngü ve fonksiyonları basit problemler üzerinde öğren.", "Başlangıç",
                "Ön koşul yok.", "Bir problemi küçük adımlara böl; girdi, işlem ve çıktıyı belirle.", "Günlük görev listesi için adım adım algoritma taslağı hazırla.", "Başlangıç programlama ve algoritma kaynakları."),
            konu("İnternet ve HTTP Temelleri", "Tarayıcı, DNS, alan adı, barındırma, HTTP istek/yanıtı ve temel ağ kavramlarını tanı.", "Başlangıç",
                "Programlama temelleri önerilir.", "Bir web adresinin DNS çözümlemesinden HTTP yanıtına kadar izlediği yolu sırala.", "Bir web isteği için URL, method, status code ve header sözlüğü oluştur.", "MDN HTTP rehberi ve ağ temelleri dokümantasyonu."),
            konu("Terminal ve İşletim Sistemi Temelleri", "Dosya sistemi, süreç, bellek, izinler ve terminal araçlarının yazılım geliştirmedeki rolünü öğren.", "Başlangıç",
                "Dosya ve klasör kullanımı.", "Bir süreç, dosya izni ve standart girdi/çıktı senaryosunu açıkla.", "Geliştirme ortamı için güvenli bir terminal komutları başvuru notu hazırla.", "Linux man-pages ve işletim sistemi temel kaynakları."),
            konu("Java ve OOP", "Java sözdizimi, sınıf/nesne, kapsülleme, arayüz ve istisnaları öğren.", "Başlangıç",
                "Programlama temelleri.", "Bir alan modelinde sınıf, nesne ve sorumlulukları belirle.", "Kütüphane veya görev takip sistemi için sınıf sorumluluklarını tasarla.", "Oracle Java Tutorials."),
            konu("Veri Yapıları ve Algoritmalar", "Dizi, liste, yığın, kuyruk, hash map, arama ve sıralamanın kullanım alanlarını karşılaştır.", "Başlangıç",
                "Java temelleri.", "Bir arama ve sıralama örneğini elle izleyip işlem sayısını karşılaştır.", "Görevleri önceliğe göre saklayacak veri yapısını seç ve seçimini gerekçelendir.", "Algoritma ve veri yapıları öğrenme kaynakları."),
            konu("Java Koleksiyonları ve Generics", "List, Map, Set, generics ve temel karmaşıklık farklarını incele.", "Orta",
                "Java ve veri yapıları temelleri.", "Bir senaryo için uygun koleksiyonu seç ve nedenini yaz.", "Kütüphane kataloğunda arama ve tekillik kurallarını modelle.", "Oracle Java Collections dokümantasyonu."),
            konu("Java Runtime ve Eşzamanlılık", "JVM, bellek, garbage collection, thread ve eşzamanlılık risklerinin temelini öğren.", "Orta",
                "Java temelleri.", "Bir thread-safety senaryosundaki yarış durumunu adım adım açıkla.", "Bir servis için eşzamanlı isteklerde korunması gereken paylaşılan durumu belirle.", "Oracle JVM ve Java concurrency dokümantasyonu."),
            konu("Maven ve Gradle ile Bağımlılık Yönetimi", "Build aracı, bağımlılık, sürüm ve paketleme kavramlarını karşılaştır.", "Orta",
                "Java temelleri.", "Bir bağımlılığın doğrudan ve transitif gelişini incele.", "Servis için build, test ve paketleme adımlarını açıklayan süreç notu oluştur.", "Maven ve Gradle resmi kullanıcı kılavuzları."),
            konu("Git ve GitHub", "Değişiklikleri commit, branch ve pull request ile izlenebilir biçimde yönet.", "Başlangıç",
                "Terminal temelleri.", "Commit geçmişi ve branch farkını örnek akış üzerinden açıkla.", "Öğrenme notları için depo, branch ve açıklamalı commit planı oluştur.", "Git Book ve GitHub Docs."),
            konu("Java Koleksiyonları ve Generics", "List, Map, Set, generics ve temel karmaşıklık farklarını incele.", "Orta",
                "Java ve veri yapıları temelleri.", "Bir senaryo için uygun koleksiyonu seç ve nedenini yaz.", "Kütüphane kataloğunda arama ve tekillik kurallarını modelle.", "Oracle Java Collections dokümantasyonu."),
            konu("SQL ve PostgreSQL", "Tablo, anahtar, normalizasyon, JOIN ve transaction kavramlarını öğren.", "Başlangıç",
                "Programlama temelleri.", "Küçük bir şemada JOIN ve transaction akışını örnek veri üzerinden takip et.", "Kitap ve ödünç kayıtları için tablo ilişkilerini çiz.", "PostgreSQL SQL tutorial ve resmi dokümantasyonu."),
            konu("HTTP ve REST API", "Kaynak odaklı URL, HTTP methodları, durum kodu, JSON ve API sözleşmesini uygula.", "Orta",
                "HTTP ve SQL temelleri.", "Bir API senaryosunda request/response örnekleri ve hata kodları hazırla.", "Görev takip API'sinin endpoint sözleşmesini yazılı olarak tasarla.", "MDN HTTP ve OpenAPI dokümantasyonu."),
            konu("Spring Boot ve JPA", "Katmanlı yapı, dependency injection, doğrulama, JPA ve veritabanı erişimini öğren.", "Orta",
                "Java, SQL ve REST API temelleri.", "Controller, service ve repository sorumluluklarını bir istek üzerinde izle.", "Görev API'si için katmanların sorumluluk haritasını ve istek akışını çıkar.", "Spring Boot ve Spring Data JPA resmi rehberleri."),
            konu("Veritabanı tasarımı ve migration", "Şema değişikliklerini sürümleyip güvenli ve tekrarlanabilir şekilde yönet.", "Orta",
                "İlişkisel veri modelleme ve SQL.", "Bir tablo değişikliğinin mevcut kayıtlar ve geri alma planı üzerindeki etkisini değerlendir.", "Örnek şema için migration sırası ve dağıtım kontrol listesi tasarla.", "Flyway veya Liquibase ve PostgreSQL resmi dokümantasyonu."),
            konu("Test ve hata yönetimi", "Birim/entegrasyon testleri, hata yanıtları ve logların bakım sürecindeki rolünü öğren.", "Orta",
                "Spring Boot temelleri.", "Başarılı, geçersiz ve bulunamayan kayıt senaryoları için beklenen davranışı yaz.", "Bir endpoint için test kapsamı, hata sözlüğü ve log alanlarını tanımla.", "JUnit 5 ve Spring Boot Testing resmi dokümantasyonu."),
            konu("Spring Security ve JWT", "Parola saklama, authorization, token, CORS, TLS ve yaygın web risklerini tanı.", "İleri",
                "HTTP ve Spring Boot temelleri.", "401/403 farkını ve güvenli parola saklama akışını açıkla.", "Bir API rol matrisi ve tehdit kontrol listesi hazırla.", "Spring Security ve OWASP resmi kaynakları."),
            konu("REST API güvenliği", "API doğrulama, erişim sınırları, rate limiting ve hassas verinin korunmasını gözden geçir.", "İleri",
                "REST, kimlik doğrulama ve test temelleri.", "Bir endpoint için kötüye kullanım ve yetkisiz erişim senaryoları yaz.", "Bir API için güvenlik kontrol listesi ve rol/izin matrisi oluştur.", "OWASP API Security Project ve Spring Security."),
            konu("Veritabanı Performansı ve Önbellek", "İndeks, sorgu planı, N+1 ve önbellek kullanımında tutarlılık ödünleşimlerini incele.", "İleri",
                "SQL, JPA ve test temelleri.", "Örnek bir yavaş sorguda indeksin olası etkisini ve N+1 belirtisini yorumla.", "Bir okuma yoğun endpoint için ölçüm ve önbellek karar notu hazırla.", "PostgreSQL EXPLAIN ve Spring Cache dokümantasyonu."),
            konu("Dağıtım ve gözlemlenebilirlik", "Yapılandırma, CI/CD, health check, log, metrik ve temel dağıtım stratejilerini öğren.", "İleri",
                "Test, Git ve Spring Boot temelleri.", "Bir değişikliğin commit'ten dağıtıma kadar geçtiği kontrolleri sırala.", "Uygulama için dağıtım öncesi kontrol listesi ve sağlık göstergeleri belirle.", "Spring Boot Actuator ve CI sağlayıcısının resmi belgeleri."),
            konu("API dokümantasyonu ve sürümleme", "OpenAPI sözleşmesi, geriye uyumluluk ve API değişikliklerinin yönetimini öğren.", "İleri",
                "REST API tasarımı ve doğrulama.", "Bir alanı kaldırmanın istemci uyumluluğuna etkisini değerlendir.", "Bir API için endpoint örnekleri ve sürüm geçiş notu hazırla.", "OpenAPI Specification ve Swagger resmi kaynakları."),
            konu("Mimari ve Tasarım İlkeleri", "Modüler monolit, servis sınırları, SOLID ve tasarım kararlarını bağlama göre değerlendir.", "İleri",
                "Birden fazla backend modülü geliştirmiş olmak.", "Bir mimari tercihin maliyetini ve faydasını kısa karar kaydıyla anlat.", "Örnek uygulama için modül sınırları ve büyüme senaryosu çiz.", "Martin Fowler makaleleri ve resmi teknoloji mimari rehberleri.")));
    icerik.put(
        "Frontend Geliştirme",
        List.of(
            konu("HTML ve erişilebilirlik", "Anlamlı belge yapısı, semantik öğeler, formlar ve erişilebilirlik temellerini öğren.", "Başlangıç"),
            konu("CSS ve responsive tasarım", "Kutu modeli, yerleşim, tipografi ve farklı ekranlara uyumlu tasarımı incele.", "Başlangıç"),
            konu("JavaScript ve HTTP", "Değişken, fonksiyon, DOM, olaylar, async/await, Fetch API ve HTTP durumlarını öğren.", "Başlangıç"),
            konu("TypeScript temelleri", "Tipler, union türleri ve generic fonksiyonlarla istemci kodunun sözleşmesini güçlendir.", "Orta"),
            konu("Git ve GitHub", "Arayüz değişiklikleri ve proje notlarını commit ve branch ile takip et.", "Başlangıç"),
            konu("Component ve state", "React fonksiyon bileşenleri, JSX, props, state, koşullu görünüm ve listeleri incele.", "Orta"),
            konu("React Hooks ve formlar", "Temel hook'lar, form durumları, doğrulama ve bileşen yaşam döngüsünü öğren.", "Orta"),
            konu("Form ve istemci doğrulaması", "Erişilebilir hata mesajı, form state ve sunucu doğrulamasıyla tutarlı akış tasarla.", "Orta"),
            konu("Yönlendirme ve API entegrasyonu", "İstemci yönlendirmesi, API çağrısı, yükleniyor/hata/başarı durumlarını tasarla.", "Orta"),
            konu("State yönetimi ve stil ekosistemi", "Uygulama büyüdükçe state paylaşımı ve bileşen stili seçeneklerini karşılaştır.", "İleri"),
            konu("Durum yönetimi ve test", "Bileşen durumunu yönet, etkileşimleri bileşen ve uçtan uca testlerle doğrula.", "İleri"),
            konu("Performans ve erişilebilirlik", "Ölçülebilir performans iyileştirmeleri yap; klavye ve ekran okuyucu kullanımını doğrula.", "İleri"),
            konu("Performans, SSR ve ileri React", "Render performansı, hata sınırları ve sunucu tarafı render seçeneklerini değerlendir.", "İleri")));
    icerik.put(
        "Mobil Uygulama Geliştirme",
        List.of(
            new String[] {
              "Dart temelleri",
              "Dart değişkenleri, fonksiyonları ve koleksiyonları ile pratik yap.",
              "Başlangıç"
            },
            new String[] {
              "Flutter widget ve layout",
              "Ekranları widget ağacı ve uyumlu yerleşimle oluştur.",
              "Başlangıç"
            },
            new String[] {
              "Navigasyon ve formlar", "Form doğrulaması ve ekran geçişlerini uygula.", "Orta"
            },
            new String[] {
              "REST API ve durum yönetimi", "Yükleniyor, hata ve başarı durumlarını yönet.", "Orta"
            }));
    icerik.put(
        "Android Geliştirme",
        List.of(
            konu("Kotlin veya Java seçimi", "Android ekosisteminde Kotlin ve Java seçeneklerini, mevcut dil deneyimine göre değerlendir.", "Başlangıç"),
            konu("Kotlin temelleri ve OOP", "Tipler, null güvenliği, fonksiyonlar, sınıflar ve koleksiyonları öğren.", "Başlangıç"),
            konu("Android Studio ve Gradle", "Proje yapısı, build varyantları, bağımlılıklar ve IDE hata ayıklama araçlarını tanı.", "Başlangıç"),
            konu("Git ve GitHub", "Uygulama öğrenme notlarını ve sürüm değişikliklerini takip et.", "Başlangıç"),
            konu("Activity yaşam döngüsü ve yapılandırma", "Activity lifecycle, yapılandırma değişikliği ve uygulama durumunu incele.", "Orta"),
            konu("Android arayüzleri ve Fragment", "Esnek arayüz, Fragment ve bileşen sorumluluklarını öğren.", "Orta"),
            konu("Intent, Context ve uygulama kaynakları", "Ekran geçişi, sistem bileşenleri, resource ve uygulama context kavramlarını anla.", "Orta"),
            konu("Navigation ve uygulama bileşenleri", "Navigation akışı ve Android bileşenlerinin birbiriyle ilişkisini tasarla.", "Orta"),
            konu("Room ve yerel veri", "Room, LiveData/Flow ve veri bağlama seçenekleriyle yerel veri akışını planla.", "Orta"),
            konu("WorkManager ve arka plan işleri", "Kısıtlı ve ertelenebilir işler için yaşam döngüsü ve yeniden deneme davranışını incele.", "Orta"),
            konu("Coroutines ve eşzamanlılık", "Coroutine, thread, bellek ve eşzamanlılık konularında güvenli kullanım ilkelerini öğren.", "İleri"),
            konu("Test ve dependency injection", "JUnit, Espresso, dependency injection ve uygulama test piramidini incele.", "İleri"),
            konu("Android güvenliği ve yayınlama", "Uygulama izinleri, güvenli depolama, yapılandırma ve yayın öncesi kontrolleri öğren.", "İleri")));
    icerik.put(
        "Java Programlama Dili",
        List.of(
            konu("Java temelleri", "Sözdizimi, veri tipleri, değişkenler, koşullar, döngüler ve fonksiyonlarla problem çöz.", "Başlangıç"),
            konu("Java dizileri ve metotlar", "Diziler, metot parametreleri, dönüş değerleri ve erişim kapsamını öğren.", "Başlangıç"),
            konu("Java ve OOP", "Sınıf, nesne, kapsülleme, kalıtım ve arayüzlerin kullanımını değerlendir.", "Başlangıç"),
            konu("Java istisnaları ve dosyalar", "Hata türleri, exception handling ve dosya işlemlerini kontrollü biçimde ele al.", "Başlangıç"),
            konu("Veri yapıları ve algoritmalar", "Dizi, bağlı liste, yığın, kuyruk, hash table, ağaç ve sıralama kavramlarını incele.", "Orta"),
            konu("Java Collections ve Generics", "Koleksiyon seçimi, generic tip güvenliği ve temel karmaşıklık farklarını karşılaştır.", "Orta"),
            konu("Java paketleri, API ve serialization", "Paketleme, standart API, dosya/ağ iletişimi ve serialization risklerini öğren.", "Orta"),
            konu("Java Streams ve lambdalar", "Lambda, stream pipeline ve veri dönüşümünde okunabilir tasarımı değerlendir.", "Orta"),
            konu("JVM, bellek ve garbage collection", "JVM çalışma modeli, heap/stack, bellek yönetimi ve garbage collection kavramlarını anla.", "İleri"),
            konu("Java thread ve concurrency", "Thread, synchronization, race condition ve eşzamanlılık ilkelerini incele.", "İleri"),
            konu("Maven, Gradle ve Java testleri", "Bağımlılık yönetimi, build araçları, JUnit ve test edilebilir tasarımı öğren.", "Orta"),
            konu("Java ekosistemi ve Spring'e giriş", "JDBC/JPA, logging ve Spring Boot'un Java uygulamasındaki yerini tanı.", "İleri")));
    icerik.put(
        "Python Programlama Dili",
        List.of(
            konu("Python temelleri", "Sözdizimi, veri tipleri, değişkenler, koşullar, döngüler ve fonksiyonlarla problem çöz.", "Başlangıç"),
            konu("Python koleksiyonları", "List, tuple, set, dictionary ve comprehension yapılarını uygun senaryolarda kullan.", "Başlangıç"),
            konu("Python modülleri ve hata yönetimi", "Modül, paket, dosya, exception ve standart kütüphane kullanımını öğren.", "Başlangıç"),
            konu("Python sınıfları ve OOP", "Sınıf, kalıtım, özel metotlar ve nesne sorumluluklarını değerlendir.", "Orta"),
            konu("Iterator, generator ve decorator", "Tembel değerlendirme, iterator protokolü, decorator ve lambda kavramlarını incele.", "Orta"),
            konu("Python veri yapıları ve algoritmalar", "Dizi, linked list, heap, stack, queue, hash table, ağaç ve recursion konularını öğren.", "Orta"),
            konu("Git ve GitHub", "Öğrenme ve proje kayıtlarını sürüm kontrolüyle takip et.", "Başlangıç"),
            konu("Python paket ve ortam yönetimi", "Sanal ortam, pip ve paket sürümlerini tekrarlanabilir biçimde yönet.", "Orta"),
            konu("Python testleri ve kalite", "unittest/pytest, test kapsamı ve otomatik biçim/kalite kontrollerini tanı.", "Orta"),
            konu("Python web frameworkleri", "Django, Flask ve FastAPI'nin kullanım alanları ile senkron/asenkron yaklaşımları karşılaştır.", "İleri"),
            konu("Python async ve ileri konular", "async/await, eşzamanlılık ve uygulama performansı konularını ihtiyaca göre değerlendir.", "İleri")));
    icerik.put(
        "React Geliştirme",
        List.of(
            konu("JavaScript ve JSX", "Modern JavaScript, JSX ve React bileşenleri için gereken dil temellerini tazele.", "Başlangıç"),
            konu("React bileşenleri ve props/state", "Fonksiyon bileşenleri, props, state ve bileşen kompozisyonunu öğren.", "Başlangıç"),
            konu("Koşullu görünüm, listeler ve lifecycle", "Koşullu render, key kullanımı ve component yaşam döngüsü kavramlarını incele.", "Başlangıç"),
            konu("React Hooks", "useState, useEffect, useRef, useMemo, useCallback ve useReducer kullanım kararlarını öğren.", "Orta"),
            konu("Context, refs ve özel hook'lar", "Paylaşılan state, DOM referansları ve tekrar kullanılabilir hook tasarımını değerlendir.", "Orta"),
            konu("React yönlendirme ve API çağrıları", "Router, istemci veri erişimi ve yükleniyor/hata durumlarını planla.", "Orta"),
            konu("Formlar ve doğrulama", "Controlled form, istemci doğrulaması ve form kütüphanelerinin rolünü karşılaştır.", "Orta"),
            konu("State yönetimi ve tasarım sistemleri", "Context, Redux/MobX ve UI kütüphanelerinin kullanım alanlarını tanı.", "Orta"),
            konu("React testleri", "Bileşen testleri, kullanıcı etkileşimleri ve uçtan uca test yaklaşımını öğren.", "Orta"),
            konu("SSR, SSG ve React performansı", "Next.js benzeri sunucu render, statik üretim ve performans ilkelerini incele.", "İleri"),
            konu("React ileri mimarisi", "Error boundary, portal, yüksek seviyeli bileşenler ve render mimarisini değerlendir.", "İleri")));
    icerik.put(
        "Yapay Zekâ ve Makine Öğrenmesi",
        List.of(
            konu("Python temelleri", "Python sözdizimi, veri tipleri, koşullar, döngüler ve fonksiyonlarla problem çöz.", "Başlangıç"),
            konu("Python veri yapıları ve modüller", "Liste, sözlük, küme, dosya, modül ve hata yönetiminin temel kullanımını öğren.", "Başlangıç"),
            konu("Algoritma ve nesne yönelimli programlama", "Arama/sıralama ve sınıf tabanlı modellemeyi Python örneklerinde incele.", "Başlangıç"),
            konu("Git ve GitHub", "Notlarını ve proje ilerlemeni commit ve branch kullanarak düzenli takip et.", "Başlangıç"),
            konu("SQL ve Veritabanı Temelleri", "SELECT, filtreleme, GROUP BY, JOIN, CTE, indeks ve ilişkisel şema temellerini öğren.", "Başlangıç",
                "Python temelleri.", "Küçük bir müşteri/sipariş şemasında sorgu sonucunu adım adım yorumla.", "Bir analitik soruyu tablo ilişkisi, sorgu taslağı ve beklenen sonuçla açıkla.", "PostgreSQL resmi SQL dokümantasyonu."),
            konu("Keşifsel Veri Analizi (EDA)", "Veri şeması, profil çıkarma, görselleştirme, eksik değer, aykırı değer ve leakage risklerini incele.", "Başlangıç",
                "Python temelleri ve tablo verisi.", "Bir veri kümesinin kolon, boş değer, dağılım ve aykırı değer özetini planla.", "Açık bir veri kümesi için EDA rapor taslağı ve veri kalite bulguları hazırla.", "pandas User Guide ve Matplotlib resmi dokümantasyonu."),
            konu("Veri analizi", "NumPy ve pandas ile veriyi yükle, dönüştür, birleştir ve raporlanabilir özete hazırla.", "Başlangıç"),
            konu("Olasılık ve istatistik", "Özet istatistik, dağılım, örnekleme, koşullu olasılık ve belirsizliği yorumla.", "Başlangıç"),
            konu("Lineer Cebir ve Optimizasyon Temelleri", "Vektör, matris, çarpım, türev, gradyan ve optimizasyonun model öğrenmesindeki rolünü kavra.", "Orta",
                "Temel cebir ve olasılık/istatistik.", "Bir vektör ve matris gösteriminin veri/model içindeki anlamını örnekle açıkla.", "Model hatasını azaltma sürecinde parametre, loss ve gradient ilişkisini kavram haritasına dök.", "Khan Academy ve 3Blue1Brown lineer cebir öğrenme kaynakları."),
            konu("Özellik mühendisliği", "Eksik değer, kategorik alan, ölçek ve aykırı değer işlemlerini veri sızıntısı oluşturmadan planla.", "Orta"),
            konu("Veri bölme ve sızıntıyı önleme", "Eğitim, doğrulama ve test verisini doğru ayır; geleceğe veya etikete sızan bilgiyi tespit et.", "Orta"),
            konu("Makine öğrenmesine giriş", "Eğitim, doğrulama ve test ayrımını yap; temel modellerin ne öğrendiğini açıkla.", "Orta"),
            konu("Sınıflandırma ve regresyon", "Probleme uygun temel model türünü seç ve tahmin hatalarını incele.", "Orta"),
            konu("Model değerlendirme", "Uygun metrikleri seç; sınıf dengesizliği, eşik ve hata türlerinin etkisini yorumla.", "Orta"),
            konu("Denetimsiz öğrenme", "Kümeleme ve boyut indirgeme sonuçlarını amaç ve sınırlılıklarıyla değerlendir.", "Orta"),
            konu("Derin öğrenme temelleri", "Katman, kayıp fonksiyonu, optimizasyon ve aşırı öğrenme kavramlarını açıkla.", "İleri"),
            konu("Bilgisayarlı Görüye Kısa Bir Giriş", "Görüntü sınıflandırma, nesne tespiti, segmentasyon, YOLO, veri artırma ve transfer learning kavramlarını tanı.", "İleri",
                "Python, EDA, makine öğrenmesi ve derin öğrenme temelleri.", "Sınıflandırma, tespit ve segmentasyonun girdi/çıktılarını karşılaştır.", "Görsel bir problem için veri etiketi, değerlendirme ölçütü ve hata senaryolarını tasarla.", "PyTorch Tutorials ve OpenCV resmi dokümantasyonu."),
            konu("Doğal Dil İşleme (NLP)", "Metin ön işleme, tokenization, kök analizi, TF-IDF, embedding ve temel NLP görevlerini incele.", "İleri",
                "Python, istatistik ve makine öğrenmesi temelleri.", "Tokenization, stemming ve embedding adımlarının metin temsiline etkisini açıkla.", "Metin sınıflandırma veya arama problemi için veri ve metrik planı oluştur.", "Hugging Face NLP Course ve spaCy resmi dokümantasyonu."),
            konu("Üretken Yapay Zekâ ve Büyük Dil Modelleri", "LLM çalışma mantığı, tokenization, context window, inference, prompt engineering ve hallucination risklerini öğren.", "İleri",
                "Python, NLP ve makine öğrenmesi temelleri önerilir.", "Bir üretken model isteğinde token, context ve inference adımlarını sırala.", "Bir iş senaryosu için beklenen çıktı, doğrulama ölçütü ve insan kontrolü tanımla.", "Hugging Face Course ve sağlayıcıların resmi API rehberleri."),
            konu("Üretken yapay zekâ ve RAG", "Üretken model API entegrasyonu, prompt tasarımı, context window, inference ve halüsinasyon kontrolüne giriş.", "İleri",
                "Üretken yapay zekâ ve büyük dil modeli kavramları.", "Model yanıtının kaynak ve doğrulama ihtiyacını belirle.", "Bir kullanıcı isteği için prompt, beklenen yanıt biçimi ve insan kontrol adımı tasarla.", "Üretken model sağlayıcılarının resmi API rehberleri."),
            konu("RAG ve Ajan Tabanlı Sistemler", "Chunking, embedding, retrieval, bağlam yönetimi, tool kullanımı, ajan sınırları ve değerlendirmeyi tanı.", "İleri",
                "LLM temelleri ve veri hazırlama.", "RAG hattında kaynağın kullanıcı yanıtına nasıl taşındığını izlenebilir adımlarla açıkla.", "Belge tabanlı soru-cevap sistemi için kaynak, erişim kontrolü ve değerlendirme planı çiz.", "Vektör arama ve LLM sağlayıcılarının resmi rehberleri."),
            konu("Fine-Tuning ve PEFT/LoRA", "Fine-tuning kararını, eğitim/veri değerlendirmesini, PEFT/LoRA ve regresyon testlerini kavra.", "İleri",
                "LLM temelleri ve model değerlendirme.", "Prompting, RAG ve fine-tuning seçeneklerini maliyet/veri ihtiyacına göre karşılaştır.", "Uyarlanmış model için eğitim verisi kalite kontrolü ve regresyon değerlendirme planı hazırla.", "Hugging Face PEFT resmi dokümantasyonu."),
            konu("Sorumlu yapay zekâ", "Yanlılık, gizlilik, açıklanabilirlik, insan denetimi ve güvenli kullanım ilkelerini değerlendir.", "İleri"),
            konu("Model dağıtımı ve izleme", "Model sürümü, girdi doğrulaması, performans takibi ve kayma sinyallerini tanımla.", "İleri"),
            konu("MLOps, LLMOps ve Deployment", "Model dağıtımı, sürümleme, izleme, güvenlik, maliyet ve üretim geri bildirimini yönetme ilkelerini öğren.", "İleri",
                "Model değerlendirme ve temel API/servis kavramları.", "Bir model değişikliği için kalite, gecikme, maliyet ve güvenlik kontrollerini sırala.", "Canlıya çıkış, izleme ve geri alma ölçütleri içeren model operasyon planı oluştur.", "MLflow ve Kubernetes resmi dokümantasyonu.")));
    icerik.put(
        "Veri Mühendisliği",
        List.of(
            konu("Veriyle çalışma ve elektronik tablolar", "Satır, sütun, veri tipi ve temel özetleri gerçek bir açık veri kümesi üzerinde incele.", "Başlangıç"),
            konu("SQL ile veri sorgulama", "Filtreleme, gruplama, JOIN ve alt sorgularla bir iş sorusunu yanıtla.", "Başlangıç"),
            konu("Python ile veri işleme", "Dosyalardan veri oku, dönüştür ve tekrar çalıştırılabilir küçük görevler oluştur.", "Başlangıç"),
            konu("Git ve GitHub", "Veri sözlüğü ve proje notlarını commit ve branch ile düzenli takip et.", "Başlangıç"),
            konu("İlişkisel veri modelleme", "Normalizasyon, anahtarlar ve indeksleri kullanım senaryosuna göre seç.", "Orta"),
            konu("ETL ve veri hatları", "Kaynak veriyi al, dönüştür, doğrula ve hedef tabloya güvenli biçimde yükle.", "Orta"),
            konu("Veri ambarı ve boyutsal modelleme", "Fact/dimension tablolarıyla analitik sorgulara uygun model kur.", "Orta"),
            konu("Veri kalitesi ve gözlemlenebilirlik", "Eksik, yinelenen ve geciken veriler için ölçüm ve uyarı kuralları tanımla.", "Orta"),
            konu("İş akışı orkestrasyonu", "Bağımlı veri görevlerini zamanla, tekrar deneme ve hata durumlarını yönet.", "İleri"),
            konu("Dağıtık veri işleme", "Bölümleme, paralellik ve veri hacmi arttığında ölçeklenebilirlik ilkelerini incele.", "İleri"),
            konu("Gizlilik, erişim ve veri yönetişimi", "En az yetki, kişisel veri minimizasyonu ve veri kökeni takibini uygula.", "İleri")));
    icerik.put(
        "Veri Analistliği",
        List.of(
            konu("Elektronik Tablo ve Excel Temelleri", "Hücre, veri tipi, tablo, sıralama, filtre ve temel formüllerle analiz tablosu düzenle.", "Başlangıç",
                "Ön koşul yok.", "Dağınık bir tablo için doğru başlık, tip ve filtre adımlarını belirle.", "Satış verisi için temiz, filtrelenebilir ve özetlenebilir bir çalışma kitabı planla.", "Microsoft Excel resmi yardım ve eğitim kaynakları."),
            konu("İş Sorusu, KPI ve Analitik Düşünme", "Belirsiz iş ihtiyacını ölçülebilir soru, metrik ve analiz kapsamına dönüştür.", "Başlangıç",
                "Elektronik tablo ve temel aritmetik.", "Bir iş sorusu için metrik, payda, zaman aralığı ve segmentleri yaz.", "Satış düşüşü senaryosu için analiz soruları ve KPI tanımı hazırla.", "Microsoft Learn Power BI iş analitiği ve ölçümleme rehberleri."),
            konu("SQL ile Sorgulamaya Giriş", "SELECT, WHERE, ORDER BY, NULL ve temel tiplerle tablodan doğru kayıtları seç.", "Başlangıç",
                "Tablo, satır ve sütun kavramları.", "Bir istek için filtre koşullarını ve beklenen satırları tarif et.", "Müşteri tablosu için filtreleme ve sıralama senaryoları oluştur.", "PostgreSQL resmi SQL dokümantasyonu."),
            konu("SQL Gruplama ve İlişkili Tablolar", "GROUP BY, aggregate, JOIN, CTE ve alt sorgularla analitik sorulara yanıt ver.", "Başlangıç",
                "SQL SELECT ve filtreleme.", "JOIN türlerinin ve grup seviyesinin sonuç sayısına etkisini örnekle.", "Sipariş ve müşteri tablolarından aylık satış özetinin sorgu planını yaz.", "PostgreSQL SQL tutorial."),
            konu("Python Ortamı, Değişkenler ve Veri Tipleri", "Python ortamı, print, değişken, sayı, metin, boolean ve tip dönüşümünü öğren.", "Başlangıç",
                "Temel bilgisayar kullanımı ve dosya/klasör bilgisi.", "Bir iş kaydındaki alanları uygun Python veri tipleriyle eşleştir.", "Satış kaydı örneğinde değişken adı, veri tipi ve dönüşüm tablosu hazırla.", "Python resmi tutorial."),
            konu("Python Operatörleri ve Koşullar", "Aritmetik/mantıksal karşılaştırma ve if/elif/else ile karar akışını kur.", "Başlangıç",
                "Python değişkenleri ve temel veri tipleri.", "Bir kampanya kuralını koşul adımlarına ayır.", "Siparişleri tutar ve durumuna göre sınıflandırma kurallarını yaz.", "Python resmi tutorial: control flow."),
            konu("Python Döngüler ve Fonksiyonlar", "for/while döngüleri, fonksiyon, parametre ve dönüş değeriyle tekrarlı işi düzenle.", "Başlangıç",
                "Python operatörleri ve koşullar.", "Bir toplama/özetleme işini döngü ve fonksiyon adımlarıyla açıkla.", "Tekrarlanan KPI hesabını girdi ve çıktı tanımı olan fonksiyon taslağına dönüştür.", "Python resmi tutorial: functions and control flow."),
            konu("Python Koleksiyonları, Dosyalar ve Hatalar", "List, dict, set, dosya okuma, exception ve modül kullanımını temel örneklerde öğren.", "Başlangıç",
                "Python değişken, döngü ve fonksiyonları.", "Birden çok kaydı hangi koleksiyonda tutacağını gerekçelendir.", "CSV dosyasından kayıt okuma ve hatalı satırı raporlama adımlarını tasarla.", "Python resmi tutorial: data structures, files and errors."),
            konu("NumPy ve pandas Temelleri", "Dizi ve DataFrame kavramlarıyla tabloyu seç, dönüştür, birleştir ve özetle.", "Başlangıç",
                "Python koleksiyonları ve fonksiyonlar.", "DataFrame kolon tipi, satır filtresi ve grup özetini yorumla.", "Bir CSV satış tablosu için pandas analiz akışını ve çıktıları planla.", "NumPy ve pandas resmi kullanıcı rehberleri."),
            konu("Veri Temizleme ve Kalite", "Eksik/tekrarlı/hatalı kayıtları, tip uyumsuzluğunu ve aykırı değerleri fark edip ele al.", "Orta",
                "SQL ve pandas temelleri.", "Bir kalite sorununun analiz sonucunu nasıl bozacağını örnekle.", "Veri kalite kontrol listesi ve temizleme karar günlüğü hazırla.", "pandas missing data ve data cleaning rehberleri."),
            konu("Keşifsel Veri Analizi ve Görselleştirme", "Dağılım, segment, zaman eğilimi ve ilişkileri grafik/özet tablolarla keşfet.", "Orta",
                "Temiz tablo verisi, pandas ve temel grafik okuma.", "Bir dağılımı uygun grafik türüyle eşleştir ve olası yanıltıcı eksenleri belirt.", "Açık veri kümesi için EDA raporunun grafik ve bulgu başlıklarını belirle.", "Matplotlib ve Seaborn resmi dokümantasyonu."),
            konu("Olasılık ve Temel İstatistik", "Ortalama/medyan, yayılım, olasılık ve dağılım kavramlarını iş verisiyle yorumla.", "Orta",
                "Temel aritmetik ve veri özeti.", "Aykırı değerlerin ortalama ve medyan üzerindeki etkisini karşılaştır.", "Metrik raporu için uygun özet istatistikleri seç ve gerekçelendir.", "SciPy Statistics tutorial ve Khan Academy istatistik kaynakları."),
            konu("Hipotez Testi ve A/B Deneyleri", "Hipotez, örneklem, p-değeri, güven aralığı ve A/B testinin sınırlılıklarını öğren.", "Orta",
                "Olasılık, örnekleme ve temel istatistik.", "Bir A/B senaryosunda kontrol/deney grubu ve başarı metriğini tanımla.", "Örnek bir ürün deneyi için hipotez, süre riski ve karar ölçütü taslağı hazırla.", "Microsoft experimentation platform ve SciPy istatistik rehberleri."),
            konu("Korelasyon ve Regresyona Giriş", "Değişkenler arası ilişki, korelasyon ve basit regresyon sonuçlarını yorumla.", "Orta",
                "Temel istatistik ve görselleştirme.", "Korelasyonun nedensellik anlamına gelmediği bir örnek açıkla.", "Bir iş metriğini etkileyebilecek değişkenler ve karıştırıcı faktörler listesi hazırla.", "scikit-learn linear models user guide."),
            konu("Power BI ve Tableau ile BI Raporlama", "Model, ölçü, filtre, dashboard ve görsel anlatımın temel farklarını öğren.", "Orta",
                "SQL/pandas özetleri ve grafik okuma.", "Bir dashboard kullanıcısının sorusuna uygun grafik ve filtre seç.", "Satış veya müşteri davranışı için dashboard sayfa planı oluştur.", "Microsoft Learn Power BI ve Tableau resmi öğrenme kaynakları."),
            konu("Analiz Sonuçlarını Anlatma ve İş Önerisi", "Bulguyu bağlam, kanıt, sınırlılık ve uygulanabilir öneriyle paydaşlara sun.", "Orta",
                "EDA, istatistik ve temel dashboard bilgisi.", "Bir grafikten çıkarılabilecek ve çıkarılamayacak sonuçları ayır.", "Yönetici özeti, 3 temel bulgu ve takip ölçütü içeren rapor taslağı yaz.", "Microsoft Learn data storytelling ve rapor tasarımı kaynakları."),
            konu("Veri Analisti Portföy Projeleri", "Müşteri davranışı, satış eğilimi ve veri temizleme çalışmalarını uçtan uca belgele.", "Orta",
                "SQL, pandas, istatistik ve görselleştirme temelleri.", "Bir proje için soru, veri kaynağı, kalite riski ve başarı ölçütü belirle.", "Satış trendi veya müşteri segmentasyonu analizi için rapor/portföy planı hazırla.", "Kamuya açık veri kümeleri ve kullanılan araçların resmi dokümantasyonu."),
            konu("Büyük Veri ve Bulut Analitiğine Giriş", "Hadoop/Spark ve BigQuery gibi platformların ne zaman gerektiğini kavramsal olarak tanı.", "İleri",
                "SQL, pandas ve veri modeli temelleri.", "Tek makine analiziyle dağıtık işleme arasındaki ihtiyacı karşılaştır.", "Büyük hacimli analitik senaryosu için veri hacmi, maliyet ve platform karar notu hazırla.", "Apache Spark ve Google BigQuery resmi dokümantasyonu.")));
    icerik.put(
        "Siber Güvenlik",
        List.of(
            new String[] {
              "Ağ temelleri", "TCP/IP, DNS ve HTTP iletişiminin temelini öğren.", "Başlangıç"
            },
            new String[] {
              "Linux ve terminal",
              "Dosya izinleri, süreçler ve temel komutlarla çalış.",
              "Başlangıç"
            },
            new String[] {
              "Web güvenliği",
              "Kimlik doğrulama ve yaygın web risklerini kontrollü laboratuvarda öğren.",
              "Orta"
            },
            new String[] {
              "Güvenli kod ve test",
              "Girdi doğrulama, loglama ve güvenlik testlerini uygula.",
              "Orta"
            }));
    ekle(icerik, "Mobil Uygulama Geliştirme",
        konu("Dart nesne yönelimli programlama", "Sınıflar, null safety ve async/await kullanarak test edilebilir Dart kodu yaz.", "Orta"),
        konu("Yerel veri saklama", "Çevrimdışı kullanım için kalıcı veri ve senkronizasyon durumlarını tasarla.", "Orta"),
        konu("Mobil test ve hata ayıklama", "Widget testleri, cihaz boyutları ve ağ hataları için doğrulama senaryoları kur.", "İleri"),
        konu("Yayınlama ve güvenli yapılandırma", "Gizli anahtarları kaynak kod dışında tutarak uygulama paketini yayınlamaya hazırla.", "İleri"));
    ekle(icerik, "Siber Güvenlik",
        konu("Kimlik doğrulama ve oturum güvenliği", "Parola saklama, token ömrü ve oturum iptalini güvenli tasarla.", "Orta"),
        konu("Ağ trafiği ve TLS", "Sertifika doğrulaması ve şifreli bağlantıların temelini güvenli laboratuvarda incele.", "Orta"),
        konu("Güvenlik testleri ve tehdit modelleme", "Varlık, tehdit ve riskleri tanımlayıp savunma testlerini kontrollü ortamda yap.", "İleri"),
        konu("Olay müdahalesi ve log analizi", "Güvenlik olaylarını zaman çizelgesi ve kanıt bütünlüğüyle analiz et.", "İleri"));
    for (String alanAdi : icerik.keySet()) {
      List<String[]> genislet = new ArrayList<>(icerik.get(alanAdi));
      if (genislet.stream().noneMatch(x -> x[0].equals("Git ve GitHub")))
        genislet.add(
            new String[] {
              "Git ve GitHub",
              "Kod değişikliklerini güvenli biçimde kaydetme ve ekip çalışması temelleri.",
              "Başlangıç"
            });
      icerik.put(alanAdi, genislet);
    }
    for (var e : icerik.entrySet()) {
      OgrenmeAlani alan =
          alanlar
              .findByAd(e.getKey())
              .orElseGet(
                  () ->
                      alanlar.save(
                          new OgrenmeAlani(
                              e.getKey(),
                              e.getKey() + " için seviyeye göre sıralı öğrenme yolu.")));
      alan.sirayiGuncelle(alanSirasi(e.getKey()));
      alan.kategoriyiGuncelle(alanKategorisi(e.getKey()));
      Map<String, Konu> mevcut = new HashMap<>();
      konular.findByAlanIdOrderBySira(alan.getId()).forEach(k -> mevcut.put(k.getBaslik(), k));
      int sira = 1;
      String onceki = "Başlangıç";
      for (String[] k : e.getValue()) {
        String onKosullar = k.length > 3 ? k[3] : "Ön koşul: " + onceki + ". Önce " + k[0]
            + " kavramını kendi cümlelerinle açıkla.";
        String alistirma = k.length > 4 ? k[4] : "Alıştırma: " + k[0]
            + " için bir örnek incele ve sonucu adım adım açıkla.";
        String proje = k.length > 5 ? k[5] : "Proje adımı: " + k[0]
            + " bilgisini küçük bir projede kullan; normal ve sınır durumlarını kontrol et.";
        String kaynak = k.length > 6 ? k[6] : "Kaynak: " + e.getKey() + " / " + k[0]
            + " için resmî dokümantasyonu incele.";
        Konu konu = mevcut.get(k[0]);
        if (konu == null) {
          konu = new Konu(alan, k[0], k[1], k[2], sira, onKosullar, alistirma, proje, kaynak);
          konular.save(konu);
        } else {
          konu.rotaGuncelle(k[1], k[2], sira, onKosullar, alistirma, proje, kaynak);
        }
        onceki = k[0];
        sira++;
      }
    }
  }

  private void ekle(Map<String, List<String[]>> icerik, String alan, String[]... konular) {
    List<String[]> genisletilmis = new ArrayList<>(icerik.get(alan));
    genisletilmis.addAll(Arrays.asList(konular));
    icerik.put(alan, genisletilmis);
  }

  private String[] konu(String baslik, String aciklama, String seviye) {
    return new String[] {baslik, aciklama, seviye};
  }

  private String[] konu(
      String baslik,
      String aciklama,
      String seviye,
      String onKosullar,
      String alistirma,
      String proje,
      String kaynak) {
    return new String[] {baslik, aciklama, seviye, onKosullar, alistirma, proje, kaynak};
  }

  private int alanSirasi(String alan) {
    return switch (alan) {
      case "Android Geliştirme" -> 1;
      case "Backend Geliştirme" -> 2;
      case "Frontend Geliştirme" -> 3;
      case "Java Programlama Dili" -> 4;
      case "Python Programlama Dili" -> 5;
      case "React Geliştirme" -> 6;
      case "Veri Analistliği" -> 7;
      case "Yapay Zekâ ve Makine Öğrenmesi" -> 8;
      case "Veri Mühendisliği" -> 9;
      case "Mobil Uygulama Geliştirme" -> 10;
      case "Siber Güvenlik" -> 11;
      default -> 99;
    };
  }

  private String alanKategorisi(String alan) {
    return switch (alan) {
      case "Java Programlama Dili", "Python Programlama Dili" -> "Programlama Dilleri";
      case "React Geliştirme" -> "Frontend Geliştirme";
      default -> "Kariyer Alanları";
    };
  }
}
