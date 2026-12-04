# CodeAtlas Tasarım Kuralları

Bu belge, ekran tasarımı fotoğraflarından çıkarılmıştır. Sonraki adımlarda görsel yerine
bu belge referans alınır. Değerlerin kod karşılığı tek dosyadadır:
`lib/core/theme/app_theme.dart`.

**Kaynak:** ekranın fotoğrafı çekilmiş iki ekran: **Ana Sayfa** ve **Keşfet**.
Kurslarım, AI Koçu ve Daha Fazla ekranlarının görseli yoktur.
Fotoğraflarda renk kayması ve hare olduğu için **renk ve ölçüler yaklaşık değerdir**.

## 1. Genel ilkeler

- Sade ve ferah; açık ve koyu tema (bkz. "Koyu tema"). Kartlar zeminden gölgeden çok renk farkı ve ince kenarlıkla ayrılır.
- İçerik ortalanır, en fazla **720** mantıksal piksel genişliktedir. Alt menü tam genişliktedir.
- Yatay sayfa boşluğu 16. Bölümler arası 24, kartlar arası 16.
- Yazı tipi **Roboto** (görsellerdekiyle aynı), `assets/fonts` içinde pakete dahil.

## 2. Renkler

| Ad | Değer | Kullanım |
|---|---|---|
| `background` | `#FAF9F6` | Sayfa zemini (kırık beyaz / krem) |
| `surface` | `#FFFFFF` | Kart, arama kutusu, alt menü |
| `border` | `#ECEAE4` | Kart ve hap kenarlığı, ayraç |
| `primary` | `#0D4DB8` | Öne çıkan kart, ana buton, aktif sekme, bağlantı |
| `onPrimary` | `#FFFFFF` | Mavi zemin üstü metin |
| `teal` | `#14B8C8` | İlerleme çubuğu |
| `textPrimary` | `#1F2330` | Başlık ve gövde |
| `textSecondary` | `#6B6F7B` | Açıklama, alt bilgi |
| `iconInactive` | `#55585F` | Pasif sekme ikonu |

### Vurgu tonları (rozet ve ikon kutusu: açık zemin + koyu ön plan)

| Ton | Ön plan | Zemin | Görseldeki örnek |
|---|---|---|---|
| blue | `#0D4DB8` | `#E8EEFB` | XP hapı, "Yol Haritası" etiketi |
| teal | `#00838F` | `#E0F4F5` | Mobil/Flutter ikonu |
| purple | `#5E35B1` | `#EFEAFA` | Yapay zekâ ikonu |
| orange | `#D9531E` | `#FDEDE6` | Seri (alev) hapı |
| green | `#2E7D32` | `#E7F3E8` | Günlük hedef |

### Koyu tema

Ekran görseli yoktur; açık temanın yapısı korunur, renkler koyu zemine göre seçilmiştir.
Renkler widget içinde `context.colors` ve `AppTone.x.foreground(context)` ile okunur;
sabit renk yazılmaz.

| Ad | Açık | Koyu |
|---|---|---|
| `background` | `#FAF9F6` | `#121317` |
| `surface` | `#FFFFFF` | `#1C1E24` |
| `border` | `#ECEAE4` | `#31343D` |
| `primary` / `onPrimary` | `#0D4DB8` / `#FFFFFF` | `#8FB4FF` / `#08224F` |
| `hero` / `onHero` (mavi kart) | `#0D4DB8` / `#FFFFFF` | `#17489F` / `#FFFFFF` |
| `teal` | `#14B8C8` | `#3FD0DE` |
| `textPrimary` / `textSecondary` | `#1F2330` / `#6B6F7B` | `#ECEDF1` / `#A9ADB8` |
| `iconInactive` | `#55585F` | `#9CA0AB` |
| `progressTrack` | `#E9E7E1` | `#353842` |
| `error` | `#C62828` | `#FF8A80` |

