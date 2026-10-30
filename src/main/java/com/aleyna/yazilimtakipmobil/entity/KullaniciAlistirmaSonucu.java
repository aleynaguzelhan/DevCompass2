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
    name = "kullanici_alistirma_sonuclari",
    uniqueConstraints = @UniqueConstraint(columnNames = {"kullanici_id", "alistirma_id"}))
public class KullaniciAlistirmaSonucu {
  @Id
  @GeneratedValue(strategy = GenerationType.IDENTITY)
  private Long id;

  @ManyToOne(fetch = FetchType.LAZY, optional = false)
  @JoinColumn(name = "kullanici_id")
  private Kullanici kullanici;

  @ManyToOne(fetch = FetchType.LAZY, optional = false)
  @JoinColumn(name = "alistirma_id")
  private AlgoritmaAlistirmasi alistirma;

  @Column(length = 8000)
  private String kullaniciCevabi;

  @Column(nullable = false)
  private boolean tamamlandi;

  @Column(nullable = false)
  private int denemeSayisi;

  @Column(nullable = false)
  private Instant sonDeneme;

  public KullaniciAlistirmaSonucu(
      Kullanici u, AlgoritmaAlistirmasi a, String cevap, boolean tamam) {
    kullanici = u;
    alistirma = a;
    guncelle(cevap, tamam);
    denemeSayisi = 1;
  }

  public void guncelle(String cevap, boolean tamam) {
    kullaniciCevabi = cevap;
    tamamlandi = tamam;
    sonDeneme = Instant.now();
    denemeSayisi++;
  }

  public Long getAlistirmaId() {
    return alistirma.getId();
  }

  public String getBaslik() {
    return alistirma.getBaslik();
  }

}
