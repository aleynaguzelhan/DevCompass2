package com.aleyna.yazilimtakipmobil.repository;

import com.aleyna.yazilimtakipmobil.entity.KullaniciAlistirmaSonucu;
import java.util.*;
import org.springframework.data.jpa.repository.*;
import org.springframework.data.repository.query.Param;

public interface KullaniciAlistirmaSonucuRepository
    extends JpaRepository<KullaniciAlistirmaSonucu, Long> {
  @Query(
      "select r from KullaniciAlistirmaSonucu r where r.kullanici.id=:uid and r.alistirma.id=:aid")
  Optional<KullaniciAlistirmaSonucu> findOne(@Param("uid") UUID uid, @Param("aid") Long aid);

  @Query(
      "select r from KullaniciAlistirmaSonucu r where r.kullanici.id=:uid order by r.sonDeneme desc")
  List<KullaniciAlistirmaSonucu> findAllForUser(@Param("uid") UUID uid);
}
