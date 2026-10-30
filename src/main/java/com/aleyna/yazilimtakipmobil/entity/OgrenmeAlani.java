package com.aleyna.yazilimtakipmobil.entity;

import jakarta.persistence.*;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;

@Entity
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@Table(name = "ogrenme_alanlari")
public class OgrenmeAlani {
  @Id
  @GeneratedValue(strategy = GenerationType.IDENTITY)
  private Long id;

  @Column(nullable = false, unique = true, length = 80)
  private String ad;

  @Column(nullable = false, length = 1000)
  private String aciklama;

  @Column(name = "sira")
  private Integer sira;

  @Column(name = "kategori", length = 50)
  private String kategori;

  public OgrenmeAlani(String ad, String aciklama) {
    this.ad = ad;
    this.aciklama = aciklama;
  }

  public void sirayiGuncelle(int sira) {
    this.sira = sira;
  }

  public void kategoriyiGuncelle(String kategori) {
    this.kategori = kategori;
  }

}
