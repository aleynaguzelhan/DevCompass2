package com.aleyna.yazilimtakipmobil.repository;

import com.aleyna.yazilimtakipmobil.entity.MulakatCevabi;
import java.util.*;
import org.springframework.data.jpa.repository.*;
import org.springframework.data.repository.query.Param;

public interface MulakatCevabiRepository extends JpaRepository<MulakatCevabi, Long> {
  @Query("select c from MulakatCevabi c where c.kullanici.id=:uid order by c.sorulduguZaman desc")
  List<MulakatCevabi> findAllForUser(@Param("uid") UUID uid);
}
