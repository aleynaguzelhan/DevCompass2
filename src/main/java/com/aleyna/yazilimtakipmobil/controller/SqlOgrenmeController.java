package com.aleyna.yazilimtakipmobil.controller;

import com.aleyna.yazilimtakipmobil.dto.*;
import com.aleyna.yazilimtakipmobil.dto.OgrenmeDtos.*;
import com.aleyna.yazilimtakipmobil.service.SqlOgrenmeService;
import jakarta.validation.Valid;
import java.util.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/sql")
public class SqlOgrenmeController {
  @Autowired private SqlOgrenmeService servis;

  @GetMapping("/scenarios")
  ApiResponse<List<SqlSenaryosuCevap>> senaryolar() {
    return ApiResponse.basarili("SQL öğrenme senaryoları.", servis.senaryolar());
  }

  @GetMapping("/scenarios/{id}/exercises")
  ApiResponse<List<SqlAlistirmasiCevap>> alistirmalar(
      @PathVariable Long id, @RequestParam(defaultValue = "false") boolean cozumGoster) {
    return ApiResponse.basarili(
        "SQL alıştırmaları. Sorgular bu API tarafından çalıştırılmaz.",
        servis.alistirmalar(id, cozumGoster));
  }

  @PostMapping("/exercises/{id}/answers")
  ApiResponse<SqlKullaniciCevabi> cevap(
      @AuthenticationPrincipal Jwt jwt,
      @PathVariable Long id,
      @Valid @RequestBody SqlCevapIstek i) {
    return ApiResponse.basarili(
        "SQL cevabı kaydedildi; sorgu çalıştırılmadı veya değerlendirilmedi.",
        servis.cevapKaydet(UUID.fromString(jwt.getSubject()), id, i.sorgu()));
  }

  @GetMapping("/my-answers")
  ApiResponse<List<SqlKullaniciCevabi>> cevaplarim(@AuthenticationPrincipal Jwt jwt) {
    return ApiResponse.basarili(
        "SQL cevaplarım.", servis.cevaplarim(UUID.fromString(jwt.getSubject())));
  }
}
