package com.aleyna.yazilimtakipmobil.entity;

import jakarta.persistence.*;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;

@Entity
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@Table(name = "sql_alistirmalari")
public class SqlAlistirmasi {
  @Id
  @GeneratedValue(strategy = GenerationType.IDENTITY)
  private Long id;

  @ManyToOne(fetch = FetchType.LAZY, optional = false)
  @JoinColumn(name = "senaryo_id")
  private SqlSenaryosu senaryo;

  @Column(nullable = false, length = 160)
  private String baslik;

  @Column(nullable = false, length = 1800)
  private String gorev;

  @Column(length = 1200)
  private String beklenenKolonlar;

  @Column(length = 1000)
  private String ipucu;

  @Column(length = 2400)
  private String ornekCozum;

  @Column(length = 1500)
  private String testNotlari;

  public SqlAlistirmasi(
      SqlSenaryosu s,
      String b,
      String g,
      String kolonlar,
      String ipucu,
      String cozum,
      String test) {
    senaryo = s;
    baslik = b;
    gorev = g;
    beklenenKolonlar = kolonlar;
    this.ipucu = ipucu;
    ornekCozum = cozum;
    testNotlari = test;
  }

}
