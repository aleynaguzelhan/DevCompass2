package com.aleyna.yazilimtakipmobil.entity;

import jakarta.persistence.*;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;

@Entity
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@Table(name = "git_dersleri", uniqueConstraints = @UniqueConstraint(columnNames = "sira"))
public class GitDersi {
  @Id
  @GeneratedValue(strategy = GenerationType.IDENTITY)
  private Long id;

  @Column(nullable = false, length = 160)
  private String baslik;

  @Column(nullable = false, length = 30)
  private String seviye;

  @Column(nullable = false)
  private int sira;

  @Column(nullable = false, length = 2200)
  private String aciklama;

  @Column(length = 1800)
  private String komutOrnekleri;

  @Column(length = 1800)
  private String gorev;

  @Column(length = 1200)
  private String basariOlcutu;

  public GitDersi(
      String baslik,
      String seviye,
      int sira,
      String aciklama,
      String komutlar,
      String gorev,
      String olcut) {
    this.baslik = baslik;
    this.seviye = seviye;
    this.sira = sira;
    this.aciklama = aciklama;
    this.komutOrnekleri = komutlar;
    this.gorev = gorev;
    this.basariOlcutu = olcut;
  }

}
