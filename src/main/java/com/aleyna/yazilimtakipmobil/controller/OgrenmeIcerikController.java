package com.aleyna.yazilimtakipmobil.controller;

import com.aleyna.yazilimtakipmobil.dto.*;
import com.aleyna.yazilimtakipmobil.dto.OgrenmeDtos.*;
import com.aleyna.yazilimtakipmobil.service.KullaniciAktiviteService;
import com.aleyna.yazilimtakipmobil.service.OgrenmeIcerikService;
import jakarta.validation.Valid;
import java.util.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api")
public class OgrenmeIcerikController {
  @Autowired private OgrenmeIcerikService servis;
  @Autowired private KullaniciAktiviteService aktivite;

  @GetMapping("/algorithms/languages")
  ApiResponse<List<String>> diller() {
    return ApiResponse.basarili("Desteklenen algoritma çalışma dilleri.", servis.dilleriGetir());
  }

  @GetMapping("/algorithms/topics")
  ApiResponse<List<AlgoritmaKonuCevap>> algoritmalar(
      @RequestParam(required = false) String dil,
      @RequestParam(required = false) String kategori,
      @RequestParam(required = false) String seviye) {
    return ApiResponse.basarili(
        "Algoritma konuları.", servis.algoritmaGetir(dil, kategori, seviye));
  }

  @GetMapping("/algorithms/exercises")
  ApiResponse<List<AlistirmaCevap>> alistirmalar(
      @RequestParam(required = false) Long konuId,
      @RequestParam(defaultValue = "false") boolean cozumGoster) {
    return ApiResponse.basarili(
        "Algoritma alıştırmaları.", servis.alistirmaGetir(konuId, cozumGoster));
  }

  @GetMapping("/terms")
  ApiResponse<List<TerimCevap>> terimler(
      @RequestParam(required = false) String kategori,
      @RequestParam(required = false) String alan,
      @RequestParam(required = false) String seviye) {
    return ApiResponse.basarili("Yazılım terimleri.", servis.terimGetir(kategori, alan, seviye));
  }

  @GetMapping("/terms/{id}")
  ApiResponse<TerimCevap> terim(@PathVariable Long id) {
    return ApiResponse.basarili("Yazılım terimi.", servis.terimDetayi(id));
  }

  @GetMapping("/interview-questions")
  ApiResponse<List<MulakatCevap>> mulakatlar(
      @RequestParam(required = false) String alan,
      @RequestParam(required = false) String teknoloji,
      @RequestParam(required = false) String konu,
      @RequestParam(required = false) String seviye,
      @RequestParam(required = false) String soruTuru,
      @RequestParam(defaultValue = "false") boolean cevapGoster) {
    return ApiResponse.basarili(
        "Mülakat soruları.",
        servis.mulakatGetir(alan, teknoloji, konu, seviye, soruTuru, cevapGoster));
  }

  @GetMapping("/interview-questions/languages")
  ApiResponse<List<String>> mulakatDilleri() {
    return ApiResponse.basarili("Mülakat sorusu bulunan programlama dilleri.", servis.mulakatDilleriniGetir());
  }

  @PostMapping("/algorithms/exercises/{id}/attempts")
  ApiResponse<AlistirmaSonucuCevap> deneme(
      @AuthenticationPrincipal Jwt jwt,
      @PathVariable Long id,
      @Valid @RequestBody AlistirmaCevabiIstek i) {
    return ApiResponse.basarili(
        "Alıştırma denemesi kaydedildi. Otomatik kod değerlendirmesi yapılmadı.",
        aktivite.denemeKaydet(UUID.fromString(jwt.getSubject()), id, i));
  }

  @GetMapping("/me/exercise-results")
  ApiResponse<List<AlistirmaSonucuCevap>> denemelerim(@AuthenticationPrincipal Jwt jwt) {
    return ApiResponse.basarili(
        "Alıştırma sonuçlarım.", aktivite.denemelerim(UUID.fromString(jwt.getSubject())));
  }

  @PostMapping("/interview-questions/{id}/answers")
  ApiResponse<MulakatCevabiCevap> cevap(
      @AuthenticationPrincipal Jwt jwt,
      @PathVariable Long id,
      @Valid @RequestBody MulakatCevabiIstek i) {
    return ApiResponse.basarili(
        "Mülakat cevabı kaydedildi.",
        aktivite.mulakatCevabiKaydet(UUID.fromString(jwt.getSubject()), id, i));
  }

  @GetMapping("/me/interview-answers")
  ApiResponse<List<MulakatCevabiCevap>> cevaplarim(@AuthenticationPrincipal Jwt jwt) {
    return ApiResponse.basarili(
        "Mülakat cevaplarım.", aktivite.cevaplarim(UUID.fromString(jwt.getSubject())));
  }
}
