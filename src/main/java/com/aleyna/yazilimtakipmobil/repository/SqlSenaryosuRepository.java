package com.aleyna.yazilimtakipmobil.repository;

import com.aleyna.yazilimtakipmobil.entity.SqlSenaryosu;
import java.util.*;
import org.springframework.data.jpa.repository.JpaRepository;

public interface SqlSenaryosuRepository extends JpaRepository<SqlSenaryosu, Long> {
  boolean existsByBaslik(String baslik);

  List<SqlSenaryosu> findAllByOrderByBaslik();
}
