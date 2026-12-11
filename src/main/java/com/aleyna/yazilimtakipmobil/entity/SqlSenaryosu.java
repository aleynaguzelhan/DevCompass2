package com.aleyna.yazilimtakipmobil.entity;

import jakarta.persistence.*;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;

@Entity
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@Table(name = "sql_senaryolari", uniqueConstraints = @UniqueConstraint(columnNames = "baslik"))
public class SqlSenaryosu {
  @Id
  @GeneratedValue(strategy = GenerationType.IDENTITY)
  private Long id;

  @Column(nullable = false, length = 140)
  private String baslik;

  @Column(nullable = false, length = 30)
  private String seviye;

  @Column(nullable = false, length = 2200)
  private String aciklama;

  @Column(nullable = false, length = 5000)
  private String tabloSemasi;

  public SqlSenaryosu(String baslik, String seviye, String aciklama, String sema) {
    this.baslik = baslik;
    this.seviye = seviye;
    this.aciklama = aciklama;
    this.tabloSemasi = sema;
  }

}
