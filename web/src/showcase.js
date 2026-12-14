// Reconstructed product screens. Values belong to the supplied Konya example.
const map =
  '<div class="street"><i>1</i><i>3</i><s></s><s></s><s></s><s></s><s></s></div>'
const cardMap =
  '<div class="sheet mapbox"><b>◈　Bölge haritası</b><small>800 m</small>' +
  map +
  '<div class="legend">● Önerilen bölge　 <u>●</u> Rakip işletme<br>◆ Taşınmaz</div></div>'
function region(name) {
  return '<div class="zone">Haritada seçilen bölge<b>⌖　' + name + '</b></div>'
}
function report(first) {
  const [id, title, district, score, count, expected, points, diff] = first
    ? [
        '01',
        'Selçuklu',
        'Selçuklu',
        '78,2',
        '5',
        '33,7',
        '3 üniversite / yüksekokul kaydı, 9 okul kaydı, 10 park kaydı, 15 banka kaydı',
        '28,7',
      ]
    : [
        '03',
        'Şemsitebrizi',
        'Karatay',
        '63,4',
        '9',
        '17,1',
        '1 üniversite / yüksekokul kaydı, 10 okul kaydı, 9 park kaydı, 24 banka kaydı',
        '8,1',
      ]
  return (
    (first ? '<b>⌁　Detaylı bölge analizleri</b>' : '') +
    '<div class="sheet"><div class="rank">' +
    id +
    '</div><b>' +
    title +
    '</b>' +
    district +
    '<br><br>' +
    (first ? '' : 'Taşınmaza yakın alternatif<br><br>') +
    'Uygunluk puanı　<strong>' +
    score +
    '/100</strong><div class="meter" style="--n:' +
    score.replace(',', '.') +
    '%"></div><div class="metrics"><div>▧<b>' +
    count +
    '</b>800 m içinde rakip</div><div>▥<b>' +
    expected +
    '</b>Beklenen işletme</div></div><h4>Neden burası?</h4>◎　800 m içinde ' +
    points +
    ' var.<br><br>◇　Benzer 24 çevrede kırpılmış ortalama ' +
    expected +
    ' işletme, burada ' +
    count +
    ' kayıt var.<h4>Fırsatlar</h4>✓　Benzer çevrelere göre ' +
    diff +
    ' daha az kayıt var. Yerinde talep araştırmasına değer.<br><br>✓　Okul ve kampüs yakınlığı ders saatlerinde müşteri sağlayabilir.<h4>Riskler</h4>Tatil dönemlerinde öğrenci hareketliliği azalabilir.</div>'
  )
}
const listing =
  '<div class="zone">İlan bedeli<b>20.166,67 TL <sub>TRY/month</sub></b></div><br>Kullanım alanı<b>155 m²</b><br>İlan kaynağı<b>Konya Büyükşehir Belediyesi • ILN02615786</b><br>Son tarih<b>22.12.2026</b>'
const pages = [
  [
    'İş fikri',
    '<strong>✧</strong><h2>Bugün hangi fırsatı keşfedelim?</h2>İş fikrini ve bütçeni anlat. Senin için uygun bölgeleri, rekabeti ve yatırım fırsatlarını inceleyelim.<br><br>Araştırılacak şehir<div class="sheet">⌖　konya</div><b>Örnek sorular</b><div class="sheet"><b>Kafe açmak istiyorum</b>Üniversiteye yakın bölgeleri keşfet.</div><div class="sheet"><b>Yeni bir işletme kuracağım</b>Rekabetin düşük olduğu bölgeleri araştır.</div><div class="sheet"><b>Çiçekçi açmak istiyorum</b></div>',
  ],
  [
    'Önerilen bölgeler',
    '<div class="bubble">Üniversiteye yakın kafe açmak istiyorum. Aylık kiram en fazla 30 bin TL olsun.</div><div class="sheet">Konya için 214 çevreyi karşılaştırdım. İlk inceleme alanı Selçuklu. Benzer 24 çevrede kırpılmış ortalama 33,7 işletme, burada 5 kayıt var. Son sıraya bir taşınmaza yakın alternatif ekledim. Adayların kullanım iznini yerinde teyit edin.</div><b>▥　Önerilen bölgeler</b>3 bölge araştırma için önerildi.' +
      cardMap,
  ],
  ['Bölge haritası', cardMap + region('Selçuklu')],
  ['Selçuklu', report(true)],
  ['Şemsitebrizi', report(false)],
  [
    'Eşleşen taşınmaz',
    region('Şemsitebrizi') +
      '<b>▧　Eşleşen taşınmazlar</b><div class="sheet"><b>Taşınmaz ilanı</b>Sahipata • Sahipata Cd. 164/B<div class="notice">Haritada yaklaşık konum gösterilmektedir.</div>' +
      listing +
      '</div>',
  ],
  [
    'İlan ayrıntıları',
    '<div class="sheet">' +
      listing +
      '<div class="notice">Dikkat edilmesi gerekenler<br>• İhale muhammen bedeli kesin fiyat değildir.<br>• Seçilen faaliyete izin verildiğini ve ruhsat koşullarını doğrulayın.<br>• Yakındaki referans noktası komşu ilçede.<br>• Referans konumu yaklaşık. Kapı konumu doğrulanmadı.</div><div class="bubble">İlanı aç</div></div><b>Detaylı bölge analizleri</b>',
  ],
]
function phone(i) {
  return (
    '<div class="phone"><div class="glass"><div class="status">2:18 <i></i> ◢ ▰</div><div class="mobileTitle"><i></i><div>MUHİT-TİN<sub>Konum analiz asistanı</sub></div>✎</div><div class="page">' +
    pages[i][1] +
    '</div><div class="compose">İş fikrini anlat… <b>↑</b></div></div></div>'
  )
}
export function showcase(devices, demo) {
  devices.innerHTML = [1, 3, 2].map(phone).join('')
  let i = 0
  function display(n) {
    i = (n + pages.length) % pages.length
    demo.querySelector('#sample').innerHTML = phone(i)
    demo.querySelector('.browse strong').textContent =
      i + 1 + ' / 7　' + pages[i][0]
  }
  demo.querySelector('.browse strong').textContent = ''
  demo
    .querySelectorAll('.browse button')
    .forEach((b, k) => (b.onclick = () => display(i + (k ? 1 : -1))))
  demo.addEventListener('keydown', (e) => {
    if (e.key === 'ArrowRight' || e.key === 'ArrowLeft')
      display(i + (e.key === 'ArrowRight' ? 1 : -1))
  })
  return display
}
