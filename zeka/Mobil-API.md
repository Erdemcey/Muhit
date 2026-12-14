# Semiha ve Bünyamin için MUHİT 4.1 · 14 Aralık 2026

Canlı adres ve POST /v3/analyze korundu. POST /v4/analyze da aynı motoru çalıştırır. İstek gövdesi ve eski yanıt alanları korunuyor. Sıralama değişti. Dizi boylarına ve belli bir bölge adına güvenmeyin. API anahtarı gerekmez.

## Analiz yarıçapı

Arama formunda 400 m, 800 m (varsayılan) ve 1,5 km düğmelerini gösterin. Seçim değişince aynı isteği yeniden gönderin. Önceki yanıt geç gelirse yok sayın. Harita yakınlaştırması tek başına analizi değiştirmez.

```http
POST https://muhit-erzincan-api.wisefig4096.chatgpt.site/v3/analyze
Content-Type: application/json

{"city":"Konya","text":"Kafe açacağım","radiusM":1500}
```

- radiusM sayısal 400, 800 veya 1500 olabilir. Başka değerler HTTP 400 döndürür. Alan yoksa 800 kullanılır. Takip sorularında ve önbellek anahtarında seçimi koruyun.
- meta.radiusOptionsM seçenekleri, intent.radiusM uygulanan değeri verir. Her z bölgesi için çemberi z.lat, z.lon merkezinde z.radiusM metreyle çizin. Kuş uçuşu mesafedir.
- Rakip sayısı için z.supply kullanın. competitors içinde locationIds dizisi z.id içeren pinleri gösterin. competitorsTruncated doğruysa tüm pinler gelmemiştir. İhtiyaç halinde competitorUrl üzerinden sayfalayın.
- z.competition.cityAverage aynı yarıçapta il ortalamasıdır. z.access.transitCount seçilen alandaki ulaşım sayısıdır. Sabit mesafe isimli alanlar değişmez. İl geneli verileri ve en yakın yol gibi referans mesafeleri çember dışını da kapsayabilir.
- Aile profilinde okul, park gibi sayıları z.evidence üzerinden gösterin. Bölgeyle eşleşen taşınmazlar için z.propertyIds kullanın. otherProperties çevre içindeki sonuçlara dahil edilmez.

## Kopyalanabilir istekler

Her satırı ayrı JSON gövdesi olarak gönderin.

~~~json
{"city":"Konya","profile":"family","text":"Okula ve parka yakın kiralık ev arıyorum","budget":20000}
{"city":"Ankara","text":"Kamyonla un gelen günlük 1200 kg ekmek fırını açacağım","bakeryMode":"production","dailyKg":1200}
{"city":"Konya","text":"Kafe açacağım","includeBalance":true,"economics":{"fixedCosts":60000,"unitMargin":50,"dailyOrders":40,"days":30}}
{"city":"İstanbul","profile":"branch","text":"Kadıköy’de veteriner kliniği için şube arıyorum","branch":{"lat":40.99,"lon":29.03}}
~~~

## Yeni alanlar

