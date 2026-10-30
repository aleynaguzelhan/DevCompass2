package com.aleyna.yazilimtakipmobil.repository;

import com.aleyna.yazilimtakipmobil.entity.KullaniciSqlCevabi;
import java.util.*;
import org.springframework.data.jpa.repository.*;
import org.springframework.data.repository.query.Param;

public interface KullaniciSqlCevabiRepository extends JpaRepository<KullaniciSqlCevabi, Long> {
  @Query(
      "select c from KullaniciSqlCevabi c where c.kullanici.id=:uid order by c.gonderimZamani desc")
  List<KullaniciSqlCevabi> findAllForUser(@Param("uid") UUID uid);
}
