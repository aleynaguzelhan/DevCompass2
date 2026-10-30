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
    name = "kullanici_sql_cevaplari",
    indexes = @Index(columnList = "kullanici_id, gonderim_zamani"))
public class KullaniciSqlCevabi {
  @Id
  @GeneratedValue(strategy = GenerationType.IDENTITY)
  private Long id;

  @ManyToOne(fetch = FetchType.LAZY, optional = false)
  @JoinColumn(name = "kullanici_id")
  private Kullanici kullanici;

  @ManyToOne(fetch = FetchType.LAZY, optional = false)
  @JoinColumn(name = "alistirma_id")
  private SqlAlistirmasi alistirma;

  @Column(nullable = false, length = 8000)
  private String sorgu;

  @Column(nullable = false)
  private Instant gonderimZamani;

  public KullaniciSqlCevabi(Kullanici u, SqlAlistirmasi a, String sorgu) {
    kullanici = u;
    alistirma = a;
    this.sorgu = sorgu;
    gonderimZamani = Instant.now();
  }

  public Long getAlistirmaId() {
    return alistirma.getId();
  }

  public String getBaslik() {
    return alistirma.getBaslik();
  }

}
