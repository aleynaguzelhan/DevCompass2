package com.aleyna.yazilimtakipmobil.dto;

import jakarta.validation.constraints.*;
import java.util.List;
import java.util.UUID;

public final class AuthDtos {
  private AuthDtos() {}

  public record KayitIstek(
      @NotBlank @Size(max = 120) String ad,
      @NotBlank @Email @Size(max = 180) String eposta,
      @NotBlank @Size(min = 8, max = 72) String sifre) {}

  public record GirisIstek(@NotBlank @Email String eposta, @NotBlank String sifre) {}

  public record TercihGuncelleme(
      @NotBlank @Size(max = 30) String seviye,
      @Pattern(regexp = "^(MESLEK_LISESI|UNIVERSITE_HAZIRLIK|UNIVERSITE_1|UNIVERSITE_2|UNIVERSITE_3|UNIVERSITE_4|MEZUN|DIGER)?$")
          String egitimAsamasi,
      @NotBlank @Size(max = 80) String hedef,
      @NotNull Long aktifAlanId,
      @NotNull @Min(0) @Max(10080) Integer haftalikDakika,
      @Size(max = 20) List<@NotBlank @Size(max = 40) String> bildigiDiller,
      @Size(max = 100) List<@NotBlank @Size(max = 100) String> oncekiKonular) {}

  public record KullaniciCevap(
      UUID id,
      String ad,
      String eposta,
      String seviye,
      String egitimAsamasi,
      String hedef,
      Long aktifAlanId,
      String aktifAlan,
      Integer haftalikDakika,
      List<String> bildigiDiller,
      List<String> oncekiKonular) {}

  public record TokenCevap(String token, String tokenTuru, KullaniciCevap kullanici) {}
}
