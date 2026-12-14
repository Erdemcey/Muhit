export const mapHtml=String.raw`<!doctype html>
<html lang="tr"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Muhit · Türkiye taşınmaz analizi</title>
<link href="/leaflet.css" rel="stylesheet"><script src="/leaflet.js"></script>
<style>
*{box-sizing:border-box}body{margin:0;background:#f1f5f5;color:#112f37;font:16px/1.45 system-ui,sans-serif}header{background:#fff;border-bottom:1px solid #dbe4e3}main,nav{width:min(1370px,94%);margin:auto}nav,.row,.toolbar{display:flex;align-items:center;gap:12px;flex-wrap:wrap}nav{padding:14px 0}nav b{display:flex;align-items:center;gap:9px;letter-spacing:1px;font-size:21px;margin-right:auto}a{color:#006554;text-underline-offset:3px}nav a{font-size:15px;text-decoration:none;font-weight:600}main{padding:22px 0}h1,h2,h3,p{margin:0}h1{font-size:clamp(25px,3vw,34px);letter-spacing:-.04em}h2{font-size:20px;letter-spacing:-.02em}p{color:#4b6367;margin:5px 0 10px}.row{justify-content:space-between}small,.note{font-size:14px;color:#4b6569}form,section,article,details{background:white;border:1px solid #d6e2e1;padding:16px;border-radius:15px}form{margin:16px 0;align-items:end!important;gap:10px!important}label{display:grid;gap:5px;flex:1;min-width:118px;font-size:14px;font-weight:600}input,select,button{font:inherit;font-size:15px;background:white;padding:10px;color:inherit;min-height:44px;border:1px solid #bdd0cf;border-radius:9px;width:100%;min-width:0}select{appearance:none;padding-right:28px;background:white url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='16' height='16'%3E%3Cpath d='m3 6 5 5 5-5' stroke='%23143438' stroke-width='2' fill='none'/%3E%3C/svg%3E") no-repeat right 9px center}button{cursor:pointer;font-weight:650;background:#06725f;color:white;border:none;width:auto;padding-inline:18px}button:hover{filter:brightness(.92)}.light{background:#e2f4ef;color:#005646}.grid{display:grid;grid-template-columns:1.33fr 1fr;gap:18px;align-items:start}.grid>*{min-width:0}#map{height:clamp(380px,51vh,640px);background:#d9e9e8;border-radius:10px;margin:12px 0;z-index:0}.tag{background:#e1f6ee;color:#075d51;font-size:14px;font-weight:650;display:inline-block;padding:5px 10px;border-radius:8px}.warning{background:#fff2d8;color:#795112}.summary{padding:12px;background:#f3f8f7;border-radius:10px;line-height:1.7}.summary span{display:inline-block;margin-right:14px}article{margin-top:10px}article.chosen{border:2px solid #08846e;padding:15px}article h3{font-size:17px;margin-top:10px}article strong{font-size:22px;color:#056954}.price{font-size:20px;font-weight:700;margin:6px 0}.links{display:flex;gap:12px;align-items:center;flex-wrap:wrap;font-size:14px;margin-top:10px}.scroll{overflow:auto;max-height:730px;padding-right:5px}summary{cursor:pointer;font-weight:650}details,footer{margin:14px 0}code{overflow-wrap:anywhere;font-size:14px}#selected{display:block;margin-top:8px}#status{margin:7px 0}#raw{font-size:14px}.legend{display:flex;gap:12px;flex-wrap:wrap;font-size:14px}.legend i{display:inline-block;width:10px;height:10px;border-radius:50%;margin-right:5px}#private{margin-top:10px}#private button{margin-top:6px}footer{font-size:14px;color:#526a6f}button:focus-visible{outline:3px solid #eeab3a}.leaflet-tooltip{font:14px system-ui}.leaflet-container{font-family:inherit}
@media(max-width:960px){.grid{grid-template-columns:1fr}.scroll{max-height:none}form label{flex-basis:23%}#map{height:360px}}@media(max-width:550px){nav{gap:8px}nav a{font-size:14px}form label{flex-basis:44%}form button{width:100%}main{padding-top:12px}form,section,article{padding:12px}#map{height:320px}.links{gap:9px}nav b{font-size:18px}input,select{font-size:16px}}
</style></head>
<body><header><nav><b><svg width="30" height="34" viewBox="0 0 32 38" aria-hidden="true"><path fill="#007763" d="M16 38Q0 23 0 16a16 16 0 1 1 32 0Q32 23 16 38"/><path stroke="white" stroke-width="3" fill="none" d="M9 22V10l7 8 7-8v12"/></svg>MUHİT</b><a href="#api">API rehberi</a><a href="/pilot">Erzincan pilotu</a></nav></header>
<main><div class="row"><h1>Taşınmaz karşılaştırma</h1><span class="tag" id="scope">Türkiye · 81 il</span></div>
<p id="coverage">Kamu ihaleleri ve harita kayıtları yükleniyor…</p>
<form id="search" class="toolbar">
<label>İl<select id="city" required></select></label>
<label>İlçe<select id="district"><option value="">Tümü</option></select></label>
<label>Taşınmaz<select id="kind"><option value="home">Konut</option><option value="shop">Dükkân</option><option value="office">Ofis</option><option value="restaurant">Lokanta</option></select></label>
<label>İşlem<select id="deal"><option value="rent">Kiralık</option><option value="sale">Satılık</option></select></label>
<label><span id="budgetTitle">Aylık tavan (TL)</span><input id="budget" type="number" min="1" value="12000" required></label>
<label>En az m²<input id="minArea" type="number" min="0" value="65" max="100000" required></label>
<label>Öncelik<select id="priority"><option value="balanced">Dengeli</option><option value="cost">Maliyet</option><option value="access">Çevre</option></select></label>
<label id="purpose" style="display:none">İş fikri<select id="profile"><option value="cafe">Kafe</option><option value="stationery">Kırtasiye</option><option value="pastry">Pastane</option></select></label>
<button>Karşılaştır</button></form>
<div class="grid">
<div><section><div class="row"><h2 id="mapTitle">Konum ve çevre</h2><button class="light" id="turkey">Türkiye haritası</button></div>
<div id="map"></div>
<div class="legend"><span><i style="background:#097760"></i>Referans alanı</span><span><i style="background:#2967ad"></i>Eğitim</span><span><i style="background:#ab5583"></i>İşletme ve hizmet</span></div>
<p id="selected">Bir noktaya dokunarak 800 m içindeki kayıtları inceleyin.</p>
<div class="summary" id="near">Konum bekleniyor.</div>
<small>Renkli alanlar yaklaşık konumu temsil eder. Kapı numarası için ilanın aslına bakın. Sıfır kayıt, hizmetin bulunmadığı anlamına gelmez.</small></section>
<details><summary>Haritada kendi adaylarımı karşılaştır</summary>
<p>İli, işlem ve taşınmaz türünü üstten seçin. Haritada gerçek adresi işaretleyip ilan bedelini ve alanı girin. Adaylar yalnızca bu oturumdaki karşılaştırmada kullanılır.</p>
<div id="private"><small id="coords">Önce haritaya dokunun.</small>
<div class="toolbar"><label>Kira (aylık) / satış TL<input id="amount" type="number" min="1"></label><label>Alan m²<input id="area" type="number" min="1"></label></div>
<button id="add">Noktayı ekle</button> <button id="clear" class="light">Adayları temizle</button><p id="manual"></p></div>
</details></div>
<div><div class="row"><h2 id="results">Öneriler</h2><a href="/v2/cities" id="raw">JSON aç</a></div>
<p id="status" role="status"></p>
<span class="tag warning" id="notice">Muhammen bedel · Kesin kira veya satış fiyatı değildir</span>
<div class="scroll" id="list"></div></div></div>
<details id="api"><summary>Geliştirici rehberi ve veri kaynakları</summary>
<p>Eski /v1 bağlantıları çalışır. Yeni istemciler /v2 kullanır. Fiyatlara ek giderler dahil olmayabilir. Başvuru ve kullanım şartları için ilanın aslını kontrol edin.</p>
<p><a href="/v2/cities">GET /v2/cities</a> · İl ve ilçe listesi, ilan sayıları</p>
<p><a href="/v2/listings?city=24">GET /v2/listings?city=24</a> · Süresi dolmamış Erzincan ihale kayıtları</p>
<p><a href="/v2/recommend?city=42&kind=home&deal=rent&budget=12000&minArea=65">GET /v2/recommend</a> · Filtreler ve sıralama</p>
<p><a href="/v2/nearby?lat=39.74676&lon=39.49103">GET /v2/nearby</a> · Harita çevresi</p>
<p>POST /v2/compare · Kendi adaylarınızı aynı ölçütlerle karşılaştırır. Ortak ilana dönüşmez.</p>
<p>Puanın dengeli dağılımı bütçe payı %40, alan %25, çevre %35. Çevre puanı yakınlık, kayıt sayısı ve işletme türüne göre rekabetten türetilir. Mahalle ve sokak merkezlerinde etkisi azaltılır. Bu bir fiyat tahmini değildir.</p>
<p>14 Aralık 2026 tarihli derleme. Süresi geçen ilanlar gizlenir. Güncel durum kaynaktan doğrulanmalıdır.</p>
</details>
<footer>© <a href="https://www.openstreetmap.org/copyright">OpenStreetMap contributors</a> · ODbL · <a href="https://download.geofabrik.de/europe/turkey.html">Geofabrik</a> · <a href="/v2/grid">Konum verisi</a> · <a href="https://turkiyeapi.dev">TurkiyeAPI</a> · <a href="https://leafletjs.com/">Leaflet</a></footer>
</main>
<script>
const $=s=>document.getElementById(s),money=n=>n.toLocaleString('tr-TR',{maximumFractionDigits:2})+' TL'
const labels={school:'Okul',university:'Üniversite',stationery:'Kırtasiye',cafe:'Kafe',restaurant:'Yeme içme',bakery:'Fırın',market:'Market',pharmacy:'Eczane',library:'Kütüphane',hospital:'Hastane',playground:'Oyun alanı',park:'Park',kindergarten:'Anaokulu',bank:'Banka',hotel:'Otel',mall:'AVM / mağaza'}
const loc={street:'Sokak',complex:'Tesis',district:'İlçe',neighborhood:'Mahalle',exact:'Seçilen nokta',approximate:'Yaklaşık konum'}
let cities=[],map,layer,seq=0,mapSeq=0,pick=null,mine=[]
async function api(path,data){
 const r=await fetch(path,data?{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(data)}:{})
 const val=await r.json()
 if(!r.ok)throw Error(val.error||'API hatası')
 return val
}
function el(tag,txt){const e=document.createElement(tag);e.textContent=txt;return e}
function city(){return cities.find(c=>c.id===+$('city').value)}
function reset(){mine=[];pick=null;$('manual').textContent='';$('coords').textContent='Önce haritaya dokunun.'}
function update(){
 $('budgetTitle').textContent=$('deal').value==='sale'?'Toplam tavan (TL)':'Aylık tavan (TL)'
 $('purpose').style.display=$('kind').value==='shop'?'grid':'none'
}
function setCity(){
 reset();const c=city();$('district').replaceChildren(new Option('Tümü',''))
 for(const d of c.districts)$('district').add(new Option(d,d))
 query()
}
function overview(){
 if(!map)return
 mapSeq++;layer.clearLayers();map.fitBounds([[35.65,25.5],[42.25,44.9]])
 $('mapTitle').textContent='Türkiye · İl seçin';$('selected').textContent='Yeşil merkezlerde ihale kaydı var. Bir il merkezine dokunun.'
 $('near').textContent='Gri merkezlerde de çevre verisi sorgulanabilir.'
 for(const c of cities){
 const p=L.circleMarker([c.lat,c.lon],{radius:c.listings?8:4,color:'#fff',weight:1,fillColor:c.listings?'#04765c':'#60727a',fillOpacity:1,bubblingMouseEvents:false}).addTo(layer)
 p.bindTooltip(c.name+' · '+c.listings+' kayıt')
 p.on('click',()=>{$('city').value=c.id;setCity()})
 }
}
async function focus(point,title){
 const id=++mapSeq
 $('mapTitle').textContent=title
 $('selected').textContent=point.precision?(loc[point.precision]+' düzeyinde referans · '+point.address):'800 m çevre analizi · '+point.lat.toFixed(5)+', '+point.lon.toFixed(5)
 if(map){
 layer.clearLayers();map.setView([point.lat,point.lon],15,{animate:false})
 L.circle([point.lat,point.lon],{radius:800,color:'#06735f',weight:2,fillOpacity:.07,interactive:false}).addTo(layer)
 L.circleMarker([point.lat,point.lon],{radius:8,weight:3,color:'white',fillColor:'#006250',fillOpacity:1,interactive:false}).addTo(layer)
 }
 $('near').textContent='Çevre hesaplanıyor…'
 try{
 const d=await api('/v2/nearby?lat='+point.lat+'&lon='+point.lon)
 if(id!==mapSeq)return
 $('near').replaceChildren(el('b',d.total+' harita kaydı'),document.createElement('br'))
 for(const [key,n] of Object.entries(d.counts))if(n)$('near').append(el('span',labels[key]+' '+n))
 if(map)for(const p of d.items)L.circleMarker([p.lat,p.lon],{radius:4,color:'white',weight:1,fillColor:['school','university','kindergarten'].includes(p.kind)?'#2967ad':'#ab5583',fillOpacity:.94}).bindTooltip(labels[p.kind]+' · '+p.distanceM+' m').addTo(layer)
 }catch(e){if(id===mapSeq)$('near').textContent=e.message}
}
function card(r,i){
 const a=document.createElement('article'),top=el('div','');top.className='row'
 const name=r.address||('Aday '+(r.inputIndex+1))
 const left=el('span',r.source&&r.priceType==='supplied'?name:(r.district+' · '+loc[r.precision]));left.className='tag'
 top.append(left,el('strong',r.score.toLocaleString('tr-TR')+' / 100'))
 const price=el('div',money(r.priceTRY)+(r.deal==='rent'?' / ay':'')+' · '+(r.areaM2?r.areaM2+' m²':'Alan belirsiz'));price.className='price'
 a.append(top,el('h3',name),price)
 if(r.period==='year')a.append(el('small','Yıllık '+money(r.amountTRY)+' ÷ 12 · '+r.tax))
 else if(r.tax)a.append(el('small',r.tax))
 a.append(el('p',r.reasons[0]+' · '+r.reasons[2]))
 if(r.priceType==='auction_estimate')a.append(el('small',r.source+' · '+(r.cutoffType==='auction_start'?'İhale':'Son başvuru')+' '+new Date(r.expiresAt).toLocaleString('tr-TR',{timeZone:'Europe/Istanbul',dateStyle:'short',timeStyle:'short'})))
 const links=el('div','');links.className='links'
 function show(){
 for(const item of document.querySelectorAll('article'))item.classList.remove('chosen')
 a.classList.add('chosen');focus({...r,address:name},r.district||name)
 }
 const b=el('button','Haritada incele');b.className='light';b.onclick=()=>{show();if(innerWidth<960)$('map').scrollIntoView({block:'center'})};links.append(b)
 if(r.url){
 const link=el('a','İlanın aslı');link.href=r.url;link.target='_blank';link.rel='noopener noreferrer';links.append(link)
 const search=el('a','Adres ara');search.href='https://www.google.com/maps/search/?api=1&query='+encodeURIComponent(name+' '+r.district+' '+city().name);search.target='_blank';search.rel='noopener noreferrer';links.append(search)
 }
 a.append(links);$('list').append(a);if(!i)show()
}
async function query(){
 const id=++seq
 const params={city:+$('city').value,kind:$('kind').value,deal:$('deal').value,budget:+$('budget').value,minArea:+$('minArea').value,priority:$('priority').value,district:$('district').value}
 if(params.kind==='shop')params.profile=$('profile').value
 const path='/v2/recommend?'+new URLSearchParams(params)
 $('status').textContent='Hesaplanıyor…';$('list').replaceChildren()
 try{
 const d=mine.length?await api('/v2/compare',{...params,items:mine}):await api(path)
 if(id!==seq)return
 $('raw').hidden=!!mine.length;$('raw').href=path
 $('results').textContent=d.city+' · '+d.items.length+' uygun aday'
 $('notice').textContent=mine.length?'Kişisel karşılaştırma · Kaydedilmez':'Muhammen bedel · Kesin kira veya satış fiyatı değildir'
 $('status').textContent=d.note+(d.ties.length>1?' İlk sırada '+d.ties.length+' eşit puanlı aday var.':'')
 $('list').scrollTop=0
 if(!d.items.length){
 focus(city(),city().name+' · İl merkezi')
 $('list').append(el('p','Bu ilde tüm filtrelerden önce '+d.inventory+' kayıt var. Harita üzerinden kendi adaylarınızı da karşılaştırabilirsiniz.'))
 if(!mine.length&&d.inventory){
 const b=el('button','İldeki tüm kayıtları göster')
 b.onclick=async()=>{const q=await api('/v2/listings?city='+params.city);if(id!==seq)return
 $('list').replaceChildren();for(const t of q.items){
 const k=el('button',t.address+' · '+money(t.amountTRY)+(t.period==='year'?' / yıl':t.period==='month'?' / ay':'')+' · Seç')
 k.className='light';k.style.marginTop='10px';k.onclick=()=>{$('district').value='';$('kind').value=t.kind==='shop_office'?'shop':t.kind;$('deal').value=t.deal;$('minArea').value='0';$('budget').value=Math.ceil(t.amountTRY/(t.period==='year'?12:1));update();query()};$('list').append(k)}}
 $('list').append(b)
 }
 }else d.items.forEach(card)
 }catch(e){if(id===seq)$('status').textContent=e.message}
}
$('turkey').onclick=overview
$('search').onsubmit=e=>{e.preventDefault();query()}
$('city').onchange=setCity
for(const k of ['kind','deal','district','priority','profile'])$(k).onchange=()=>{if(['kind','deal','district'].includes(k))reset();update();query()}
$('clear').onclick=()=>{reset();query()}
$('add').onclick=()=>{
 if(!pick||!+$('amount').value||!+$('area').value||+$('amount').value<1||+$('area').value<1||mine.length>=40){$('manual').textContent='Bir nokta, bedel ve alan girin. En fazla 40 aday.';return}
 mine.push({...pick,id:'p'+(mine.length+1),city:city().id,district:$('district').value,kind:$('kind').value,deal:$('deal').value,period:$('deal').value==='sale'?'total':'month',areaM2:+$('area').value,amountTRY:+$('amount').value,precision:'exact',expiresAt:new Date(Date.now()+86400000).toISOString()})
 $('manual').textContent=mine.length+' kişisel aday · İli, ilçeyi, türü veya işlemi değiştirince silinir.';pick=null;$('coords').textContent='Diğer noktayı haritadan seçin.';query()
}
async function init(){
 const d=await api('/v2/cities');cities=d.items
 $('coverage').textContent=d.meta.poiCount.toLocaleString('tr-TR')+' çevre noktası · '+d.active+' süresi dolmamış kamu ihale kaydı · 14 Aralık 2026 derlemesi'
 $('scope').textContent='81 il · '+cities.filter(c=>c.listings).length+' ilde ilan'
 for(const c of cities)$('city').add(new Option(c.name+(c.listings?' ('+c.listings+')':''),c.id))
 $('city').value='42'
 if(window.L){
 map=L.map('map',{scrollWheelZoom:false,minZoom:4,maxZoom:18})
 layer=L.layerGroup().addTo(map)
 L.tileLayer('https://tile.openstreetmap.org/{z}/{x}/{y}.png',{attribution:'© <a href="https://www.openstreetmap.org/copyright">OpenStreetMap contributors</a>',maxZoom:18}).addTo(map)
 map.on('click',e=>{
 const {lat,lng:lon}=e.latlng
 if(lat<35.5||lat>42.5||lon<25.5||lon>45)return
 pick={lat,lon};$('coords').textContent=lat.toFixed(5)+', '+lon.toFixed(5);focus(pick,'Seçilen nokta')
 })
 }else $('map').textContent='Harita yüklenemedi. İlanları listeden inceleyin.'
 setCity()
}
init().catch(e=>$('coverage').textContent=e.message)
</script></body></html>`