- profile değerleri entrepreneur, merchant, branch, planning ve family. Verilmezse metinden anlaşılır. Ailede intent.sector family gelir. Rakipleri, arz açığını ve işletme koşullarını gizleyin. competitorUrl null olur. Konutları ve evidence içindeki okul, park, sağlık, market kayıtlarını gösterin.
- locations[].competition içindeki rivalCount300, rivalCount800, rivalCount1500 iç içe sayımlardır. Toplamayın. nearestM en yakın rakibin seçilen yarıçap içindeki mesafesidir. clusterPct, seçilen halkada başka bir rakibe en fazla 120 m mesafede olanların yüzdesidir. Harita pinleri seçilen çevre içindir.
- locations[].access içindeki transitM, parkingM, mainRoadM, serviceRoadM, crossingM ve turningCircleM değerleri merkezden kuş uçuşu metredir. null ise 3 km içinde ölçüm yok. Dönüş noktası ağır vasıta izni veya uygunluk belgesi sağlamaz.
- locations[].businessFit işletmelerde koşullu ön incelemedir. requirements içindeki label ve source.url, operations ve field alanlarını gösterin. bakeryMode production, retail, finish veya unknown olabilir. production yalnız yeni standart ekmek veya sade pide üretimi için kullanılmalıdır. dailyKg ile kapasiteyi açık gönderin. Eşik altındaki mülk elenir. İstisnalar, bina sınıfı, baca, yüksekliğin uygunluğu ve ruhsat ayrıca teyit edilir.
- cityContext.province il düzeyinde istatistik, scienceCentres ildeki örnek bilim merkezleri ve locations[].districtStats ilçe nüfusudur. Mahalle nüfusu gibi kullanmayın.
- includeBalance true ise balance dizisi il veya seçilen ilçedeki analiz noktalarını verir. belowPeers iş kolu için karşılaştırmalı açık sinyalidir. Aile modunda score kullanılmalıdır. Yüklü şehirlerde bu alanı yalnız harita açılınca isteyin.
- economics girilirse scenario.breakEvenDaily günlük başa baş adedidir. fixedCosts kira dahil aylık sabit gider, unitMargin satış fiyatından değişken maliyet çıkınca kalan TL, dailyOrders günlük adet, days açık gün sayısıdır. monthlyContribution sırasıyla %20 düşük, temel, %20 yüksek satışta aylık kalan tutardır. Gerçek satış tahmini değildir. 60.000 TL sabit gider, 50 TL katkı ve 30 gün için günde 40 satış gerekir.
- API uçları /v4/sources ve /v4/rules kaynaklar ile kuralları verir. 43 sektör /v3/sectors üzerinden gelir. Soru seçeneklerini sabit kodlamayın.
- Kamu ihalesinin yaklaşık adresini, başvuru zamanını ve muhammen bedelini açık gösterin. otherProperties haritada bina işareti değildir. Güncellik için kaynağı açın.

# Ortak sözleşme · Mobil ve web bağlantı kılavuzu

**Semiha ve Bünyamin aynı HTTPS servisini kullanıyor.** Erdem’in bilgisayarının açık olması gerekmez. Ücretli anahtar, OAuth, VPN veya aynı kablosuz ağ gerekmez.

