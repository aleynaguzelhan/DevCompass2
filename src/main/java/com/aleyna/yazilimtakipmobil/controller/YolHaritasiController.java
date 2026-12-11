package com.aleyna.yazilimtakipmobil.controller;

import com.aleyna.yazilimtakipmobil.dto.*;
import com.aleyna.yazilimtakipmobil.dto.IlerlemeDtos.*;
import com.aleyna.yazilimtakipmobil.entity.*;
import com.aleyna.yazilimtakipmobil.service.*;
import jakarta.validation.Valid;
import java.util.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.*;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api")
public class YolHaritasiController {
  @Autowired private YolHaritasiService servis;
  @Autowired private PdfService pdf;

  @GetMapping("/areas")
  ApiResponse<List<Map<String, Object>>> alanlar() {
    return ApiResponse.basarili(
        "Öğrenme alanları.",
        servis.alanlariGetir().stream()
            .map(
                a ->
                    Map.<String, Object>of(
                        "id", a.getId(),
                        "ad", a.getAd(),
                        "kategori", a.getKategori() == null ? "Kariyer Alanları" : a.getKategori(),
                        "aciklama", a.getAciklama(),
                        "sira", a.getSira() == null ? 99 : a.getSira()))
            .toList());
  }

  @GetMapping("/roadmaps/{alanId}")
  ApiResponse<YolHaritasiCevap> yol(@AuthenticationPrincipal Jwt jwt, @PathVariable Long alanId) {
    return ApiResponse.basarili(
        "Yol haritası.", servis.yolHaritasiGetir(UUID.fromString(jwt.getSubject()), alanId));
  }

  @GetMapping("/topics/{konuId}")
  ApiResponse<KonuIlerleme> konu(@AuthenticationPrincipal Jwt jwt, @PathVariable Long konuId) {
    return ApiResponse.basarili(
        "Konu ayrıntısı.", servis.konuDetayi(UUID.fromString(jwt.getSubject()), konuId));
  }

  @GetMapping("/topics/{konuId}/learning-cycle")
  ApiResponse<KonuOgrenmeDongusu> ogrenmeDongusu(
      @AuthenticationPrincipal Jwt jwt, @PathVariable Long konuId) {
    return ApiResponse.basarili(
        "Konu, kaynaklar, proje ve değerlendirme döngüsü.",
        servis.ogrenmeDongusu(UUID.fromString(jwt.getSubject()), konuId));
  }

  @GetMapping("/progress")
  ApiResponse<GenelIlerlemeCevap> genelIlerleme(@AuthenticationPrincipal Jwt jwt) {
    return ApiResponse.basarili(
        "Genel ilerleme.", servis.genelIlerleme(UUID.fromString(jwt.getSubject())));
  }

  @PutMapping("/progress/topics/{konuId}")
  ApiResponse<Void> ilerleme(
      @AuthenticationPrincipal Jwt jwt,
      @PathVariable Long konuId,
      @Valid @RequestBody IlerlemeGuncelleme istek) {
    servis.ilerlemeKaydet(UUID.fromString(jwt.getSubject()), konuId, istek.tamamlandi());
    return ApiResponse.basarili("İlerleme güncellendi.", null);
  }

  @GetMapping("/roadmaps/{alanId}/pdf")
  ResponseEntity<byte[]> pdfIndir(
      @AuthenticationPrincipal Jwt jwt,
      @PathVariable Long alanId,
      @RequestParam(defaultValue = "hepsi") String kapsam,
      @RequestParam(required = false) Long konuId) {
    byte[] icerik =
        pdf.yolHaritasiniOlustur(UUID.fromString(jwt.getSubject()), alanId, kapsam, konuId);
    return ResponseEntity.ok()
        .contentType(MediaType.APPLICATION_PDF)
        .header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=ogrenme-yol-haritasi.pdf")
        .body(icerik);
  }
}
