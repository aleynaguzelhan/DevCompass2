package com.aleyna.yazilimtakipmobil.repository;

import com.aleyna.yazilimtakipmobil.entity.AlgoritmaAlistirmasi;
import java.util.*;
import org.springframework.data.jpa.repository.JpaRepository;

public interface AlgoritmaAlistirmasiRepository extends JpaRepository<AlgoritmaAlistirmasi, Long> {
  List<AlgoritmaAlistirmasi> findByKonuId(Long konuId);

  boolean existsByBaslikAndKonuId(String baslik, Long konuId);
}
