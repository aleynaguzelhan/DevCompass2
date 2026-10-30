package com.aleyna.yazilimtakipmobil.repository;

import com.aleyna.yazilimtakipmobil.entity.OgrenmeKaynagi;
import org.springframework.data.jpa.repository.JpaRepository;

public interface OgrenmeKaynagiRepository extends JpaRepository<OgrenmeKaynagi, Long> {
  boolean existsByUrl(String url);
}
