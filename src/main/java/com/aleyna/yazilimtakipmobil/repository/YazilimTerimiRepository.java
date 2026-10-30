package com.aleyna.yazilimtakipmobil.repository;

import com.aleyna.yazilimtakipmobil.entity.YazilimTerimi;
import org.springframework.data.jpa.repository.JpaRepository;

public interface YazilimTerimiRepository extends JpaRepository<YazilimTerimi, Long> {
  boolean existsByAd(String ad);
}
