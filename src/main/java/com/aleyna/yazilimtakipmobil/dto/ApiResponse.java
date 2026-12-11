package com.aleyna.yazilimtakipmobil.dto;

public record ApiResponse<T>(boolean basari, String mesaj, T veri) {
  public static <T> ApiResponse<T> basarili(String mesaj, T veri) {
    return new ApiResponse<>(true, mesaj, veri);
  }

  public static <T> ApiResponse<T> hata(String mesaj, T veri) {
    return new ApiResponse<>(false, mesaj, veri);
  }
}
