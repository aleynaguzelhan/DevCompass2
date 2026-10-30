package com.aleyna.yazilimtakipmobil.security;

import com.nimbusds.jose.jwk.source.ImmutableSecret;
import java.nio.charset.StandardCharsets;
import javax.crypto.SecretKey;
import javax.crypto.spec.SecretKeySpec;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.*;
import org.springframework.http.HttpMethod;
import org.springframework.http.MediaType;
import org.springframework.security.config.Customizer;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.oauth2.jose.jws.MacAlgorithm;
import org.springframework.security.oauth2.jwt.*;
import org.springframework.security.web.AuthenticationEntryPoint;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.access.AccessDeniedHandler;

@Configuration
public class GuvenlikYapilandirmasi {
  @Bean
  PasswordEncoder sifreleyici() {
    return new BCryptPasswordEncoder();
  }

  @Bean
  SecretKey jwtAnahtari(@Value("${app.jwt.secret}") String secret) {
    if (secret.getBytes(StandardCharsets.UTF_8).length < 32)
      throw new IllegalStateException("JWT_SECRET en az 32 byte olmalı.");
    return new SecretKeySpec(secret.getBytes(StandardCharsets.UTF_8), "HmacSHA256");
  }

  @Bean
  JwtEncoder jwtEncoder(SecretKey anahtar) {
    return new NimbusJwtEncoder(new ImmutableSecret<>(anahtar));
  }

  @Bean
  JwtDecoder jwtDecoder(SecretKey anahtar) {
    return NimbusJwtDecoder.withSecretKey(anahtar).macAlgorithm(MacAlgorithm.HS256).build();
  }

  @Bean
  SecurityFilterChain guvenlik(HttpSecurity http) throws Exception {
    AuthenticationEntryPoint kimliksiz =
        (istek, cevap, hata) -> {
          cevap.setStatus(401);
          cevap.setContentType(MediaType.APPLICATION_JSON_VALUE);
          cevap.setCharacterEncoding("UTF-8");
          cevap
              .getWriter()
              .write("{\"basari\":false,\"mesaj\":\"Kimlik doğrulaması gerekli.\",\"veri\":null}");
        };
    AccessDeniedHandler yetkisiz =
        (istek, cevap, hata) -> {
          cevap.setStatus(403);
          cevap.setContentType(MediaType.APPLICATION_JSON_VALUE);
          cevap.setCharacterEncoding("UTF-8");
          cevap
              .getWriter()
              .write("{\"basari\":false,\"mesaj\":\"Bu işlem için yetkiniz yok.\",\"veri\":null}");
        };
    return http.csrf(csrf -> csrf.disable())
        .sessionManagement(s -> s.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
        .exceptionHandling(e -> e.authenticationEntryPoint(kimliksiz).accessDeniedHandler(yetkisiz))
        .authorizeHttpRequests(
            a ->
                a.requestMatchers("/api/auth/**", "/error")
                    .permitAll()
                    .requestMatchers(
                        HttpMethod.GET,
                        "/api/areas",
                        "/api/algorithms/**",
                        "/api/terms/**",
                        "/api/interview-questions",
                        "/api/projects",
                        "/api/resources",
                        "/api/sql/**")
                    .permitAll()
                    .anyRequest()
                    .authenticated())
        .oauth2ResourceServer(
            o -> o.authenticationEntryPoint(kimliksiz).jwt(Customizer.withDefaults()))
        .build();
  }
}
