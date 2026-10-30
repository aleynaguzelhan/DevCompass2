package com.aleyna.yazilimtakipmobil.service;

import com.aleyna.yazilimtakipmobil.dto.OgrenmeDtos.*;
import com.aleyna.yazilimtakipmobil.entity.*;
import com.aleyna.yazilimtakipmobil.repository.*;
import java.util.*;
import java.util.stream.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class OgrenmeIcerikService {
  @Autowired private AlgoritmaKonusuRepository algoritmalar;
  @Autowired private AlgoritmaAlistirmasiRepository alistirmalar;
  @Autowired private YazilimTerimiRepository terimler;
  @Autowired private MulakatSorusuRepository mulakatlar;

  @Transactional(readOnly = true)
  public List<AlgoritmaKonuCevap> algoritmaGetir(String dil, String kategori, String seviye) {
    return algoritmalar.findAll().stream()
        .filter(k -> bosVeyaEslesir(dil, k.getProgramlamaDili()))
        .filter(k -> bosVeyaEslesir(kategori, k.getKategori()))
        .filter(k -> bosVeyaEslesir(seviye, k.getSeviye()))
        .sorted(
            Comparator.comparing(AlgoritmaKonusu::getKategori)
                .thenComparing(AlgoritmaKonusu::getBaslik))
        .map(this::algoritmaDto)
        .toList();
  }

  public List<String> dilleriGetir() {
    return List.of("C++", "Python", "Java", "JavaScript", "C");
  }

  @Transactional(readOnly = true)
  public List<AlistirmaCevap> alistirmaGetir(Long konuId, boolean cozumGoster) {
    return alistirmalar.findAll().stream()
        .filter(a -> konuId == null || a.getKonu().getId().equals(konuId))
        .map(
            a ->
                new AlistirmaCevap(
                    a.getId(),
                    a.getKonu().getId(),
                    a.getKonu().getBaslik(),
                    a.getBaslik(),
                    a.getProblem(),
                    a.getGirdiCiktiOrnegi(),
                    a.getKisitlar(),
                    a.getIpucu(),
                    cozumGoster ? a.getCozumMantigi() : null,
                    a.getTestSenaryolari(),
                    a.getZorluk()))
        .toList();
  }

  @Transactional(readOnly = true)
  public List<TerimCevap> terimGetir(String kategori, String alan, String seviye) {
    return terimler.findAll().stream()
        .filter(t -> bosVeyaEslesir(kategori, t.getKategori()))
        .filter(t -> bosVeyaEslesir(alan, t.getAlan()))
        .filter(t -> bosVeyaEslesir(seviye, t.getSeviye()))
        .sorted(
            Comparator.comparing(YazilimTerimi::getKategori).thenComparing(YazilimTerimi::getAd))
        .map(
            t ->
                new TerimCevap(
                    t.getId(),
                    t.getAd(),
                    t.getKategori(),
                    t.getAlan(),
                    t.getSeviye(),
                    t.getBasitTanim(),
                    t.getBenzetme(),
                    t.getTeknikAciklama(),
                    t.getKodOrnegi(),
                    t.getKullanimAlani(),
                    t.getYanlisAnlama(),
                    t.getAlistirma(),
                    t.getSimulasyonAdimlari()))
        .toList();
  }

  @Transactional(readOnly = true)
  public TerimCevap terimDetayi(Long id) {
    YazilimTerimi t =
        terimler
            .findById(id)
            .orElseThrow(
                () ->
                    new com.aleyna.yazilimtakipmobil.exception.KaynakBulunamadiException(
                        "Yazılım terimi bulunamadı."));
    return new TerimCevap(
        t.getId(),
        t.getAd(),
        t.getKategori(),
        t.getAlan(),
        t.getSeviye(),
        t.getBasitTanim(),
        t.getBenzetme(),
        t.getTeknikAciklama(),
        t.getKodOrnegi(),
        t.getKullanimAlani(),
        t.getYanlisAnlama(),
        t.getAlistirma(),
        t.getSimulasyonAdimlari());
  }

  @Transactional(readOnly = true)
  public List<String> mulakatDilleriniGetir() {
    return mulakatlar.findAll().stream()
        .filter(q -> "Programlama Dilleri".equalsIgnoreCase(q.getAlan()))
        .map(MulakatSorusu::getTeknoloji)
        .filter(Objects::nonNull)
        .distinct()
        .sorted(String.CASE_INSENSITIVE_ORDER)
        .toList();
  }

  @Transactional(readOnly = true)
  public List<MulakatCevap> mulakatGetir(
      String alan,
      String teknoloji,
      String konu,
      String seviye,
      String soruTuru,
      boolean cevapGoster) {
    return mulakatlar.findAll().stream()
        .filter(q -> bosVeyaEslesir(alan, q.getAlan()))
        .filter(q -> bosVeyaEslesir(teknoloji, q.getTeknoloji()))
        .filter(q -> bosVeyaEslesir(konu, q.getKonu()))
        .filter(q -> bosVeyaEslesir(seviye, q.getSeviye()))
        .filter(q -> bosVeyaEslesir(soruTuru, q.getSoruTuru()))
        .map(
            q ->
                new MulakatCevap(
                    q.getId(),
                    q.getBaslik(),
                    q.getAlan(),
                    q.getTeknoloji(),
                    q.getKonu(),
                    q.getSeviye(),
                    q.getSoruTuru(),
                    q.getSoru(),
                    q.getCevapBeklentisi(),
                    cevapGoster ? q.getOrnekCevap() : null))
        .toList();
  }

  private boolean bosVeyaEslesir(String filtre, String deger) {
    return filtre == null || filtre.isBlank() || (deger != null && deger.equalsIgnoreCase(filtre));
  }

  private AlgoritmaKonuCevap algoritmaDto(AlgoritmaKonusu k) {
    return new AlgoritmaKonuCevap(
        k.getId(),
        k.getBaslik(),
        k.getKategori(),
        k.getProgramlamaDili(),
        k.getSeviye(),
        k.getAciklama(),
        k.getCalismaMantigi(),
        k.getOrnek(),
        k.getZamanKarmasikligi(),
        k.getAlanKarmasikligi());
  }
}
