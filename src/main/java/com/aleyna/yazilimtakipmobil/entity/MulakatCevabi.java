package com.aleyna.yazilimtakipmobil.entity;

import jakarta.persistence.*;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;
import java.time.Instant;

@Entity
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@Table(name = "mulakat_cevaplari", indexes = @Index(columnList = "kullanici_id, soruldugu_zaman"))
public class MulakatCevabi {
  @Id
  @GeneratedValue(strategy = GenerationType.IDENTITY)
  private Long id;

  @ManyToOne(fetch = FetchType.LAZY, optional = false)
  @JoinColumn(name = "kullanici_id")
  private Kullanici kullanici;

  @ManyToOne(fetch = FetchType.LAZY, optional = false)
  @JoinColumn(name = "soru_id")
  private MulakatSorusu soru;

  @Column(nullable = false, length = 6000)
  private String cevap;

  @Column(nullable = false)
  private Instant sorulduguZaman;

  public MulakatCevabi(Kullanici u, MulakatSorusu s, String cevap) {
    kullanici = u;
    soru = s;
    this.cevap = cevap;
    sorulduguZaman = Instant.now();
  }

  public Long getSoruId() {
    return soru.getId();
  }

  public String getSoru() {
    return soru.getSoru();
  }

}
