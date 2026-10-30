package com.aleyna.yazilimtakipmobil.repository;

import com.aleyna.yazilimtakipmobil.entity.KullaniciIlerlemesi;
import java.util.*;
import org.springframework.data.jpa.repository.*;
import org.springframework.data.repository.query.Param;

public interface KullaniciIlerlemesiRepository extends JpaRepository<KullaniciIlerlemesi, Long> {
  @Query(
      "select i from KullaniciIlerlemesi i where i.kullanici.id=:kullaniciId and i.konuAnahtari=:anahtar")
  Optional<KullaniciIlerlemesi> findByKullaniciAndAnahtar(
      @Param("kullaniciId") UUID kullaniciId, @Param("anahtar") String anahtar);

  @Query("select i from KullaniciIlerlemesi i where i.kullanici.id=:kullaniciId")
  List<KullaniciIlerlemesi> findByKullanici(@Param("kullaniciId") UUID kullaniciId);
}
