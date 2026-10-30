package com.aleyna.yazilimtakipmobil.entity;

import jakarta.persistence.*;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;
import java.text.Normalizer;

@Entity
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@Table(name = "konular", indexes = @Index(columnList = "alan_id, sira"))
public class Konu {
  @Id
  @GeneratedValue(strategy = GenerationType.IDENTITY)
  private Long id;

  @ManyToOne(fetch = FetchType.LAZY, optional = false)
  @JoinColumn(name = "alan_id")
  private OgrenmeAlani alan;

  @Column(nullable = false, length = 160)
  private String baslik;

  @Column(nullable = false, length = 180)
  private String ortakKonuAnahtari;

  @Column(nullable = false, length = 2000)
  private String aciklama;

  @Column(nullable = false, length = 30)
  private String seviye;

  @Column(nullable = false)
  private int sira;

  @Column(length = 1000)
  private String onKosullar;

  @Column(length = 2000)
  private String alistirmalar;

  @Column(length = 2000)
  private String projeOnerileri;

  @Column(length = 2000)
  private String kaynaklar;

  public Konu(
      OgrenmeAlani alan,
      String baslik,
      String aciklama,
      String seviye,
      int sira,
      String onKosullar,
      String alistirmalar,
      String projeOnerileri,
      String kaynaklar) {
    this.alan = alan;
    this.baslik = baslik;
    this.ortakKonuAnahtari = anahtarOlustur(baslik);
    this.aciklama = aciklama;
    this.seviye = seviye;
    this.sira = sira;
    this.onKosullar = onKosullar;
    this.alistirmalar = alistirmalar;
    this.projeOnerileri = projeOnerileri;
    this.kaynaklar = kaynaklar;
  }

  public void rotaGuncelle(
      String aciklama,
      String seviye,
      int sira,
      String onKosullar,
      String alistirmalar,
      String projeOnerileri,
      String kaynaklar) {
    this.aciklama = aciklama;
    this.seviye = seviye;
    this.sira = sira;
    this.onKosullar = onKosullar;
    this.alistirmalar = alistirmalar;
    this.projeOnerileri = projeOnerileri;
    this.kaynaklar = kaynaklar;
  }

  private String anahtarOlustur(String metin) {
    String sade =
        metin
            .toLowerCase(java.util.Locale.ROOT)
            .replace('ı', 'i')
            .replace('ş', 's')
            .replace('ğ', 'g')
            .replace('ü', 'u')
            .replace('ö', 'o')
            .replace('ç', 'c');
    return Normalizer.normalize(sade, Normalizer.Form.NFD)
        .replaceAll("\\p{M}", "")
        .replaceAll("[^a-z0-9]+", "_")
        .replaceAll("^_|_$", "");
  }

}
