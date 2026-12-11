package com.aleyna.yazilimtakipmobil.entity;

import com.aleyna.yazilimtakipmobil.enumtype.ProjeDurumu;
import jakarta.persistence.*;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;
import java.time.Instant;
import java.util.UUID;

@Entity
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@Table(name = "kullanici_projeleri", indexes = @Index(columnList = "kullanici_id"))
public class KullaniciProjesi {
  @Id
  @GeneratedValue(strategy = GenerationType.IDENTITY)
  private Long id;

  @ManyToOne(fetch = FetchType.LAZY, optional = false)
  @JoinColumn(name = "kullanici_id")
  private Kullanici kullanici;

  @Column(nullable = false, length = 160)
  private String ad;

  @Column(nullable = false, length = 60)
  private String alan;

  @Column(nullable = false, length = 30)
  private String seviye;

  @Column(length = 2400)
  private String aciklama;

  @Column(length = 1200)
  private String teknolojiler;

  @Column(length = 1200)
  private String hedefler;

  @Column(length = 500)
  private String githubUrl;

  @Enumerated(EnumType.STRING)
  @Column(nullable = false, length = 30)
  private ProjeDurumu durum;

  @Column(nullable = false)
  private Instant guncellendi;

  public KullaniciProjesi(
      Kullanici kullanici,
      String ad,
      String alan,
      String seviye,
      String aciklama,
      String teknolojiler,
      String hedefler,
      String githubUrl,
      ProjeDurumu durum) {
    this.kullanici = kullanici;
    guncelle(ad, alan, seviye, aciklama, teknolojiler, hedefler, githubUrl, durum);
  }

  public void guncelle(
      String ad,
      String alan,
      String seviye,
      String aciklama,
      String teknolojiler,
      String hedefler,
      String githubUrl,
      ProjeDurumu durum) {
    this.ad = ad;
    this.alan = alan;
    this.seviye = seviye;
    this.aciklama = aciklama;
    this.teknolojiler = teknolojiler;
    this.hedefler = hedefler;
    this.githubUrl = githubUrl;
    this.durum = durum;
    this.guncellendi = Instant.now();
  }

  public UUID getKullaniciId() {
    return kullanici.getId();
  }

}
