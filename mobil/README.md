# MUHİT — Mobil Uygulama

> Doğru muhiti birlikte bulalım.

MUHİT, girişimcilerin ve vatandaşların konum seçimlerini
veriye dayalı olarak gerçekleştirmelerine yardımcı olan
bir akıllı şehir ve karar destek platformudur.

Mobil uygulama, MUHİT analiz servisinin ürettiği sonuçları
doğal dil tabanlı sohbet, etkileşimli haritalar, karşılaştırma
kartları ve finansal simülasyonlar aracılığıyla kullanıcıya sunar.

**GDG on Campus EBYÜ | Hackathon'26**

## 1. Çözülen Problem

Bir işletme açmak veya yeni bir yaşam alanı seçmek isteyen
kişiler, birbirinden bağımsız kaynaklardaki çok sayıda veriyi
değerlendirmek zorundadır.

Rakip işletmelerin yoğunluğu, çevresel koşullar, ulaşım
olanakları, kira maliyetleri ve ruhsat gereksinimleri karar
vermeyi zorlaştırmaktadır.

MUHİT, bu verileri tek bir mobil deneyimde bir araya getirerek
kullanıcıların alternatif bölgeleri gerekçeleriyle birlikte
değerlendirmesini sağlar.

## 2. Temel Özellikler

### Yapay zekâ destekli konum asistanı

- Türkçe doğal dil üzerinden sorgulama
- İş fikri ve bütçe analizi
- Dinamik takip soruları
- Alternatif sektör önerileri
- Kullanıcı tercihine göre bölge araştırması

### Etkileşimli harita

- Önerilen bölgelerin numaralandırılması
- Rakip işletmelerin görselleştirilmesi
- Eşleşen taşınmazların gösterilmesi
- Bölge kartları ile harita arasında etkileşim
- Dinamik analiz yarıçapı

Desteklenen analiz yarıçapları 400 metre, 800 metre
ve 1,5 kilometredir.

### Bölge analizi

- 100 üzerinden uygunluk puanı
- Mevcut rakip işletme sayısı
- Benzer çevrelerdeki beklenen işletme sayısı
- Çevresel fırsatlar ve riskler
- Eğitim ve sosyal yaşam olanakları
- Ulaşım ve erişilebilirlik göstergeleri
- İşletme ve ruhsat koşulları

### Sektör karşılaştırması

Kullanıcı aynı şehir ve uyumlu filtrelerle farklı iş
kollarını analiz edebilir.

Örneğin kafe ve fırın seçenekleri uygunluk puanları,
rakip sayıları ve çevresel göstergeler üzerinden
karşılaştırılabilir.

### Finansal simülasyon

Kullanıcı aşağıdaki bilgileri girerek işletmesinin
başa baş noktasını inceleyebilir.

- Aylık sabit giderler
- Sipariş başına katkı payı
- Tahmini günlük sipariş sayısı
- Aylık çalışma günü

Sistem üç farklı satış senaryosunu gösterir.

| Senaryo | Satış değişimi |
|---|---|
| Düşük satış | -%20 |
| Temel senaryo | %0 |
| Yüksek satış | +%20 |

### Taşınmaz ve ihale analizi

- Bütçeye uygun taşınmazların listelenmesi
- Yaklaşık konum bilgisi
- Kullanım alanı
- Yıllık ihale muhammen bedeli
- Aylık maliyet karşılığı
- Son başvuru tarihi ve saati
- Risk ve doğrulama uyarıları
- İlan kaynağına doğrudan erişim

## 3. Kullanıcı Profilleri

| Profil | Kullanım amacı |
|---|---|
| Girişimci | Yeni işletme konumu araştırma |
| Esnaf | İşletme çevresini değerlendirme |
| Şube | Yeni şube için bölge araştırma |
| Planlama | Kentsel hizmet dağılımını inceleme |
| Aile | Yaşam alanı ve konut araştırma |

Otomatik seçim modunda kullanıcı profili sorgu metninden
belirlenebilir.

## 4. Kullanılan Teknolojiler

| Teknoloji | Kullanım amacı |
|---|---|
| Flutter | Mobil uygulama geliştirme |
| Dart | Uygulama programlama dili |
| Material 3 | Arayüz bileşenleri |
| REST API | Sunucu iletişimi |
| JSON | Veri alışverişi |
| Android Studio | Android emülatör ve test |
| Visual Studio Code | Geliştirme ortamı |
| Git ve GitHub | Sürüm kontrolü |

