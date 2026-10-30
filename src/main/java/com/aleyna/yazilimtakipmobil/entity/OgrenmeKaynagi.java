package com.aleyna.yazilimtakipmobil.entity;

import jakarta.persistence.*;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;

@Entity
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@Table(name = "ogrenme_kaynaklari", uniqueConstraints = @UniqueConstraint(columnNames = "url"))
public class OgrenmeKaynagi {
  @Id
  @GeneratedValue(strategy = GenerationType.IDENTITY)
  private Long id;

  @Column(nullable = false, length = 180)
  private String baslik;

  @Column(nullable = false, length = 700)
  private String url;

  @Column(nullable = false, length = 80)
  private String alan;

  @Column(length = 80)
  private String teknoloji;

  @Column(length = 80)
  private String konu;

  @Column(nullable = false, length = 30)
  private String seviye;

  @Column(nullable = false, length = 600)
  private String aciklama;

  public OgrenmeKaynagi(
      String baslik,
      String url,
      String alan,
      String teknoloji,
      String konu,
      String seviye,
      String aciklama) {
    this.baslik = baslik;
    this.url = url;
    this.alan = alan;
    this.teknoloji = teknoloji;
    this.konu = konu;
    this.seviye = seviye;
    this.aciklama = aciklama;
  }

}
