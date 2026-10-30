package com.aleyna.yazilimtakipmobil.repository;

import com.aleyna.yazilimtakipmobil.entity.Konu;
import java.util.*;
import org.springframework.data.jpa.repository.JpaRepository;

public interface KonuRepository extends JpaRepository<Konu, Long> {
  List<Konu> findByAlanIdOrderBySira(Long alanId);

  Optional<Konu> findByIdAndAlanId(Long id, Long alanId);
}
