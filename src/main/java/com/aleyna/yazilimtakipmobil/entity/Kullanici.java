package com.aleyna.yazilimtakipmobil.entity;

import jakarta.persistence.*;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;
import java.util.*;
import java.util.UUID;

@Entity
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@Table(name = "kullanicilar", uniqueConstraints = @UniqueConstraint(columnNames = "eposta"))
public class Kullanici {
  @Id
  @GeneratedValue(strategy = GenerationType.UUID)
  private UUID id;

  @Column(nullable = false, length = 120)
  private String ad;

  @Column(nullable = false, length = 180)
  private String eposta;

  @Column(nullable = false)
  private String sifreHash;

  @Column(length = 40)
  private String seviye;

  @Column(name = "egitim_asamasi", length = 30)
  private String egitimAsamasi;

  @Column(length = 80)
  private String hedef;

  @ManyToOne(fetch = FetchType.LAZY)
  @JoinColumn(name = "aktif_alan_id")
  private OgrenmeAlani aktifAlan;

  private Integer haftalikDakika;

  @ElementCollection(fetch = FetchType.LAZY)
  @CollectionTable(
      name = "kullanici_programlama_dilleri",
      joinColumns = @JoinColumn(name = "kullanici_id"))
  @Column(name = "dil", nullable = false, length = 40)
  private Set<String> bildigiDiller = new LinkedHashSet<>();

  @ElementCollection(fetch = FetchType.LAZY)
  @CollectionTable(
      name = "kullanici_onceki_konular",
      joinColumns = @JoinColumn(name = "kullanici_id"))
  @Column(name = "konu", nullable = false, length = 100)
  private Set<String> oncekiKonular = new LinkedHashSet<>();

  public Kullanici(String ad, String eposta, String sifreHash) {
    this.ad = ad;
    this.eposta = eposta;
    this.sifreHash = sifreHash;
  }

  public void tercihleriGuncelle(
      String seviye,
      String egitimAsamasi,
      String hedef,
      OgrenmeAlani aktifAlan,
      Integer haftalikDakika,
      Collection<String> diller,
      Collection<String> konular) {
    this.seviye = seviye;
    this.egitimAsamasi = egitimAsamasi;
    this.hedef = hedef;
    this.aktifAlan = aktifAlan;
    this.haftalikDakika = haftalikDakika;
    this.bildigiDiller.clear();
    if (diller != null)
      diller.stream().map(String::trim).filter(s -> !s.isBlank()).forEach(this.bildigiDiller::add);
    this.oncekiKonular.clear();
    if (konular != null)
      konular.stream().map(String::trim).filter(s -> !s.isBlank()).forEach(this.oncekiKonular::add);
  }
}
