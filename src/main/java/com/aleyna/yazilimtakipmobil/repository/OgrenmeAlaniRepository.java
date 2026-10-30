package com.aleyna.yazilimtakipmobil.repository;

import com.aleyna.yazilimtakipmobil.entity.OgrenmeAlani;
import java.util.*;
import org.springframework.data.jpa.repository.JpaRepository;

public interface OgrenmeAlaniRepository extends JpaRepository<OgrenmeAlani, Long> {
  Optional<OgrenmeAlani> findByAd(String ad);
  List<OgrenmeAlani> findAllByOrderBySiraAscIdAsc();
}
