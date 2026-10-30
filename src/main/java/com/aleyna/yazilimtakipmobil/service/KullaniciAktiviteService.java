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
public class KullaniciAktiviteService {
  @Autowired private KullaniciRepository kullanicilar;
  @Autowired private AlgoritmaAlistirmasiRepository alistirmalar;
  @Autowired private KullaniciAlistirmaSonucuRepository sonuclar;
  @Autowired private MulakatSorusuRepository sorular;
  @Autowired private MulakatCevabiRepository cevaplar;

  @Transactional
  public AlistirmaSonucuCevap denemeKaydet(UUID uid, Long alistirmaId, AlistirmaCevabiIstek i) {
    Kullanici u = kullanici(uid);
    AlgoritmaAlistirmasi a =
        alistirmalar
            .findById(alistirmaId)
            .orElseThrow(() -> new KaynakBulunamadiException("Alıştırma bulunamadı."));
    KullaniciAlistirmaSonucu s =
        sonuclar
            .findOne(uid, alistirmaId)
            .orElseGet(() -> new KullaniciAlistirmaSonucu(u, a, i.cevap(), i.tamamlandi()));
    if (s.getId() != null) s.guncelle(i.cevap(), i.tamamlandi());
    return dto(sonuclar.save(s));
  }

  @Transactional(readOnly = true)
  public List<AlistirmaSonucuCevap> denemelerim(UUID uid) {
    return sonuclar.findAllForUser(uid).stream().map(this::dto).toList();
  }

  @Transactional
  public MulakatCevabiCevap mulakatCevabiKaydet(UUID uid, Long soruId, MulakatCevabiIstek i) {
    Kullanici u = kullanici(uid);
    MulakatSorusu s =
        sorular
            .findById(soruId)
            .orElseThrow(() -> new KaynakBulunamadiException("Mülakat sorusu bulunamadı."));
    return dto(cevaplar.save(new MulakatCevabi(u, s, i.cevap())));
  }

  @Transactional(readOnly = true)
  public List<MulakatCevabiCevap> cevaplarim(UUID uid) {
    return cevaplar.findAllForUser(uid).stream().map(this::dto).toList();
  }

  private Kullanici kullanici(UUID id) {
    return kullanicilar
        .findById(id)
        .orElseThrow(() -> new KaynakBulunamadiException("Kullanıcı bulunamadı."));
  }

  private AlistirmaSonucuCevap dto(KullaniciAlistirmaSonucu s) {
    return new AlistirmaSonucuCevap(
        s.getId(),
        s.getAlistirmaId(),
        s.getBaslik(),
        s.getKullaniciCevabi(),
        s.isTamamlandi(),
        s.getDenemeSayisi(),
        s.getSonDeneme());
  }

  private MulakatCevabiCevap dto(MulakatCevabi c) {
    return new MulakatCevabiCevap(
        c.getId(), c.getSoruId(), c.getSoru(), c.getCevap(), c.getSorulduguZaman());
  }
}
