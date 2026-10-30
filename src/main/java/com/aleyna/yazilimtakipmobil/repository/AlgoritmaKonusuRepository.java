package com.aleyna.yazilimtakipmobil.repository;

import com.aleyna.yazilimtakipmobil.entity.AlgoritmaKonusu;
import java.util.*;
import org.springframework.data.jpa.repository.JpaRepository;

public interface AlgoritmaKonusuRepository extends JpaRepository<AlgoritmaKonusu, Long> {
  boolean existsByBaslikAndProgramlamaDili(String baslik, String dil);
}
