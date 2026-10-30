package com.aleyna.yazilimtakipmobil.entity;

import jakarta.persistence.*;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;
import java.time.Instant;

@Entity
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@Table(name = "kullanici_proje_notlari", indexes = @Index(columnList = "proje_id, olusturuldu"))
public class KullaniciProjeNotu {
  @Id
  @GeneratedValue(strategy = GenerationType.IDENTITY)
  private Long id;

  @ManyToOne(fetch = FetchType.LAZY, optional = false)
  @JoinColumn(name = "proje_id")
  private KullaniciProjesi proje;

  @Column(nullable = false, length = 4000)
  private String metin;

  @Column(nullable = false)
  private Instant olusturuldu;

  public KullaniciProjeNotu(KullaniciProjesi proje, String metin) {
    this.proje = proje;
    this.metin = metin;
    this.olusturuldu = Instant.now();
  }

  public Long getProjeId() {
    return proje.getId();
  }

}
