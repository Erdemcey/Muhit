> Arşiv • Bu dosya yalnız /pilot ile /v1 uçlarına aittir. Yeni sürüm için README.md ve Mobil-API.md kullanın.

# MUHİT • Erzincan karar API’si

**Erdem** · veri, algoritma ve API | **Bünyamin** · web | **Semiha** · mobil

**Canlı adres:** https://muhit-erzincan-api.wisefig4096.chatgpt.site

Bu adres zaten yayında. Kendi bilgisayarınızda sunucu açmadan kullanabilirsiniz. Örnek panel aynı adrestedir. GitHub'a yüklemek burada çalışan sürümü kendiliğinden değiştirmez.

## 1. Erdem • yerel kopyayı dene

Windows PowerShell 5.1 içinde deponun kökünde aşağıdaki komutları çalıştır. ZIP dosyasını Windows İndirilenler klasörüne Muhit-Zeka.zip adıyla kaydet. ZIP'in kökü zeka/ klasörüdür. Mevcut .gitkeep dosyası korunur. Başka biri bu klasörde çalıştıysa önce dosyaları karşılaştır.

~~~powershell
Set-Location C:\Hackathon\urban-intelligence
git status
git switch feature/zeka
Expand-Archive -LiteralPath "$HOME\Downloads\Muhit-Zeka.zip" -DestinationPath .
Set-Location .\zeka
node -v
~~~

