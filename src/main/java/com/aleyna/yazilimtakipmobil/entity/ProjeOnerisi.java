package com.aleyna.yazilimtakipmobil.entity;

import jakarta.persistence.*;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;

@Entity
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@Table(name = "proje_onerileri", uniqueConstraints = @UniqueConstraint(columnNames = "baslik"))
public class ProjeOnerisi {
  @Id
  @GeneratedValue(strategy = GenerationType.IDENTITY)
  private Long id;

  @Column(nullable = false, length = 160)
  private String baslik;

  @Column(nullable = false, length = 60)
  private String alan;

  @Column(nullable = false, length = 30)
  private String seviye;

  @Column(nullable = false, length = 2200)
  private String aciklama;

  @Column(length = 1800)
  private String sinifTasarimi;

  @Column(length = 1800)
  private String testSenaryolari;

  @Column(length = 1600)
  private String gelistirmeAdimlari;

  public ProjeOnerisi(
      String baslik,
      String alan,
      String seviye,
      String aciklama,
      String siniflar,
      String testler,
      String adimlar) {
    this.baslik = baslik;
    this.alan = alan;
    this.seviye = seviye;
    this.aciklama = aciklama;
    this.sinifTasarimi = siniflar;
    this.testSenaryolari = testler;
    this.gelistirmeAdimlari = adimlar;
  }

}