- [Telefon tarayıcısında çalışan uygulama](https://muhit-erzincan-api.wisefig4096.chatgpt.site/)
- [Canlı JSON örneği](https://muhit-erzincan-api.wisefig4096.chatgpt.site/v3/example)
- [İller, plaka kodları ve ilçeler](https://muhit-erzincan-api.wisefig4096.chatgpt.site/v2/cities)
- [43 iş kolu ve kimlikleri](https://muhit-erzincan-api.wisefig4096.chatgpt.site/v3/sectors)
- [Erzincan’da kayıtlı kafelerin koordinatları](https://muhit-erzincan-api.wisefig4096.chatgpt.site/v3/competitors?city=24&sector=cafe)

## 1. İlk ekran

Şehir seçici ve bir metin kutusu yeterli. Ekran açıldığında örnek gösteriyorsanız bunun örnek olduğunu belirtin. Kullanıcı Gönder’e dokunduğunda şu isteği atın.

~~~http
POST /v3/analyze HTTP/1.1
Host: muhit-erzincan-api.wisefig4096.chatgpt.site
Content-Type: application/json

{"city":"Konya","text":"Kafe açmak istiyorum. Aylık kiram en fazla 30 bin TL olsun."}
~~~

JavaScript ile en kısa çalışan bağlantı aşağıda. Hata mesajını ekranda göstermek için uygulamada try/catch kullanın.

~~~js
async function analiz(city, text) {
  const r = await fetch("https://muhit-erzincan-api.wisefig4096.chatgpt.site/v3/analyze", {
    method: "POST",
    headers: {"Content-Type":"application/json"},
    body: JSON.stringify({city, text})
  })
  const data = await r.json()
  if (!r.ok) throw Error(data.error || "Tekrar deneyin")
  return data
}
~~~

## 2. Sohbeti sürdür

ZIP içindeki `zeka/examples/muhit-client.mjs` dosyasını kendi proje klasörüne kopyalayabilirsin. Dosya ek paket istemez. Aynı ekran açıkken tek bir istemciyi koru. İstemci eski isteği iptal eder ve 18 saniyede zaman aşımına uğrar.

~~~js
import {muhit, markers, selectedArea} from "./muhit-client.mjs"

const api = muhit()
const first = await api.analyze({
  city: "Erzincan",
  text: "Kafe mi fırın mı açayım? Üniversiteye yakın olsun. Aylık 25 bin TL."
})
console.log(first.reply, first.question?.options)
// Örnekte kullanıcı Kafe düğmesine bastı. Gerçekte seçilen option.id değerini ilet.
const result = await api.answer("cafe")
if (result.status === "ok") {
  const pins = markers(result)
  const card = selectedArea(result, result.locations[0].id)
  console.log(pins, card.area.reasons, card.rivals, card.offers)
}
~~~

| Sunucudan gelen değer | Uygulamada yapılacak işlem |
| --- | --- |
| `status = clarify` | `reply` sorusunu ve `question.options` içindeki `label` düğmelerini göster. Seçilen `id` ile `api.answer(id)` çağır. Arka arkaya birden fazla soru gelebilir. |
| `status = ok` | Eski işaretleri kaldır, `locations` ve ilan kartlarını çiz. İlk bölgeyi seç. |
| `status = insufficient_data` | Uydurma pin ekleme. `reply` mesajı ve ilçe filtresini kaldırma seçeneği göster. |
| HTTP 400, 413, 415 | JSON içindeki `error` alanını göster. Sırasıyla girdi, boyut ve içerik tipi sorunlarıdır. |
| Ağ sorunu veya HTTP 503 | Yeniden dene düğmesi sun. Önceki şehrin sonuçlarını yeni sorguyla karıştırma. |

Sunucu her isteği bağımsız hesaplar. Mobil istemci son isteği bellekte tutar. Kendi istemcini yazıyorsan seçimden sonra ilk metni ve daha önce verilmiş yanıtları koru. Örneğin `{...oncekiIstek, [yanit.question.field]: secenek.id}` gönder. Serbest bir yeni metin yeni arama başlatır. Kullanıcı adı, telefon, kimlik veya API anahtarı gönderme.

## 3. Harita ve alttan açılan detay kartı

| Veri | Nasıl gösterilecek |
| --- | --- |
| `reply` ve `intent` | Konuşma metni ve algılanan iş kolu, şehir, ilçe, fiyat. `assumedDeal` doğru ise kiralama varsayıldı. |
| `locations[]` | Numaralı araştırma alanları. Seçilene `radiusM` metre yarıçaplı halka çiz. Bir ev ya da kiralık dükkan adresi gibi gösterme. |
| `locations[].name / district / score` | Kart başlığı, ilçe ve 100 üzerinden karar puanı. Yüzde başarı veya kâr anlamı taşımaz. |
| `supply / expectedSupply / evidence` | Seçilen yarıçapta aynı tür kayıt, benzer çevre ortalaması ve bağlam sayıları. `school` okul kaydı, `university` üniversite veya yüksekokul kaydıdır. |
| `gapSignal` | Yalnızca `below_peers` ise benzer yerlerden düşük arz sinyali yaz. `not_established` açık için yeterli kanıt olmadığını belirtir. |
| `reasons[] / opportunities[] / risks[]` | Bölge kartına sırayla Neden, Fırsatlar ve Riskler başlıklarıyla bağla. |
| `selection = property_alternative` | Taşınmaza yakın olduğu için son sıraya alınan alternatif olarak etiketle. |
| `competitors[]` | Önerilen alanlardaki rakip işaretleri. Birden fazla alanla ilişkili olabilir. `locationIds` ile filtrele. |
| `properties[]` | Yakın taşınmazlar. `locationId` ile ilgili alana bağla. `match = approximate` için yaklaşık konum yaz. `bestProperty` aynı listenin ilk elemanıdır, tekrar çizme. |
| `otherProperties[]` | Yalnızca il düzeyinde eşleşme. Ayrı bir listede göster. Alanın içinde işaretleme. |
| `priceType / amountTRY / period / priceTRY / unit` | `auction_estimate` ihale muhammen bedelidir. `year` yıllık tutar, `TRY/month` aylık karşılıktır. `priceTRY` ikinci kez 12’ye bölünmez. |
| `url / expiresAt / risks` | Kaynağa git, son tarih ve taşınmaza özel uyarılar. Kullanıcının sağladığı adaylarda kaynak linki bulunmayabilir. |
| `propertyCheck.note` | İlan yoksa boş durum mesajı. Şehirde hiç boş dükkan olmadığı sonucu çıkarılamaz. |
| `focusSatisfied = false` | Yakınlık tercihi sağlanmadıysa sonuçları alternatif olarak işaretle. |

**Koordinat sırası önemli.** Leaflet ve Flutter LatLng için `[lat, lon]`, React Native için `{latitude: p.lat, longitude: p.lon}`, GeoJSON ve MapLibre için `[lon, lat]`. Tüm uzaklıklar kuş uçuşu metredir. Rakiplerin konumu gösterilir, mağaza adı bu dizinde yoktur.

## 4. İstek alanları ve performans

- `text` zorunlu, 1–600 karakter. `city` il adı veya plaka numarası. İl ayrıca gönderilmezse metinden aranır.
- `district`, `sector`, `deal` (rent veya sale), `budget`, `minArea`, `limit` isteğe bağlıdır. Açıkça gönderilen değerler metnin önüne geçer. Bütçe kira için aylık TL, satış için toplam TL, alan m². `limit` 1–6, varsayılan 3.
- İstek gövdesi en çok 49.152 bayt. İsteyen ekip `candidates` ile aynı ilde en fazla 40 ek kayıt gönderebilir. Şema ZIP içindeki README dosyasındadır.
- İlk yanıt önerilen alanlarda en çok 250 rakip taşır. İl genelini sadece kullanıcı isterse yükleyin. `competitorUrl` ile başlayın, `nextOffset` boş olana kadar `offset` verin. Örnek çağrı `api.cityPage(34, "cafe", 0, 250)`. Tek sayfada en çok 500 nokta. Büyük haritada noktaları gruplayın.
- Şehir listesindeki `listings` sayısı tüm taşınmaz türlerini içerir. Bunu iş koluna uygun ilan sayısı olarak göstermeyin.
- Harita verisi 9 Aralık 2026 kesitidir. Ekrana © OpenStreetMap katkıcıları atfını ve veri tarihini ekleyin. Harita yüklenemediğinde kartlar okunabilsin.

## 5. Ekip kabul denemesi

1. Konya, kafe ve aylık 30 bin TL ile çalıştır. Süresi geçen ihale gösterilmemeli.
2. Erzincan’da “Kafe mi fırın mı?” yaz. Kafe düğmesine dokun. Yeni analizin doğru sektörü kullandığını kontrol et.
3. İstanbul’da “Kadıköy’de hastaneye yakın çiçekçi açacağım” yaz. İlçe ve hastane verisini kontrol et.
4. Konya kafe için aylık üst sınırı 10 bin TL’ye indir. Bütçeyi aşan ihale görünmemeli. Bölge önerileri kalmalı.
