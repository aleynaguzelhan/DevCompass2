package com.aleyna.yazilimtakipmobil.service;

import com.aleyna.yazilimtakipmobil.dto.OgrenmeDtos.*;
import com.aleyna.yazilimtakipmobil.entity.*;
import com.aleyna.yazilimtakipmobil.enumtype.ProjeDurumu;
import com.aleyna.yazilimtakipmobil.exception.KaynakBulunamadiException;
import com.aleyna.yazilimtakipmobil.repository.*;
import java.util.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class KullaniciProjesiService {
  @Autowired private KullaniciProjesiRepository projeler;
  @Autowired private ProjeAdimiRepository adimlar;
  @Autowired private KullaniciRepository kullanicilar;
  @Autowired private ProjeOnerisiRepository oneriler;
  @Autowired private KullaniciProjeNotuRepository notlar;

  @Transactional(readOnly = true)
  public List<ProjeOnerisi> onerileriGetir(String alan, String seviye) {
    return oneriler.findAll().stream()
        .filter(p -> eslesir(alan, p.getAlan()))
        .filter(p -> eslesir(seviye, p.getSeviye()))
        .toList();
  }

  @Transactional(readOnly = true)
  public List<ProjeCevap> listele(UUID sahip) {
    return projeler.findByKullaniciId(sahip).stream().map(this::dto).toList();
  }

  @Transactional
  public ProjeCevap olustur(UUID sahip, ProjeIstek i) {
    Kullanici k =
        kullanicilar
            .findById(sahip)
            .orElseThrow(() -> new KaynakBulunamadiException("Kullanıcı bulunamadı."));
    KullaniciProjesi p =
        new KullaniciProjesi(
            k,
            i.ad(),
            i.alan(),
            i.seviye(),
            i.aciklama(),
            i.teknolojiler(),
            i.hedefler(),
            i.githubUrl(),
            durum(i.durum()));
    return dto(projeler.save(p));
  }

  @Transactional
  public ProjeCevap guncelle(UUID sahip, Long id, ProjeIstek i) {
    KullaniciProjesi p = sahipProjesi(sahip, id);
    p.guncelle(
        i.ad(),
        i.alan(),
        i.seviye(),
        i.aciklama(),
        i.teknolojiler(),
        i.hedefler(),
        i.githubUrl(),
        durum(i.durum()));
    return dto(p);
  }

  @Transactional
  public void sil(UUID sahip, Long id) {
    sahipProjesi(sahip, id);
    adimlar.deleteForProject(id);
    notlar.deleteForProject(id);
    projeler.deleteById(id);
  }

  @Transactional
  public ProjeAdimiCevap adimEkle(UUID sahip, Long projeId, ProjeAdimiIstek i) {
    KullaniciProjesi p = sahipProjesi(sahip, projeId);
    return adimDto(adimlar.save(new ProjeAdimi(p, i.baslik(), i.aciklama(), i.sira())));
  }

  @Transactional(readOnly = true)
  public List<ProjeAdimiCevap> adimlariGetir(UUID sahip, Long projeId) {
    sahipProjesi(sahip, projeId);
    return adimlar.findByProjeIdOrderBySira(projeId).stream().map(this::adimDto).toList();
  }

  @Transactional
  public ProjeAdimiCevap adimDurumu(UUID sahip, Long projeId, Long adimId, boolean tamamlandi) {
    sahipProjesi(sahip, projeId);
    ProjeAdimi a =
        adimlar
            .findByIdAndProjeId(adimId, projeId)
            .orElseThrow(() -> new KaynakBulunamadiException("Proje adımı bulunamadı."));
    a.setTamamlandi(tamamlandi);
    return adimDto(a);
  }

  @Transactional(readOnly = true)
  public List<ProjeNotuCevap> notlariGetir(UUID sahip, Long projeId) {
    sahipProjesi(sahip, projeId);
    return notlar.findForProject(projeId).stream().map(this::notDto).toList();
  }

  @Transactional
  public ProjeNotuCevap notEkle(UUID sahip, Long projeId, String metin) {
    KullaniciProjesi p = sahipProjesi(sahip, projeId);
    return notDto(notlar.save(new KullaniciProjeNotu(p, metin)));
  }

  @Transactional
  public void notSil(UUID sahip, Long projeId, Long notId) {
    sahipProjesi(sahip, projeId);
    KullaniciProjeNotu n =
        notlar
            .findById(notId)
            .filter(x -> x.getProjeId().equals(projeId))
            .orElseThrow(() -> new KaynakBulunamadiException("Proje notu bulunamadı."));
    notlar.delete(n);
  }

  private KullaniciProjesi sahipProjesi(UUID sahip, Long id) {
    return projeler
        .findByIdAndKullaniciId(id, sahip)
        .orElseThrow(() -> new KaynakBulunamadiException("Proje bulunamadı."));
  }

  private ProjeCevap dto(KullaniciProjesi p) {
    List<ProjeAdimiCevap> a =
        adimlar.findByProjeIdOrderBySira(p.getId()).stream().map(this::adimDto).toList();
    return new ProjeCevap(
        p.getId(),
        p.getAd(),
        p.getAlan(),
        p.getSeviye(),
        p.getAciklama(),
        p.getTeknolojiler(),
        p.getHedefler(),
        p.getGithubUrl(),
        p.getDurum().name(),
        p.getGuncellendi(),
        a);
  }

  private ProjeAdimiCevap adimDto(ProjeAdimi a) {
    return new ProjeAdimiCevap(
        a.getId(), a.getBaslik(), a.getAciklama(), a.getSira(), a.isTamamlandi());
  }

  private ProjeNotuCevap notDto(KullaniciProjeNotu n) {
    return new ProjeNotuCevap(n.getId(), n.getProjeId(), n.getMetin(), n.getOlusturuldu());
  }

  private ProjeDurumu durum(String s) {
    try {
      return ProjeDurumu.valueOf(s.toUpperCase(Locale.ROOT));
    } catch (Exception e) {
      throw new IllegalArgumentException(
          "Proje durumu PLANLANIYOR, DEVAM_EDIYOR veya TAMAMLANDI olmalıdır.");
    }
  }

  private boolean eslesir(String filtre, String deger) {
    return filtre == null || filtre.isBlank() || deger.equalsIgnoreCase(filtre);
  }
}