| Ton | Koyu ön plan | Koyu zemin |
|---|---|---|
| blue | `#9CBCFF` | `#1F2C4A` |
| teal | `#5FD4DF` | `#12343A` |
| purple | `#C3ADFF` | `#2C2547` |
| orange | `#FF9B6B` | `#3D2418` |
| green | `#81D489` | `#18321D` |
| error | `#FF8A80` | `#3E1F20` |

## 3. Köşe, gölge, boşluk

| Öğe | Köşe yarıçapı |
|---|---|
| Kart | 16 |
| Öne çıkan mavi kart | 20 |
| Arama kutusu, metin alanı | 14 |
| Buton, filtre çipi, öneri çipi | 10 |
| İkon kutusu | 12 |
| Küçük etiket | 6 |
| Hap rozet | tam yuvarlak |

- Gölge: siyah %4, bulanıklık 12, dikey kayma 2. Daha koyu gölge kullanılmaz.
- Boşluk ölçeği: 4, 8, 12, 16, 24, 32.
- Kart iç boşluğu 16; mavi kartta 20.

## 4. Yazı boyutları

| Rol | Boyut / ağırlık | Örnek |
|---|---|---|
| Sayfa başlığı | 22 / 500 | "Merhaba, …" |
| Bölüm başlığı | 18 / 500 | "Kariyer Yolları" |
| Mavi kart başlığı | 20 / 500 | Yol haritası adı |
| Kart başlığı | 16 / 500 | Kariyer yolu, içerik satırı |
| Gövde | 14 / 400 | Alt başlık, alan metni |
| Açıklama | 13 / 400 | Kart açıklaması, "Tümünü Gör" |
| Etiket | 12 / 500 | Rozet, alt bilgi |

## 5. Bileşenler

| Bileşen | Kural | Widget |
|---|---|---|
| Kart | Beyaz, yarıçap 16, ince kenarlık, hafif gölge; tıklanabilir olabilir. Tıklanmayan bilgi kutuları (ör. konusu olmayan dil kartı) gölgesizdir | `AppCard` |
| İlerleme çubuğu | Yükseklik 6, uçlar yuvarlak, dolgu teal; mavi zeminde iz beyaz %20 | `ProgressBar` |
| Hap rozet | Açık zemin, koyu metin, isteğe bağlı 14 px ikon | `PillBadge` |
| İkon kutusu | 44×44, yarıçap 12, tonlu zemin, 22 px ikon | `IconTile` |
| Bölüm başlığı | Solda başlık, sağda mavi "Tümünü Gör" | `SectionHeader` |

### Ana Sayfa yerleşimi (yukarıdan aşağı)

1. Selamlama ve alt başlık; sağda hap rozetler.
2. Arama kutusu (yükseklik ~52, solda mavi büyüteç, sağda filtre ikonu).
3. Mavi "devam eden öğrenme" kartı: üstte yarı saydam beyaz hap, sağ üstte yüzde,
   başlık, "son kaldığın ders", ilerleme çubuğu, altta "x / y Modül Tamamlandı" ve
   sağda beyaz zeminli, mavi yazılı, ok ikonlu buton.
4. İkon kutulu ince hedef kartı (yeşil ton, ilerleme çubuklu).
5. Yatay kaydırılan kariyer yolu kartları (~240 genişlik): ikon kutusu, sağ üstte seviye
   metni, başlık, iki satır açıklama, altta renkli "N Modül" ve ok.
6. Yatay kaydırılan kaynak kartları (~215 genişlik).
7. "Yazılım Dilleri ve Teknolojiler": 2 sütunlu, ikon kutulu ızgara
   (`GET /api/algorithms/languages`). Bu bölümün görseli yoktur.
   Algoritma konusu olan dil kartı Algoritmalar'ı o dil seçili açar; konusu olmayan
   dilde "Yakında" yazar ve kart tıklanmaz.

Her bölümün yükleniyor (`Skeleton`), hata ("Tekrar Dene") ve boş durumu `AsyncSection`
ile verilir.

### Keşfet yerleşimi

