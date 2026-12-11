package com.aleyna.yazilimtakipmobil.service;

import com.aleyna.yazilimtakipmobil.dto.IlerlemeDtos.*;
import com.aleyna.yazilimtakipmobil.entity.OgrenmeKaynagi;
import com.aleyna.yazilimtakipmobil.entity.ProjeOnerisi;
import com.aleyna.yazilimtakipmobil.repository.OgrenmeKaynagiRepository;
import com.aleyna.yazilimtakipmobil.repository.ProjeOnerisiRepository;
import java.io.*;
import java.nio.file.*;
import java.time.*;
import java.time.format.DateTimeFormatter;
import java.util.*;
import org.apache.pdfbox.pdmodel.*;
import org.apache.pdfbox.pdmodel.common.PDRectangle;
import org.apache.pdfbox.pdmodel.font.PDType0Font;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

@Service
public class PdfService {
  @Autowired private YolHaritasiService yolHaritasi;
  @Autowired private OgrenmeKaynagiRepository kaynaklar;
  @Autowired private ProjeOnerisiRepository projeler;

  @Value("${app.pdf.font-path:}")
  private String fontPath;

  public byte[] yolHaritasiniOlustur(UUID kullaniciId, Long alanId, String kapsam, Long konuId) {
    YolHaritasiCevap veri = yolHaritasi.yolHaritasiGetir(kullaniciId, alanId);
    List<KonuIlerleme> secilen =
        switch (kapsam.toLowerCase(Locale.ROOT)) {
          case "hepsi" -> veri.konular();
          case "kalan" -> veri.konular().stream().filter(k -> !k.tamamlandi()).toList();
          case "tamamlanan" -> veri.konular().stream().filter(KonuIlerleme::tamamlandi).toList();
          case "konu" -> {
            if (konuId == null)
              throw new IllegalArgumentException("konu kapsamı için konuId gereklidir.");
            yield veri.konular().stream()
                .filter(k -> k.konuId().equals(konuId))
                .findFirst()
                .map(List::of)
                .orElseThrow(
                    () -> new IllegalArgumentException("Konu seçilen yol haritasında bulunamadı."));
          }
          default ->
              throw new IllegalArgumentException(
                  "kapsam hepsi, kalan, tamamlanan veya konu olmalıdır.");
        };
    veri =
        new YolHaritasiCevap(
            veri.alanId(),
            veri.alan(),
            veri.kullaniciSeviyesi(),
            veri.hedef(),
            veri.tamamlananKonu(),
            veri.toplamKonu(),
            veri.ilerlemeYuzdesi(),
            secilen);
    try (PDDocument belge = new PDDocument();
        ByteArrayOutputStream cikti = new ByteArrayOutputStream()) {
      Path yol = Path.of(fontPath);
      if (!Files.isRegularFile(yol))
        throw new IllegalStateException(
            "Türkçe karakter destekli PDF_FONT_PATH yazı tipi bulunamadı.");
      PDType0Font font;
      try (InputStream fontAkisi = Files.newInputStream(yol)) {
        font = PDType0Font.load(belge, fontAkisi);
      }
      SayfaYazici yazici = new SayfaYazici(belge, font);
      yazici.baslik("Yazılım Öğrenme", 18);
      yazici.metin("Kişiselleştirilmiş Yol Haritası — " + veri.alan(), 14);
      yazici.metin(
          "Seviye: " + deger(veri.kullaniciSeviyesi()) + "    Hedef: " + deger(veri.hedef()), 10);
      yazici.metin(
          "Genel ilerleme: %"
              + veri.ilerlemeYuzdesi()
              + " ("
              + veri.tamamlananKonu()
              + " / "
              + veri.toplamKonu()
              + " konu)",
          10);
      yazici.metin(
          "Oluşturulma tarihi: "
              + DateTimeFormatter.ofPattern("dd.MM.yyyy HH:mm")
                  .withZone(ZoneId.of("Europe/Istanbul"))
                  .format(Instant.now()),
          9);
      final String seciliAlan = veri.alan();
      final String profilSeviyesi = veri.kullaniciSeviyesi();
      yazici.bosluk(10);
      int sira = 1;
      for (KonuIlerleme konu : veri.konular()) {
        yazici.baslik(
            sira + ". " + (konu.tamamlandi() ? "[TAMAMLANDI] " : "[BEKLEMEDE] ") + konu.baslik(),
            13);
        yazici.metin("Seviye: " + konu.seviye(), 9);
        yazici.metin("Açıklama: " + konu.aciklama(), 10);
        yazici.metin("Ön koşullar: " + deger(konu.onKosullar()), 9);
        yazici.metin("Alıştırmalar: " + deger(konu.alistirmalar()), 9);
        yazici.metin("Proje önerileri: " + deger(konu.projeOnerileri()), 9);
        yazici.metin("Kaynaklar: " + deger(konu.kaynaklar()), 9);
        List<OgrenmeKaynagi> konuKaynaklari = kaynaklar.findAll().stream()
            .filter(k -> ilgili(k.getKonu(), konu.baslik()) || ilgili(k.getBaslik(), konu.baslik()))
            .limit(5).toList();
        if (!konuKaynaklari.isEmpty()) {
          yazici.metin("Yapılandırılmış kaynak bağlantıları:", 9);
          for (OgrenmeKaynagi kaynak : konuKaynaklari)
            yazici.metin("• " + kaynak.getBaslik() + " — " + kaynak.getUrl(), 8);
        }
        List<ProjeOnerisi> konuProjeleri = projeler.findAll().stream()
            .filter(p -> alanUyumlu(seciliAlan, p.getAlan()))
            .filter(p -> seviyeUyumlu(profilSeviyesi, p.getSeviye()))
            .filter(p -> ilgili(p.getBaslik() + " " + p.getAciklama(), konu.baslik()))
            .limit(2).toList();
        for (ProjeOnerisi proje : konuProjeleri) {
          yazici.metin("İlgili proje: " + proje.getBaslik(), 9);
          yazici.metin("Adımlar: " + deger(proje.getGelistirmeAdimlari()), 8);
          yazici.metin("Test senaryoları: " + deger(proje.getTestSenaryolari()), 8);
        }
        yazici.bosluk(8);
        sira++;
      }
      yazici.sayfaNumaralariEkle();
      belge.save(cikti);
      return cikti.toByteArray();
    } catch (IOException e) {
      throw new IllegalStateException("Yol haritası PDF olarak oluşturulamadı.", e);
    }
  }

