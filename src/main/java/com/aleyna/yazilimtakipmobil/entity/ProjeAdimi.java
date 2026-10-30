package com.aleyna.yazilimtakipmobil.entity;

import jakarta.persistence.*;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@Table(
    name = "proje_adimlari",
    uniqueConstraints = @UniqueConstraint(columnNames = {"proje_id", "sira"}))
public class ProjeAdimi {
  @Id
  @GeneratedValue(strategy = GenerationType.IDENTITY)
  private Long id;

  @ManyToOne(fetch = FetchType.LAZY, optional = false)
  @JoinColumn(name = "proje_id")
  private KullaniciProjesi proje;

  @Column(nullable = false, length = 180)
  private String baslik;

  @Column(length = 1200)
  private String aciklama;

  @Column(nullable = false)
  private int sira;

  @Column(nullable = false)
  @Setter
  private boolean tamamlandi;

  public ProjeAdimi(KullaniciProjesi proje, String baslik, String aciklama, int sira) {
    this.proje = proje;
    this.baslik = baslik;
    this.aciklama = aciklama;
    this.sira = sira;
  }

  public Long getProjeId() {
    return proje.getId();
  }

}
