package com.aleyna.yazilimtakipmobil.repository;

import com.aleyna.yazilimtakipmobil.entity.ProjeOnerisi;
import org.springframework.data.jpa.repository.JpaRepository;

public interface ProjeOnerisiRepository extends JpaRepository<ProjeOnerisi, Long> {
  boolean existsByBaslik(String baslik);
}