  private String deger(String s) {
    return s == null || s.isBlank() ? "Belirtilmemiş" : s;
  }

  private boolean ilgili(String metin, String konu) {
    if (metin == null || konu == null) return false;
    String m = normalize(metin), k = normalize(konu);
    return m.contains(k) || k.contains(m) || Arrays.stream(k.split(" "))
        .filter(w -> w.length() > 3).anyMatch(m::contains);
  }

  private boolean alanUyumlu(String alan, String etiket) {
    String a = normalize(alan), e = normalize(etiket);
    return a.contains(e) || e.contains(a) || e.equals("genel")
        || a.contains("backend") && e.equals("backend") || a.contains("mobil") && e.contains("mobil");
  }

  private boolean seviyeUyumlu(String profil, String seviye) {
    return profil == null || profil.isBlank() || profil.equalsIgnoreCase(seviye)
        || "orta".equalsIgnoreCase(profil) && !"ileri".equalsIgnoreCase(seviye)
        || "ileri".equalsIgnoreCase(profil);
  }

  private String normalize(String text) {
    return text == null ? "" : text.toLowerCase(Locale.ROOT).replace('ı', 'i').replace('ş', 's')
        .replace('ğ', 'g').replace('ü', 'u').replace('ö', 'o').replace('ç', 'c');
  }

  private static final class SayfaYazici {
    private final PDDocument doc;
    private final PDType0Font font;
    private PDPage page;
    private PDPageContentStream akis;
    private float y;
    private final List<PDPage> pages = new ArrayList<>();

    SayfaYazici(PDDocument d, PDType0Font f) throws IOException {
      doc = d;
      font = f;
      yeniSayfa();
    }

    void yeniSayfa() throws IOException {
      if (akis != null) akis.close();
      page = new PDPage(PDRectangle.A4);
      doc.addPage(page);
      pages.add(page);
      akis = new PDPageContentStream(doc, page);
      y = page.getMediaBox().getHeight() - 52;
    }

    void baslik(String s, float size) throws IOException {
      metin(s, size);
      bosluk(3);
    }

    void metin(String s, float size) throws IOException {
      float limit = PDRectangle.A4.getWidth() - 100;
      for (String satir : satirlaraBol(s, limit, size)) {
        if (y < 55) yeniSayfa();
        akis.beginText();
        akis.setFont(font, size);
        akis.newLineAtOffset(50, y);
        akis.showText(satir);
        akis.endText();
        y -= size + 6;
      }
    }

    List<String> satirlaraBol(String metin, float genislik, float boyut) throws IOException {
      List<String> sonuc = new ArrayList<>();
      StringBuilder satir = new StringBuilder();
      for (String kelime : metin.split("\\s+")) {
        String aday = satir.isEmpty() ? kelime : satir + " " + kelime;
        if (font.getStringWidth(aday) / 1000 * boyut > genislik && !satir.isEmpty()) {
          sonuc.add(satir.toString());
          satir = new StringBuilder(kelime);
        } else {
          if (!satir.isEmpty()) satir.append(' ');
          satir.append(kelime);
        }
      }
      if (!satir.isEmpty()) sonuc.add(satir.toString());
      return sonuc;
    }

    void bosluk(float n) {
      y -= n;
    }

    void sayfaNumaralariEkle() throws IOException {
      akis.close();
      for (int i = 0; i < pages.size(); i++) {
        try (PDPageContentStream alt =
            new PDPageContentStream(
                doc, pages.get(i), PDPageContentStream.AppendMode.APPEND, true)) {
          alt.beginText();
          alt.setFont(font, 9);
          alt.newLineAtOffset(PDRectangle.A4.getWidth() - 78, 25);
          alt.showText((i + 1) + " / " + pages.size());
          alt.endText();
        }
      }
    }
  }
}
