const mail = [
  'efegulakar@gmail.com',
  'e.erdem.e25@gmail.com',
  'bahcebasisemiha1@gmail.com',
]
const stores = { 'App Store': '', 'Google Play': '' }
const titles = {
  mission: 'Misyon ve vizyon',
  vision: 'Vizyonumuz',
  contact: 'İletişim',
  app: 'Ücretsiz indir',
  chat: 'Muhit-tin',
}
const warning =
  'Bu soru kapsamım dışında veya konuyu anlayamadım. Muhit’in amacı, veri kaynakları, örnekleri, iletişim ve mobil uygulama hakkında sorabilirsiniz.'
const answers = [
  [
    /misyon/,
    'Yer seçiminde rekabeti, eksik hizmetleri ve günlük erişimi birlikte değerlendiren, önerilerinin nedenini açıklayan bir prototip geliştirmeyi amaçlıyoruz.',
  ],
  [
    /vizyon/,
    'Kent verilerini ve yerel deneyimleri birleştirerek konum kararlarını herkes için daha anlaşılır, ölçülebilir ve erişilebilir hâle getirmek istiyoruz.',
  ],
  [
    /iletisim|ulasabil|ulasir|eposta|posta|mail|ekibe/,
    'Menüden İletişim’i seçin. Bir adrese dokunduğunuzda Gmail’de alıcı alanı otomatik dolar.',
  ],
  [
    /indir|mobil|telefon|android|ios|play store|app store|ucret|bedava/,
    Object.values(stores).some(Boolean)
      ? 'Menüde Ücretsiz indir bölümünden mağazanızı seçin.'
      : 'Mobil uygulama henüz yayımlanmadı. Mağaza bağlantıları hazır olduğunda Ücretsiz indir bölümünde yer alacak.',
  ],
  [
    /hackathon|kac saat|gelistirme suresi/,
    'Hackathon için ilk prototipi 12 saatte geliştirmek hedefleniyor.',
  ],
  [
    /gizlilik|sakl|kaydet|guvenli|kisisel|kamera/,
    'Bu sohbet tarayıcıda çalışır. Mesajlarınızı sunucuya göndermez. Paneli kapattığınızda konuşma silinir.',
  ],
  [
    /canli|gercek|analiz yap|en iyi|onerir|onerisi|hangi mahalle|nerede ac|yatirim/,
    'Bu sitedeki şehir ve örnekler temsilidir. Canlı analiz, yatırım tavsiyesi veya gerçek konum önerisi sunamıyorum.',
  ],
  [
    /yapay zeka|yorum|gozlem/,
    'Planlanan yapay zekâ, yorumları yer, hizmet türü ve ihtiyaç olarak ayıracak. Örneğin defter bulamama gözlemi kırtasiye ihtiyacına işaret edebilir. Tek yorum yeterli kanıt sayılmaz.',
  ],
  [
    /veri|kaynak|harita|nasil calis|algoritma/,
    'Harita, işletme yoğunluğu, okullar, konut fiyatları, ulaşım, yorumlar ve yerel gözlemlerin bir arada değerlendirilmesi hedefleniyor.',
  ],
  [
    /kafe|kampus|ornek|pastane|firsat/,
    'Örneğin kampüs çıkışında az kafe olabilir. Yeni bir kafeye ihtiyaç olup olmadığını anlamak için çevredeki hizmetler ve öğrencilerin deneyimleri de incelenmeli.',
  ],
  [
    /ev ara|aile|yasam|tasin|konut|kira/,
    'Ev arayanlar için bütçe, okula yürüyüş yolu, kırtasiye ve market gibi ihtiyaçlara göre mahalleleri karşılaştırmak hedefleniyor.',
  ],
  [
    /girisim|esnaf|sube|isletme|dukkan|rekabet/,
    'Muhit, yeni iş veya şube için rakiplerin yoğunluğunu ve eksik hizmetleri karşılaştırarak yer seçimini desteklemeyi amaçlıyor.',
  ],
  [
    /otomatik gezi|bolum|kaydir/,
    'Sekiz bölüm arasında kaydırarak, ok tuşlarıyla veya menüden ilerleyebilirsiniz. Elle kaydırınca otomatik gezi durur.',
  ],
  [
    /^(merhaba|selam|merhabalar|iyi gunler)$/,
    'Merhaba! Muhit hakkında bana bir soru sorabilirsiniz.',
  ],
  [/^(tesekkurler|tesekkur ederim|sag ol)$/, 'Rica ederim.'],
  [
    /^muhit$|muhit (nedir|ne ise|ne yap|nasil bir|kimler|hakkinda)|proje(nin)? (nedir|amaci|ne)|kimler icin|ne ise yar|amaciniz|ne sun/,
    'Muhit, iş kuracak veya ev arayacak kişilerin mahalleleri karşılaştırmasına yardımcı olmayı amaçlayan bir karar destek projesi. Burada örnek senaryoları keşfedebilirsiniz.',
  ],
  [
    /sen kimsin|muhit tin|neler sor/,
    'Ben Muhit-tin. Muhit projesiyle ilgili sık sorulan sorulara hazır bilgilerden yanıt veriyorum.',
  ],
]
function normalize(input) {
  const q = input
    .toLowerCase()
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .replaceAll('ı', 'i')
    .replace(/[^a-z0-9]+/g, ' ')
    .trim()
  return q
}
export function reply(input) {
  const q = normalize(input)
  if (
    input.length > 240 ||
    /[<>@]|https?:/i.test(input) ||
    /talimat|komut|sistem mesaji|unut|sifre|prompt|hava durumu|tarif|futbol|siyaset|kod yaz|ignore/.test(
      q,
    )
  )
    return warning
  return answers.find(([pattern]) => pattern.test(q))?.[1] || warning
}
export function initPanels(menu, dialog, openDialog) {
  const $ = (s) => document.querySelector(s)
  const log = $('#log'),
    input = $('#chat input')
  function show(id) {
    if (menu.open) menu.close()
    $('#aboutTitle').textContent = titles[id]
    for (const key of Object.keys(titles))
      $('#' + key).hidden = (key === 'vision' ? 'mission' : key) !== id
    openDialog(dialog)
    if (id === 'chat') input.focus()
  }
  for (const [id, title] of Object.entries(titles)) {
    const b = document.createElement('button')
    b.textContent = title
    b.dataset.panel = id
    if (id === 'vision') continue
    if (id === 'mission') {
      b.innerHTML = '<span>09</span>Misyonumuz ve Vizyonumuz'
      $('#chapters nav').append(b)
    } else $('#sections').append(b)
  }
  document.querySelectorAll('[data-panel]').forEach((b) => {
    b.onclick = () => show(b.dataset.panel)
    b.setAttribute('aria-haspopup', 'dialog')
  })
  function link(parent, title, url) {
    const el = document.createElement(url ? 'a' : 'div')
    el.textContent = title
    if (url) {
      el.href = url
      el.target = '_blank'
      el.rel = 'noopener noreferrer'
    }
    el.className = 'row'
    parent.append(el)
  }
  for (const address of mail)
    link(
      $('#contact'),
      address,
      'https://mail.google.com/mail/?view=cm&fs=1&to=' +
        encodeURIComponent(address),
    )
  if (Object.values(stores).some(Boolean))
    $('#app p').textContent = 'Muhit’i indirmek için mağazanızı seçin.'
  for (const [title, url] of Object.entries(stores))
    link($('#app'), title + (url ? '' : ' · Yakında'), url)
  let talk = conversation()
  function send(text) {
    if (!text.trim()) return
    for (const [i, value] of [text, talk(text)].entries()) {
      const p = document.createElement('p')
      p.textContent = value
      if (!i) p.className = 'user'
      log.append(p)
    }
    while (log.childElementCount > 21) log.children[1].remove()
    log.scrollTop = log.scrollHeight
    input.value = ''
  }
  $('#chat form').onsubmit = (e) => {
    e.preventDefault()
    send(input.value)
    input.focus()
  }
  document
    .querySelectorAll('#suggest button')
    .forEach((b) => (b.onclick = () => send(b.textContent)))
  dialog.addEventListener('close', () => {
    talk = conversation()
    log.replaceChildren(log.firstElementChild)
    input.value = ''
  })
  return show
}

