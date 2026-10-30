package com.aleyna.yazilimtakipmobil.controller;

import com.aleyna.yazilimtakipmobil.dto.*;
import com.aleyna.yazilimtakipmobil.dto.AuthDtos.*;
import com.aleyna.yazilimtakipmobil.dto.KullaniciDtos.*;
import com.aleyna.yazilimtakipmobil.service.KullaniciService;
import jakarta.validation.Valid;
import java.util.UUID;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api")
public class KullaniciController {
  @Autowired private KullaniciService servis;

  @GetMapping("/users/me")
  ApiResponse<KullaniciCevap> profil(@AuthenticationPrincipal Jwt jwt) {
    return ApiResponse.basarili("Kullanıcı profili.", servis.profil(id(jwt)));
  }

  @PutMapping("/users/me/preferences")
  ApiResponse<KullaniciCevap> tercih(
      @AuthenticationPrincipal Jwt jwt, @Valid @RequestBody TercihGuncelleme t) {
    return ApiResponse.basarili(
        "Öğrenme tercihleri güncellendi.", servis.tercihGuncelle(id(jwt), t));
  }

  @GetMapping("/dashboard")
  ApiResponse<AnaSayfaCevap> anaSayfa(@AuthenticationPrincipal Jwt jwt) {
    return ApiResponse.basarili("Ana sayfa özeti.", servis.anaSayfa(id(jwt)));
  }

  private UUID id(Jwt jwt) {
    return UUID.fromString(jwt.getSubject());
  }
}
