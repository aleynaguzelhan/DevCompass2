package com.aleyna.yazilimtakipmobil.repository;

import com.aleyna.yazilimtakipmobil.entity.GitDersi;
import java.util.*;
import org.springframework.data.jpa.repository.JpaRepository;

public interface GitDersiRepository extends JpaRepository<GitDersi, Long> {
  List<GitDersi> findAllByOrderBySira();
}
