package com.aleyna.yazilimtakipmobil.dto;

import com.aleyna.yazilimtakipmobil.dto.OgrenmeDtos.KaynakCevap;
import java.time.Instant;
import java.util.*;

public final class KullaniciDtos {
  private KullaniciDtos() {}

  public record AnaSayfaCevap(
      UUID kullaniciId,
      String alan,
      String seviye,
      String hedef,
      Integer haftalikDakika,
      int ilerlemeYuzdesi,
      int tamamlananKonu,
      int toplamKonu,
      String sonCalisilanKonu,
      String siradakiKonu,
      String kisiselCalismaOnerisi,
      int devamEdenProje,
      Instant sonIlerlemeGuncelleme,
      List<KaynakCevap> onerilenKaynaklar) {}
}