### Flutter bağımlılıkları

| Paket | Kullanım amacı |
|---|---|
| flutter_map | Etkileşimli harita |
| latlong2 | Coğrafi koordinatlar |
| http | API istekleri |
| google_fonts | Manrope tipografisi |
| lucide_icons_flutter | Arayüz ikonları |
| intl | Türkçe sayı, tarih ve para biçimlendirme |
| url_launcher | Harici kaynak ve ilan bağlantıları |

Paket sürümleri `pubspec.yaml` ve `pubspec.lock`
dosyalarında bulunmaktadır.

## 5. Proje Mimarisi

```text
mobil/
├── android/
│   └── Android platform yapılandırmaları
├── lib/
│   ├── main.dart
│   ├── services/
│   │   └── muhit_api.dart
│   ├── theme/
│   │   ├── app_colors.dart
│   │   ├── app_text_styles.dart
│   │   └── app_theme.dart
│   ├── ui/
│   │   └── chat_screen.dart
│   └── widgets/
│       ├── area_card.dart
│       ├── comparison_card.dart
│       ├── competitor_map.dart
│       ├── financial_card.dart
│       ├── financial_form.dart
│       ├── muhit_header.dart
│       └── property_card.dart
├── tool/
│   └── muhit_logo.dart
├── pubspec.yaml
└── pubspec.lock
```

## 6. Çalışma Prensibi

1. Kullanıcı şehir, profil ve analiz yarıçapını seçer.
2. Araştırmak istediği konuyu doğal dilde ifade eder.
3. Mobil uygulama sorguyu MUHİT API servisine gönderir.
4. Sunucu kullanıcı niyetini ve filtreleri belirler.
5. Gerekli durumlarda kullanıcıya takip soruları yöneltilir.
6. Sunucu bölgesel verileri analiz ederek sonuçları üretir.
7. Mobil uygulama sonuçları harita ve analiz kartlarında gösterir.
8. Kullanıcı alternatif bölgeleri ve sektörleri karşılaştırabilir.

Mobil istemci ile analiz motoru birbirinden ayrılmıştır.
Analiz ve karar puanlama işlemleri sunucu tarafında yürütülür.

## 7. API Entegrasyonu

Mobil uygulama MUHİT 4.1 analiz servisini kullanmaktadır.

**Servis adresi**

```text
https://muhit-erzincan-api.wisefig4096.chatgpt.site
```

**Analiz endpoint'i**

```http
POST /v3/analyze
Content-Type: application/json
```

### Örnek istek

```json
{
  "city": "Konya",
  "profile": "entrepreneur",
  "radiusM": 800,
  "text": "Meram ilçesinde kafe açmak istiyorum. Aylık kira bütçem 30 bin TL."
}
```

### Desteklenen yanıt durumları

| Durum | Açıklama |
|---|---|
| ok | Analiz tamamlandı |
| clarify | Ek kullanıcı bilgisi gerekiyor |
| insufficient_data | Yeterli veri bulunamadı |

API anahtarı gerekmemektedir.

Uygulamanın analiz, harita ve harici bağlantı özellikleri
için internet erişimi gereklidir.

## 8. Kurulum ve Çalıştırma

### Gereksinimler

- Flutter SDK
- Dart SDK
- Android SDK
- Android Studio veya uyumlu geliştirme ortamı
- Android cihaz veya emülatör
- Git

### Depoyu klonlama

```bash
git clone https://github.com/Erdemcey/Muhit.git
cd Muhit
```

Mobil geliştirme dalını kullanmak için:

```bash
git switch feature/mobil
```

Mobil proje kök dizinine geçin.

```bash
cd mobil
```

### Geliştirme ortamını kontrol etme

```bash
flutter doctor
```

### Bağımlılıkları yükleme

```bash
flutter pub get
```

### Bağlı cihazları listeleme

```bash
flutter devices
```

### Uygulamayı çalıştırma

```bash
flutter run
```

### Release APK oluşturma

```bash
flutter build apk --release
```

Oluşturulan APK dosyası aşağıdaki dizinde bulunur.

```text
build/app/outputs/flutter-apk/app-release.apk
```

## 9. Örnek Kullanım Senaryoları

### Senaryo 1 — Girişimcilik analizi

**Şehir:** Konya

**Profil:** Girişimci

**Yarıçap:** 800 m

