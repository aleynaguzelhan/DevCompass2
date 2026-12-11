package com.aleyna.yazilimtakipmobil.entity;

import jakarta.persistence.*;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;

@Entity
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@Table(
    name = "algoritma_konulari",
    uniqueConstraints = @UniqueConstraint(columnNames = {"baslik", "programlama_dili"}))
public class AlgoritmaKonusu {
  @Id
  @GeneratedValue(strategy = GenerationType.IDENTITY)
  private Long id;

  @Column(nullable = false, length = 140)
  private String baslik;

  @Column(nullable = false, length = 60)
  private String kategori;

  @Column(name = "programlama_dili", nullable = false, length = 40)
  private String programlamaDili;

  @Column(nullable = false, length = 30)
  private String seviye;

  @Column(nullable = false, length = 2400)
  private String aciklama;

  @Column(nullable = false, length = 2400)
  private String calismaMantigi;

  @Column(length = 2400)
  private String ornek;

  @Column(length = 80)
  private String zamanKarmasikligi;

  @Column(length = 80)
  private String alanKarmasikligi;

  public AlgoritmaKonusu(
      String baslik,
      String kategori,
      String dil,
      String seviye,
      String aciklama,
      String mantik,
      String ornek,
      String zaman,
      String alan) {
    this.baslik = baslik;
    this.kategori = kategori;
    this.programlamaDili = dil;
    this.seviye = seviye;
    this.aciklama = aciklama;
    this.calismaMantigi = mantik;
    this.ornek = ornek;
    this.zamanKarmasikligi = zaman;
    this.alanKarmasikligi = alan;
  }

}
