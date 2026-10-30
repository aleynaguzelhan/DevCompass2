package com.aleyna.yazilimtakipmobil.entity;

import jakarta.persistence.*;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;

@Entity
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@Table(name = "mulakat_sorulari")
public class MulakatSorusu {
  @Id
  @GeneratedValue(strategy = GenerationType.IDENTITY)
  private Long id;

  @Column(nullable = false, length = 140)
  private String baslik;

  @Column(nullable = false, length = 60)
  private String alan;

  @Column(length = 60)
  private String teknoloji;

  @Column(length = 100)
  private String konu;

  @Column(nullable = false, length = 30)
  private String seviye;

  @Column(nullable = false, length = 40)
  private String soruTuru;

  @Column(nullable = false, length = 1800)
  private String soru;

  @Column(nullable = false, length = 2400)
  private String cevapBeklentisi;

  @Column(length = 2000)
  private String ornekCevap;

  public MulakatSorusu(
      String baslik,
      String alan,
      String teknoloji,
      String konu,
      String seviye,
      String tur,
      String soru,
      String beklenti,
      String cevap) {
    this.baslik = baslik;
    this.alan = alan;
    this.teknoloji = teknoloji;
    this.konu = konu;
    this.seviye = seviye;
    this.soruTuru = tur;
    this.soru = soru;
    this.cevapBeklentisi = beklenti;
    this.ornekCevap = cevap;
  }

}
