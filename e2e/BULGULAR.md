# CodeAtlas test bulguları

Test/QA: Dilara · Geliştirme: Fatma · Ortam: Flutter arayüzü + gerçek backend (8081)

| No | Başlık | Nasıl bulundu | Önem | Kaynak | Durum |
|---|---|---|---|---|---|
| B1 | Önceki/Sonraki alt barın altında kalıyor | Playwright | Yüksek | UI | Düzeltildi (c3f6d14) |
| B2 | Geri butonu ipucu İngilizce | Playwright | Düşük | UI | Açık |
| B3 | Konuyla alakasız bağlantılı kaynaklar | Manuel | Yüksek | Backend verisi | Açık |
| B4 | Konuya özel öneri altta, düz metin olarak kalıyor | Manuel | Orta | UI | Açık |
| B5 | Mülakat soruları konudan bağımsız | Manuel | Orta | Backend verisi | Açık |
| B6 | Proje adımları ve kontrol listesi her konuda aynı | Manuel | Düşük | Backend verisi | Açık |
| B7 | Dil kartları tıklanabilir görünüyor, tıklanmıyor | Manuel | Düşük | UI | Açık |
| B8 | JavaScript ve C kartlarında konu bilgisi yok | Manuel | Düşük | UI | Açık |
| B9 | Alan açıklamaları hep aynı kalıp | Manuel | Düşük | Backend verisi | Açık |

---

## B1 – Konu ekranında Önceki/Sonraki butonları alt barın altında kalıyor

- **Nasıl bulundu:** Playwright · **Önem:** Yüksek · **Kaynak:** UI
- **Adımlar:** Bir konu aç → sayfanın en altına kaydır → "Tamamlandı Olarak İşaretle".
- **Beklenen:** "Önceki" ve "Sonraki" tamamen görünür.
- **Gerçekleşen:** Alt bar büyüyor; butonların 32 pikselinden yalnızca 12'si görünüyor.
- **Durum:** Düzeltildi (c3f6d14)

## B2 – Geri butonu ipucu İngilizce

- **Nasıl bulundu:** Playwright (ekran görüntüsü) · **Önem:** Düşük · **Kaynak:** UI
- **Adımlar:** Herhangi bir detay ekranında geri okunun üzerine gel.
- **Beklenen:** "Geri".
- **Gerçekleşen:** "Back". Ekran okuyucu da "Back" diyor.
- **Durum:** Açık

## B3 – Konuyla alakasız bağlantılı kaynaklar

- **Nasıl bulundu:** Manuel · **Önem:** Yüksek · **Kaynak:** Backend verisi
- **Adımlar:** Backend Geliştirme → "Programlama Temelleri" (veya "İnternet ve HTTP
  Temelleri", "Terminal ve İşletim Sistemi Temelleri") konusunu aç.
- **Beklenen:** Konuya ve seviyeye uygun kaynaklar.
- **Gerçekleşen:** Başlangıç konusunda tek bağlantı "PyTorch Tutorials" (AI/ML, İleri).
- **Not:** Eşleştirmeyi backend yapıyor (`/api/topics/{id}/learning-cycle`).
- **Durum:** Açık

## B4 – Konuya özel kaynak önerisi altta, düz metin olarak kalıyor

- **Nasıl bulundu:** Manuel · **Önem:** Orta · **Kaynak:** UI
- **Adımlar:** Herhangi bir konuyu aç → "Önerilen Kaynaklar".
- **Beklenen:** Konuya özel öneri en üstte ve vurgulu.
- **Gerçekleşen:** Bağlantıların altında, sıradan bir madde olarak duruyor.
- **Durum:** Açık

## B5 – Mülakat soruları konudan bağımsız

- **Nasıl bulundu:** Manuel · **Önem:** Orta · **Kaynak:** Backend verisi
- **Adımlar:** Backend Geliştirme → "Programlama Temelleri" veya "Terminal ve İşletim
  Sistemi Temelleri".
- **Beklenen:** Konuyla ilgili sorular, ya da bunların alan geneli olduğunun belirtilmesi.
- **Gerçekleşen:** "Mülakat Soruları" başlığı altında Spring Framework soruları.
- **Durum:** Açık

## B6 – Örnek projede adımlar ve kontrol listesi her konuda aynı

- **Nasıl bulundu:** Manuel · **Önem:** Düşük · **Kaynak:** Backend verisi
- **Adımlar:** Birkaç farklı konuyu aç → "Örnek Proje".
- **Beklenen:** Konuya özel adımlar ya da hiç gösterilmemesi.
- **Gerçekleşen:** Yalnızca konu adı değişiyor, adımlar ve kontrol listesi aynı kalıp.
  Katalogda konuya özel proje yoksa backend bunları kendisi üretiyor (`id: null`);
  kontrol edilen 156 konu projesinin tamamı böyle.
- **Durum:** Açık

## B7 – Dil kartları tıklanabilir görünüyor ama tıklanmıyor

- **Nasıl bulundu:** Manuel · **Önem:** Düşük · **Kaynak:** UI
- **Adımlar:** Ana Sayfa → "Yazılım Dilleri ve Teknolojiler" → bir karta tıkla.
- **Beklenen:** Tıklanmayan kart, tıklanabilir kartlardan ayırt edilebilir.
- **Gerçekleşen:** Diğer tıklanabilir kartlarla aynı gölgeli görünüm; tıklayınca hiçbir
  şey olmuyor.
- **Durum:** Açık

## B8 – JavaScript ve C kartlarında konu sayısı yok

- **Nasıl bulundu:** Manuel · **Önem:** Düşük · **Kaynak:** UI
- **Adımlar:** Ana Sayfa veya Keşfet → dil ızgarası.
- **Beklenen:** Konusu olmayan dil bunu belirtir.
- **Gerçekleşen:** Kartta yalnızca dil adı var. Backend'de bu iki dil için algoritma
  konusu yok (`/api/algorithms/topics?dil=JavaScript` boş).
- **Durum:** Açık

## B9 – Alan açıklamaları hep aynı kalıp

- **Nasıl bulundu:** Manuel · **Önem:** Düşük · **Kaynak:** Backend verisi
- **Adımlar:** Keşfet → kariyer yolu kartlarını karşılaştır.
- **Beklenen:** Her alanı anlatan özgün açıklama.
- **Gerçekleşen:** "<Alan> için seviyeye göre sıralı öğrenme yolu."
- **Not:** Arayüzde düzeltilmeyecek; backend ekibine bildirilecek.
- **Durum:** Açık
