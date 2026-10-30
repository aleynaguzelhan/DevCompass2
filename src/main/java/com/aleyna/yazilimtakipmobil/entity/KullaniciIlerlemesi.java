package com.aleyna.yazilimtakipmobil.entity;

import jakarta.persistence.*;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;
import java.time.Instant;

@Entity
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@Table(
    name = "kullanici_ilerlemeleri",
    uniqueConstraints = @UniqueConstraint(columnNames = {"kullanici_id", "konu_anahtari"}))
public class KullaniciIlerlemesi {
  @Id
  @GeneratedValue(strategy = GenerationType.IDENTITY)
  private Long id;

  @ManyToOne(fetch = FetchType.LAZY, optional = false)
  @JoinColumn(name = "kullanici_id")
  private Kullanici kullanici;

  @ManyToOne(fetch = FetchType.LAZY, optional = false)
  @JoinColumn(name = "konu_id")
  private Konu konu;

  @Column(name = "konu_anahtari", nullable = false, length = 180)
  private String konuAnahtari;

  @Column(nullable = false)
  private boolean tamamlandi;

  @Column(nullable = false)
  private Instant guncellendi;

  public KullaniciIlerlemesi(Kullanici kullanici, Konu konu, boolean tamamlandi) {
    this.kullanici = kullanici;
    this.konu = konu;
    this.konuAnahtari = konu.getOrtakKonuAnahtari();
    this.tamamlandi = tamamlandi;
    this.guncellendi = Instant.now();
  }

  public void tamamlandiMiGuncelle(Konu konu, boolean tamamlandi) {
    this.konu = konu;
    this.konuAnahtari = konu.getOrtakKonuAnahtari();
    this.tamamlandi = tamamlandi;
    this.guncellendi = Instant.now();
  }

}
