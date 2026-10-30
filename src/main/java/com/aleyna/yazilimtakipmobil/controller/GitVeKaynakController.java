package com.aleyna.yazilimtakipmobil.controller;

import com.aleyna.yazilimtakipmobil.dto.*;
import com.aleyna.yazilimtakipmobil.dto.OgrenmeDtos.*;
import com.aleyna.yazilimtakipmobil.service.GitVeKaynakService;
import jakarta.validation.constraints.NotNull;
import java.util.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

@Validated
@RestController
@RequestMapping("/api")
public class GitVeKaynakController {
  @Autowired private GitVeKaynakService servis;

  @GetMapping("/git/lessons")
  ApiResponse<GitIlerlemeCevap> dersler(@AuthenticationPrincipal Jwt jwt) {

    return ApiResponse.basarili(
        "Git ve GitHub dersleri.", servis.dersleriGetir(UUID.fromString(jwt.getSubject())));
  }

  @PutMapping("/git/lessons/{dersId}/progress")
  ApiResponse<Void> ilerleme(
      @AuthenticationPrincipal Jwt jwt,
      @PathVariable Long dersId,
      @RequestParam @NotNull Boolean tamamlandi) {
    servis.ilerlemeyiGuncelle(UUID.fromString(jwt.getSubject()), dersId, tamamlandi);
    return ApiResponse.basarili("Ders ilerlemesi güncellendi.", null);
  }

  @GetMapping("/resources")
  ApiResponse<List<KaynakCevap>> kaynaklar(
      @RequestParam(required = false) String alan,
      @RequestParam(required = false) String teknoloji,
      @RequestParam(required = false) String seviye) {
    return ApiResponse.basarili("Öğrenme kaynakları.", servis.kaynakGetir(alan, teknoloji, seviye));
  }
}