> Meram ilçesinde kafe açmak istiyorum.
> Aylık kira bütçem 30 bin TL.

Bölge önerileri, çevresel göstergeler, rakip işletmeler
ve uygun taşınmazlar incelenebilir.

### Senaryo 2 — Sektör karşılaştırması

**Şehir:** Erzincan

> Kafe mi yoksa fırın mı açayım?

İlk sektör seçildikten sonra alternatif sektör analiz
edilerek sonuçlar karşılaştırılabilir.

### Senaryo 3 — Aile ve yaşam analizi

**Şehir:** Konya

**Profil:** Aile

> Okula ve parka yakın kiralık ev arıyorum.
> Aylık bütçem 20 bin TL.

Konut seçenekleri ve günlük yaşam olanakları incelenebilir.

### Senaryo 4 — Finansal simülasyon

| Parametre | Örnek değer |
|---|---:|
| Aylık sabit gider | 60.000 TL |
| Sipariş başına katkı payı | 50 TL |
| Günlük sipariş | 40 |
| Çalışma günü | 30 |

Bu örnekte günlük başa baş noktası 40 sipariştir.

| Satış senaryosu | Aylık kalan tutar |
|---|---:|
| Düşük | -12.000 TL |
| Temel | 0 TL |
| Yüksek | +12.000 TL |

## 10. Veri Kaynakları ve Üçüncü Taraf Araçlar

- [OpenStreetMap](https://www.openstreetmap.org/copyright)
- [Geofabrik](https://www.geofabrik.de/)
- [geoBoundaries](https://www.geoboundaries.org/)
- [TurkiyeAPI](https://turkiyeapi.dev/)
- [TÜİK](https://www.tuik.gov.tr/)
- [Flutter](https://flutter.dev/)
- [Google Fonts](https://fonts.google.com/)
- [Lucide Icons](https://lucide.dev/)
- [Flutter Map](https://docs.fleaflet.dev/)

Harita verileri © OpenStreetMap katkıcılarına aittir
ve ODbL 1.0 lisansı kapsamında kullanılmaktadır.

Analiz servisinde kullanılan veri kaynaklarının
ayrıntılarına aşağıdaki bağlantıdan erişilebilir.

[MUHİT veri kaynakları](https://muhit-erzincan-api.wisefig4096.chatgpt.site/v4/sources)

## 11. Yapay Zekâ Araçlarının Kullanımı

Mobil uygulamanın geliştirilmesi sırasında OpenAI
ChatGPT ve Codex araçlarından destek alınmıştır.

- Flutter bileşenlerinin oluşturulması
- API entegrasyonu
- Arayüz tasarımı
- Hata analizi ve hata giderme
- Test senaryolarının hazırlanması
- Teknik dokümantasyon

Mobil geliştirici, oluşturulan kodları proje içerisinde
uygulamış ve uygulamanın işlevlerini Android emülatöründe
ve gerçek cihazda test etmiştir.

## 12. Testler

- Android 16 emülatör testi
- Gerçek Android cihazda release APK testi
- API bağlantı testi
- Harita ve bölge seçimi testi
- Bütçe filtreleme testi
- Sektör karşılaştırma testi
- Finansal simülasyon testi
- Harici ilan ve mevzuat bağlantılarının kontrolü
- Uygulama simgesi ve açılış ekranı kontrolü

## 13. Sınırlamalar

- Harita verileri 9 Aralık 2026 tarihli veri kesitine dayanır.
- Harita üzerindeki mesafeler kuş uçuşudur.
- Veri kapsamı şehir ve bölgeye göre değişebilir.
- Uygunluk puanları başarı olasılığı veya kâr garantisi sunmaz.
- Finansal simülasyon kullanıcı varsayımlarına dayanır.
- İhale muhammen bedelleri kesin satış veya kira fiyatı değildir.
- Yaklaşık taşınmaz konumları yerinde doğrulanmalıdır.
- Ruhsat koşulları ilgili resmî kurumlarla teyit edilmelidir.
- Android platformunda test edilmiştir.

## 14. Ekip

| Ekip üyesi | Sorumluluk |
|---|---|
| Semiha | Mobil uygulama ve Flutter geliştirme |
| Erdem | Backend, veri analizi ve yapay zekâ |
| Bünyamin | Web arayüzü geliştirme |

---

**MUHİT — Doğru muhiti birlikte bulalım.**

Hackathon'26 — 14 Aralık 2026