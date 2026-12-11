package com.aleyna.yazilimtakipmobil.repository;

import com.aleyna.yazilimtakipmobil.entity.KullaniciGitIlerlemesi;
import java.util.*;
import org.springframework.data.jpa.repository.*;
import org.springframework.data.repository.query.Param;

public interface KullaniciGitIlerlemesiRepository
    extends JpaRepository<KullaniciGitIlerlemesi, Long> {
  @Query("select p from KullaniciGitIlerlemesi p where p.kullanici.id=:kullaniciId")
  List<KullaniciGitIlerlemesi> findForUser(@Param("kullaniciId") UUID id);

  @Query(
      "select p from KullaniciGitIlerlemesi p where p.kullanici.id=:kullaniciId and p.ders.id=:dersId")
  Optional<KullaniciGitIlerlemesi> findOne(
      @Param("kullaniciId") UUID id, @Param("dersId") Long dersId);
}
