package com.aleyna.yazilimtakipmobil.dto;

import jakarta.validation.constraints.*;
import java.util.*;

public final class OgrenmeDtos {
  private OgrenmeDtos() {}

  public record AlgoritmaKonuCevap(
      Long id,
      String baslik,
      String kategori,
      String programlamaDili,
      String seviye,
      String aciklama,
      String calismaMantigi,
      String ornek,
      String zamanKarmasikligi,
      String alanKarmasikligi) {}

  public record AlistirmaCevap(
      Long id,
      Long konuId,
      String konu,
      String baslik,
      String problem,
      String girdiCiktiOrnegi,
      String kisitlar,
      String ipucu,
      String cozumMantigi,
      String testSenaryolari,
      String zorluk) {}

  public record TerimCevap(
      Long id,
      String ad,
      String kategori,
      String alan,
      String seviye,
      String basitTanim,
      String benzetme,
      String teknikAciklama,
      String kodOrnegi,
      String kullanimAlani,
      String yanlisAnlama,
      String alistirma,
      String simulasyonAdimlari) {}

  public record MulakatCevap(
      Long id,
      String baslik,
      String alan,
      String teknoloji,
      String konu,
      String seviye,
      String soruTuru,
      String soru,
      String cevapBeklentisi,
      String ornekCevap) {}

  public record ProjeIstek(
      @NotBlank @Size(max = 160) String ad,
      @NotBlank @Size(max = 60) String alan,
      @NotBlank @Size(max = 30) String seviye,
      @Size(max = 2400) String aciklama,
      @Size(max = 1200) String teknolojiler,
      @Size(max = 1200) String hedefler,
      @Size(max = 500) @Pattern(regexp = "^$|https://github\\.com/[^\\s]+$") String githubUrl,
      @NotNull String durum) {}

  public record ProjeCevap(
      Long id,
      String ad,
      String alan,
      String seviye,
      String aciklama,
      String teknolojiler,
      String hedefler,
      String githubUrl,
      String durum,
      java.time.Instant guncellendi,
      List<ProjeAdimiCevap> adimlar) {}

  public record ProjeOnerisiCevap(
      Long id,
      String baslik,
      String alan,
      String seviye,
      String aciklama,
      String gelistirmeAdimlari,
      String testSenaryolari) {}

  public record ProjeAdimiIstek(
      @NotBlank @Size(max = 180) String baslik,
      @Size(max = 1200) String aciklama,
      @Positive int sira) {}

  public record ProjeAdimiCevap(
      Long id, String baslik, String aciklama, int sira, boolean tamamlandi) {}

  public record GitDersiCevap(
      Long id,
      String baslik,
      String seviye,
      int sira,
      String aciklama,
      String komutOrnekleri,
      String gorev,
      String basariOlcutu,
      boolean tamamlandi) {}

  public record GitIlerlemeCevap(
      int tamamlananDers, int toplamDers, int ilerlemeYuzdesi, List<GitDersiCevap> dersler) {}

  public record KaynakCevap(
      Long id,
      String baslik,
      String url,
      String alan,
      String teknoloji,
      String konu,
      String seviye,
      String aciklama) {}

  public record AlistirmaCevabiIstek(
      @NotBlank @Size(max = 8000) String cevap, @NotNull Boolean tamamlandi) {}

  public record AlistirmaSonucuCevap(
      Long id,
      Long alistirmaId,
      String baslik,
      String kullaniciCevabi,
      boolean tamamlandi,
      int denemeSayisi,
      java.time.Instant sonDeneme) {}

  public record MulakatCevabiIstek(@NotBlank @Size(max = 6000) String cevap) {}

  public record MulakatCevabiCevap(
      Long id, Long soruId, String soru, String cevap, java.time.Instant sorulduguZaman) {}

  public record ProjeNotuIstek(@NotBlank @Size(max = 4000) String metin) {}

  public record ProjeNotuCevap(
      Long id, Long projeId, String metin, java.time.Instant olusturuldu) {}

  public record SqlSenaryosuCevap(
      Long id, String baslik, String seviye, String aciklama, String tabloSemasi) {}

  public record SqlAlistirmasiCevap(
      Long id,
      Long senaryoId,
      String baslik,
      String gorev,
      String beklenenKolonlar,
      String ipucu,
      String ornekCozum,
      String testNotlari) {}

  public record SqlCevapIstek(@NotBlank @Size(max = 8000) String sorgu) {}

  public record SqlKullaniciCevabi(
      Long id, Long alistirmaId, String baslik, String sorgu, java.time.Instant gonderimZamani) {}
}
