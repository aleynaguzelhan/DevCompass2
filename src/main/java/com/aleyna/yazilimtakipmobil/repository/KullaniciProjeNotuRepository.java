package com.aleyna.yazilimtakipmobil.repository;

import com.aleyna.yazilimtakipmobil.entity.KullaniciProjeNotu;
import java.util.*;
import org.springframework.data.jpa.repository.*;
import org.springframework.data.repository.query.Param;

public interface KullaniciProjeNotuRepository extends JpaRepository<KullaniciProjeNotu, Long> {
  @Query("select n from KullaniciProjeNotu n where n.proje.id=:pid order by n.olusturuldu desc")
  List<KullaniciProjeNotu> findForProject(@Param("pid") Long projeId);

  Optional<KullaniciProjeNotu> findById(Long id);

  @Modifying
  @Query("delete from KullaniciProjeNotu n where n.proje.id=:pid")
  void deleteForProject(@Param("pid") Long projeId);
}
