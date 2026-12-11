package com.aleyna.yazilimtakipmobil.service;

import com.aleyna.yazilimtakipmobil.dto.OgrenmeDtos.*;
import com.aleyna.yazilimtakipmobil.entity.*;
import com.aleyna.yazilimtakipmobil.exception.KaynakBulunamadiException;
import com.aleyna.yazilimtakipmobil.repository.*;
import java.util.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class GitVeKaynakService {
  @Autowired private GitDersiRepository dersler;
  @Autowired private KullaniciGitIlerlemesiRepository ilerlemeler;
  @Autowired private KullaniciRepository kullanicilar;
  @Autowired private OgrenmeKaynagiRepository kaynaklar;

  @Transactional(readOnly = true)
  public GitIlerlemeCevap dersleriGetir(UUID kullaniciId) {
    Map<Long, Boolean> durum = new HashMap<>();
    ilerlemeler.findForUser(kullaniciId).forEach(i -> durum.put(i.getDersId(), i.isTamamlandi()));
    List<GitDersiCevap> cevap =
        dersler.findAllByOrderBySira().stream()
            .map(
                d ->
                    new GitDersiCevap(
                        d.getId(),
                        d.getBaslik(),
                        d.getSeviye(),
                        d.getSira(),
                        d.getAciklama(),
                        d.getKomutOrnekleri(),
                        d.getGorev(),
                        d.getBasariOlcutu(),
                        durum.getOrDefault(d.getId(), false)))
            .toList();
    int tamam = (int) cevap.stream().filter(GitDersiCevap::tamamlandi).count();
    return new GitIlerlemeCevap(
        tamam, cevap.size(), cevap.isEmpty() ? 0 : Math.round(100f * tamam / cevap.size()), cevap);
  }

  @Transactional
  public void ilerlemeyiGuncelle(UUID kullaniciId, Long dersId, boolean tamamlandi) {
    Kullanici u =
        kullanicilar
            .findById(kullaniciId)
            .orElseThrow(() -> new KaynakBulunamadiException("Kullanıcı bulunamadı."));
    GitDersi d =
        dersler
            .findById(dersId)
            .orElseThrow(() -> new KaynakBulunamadiException("Git dersi bulunamadı."));
    KullaniciGitIlerlemesi i =
        ilerlemeler
            .findOne(kullaniciId, dersId)
            .orElseGet(() -> new KullaniciGitIlerlemesi(u, d, tamamlandi));
    i.guncelle(tamamlandi);
    ilerlemeler.save(i);
  }

  @Transactional(readOnly = true)
  public List<KaynakCevap> kaynakGetir(String alan, String teknoloji, String seviye) {
    return kaynaklar.findAll().stream()
        .filter(k -> eslesir(alan, k.getAlan()))
        .filter(k -> eslesir(teknoloji, k.getTeknoloji()))
        .filter(k -> eslesir(seviye, k.getSeviye()))
        .map(
            k ->
                new KaynakCevap(
                    k.getId(),
                    k.getBaslik(),
                    k.getUrl(),
                    k.getAlan(),
                    k.getTeknoloji(),
                    k.getKonu(),
                    k.getSeviye(),
                    k.getAciklama()))
        .toList();
  }

  private boolean eslesir(String f, String v) {
    return f == null || f.isBlank() || (v != null && v.equalsIgnoreCase(f));
  }
}
