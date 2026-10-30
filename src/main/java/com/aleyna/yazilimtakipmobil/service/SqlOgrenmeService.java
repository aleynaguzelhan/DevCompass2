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
public class SqlOgrenmeService {
  @Autowired private SqlSenaryosuRepository senaryolar;
  @Autowired private SqlAlistirmasiRepository alistirmalar;
  @Autowired private KullaniciRepository kullanicilar;
  @Autowired private KullaniciSqlCevabiRepository cevaplar;

  @Transactional(readOnly = true)
  public List<SqlSenaryosuCevap> senaryolar() {
    return senaryolar.findAllByOrderByBaslik().stream()
        .map(
            s ->
                new SqlSenaryosuCevap(
                    s.getId(), s.getBaslik(), s.getSeviye(), s.getAciklama(), s.getTabloSemasi()))
        .toList();
  }

  @Transactional(readOnly = true)
  public List<SqlAlistirmasiCevap> alistirmalar(Long senaryoId, boolean cozumGoster) {
    if (!senaryolar.existsById(senaryoId))
      throw new KaynakBulunamadiException("SQL senaryosu bulunamadı.");
    return alistirmalar.findBySenaryoId(senaryoId).stream()
        .map(
            a ->
                new SqlAlistirmasiCevap(
                    a.getId(),
                    a.getSenaryo().getId(),
                    a.getBaslik(),
                    a.getGorev(),
                    a.getBeklenenKolonlar(),
                    a.getIpucu(),
                    cozumGoster ? a.getOrnekCozum() : null,
                    a.getTestNotlari()))
        .toList();
  }

  @Transactional
  public SqlKullaniciCevabi cevapKaydet(UUID uid, Long alistirmaId, String sorgu) {
    Kullanici u =
        kullanicilar
            .findById(uid)
            .orElseThrow(() -> new KaynakBulunamadiException("Kullanıcı bulunamadı."));
    SqlAlistirmasi a =
        alistirmalar
            .findById(alistirmaId)
            .orElseThrow(() -> new KaynakBulunamadiException("SQL alıştırması bulunamadı."));
    return dto(cevaplar.save(new KullaniciSqlCevabi(u, a, sorgu)));
  }

  @Transactional(readOnly = true)
  public List<SqlKullaniciCevabi> cevaplarim(UUID uid) {
    return cevaplar.findAllForUser(uid).stream().map(this::dto).toList();
  }

  private SqlKullaniciCevabi dto(KullaniciSqlCevabi c) {
    return new SqlKullaniciCevabi(
        c.getId(), c.getAlistirmaId(), c.getBaslik(), c.getSorgu(), c.getGonderimZamani());
  }
}
