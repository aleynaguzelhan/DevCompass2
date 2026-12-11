package com.aleyna.yazilimtakipmobil.repository;

import com.aleyna.yazilimtakipmobil.entity.ProjeAdimi;
import java.util.*;
import org.springframework.data.jpa.repository.*;
import org.springframework.data.repository.query.Param;

public interface ProjeAdimiRepository extends JpaRepository<ProjeAdimi, Long> {
  @Query("select a from ProjeAdimi a where a.proje.id = :projeId order by a.sira")
  List<ProjeAdimi> findByProjeIdOrderBySira(@Param("projeId") Long id);

  @Query("select a from ProjeAdimi a where a.id = :id and a.proje.id = :projeId")
  Optional<ProjeAdimi> findByIdAndProjeId(@Param("id") Long id, @Param("projeId") Long projeId);

  @Modifying
  @Query("delete from ProjeAdimi a where a.proje.id=:projeId")
  void deleteForProject(@Param("projeId") Long projeId);
}
