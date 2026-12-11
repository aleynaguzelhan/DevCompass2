package com.aleyna.yazilimtakipmobil.service;

import com.aleyna.yazilimtakipmobil.entity.*;
import com.aleyna.yazilimtakipmobil.repository.*;
import java.util.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

@Component
public class AlgoritmaDilIcerigi implements CommandLineRunner {
  @Autowired private AlgoritmaKonusuRepository konular;
  @Autowired private AlgoritmaAlistirmasiRepository alistirmalar;

  @Override
  @Transactional
  public void run(String... args) {
    dilIcerigi(
        "Java",
        new String[] {
          "int[] a={1,4,7,9};",
          "int sol=0,sag=a.length-1; while(sol<=sag){int orta=sol+(sag-sol)/2; if(a[orta]==hedef)return orta; if(a[orta]<hedef)sol=orta+1;else sag=orta-1;} return -1;",
          "int[] a={5,2,4}; for(int i=0;i<a.length;i++) for(int j=i+1;j<a.length;j++) if(a[j]<a[i]){int t=a[i];a[i]=a[j];a[j]=t;}",
          "Deque<Integer> yigin=new ArrayDeque<>(); yigin.push(3); int ust=yigin.pop();"
        });
    dilIcerigi(
        "Python",
        new String[] {
          "a = [1, 4, 7, 9]",
          "sol, sag = 0, len(a)-1\nwhile sol <= sag:\n    orta = (sol+sag)//2\n    if a[orta] == hedef: return orta\n    if a[orta] < hedef: sol = orta+1\n    else: sag = orta-1",
          "a=[5,2,4]\nfor i in range(len(a)):\n    m=min(range(i,len(a)), key=a.__getitem__)\n    a[i],a[m]=a[m],a[i]",
          "yigin=[]; yigin.append(3); ust=yigin.pop()"
        });
    dilIcerigi(
        "C++",
        new String[] {
          "std::vector<int> a{1,4,7,9};",
          "int sol=0,sag=(int)a.size()-1; while(sol<=sag){int orta=sol+(sag-sol)/2; if(a[orta]==hedef)return orta; if(a[orta]<hedef)sol=orta+1;else sag=orta-1;} return -1;",
          "std::vector<int> a{5,2,4}; for(size_t i=0;i<a.size();++i) for(size_t j=i+1;j<a.size();++j) if(a[j]<a[i]) std::swap(a[i],a[j]);",
          "std::stack<int> yigin; yigin.push(3); int ust=yigin.top(); yigin.pop();"
        });
  }

  private void dilIcerigi(String dil, String[] kod) {
    kaydet(
        "Dizide doğrusal arama",
        "Arama",
        dil,
        "Başlangıç",
        "Elemanları sırayla karşılaştırır; dizi sıralı olmak zorunda değildir.",
        "Her elemanı hedefle karşılaştır; bulununca indeks, sona gelince -1 döndür.",
        kod[0] + " // her elemanı sırayla denetle",
        "O(n)",
        "O(1)");
    AlgoritmaKonusu binary =
        kaydet(
            "Binary Search",
            "Arama",
            dil,
            "Başlangıç",
            "Sıralı koleksiyonda arama aralığını her adımda yarıya indirir.",
            "Orta indeksi hesapla; eşleşme yoksa hedefin olabileceği yarıya geç.",
            kod[1],
            "O(log n)",
            "O(1)");
    kaydet(
        "Selection Sort",
        "Sıralama",
        dil,
        "Başlangıç",
        "Her konum için kalan bölümün en küçük elemanını seçip o konuma taşır.",
        "Sıralanmamış bölümde minimumu bul ve sınırdaki elemanla değiştir.",
        kod[2],
        "O(n²)",
        "O(1)");
    kaydet(
        "Stack ile LIFO",
        "Veri Yapısı",
        dil,
        "Başlangıç",
        "Son eklenen eleman önce çıkar. Dildeki yığın veya liste/Deque kullanılarak uygulanabilir.",
        "Push üstten ekler; pop üst elemanı çıkarır. Boş yapıda çıkarma kontrol edilmelidir.",
        kod[3],
        "push/pop O(1)",
        "O(n)");
    if (!alistirmalar.existsByBaslikAndKonuId(dil + " ile sıralı dizide arama", binary.getId()))
      alistirmalar.save(
          new AlgoritmaAlistirmasi(
              binary,
              dil + " ile sıralı dizide arama",
              "Sıralı bir tam sayı dizisinde hedefin indeksini bul, yoksa -1 döndür.",
              "[1,3,6,8], hedef=6 → 2",
              "Dizi artan sıradadır.",
              "Her adımda arama aralığının daraldığını kontrol et.",
              "İki sınır ve orta indeks kullan; karşılaştırmaya göre aralığın bir yarısını ele.",
              "Tek değer; hedef uçlarda; hedef yok; boş liste.",
              "Kolay"));
  }

  private AlgoritmaKonusu kaydet(
      String baslik,
      String kategori,
      String dil,
      String seviye,
      String aciklama,
      String mantik,
      String ornek,
      String zaman,
      String alan) {
    return konular.findAll().stream()
        .filter(k -> k.getBaslik().equals(baslik) && k.getProgramlamaDili().equals(dil))
        .findFirst()
        .orElseGet(
            () ->
                konular.save(
                    new AlgoritmaKonusu(
                        baslik, kategori, dil, seviye, aciklama, mantik, ornek, zaman, alan)));
  }
}
