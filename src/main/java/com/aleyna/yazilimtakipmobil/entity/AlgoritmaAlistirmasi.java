package com.aleyna.yazilimtakipmobil.entity;

import jakarta.persistence.*;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;

@Entity
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@Table(name = "algoritma_alistirmalari")
public class AlgoritmaAlistirmasi {
  @Id
  @GeneratedValue(strategy = GenerationType.IDENTITY)
  private Long id;

  @ManyToOne(fetch = FetchType.LAZY, optional = false)
  @JoinColumn(name = "konu_id")
  private AlgoritmaKonusu konu;

  @Column(nullable = false, length = 160)
  private String baslik;

  @Column(nullable = false, length = 3000)
  private String problem;

  @Column(length = 1600)
  private String girdiCiktiOrnegi;

  @Column(length = 1200)
  private String kisitlar;

  @Column(length = 1200)
  private String ipucu;

  @Column(length = 2400)
  private String cozumMantigi;

  @Column(length = 1600)
  private String testSenaryolari;

  @Column(nullable = false, length = 30)
  private String zorluk;

  public AlgoritmaAlistirmasi(
      AlgoritmaKonusu konu,
      String baslik,
      String problem,
      String ornek,
      String kisitlar,
      String ipucu,
      String cozum,
      String test,
      String zorluk) {
    this.konu = konu;
    this.baslik = baslik;
    this.problem = problem;
    this.girdiCiktiOrnegi = ornek;
    this.kisitlar = kisitlar;
    this.ipucu = ipucu;
    this.cozumMantigi = cozum;
    this.testSenaryolari = test;
    this.zorluk = zorluk;
  }

}
