<div align="center">

<img src="web/public/isaret.svg" width="90" alt="MUHİT Logo">

# MUHİT

### Doğru muhiti birlikte bulalım.

**Yapay Zekâ Destekli Akıllı Şehir ve Konum Analizi Platformu**

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![JavaScript](https://img.shields.io/badge/JavaScript-F7DF1E?style=for-the-badge&logo=javascript&logoColor=black)
![Node.js](https://img.shields.io/badge/Node.js-339933?style=for-the-badge&logo=nodedotjs&logoColor=white)
![Python](https://img.shields.io/badge/Python-3776AB?style=for-the-badge&logo=python&logoColor=white)
![Android](https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=white)

**GDG on Campus EBYÜ — Hackathon'26**

14 Aralık 2026 • Erzincan

[Web Sitesi](https://erdemcey.github.io/Muhit/) ·
[Canlı Uygulama](https://erdemcey.github.io/Muhit/web/public/web/index.html) ·
[Android APK İndir](https://github.com/Erdemcey/Muhit/releases/download/v1.0.0/MUHIT-FINAL.apk) ·
[Analiz Servisi](https://muhit-erzincan-api.wisefig4096.chatgpt.site/)

</div>

---

## Proje Hakkında

Bir girişimci nerede işletme açmalı? Bir aile hangi bölgede
yaşamalı? Bir işletme yeni şubesini hangi çevrede planlamalı?

MUHİT, bu sorulara şehir verileri, makine öğrenmesi ve
açıklanabilir karar destek yöntemleriyle yanıt veren bir
akıllı şehir platformudur.

Kullanıcılar ihtiyaçlarını doğal dilde ifade eder. Sistem,
ilgili bölgeleri analiz ederek uygunluk puanları, gerekçeler,
fırsatlar ve risklerle birlikte alternatifler sunar.

Web ve mobil uygulamalar üzerinden erişilebilen MUHİT,
konum seçimi sürecinde veriye dayalı karar alınmasını
kolaylaştırmayı amaçlar.

## Takımımız — ENFAL

| Takım üyesi | Sorumluluk |
|---|---|
| **Erdem Ceylan** | Backend geliştirme, yapay zekâ, veri mühendisliği, karar destek algoritmaları ve API mimarisi |
| **Efe Gülakar** | Web geliştirme, UI/UX tasarımı, üç boyutlu şehir görselleştirmesi ve etkileşimli web deneyimi |
| **Semiha Bahçebaşı** | Flutter mobil uygulama geliştirme, UI/UX tasarımı, API entegrasyonu, etkileşimli haritalar ve Android testleri |

---

## Problem

Konum seçimi, girişimcilerin ve vatandaşların karşılaştığı
önemli karar problemlerinden biridir.

- Girişimciler bölgesel rekabeti değerlendirmekte zorlanmaktadır.
- Yanlış konum seçimi yatırım maliyetlerini artırabilmektedir.
- Kira, ulaşım, çevresel olanaklar ve rekabet verileri farklı kaynaklarda bulunmaktadır.
- Aileler ihtiyaçlarına uygun yaşam alanlarını karşılaştırmakta zorlanmaktadır.
- Kentlerdeki hizmetlerin bölgesel dağılımını değerlendirmek uzmanlık gerektirebilmektedir.

## Çözümümüz

MUHİT, farklı veri kaynaklarını ortak bir karar destek
platformunda birleştirir.

Kullanıcının amacı, bütçesi, tercihleri ve araştırmak istediği
şehir doğrultusunda ilgili bölgeleri karşılaştırır. Her önerinin
hangi verilere dayandığını kullanıcıya açıklar.

## Veri Kapsamı

| Gösterge | Kapsam |
|---|---:|
| İl sayısı | **81** |
| Araştırma alanı | **7.501** |
| Harita kaydı | **214.782** |
| Desteklenen sektör | **43** |
| Kullanıcı profili | **5** |
| Karşılaştırılan benzer çevre | **24** |
| Analiz yarıçapı | **400 m / 800 m / 1,5 km** |
| Derlenen kamu ihalesi kaydı | **37** |

Veriler MUHİT 4.1 analiz motorunun yarışma tarihindeki
veri kesitini yansıtmaktadır. Kamu ihalesi verileri beş ili
kapsamaktadır.

---

## Temel Özellikler

### 1. Muhit-tin — Konum Analiz Asistanı

Kullanıcıların Türkçe sorgularını işleyerek şehir, ilçe,
sektör, bütçe ve çevresel tercihlerini belirler.

Belirsiz durumlarda takip soruları sorarak kullanıcının
ihtiyacını netleştirir.

### 2. Akıllı Bölge Analizi

- 100 üzerinden uygunluk puanı
- Mevcut rakip işletme sayısı
- Benzer çevrelerdeki beklenen işletme sayısı
- Karşılaştırmalı arz açığı göstergeleri
- Ulaşım ve erişilebilirlik analizi
- Çevresel fırsatlar ve riskler
- Veri kapsamı ve güvenilirlik uyarıları

### 3. Etkileşimli Harita

Önerilen bölgeler, rakip işletmeler ve eşleşen taşınmazlar
harita üzerinde gösterilir.

Kullanıcı analiz yarıçapını değiştirerek farklı mesafelerdeki
çevresel koşulları inceleyebilir.

### 4. Sektör Karşılaştırması

Farklı iş fikirleri aynı şehir ve benzer filtreler altında
karşılaştırılabilir.

Örneğin kullanıcı kafe ve fırın seçeneklerini rekabet,
uygunluk puanı ve çevresel göstergeler üzerinden inceleyebilir.

### 5. Finansal Simülasyon

Kullanıcının girdiği sabit gider, sipariş başına katkı payı,
günlük sipariş ve çalışma günü değerleri kullanılarak
başa baş noktası hesaplanır.

| Parametre | Örnek değer |
|---|---:|
| Aylık sabit gider | 60.000 TL |
| Sipariş başına katkı payı | 50 TL |
| Günlük sipariş | 40 |
| Aylık çalışma günü | 30 |

| Satış senaryosu | Aylık kalan tutar |
|---|---:|
| %20 düşük satış | -12.000 TL |
| Temel senaryo | 0 TL |
| %20 yüksek satış | +12.000 TL |

Bu senaryoda işletmenin başa baş noktasına ulaşması
için günlük 40 sipariş gerekmektedir.

### 6. Taşınmaz ve İhale Analizi

- Bütçe ve kullanım alanı filtreleri
- Yıllık muhammen bedel ve aylık karşılık
- Son başvuru tarihi ve saati
- Yaklaşık konum gösterimi
- Resmî ilan kaynaklarına erişim
- Risk ve doğrulama uyarıları

### 7. Ruhsat ve İşletme Koşulları

Desteklenen faaliyetler için ilgili mevzuat, işletme
gereksinimleri ve yerinde doğrulanması gereken koşullar
kullanıcıya sunulur.

## Kullanıcı Profilleri

| Profil | Kullanım senaryosu |
|---|---|
| Girişimci | Yeni işletme konumu araştırma |
| Esnaf | İşletme çevresini ve rekabeti değerlendirme |
| Şube | Yeni şube konumu planlama |
| Planlama | Bölgesel hizmet dağılımını inceleme |
| Aile | Konut ve yaşam alanı araştırma |

---

## Yapay Zekâ ve Karar Destek Mekanizması

MUHİT, doğal dil işleme, makine öğrenmesi, coğrafi analiz
ve çok kriterli karar destek yöntemlerini birlikte kullanır.

### Doğal Dil İşleme

Türkçe sorgular normalleştirilir. Sektör, konum, bütçe,
işlem türü ve kullanıcı tercihleri ayrıştırılır.

Eşleşmeyen sektör ifadelerinde karakter tabanlı TF-IDF
ve kosinüs benzerliği kullanılarak alternatifler oluşturulur.

### Makine Öğrenmesi

K-En Yakın Komşu (kNN) yöntemiyle farklı illerde benzer
çevresel özelliklere sahip 24 araştırma alanı belirlenir.

Bu alanlardaki işletme sayılarının kırpılmış ortalaması
hesaplanarak araştırılan bölgenin mevcut işletme yoğunluğu
ile karşılaştırılır.

### Açıklanabilir Puanlama

Kullanıcı profiline göre aşağıdaki göstergelerin ağırlıkları
değişmektedir.

- Çevresel uygunluk
- Karşılaştırmalı arz açığı
- Rekabet avantajı
- Ulaşım ve erişilebilirlik
- İlçe yoğunluğu
- Tamamlayıcı hizmetler
- Şube konumu ilişkisi

Sistem, önerilerin gerekçelerini ve risklerini kullanıcıya
okunabilir açıklamalarla sunar.

Analiz motoru önceden hesaplanmış makine öğrenmesi
çıktılarından yararlanır. Çalışma sırasında ücretli bir
büyük dil modeli API'sine ihtiyaç duymaz.

## Projenin Özgün Yönleri

- Benzer çevreleri karşılaştırarak bölgesel hizmet açıklarını araştırması
- Ticari ve bireysel konum ihtiyaçlarını aynı altyapıda değerlendirmesi
- Kullanıcı profiline göre değişen karar mekanizması
- Konum analizini finansal senaryolarla ilişkilendirmesi
- Kamu ihalelerini ve ruhsat gereksinimlerini karar sürecine dahil etmesi
- Önerilerin gerekçelerini, risklerini ve veri sınırlamalarını göstermesi

---

## Sistem Mimarisi

```mermaid
flowchart TD
    A[Kullanıcı] --> B[Web Uygulaması]
    A --> C[Flutter Mobil Uygulaması]
    B --> D[MUHİT REST API]
    C --> D
    D --> E[Türkçe Doğal Dil İşleme]
    E --> F[Coğrafi Analiz ve Karar Motoru]
    G[Harita ve Ulaşım Verileri] --> F
    H[kNN Benzer Çevre Modeli] --> F
    I[Nüfus ve Çevresel Veriler] --> F
    J[Taşınmaz ve Mevzuat Verileri] --> F
    F --> K[Uygunluk Puanı ve Gerekçeler]
    F --> L[Finansal Senaryolar]
    K --> M[Harita ve Analiz Kartları]
    L --> M
```

## Kullanılan Teknolojiler

| Katman | Teknolojiler |
|---|---|
| Mobil uygulama | Flutter, Dart, Material 3 |
| Web uygulaması | HTML5, CSS3, JavaScript |
| 3B görselleştirme | Three.js, WebGL |
| Backend | Node.js, JavaScript, SQLite |
| Veri işleme | Python, NumPy, SciPy |
| Makine öğrenmesi | scikit-learn, kNN, TF-IDF |
| Coğrafi analiz | Shapely, pyshp |
| Harita | OpenStreetMap, Leaflet, flutter_map, Esri |
| API iletişimi | REST, HTTP, JSON |
| Tasarım | Manrope, Newsreader, Lucide Icons |
| Geliştirme | VS Code, Android Studio, Git, GitHub |

## Proje Dizin Yapısı

```text
Muhit/
├── mobil/
│   ├── android/
│   ├── lib/
│   │   ├── services/
│   │   ├── theme/
│   │   ├── ui/
│   │   ├── widgets/
│   │   └── main.dart
│   ├── pubspec.yaml
│   └── README.md
│
├── web/
│   ├── public/
│   ├── Baslat.html
│   ├── Muhit.html
│   └── BASLAT.txt
│
├── zeka/
│   ├── data/
│   ├── src/
│   ├── scripts/
│   ├── tests/
│   ├── examples/
│   ├── local.mjs
│   ├── package.json
│   └── README.md
│
├── index.html
└── README.md
```

---

## Kurulum ve Çalıştırma

### 1. Projeyi indirme

```bash
git clone https://github.com/Erdemcey/Muhit.git
cd Muhit
```

Aşağıdaki bileşenlerin kurulum komutları depo kök
dizininden bağımsız olarak çalıştırılabilir.

### 2. Android APK ile hızlı kurulum

[MUHİT v1.0.0 Android APK İndir](https://github.com/Erdemcey/Muhit/releases/download/v1.0.0/MUHIT-FINAL.apk)

1. APK dosyasını Android cihazınıza indirin.
2. Dosyayı açarak kurulumu tamamlayın.
3. MUHİT uygulamasını başlatın.
4. Şehir seçerek ilk analizinizi gerçekleştirin.

Uygulama gerçek Android cihazda test edilmiştir.

### 3. Mobil uygulamayı kaynak koddan çalıştırma

Gereksinimler

- Flutter SDK 3.41 veya üzeri
- Dart SDK 3.11 veya üzeri 3.x
- Android SDK
- Android Studio
- Android emülatör veya fiziksel cihaz

```bash
cd mobil
flutter doctor
flutter pub get
flutter devices
flutter run
```

Release APK oluşturmak için

```bash
flutter build apk --release
```

APK çıktısı

```text
mobil/build/app/outputs/flutter-apk/app-release.apk
```

[Yayınlanan mobil sürümün teknik dokümantasyonu](https://github.com/Erdemcey/Muhit/blob/v1.0.0/mobil/README.md)

### 4. Web uygulamasını çalıştırma

Web uygulamasının derlenmiş sürümü depoda bulunmaktadır.

- `web/Muhit.html` dosyası üç boyutlu proje sunumunu açar.
- `web/Baslat.html` dosyası analiz uygulamasını açar.

Alternatif olarak Python 3 ile yerel HTTP sunucusu
başlatılabilir.

```bash
python -m http.server 8000
```

Tarayıcı üzerinden aşağıdaki adreslere erişilebilir.

- [Proje sunumu](http://localhost:8000/web/Muhit.html)
- [Web uygulaması](http://localhost:8000/web/public/web/index.html)

### 5. Backend ve analiz motorunu çalıştırma

Node.js 24.2 veya daha yeni bir sürüm gereklidir.

Hazır analiz verileri proje içerisinde bulunmaktadır.
Yerel API'yi çalıştırmak için ek npm paketi kurulumu
gerekmemektedir.

```bash
cd zeka
node local.mjs
```

Yerel servis adresi

```text
http://127.0.0.1:8787/
```

Otomatik testleri çalıştırmak için `zeka` klasöründe

```bash
npm test
```

[Backend ve karar motoru dokümantasyonu](zeka/README.md)

### 6. Canlı API

Web ve mobil uygulamalar mevcut yapılandırmalarında
yayındaki MUHİT analiz servisine bağlanır.

```text
https://muhit-erzincan-api.wisefig4096.chatgpt.site
```

| Endpoint | İşlev |
|---|---|
| POST /v3/analyze | Konum ve sektör analizi |
| POST /v4/analyze | Güncel analiz motoru |
| GET /v2/cities | Şehir ve ilçe bilgileri |
| GET /v3/sectors | Desteklenen sektörler |
| GET /v4/sources | Veri kaynakları |
| GET /v4/rules | İşletme ve mevzuat kuralları |

Analiz hizmeti için kullanıcı hesabı veya API anahtarı
gerekmemektedir.

[API entegrasyon dokümanı](zeka/Mobil-API.md)

---

## Örnek Demo Senaryoları

### Girişimcilik ve yatırım analizi

**Konya · Girişimci · 800 m**

> Meram ilçesinde kafe açmak istiyorum.
> Aylık kira bütçem 30 bin TL.

Sistem çevresel koşulları, rakip sayısını, uygunluk puanını
ve bütçeyle eşleşen taşınmazları değerlendirir.

Aynı sorguda bütçe 10 bin TL'ye düşürüldüğünde bütçeyi
aşan ilanlar elenir. Bölge analizleri görüntülenmeye devam eder.

### Sektör karşılaştırması

**Erzincan · Girişimci**

> Kafe mi yoksa fırın mı açayım?

Kullanıcı önce bir sektör seçer. Ardından diğer sektörü
analiz ederek iki iş fikrini karşılaştırabilir.

### Yaşam alanı araştırması

**Konya · Aile**

> Okula ve parka yakın kiralık ev arıyorum.
> Aylık bütçem 20 bin TL.

Sistem günlük ihtiyaçlara erişim ve yaşam çevresi
göstergelerini değerlendirir.

---

## Test ve Doğrulama

| Test | Durum |
|---|---|
| Backend otomatik testleri | 21/21 başarılı |
| Android emülatör testi | Başarılı |
| Gerçek Android cihazda APK testi | Başarılı |
| API entegrasyonu | Başarılı |
| Dinamik yarıçap analizi | Başarılı |
| Bütçe ve taşınmaz filtreleme | Başarılı |
| Sektör karşılaştırması | Başarılı |
| Finansal simülasyon | Başarılı |
| Harita etkileşimleri | Başarılı |

Testler yarışma sürecinde gerçekleştirilen işlevsel
doğrulamaları kapsamaktadır.

## Veri Kaynakları ve Lisanslar

- [OpenStreetMap](https://www.openstreetmap.org/copyright) — Harita ve çevresel veriler, ODbL 1.0
- [Geofabrik](https://download.geofabrik.de/europe/turkey/) — Türkiye coğrafi veri katmanları
- [geoBoundaries](https://www.geoboundaries.org/) — İdari sınırlar
- [TÜİK](https://data.tuik.gov.tr/) — Nüfus ve demografik göstergeler
- [Türkiye API](https://turkiyeapi.dev/) — İl ve ilçe verileri
- [BTK](https://www.btk.gov.tr/) — İl düzeyinde istatistikler
- [TÜBİTAK](https://bilimmerkezleri.tubitak.gov.tr/) — Bilim merkezleri
- [Mevzuat Bilgi Sistemi](https://mevzuat.adalet.gov.tr/) — İşletme ve ruhsat koşulları
- Belediyeler ve kamu kurumlarının yayımladığı ihale ilanları
- Esri World Topographic Map — Web harita altlığı

Harita verileri © OpenStreetMap katkıcılarına aittir.

[Analiz servisinin ayrıntılı veri kaynakları](https://muhit-erzincan-api.wisefig4096.chatgpt.site/v4/sources)

Üçüncü taraf kütüphaneler kendi lisans koşullarına tabidir.
Web bileşenlerinin lisansları `web/public/lisanslar`
klasöründe bulunmaktadır.

## Yapay Zekâ Araçlarının Kullanımı

Proje geliştirme sürecinde OpenAI ChatGPT ve Codex
araçlarından destek alınmıştır.

- Sistem tasarımı ve mimari değerlendirme
- Kod üretimi ve teknik problem çözümü
- Arayüz bileşenlerinin geliştirilmesi
- API entegrasyonu
- Hata ayıklama ve test senaryoları
- Teknik dokümantasyon

Proje bileşenleri ekip üyeleri tarafından geliştirilmiş,
entegre edilmiş ve test edilmiştir.

## Sınırlamalar ve Sorumluluk

- Harita verileri 9 Aralık 2026 tarihli veri kesitine dayanır.
- Mesafeler kuş uçuşu olarak hesaplanmaktadır.
- Araştırma alanları resmî mahalle sınırlarını temsil etmeyebilir.
- Veri kapsamı bölgelere göre değişmektedir.
- Rakip işletme yoğunluğu gerçek müşteri talebini doğrudan ölçmez.
- Uygunluk puanları yatırım tavsiyesi veya kâr garantisi sunmaz.
- Finansal simülasyon kullanıcı varsayımlarına dayanır.
- İhale muhammen bedelleri kesin satış veya kira fiyatı değildir.
- İlanların güncelliği ve ruhsat koşulları resmî kaynaklardan teyit edilmelidir.
- Çevrimiçi analiz ve harita hizmetleri internet bağlantısı gerektirir.

## Gelecek Vizyonu

- Belediyelerle açık veri entegrasyonlarının genişletilmesi
- Güncel ve izinli emlak veri kaynaklarının sisteme eklenmesi
- Gerçek yaya yoğunluğu ve ulaşım verilerinin değerlendirilmesi
- Kullanıcıların analizlerini kaydedebilmesi
- Tahmin modellerinin saha verileriyle doğrulanması
- iOS uygulamasının yayımlanması
- Belediyeler için bölgesel ihtiyaç analizi paneli

---

<div align="center">

### MUHİT

**Doğru muhiti birlikte bulalım.**

ENFAL Takımı

GDG on Campus EBYÜ • Hackathon'26

14 Aralık 2026

</div>
