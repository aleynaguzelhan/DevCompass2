package com.aleyna.yazilimtakipmobil.service;

import com.aleyna.yazilimtakipmobil.dto.AiDtos.*;
import com.aleyna.yazilimtakipmobil.exception.AiSaglayiciHazirDegilException;
import java.net.http.HttpClient;
import java.time.Duration;
import java.util.*;
import org.springframework.http.MediaType;
import org.springframework.http.client.JdkClientHttpRequestFactory;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestClient;

@Service
public class AiKocService {
  @org.springframework.beans.factory.annotation.Value(
      "${app.ai.base-url:https://api.openai.com/v1}")
  private String apiAdresi;

  @org.springframework.beans.factory.annotation.Value("${app.ai.api-key:}")
  private String apiAnahtari;

  @org.springframework.beans.factory.annotation.Value("${app.ai.model:}")
  private String model;

  public KocCevap yanitla(KocIstek i) {
    String sistem =
        "Türkçe yazılım öğrenme koçusun. Kullanıcıya doğrudan hazır kod vermek yerine önce mantığı ve küçük ipuçlarını anlat. Alan ve seviyeye uy. Gizli anahtar isteme; emin olmadığın bilgiyi belirt.";
    String metin = "Alan: " + i.alan() + "\nSeviye: " + i.seviye() + "\nSoru: " + i.soru();
    return gonder(sistem, metin);
  }

  public KocCevap calismaPlani(CalismaPlaniIstek i) {
    String sistem =
        "Türkçe yazılım eğitmenisin. Gerçekçi haftalık bir çalışma planı hazırla; öğrenme, pratik ve küçük proje görevlerini dengeli ver. Gerçek dışı kaynak veya kesin süre iddiası uydurma. Ön koşulları ve haftalık kontrol noktalarını belirt.";
    String metin =
        "Alan: "
            + i.alan()
            + "\nSeviye: "
            + i.seviye()
            + "\nEğitim aşaması: "
            + (i.egitimAsamasi() == null ? "Belirtilmedi" : i.egitimAsamasi())
            + "\nHedef: "
            + i.hedef()
            + "\nHaftalık dakika: "
            + i.haftalikDakika()
            + "\nÖnceden bildiği konular: "
            + String.join(", ", i.oncekiKonular() == null ? List.of() : i.oncekiKonular());
    return gonder(sistem, metin);
  }

  public KocCevap promptGelistir(PromptGelistirmeIstek i) {
    String sistem =
        "Türkçe yazılım öğrenme koçusun. Kullanıcının promptunu hedef, bağlam, kısıt ve beklenen çıktı açısından değerlendir. İyileştirilmiş bir örnek ver; prompt içinde gizli anahtar veya özel veri varsa paylaşmaması gerektiğini hatırlat.";
    return gonder(
        sistem,
        "Alan: "
            + i.alan()
            + "\nSeviye: "
            + i.seviye()
            + "\nDeğerlendirilecek prompt:\n"
            + i.prompt());
  }

  @SuppressWarnings("unchecked")
  private KocCevap gonder(String sistem, String kullanici) {
    if (apiAnahtari.isBlank() || model.isBlank())
      throw new AiSaglayiciHazirDegilException(
          "AI koçu henüz yapılandırılmadı. AI_API_KEY ve AI_MODEL ayarlarını yapın.");
    Map<String, Object> body =
        Map.of(
            "model",
            model,
            "messages",
            List.of(
                Map.of("role", "system", "content", sistem),
                Map.of("role", "user", "content", kullanici)),
            "temperature",
            0.4,
            "max_tokens",
            1200);
    try {
      HttpClient http = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(5)).build();
      JdkClientHttpRequestFactory factory = new JdkClientHttpRequestFactory(http);
      factory.setReadTimeout(Duration.ofSeconds(30));
      RestClient istemci =
          RestClient.builder()
              .baseUrl(apiAdresi)
              .requestFactory(factory)
              .defaultHeader("Authorization", "Bearer " + apiAnahtari)
              .build();
      Map<?, ?> cevap =
          istemci
              .post()
              .uri("/chat/completions")
              .contentType(MediaType.APPLICATION_JSON)
              .body(body)
              .retrieve()
              .body(Map.class);
      if (cevap == null) throw new IllegalStateException();
      Object choices = cevap.get("choices");
      if (!(choices instanceof List<?> liste) || liste.isEmpty()) throw new IllegalStateException();
      Object message = ((Map<?, ?>) liste.get(0)).get("message");
      Object content = ((Map<?, ?>) message).get("content");
      if (!(content instanceof String yanit) || yanit.isBlank()) throw new IllegalStateException();
      return new KocCevap(yanit, model);
    } catch (Exception e) {
      throw new AiSaglayiciHazirDegilException(
          "AI sağlayıcısından yanıt alınamadı. Lütfen daha sonra tekrar deneyin.");
    }
  }
}
