package com.aleyna.yazilimtakipmobil.dto;

import jakarta.validation.constraints.*;
import java.util.List;

public final class AiDtos {
  private AiDtos() {}

  public record KocIstek(
      @NotBlank @Size(max = 5000) String soru,
      @NotBlank @Size(max = 80) String alan,
      @NotBlank @Size(max = 30) String seviye) {}

  public record CalismaPlaniIstek(
      @NotBlank @Size(max = 80) String alan,
      @NotBlank @Size(max = 30) String seviye,
      String egitimAsamasi,
      @NotBlank @Size(max = 80) String hedef,
      @NotNull @Min(0) @Max(10080) Integer haftalikDakika,
      @Size(max = 100) List<@Size(max = 100) String> oncekiKonular) {}

  public record PromptGelistirmeIstek(
      @NotBlank @Size(max = 3000) String prompt,
      @NotBlank @Size(max = 80) String alan,
      @NotBlank @Size(max = 30) String seviye) {}

  public record KocCevap(String yanit, String model) {}
}
