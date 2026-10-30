package com.aleyna.yazilimtakipmobil.controller;

import com.aleyna.yazilimtakipmobil.dto.*;
import com.aleyna.yazilimtakipmobil.dto.OgrenmeDtos.*;
import com.aleyna.yazilimtakipmobil.entity.ProjeOnerisi;
import com.aleyna.yazilimtakipmobil.service.KullaniciProjesiService;
import jakarta.validation.Valid;
import java.util.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.*;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api")
public class KullaniciProjesiController {
  @Autowired private KullaniciProjesiService servis;

  @GetMapping("/projects")
  ApiResponse<List<Map<String, Object>>> oneriler(
      @RequestParam(required = false) String alan, @RequestParam(required = false) String seviye) {
    List<Map<String, Object>> sonuc =
        servis.onerileriGetir(alan, seviye).stream().map(this::map).toList();
    return ApiResponse.basarili("Proje önerileri.", sonuc);
  }

  private Map<String, Object> map(ProjeOnerisi p) {
    return Map.of(
        "id",
        p.getId(),
        "baslik",
        p.getBaslik(),
        "alan",
        p.getAlan(),
        "seviye",
        p.getSeviye(),
        "aciklama",
        p.getAciklama(),
        "sinifTasarimi",
        p.getSinifTasarimi(),
        "testSenaryolari",
        p.getTestSenaryolari(),
        "gelistirmeAdimlari",
        p.getGelistirmeAdimlari());
  }

  @GetMapping("/my-projects")
  ApiResponse<List<ProjeCevap>> liste(@AuthenticationPrincipal Jwt jwt) {
    return ApiResponse.basarili("Projelerim.", servis.listele(id(jwt)));
  }

  @PostMapping("/my-projects")
  ResponseEntity<ApiResponse<ProjeCevap>> olustur(
      @AuthenticationPrincipal Jwt jwt, @Valid @RequestBody ProjeIstek i) {
    return ResponseEntity.status(201)
        .body(ApiResponse.basarili("Proje oluşturuldu.", servis.olustur(id(jwt), i)));
  }

  @PutMapping("/my-projects/{id}")
  ApiResponse<ProjeCevap> guncelle(
      @AuthenticationPrincipal Jwt jwt, @PathVariable Long id, @Valid @RequestBody ProjeIstek i) {
    return ApiResponse.basarili("Proje güncellendi.", servis.guncelle(id(jwt), id, i));
  }

  @DeleteMapping("/my-projects/{id}")
  ApiResponse<Void> sil(@AuthenticationPrincipal Jwt jwt, @PathVariable Long id) {
    servis.sil(id(jwt), id);
    return ApiResponse.basarili("Proje silindi.", null);
  }

  @GetMapping("/my-projects/{id}/steps")
  ApiResponse<List<ProjeAdimiCevap>> adimlar(
      @AuthenticationPrincipal Jwt jwt, @PathVariable Long id) {
    return ApiResponse.basarili("Proje adımları.", servis.adimlariGetir(id(jwt), id));
  }

  @PostMapping("/my-projects/{id}/steps")
  ResponseEntity<ApiResponse<ProjeAdimiCevap>> adimEkle(
      @AuthenticationPrincipal Jwt jwt,
      @PathVariable Long id,
      @Valid @RequestBody ProjeAdimiIstek i) {
    return ResponseEntity.status(201)
        .body(ApiResponse.basarili("Proje adımı eklendi.", servis.adimEkle(id(jwt), id, i)));
  }

  @PatchMapping("/my-projects/{id}/steps/{adimId}")
  ApiResponse<ProjeAdimiCevap> adimDurumu(
      @AuthenticationPrincipal Jwt jwt,
      @PathVariable Long id,
      @PathVariable Long adimId,
      @RequestParam boolean tamamlandi) {
    return ApiResponse.basarili(
        "Proje adımı güncellendi.", servis.adimDurumu(id(jwt), id, adimId, tamamlandi));
  }

  @GetMapping("/my-projects/{id}/notes")
  ApiResponse<List<ProjeNotuCevap>> notlar(
      @AuthenticationPrincipal Jwt jwt, @PathVariable Long id) {
    return ApiResponse.basarili("Proje notları.", servis.notlariGetir(id(jwt), id));
  }

  @PostMapping("/my-projects/{id}/notes")
  ResponseEntity<ApiResponse<ProjeNotuCevap>> notEkle(
      @AuthenticationPrincipal Jwt jwt,
      @PathVariable Long id,
      @Valid @RequestBody ProjeNotuIstek i) {
    return ResponseEntity.status(201)
        .body(ApiResponse.basarili("Proje notu eklendi.", servis.notEkle(id(jwt), id, i.metin())));
  }

  @DeleteMapping("/my-projects/{id}/notes/{notId}")
  ApiResponse<Void> notSil(
      @AuthenticationPrincipal Jwt jwt, @PathVariable Long id, @PathVariable Long notId) {
    servis.notSil(id(jwt), id, notId);
    return ApiResponse.basarili("Proje notu silindi.", null);
  }

  private UUID id(Jwt jwt) {
    return UUID.fromString(jwt.getSubject());
  }
}