Node.js 24.2+ kullan. Eski veya eksikse [Node.js](https://nodejs.org/) üzerinden güncel 24.x LTS sürümünü kur ve PowerShell'i yeniden aç. Python, npm install, model anahtarı veya ücretli servis gerekmez.

~~~powershell
node --test tests/api.test.mjs
node scripts/evaluate.mjs
node local.mjs
~~~

http://127.0.0.1:8787 adresini aç. Yerel SQLite verisi sadece kendi bilgisayarındadır. Canlı istemcilerin kullandığı D1 veritabanından ayrıdır. Durdurmak için Ctrl+C. Node sürümüne göre SQLite deneysel uyarısı görebilirsin.

### Git sırası

Mevcut feature/zeka dalını kullan. Yeni dal açma. Değişiklikleri incele. Yerel muhit.sqlite dosyasını asla ekleme. Sadece zeka/ dizinini gönder.

~~~powershell
Set-Location C:\Hackathon\urban-intelligence
git branch --show-current
git status --short
git add -- zeka
git diff --cached --stat
git commit -m "feat(zeka): serve Erzincan analysis and confirmed reports"
git push -u origin feature/zeka
~~~

GitHub PR hedefi integration, kaynak feature/zeka. Aynı şekilde Bünyamin feature/web ve Semiha feature/mobil dallarını integration'a gönderir. Birlikte test sonrası integration → main. Kaynak kod ile canlı adresi kök README'ye ekle. Kod desteği olarak ChatGPT/Codex'i, veride OpenStreetMap'i ve kullanılan teknolojileri belirt. Bu klasör bir API modülüdür, proje kökündeki yarışma README'sinin yerine geçmez.

## 2. Bünyamin ve Semiha • ortak sözleşme

Ana adresin sonuna aşağıdaki yolları ekleyin. GET için anahtar, oturum veya özel başlık gerekmez. POST için Content-Type application/json. examples/client.mjs kopyalanabilir, örnek yanıtlar aynı dizinde. API canlı olduğu için zeka dalının birleşmesini beklemeniz gerekmiyor.

| Yol | İşlev |
| --- | --- |
| GET /health | Servis ve veri tabanı kontrolü |
| GET /v1/dashboard?category=cafe | Tek istekte items, regions, family, categories ve meta |
| GET /v1/regions | Bölge kimlikleri, koordinatlar, en yakın noktalar, sayılar |
| GET /v1/points?zone=2 | Başbağlar çevresindeki kayıtlar ve distanceM |
| GET /v1/opportunities?category=stationery&extra=1 | Her bölgeye bir hayali rakip ekler, kayıt yapmaz. extra 0–10 |
| GET /v1/family | Aileler için erişim puanı |
| GET /v1/family?budget=18000 | Sadece doğrulanmış ve bütçeye uyan kira kaydı olan yerler |
| GET /v1/snapshot | İşlenmiş OSM verisi, yarıçap ve tarih |
| POST /v1/interpret | Türkçe metinden kategori ve ihtiyaç niyeti çıkarır |
| POST /v1/reports | Kişi onayladıktan sonra demo bildirimini kaydeder |

Bölge numaraları 0 Yalnızbağ Kampüsü, 1 Erzincan Merkez, 2 Başbağlar, 3 Cumhuriyet, 4 Barbaros. Konum alanları lat ve lon. Leaflet [lat,lon] kullanır. GeoJSON [lon,lat] kullanır. Kategori anahtarları stationery, cafe, pastry. Eski tarayıcı prototipindeki sayısal kategori anahtarlarını ve M1 aktarım kodlarını artık kullanmayın. Sıralama değişebilir. Bölgeyi dizi sırasıyla değil zone/id ile eşleyin.

### Bünyamin • web

~~~js
const API = 'https://muhit-erzincan-api.wisefig4096.chatgpt.site'
const res = await fetch(API + '/v1/dashboard?category=cafe')
if (!res.ok) throw new Error('Analiz yüklenemedi')
const {items, regions, meta} = await res.json()
console.table(items.map(x => [x.name, x.score ?? 'Veri yetersiz', x.oneMoreScore]))
~~~

Kartın başlığını name, ana puanı score, simülasyonu oneMoreScore ve gerekçeyi reasons üzerinden al. score null ise puan çizme. Harita merkezi için lat/lon, daire için meta.radiusM kullan. Tıklayınca /v1/points?zone=... çağır. İsimleri güvenli metin olarak çiz. Gerekçeleri ve warnings listesini göster. UI üzerinden puanı tekrar hesaplama. Harita altında © OpenStreetMap contributors ifadesini https://www.openstreetmap.org/copyright adresine bağla.

Web'de görünür sekme açıkken 15 saniyede bir yenile veya kullanıcıya yenile düğmesi koy. Devam eden istekleri üst üste bindirme. Son başarılı sonucu sakla, internet kesilince “son alınan veri” de. Yerel örnek JSON dosyaları yedektir, canlı sonuç etiketi koyma.

### Semiha • mobil

1. GET /v1/regions çağrısı ile bölge seçtir. Gerçek GPS veya kişisel bilgiye gerek yok.
2. Kullanıcı gözlemini yazınca POST /v1/interpret çağır. Her tuşta istek atma.
3. canSuggestNeed true ise öneri göster. category null ise kullanıcıya seçtir. intent not_need ise otomatik bildirim yapma.
4. Kullanıcı açıkça onaylayınca POST /v1/reports çağır. Ham metni ikinci isteğe ekleme. Sonra gelen item ile puanı güncelle.
5. Uygulama kurulumu başına bir rastgele UUID v4 oluştur, cihazda sakla. Tarayıcı örneği HTTPS üzerinde çalışır. React Native/Expo kullanıyorsan Expo Crypto randomUUID ve AsyncStorage karşılığını kullan. Kullanıcı kimliği, telefon veya konum ekleme.

~~~js
import {interpret,report,browserClientId} from './client.mjs'
const analysis = await interpret('Ders çalışmak için kafe lazım')
console.log(analysis)
// Yalnızca kullanıcı onay düğmesine bastığında çağırın.
async function onConfirm(selectedZone, selectedCategory) {
  const result = await report({zone:Number(selectedZone),category:selectedCategory,
    clientId:browserClientId(),confirmed:true})
  return result.item
}
~~~

Ham istek gövdeleri aşağıdadır. Örnekteki UUID'yi gerçek cihazlarda sabit kullanma.

~~~json
{"text":"Kampüste fotokopi lazım"}
~~~
~~~json
{"zone":2,"category":"cafe","clientId":"107fed2e-5b6d-46b2-bbed-ba1bd538a69d","confirmed":true}
~~~

201 accepted yeni kayıt, 200 duplicate önceden gönderilmiş, 400 alan hatası, 413 büyük gövde, 415 JSON bekleniyor, 429 aynı konu için sınır, 503 veri servisi erişilemedi. Canlı sürüm herkese açıktır. Kimlik doğrulaması yok. İstemci kimliği değiştirilebilir. Bu nedenle bağımsız kullanıcı sayısı ve doğrulanmış talep iddiasında bulunma.

## 3. Erdem • hesap nasıl işliyor?

1. data/snapshot.json, 14 Aralık 2026'da indirilen üç küçük OpenStreetMap kesitinden türetildi. Dosya 100 tekil kayıt içerir. Bölge başına 800 m içindeki nokta sayıları 1, 75, 17, 12 ve 14. Örtüşme nedeniyle toplamları tekil nokta sayısını aşar. Bu veriler canlı işletme sicili değildir. Merkezler yaklaşık pilot referans noktalarıdır, resmî mahalle sınırları değildir.
2. scripts/import.mjs, type/id ile tekrarları kaldırır. Nokta dışındaki geometriler için sınır kutusu merkezi kullanır. Aynı ad ve türde 45 m içindeki tekrarları birleştirir. Kırtasiye ve fotokopiciyi beraber, pastane ve tatlıcıyı beraber sayar. Fırınlar ayrı görünür. OSM etiketleri ve adresler eksik veya hatalı olabilir.
3. src/geo.mjs, Haversine formülüyle kuş uçuşu mesafeyi hesaplar. Ulaşım süresi çıkarılmaz. Beşten az kayıtlı bölgede score null. Kapsam değeri yalnızca kayıt sayısına dayanan gösterge. İstatistiksel güven değildir.
4. src/engine.mjs, her okul için 1 − metre/1600 ağırlığını toplar (S). Üniversite için yalnız en yakına aynı hesabı uygular (U). Yoksa katkı sıfır. D = 1 − exp(−(aS + bU)). Kırtasiye için (a,b)=(0.25,0.50), kafe için (0.10,0.70), pastane için (0.20,0.10). Eğitim kurumu yakınlığı talebin dolaylı göstergesidir. Gerçek müşteri sayısı bilinmiyor.
5. Fırsat puanı = round(85 × D × 3 / (3 + kayıtlı rakip + ek rakip) + 3 × min(5, bildirim)). Her onaylı demo bildirimi en çok 3 puan ekler. Ağırlıklar prototip varsayımıdır. Aynı kategoride bölgeleri karşılaştırın. Puan olasılık, satış, gelir veya yatırım getirisi değildir. Az haritalanmış bölgeler olduğundan iyi görünebilir.
6. Aile erişimi için 50 okul, 25 kırtasiye ve 25 market ağırlığı kullanılır. Her biri max(0,1−mesafe/1000) ile çarpılır. Haritada bilinmeyen hizmet katkı vermez. Üçü de bilinmiyorsa score null. data/rents.json kasıtlı olarak boş. Bütçe girildiğinde buna bağlı olarak items boş, unknownRent dolu döner. İzinli, doğrulanmış veri edinirsen bölge kimliğine göre monthlyTRY (sayı), source ve date alanlarıyla doldur. Sahte kira ekleme.
7. src/nlp.mjs, 72 örnekten 3–5 karakterlik parçalar ile TF-IDF vektörleri üretir. Kosinüs benzerliğinde en yakın örneğin etiketini seçer. Benzerlik düşükse veya birden fazla konu varsa insan kararı ister. İhtiyaç niyeti için Türkçe kurallar kullanır. similarity olasılık değildir. Bu bir LLM değildir. Sunumda 20 ekip içi örnek üzerinde 19 kategori eşleşmesi ve 1 belirsiz sonuç olduğunu söyleyebilirsin. Bu küçük sentetik test gerçek dünyada başarı ölçümü değildir.
8. src/storage.mjs, D1 üzerinde cihaz + bölge + kategori özetini, bölgeyi, kategoriyi ve zamanı tutar. Ham metin uygulama veri tabanına kaydedilmez. 24 saat sonra sayımdan düşer, bir sonraki bildirim işleminde eski kayıtlar temizlenir. Her bölge/kategori çifti için en fazla 5 kayıt. İstemciler arası anlık yayın yok, veri yeniden okunur.

## 4. Veri yenileme ve yayın

Mevcut API çevrimiçi harita servisine her istekte gitmez. Bu sayede veri sağlayıcısındaki bir kesinti demoyu durdurmaz. Sürekli Google Maps yorum çekme, emlak ilanı tarama veya gelir tahmini eklenmedi. İzinli geri bildirimleri /v1/interpret ile işleyin.

1. [Overpass Turbo](https://overpass-turbo.eu/) üzerinde data/erzincan.ql sorgusunu aç. Çıktıyı ham OSM JSON olarak dışa aktar. GeoJSON seçme. zeka/ altında node scripts/import.mjs export.json çalıştır. Alternatif olarak kullanıma izin veren bir Overpass adresiyle node scripts/refresh.mjs https://SUNUCU/api/interpreter çalıştır. Tek istek yapar, otomatik tekrarlamaz. Bu araç çalışan API'den bağımsızdır. İlk veri indirmesinde Overpass yanıt vermedi, uygulama hazır OSM kesitini kullanıyor.
2. Değişen kayıtları ve eksik bölgeleri kontrol et. Git diff ile sayı düşüşlerini incele. İçe aktarma sırasında temel kapsam kontrolü vardır. Tamlık garantisi yoktur. Gerekirse son geçerli yedeği koru.
3. node --test tests/api.test.mjs ve node local.mjs çalıştır. Yerel testten sonra canlı hizmetin kaynakları da güncellenerek yeniden yayımlanmalıdır. Bu sohbette yayımlanan adres ile deponuz arasında otomatik senkronizasyon kurulmamıştır.
4. Kendi Cloudflare hesabında ayrı bir adres istiyorsan aşağıdaki isteğe bağlı yol kullanılabilir. Mevcut adres için bunları çalıştırmana gerek yok. Yeni veri tabanı boş başlar. Ücretsiz planın istek ve D1 kotaları geçerlidir.

~~~powershell
Set-Location C:\Hackathon\urban-intelligence\zeka
npx.cmd wrangler@4 login
npx.cmd wrangler@4 d1 create muhit-zeka-db
Copy-Item wrangler.example.json wrangler.json
notepad.exe wrangler.json
~~~

D1_ID_BURAYA alanına komutun döndürdüğü database_id değerini yaz ve kaydet. Aşağıdaki ilk komut yalnız yeni ve boş D1 veritabanına bir defa uygulanır. Sonraki yayınlarda sadece deploy çalıştır.

~~~powershell
npx.cmd wrangler@4 d1 execute muhit-zeka-db --remote --file=./schema.sql --config wrangler.json
npx.cmd wrangler@4 deploy --config wrangler.json
~~~

Yeni adresin /health yanıtını doğrula, examples/client.mjs içindeki API değerini ve iki uygulamanın ayarını güncelle. Anahtarları hiçbir zaman depoya koyma. [D1 kurulum](https://developers.cloudflare.com/d1/get-started/) · [Workers sınırları](https://developers.cloudflare.com/workers/platform/limits/).

## 5. Kaynak ve lisans

Harita verisi © OpenStreetMap contributors, Open Database License 1.0. İşlenmiş veri data/snapshot.json ve GET /v1/snapshot yolunda ODbL 1.0 ile sunulur. [Atıf](https://www.openstreetmap.org/copyright) · [ODbL](https://opendatacommons.org/licenses/odbl/1-0/). Bu lisans veri tabanına ilişkindir. Kullanılan araçlar Node.js, SQLite, JavaScript ES modülleri, Cloudflare Workers/D1, ChatGPT Sites ve ChatGPT/Codex kod desteği. Kaynak saat ve koordinat ayrıntıları snapshot içindedir.
