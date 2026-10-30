package com.aleyna.yazilimtakipmobil.service;

import com.aleyna.yazilimtakipmobil.dto.AuthDtos.*;
import com.aleyna.yazilimtakipmobil.dto.IlerlemeDtos.*;
import com.aleyna.yazilimtakipmobil.dto.KullaniciDtos.*;
import com.aleyna.yazilimtakipmobil.entity.*;
import com.aleyna.yazilimtakipmobil.enumtype.ProjeDurumu;
import com.aleyna.yazilimtakipmobil.exception.KaynakBulunamadiException;
import com.aleyna.yazilimtakipmobil.repository.*;
import java.util.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class KullaniciService {
  @Autowired private KullaniciRepository kullanicilar;
  @Autowired private OgrenmeAlaniRepository alanlar;
  @Autowired private YolHaritasiService yol;
  @Autowired private KullaniciIlerlemesiRepository ilerlemeler;
  @Autowired private KullaniciProjesiRepository projeler;
  @Autowired private OgrenmeKaynagiRepository kaynaklar;

  @Transactional(readOnly = true)
  public KullaniciCevap profil(UUID id) {
    return kullanici(kullaniciBul(id));
  }

  @Transactional
  public KullaniciCevap tercihGuncelle(UUID id, TercihGuncelleme t) {
    Kullanici k = kullaniciBul(id);
    OgrenmeAlani a =
        alanlar
            .findById(t.aktifAlanId())
            .orElseThrow(() -> new KaynakBulunamadiException("Öğrenme alanı bulunamadı."));
    k.tercihleriGuncelle(
        t.seviye(), t.egitimAsamasi(), t.hedef(), a, t.haftalikDakika(), t.bildigiDiller(), t.oncekiKonular());
    return kullanici(k);
  }

  @Transactional(readOnly = true)
  public AnaSayfaCevap anaSayfa(UUID id) {
    Kullanici k = kullaniciBul(id);
    int toplam = 0, tamam = 0, yuzde = 0;
    String son = null, sirada = null;
    java.time.Instant sonTarih = null;
    if (k.getAktifAlan() != null) {
      YolHaritasiCevap rh = yol.yolHaritasiGetir(id, k.getAktifAlan().getId());
      toplam = rh.toplamKonu();
      tamam = rh.tamamlananKonu();
      yuzde = rh.ilerlemeYuzdesi();
      sirada =
          rh.konular().stream()
              .filter(x -> !x.tamamlandi())
              .map(KonuIlerleme::baslik)
              .findFirst()
              .orElse(null);
      List<KullaniciIlerlemesi> kayitlar =
          ilerlemeler.findByKullanici(id).stream()
              .filter(x -> x.getKonu().getAlan().getId().equals(k.getAktifAlan().getId()))
              .toList();
      KullaniciIlerlemesi enSon =
          kayitlar.stream()
              .max(Comparator.comparing(KullaniciIlerlemesi::getGuncellendi))
              .orElse(null);
      if (enSon != null) {
        son = enSon.getKonu().getBaslik();
        sonTarih = enSon.getGuncellendi();
      }
    }
    int aktif =
        (int)
            projeler.findByKullaniciId(id).stream()
                .filter(p -> p.getDurum() == ProjeDurumu.DEVAM_EDIYOR)
                .count();
    String calismaOnerisi = calismaOnerisi(k, sirada);
    String alan = k.getAktifAlan() == null ? null : k.getAktifAlan().getAd();
    List<com.aleyna.yazilimtakipmobil.dto.OgrenmeDtos.KaynakCevap> oneriler =
        k.getAktifAlan() == null
            ? List.of()
            : kaynaklar.findAll().stream()
                .filter(x -> alanlaEslesir(alan, x.getAlan()))
                .limit(4)
                .map(
                    x ->
                        new com.aleyna.yazilimtakipmobil.dto.OgrenmeDtos.KaynakCevap(
                            x.getId(),
                            x.getBaslik(),
                            x.getUrl(),
                            x.getAlan(),
                            x.getTeknoloji(),
                            x.getKonu(),
                            x.getSeviye(),
                            x.getAciklama()))
                .toList();
    return new AnaSayfaCevap(
        id,
        alan,
        k.getSeviye(),
        k.getHedef(),
        k.getHaftalikDakika(),
        yuzde,
        tamam,
        toplam,
        son,
        sirada,
        calismaOnerisi,
        aktif,
        sonTarih,
        oneriler);
  }

  private String calismaOnerisi(Kullanici kullanici, String siradakiKonu) {
    if (kullanici.getAktifAlan() == null)
      return "Başlamak için profilinden bir öğrenme alanı seç.";
    if (siradakiKonu == null)
      return "Seçili yol haritasındaki konuları tamamladın. Yeni bir öğrenme alanı seçebilir veya proje önerilerine geçebilirsin.";
    int haftalik = kullanici.getHaftalikDakika() == null ? 0 : kullanici.getHaftalikDakika();
    int gunluk = haftalik == 0 ? 25 : Math.max(10, Math.min(60, haftalik / 5));
    String deneyim = kullanici.getSeviye() == null ? "" : kullanici.getSeviye().toLowerCase(Locale.ROOT);
    String temel = deneyim.contains("ileri")
        ? "Ön bilgini kullanarak konuyu küçük bir uygulama ve testlerle pekiştir"
        : deneyim.contains("orta")
            ? "Konunun temel örneğini uygula, ardından bir varyasyonunu çöz"
            : "Konunun açıklamasını incele ve başlangıç alıştırmasını tamamla";
    String dil = kullanici.getBildigiDiller().stream().findFirst().map(x -> " " + x + " ile").orElse("");
    return "Bu hafta ayırdığın süreye uygun günlük yaklaşık " + gunluk
        + " dakika çalış. " + temel + dil + ": “" + siradakiKonu + "”.";
  }

  private boolean alanlaEslesir(String secili, String kaynak) {
    if (kaynak == null) return false;
    String a = normalizeEtiket(secili), b = normalizeEtiket(kaynak);
    return a.contains(b)
        || b.contains(a)
        || b.equals("genel")
        || (a.contains("yapay zeka") && b.equals("ai/ml"))
        || (a.contains("siber guvenlik") && b.contains("guvenlik"));
  }

  private String normalizeEtiket(String metin) {
    return metin
        .toLowerCase(Locale.ROOT)
        .replace('â', 'a')
        .replace('ı', 'i')
        .replace('ş', 's')
        .replace('ğ', 'g')
        .replace('ü', 'u')
        .replace('ö', 'o')
        .replace('ç', 'c');
  }

  private Kullanici kullaniciBul(UUID id) {
    return kullanicilar
        .findById(id)
        .orElseThrow(() -> new KaynakBulunamadiException("Kullanıcı bulunamadı."));
  }

  private KullaniciCevap kullanici(Kullanici k) {
    return new KullaniciCevap(
        k.getId(),
        k.getAd(),
        k.getEposta(),
        k.getSeviye(),
        k.getEgitimAsamasi(),
        k.getHedef(),
        k.getAktifAlan() == null ? null : k.getAktifAlan().getId(),
        k.getAktifAlan() == null ? null : k.getAktifAlan().getAd(),
        k.getHaftalikDakika(),
        k.getBildigiDiller().stream().toList(),
        k.getOncekiKonular().stream().toList());
  }
}
