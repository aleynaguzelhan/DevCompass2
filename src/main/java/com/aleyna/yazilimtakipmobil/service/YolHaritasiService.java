package com.aleyna.yazilimtakipmobil.service;

import com.aleyna.yazilimtakipmobil.dto.IlerlemeDtos.*;
import com.aleyna.yazilimtakipmobil.entity.*;
import com.aleyna.yazilimtakipmobil.exception.KaynakBulunamadiException;
import com.aleyna.yazilimtakipmobil.repository.*;
import com.aleyna.yazilimtakipmobil.dto.OgrenmeDtos.*;
import java.util.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class YolHaritasiService {
  @Autowired private OgrenmeAlaniRepository alanlar;
  @Autowired private KonuRepository konular;
  @Autowired private KullaniciRepository kullanicilar;
  @Autowired private KullaniciIlerlemesiRepository ilerlemeler;
  @Autowired private OgrenmeKaynagiRepository kaynaklar;
  @Autowired private ProjeOnerisiRepository projeOnerileri;
  @Autowired private MulakatSorusuRepository mulakatSorulari;
  @Autowired private AlgoritmaKonusuRepository algoritmaKonulari;
  @Autowired private AlgoritmaAlistirmasiRepository algoritmaAlistirmalari;

  public List<OgrenmeAlani> alanlariGetir() {
    return alanlar.findAllByOrderBySiraAscIdAsc();
  }

  @Transactional(readOnly = true)
  public YolHaritasiCevap yolHaritasiGetir(UUID kullaniciId, Long alanId) {
    Kullanici u =
        kullanicilar
            .findById(kullaniciId)
            .orElseThrow(() -> new KaynakBulunamadiException("Kullanıcı bulunamadı."));
    OgrenmeAlani a =
        alanlar
            .findById(alanId)
            .orElseThrow(() -> new KaynakBulunamadiException("Öğrenme alanı bulunamadı."));
    List<Konu> liste = konular.findByAlanIdOrderBySira(alanId);
    Map<Long, Boolean> durum = new HashMap<>();
    Map<String, Boolean> ortakDurum = new HashMap<>();
    ilerlemeler
        .findByKullanici(kullaniciId)
        .forEach(x -> ortakDurum.put(x.getKonuAnahtari(), x.isTamamlandi()));
    List<KonuIlerleme> cevap =
        liste.stream()
            .map(
                k ->
                    new KonuIlerleme(
                        k.getId(),
                        k.getBaslik(),
                        k.getAciklama(),
                        k.getSeviye(),
                        k.getSira(),
                        ortakDurum.getOrDefault(k.getOrtakKonuAnahtari(), false),
                        k.getOnKosullar(),
                        k.getAlistirmalar(),
                        k.getProjeOnerileri(),
                        k.getKaynaklar()))
            .toList();
    int tamam = (int) cevap.stream().filter(KonuIlerleme::tamamlandi).count();
    int yuzde = cevap.isEmpty() ? 0 : Math.round(100f * tamam / cevap.size());
    return new YolHaritasiCevap(
        a.getId(), a.getAd(), u.getSeviye(), u.getHedef(), tamam, cevap.size(), yuzde, cevap);
  }

  @Transactional
  public void ilerlemeKaydet(UUID kullaniciId, Long konuId, boolean tamamlandi) {
    Kullanici u =
        kullanicilar
            .findById(kullaniciId)
            .orElseThrow(() -> new KaynakBulunamadiException("Kullanıcı bulunamadı."));
    Konu k =
        konular
            .findById(konuId)
            .orElseThrow(() -> new KaynakBulunamadiException("Konu bulunamadı."));
    KullaniciIlerlemesi kayit =
        ilerlemeler
            .findByKullaniciAndAnahtar(kullaniciId, k.getOrtakKonuAnahtari())
            .orElseGet(() -> new KullaniciIlerlemesi(u, k, tamamlandi));
    kayit.tamamlandiMiGuncelle(k, tamamlandi);
    ilerlemeler.save(kayit);
  }

  public Konu konuGetir(Long alanId, Long konuId) {
    return konular
        .findByIdAndAlanId(konuId, alanId)
        .orElseThrow(() -> new KaynakBulunamadiException("Konu bu öğrenme alanında bulunamadı."));
  }

  @Transactional(readOnly = true)
  public KonuIlerleme konuDetayi(UUID uid, Long konuId) {
    Konu k =
        konular
            .findById(konuId)
            .orElseThrow(() -> new KaynakBulunamadiException("Konu bulunamadı."));
    boolean tamamlandi =
        ilerlemeler
            .findByKullaniciAndAnahtar(uid, k.getOrtakKonuAnahtari())
            .map(KullaniciIlerlemesi::isTamamlandi)
            .orElse(false);
    return konuDto(k, tamamlandi);
  }

  @Transactional(readOnly = true)
  public KonuOgrenmeDongusu ogrenmeDongusu(UUID uid, Long konuId) {
    Konu konu = konular.findById(konuId)
        .orElseThrow(() -> new KaynakBulunamadiException("Konu bulunamadı."));
    Kullanici kullanici = kullanicilar.findById(uid)
        .orElseThrow(() -> new KaynakBulunamadiException("Kullanıcı bulunamadı."));
    boolean tamamlandi = ilerlemeler.findByKullaniciAndAnahtar(uid, konu.getOrtakKonuAnahtari())
        .map(KullaniciIlerlemesi::isTamamlandi).orElse(false);
    String baslik = normalize(konu.getBaslik());
    Set<Long> ilgiliAlgoritmaKonulari = algoritmaKonulari.findAll().stream()
        .filter(a -> metinIcerir(a.getBaslik() + " " + a.getKategori(), baslik))
        .map(AlgoritmaKonusu::getId).collect(java.util.stream.Collectors.toSet());
    List<AlistirmaCevap> konuAlistirmalari = algoritmaAlistirmalari.findAll().stream()
        .filter(a -> ilgiliAlgoritmaKonulari.contains(a.getKonu().getId()))
        .limit(10)
        .map(a -> new AlistirmaCevap(a.getId(), a.getKonu().getId(), a.getKonu().getBaslik(),
            a.getBaslik(), a.getProblem(), a.getGirdiCiktiOrnegi(), a.getKisitlar(), a.getIpucu(),
            null, a.getTestSenaryolari(), a.getZorluk())).toList();
    List<KaynakCevap> secilenKaynaklar = kaynaklar.findAll().stream()
        .filter(k -> metinIcerir(k.getKonu(), baslik) || metinIcerir(k.getBaslik(), baslik))
        .limit(8)
        .map(k -> new KaynakCevap(k.getId(), k.getBaslik(), k.getUrl(), k.getAlan(), k.getTeknoloji(),
            k.getKonu(), k.getSeviye(), k.getAciklama())).toList();
    if (secilenKaynaklar.isEmpty()) {
      secilenKaynaklar = kaynaklar.findAll().stream()
          .filter(k -> etiketEslesir(konu.getAlan().getAd(), k.getAlan()))
          .filter(k -> seviyeEslesir(kullanici.getSeviye(), k.getSeviye()))
          .limit(4)
          .map(k -> new KaynakCevap(k.getId(), k.getBaslik(), k.getUrl(), k.getAlan(), k.getTeknoloji(),
              k.getKonu(), k.getSeviye(), k.getAciklama())).toList();
    }
    String alan = konu.getAlan().getAd();
    List<ProjeOnerisiCevap> projeler = projeOnerileri.findAll().stream()
        .filter(p -> etiketEslesir(alan, p.getAlan()))
        .filter(p -> seviyeEslesir(kullanici.getSeviye(), p.getSeviye()))
        .filter(p -> metinIcerir(p.getBaslik() + " " + p.getAciklama(), baslik))
        .limit(3)
        .map(p -> new ProjeOnerisiCevap(p.getId(), p.getBaslik(), p.getAlan(), p.getSeviye(),
            p.getAciklama(), p.getGelistirmeAdimlari(), p.getTestSenaryolari())).toList();
    if (projeler.isEmpty()) {
      projeler = List.of(new ProjeOnerisiCevap(null, konu.getBaslik() + " mini projesi", alan,
          konu.getSeviye(), konu.getProjeOnerileri(),
          "1) " + konu.getBaslik() + " için çalışan küçük bir özellik oluştur. 2) Girdi doğrulama ve hata durumlarını ekle. 3) README ile kullanımını açıkla.",
          "Başarılı örnek, boş/hatalı girdi ve sınır durumlarını elle veya birim testiyle kontrol et."));
    }
    List<MulakatCevap> sorular = mulakatSorulari.findAll().stream()
        .filter(q -> etiketEslesir(alan, q.getAlan()))
        .filter(q -> metinIcerir(q.getKonu(), baslik) || metinIcerir(q.getBaslik(), baslik))
        .limit(5)
        .map(q -> new MulakatCevap(q.getId(), q.getBaslik(), q.getAlan(), q.getTeknoloji(), q.getKonu(),
            q.getSeviye(), q.getSoruTuru(), q.getSoru(), q.getCevapBeklentisi(), null)).toList();
    return new KonuOgrenmeDongusu(konuDto(konu, tamamlandi), konuAlistirmalari,
        secilenKaynaklar, projeler, sorular);
  }

  private boolean metinIcerir(String metin, String hedef) {
    if (metin == null || metin.isBlank()) return false;
    String normalizeMetin = normalize(metin);
    return normalizeMetin.contains(hedef) || hedef.contains(normalizeMetin)
        || hedef.split(" ").length > 1 && Arrays.stream(hedef.split(" "))
            .filter(t -> t.length() > 3).anyMatch(normalizeMetin::contains);
  }

  private boolean etiketEslesir(String alan, String etiket) {
    String a = normalize(alan), b = normalize(etiket);
    return a.contains(b) || b.contains(a) || b.equals("genel")
        || a.contains("backend") && b.equals("backend")
        || a.contains("mobil") && b.contains("mobil");
  }

  private boolean seviyeEslesir(String profil, String onerilen) {
    return profil == null || profil.isBlank() || profil.equalsIgnoreCase(onerilen)
        || "orta".equalsIgnoreCase(profil) && !"ileri".equalsIgnoreCase(onerilen)
        || "ileri".equalsIgnoreCase(profil);
  }

  private String normalize(String value) {
    if (value == null) return "";
    return value.toLowerCase(Locale.ROOT).replace('ı', 'i').replace('ş', 's')
        .replace('ğ', 'g').replace('ü', 'u').replace('ö', 'o').replace('ç', 'c');
  }

  @Transactional(readOnly = true)
  public GenelIlerlemeCevap genelIlerleme(UUID uid) {
    List<Konu> hepsi = konular.findAll();
    Map<String, Konu> tekil = new LinkedHashMap<>();
    hepsi.forEach(k -> tekil.putIfAbsent(k.getOrtakKonuAnahtari(), k));
    Map<String, Boolean> durum = new HashMap<>();
    ilerlemeler.findByKullanici(uid).forEach(i -> durum.put(i.getKonuAnahtari(), i.isTamamlandi()));
    List<KonuIlerleme> tamam =
        tekil.values().stream()
            .filter(k -> durum.getOrDefault(k.getOrtakKonuAnahtari(), false))
            .map(k -> konuDto(k, true))
            .toList();
    int toplam = tekil.size();
    return new GenelIlerlemeCevap(
        tamam.size(), toplam, toplam == 0 ? 0 : Math.round(100f * tamam.size() / toplam), tamam);
  }

  private KonuIlerleme konuDto(Konu k, boolean tamamlandi) {
    return new KonuIlerleme(
        k.getId(),
        k.getBaslik(),
        k.getAciklama(),
        k.getSeviye(),
        k.getSira(),
        tamamlandi,
        k.getOnKosullar(),
        k.getAlistirmalar(),
        k.getProjeOnerileri(),
        k.getKaynaklar());
  }
}
