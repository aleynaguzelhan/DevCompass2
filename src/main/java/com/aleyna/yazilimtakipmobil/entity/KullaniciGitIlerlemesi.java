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
    name = "kullanici_git_ilerlemeleri",
    uniqueConstraints = @UniqueConstraint(columnNames = {"kullanici_id", "ders_id"}))
public class KullaniciGitIlerlemesi {
  @Id
  @GeneratedValue(strategy = GenerationType.IDENTITY)
  private Long id;

  @ManyToOne(fetch = FetchType.LAZY, optional = false)
  @JoinColumn(name = "kullanici_id")
  private Kullanici kullanici;

  @ManyToOne(fetch = FetchType.LAZY, optional = false)
  @JoinColumn(name = "ders_id")
  private GitDersi ders;

  @Column(nullable = false)
  private boolean tamamlandi;

  @Column(nullable = false)
  private Instant guncellendi;

  public KullaniciGitIlerlemesi(Kullanici u, GitDersi d, boolean b) {
    kullanici = u;
    ders = d;
    guncelle(b);
  }

  public void guncelle(boolean b) {
    tamamlandi = b;
    guncellendi = Instant.now();
  }

  public Long getDersId() {
    return ders.getId();
  }

}
