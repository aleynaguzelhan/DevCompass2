package com.aleyna.yazilimtakipmobil.service;

import com.aleyna.yazilimtakipmobil.entity.OgrenmeKaynagi;
import com.aleyna.yazilimtakipmobil.repository.OgrenmeKaynagiRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

@Component
public class GuvenlikKaynakIcerigi implements CommandLineRunner {
  @Autowired private OgrenmeKaynagiRepository kaynaklar;

  @Override
  @Transactional
  public void run(String... args) {
    kaynakEkle(
        "OWASP Top 10",
        "https://owasp.org/www-project-top-ten/",
        "Siber Güvenlik",
        "OWASP",
        "Web güvenliği",
        "Orta",
        "Web uygulamalarında yaygın ve önemli güvenlik risklerini öğrenmek için OWASP'ın resmî projesi.");
    kaynakEkle(
        "OWASP Web Security Testing Guide",
        "https://owasp.org/www-project-web-security-testing-guide/",
        "Siber Güvenlik",
        "OWASP",
        "Güvenlik testleri",
        "Orta",
        "Web uygulaması güvenlik testleri için OWASP tarafından yayımlanan rehber.");
  }

  private void kaynakEkle(
      String baslik,
      String url,
      String alan,
      String teknoloji,
      String konu,
      String seviye,
      String aciklama) {
    if (!kaynaklar.existsByUrl(url)) {
      kaynaklar.save(new OgrenmeKaynagi(baslik, url, alan, teknoloji, konu, seviye, aciklama));
    }
  }
}