1. Arama kutusu: kariyer yolları ve terimler istemcide süzülür.
2. "Kariyer Yolları": Ana Sayfa'daki `AreaCard`, dikey ızgara (genişlik ≥560 ise 2 sütun).
3. "Yazılım Dilleri": Ana Sayfa'daki `LanguageGrid`. Arama sırasında bunun yerine
   "Terimler" listesi gösterilir.

Görseldeki filtre ve öneri çipleri, karşılığı olan veri olmadığından yapılmadı.

### Alan detayı ve alan seçimi

Sekmelerin üzerine açılır: ikon, ad, açıklama, seviye ve konu sayısı rozetleri, ilk 5
konu ve "ve X konu daha"; altta tam genişlik "Bu Yolu Seç" / "Seçili Yol ✓" butonu.
Seçim, alttan açılan sayfada seviye, hedef ve haftalık süre sorularak kaydedilir.
Yol haritası yoksa Ana Sayfa'da dolu mavi "Bir yol haritası seç" kartı gösterilir.

### Yol Haritalarım yerleşimi

Kaynak: "Kurslarım" ekranının **yazılı tarifi**; görselin kendisi paylaşılmadığı için
ölçüler diğer ekranlardaki değerlerden alındı. Görseldeki "kurs" kavramının karşılığı
yol haritasıdır.

1. Başlık "Yol Haritalarım" (22 / 500).
2. Üç eşit sekme: Tümü / Devam Eden / Tamamlanan, parantez içinde sayı. Aktif sekme
   mavi ve alt çizgili; dar ekranda yazı küçülür.
3. Dikey kart listesi (`RoadmapCard`, aralık 12):

| Kart öğesi | Kural |
|---|---|
| Sol | `IconTile` (alan ikonu ve tonu) |
| Üst satır | Seviye rozeti; tamamlandıysa yanında yeşil, onay ikonlu "Tamamlandı" |
| Başlık | Yol haritası adı (16 / 500) |
| İlerleme | "%X Tamamlandı" (12 / 500), altında `ProgressBar` |
| Alt satır | "X / Y konu" (13 / 400) |

Eğitmen, puan ve saat bilgisi yoktur. Yol haritası yoksa "Henüz bir yol haritası
seçmedin" ve "Keşfet'e Git" butonu gösterilir.

### Yol haritası detayı

- Özet kartı: ad, "%X Tamamlandı", ilerleme çubuğu, "X / Y konu", "PDF indir".
- Zaman çizelgesi: solda durum işareti ve dikey çizgi. Tamamlanan yeşil `check_circle`;
  sıradaki (ilk tamamlanmamış) mavi `radio_button_checked` ve açık mavi kart; diğerleri
  gri `circle_outlined`. Seviye değiştikçe grup başlığı.

### Konu detayı

- Başlık: yol haritası adı, konu adı, seviye rozeti ve durum rozeti. Durum yalnızca
  Tamamlandı (yeşil) / Sıradaki (mavi) / Başlanmadı (mor).
- Her bölüm: bölüm başlığı ve altında tek `AppCard`. Sırasıyla "Bu konuda ne
  öğreneceksin", "Önerilen Kaynaklar", "Pratik Görevler", "Örnek Proje" ve en altta
  "Bu alandan mülakat soruları". Verisi olmayan bölüm gösterilmez; uzun içerikler açılır satırdır.
- "Örnek Proje": backend'in ürettiği kalıp öneride (`id` boş) yalnızca başlık ve açıklama
  gösterilir; geliştirme adımları ve kontrol listesi yalnızca katalog projelerinde çıkar.
- "Önerilen Kaynaklar" kartında en üstte konunun kendi metin önerisi, açık mavi zeminli
  "Önerilen" kutusunda; altında bağlantılı kaynaklar.
- Bağlantılı kaynak filtresi (backend ilgisiz kaynak döndürebiliyor):
  1. Seviye farkı iki basamaksa (Başlangıç konusunda İleri kaynak ve tersi) gizlenir.
  2. Kalanlardan şunlar gösterilir: teknolojisi konu adında ayrı sözcük olarak geçenler;
     alanı yol haritasıyla uyuşanlar (Backend → Java dili yolu, Frontend → React,
     AI/ML → Yapay Zekâ ve Python yolları dahil); "Genel" kaynaklardan Git ve GitHub.
