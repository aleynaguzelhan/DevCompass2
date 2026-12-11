package com.aleyna.yazilimtakipmobil.repository;

import com.aleyna.yazilimtakipmobil.entity.MulakatSorusu;
import org.springframework.data.jpa.repository.JpaRepository;

public interface MulakatSorusuRepository extends JpaRepository<MulakatSorusu, Long> {
  boolean existsByBaslikAndAlanAndTeknoloji(String baslik, String alan, String teknoloji);
}
