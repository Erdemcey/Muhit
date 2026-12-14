# Muhit

Bu Türkçe anlatım sitesinde bir girişimci ve bir aile için konum seçimini ele alan sekiz bölüm bulunur. Şehir, gözlemler ve örnekler temsilidir. Site konum veya kamera erişimi istemez. Harita servisi, kullanıcı hesabı, veri aktarımı ve canlı analiz içermez.

## Sunum

Arşivi açın ve **Muhit.html** dosyasını güncel bir tarayıcıda açın. Bu tek dosya, görselleri, yazı tiplerini ve kodu içerir. Tarayıcı yerel dosyaları engelliyorsa aşağıdaki HTTP seçeneğini kullanın.

Sayfayı kaydırın veya ok tuşlarıyla ilerleyin. Home ve End ilk ve son bölüme gider. Menü üzerinden doğrudan bölüm seçebilirsiniz. Otomatik gezi, menü ve proje bilgisi açıkken bekler. Elle kaydırınca durur. Escape açık pencereyi kapatır veya geziyi durdurur.

## HTTP ile açma ve yayınlama

Derlenmiş sürüm **dist/** klasöründedir. Bu klasörün içeriğini bir statik sunucuya veya GitHub Pages alt dizinine kopyalayabilirsiniz. Yerel önizleme için proje dizininde Python 3 ile aşağıdaki komutu çalıştırın ve http://localhost:3000 adresini açın.

```sh
python3 -m http.server 3000 --directory dist
```

## Geliştirme

Node.js 22.12 veya daha yeni bir LTS sürümü önerilir. Proje klasöründe bağımlılıkları yükleyip geliştirme sunucusunu başlatın.

```sh
npm ci
npm run dev
```

- `npm run build` komutu statik siteyi oluşturur.
- `npm run offline` komutu siteyi yeniden derler ve tek HTML dosyasını yeniler.
- `src/story.js` bölüm metinlerini, `index.html` misyon ve vizyonu ve gezinme yapısını içerir.
- `src/main.js` kaydırma, otomatik gezi, klavye ve pencere davranışını yönetir.
- `src/marks.js` simgeleri ve panoramaların üzerindeki bağlantıları çizer.
- `src/model.js` mahallenin geometrisini, malzemelerini ve aydınlatmasını oluşturur.
- `src/city.js` kamera rotasını, işaretleri ve bölüm bağlantılarını yönetir.
- `src/style.css` tipografiyi ve farklı ekran düzenlerini belirler.

## Görsel kaynaklar ve hareket

Açılışta src/showcase.js içinde yedi ekran bulunur. Finalde 1672 × 941 piksel panorama kullanılır. Aradaki bölümlerde Three.js ile oluşturulmuş tek bir mahalle modeli ve perspektif kamera bulunur. WebGL 2 kullanılamazsa aynı modelden alınan altı adet 1536 × 960 piksel WebP görüntü devreye girer. Kamera veya model değişirse public/sahneler klasöründeki görüntüleri de güncelleyin.

1255 svh yüksekliğindeki sayfanın kaydırılabilir mesafesi 0 ile 7 arasında bir ilerleme değerine çevrilir. requestAnimationFrame, hareket sırasında bu değeri ve arayüzü günceller. Odak noktası, mesafe, yatay ve düşey kamera açıları ara noktalarla hesaplanır. Sahne durduğunda çizim de durur. Hareket azaltma tercihinde kamera doğrudan bölüm kadrajına geçer. Çizim çözünürlüğü ekran boyutuna göre değişir. Piksel oranı 2,25 ve toplam çizim alanı yaklaşık 5,2 milyon piksel ile sınırlıdır. Gerçek kare hızı donanıma bağlıdır.

Three.js, Newsreader ve Manrope lisansları public/lisanslar ve dist/lisanslar klasörlerinde ve tek HTML dosyasının sonunda bulunur.

## Muhit-tin ve mağazalar

src/panels.js içindeki stores nesnesine App Store ve Google Play uygulama adreslerini ekleyin. Boş değerler Yakında olarak gösterilir. Muhit-tin aynı dosyadaki yerel soru kalıplarından yanıt seçer. Mesajlar tarayıcı belleğinde kalır ve sohbet kapatıldığında silinir.
Menünün 09 numaralı maddesi misyonu ve vizyonu açar. Web sürümünün boş sayfası public/web/index.html içindedir.
