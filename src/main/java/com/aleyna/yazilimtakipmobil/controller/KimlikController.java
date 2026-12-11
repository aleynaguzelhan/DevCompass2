package com.aleyna.yazilimtakipmobil.controller;

import com.aleyna.yazilimtakipmobil.dto.*;
import com.aleyna.yazilimtakipmobil.dto.AuthDtos.*;
import com.aleyna.yazilimtakipmobil.service.KimlikService;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.*;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/auth")
public class KimlikController {
  @Autowired private KimlikService servis;

  @PostMapping("/register")
  ResponseEntity<ApiResponse<TokenCevap>> kayit(@Valid @RequestBody KayitIstek i) {
    return ResponseEntity.status(201)
        .body(ApiResponse.basarili("Kayıt oluşturuldu.", servis.kayitOl(i)));
  }

  @PostMapping("/login")
  ApiResponse<TokenCevap> giris(@Valid @RequestBody GirisIstek i) {
    return ApiResponse.basarili("Giriş başarılı.", servis.girisYap(i));
  }
}
