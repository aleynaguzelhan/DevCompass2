package com.aleyna.yazilimtakipmobil.service;

import com.aleyna.yazilimtakipmobil.entity.*;
import com.aleyna.yazilimtakipmobil.repository.*;
import java.util.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

@Component
public class GitBaslangicIcerigi implements CommandLineRunner {
  @Autowired private GitDersiRepository dersler;
  @Autowired private OgrenmeKaynagiRepository kaynaklar;

  @Override
  @Transactional
  public void run(String... args) {
    if (dersler.count() == 0) {
      String[][] d = {
        {
          "Git ve GitHub farkı",
          "Git yerel sürüm kontrol aracıdır; GitHub Git depolarını barındıran işbirliği servisidir.",
          "git --version",
          "Git'in kurulu olduğunu doğrula; Git'i GitHub hesabı ile karıştırma.",
          "Git komutu sürüm bilgisini verir."
        },
        {
          "Repository oluştur ve kopyala",
          "Repository proje geçmişini ve dosya sürümlerini tutar.",
          "git init\ngit clone <adres>",
          "Yeni klasörde git init çalıştır; status ile depo durumunu gör.",
          ".git dizini oluşur ve git status depo bilgisini gösterir."
        },
        {
          "Durumu ve farkları incele",
          "status çalışma ağacı ve staging durumunu; diff içerik farkını gösterir.",
          "git status\ngit diff",
          "Bir dosyada satır değiştir ve değişikliği commit etmeden önce incele.",
          "Diff yalnızca yaptığın satır değişikliklerini gösterir."
        },
        {
          "Stage ve commit",
          "Stage bir sonraki commit'e girecek değişiklikleri seçer; commit yerel geçmişe kayıt ekler.",
          "git add README.md\ngit commit -m \"README ekle\"",
          "README oluştur, stage et ve amacını anlatan commit mesajıyla kaydet.",
          "git status çalışma ağacının temiz olduğunu bildirir."
        },
        {
          "Log ve geçmişten inceleme",
          "Log commit geçmişini; show belirli commit ayrıntısını gösterir.",
          "git log --oneline\ngit show <commit>",
          "Oluşturduğun commit'i geçmişte bul ve değişen dosyaları incele.",
          "Commit mesajı ve içerik geçmişte görünür."
        },
        {
          "Branch ile çalış",
          "Branch geliştirme çizgisini ana akıştan ayırır.",
          "git switch -c yeni-ozellik\ngit branch",
          "Yeni branch'te bir dosya düzenle; branch adını ve HEAD'i kontrol et.",
          "Yeni commit yalnızca seçili branch'e eklenir."
        },
        {
          "Uzak depoya gönder ve al",
          "push yerel commit'leri uzak depoya gönderir; fetch uzak bilgiyi alır; pull fetch ve birleştirme uygular.",
          "git push -u origin yeni-ozellik\ngit fetch\ngit pull",
          "Feature branch'i uzak depoya gönder. Kullanmadan önce pull'un mevcut branch'e etkisini açıkla.",
          "Uzak branch GitHub'da görünür."
        },
        {
          "Merge ve conflict çözümü",
          "Merge bir branch değişikliklerini diğerine birleştirir; aynı satırlardaki çakışma elle çözülür.",
          "git switch main\ngit merge yeni-ozellik",
          "Aynı satırı iki branch'te değiştirerek kontrollü conflict oluştur ve çöz.",
          "Conflict marker'ları kaldırılır, doğru içerik commit edilir."
        },
        {
          "GitHub Pull Request ve inceleme",
          "Pull request branch değişikliklerini tartışma ve inceleme ile hedef branch'e önermeyi sağlar.",
          "GitHub arayüzünde Compare & pull request",
          "Açıklama, değişiklik özeti ve test adımlarıyla PR taslağı hazırla.",
          "Reviewer değişiklikleri görür; merge öncesi inceleme tamamlanır."
        },
        {
          ".gitignore ve gizli bilgileri koru",
          ".gitignore izlenmemesi gereken dosyaları belirtir; daha önce commit edilmiş sırları gizlemez.",
          "printf '.env\\n' >> .gitignore\ngit status",
          "Örnek .env dosyasını ignore et; gerçek API key'i asla commit etme.",
          ".env untracked listede görünmez; daha önce push edilmiş sır iptal edilip yenilenir."
        }
      };
      int s = 1;
      for (String[] x : d)
        dersler.save(new GitDersi(x[0], s < 5 ? "Başlangıç" : "Orta", s++, x[1], x[2], x[3], x[4]));
    }
    kaynak(
        "Git Reference",
        "https://git-scm.com/docs",
        "Genel",
        "Git",
        "Git komutları",
        "Başlangıç",
        "Git komutlarının resmî referans dokümantasyonu.");
    kaynak(
        "GitHub Docs",
        "https://docs.github.com/",
        "Genel",
        "GitHub",
        "Pull request ve repository",
        "Başlangıç",
        "GitHub'ın resmî ürün ve iş akışı belgeleri.");
    kaynak(
        "Java Documentation",
        "https://docs.oracle.com/en/java/",
        "Backend",
        "Java",
        "Java dili",
        "Başlangıç",
        "Java platformu için resmî dokümantasyon.");
    kaynak(
        "Python Documentation",
        "https://docs.python.org/3/",
        "AI/ML",
        "Python",
        "Python dili",
        "Başlangıç",
        "Python 3 resmî dokümantasyonu.");
    kaynak(
        "cppreference",
        "https://en.cppreference.com/w/",
        "Genel",
        "C++",
        "C++ referansı",
        "Orta",
        "C++ standart kütüphanesi ve dil özellikleri başvuru kaynağı.");
    kaynak(
        "Flutter Documentation",
        "https://docs.flutter.dev/",
        "Mobil Uygulama",
        "Flutter",
        "Flutter geliştirme",
        "Başlangıç",
        "Flutter resmî dokümantasyon ve öğrenme rehberleri.");
    kaynak(
        "Spring Boot",
        "https://docs.spring.io/spring-boot/",
        "Backend",
        "Spring Boot",
        "Spring Boot",
        "Başlangıç",
        "Spring Boot resmî referans dokümantasyonu.");
    kaynak(
        "PostgreSQL Documentation",
        "https://www.postgresql.org/docs/",
        "Backend",
        "PostgreSQL",
        "SQL ve veritabanı",
        "Başlangıç",
        "PostgreSQL resmî dokümantasyonu.");
    kaynak(
        "MDN Web Docs",
        "https://developer.mozilla.org/",
        "Frontend",
        "Web",
        "HTML, CSS ve JavaScript",
        "Başlangıç",
        "Web platformu teknolojileri için kapsamlı başvuru.");
    kaynak(
        "Maven Guides",
        "https://maven.apache.org/guides/",
        "Backend",
        "Maven",
        "Java build ve bağımlılık yönetimi",
        "Başlangıç",
        "Apache Maven proje yönetimi ve build aracı için resmi rehberler.");
    kaynak(
        "Spring Security Reference",
        "https://docs.spring.io/spring-security/reference/",
        "Backend",
        "Spring Security",
        "Kimlik doğrulama ve web güvenliği",
        "Orta",
        "Spring Security resmi başvuru dokümantasyonu.");
    kaynak(
        "JUnit 5 User Guide",
        "https://junit.org/junit5/docs/current/user-guide/",
        "Backend",
        "Java",
        "Test ve hata yönetimi",
        "Orta",
        "JUnit Jupiter test yazımı ve çalıştırma rehberi.");
    kaynak(
        "OpenAPI Specification",
        "https://spec.openapis.org/oas/latest.html",
        "Backend",
        "REST API",
        "API dokümantasyonu ve sürümleme",
        "Orta",
        "HTTP API tanımları için OpenAPI spesifikasyonu.");
    kaynak(
        "OWASP API Security",
        "https://owasp.org/www-project-api-security/",
        "Backend",
        "Güvenlik",
        "REST API güvenliği",
        "İleri",
        "API güvenlik riskleri ve azaltma önerileri.");
    kaynak(
        "NumPy User Guide",
        "https://numpy.org/doc/stable/user/",
        "AI/ML",
        "Python",
        "Veri analizi ve diziler",
        "Başlangıç",
        "NumPy dizileri ve sayısal işlemler için resmi kullanıcı rehberi.");
    kaynak(
        "pandas User Guide",
        "https://pandas.pydata.org/docs/user_guide/",
        "AI/ML",
        "Python",
        "Veri analizi ve tablo verisi",
        "Başlangıç",
        "Tablo biçimindeki veriyi inceleme ve dönüştürme rehberi.");
    kaynak(
        "scikit-learn User Guide",
        "https://scikit-learn.org/stable/user_guide.html",
        "AI/ML",
        "Python",
        "Makine öğrenmesi ve model değerlendirme",
        "Orta",
        "Klasik makine öğrenmesi, model seçimi ve değerlendirme dokümantasyonu.");
    kaynak(
        "PyTorch Tutorials",
        "https://pytorch.org/tutorials/",
        "AI/ML",
        "Python",
        "Derin öğrenme temelleri",
        "İleri",
        "PyTorch resmi öğrenme ve örnek uygulama rehberleri.");
    kaynak(
        "Hugging Face Course",
        "https://huggingface.co/learn",
        "AI/ML",
        "Üretken yapay zekâ",
        "Dil modelleri ve RAG",
        "İleri",
        "Açık model ekosistemi ve doğal dil işleme öğrenme materyalleri.");
    kaynak(
        "Apache Airflow Documentation",
        "https://airflow.apache.org/docs/",
        "Veri Mühendisliği",
        "Apache Airflow",
        "İş akışı orkestrasyonu",
        "Orta",
        "Veri iş akışlarını tanımlama, zamanlama ve izleme dokümantasyonu.");
    kaynak(
        "Apache Spark Documentation",
        "https://spark.apache.org/docs/latest/",
        "Veri Mühendisliği",
        "Apache Spark",
        "Dağıtık veri işleme",
        "İleri",
        "Dağıtık veri işleme motoru için resmi dokümantasyon.");
    kaynak(
        "dbt Documentation",
        "https://docs.getdbt.com/",
        "Veri Mühendisliği",
        "dbt",
        "Veri ambarı ve dönüşüm",
        "Orta",
        "SQL tabanlı analitik dönüşümlerini yönetme dokümantasyonu.");
    kaynak(
        "PostgreSQL EXPLAIN",
        "https://www.postgresql.org/docs/current/using-explain.html",
        "Veri Mühendisliği",
        "PostgreSQL",
        "Sorgu performansı ve planlama",
        "İleri",
        "PostgreSQL sorgu planlarını okuma ve performans inceleme rehberi.");
    kaynak(
        "React Learn",
        "https://react.dev/learn",
        "Frontend",
        "React",
        "React bileşenleri, props, state ve Hooks",
        "Başlangıç",
        "React resmi öğrenme rehberi.");
    kaynak(
        "Android Developers: Build your first app",
        "https://developer.android.com/develop",
        "Android Geliştirme",
        "Android",
        "Activity, app architecture, UI, data and testing",
        "Başlangıç",
        "Android uygulama geliştirme için resmi dokümantasyon giriş sayfası.");
    kaynak(
        "Kotlin Documentation",
        "https://kotlinlang.org/docs/home.html",
        "Android Geliştirme",
        "Kotlin",
        "Kotlin syntax, functions, classes and coroutines",
        "Başlangıç",
        "Kotlin dili ve coroutine kavramları için resmi dokümantasyon.");
    kaynak(
        "Matplotlib Tutorials",
        "https://matplotlib.org/stable/tutorials/",
        "AI/ML",
        "Python",
        "Keşifsel veri analizi ve görselleştirme",
        "Başlangıç",
        "Matplotlib resmi görselleştirme öğrenme rehberleri.");
    kaynak(
        "OpenCV Documentation",
        "https://docs.opencv.org/",
        "AI/ML",
        "Computer Vision",
        "Görüntü işleme ve bilgisayarlı görü",
        "Orta",
        "OpenCV resmi API ve öğrenme dokümantasyonu.");
    kaynak(
        "spaCy Usage Documentation",
        "https://spacy.io/usage",
        "AI/ML",
        "Python NLP",
        "Doğal dil işleme ve metin işleme",
        "Orta",
        "spaCy doğal dil işleme araçları için resmi rehber.");
    kaynak(
        "Hugging Face PEFT Documentation",
        "https://huggingface.co/docs/peft/index",
        "AI/ML",
        "PEFT/LoRA",
        "Fine-tuning ve model uyarlama",
        "İleri",
        "Parametre-verimli model uyarlama yöntemleri için resmi dokümantasyon.");
    kaynak(
        "MLflow Documentation",
        "https://mlflow.org/docs/latest/",
        "AI/ML",
        "MLOps",
        "Model sürümleme, izleme ve deployment",
        "İleri",
        "Makine öğrenmesi deneyleri, modelleri ve dağıtım akışları için dokümantasyon.");
    kaynak(
        "pgvector Documentation",
        "https://github.com/pgvector/pgvector",
        "AI/ML",
        "Vector Search",
        "RAG, embedding ve retrieval",
        "İleri",
        "PostgreSQL üzerinde vektör benzerlik araması için proje dokümantasyonu.");
    kaynak(
        "Excel Help and Learning",
        "https://support.microsoft.com/excel",
        "Veri Analistliği",
        "Excel",
        "Excel veri temizleme ve temel analiz",
        "Başlangıç",
        "Microsoft Excel için resmi yardım ve öğrenme merkezi.");
    kaynak(
        "Python Tutorial",
        "https://docs.python.org/3/tutorial/",
        "Veri Analistliği",
        "Python",
        "Python değişkenleri, veri tipleri ve temel sözdizimi",
        "Başlangıç",
        "Python resmi öğreticisi; temel dil yapıları ve veri tipleri.");
    kaynak(
        "Seaborn Tutorial",
        "https://seaborn.pydata.org/tutorial.html",
        "Veri Analistliği",
        "Python",
        "Keşifsel analiz ve istatistiksel görselleştirme",
        "Orta",
        "Seaborn ile istatistiksel grafik oluşturma rehberi.");
    kaynak(
        "SciPy Statistics Tutorial",
        "https://docs.scipy.org/doc/scipy/tutorial/stats.html",
        "Veri Analistliği",
        "Python",
        "Olasılık, istatistik ve hipotez testleri",
        "Orta",
        "SciPy istatistiksel fonksiyonları için resmi öğretici.");
    kaynak(
        "Microsoft Learn Power BI",
        "https://learn.microsoft.com/power-bi/fundamentals/",
        "Veri Analistliği",
        "Power BI",
        "BI raporlama ve dashboard",
        "Orta",
        "Power BI kavramları, raporlar ve dashboardlar için resmi Microsoft Learn içeriği.");
    kaynak(
        "Tableau Learning",
        "https://www.tableau.com/learn/training",
        "Veri Analistliği",
        "Tableau",
        "Veri görselleştirme ve iş zekâsı raporlama",
        "Orta",
        "Tableau resmi eğitim ve öğrenme kaynakları.");
    kaynak(
        "Google Cloud BigQuery Documentation",
        "https://cloud.google.com/bigquery/docs",
        "Veri Analistliği",
        "Google BigQuery",
        "Bulut tabanlı SQL analitiği ve büyük veri",
        "İleri",
        "BigQuery için resmi Google Cloud dokümantasyonu.");
    kaynak(
        "Apache Hadoop Documentation",
        "https://hadoop.apache.org/docs/stable/",
        "Veri Analistliği",
        "Hadoop",
        "Dağıtık veri işleme kavramları",
        "İleri",
        "Apache Hadoop resmi dokümantasyonu.");
  }

  private void kaynak(String b, String u, String a, String t, String k, String s, String ac) {
    if (!kaynaklar.existsByUrl(u)) kaynaklar.save(new OgrenmeKaynagi(b, u, a, t, k, s, ac));
  }
}