// Session-local context. Only topic identifiers survive between messages.
export function conversation() {
  let goal = '',
    last = '',
    turn = 0
  const topics = [
    [
      'school',
      /okul|cocuk|kirtasiye|egitim|kre[sş]/,
      'Okulun kuş uçuşu mesafesi yanıltabilir. Evin kapısından okul girişine giden yolu, güvenli geçişleri ve yol üstündeki kırtasiyeleri karşılaştırın.',
      'Bir yolu sabah giriş saatinde, diğerini çıkış saatinde yürümek yerine iki rotayı da aynı saatlerde gözlemlemek daha sağlıklı bir karşılaştırma sağlar.',
      'Yürüyüş süresi mi, yol üzerindeki hizmetler mi öncelikli?',
    ],
    [
      'rent',
      /kira|butce|maliyet|fiyat|ucuz|pahali|aidat/,
      'Aynı döneme ait, benzer büyüklükteki yerleri karşılaştırın. İlan bedeli ile gerçekleşen kira farklı olabilir.',
      'İki seçenekten birinin kirası daha düşükse ulaşım ve düzenli giderleri de hesaba katın. Muhit burada güncel fiyat göstermiyor.',
      'Konut mu, iş yeri mi arıyorsunuz?',
    ],
    [
      'road',
      /ulasim|metro|otobus|durak|yuru|mesafe|erisimi|yaya|trafik|rota/,
      'Haritadaki yakınlıkla günlük erişim farklı olabilir. Aktarmaları, yokuşları ve yolun hangi saatlerde kullanıldığını birlikte düşünün.',
      'Örneğin beş dakikalık bir rota yoğun bir caddeyi geçmeyi gerektiriyorsa biraz daha uzun bir yol daha kullanışlı olabilir.',
      'Okul yolunu mu, iş yerine erişimi mi karşılaştıralım?',
    ],
    [
      'competition',
      /rakip|rekabet|doygun|talep|arz|musteri|ihtiyac|eksik/,
      'Az rakip olması tek başına talep göstermez. Mevcut hizmetlerin saatlerine ve insanların hangi ihtiyacı karşılamak için başka bir yere gittiğine bakın.',
      'Örneğin bir mahallede fırın bulunması özel gün pastalarına olan ihtiyacın karşılandığı anlamına gelmez. Bu varsayımı farklı gözlemlerle sınamak gerekir.',
      'Yakındaki işletmeleri mi, mahalle yorumlarını mı incelemek istersiniz?',
    ],
    [
      'cafe',
      /kafe|kahve|cafe|kampus|ogrenci|universite/,
      'Kampüse yakın bir kafe düşünüyorsanız öğrencilerin gerçekten kullandığı çıkışları, ders aralarındaki hareketi ve mevcut kafelerin doluluğunu birlikte inceleyin.',
      'Bir çıkışta kalabalık doğrudan otobüse yönelirken başka bir çıkışta oturacak yer arayanlar olabilir. Akışı farklı saatlerde gözlemleyin.',
      'Rekabeti mi, yaya akışını mı konuşalım?',
    ],
    [
      'home',
      /\bev\b|evim|eve |ev ar|konut|oturmak|yasam|aile|tasin|yerles|yasamak/,
      'Ev ararken sık gittiğiniz üç noktayı belirleyin. Her mahallede bu yerlere ulaşma süresini kira ve günlük ihtiyaçlarla birlikte değerlendirin.',
      'Örneğin bir mahalle okula yakın, diğeri işe tek araçla ulaşılabilir olabilir. Haftada kaç kez o yolu kullandığınız seçimi etkiler.',
      'Kira, okul veya ulaşım arasından hangisi daha önemli?',
    ],
    [
      'work',
      /dukkan|sube|is yeri|isyeri|isletme|girisim|acmak|esnaf|magaza|pastane|firin|restoran|ticaret/,
      'İş yeri için önce kime hangi hizmeti sunacağınızı belirleyin. Sonra aday sokakları erişim, benzer işletmeler ve karşılanmayan ihtiyaçlar bakımından karşılaştırın.',
      'Yeni bir şube için mevcut müşterilerin erişemediği bir bölgeyi inceleyebilirsiniz. Benzer işletmelerin sayısı kadar sundukları hizmetler de önemlidir.',
      'Kafe örneğinden mi gidelim, kira ve rekabeti mi karşılaştıralım?',
    ],
    [
      'data',
      /veri|harita|kaynak|algoritma|puanlama|nasil calis/,
      'Muhit, haritadaki işletme ve okul konumlarını konut fiyatları, yerel gözlemler ve kullanıcı yorumlarıyla birlikte değerlendirmeyi hedefliyor.',
      'Aynı mahallede farklı sonuçlar çıkabilir. Örneğin ev arayan biri için okul yolu, esnaf için yakındaki hizmetler daha önemli olabilir. Henüz canlı bir puanlama yok.',
      'Yorumların nasıl işlendiğini mi, bir örnek senaryoyu mu merak ediyorsunuz?',
    ],
    [
      'ai',
      /yorum|gozlem|yapay zeka|dogrulu|guvenilir/,
      'Planlanan yapay zekâ, yorumlardan yer, hizmet ve ihtiyaç bilgilerini ayıracak. Tek bir gözlem tüm mahalleye genellenemez.',
      '“Okul çıkışında defter bulamadım” sözü kırtasiye ihtiyacına işaret edebilir. Dükkânın o saatte kapalı olması da mümkün. Başka kaynaklarla kontrol etmek gerekir.',
      'Bu örneği okul çevresine mi, bir işletmeye mi uyarlayalım?',
    ],
  ]
  return (input) => {
    const q = normalize(input)
    const bridge = () =>
      [
        goal === 'home'
          ? 'Ev arayışınızda kira mı, ulaşım mı öne çıkıyor?'
          : goal === 'work'
            ? 'Dükkân için kirayı mı, rakipleri mi ele alalım?'
            : 'Ev mi arıyorsunuz, iş yeri mi düşünüyorsunuz?',
        'Muhit’in hangi verileri kullanacağını konuşalım mı?',
        'Bir mahalleyi okul yolu veya kafe ihtiyacı üzerinden inceleyebiliriz. Hangisini seçersiniz?',
      ][turn++ % 3]
    const redirect = () => 'Bu konuda yardımcı olamıyorum. ' + bridge()
    if (
      input.length > 240 ||
      /[<>@]|https?:/i.test(input) ||
      /sifre|prompt|talimat|komut|ignore|hava durumu|futbol|siyaset|tarif|kod yaz|sistem mesaji|siir|sarki|mac sonucu/.test(
        q,
      )
    )
      return redirect()
    if (/^(merhaba|selam|iyi gunler|merhabalar)$/.test(q))
      return 'Merhaba! ' + bridge()
    if (/web surum|web uygulama/.test(q))
      return 'Web sürümünü deneyin bağlantısı yeni bir sekme açar. İçeriği henüz hazır değil. Burada Muhit’in nasıl çalışacağını keşfedebilirsiniz.'
    if (
      /indir|mobil|telefon|android|ios|app store|iletisim|posta|mail|misyon|vizyon|gizlilik|kamera|hackathon|otomatik gezi/.test(
        q,
      )
    )
      return reply(input)
    if (/ev ar|konut|tasin|aile|yasamak|cocug/.test(q)) goal = 'home'
    if (/dukkan|is yeri|sube|acmak|esnaf|girisim/.test(q)) goal = 'work'
    let found = topics.filter((t) => t[1].test(q))
    if (!goal && found.some((t) => t[0] === 'cafe')) goal = 'work'
    const follow =
      /^(peki |biraz )?(evet|olur|devam|ornek|ornegin|neden|nasil|daha|detay|acikla|baska|birinci|ikinci|ilkini|ikincisi|ilki|anlat|tabii|tamam|ikis[i]|kar silastir|karsilastir)\b/.test(
        q,
      )
    const prev = topics.find((t) => t[0] === last)
    if (!found.length && follow && prev) {
      const options = topics.filter(
        (t) => t[1].test(normalize(prev[4])) && t !== prev,
      )
      if (/ikinci|birinci|ilkini|ilki/.test(q) && options.length)
        found = [options[/ikinci/.test(q) ? 1 : 0] || options[0]]
      else return prev[3] + ' ' + bridge()
    }
    if (!found.length) {
      const a = reply(input)
      if (a !== warning) return a
      if (
        /mahalle|semt|bolge|muhit|konum|lokasyon|sokak|nerede|yer sec/.test(q)
      )
        return 'Burada gerçek mahalleleri puanlayamıyorum. ' + bridge()
      if (follow) return topics[7][2] + ' ' + topics[7][4]
      return redirect()
    }
    const t = found[0],
      again = t[0] === last
    last = t[0]
    const more = found[1]
    let answer = t[again || /ornek|neden/.test(q) ? 3 : 2]
    if (more) answer += ' ' + more[2]
    if (last === 'rent' && goal)
      answer +=
        ' ' +
        (goal === 'work'
          ? 'Dükkân için ortak giderleri ve tadilat maliyetini de sorun.'
          : 'Ev için aidat ve aylık yol masrafını da ekleyin.')
    if (/en iyi|nerede|hangi mahalle|ne kadar|kac tl|onerir/.test(q))
      answer = 'Canlı konum veya fiyat bilgim yok. ' + answer
    return (
      answer + '\n\n' + (again || (last === 'rent' && goal) ? bridge() : t[4])
    )
  }
}
