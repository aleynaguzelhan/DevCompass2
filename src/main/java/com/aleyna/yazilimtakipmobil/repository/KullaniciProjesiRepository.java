package com.aleyna.yazilimtakipmobil.repository;

import com.aleyna.yazilimtakipmobil.entity.KullaniciProjesi;
import java.util.*;
import org.springframework.data.jpa.repository.*;
import org.springframework.data.repository.query.Param;

public interface KullaniciProjesiRepository extends JpaRepository<KullaniciProjesi, Long> {
  @Query("select p from KullaniciProjesi p where p.kullanici.id = :kullaniciId")
  List<KullaniciProjesi> findByKullaniciId(@Param("kullaniciId") UUID kullaniciId);

  @Query("select p from KullaniciProjesi p where p.id = :id and p.kullanici.id = :kullaniciId")
  Optional<KullaniciProjesi> findByIdAndKullaniciId(
      @Param("id") Long id, @Param("kullaniciId") UUID kullaniciId);
}