- En altta eşit genişlikte "Önceki" / "Sonraki"; altlarında 120 piksel boşluk (alt çubuk
  büyüyünce ve bildirim açılınca butonlar kesilmesin).
- Ekrana sabit alt çubuk: "Tamamlandı Olarak İşaretle"; tamamlanmışsa yeşil
  "Tamamlandı ✓", "Geri Al" ve "Sıradaki: …".
- Yol haritasındaki son konu bitince "Tebrikler!" penceresi.

### Daha Fazla menüsü

En üstte kullanıcı kartı (ad, e-posta; Profil'i açar), altında İstatistikler. Boşluktan
sonra Algoritmalar, Sözlük, Kaynaklar, Projeler, Mülakat, Git ve GitHub; bir boşluk daha
sonra Ayarlar ve Çıkış Yap (onaylı). Profil dışındaki sayfalar sekmelerin üzerine açılır;
geri butonu gelinen ekrana döner.

### Profil

Ad ve e-posta kartı; "Öğrenme tercihlerin" (yol haritası, seviye, hedef, haftalık süre;
doluysa eğitim aşaması, diller, önceki konular), "Tercihleri Düzenle" ve "Yol haritasını
değiştir" (Keşfet). Seçili yol haritası yoksa düzenleme kapalıdır (backend zorunlu tutar).
"Özet": tamamlanan konu, projelerim, cevaplanan mülakat sorusu, tamamlanan Git dersi,
çözülen alıştırma. Alınamayan sayı "—" olur. Sağ üstte Ayarlar.

### Ayarlar

Tema (Açık / Koyu / Sistem; cihazda saklanır, varsayılan Sistem), karşılama ekranlarını
tekrar göster, Hakkında (ad, sürüm, ekip), onaylı Çıkış Yap. Parola değiştirme ve hesap
silme backend'de olmadığı için yoktur.

### İlerleme ve İstatistikler

"Daha Fazla", Profil ve Yol Haritalarım başlığındaki bağlantıdan açılır.

1. Genel ilerleme: seçili yol haritasının yüzdesi halka içinde.
2. Seviyelere göre: Başlangıç / Orta / İleri çubukları (olan seviyeler).
3. Eksik kaldığın konular: sıradaki 5 tamamlanmamış konu; dokununca konu detayı.
4. Alanlara göre: tamamlanan konusu olan alanlar, yatay çubuk.
5. Diğer modüller: Git dersleri, mülakat cevapları, alıştırmalar, projeler (tamamlanan /
   toplam) ve çubuk.

Çubukların hepsi tek renktir (teal) ve sayı yazıyla da verilir; renk tek bilgi taşıyıcısı
değildir. Grafik kütüphanesi kullanılmadı. Zaman serisi verisi olmadığından günlük /
haftalık grafik yoktur.

### Algoritmalar

- Dil çipleri (backend'in dil listesi), altında "<Dil> konuları" ve "Tüm diller için
  ortak konular" (`programlamaDili: Ortak`). Kartta ikon, başlık, seviye rozeti, kategori.
- Konu detayı bölümleri: Açıklama, Adım adım çözüm, Görsel Simülasyon, Karmaşıklık,
  Örnek kod (kod kutusu + kopyala; ortak konularda düz "Örnek") ve alıştırmalar.
- Alıştırma: ipucu ve çözüm istenince açılır; cevap kaydedilir, kod çalıştırılmaz.
- Simülasyon yalnızca Binary Search, doğrusal arama ve Selection Sort konularında:
  8 çubuk; turuncu karşılaştırılan, mor yer değiştiren, yeşil bulunan/yerine oturan,
  gri elenen. Oynat/Durdur, adım ileri/geri, üç hız, yeni dizi, altta adım açıklaması.

### Yazılım Sözlüğü

Arama (Türkçe harf duyarsız), kategori ve seviye çipleri, Türk alfabesine göre A-Z
gruplar. Detayda tanım, kategori, seviye, alan, örnek ve backend'in diğer açıklama
alanları. "İlgili terimler" verisi olmadığından yoktur.

### Eğitim Kaynakları

Alan ve seviye çipleri (kaynaklarda "tür" alanı yok). Seçili yol haritasının alanıyla
uyuşanlar "Alanına uygun" başlığıyla üstte. Kart: ikon, ad, seviye, teknoloji; dokununca
tarayıcıda açılır (yalnızca http/https).

### Proje Önerileri ve Projelerim

- Öneriler: üstte "Projelerim" kartı, alan ve zorluk çipleri; kartta ad, amaç (en çok
  3 satır), zorluk ve alan rozeti, eklenmişse yeşil "Projelerimde". Detayda "Projelerime
  Ekle" ve Amaç, Sınıf tasarımı, Geliştirme adımları, Test senaryoları. Backend'de
  "kazanılacak beceriler" ve "ön bilgiler" alanı yoktur. Eklenmiş olup olmadığı ada göre
  anlaşılır (öneri ile proje arasında bağ yok).
- Projelerim: üstte "Yeni Proje" butonu; Tümü / Planlanan / Devam Eden / Tamamlanan
  sekmeleri. Kartta durum rozeti, ad, adım varsa çubuk ve "X / Y adım".
- Yeni proje ve düzenleme formu: ad, alan, seviye (zorunlu); açıklama, teknolojiler,
  hedefler, GitHub adresi (`https://github.com/` ile başlar). Yeni proje "Planlanıyor" olur.
- Proje adı bir öneriyle aynıysa ve öneride projede olmayan adım varsa "Önerinin
  adımlarını ekle" çıkar; aynı adlı adım ikinci kez eklenmez.
- Proje detayı: "Bilgileri düzenle", durum çipleri, adımlar (ekle, işaretle; silme/düzenleme ucu yok), notlar
  (ekle, sil; düzenleme ucu yok), en altta onaylı "Projeyi sil".

### Mülakat Soruları

Alan ve seviye çipleri (backend'deki değerler). Soru kartına dokununca cevap kutusu
açılır; kaydedilen sorularda "Cevaplandı". "Örnek cevabı göster" yalnızca örnek cevabı
olan soruda çıkar. Konu ekranından gelinirse yol haritasının alanı seçili açılır.

### Git ve GitHub

İlerleme kartı ve sıralı ders listesi (tamamlanan yeşil onay). Detayda Ders, Örnek
komutlar (kod kutusu + kopyala), Görev, Başarı ölçütü, "Dersi tamamladım" / geri al ve
sıradaki derse geçiş.

Konu detayındaki "Örnek Proje" ve "Bu alandan mülakat soruları" başlıklarının yanında
"Tümünü Gör" bağlantısı vardır.

### AI Koçu

- Başlık, "Geçmiş sohbetler" ve "Yeni sohbet" düğmeleri; altta yazı alanı, "Gönder" ve
  "Yanıtlar hatalı olabilir…" notu. Enter gönderir, Shift+Enter yeni satır.
- Boş sohbet: karşılama ve altı öneri çipi. "Haftalık çalışma planı yap" çalışma planı
  ucunu kullanır.
- Kullanıcı balonu sağda mavi (`hero`), koç balonu solda yüzey renginde ve kenarlıklı;
  Markdown başlık, liste, alıntı ve kopyalanabilir kod bloğu. Tablolar düz metin kalır.
- Yanıttaki adresler tıklanamaz; yanında "⚠ doğrulanmamış bağlantı" yazar.
- Beklerken "Koç yazıyor…", gönderme kapalı. Hata kartında "Tekrar dene"; AI anahtarı
  yoksa "AI koçu henüz yapılandırılmadı".
- Geçmiş yalnızca cihazda, kullanıcıya özel; en yeni 30 sohbet. Silme onaylıdır.
  Kullanıcı çıkış yapınca silinir (oturum süresi dolunca silinmez); Ayarlar'da "AI sohbet
  geçmişini temizle" vardır.

### Ekranlardaki AI düğmeleri

Yanıt alttan açılan sayfada (en fazla ekranın %85'i) gösterilir: Markdown yanıt, hata
kartı, gerekiyorsa "Devamını iste", altta "Sohbette devam et" (AI Koçu sekmesinde yeni
sohbet).

| Ekran | Düğme |
|---|---|
| Konu detayı | "AI Koçu" kartı: Basitçe anlat, Somut bir görev ver, Beni 3 soruyla test et, Gerçek hayattan örnek ver |
| Konu "Örnek Proje", Projelerim detayı | AI ile planla → "Adımları projeye ekle" (proje Projelerim'deyse) |
| Mülakat | Cevap kaydedilince "AI cevabımı değerlendirsin" |
| Algoritma konusu / alıştırma | AI ile adım adım açıkla / İpucu al |
| Daha Fazla → Prompt Atölyesi | Prompt yaz, "Değerlendir"; yanıt sayfanın altında |

"Devamını iste" tahmine dayanır (backend yarıda kesildiğini bildirmez): kapanmamış kod
bloğu ya da 1500 karakterden uzun yanıtın noktalamasız bitmesi.

## 6. Alt menü

- Beyaz zemin, üstte ince ayraç, yükseklik 56, tam genişlik, beş eşit parça.
- **Yalnızca ikon**, görünür yazı yok (erişilebilirlik için ipucu metni vardır).
- Aktif ikon mavi, pasif ikon koyu gri. İkon boyutu 24.

| Sıra | Sekme | İkon |
|---|---|---|
| 1 | Ana Sayfa | `home` |
| 2 | Keşfet | `search` |
| 3 | Yol Haritalarım | `bar_chart` |
| 4 | AI Koçu | `chat` |
| 5 | Daha Fazla | `more_horiz` |

## 7. Görselde olup backend'de karşılığı olmayanlar

**Kural: bu veriler uydurulmaz ve sabit yazılmaz.** Gerçek veriden hesaplanabiliyorsa
hesaplanır, yoksa alan gösterilmez.

| Görseldeki öğe | Backend durumu | Karar |
|---|---|---|
| "Merhaba, Geliştirici" | `ad` var | Kullanıcının adı yazılır |
| "12 Gün" serisi | Yok | Gösterilmez |
| "1,450 XP" | Yok | Gösterilmez |
| Arama kutusu | Arama ucu yok | Yalnızca istemcide, çekilen listeler süzülerek yapılabilir |
| Devam eden yol haritası, yüzde, modül sayısı | `GET /api/dashboard` | Gösterilir ("modül" = konu) |
| "Modül 07 • …" | Dashboard yalnızca başlık verir | Numara yazılmaz; son ve sıradaki konu başlığı gösterilir |
| Günlük hedef "2 / 3 Ders" | Yok (yalnızca `haftalikDakika`) | Gösterilmez |
| "Popüler" kariyer yolları | Popülerlik verisi yok | Başlık "Kariyer Yolları"; sıra backend'in `sira` değeridir |
| Kart modül sayısı ve seviye | Alan başına `GET /api/roadmaps/{id}` | Hesaplanır (giriş gerekir) |
| Kart saat bilgisi | Yok | Gösterilmez |
| Alan açıklaması | Tek tip metin | Backend'den geleni yazılır |
| "Önerilen Kurslar" | Kurs kavramı yok | "Önerilen Kaynaklar": `GET /api/resources`, `onerilenKaynaklar` başta, en fazla 10 |
| Yıldız puanı, ders sayısı, kurs saati | Yok | Gösterilmez |
| Keşfet "Kurslar" filtresi | Kurs yok | Filtre konmaz |
| "Popüler Aramalar" | Yok | Gösterilmez |
| Mentorlar (ad, unvan, çevrim içi) | Yok | Bölüm tamamen gösterilmez |
| İçerik listesindeki yol haritaları | `GET /api/areas` + yol haritası | Gösterilir |
