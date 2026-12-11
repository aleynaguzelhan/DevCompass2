package com.aleyna.yazilimtakipmobil.exception;

import com.aleyna.yazilimtakipmobil.dto.ApiResponse;
import java.util.*;
import org.springframework.http.*;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.*;

@RestControllerAdvice
public class ApiHataYonetimi {
  @ExceptionHandler(KaynakBulunamadiException.class)
  ResponseEntity<ApiResponse<Void>> bulunamadi(KaynakBulunamadiException e) {
    return ResponseEntity.status(404).body(ApiResponse.hata(e.getMessage(), null));
  }

  @ExceptionHandler(CakismaException.class)
  ResponseEntity<ApiResponse<Void>> cakisma(CakismaException e) {
    return ResponseEntity.status(409).body(ApiResponse.hata(e.getMessage(), null));
  }

  @ExceptionHandler(org.springframework.dao.DataIntegrityViolationException.class)
  ResponseEntity<ApiResponse<Void>> veriCakismasi() {
    return ResponseEntity.status(409)
        .body(ApiResponse.hata("Kayıt mevcut verilerle çakışıyor.", null));
  }

  @ExceptionHandler(IllegalArgumentException.class)
  ResponseEntity<ApiResponse<Void>> gecersizIstek(IllegalArgumentException e) {
    return ResponseEntity.badRequest().body(ApiResponse.hata(e.getMessage(), null));
  }

  @ExceptionHandler(AiSaglayiciHazirDegilException.class)
  ResponseEntity<ApiResponse<Void>> aiHatasi(AiSaglayiciHazirDegilException e) {
    return ResponseEntity.status(503).body(ApiResponse.hata(e.getMessage(), null));
  }

  @ExceptionHandler(org.springframework.security.authentication.BadCredentialsException.class)
  ResponseEntity<ApiResponse<Void>> kimlikHatasi() {
    return ResponseEntity.status(401).body(ApiResponse.hata("E-posta veya şifre hatalı.", null));
  }

  @ExceptionHandler(MethodArgumentNotValidException.class)
  ResponseEntity<ApiResponse<Map<String, String>>> dogrulama(MethodArgumentNotValidException e) {
    Map<String, String> alanlar = new LinkedHashMap<>();
    e.getBindingResult()
        .getFieldErrors()
        .forEach(x -> alanlar.putIfAbsent(x.getField(), x.getDefaultMessage()));
    return ResponseEntity.badRequest().body(ApiResponse.hata("İstek doğrulanamadı.", alanlar));
  }

  @ExceptionHandler(Exception.class)
  ResponseEntity<ApiResponse<Void>> beklenmeyen(Exception e) {
    return ResponseEntity.status(500)
        .body(ApiResponse.hata("Beklenmeyen bir sunucu hatası oluştu.", null));
  }
}
