package com.aleyna.yazilimtakipmobil.repository;

import com.aleyna.yazilimtakipmobil.entity.SqlAlistirmasi;
import java.util.*;
import org.springframework.data.jpa.repository.JpaRepository;

public interface SqlAlistirmasiRepository extends JpaRepository<SqlAlistirmasi, Long> {
  List<SqlAlistirmasi> findBySenaryoId(Long senaryoId);

  boolean existsByBaslikAndSenaryoId(String baslik, Long senaryoId);
}
