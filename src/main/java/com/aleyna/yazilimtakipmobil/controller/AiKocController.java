package com.aleyna.yazilimtakipmobil.controller;

import com.aleyna.yazilimtakipmobil.dto.*;
import com.aleyna.yazilimtakipmobil.dto.AiDtos.*;
import com.aleyna.yazilimtakipmobil.service.AiKocService;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/ai")
public class AiKocController {
  @Autowired private AiKocService servis;

  @PostMapping("/coach")
  ApiResponse<KocCevap> koc(@AuthenticationPrincipal Jwt jwt, @Valid @RequestBody KocIstek istek) {
    return ApiResponse.basarili("AI koçu yanıtı.", servis.yanitla(istek));
  }

  @PostMapping("/study-plan")
  ApiResponse<KocCevap> plan(
      @AuthenticationPrincipal Jwt jwt, @Valid @RequestBody CalismaPlaniIstek i) {
    return ApiResponse.basarili("AI çalışma planı.", servis.calismaPlani(i));
  }

  @PostMapping("/prompt-review")
  ApiResponse<KocCevap> prompt(
      @AuthenticationPrincipal Jwt jwt, @Valid @RequestBody PromptGelistirmeIstek i) {
    return ApiResponse.basarili("Prompt iyileştirme önerisi.", servis.promptGelistir(i));
  }
}
