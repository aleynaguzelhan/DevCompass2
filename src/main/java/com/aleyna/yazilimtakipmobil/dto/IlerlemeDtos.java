package com.aleyna.yazilimtakipmobil.dto;

import com.aleyna.yazilimtakipmobil.dto.OgrenmeDtos.KaynakCevap;
import java.util.List;
import jakarta.validation.constraints.NotNull;

public final class IlerlemeDtos {
  private IlerlemeDtos() {}

  public record IlerlemeGuncelleme(@NotNull Boolean tamamlandi) {}

  public record KonuIlerleme(
      Long konuId,
      String baslik,
      String aciklama,
      String seviye,
      int sira,
      boolean tamamlandi,
      String onKosullar,
      String alistirmalar,
      String projeOnerileri,
      String kaynaklar) {}

  public record KonuOgrenmeDongusu(
      KonuIlerleme konu,
      List<com.aleyna.yazilimtakipmobil.dto.OgrenmeDtos.AlistirmaCevap> alistirmalar,
      List<KaynakCevap> kaynaklar,
      List<com.aleyna.yazilimtakipmobil.dto.OgrenmeDtos.ProjeOnerisiCevap> projeler,
      List<com.aleyna.yazilimtakipmobil.dto.OgrenmeDtos.MulakatCevap> mulakatSorulari) {}

  public record YolHaritasiCevap(
      Long alanId,
      String alan,
      String kullaniciSeviyesi,
      String hedef,
      int tamamlananKonu,
      int toplamKonu,
      int ilerlemeYuzdesi,
      java.util.List<KonuIlerleme> konular) {}

  public record GenelIlerlemeCevap(
      int tamamlananKonu,
      int toplamOrtakKonu,
      int ilerlemeYuzdesi,
      java.util.List<KonuIlerleme> tamamlananlar) {}
}
