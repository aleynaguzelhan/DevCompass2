package com.aleyna.yazilimtakipmobil.entity;

import jakarta.persistence.*;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;

@Entity
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@Table(name = "yazilim_terimleri", uniqueConstraints = @UniqueConstraint(columnNames = "ad"))
public class YazilimTerimi {
  @Id
  @GeneratedValue(strategy = GenerationType.IDENTITY)
  private Long id;

  @Column(nullable = false, length = 120)
  private String ad;

  @Column(nullable = false, length = 60)
  private String kategori;

  @Column(length = 60)
  private String alan;

  @Column(nullable = false, length = 30)
  private String seviye;

  @Column(nullable = false, length = 1500)
  private String basitTanim;

  @Column(length = 1200)
  private String benzetme;

  @Column(length = 2000)
  private String teknikAciklama;

  @Column(length = 2000)
  private String kodOrnegi;

  @Column(length = 1400)
  private String kullanimAlani;

  @Column(length = 1200)
  private String yanlisAnlama;

  @Column(length = 1200)
  private String alistirma;

  @Column(length = 2000)
  private String simulasyonAdimlari;

  public YazilimTerimi(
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
    this.ad = ad;
    this.kategori = kategori;
    this.alan = alan;
    this.seviye = seviye;
    this.basitTanim = tanim;
    this.benzetme = benzetme;
    this.teknikAciklama = teknik;
    this.kodOrnegi = kod;
    this.kullanimAlani = kullanim;
    this.yanlisAnlama = yanlis;
    this.alistirma = alistirma;
    this.simulasyonAdimlari = simulasyon;
  }

}
