# MUHİT 4.1

Analiz isteğinde radiusM değeri 400, 800 (varsayılan) veya 1500 metredir. 400 ve 1500 için çevre sayımları ve karşılaştırma verisi data/v4/radii.json içinde hazırdır. Yeniden üretim için build-access.py ile aynı ulaşım dosyalarını kullanarak zeka dizininden python scripts/v4/radii.py YOL_DIZINI çalıştırın. NumPy, SciPy, scikit-learn, pyshp ve Shapely gerekir. 800 m eski dizini kullanır. Rakip baskısı ve erişim puanı seçilen mesafeyle sınırlıdır.

[Canlı uygulama](https://muhit-erzincan-api.wisefig4096.chatgpt.site/) · [Yeni mobil sözleşme](Mobil-API.md)

Bu ZIP yalnız zeka/ klasörüne aittir. Var olan kodun varsa ayrı klasöre açıp karşılaştır. Node 24.2 veya daha yeni bir sürümde zeka klasöründen çalıştır.

~~~powershell
node --test tests/api.test.mjs tests/advisor.test.mjs tests/v4.test.mjs
node local.mjs
~~~

Yerel test adresi http://127.0.0.1:8787/ . Mobil uygulamanın kullandığı canlı adres ayrı yayımlanır. GitHub'a dosya eklemek canlı sunucuyu değiştirmez.

## Değişen yöntem

Eski harita ve ihale dosyaları saklanır. data/v4/context.json eski nokta kimlikleri üzerinde 786 aynı tür, ad ve 20 m yakınlık eşleşmesini bastırır. Birbirine yakın iki ayrı işletme birleşebilir. 22.161 ek nokta ile 214.782 harita kaydı kullanılır. 800 m sayımları ve 24 komşulu referans yeniden hesaplandı. Anaokulunda karşılaştırmadan anaokulu sayısı çıkarıldı. 300 ve 1500 m rakip baskısı, 120 m kümelenmesi, ilçe yoğunluğu ve ulaşım sinyalleri eklenir. Rakip yoğunluğu doğrudan talep ölçmez.

| Profil | Çevre | Açık | Rekabet avantajı | Erişim | İlçe yoğunluğu | Tamamlayıcılar | Şube |
|---|---:|---:|---:|---:|---:|---:|---:|
| Girişim |36|22|15|14|6|7|0|
| Esnaf |32|17|12|16|6|17|0|
| Şube |30|16|12|14|7|6|15|
| Planlama |26|36|14|12|9|3|0|
| Aile |80|0|0|20|0|0|0|

Ağırlıklar tasarım tercihleridir. Komşuluk yoğunluğuna göre kapsam çarpanı uygulanır. factors ağırlıklı katkıları gösterir. Şube koordinatı gönderilmezse şube etkisi için rekabet avantajı kullanılır. Emlak filtreleri ayrı uygulanır. 37 kayıt beş ildeki tarihli kamu ihaleleridir. İzinli özel adaylar isteğe özeldir. Ücretli yapay zekâ veya veri API çağrısı gerekmez. Altlık harita görselleri için çevrimiçi OSM, servis için barındırma gerekir. Kesintisiz hizmet taahhüdü yoktur.

## Veri hazırlama

Hazır veriler pakettedir. scripts/v4/context.py sabit v3 indeksi, Geofabrik SHP, g1 sınırları ve TÜBİTAK bilim merkezleri sayfasının centers-new.html adlı 14 Aralık kopyasını bekler. Yeni tarih için SHA ve bilim merkezi eşleşmelerini yeniden doğrula. build-access.py aynı tarihli yollar, trafik ve ulaşım SHP katmanlarını işler. build-stats.mjs nüfus toplamlarını doğrular. Kaynaklar data/v4 içindeki ilgili dosyalarda ve /v4/sources altında. OSM türevi veriler © OpenStreetMap katkıcıları, ODbL 1.0. geoBoundaries 2021 ADM1 CC BY-SA 2.0, ADM2 ODbL. Leaflet lisansı src/leaflet.mjs içinde. 19 davranış testi saha doğruluğu veya gelir garantisi sağlamaz.

## Önceki v3 sürümünün teknik arşivi

Aşağıdaki eski puan ve veri kapsamı yalnızca geriye dönük karşılaştırma içindir.

# MUHİT v3 · Erdem’in backend ve karar motoru

[Canlı asistan](https://muhit-erzincan-api.wisefig4096.chatgpt.site/) · [Canlı yanıt](https://muhit-erzincan-api.wisefig4096.chatgpt.site/v3/example) · [Semiha ve Bünyamin’in bağlantı kılavuzu](Mobil-API.md)

## Hemen dene

Telefonundan canlı asistanı aç. Konya örneği otomatik çalışır. Çaybaşı kartına dokun, ardından taşınmaz bölümünde **Haritada gör** düğmesine bas. Bir de Erzincan için “Üniversiteye yakın kafe açmak istiyorum. Aylık kira bütçem 25 bin TL.” yaz. Her iki örnekte de aynı algoritma çalışır. Sonuç ve taşınmaz sayısı değişir.

- **Erdem** bu klasörün sahibidir. Yeni API `src/api.mjs` içindeki `POST /v3/analyze` yoludur. `src/intent.mjs` metni, `src/advisor.mjs` kararları, `src/chat.mjs` telefon uyumlu örnek ekranı yönetir.
- **Semiha ve Bünyamin** sadece canlı URL’ye JSON gönderir. `examples/muhit-client.mjs` ortak istemciyi ve harita dönüşümlerini içerir. Yeni sohbet için bir istemci oluşturun.
- Depodaki eski `/v1` pilot ve `/v2` tek nokta, emlak karşılaştırma uçları korunur. Şehirler `GET /v2/cities` ile alınır. Sohbet için `/v3` kullanın. Eski pilotun dokümanı V1-ARSIV.md içindedir.

## Windows PowerShell 5.1 ile ZIP’i ekle

İnternette yayımlanmış sürümü kullanmak için kurulum gerekmez. Kendi dalında düzenlemek istersen ZIP’i İndirilenler’e kaydet. Aşağıdaki komutlar `zeka` klasöründe sadece başlangıçtaki .gitkeep bulunuyorsa kullanılabilir. Daha önce dosya eklediysen ZIP’i ayrı bir klasöre açıp değişiklikleri karşılaştır. `-Force` ile çalışmalarının üzerine yazma.

~~~powershell
Set-Location C:\Hackathon\urban-intelligence
git status
git switch feature/zeka
Expand-Archive -LiteralPath "$HOME\Downloads\Muhit-Zeka-v4.zip" -DestinationPath .
Set-Location .\zeka
node --version
node --test tests/api.test.mjs tests/advisor.test.mjs
node examples/live-test.mjs
node local.mjs
~~~

Node.js 24.2+ kullan. Windows’ta node bulunamazsa [Node.js](https://nodejs.org/) üzerinden 24.x LTS kurup terminali yeniden aç. Harici npm paketine gerek yok. [Yerel adresi](http://127.0.0.1:8787/) kendi bilgisayarında aç. Sunucuyu durdurmak için Ctrl+C. Sadece test için yerel SQLite dosyası oluşturulur. Mobilde localhost yazarsan telefon kendi içindeki sunucuya bağlanmaya çalışır. Ekip canlı adresi kullanmalı.

İçeriği inceledikten sonra deponun kökünde aşağıdaki komutlarla yalnızca kendi dalını gönderebilirsin.

~~~powershell
Set-Location C:\Hackathon\urban-intelligence
git add -- zeka
git diff --cached --stat
git commit -m "feat: add Turkish location advisor and mobile API"
git push origin feature/zeka
~~~

Bu paket GitHub geçmişi içermez. GitHub’a göndermek, yayımlanmış kopyayı otomatik güncellemez. Yayındaki uygulama aynı kaynaklarla hazırlanmış ayrı bir dağıtımdır. D1 yalnızca eski pilot bildirimlerine hizmet verir. v3 analizleri veritabanına sohbet, kimlik veya aday kaydetmez.

### PowerShell ile tek istek

~~~powershell
$uri = "https://muhit-erzincan-api.wisefig4096.chatgpt.site/v3/analyze"
$payload = @{ city = "Konya"; text = "Kafe açacağım. Aylık en fazla 30 bin TL." } | ConvertTo-Json
$sonuc = Invoke-RestMethod -Uri $uri -Method Post -ContentType "application/json; charset=utf-8" -Body ([System.Text.Encoding]::UTF8.GetBytes($payload))
$sonuc.reply
$sonuc.locations | Format-Table name,district,score,supply,expectedSupply
$sonuc.properties | Format-Table address,priceTRY,areaM2,precision,locationId
~~~

## Nasıl hesaplanıyor?

1. **Metni anla.** Türkçe harfleri ve ekleri normalleştir. 23 sektörün eş anlamlıları, iş kurma ifadeleri, olumsuzluk, şehir ve ilçe üzerinden sınıflandır. Belirsiz kelimeler için karakter ikilileriyle TF-IDF kosinüs benzerliğinden seçenek üret. İş kolu veya bütçenin dönemi belirsizse kullanıcıya sor. Sayısal fiyatları ve m² sınırını algıla. Birden çok para tutarı varsa ayrıştırıcı en büyüğünü alır. Karmaşık isteklerde bütçeyi ve işlem türünü ayrı alanlarla doğrula. Türkçe serbest metin sınırlı söz varlığıyla işlenir.
2. **Aday üret.** Türkiye OSM katmanlarındaki noktaları ve alanların sınırlayıcı kutu merkezlerini sınıflandır. Aynı kategori ve aynı yuvarlanmış konumdaki kopyaları çıkar. Yerleşim merkezleri ve yoğun kümelerden yararlan. En az 6 çevre kaydı ve üç tür içeren 7.501 araştırma alanı oluştur. Bunlar resmî mahalle sınırları değildir. Etiket en yakın yerleşimden gelebilir. 91 alanda ilçe eşleştirmesi yoktur, bunlar ilçe filtresiyle dönmez.
3. **Örüntü öğren.** Seçilen kuş uçuşu çevresinde okul, üniversite, park, anaokulu, banka, hastane, oyun alanı, AVM ve kütüphane sayılarına log(1+x) ve ölçekleme uygula. scikit-learn k en yakın komşu modeliyle diğer illerde en benzer 24 çevreyi bul. Her sektörün rakip sayılarından en küçük bir ve en büyük iki değeri çıkarıp ortalamayı al. Bu rakam karşılaştırma değeridir. Ölçülmüş müşteri veya satış yoktur. kNN önceden hesaplanır, sorgu anında model dosyası veya ücretli LLM çağrısı gerekmez.
4. **Sırala.** X mevcut işletme sayısı, E benzer yerlerin kırpılmış ortalaması. Arz açığı bileşeni `G = max(0,E-X)/(1+E)`. Belirgin sinyal etiketi için E en az 1 ve X’ten büyük olmalı. Çevre uyumu U sektörün ilişkili tesis sayıları üzerinden doygunluk ve önem ağırlığıyla hesaplanır. Varsa yakınlık tercihi U’nun %47’sini belirler. Toplam çevre kaydı N için `C = 0.55 + 0.45 × min(1, ln(1+N)/ln(42))`. Puan `100 × C × (0.50 × U + 0.35 × G + 0.15 / (1+X))`. Bunlar prototip ağırlıklarıdır, kârlılık verisiyle eğitilmedi.
5. **Çeşitlendir.** Yakınlık koşulunu sağlayan yerler varsa önce onlarla çalış. Uygun çevre yoksa alternatifi açıkça belirt. Sıralı adaylardan merkezleri en az 900 m ayrı olanları seç. Varsayılan sonuç sayısı üçtür. İlk bölge korunur. Uygun taşınmazın bulunduğu çevre kısa listeye girmemişse son sırada ayrıca `property_alternative` etiketiyle yer alabilir. Bu işlem sezgisel bir seçimdir, tüm kombinasyonlarda küresel optimum garantisi yoktur.
6. **Emlak eşleştir.** Süre, plaka, işlem türü, faaliyet türü, ilçe, bütçe, alan ve konum hassasiyeti kısıtlarını uygula. Yıllık fiyatı 12’ye böl. Mülk ile seçilen çevre merkezi arasındaki mesafe seçilen yarıçapı aşmıyorsa ve konum bina, sokak veya kompleks seviyesindeyse yakın aday olarak sun. Bu mesafe mülkten her okula olan mesafe değildir. Mülk puanı %70 bölge, %20 bütçeden kalan oran ve %10 alan puanıdır. Alan katkısı 100 m²’de doyar. Bilinmeyen alan veya bütçe bileşeni 50 kabul edilir. Bilinmeyen alan asgari m² koşulunu geçemez. Farklı amaçlı konut ve bürolar genel dükkan sayılmaz. Otel için envanterde uygun tür yoktur.
7. **Açıkla.** Sayımlara ve koşullara bağlı Türkçe şablonlar neden, fırsat ve riskleri üretir. Örneğin öğrenciye yönelik işletmelerde okul tatillerinin etkisini belirtir. Üretken sohbet modeli, satış tahmini veya otomatik harita yorumu taraması yoktur.

Kamuya açık uç anahtarsızdır. Sağlayıcıdan erişim anahtarı, kişisel bilgi veya erişim izni olmayan ilan içeriği göndermeyin. Harita görselleri internet bağlantısı kullanır. Karar puanları sabit veri kesitinden üretilir.

## Gerçek taşınmaz kapsamı

14 Aralık 2026 tarihinde dört ilden 25 kamu ihalesi kalemi derlendi. 16 mesken, 6 büro, 1 dükkan, 1 dükkan/ofis ve 1 lokanta var. Son üç kalem sektör ve koşullar uygunsa değerlendirilebilir. Avanos kaydı ilçe seviyesinde olduğundan yalnızca diğer adaylar listesinde gösterilebilir. Erzincan’daki bürolar kafe için kullanılabilir dükkan olarak değerlendirilmez. Türkiye çapında sürekli güncellenen ilan ağı bağlı değildir. Son tarihi geçenler otomatik elenir, iptal ve düzeltmeler anlık izlenmez.

Kaynak bağlantısı ve tarih her kayıtta saklanır. [Konya](https://www.yenikonya.com.tr/resmi_ilanlar/konya_buyuksehir_belediye_baskanligindan-1989575) · [Erzincan](https://erzincan.bel.tr/ihaleler/tc-erzincan-il-ozel-idaresi-il-encumeni-baskanligindan-ilan/508) · [Avanos](https://www.avanos.bel.tr/duyurular/tasinmazlarin-kiraya-verilmesi-ihale-ilani-255) · [Nallıhan](https://www.ankaramasasi.com.tr/ilan/nallihan-belediye-baskanligindan-duyurulur)

Konya örneği 18 numaralı 155 m² dükkandır. 242.000 TL yıllık muhammen bedel, yaklaşık 20.166,67 TL aylık karşılık. Teklif sonunda fiyat değişebilir. Başvuru sonu 22 Aralık 2026 saat 11.00 Türkiye saatidir. Adres ilanda yer alır, haritadaki işaret sokak referansıdır. Faaliyet uygunluğu, ruhsat ve ek masraflar teyit edilmelidir.

## Yeni ilanları değerlendirme

- **Elle giriş** için [karşılaştırma sayfasında](https://muhit-erzincan-api.wisefig4096.chatgpt.site/map) “Haritada kendi adaylarımı karşılaştır” bölümünü aç. Bu sayfa v2 karşılaştırması yapar.
- **Sohbete özel eşleştirme** için v3 isteğine `candidates` dizisi ekle. Aynı ilde en fazla 40 aktif satır. Kayıtlar diğer kullanıcılara yayılmaz. `priceType = supplied` kullanıcının getirdiği doğrulanmamış veridir. `inputIndex` gönderilen dizideki sıfır tabanlı sıradır. Başlık, bağlantı ve görseli kendi tarafında güvenilir kaynakla eşleştir.
- **Sunucu tarafında dosya veya HTTPS** için `scripts/analyze-feed.mjs` aynı motoru yerelde çalıştırır. Bu aracı yalnızca izinli, aşağıdaki şemaya dönüştürülmüş JSON ile kullan. Bir JSON dizisi veya `{"items":[...]}` bekler. Uzak kaynak için `MUHIT_FEED_URL` ve gerekiyorsa `MUHIT_FEED_TOKEN` sunucu ortamından okunur. Kimlik bilgilerini mobil uygulamaya veya Git’e yazma. Bu araç canlı sunucudaki veri tabanını güncellemez.

| Alan | Biçim |
| --- | --- |
| id, city, district | Benzersiz harf, sayı, alt çizgi veya tire içeren kimlik, sayısal plaka, varsa resmî ilçe |
| kind, deal, period | shop, shop_office, restaurant, office veya home. rent için month ya da year, sale için total |
| amountTRY, areaM2 | Pozitif sayısal bedel ve varsa m² |
| lat, lon, precision | Sayısal koordinat. exact, street, complex, approximate, neighborhood veya district |
| expiresAt | Saat dilimi içeren ISO 8601 son geçerlilik tarihi |

~~~powershell
node scripts/analyze-feed.mjs Erzincan "Kafe, aylık 25 bin TL" examples/candidates-test.json
~~~

Bu dosya açıkça işaretli **sentetik bir şema testidir**. Canlı envantere yüklenmez. İlan sağlayıcısı henüz seçilmedi. Farklı bir sağlayıcının JSON alanlarını önce bu şemaya dönüştürmek gerekir.

## Veri hazırlama ve lisans

Çalıştırmak için ZIP’teki hazır `data/areas.json` yeterli. [Çevre indeksini indir](https://muhit-erzincan-api.wisefig4096.chatgpt.site/v3/index). Alan satırı enlem, boylam, yer etiketi, ilçe sıra numarası ve base64 sayımları içerir. İlk 32 bayt sektör/tesis sayılarıdır, her biri 255 ile sınırlıdır. Ardından küçük sonlu 16 bit beklenen değerlerin on katı gelir. Sektör koordinatları 1e-5 derece çözünürlükle üçer bayt enlem ve boylam olarak saklanır.

- [OpenStreetMap katkıcıları](https://www.openstreetmap.org/copyright), [Geofabrik Türkiye](https://download.geofabrik.de/europe/turkey.html), 9 Aralık 2026 veri kesiti. OSM türevi dizin [ODbL 1.0](https://opendatacommons.org/licenses/odbl/1-0/) kapsamındadır. 193.407 kayıt 32 türü kapsar. Eksik, tekrar eden veya kapanmış kayıt olabilir. Nokta ile poligon aynı yerin farklı kayıtları olabilir.
- [geoBoundaries](https://www.geoboundaries.org/) TUR ADM1 ve ADM2, 2021 sınırları. ADM1 [CC BY-SA 2.0](https://creativecommons.org/licenses/by-sa/2.0/), ADM2 ODbL 1.0. Veri bağlantıları ve kaynak bilgileri data/adm1-source.json ve data/adm2-source.json içindedir. [Türkiye API](https://turkiyeapi.dev/) il ve ilçe kataloğu. Leaflet BSD-2-Clause lisansı kaynak kodunda korunmuştur.
- Yenilemek istersen Geofabrik SHP paketinden gis_osm_pois_free_1, gis_osm_pois_a_free_1 ve gis_osm_places_free_1 dosya gruplarını aynı klasöre çıkar. Her iki ADM dosyasının simplifiedGeometryGeoJSON adresindeki veriyi aynı klasöre g1 ve g2 olarak kaydet. Aşağıda gerçek veri gününü kullan. v2 için ayrı index-poi.py betiği vardır. Yenileme sonrası ekrandaki veri tarihini, örnekleri ve koşulları yeniden kontrol et.

~~~powershell
python -m pip install pyshp scipy numpy scikit-learn "shapely>=2"
python scripts/build-v3.py C:\Hackathon\hamveri 2026-12-09
~~~

Çalışan sürümü yeniden üretirken önce testleri çalıştır. 14 otomatik test kapsamı davranış ve entegrasyondur. Model başarısını ölçen saha doğrulaması yapılmadı.
