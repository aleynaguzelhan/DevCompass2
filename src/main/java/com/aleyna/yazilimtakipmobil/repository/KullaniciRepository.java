package com.aleyna.yazilimtakipmobil.repository;

import com.aleyna.yazilimtakipmobil.entity.Kullanici;
import java.util.*;
import org.springframework.data.jpa.repository.JpaRepository;

public interface KullaniciRepository extends JpaRepository<Kullanici, UUID> {
  Optional<Kullanici> findByEposta(String eposta);

  boolean existsByEposta(String eposta);
}
