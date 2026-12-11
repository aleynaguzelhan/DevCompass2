package com.aleyna.yazilimtakipmobil.service;

import com.aleyna.yazilimtakipmobil.dto.AuthDtos.*;
import com.aleyna.yazilimtakipmobil.entity.Kullanici;
import com.aleyna.yazilimtakipmobil.exception.CakismaException;
import com.aleyna.yazilimtakipmobil.repository.KullaniciRepository;
import java.time.Instant;
import java.util.Locale;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.oauth2.jose.jws.MacAlgorithm;
import org.springframework.security.oauth2.jwt.*;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class KimlikService {
  @Autowired private KullaniciRepository kullanicilar;
  @Autowired private PasswordEncoder sifreleyici;
  @Autowired private JwtEncoder jwtEncoder;

  @Value("${app.jwt.expiration-ms}")
  private long tokenOmru;

  @Transactional
  public TokenCevap kayitOl(KayitIstek istek) {
    String eposta = istek.eposta().trim().toLowerCase(Locale.ROOT);
    if (kullanicilar.existsByEposta(eposta))
      throw new CakismaException("Bu e-posta adresi zaten kayıtlı.");
    return tokenUret(
        kullanicilar.save(
            new Kullanici(istek.ad().trim(), eposta, sifreleyici.encode(istek.sifre()))));
  }

  @Transactional(readOnly = true)
  public TokenCevap girisYap(GirisIstek istek) {
    Kullanici k =
        kullanicilar
            .findByEposta(istek.eposta().trim().toLowerCase(Locale.ROOT))
            .orElseThrow(
                () ->
                    new org.springframework.security.authentication.BadCredentialsException(
                        "E-posta veya şifre hatalı."));
    if (!sifreleyici.matches(istek.sifre(), k.getSifreHash()))
      throw new org.springframework.security.authentication.BadCredentialsException(
          "E-posta veya şifre hatalı.");
    return tokenUret(k);
  }

  private TokenCevap tokenUret(Kullanici k) {
    Instant simdi = Instant.now();
    JwtClaimsSet claims =
        JwtClaimsSet.builder()
            .issuer("yazilim-ogrenme-api")
            .issuedAt(simdi)
            .expiresAt(simdi.plusMillis(tokenOmru))
            .subject(k.getId().toString())
            .claim("eposta", k.getEposta())
            .build();
    String token =
        jwtEncoder
            .encode(JwtEncoderParameters.from(JwsHeader.with(MacAlgorithm.HS256).build(), claims))
            .getTokenValue();
    return new TokenCevap(
        token,
        "Bearer",
        new KullaniciCevap(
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
            k.getOncekiKonular().stream().toList()));
  }
}
