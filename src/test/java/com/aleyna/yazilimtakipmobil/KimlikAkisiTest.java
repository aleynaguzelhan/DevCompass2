package com.aleyna.yazilimtakipmobil;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class KimlikAkisiTest {
  @Autowired MockMvc mvc;

  @Test
  void kayitSifreHashlerVeTokenDondurur() throws Exception {
    mvc.perform(
            post("/api/auth/register")
                .contentType(MediaType.APPLICATION_JSON)
                .content(
                    "{\"ad\":\"Deneme\",\"eposta\":\"hash@example.com\",\"sifre\":\"guclu-sifre-123\"}"))
        .andExpect(status().isCreated())
        .andExpect(jsonPath("$.basari").value(true))
        .andExpect(jsonPath("$.veri.token").isNotEmpty())
        .andExpect(jsonPath("$.veri.kullanici.eposta").value("hash@example.com"))
        .andExpect(jsonPath("$.veri.kullanici.sifreHash").doesNotExist());
  }

  @Test
  void yinelenenEposta409Doner() throws Exception {
    String body =
        "{\"ad\":\"Deneme\",\"eposta\":\"tekrar@example.com\",\"sifre\":\"guclu-sifre-123\"}";
    mvc.perform(post("/api/auth/register").contentType(MediaType.APPLICATION_JSON).content(body))
        .andExpect(status().isCreated());
    mvc.perform(post("/api/auth/register").contentType(MediaType.APPLICATION_JSON).content(body))
        .andExpect(status().isConflict());
  }

  @Test
  void hataliSifreIleGirisReddedilir() throws Exception {
    mvc.perform(
        post("/api/auth/register")
            .contentType(MediaType.APPLICATION_JSON)
            .content(
                "{\"ad\":\"Deneme\",\"eposta\":\"login@example.com\",\"sifre\":\"guclu-sifre-123\"}"));
    mvc.perform(
            post("/api/auth/login")
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"eposta\":\"login@example.com\",\"sifre\":\"yanlis-sifre\"}"))
        .andExpect(status().isUnauthorized());
  }
}
