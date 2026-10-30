package com.aleyna.yazilimtakipmobil.service;

import com.aleyna.yazilimtakipmobil.entity.SqlAlistirmasi;
import com.aleyna.yazilimtakipmobil.entity.SqlSenaryosu;
import com.aleyna.yazilimtakipmobil.repository.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

@Component
public class SqlBaslangicIcerigi implements CommandLineRunner {
  @Autowired private SqlSenaryosuRepository senaryolar;
  @Autowired private SqlAlistirmasiRepository alistirmalar;

  @Override
  @Transactional
  public void run(String... args) {
    SqlSenaryosu kutuphane =
        senaryo(
            "Kütüphane",
            "Başlangıç",
            "Kitap, üye ve ödünç kayıtlarıyla SELECT, JOIN ve GROUP BY pratiği.",
            "CREATE TABLE kitaplar(id BIGINT PRIMARY KEY, baslik TEXT, kategori TEXT);\nCREATE TABLE uyeler(id BIGINT PRIMARY KEY, ad TEXT);\nCREATE TABLE odunc(id BIGINT PRIMARY KEY, kitap_id BIGINT REFERENCES kitaplar(id), uye_id BIGINT REFERENCES uyeler(id), iade_tarihi DATE);");
    alistirma(
        kutuphane,
        "Kategoriye göre kitaplar",
        "'Algoritma' kategorisindeki kitapların başlıklarını alfabetik sırada getir.",
        "baslik",
        "WHERE koşulu ve ORDER BY kullan.",
        "SELECT baslik FROM kitaplar WHERE kategori='Algoritma' ORDER BY baslik;",
        "Sonuç yalnızca kategori eşleşen satırları içerir.");
    alistirma(
        kutuphane,
        "Üyelerin ödünç kitap sayısı",
        "Tüm üyeleri ve ödünç aldıkları kitap sayısını listele; hiç ödünç almayan üye de görünmeli.",
        "uye_id, ad, kitap_sayisi",
        "LEFT JOIN kullan; kitap sayarken null satırları sayma.",
        "SELECT u.id AS uye_id,u.ad,COUNT(o.id) AS kitap_sayisi FROM uyeler u LEFT JOIN odunc o ON o.uye_id=u.id GROUP BY u.id,u.ad;",
        "Ödünç kaydı olmayan üyenin sayısı sıfırdır.");
    SqlSenaryosu okul =
        senaryo(
            "Öğrenci ve Ders",
            "Orta",
            "Öğrenci-ders kayıt ilişkisi üzerinden JOIN ve aggregation pratiği.",
            "CREATE TABLE ogrenciler(id BIGINT PRIMARY KEY, ad TEXT);\nCREATE TABLE dersler(id BIGINT PRIMARY KEY, ad TEXT);\nCREATE TABLE kayitlar(ogrenci_id BIGINT REFERENCES ogrenciler(id), ders_id BIGINT REFERENCES dersler(id), notu NUMERIC);");
    alistirma(
        okul,
        "Ders başına kayıt sayısı",
        "Her dersi ve kayıtlı öğrenci sayısını, öğrencisi olmayan dersler dahil, getir.",
        "ders_id, ders_adi, ogrenci_sayisi",
        "LEFT JOIN sonrasında ders kolonlarına göre grupla.",
        "SELECT d.id AS ders_id,d.ad AS ders_adi,COUNT(k.ogrenci_id) AS ogrenci_sayisi FROM dersler d LEFT JOIN kayitlar k ON k.ders_id=d.id GROUP BY d.id,d.ad;",
        "Kayıtsız derslerin sayısı sıfır görünür.");
    alistirma(
        okul,
        "Ortalama notu geçenler",
        "Ortalama notu en az 70 olan öğrencilerin adını ve ortalamasını getir.",
        "ogrenci_id, ad, ortalama_not",
        "GROUP BY ve HAVING arasındaki farkı kullan.",
        "SELECT o.id AS ogrenci_id,o.ad,AVG(k.notu) AS ortalama_not FROM ogrenciler o JOIN kayitlar k ON k.ogrenci_id=o.id GROUP BY o.id,o.ad HAVING AVG(k.notu)>=70;",
        "Filtre aggregation sonrasında uygulanır.");
    SqlSenaryosu ticaret =
        senaryo(
            "E-Ticaret",
            "Orta",
            "Sipariş ve kalem tablolarıyla toplam, JOIN ve indeks düşünme pratiği.",
            "CREATE TABLE musteriler(id BIGINT PRIMARY KEY, ad TEXT);\nCREATE TABLE siparisler(id BIGINT PRIMARY KEY, musteri_id BIGINT REFERENCES musteriler(id), tarih DATE);\nCREATE TABLE siparis_kalemleri(id BIGINT PRIMARY KEY, siparis_id BIGINT REFERENCES siparisler(id), adet INT, birim_fiyat NUMERIC);");
    alistirma(
        ticaret,
        "Sipariş toplamları",
        "Sipariş kimliği başına adet × birim fiyat toplamını hesapla ve yüksekten düşüğe sırala.",
        "siparis_id, toplam",
        "Satır toplamını SUM içinde hesapla.",
        "SELECT siparis_id,SUM(adet*birim_fiyat) AS toplam FROM siparis_kalemleri GROUP BY siparis_id ORDER BY toplam DESC;",
        "Birden fazla kalemli siparişte tüm satırlar toplanır.");
  }

  private SqlSenaryosu senaryo(String ad, String seviye, String aciklama, String sema) {
    return senaryolar.findAll().stream()
        .filter(s -> s.getBaslik().equals(ad))
        .findFirst()
        .orElseGet(() -> senaryolar.save(new SqlSenaryosu(ad, seviye, aciklama, sema)));
  }

  private void alistirma(
      SqlSenaryosu s,
      String baslik,
      String gorev,
      String kolonlar,
      String ipucu,
      String cozum,
      String test) {
    if (!alistirmalar.existsByBaslikAndSenaryoId(baslik, s.getId()))
      alistirmalar.save(new SqlAlistirmasi(s, baslik, gorev, kolonlar, ipucu, cozum, test));
  }
}
