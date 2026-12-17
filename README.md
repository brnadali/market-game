# Market Game

**Türkçe** | [English](README.en.md)

Hızlı tempolu bir market sipariş toplama oyunu. Flutter ile yazıldı. Müşteriler sipariş verir, sen de rafta beliren ürünleri süre bitmeden toplarsın.

## Ekran görüntüleri

<!-- Görselleri docs/screenshots/ klasörüne ekleyin. -->
| Menü | Oyun | Level seçimi | Mağaza |
|---|---|---|---|
| ![Menü](docs/screenshots/menu.png) | ![Oyun](docs/screenshots/game.png) | ![Level seçimi](docs/screenshots/levels.png) | ![Mağaza](docs/screenshots/shop.png) |

## Nasıl oynanır

1. **Siparişi oku:** Müşterinin baloncuğunda istediği ürünler yazar.
2. **Raftan topla:** Raf sürekli değişir. Siparişteki ürünler belirince üstlerine dokun.
3. **Yasaklı ürüne dokunma:** Yasaklı ürün −2 puan ve combo kaybı demek.
4. **Combo yap:** Level 3'ten itibaren hatasız seriler ek puan verir.
5. **Sabrı izle:** Level 11'den sonra her müşterinin bir sabır barı var. Bar biterse müşteri gider (−3).
6. **VIP ve yoğun saat:** Level 13'ten sonra VIP müşteriler gelir; çift puan verirler ama daha sabırsızdırlar. Level 16'dan sonra yoğun saatte raf hızlanır ve puanlar ikiye katlanır.

## Oyun modları

| Mod | Açılış | Açıklama |
|---|---|---|
| **Level Mode** | Baştan açık | 20 level, 4 market bölümü (Mahalle Bakkalı → Manav → Süpermarket → Hipermarket). Hedef skora ulaş, yıldız topla. |
| **Free Mode** | Level 3 | 60 saniyelik serbest tur. Sipariş tamamladıkça yeni ürünler açılır. |
| **Challenge** | Level 6 | 45 saniye, tüm ürünler, 6 ürünlük siparişler. Rekor kovalama modu. |

## İlerleme ve ekonomi

- **Para ve Token:** Oyun içi iki para birimi.
- **Güçlendiriciler (Token ile alınır, tek tur geçerli):**
  - Ek süre: +10 saniye
  - Kalkan: ilk yasaklı dokunuşu engeller (Level 4)
  - Yavaş raf: raf %25 daha yavaş yenilenir (Level 8)
  - Sakin müşteri: müşteri sabrı %50 daha uzun (Level 11)
- **Kozmetikler:** Mağazadan raf ve zemin görünümleri alınabilir.
- **Yıldız sandıkları:** Belirli yıldız sayılarına ulaşınca ödül verir.
- **Günlük görevler, başarımlar ve 7 günlük giriş ödülü.**

Tüm ilerleme cihazda `shared_preferences` ile saklanır.

## Özellikler

- Türkçe ve İngilizce dil desteği (Ayarlar'dan değiştirilir)
- Arka plan müziği ve ses efektleri; uygulama arka plana geçince müzik durur
- Dikey ekran için tasarlanmış arayüz

## Kurulum

Gereksinim: Flutter SDK (Dart `^3.12.2`).

```bash
flutter pub get
flutter run
```

Testleri çalıştırmak için:

```bash
flutter test
```

## Proje yapısı

```
lib/
├── main.dart              # Giriş noktası, tema ve Provider kurulumu
├── controllers/           # GameController: oyun döngüsü, skor, combo, sabır
├── core/
│   ├── constants/         # Renkler ve asset yolları
│   ├── data/              # Level, ürün, müşteri ve kozmetik tanımları
│   ├── l10n/              # TR/EN metinler
│   └── theme/             # Uygulama teması
├── models/                # Veri modelleri (level, ürün, buff, ilerleme...)
├── screens/               # Menü, mod seçimi, level seçimi, oyun, mağaza, görevler, ayarlar
├── services/              # Ses, kayıt, para/token, mağaza ve ilerleme servisleri
└── widgets/               # Oyun ızgarası, HUD, sipariş baloncuğu, diyaloglar, UI bileşenleri
assets/
├── products/              # Ürün görselleri
├── customers/             # Müşteri görselleri
├── sounds/                # Ses efektleri
└── music/                 # Arka plan müziği
```

Level ayarları (hedef skor, süre, sipariş boyutu, raf hızı, ürün sayısı) [lib/core/data/level_repository.dart](lib/core/data/level_repository.dart) içinde tanımlıdır.

## Kullanılan paketler

- [provider](https://pub.dev/packages/provider): durum yönetimi
- [shared_preferences](https://pub.dev/packages/shared_preferences): yerel kayıt
- [audioplayers](https://pub.dev/packages/audioplayers): müzik ve ses efektleri
