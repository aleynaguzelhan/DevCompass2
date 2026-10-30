package com.aleyna.yazilimtakipmobil;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

import java.time.Instant;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.http.MediaType;
import org.springframework.security.oauth2.jose.jws.MacAlgorithm;
import org.springframework.security.oauth2.jwt.*;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.ObjectMapper;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class OgrenmeAlanlariTest {
  @Autowired MockMvc mvc;
  @Autowired ObjectMapper json;
  @Autowired JwtEncoder jwtEncoder;

  private String kayit(String eposta) throws Exception {
    String cevap =
        mvc.perform(
                post("/api/auth/register")
                    .contentType(MediaType.APPLICATION_JSON)
                    .content(
                        "{\"ad\":\"Test\",\"eposta\":\""
                            + eposta
                            + "\",\"sifre\":\"guclu-sifre-123\"}"))
            .andReturn()
            .getResponse()
            .getContentAsString();
    return json.readTree(cevap).path("veri").path("token").asText();
  }

  @Test
  void algoritmaTerimVeMulakatIcerikleriSunulur() throws Exception {
    mvc.perform(get("/api/algorithms/topics").param("dil", "Java"))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.veri[0].programlamaDili").value("Java"));
    mvc.perform(get("/api/algorithms/languages"))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.veri.length()").value(5));
    mvc.perform(get("/api/algorithms/exercises"))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.veri[0].cozumMantigi").value(org.hamcrest.Matchers.nullValue()));
    mvc.perform(get("/api/terms").param("kategori", "Performans"))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.veri[0].ad").exists());
    mvc.perform(get("/api/terms").param("kategori", "OOP"))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.veri.length()").value(8));
    mvc.perform(get("/api/interview-questions").param("teknoloji", "Java"))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.veri[0].ornekCevap").value(org.hamcrest.Matchers.nullValue()));
  }

  @Test
  void kullaniciBaskaBirininProjesiniGoremezVeDegistiremez() throws Exception {
    String sahipToken = kayit("sahip-" + System.nanoTime() + "@example.com");
    String digerToken = kayit("diger-" + System.nanoTime() + "@example.com");
    String cevap =
        mvc.perform(
                post("/api/my-projects")
                    .header("Authorization", "Bearer " + sahipToken)
                    .contentType(MediaType.APPLICATION_JSON)
                    .content(
                        "{\"ad\":\"Benim görev API'm\",\"alan\":\"Backend\",\"seviye\":\"Başlangıç\",\"durum\":\"PLANLANIYOR\"}"))
            .andExpect(status().isCreated())
            .andReturn()
            .getResponse()
            .getContentAsString();
    JsonNode proje = json.readTree(cevap).path("veri");
    String id = proje.path("id").asText();
    mvc.perform(get("/api/my-projects").header("Authorization", "Bearer " + digerToken))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.veri.length()").value(0));
    mvc.perform(
            post("/api/my-projects/" + id + "/notes")
                .header("Authorization", "Bearer " + sahipToken)
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"metin\":\"İlk API uçlarını tasarladım.\"}"))
        .andExpect(status().isCreated())
        .andExpect(jsonPath("$.veri.metin").value("İlk API uçlarını tasarladım."));
    mvc.perform(
            get("/api/my-projects/" + id + "/notes")
                .header("Authorization", "Bearer " + digerToken))
        .andExpect(status().isNotFound());
    mvc.perform(
            post("/api/my-projects/" + id + "/steps")
                .header("Authorization", "Bearer " + sahipToken)
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"baslik\":\"İlk endpoint\",\"sira\":1}"))
        .andExpect(status().isCreated());
    mvc.perform(delete("/api/my-projects/" + id).header("Authorization", "Bearer " + digerToken))
        .andExpect(status().isNotFound());
    mvc.perform(
            get("/api/my-projects/" + id + "/steps")
                .header("Authorization", "Bearer " + digerToken))
        .andExpect(status().isNotFound());
    mvc.perform(delete("/api/my-projects/" + id).header("Authorization", "Bearer " + sahipToken))
        .andExpect(status().isOk());
  }

  @Test
  void pdfIndirmeKimlikDogrulamasiGerektirir() throws Exception {
    mvc.perform(get("/api/roadmaps/1/pdf")).andExpect(status().isUnauthorized());
    String token = kayit("pdf-" + System.nanoTime() + "@example.com");
    mvc.perform(get("/api/roadmaps/1/pdf").header("Authorization", "Bearer " + token))
        .andExpect(status().isOk())
        .andExpect(content().contentType("application/pdf"));
  }

  @Test
  void gecersizVeSuresiDolmusJwt401Doner() throws Exception {
    mvc.perform(get("/api/dashboard").header("Authorization", "Bearer bozuk.token.degeri"))
        .andExpect(status().isUnauthorized())
        .andExpect(jsonPath("$.basari").value(false));
    Instant simdi = Instant.now();
    String token =
        jwtEncoder
            .encode(
                JwtEncoderParameters.from(
                    JwsHeader.with(MacAlgorithm.HS256).build(),
                    JwtClaimsSet.builder()
                        .subject(UUID.randomUUID().toString())
                        .issuedAt(simdi.minusSeconds(120))
                        .expiresAt(simdi.minusSeconds(60))
                        .build()))
            .getTokenValue();
    mvc.perform(get("/api/dashboard").header("Authorization", "Bearer " + token))
        .andExpect(status().isUnauthorized());
  }

  @Test
  void gitDersleriKullaniciIlerlemesiniKaydeder() throws Exception {
    String token = kayit("git-" + System.nanoTime() + "@example.com");
    mvc.perform(get("/api/git/lessons")).andExpect(status().isUnauthorized());
    mvc.perform(get("/api/git/lessons").header("Authorization", "Bearer " + token))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.veri.toplamDers").value(10));
    mvc.perform(
            put("/api/git/lessons/1/progress")
                .header("Authorization", "Bearer " + token)
                .param("tamamlandi", "true"))
        .andExpect(status().isOk());
    mvc.perform(get("/api/git/lessons").header("Authorization", "Bearer " + token))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.veri.tamamlananDers").value(1))
        .andExpect(jsonPath("$.veri.ilerlemeYuzdesi").value(10));
    mvc.perform(get("/api/resources").param("teknoloji", "PostgreSQL"))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.veri[0].url").value("https://www.postgresql.org/docs/"));
  }

  @Test
  void aiYapilandirilmadiysaSahteYanitYerine503Doner() throws Exception {
    String token = kayit("ai-" + System.nanoTime() + "@example.com");
    mvc.perform(
            post("/api/ai/coach")
                .header("Authorization", "Bearer " + token)
                .contentType(MediaType.APPLICATION_JSON)
                .content(
                    "{\"soru\":\"Binary search nedir?\",\"alan\":\"Backend\",\"seviye\":\"Başlangıç\"}"))
        .andExpect(status().isServiceUnavailable())
        .andExpect(jsonPath("$.basari").value(false));
    mvc.perform(
            post("/api/ai/study-plan")
                .header("Authorization", "Bearer " + token)
                .contentType(MediaType.APPLICATION_JSON)
                .content(
                    "{\"alan\":\"Backend\",\"seviye\":\"Başlangıç\",\"hedef\":\"Staj\",\"haftalikDakika\":300}"))
        .andExpect(status().isServiceUnavailable());
  }

  @Test
  void kullaniciAlaniSecipAnaSayfaOzetiniGorebilir() throws Exception {
    String token = kayit("profil-" + System.nanoTime() + "@example.com");
    mvc.perform(get("/api/users/me").header("Authorization", "Bearer " + token))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.veri.aktifAlan").value(org.hamcrest.Matchers.nullValue()));
    mvc.perform(
            put("/api/users/me/preferences")
                .header("Authorization", "Bearer " + token)
                .contentType(MediaType.APPLICATION_JSON)
                .content(
                    "{\"seviye\":\"Başlangıç\",\"hedef\":\"İş bulmak\",\"aktifAlanId\":1,\"haftalikDakika\":300,\"bildigiDiller\":[\"Python\"],\"oncekiKonular\":[\"Değişkenler\"]}"))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.veri.aktifAlan").value("Backend Geliştirme"))
        .andExpect(jsonPath("$.veri.bildigiDiller[0]").value("Python"));
    mvc.perform(get("/api/dashboard").header("Authorization", "Bearer " + token))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.veri.alan").value("Backend Geliştirme"))
        .andExpect(jsonPath("$.veri.toplamKonu").value(7))
        .andExpect(jsonPath("$.veri.ilerlemeYuzdesi").value(0))
        .andExpect(
            jsonPath("$.veri.onerilenKaynaklar.length()")
                .value(org.hamcrest.Matchers.greaterThan(0)));
    mvc.perform(get("/api/progress").header("Authorization", "Bearer " + token))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.veri.toplamOrtakKonu").value(23));
  }

  @Test
  void ortakGitKonusuAlanDegistirinceIkinciKezSayilmaz() throws Exception {
    String token = kayit("ortak-" + System.nanoTime() + "@example.com");
    JsonNode alanlar =
        json.readTree(mvc.perform(get("/api/areas")).andReturn().getResponse().getContentAsString())
            .path("veri");
    long backend = 0, frontend = 0;
    for (JsonNode a : alanlar) {
      if (a.path("ad").asText().equals("Backend Geliştirme")) backend = a.path("id").asLong();
      if (a.path("ad").asText().equals("Frontend Geliştirme")) frontend = a.path("id").asLong();
    }
    String backendYol =
        mvc.perform(get("/api/roadmaps/" + backend).header("Authorization", "Bearer " + token))
            .andReturn()
            .getResponse()
            .getContentAsString();
    JsonNode konular = json.readTree(backendYol).path("veri").path("konular");
    long gitKonu = 0;
    for (JsonNode k : konular)
      if (k.path("baslik").asText().equals("Git ve GitHub")) gitKonu = k.path("konuId").asLong();
    mvc.perform(
            put("/api/progress/topics/" + gitKonu)
                .header("Authorization", "Bearer " + token)
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"tamamlandi\":true}"))
        .andExpect(status().isOk());
    mvc.perform(
            put("/api/users/me/preferences")
                .header("Authorization", "Bearer " + token)
                .contentType(MediaType.APPLICATION_JSON)
                .content(
                    "{\"seviye\":\"Başlangıç\",\"hedef\":\"İş bulmak\",\"aktifAlanId\":"
                        + frontend
                        + ",\"haftalikDakika\":300}"))
        .andExpect(status().isOk());
    mvc.perform(get("/api/roadmaps/" + frontend).header("Authorization", "Bearer " + token))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.veri.tamamlananKonu").value(1))
        .andExpect(jsonPath("$.veri.ilerlemeYuzdesi").value(20));
  }

  @Test
  void alistirmaVeMulakatCevaplariSahibeGoreKaydedilir() throws Exception {
    String token = kayit("yanit-" + System.nanoTime() + "@example.com");
    String diger = kayit("yanit2-" + System.nanoTime() + "@example.com");
    mvc.perform(
            post("/api/algorithms/exercises/1/attempts")
                .header("Authorization", "Bearer " + token)
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"cevap\":\"Adım adım yarıya bölerim\",\"tamamlandi\":false}"))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.veri.denemeSayisi").value(1));
    mvc.perform(
            post("/api/algorithms/exercises/1/attempts")
                .header("Authorization", "Bearer " + token)
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"cevap\":\"Döngüyle buldum\",\"tamamlandi\":true}"))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.veri.denemeSayisi").value(2));
    mvc.perform(get("/api/me/exercise-results").header("Authorization", "Bearer " + diger))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.veri.length()").value(0));
    mvc.perform(
            post("/api/interview-questions/1/answers")
                .header("Authorization", "Bearer " + token)
                .contentType(MediaType.APPLICATION_JSON)
                .content(
                    "{\"cevap\":\"HashMap anahtarları hash değerleriyle bucket içinde tutar.\"}"))
        .andExpect(status().isOk());
    mvc.perform(get("/api/me/interview-answers").header("Authorization", "Bearer " + token))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.veri.length()").value(1));
  }

  @Test
  void konuDetayiVePdfFiltreleriCalisir() throws Exception {
    String token = kayit("pdf-filter-" + System.nanoTime() + "@example.com");
    String yol =
        mvc.perform(get("/api/roadmaps/1").header("Authorization", "Bearer " + token))
            .andReturn()
            .getResponse()
            .getContentAsString();
    long konu = json.readTree(yol).path("veri").path("konular").get(0).path("konuId").asLong();
    mvc.perform(get("/api/topics/" + konu).header("Authorization", "Bearer " + token))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.veri.baslik").exists());
    mvc.perform(
            get("/api/roadmaps/1/pdf")
                .param("kapsam", "konu")
                .param("konuId", Long.toString(konu))
                .header("Authorization", "Bearer " + token))
        .andExpect(status().isOk())
        .andExpect(content().contentType("application/pdf"));
    mvc.perform(
            get("/api/roadmaps/1/pdf")
                .param("kapsam", "invalid")
                .header("Authorization", "Bearer " + token))
        .andExpect(status().isBadRequest());
  }

  @Test
  void sqlSenaryolariCevaplariSaklarAmaSorguyuCalistirmaz() throws Exception {
    mvc.perform(get("/api/sql/scenarios"))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.veri.length()").value(3));
    mvc.perform(get("/api/sql/scenarios/1/exercises"))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.veri[0].ornekCozum").value(org.hamcrest.Matchers.nullValue()));
    String token = kayit("sql-" + System.nanoTime() + "@example.com");
    mvc.perform(
            post("/api/sql/exercises/1/answers")
                .header("Authorization", "Bearer " + token)
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"sorgu\":\"SELECT baslik FROM kitaplar;\"}"))
        .andExpect(status().isOk())
        .andExpect(
            jsonPath("$.mesaj")
                .value("SQL cevabı kaydedildi; sorgu çalıştırılmadı veya değerlendirilmedi."));
    mvc.perform(get("/api/sql/my-answers").header("Authorization", "Bearer " + token))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.veri.length()").value(1));
  }
}
