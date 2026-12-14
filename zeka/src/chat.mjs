export const chatHtml=String.raw`<!doctype html>
<html lang="tr"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>Muhit • Şehir ve yaşam asistanı</title><link rel="stylesheet" href="/leaflet.css"><script src="/leaflet.js"></script>
<style>
:root{--ink:#112f35;--green:#006754;--mint:#c9f6dc;--line:#dbe5e2;--soft:#596e71;--navy:#102e35;--sand:#fbf6ec}
*{box-sizing:border-box}body{margin:0;background:#f4f7f5;color:var(--ink);font:15px/1.5 -apple-system,BlinkMacSystemFont,"Segoe UI",Arial,sans-serif}header{background:#fff;border-bottom:1px solid var(--line)}
nav,main,footer{width:min(1380px,94%);margin:auto}nav,.flex,.tools,.brand,.key{display:flex;align-items:center;gap:12px}nav{height:68px}.brand{font-size:22px;letter-spacing:1.6px;font-weight:850;margin-right:auto;gap:9px}.brand svg{border-radius:11px}
a{color:var(--green);text-decoration:underline;text-underline-offset:3px}nav a{font-size:14px;font-weight:600;color:var(--ink);text-decoration:none}nav a+a{border-left:1px solid var(--line);padding-left:14px}a:hover{text-decoration:underline}
main{display:grid;grid-template-columns:minmax(345px,385px) minmax(0,1fr);gap:22px;align-items:start;margin-top:22px}.panel{background:white;border:1px solid var(--line);border-radius:19px;padding:20px;box-shadow:0 3px 9px #0c372204}
h1,h2,h3,p,ul{margin:0}h1{font-size:clamp(23px,2.1vw,31px);font-weight:720;line-height:1.18;letter-spacing:-1px;margin:6px 0 18px}h2{font-size:21px;line-height:1.24;letter-spacing:-.5px}
h3{font-size:15px;line-height:1.4;margin:15px 0 5px}small,.muted{color:var(--soft);font-size:13px}.over{color:var(--green);font-size:11px;letter-spacing:1.6px;text-transform:uppercase;font-weight:750}
button,select,textarea,input{color:inherit;font:inherit}button,select,input[type=checkbox]{cursor:pointer}button{border:1px solid var(--line);border-radius:12px;background:#fff;padding:9px 12px}button:hover{border-color:#50988a}button:focus-visible,a:focus-visible{outline:3px solid #18806b;outline-offset:2px}input:focus,textarea:focus{outline:2px solid #0c957e;outline-offset:1px}
form label{font-size:13px;font-weight:650;display:block;margin:11px 0 5px}input[list],textarea{background:#fafcfb;display:block;width:100%;resize:vertical;border:1px solid #cddcd7;border-radius:11px;font-size:16px;padding:10px 12px}textarea{min-height:93px;line-height:1.45}
.primary{margin:12px 0 0;background:var(--green);border:none;color:#fff;width:100%;padding:12px 16px;display:flex;align-items:center;justify-content:space-between;font-weight:660}.primary:hover{background:#004e40}.primary:disabled{opacity:.65}
.tools{flex-wrap:wrap;gap:6px;margin-top:11px}.tools button{font-size:12px;border-radius:20px;padding:6px 10px;color:var(--green);font-weight:620}
#dialog{margin-top:16px;border-top:1px solid var(--line);padding-top:15px;font-size:14px}#tag{color:var(--green);font-size:13px;font-weight:700;margin-bottom:6px}#options{max-height:220px;overflow:auto}
#list{display:grid;gap:8px;margin-top:14px}.place{width:100%;text-align:left;display:flex;align-items:center;gap:12px;padding:13px 11px}.place strong{font-size:15px;overflow-wrap:anywhere}.place small{display:block;font-size:12px}.place.active{background:#f1fcf6;border-color:var(--green)}.num,.pin{display:grid;place-items:center;flex-shrink:0;font-weight:750;color:white;background:var(--navy);height:29px;width:29px;border-radius:50%}.active .num,.pin.on{background:var(--green)}.place b{margin-left:auto;font-size:18px;font-variant-numeric:tabular-nums}
#map{height:clamp(325px,45vh,540px);width:100%;background:#e0ebe6;font-family:inherit;z-index:0}.mapPanel{padding:0;overflow:hidden}.key{padding:12px 16px;gap:15px;flex-wrap:wrap;font-size:13px}.key span,.key label{display:flex;align-items:center;gap:6px}.key input{accent-color:var(--green);margin:0}.key .muted{margin-left:auto}.dot{display:inline-block;width:10px;height:10px;background:#097963;border-radius:50%}.dot.orange{background:#d96a23}.dot.blue{background:#5444b8;border-radius:2px;transform:rotate(45deg)}
.pin{height:33px;width:33px;box-shadow:0 2px 6px #09231e50;border:2px solid white;font-size:15px}.pin.on{outline:4px solid #0c816532}.prop{background:#5546b7;height:24px;width:24px;border:2px dashed white;transform:rotate(45deg);border-radius:6px;box-shadow:0 2px 6px #1c164688}.pin span{transform:rotate(-45deg)}
.details{margin-top:16px;display:grid;grid-template-columns:1.2fr 1fr;gap:16px;align-items:start}.details>*{min-width:0}#focus,#housing{font-size:14px}#focus h2,#housing h2{margin:5px 0 10px}.metrics{display:flex;gap:16px;flex-wrap:wrap;padding:10px 0;border-block:1px solid var(--line);margin:12px 0}.metrics dt{font-size:12px;color:var(--soft)}.metrics dd{margin:0;font-size:19px;font-weight:740}.good{color:#007448}.risk{color:#994016}
ul{padding-left:17px}li+li{margin-top:4px}#housing article{padding-top:13px;margin-top:12px;border-top:1px solid var(--line)}#housing article h3{margin:5px 0}#housing p+p{margin-top:8px}.price{font-size:20px;font-weight:720}#housing article button{color:var(--green);margin:10px 8px 0 0;font-size:13px}#housing article small{display:block;margin:5px 0}.notice{background:var(--sand);border-radius:10px;padding:10px;margin-top:10px;color:#80522a;font-size:13px}
footer{padding:20px 0 26px;font-size:12px;color:var(--soft)}footer summary{cursor:pointer;font-size:13px;font-weight:620;color:var(--ink);margin-bottom:6px}footer p{margin:5px 0}.leaflet-control-attribution{font-size:10px}.leaflet-container{color:var(--ink)}[hidden]{display:none!important}
@media(max-width:1020px){.details{grid-template-columns:1fr}main{grid-template-columns:335px minmax(0,1fr);gap:14px}.panel:not(.mapPanel){padding:16px}.key{gap:10px}}
@media(max-width:760px){main,.details{grid-template-columns:minmax(0,1fr)}main{margin-top:12px}nav{height:56px}.brand{font-size:18px}.brand svg{width:29px;height:29px}nav a{font-size:12px}nav a+a{padding-left:10px}h1{margin:3px 0 12px}#map{height:345px;max-height:51vh}.key{font-size:12px;padding:12px}.key .muted{margin-left:0;font-size:11px}.place{padding:9px 10px}.tools button{padding:6px 9px}.details{margin-top:12px;gap:12px}#dialog{font-size:13px}#list{gap:6px}.panel{border-radius:15px}}
body{font-size:16px}#fin,summary{cursor:pointer;margin-top:10px}select,#fin input{width:100%;border:1px solid var(--line);background:white;padding:10px;border-radius:10px}select{appearance:none;background:linear-gradient(45deg,transparent 50%,#006754 50%) calc(100% - 18px) 50% / 6px 6px no-repeat,linear-gradient(135deg,#006754 50%,transparent 50%) calc(100% - 12px) 50% / 6px 6px no-repeat}#focus,#housing{font-size:15px}#focus p{margin-top:6px}.tools button,form label{font-size:14px}
.radius{border:0;padding:0;margin:14px 0 0;min-width:0;display:flex;gap:6px}.radius legend{font-weight:650;font-size:13px;padding:0;margin-bottom:6px}.radius label{flex:1;display:flex;align-items:center;justify-content:center;gap:5px;min-height:44px;border:1px solid var(--line);border-radius:10px;margin:0;cursor:pointer;font-size:13px}.radius input{accent-color:#007764;margin:0}.radius label:has(:checked){color:#005949;background:#e2f8ef;border-color:#007764}
</style></head>
<body><header><nav><div class="brand"><svg width="35" height="35" viewBox="0 0 36 36" aria-hidden="true"><rect width="36" height="36" fill="#006754"/><path d="M7 25V13l6-3 5 4 6-4 5 3v12" fill="none" stroke="#d2ffde" stroke-linejoin="round" stroke-width="3.6"/><circle cx="18" cy="22" r="3.5" fill="white"/></svg>MUHİT</div><a href="/map">Emlak karşılaştır</a><a href="/v3/example">API örneği</a></nav></header>
<main>
<section class="panel"><div class="over">Konum asistanı</div><h1>Hangi muhit sana uygun?</h1>
<form id="ask"><label for="profile">Arama amacı</label><select id="profile"><option value="">Mesajımdan anla</option><option value="family">Aile ve yaşam</option><option value="entrepreneur">Girişim</option><option value="merchant">Esnaf</option><option value="branch">Yeni şube</option><option value="planning">Şehir hizmet dengesi</option></select><label for="city">Şehir</label><input list="cities" id="city" placeholder="İl adını yaz" autocomplete="off" maxlength="40" value="Konya"><datalist id="cities"></datalist>
<fieldset class="radius"><legend>Analiz yarıçapı</legend><label><input type="radio" name="radiusM" value="400">400 m</label><label><input type="radio" name="radiusM" value="800" checked>800 m</label><label><input type="radio" name="radiusM" value="1500">1,5 km</label></fieldset>
<label for="text">İhtiyacını anlat</label><textarea id="text" rows="3" maxlength="600" required>Kafe açmak istiyorum. Aylık kiram en fazla 30 bin TL olsun.</textarea>
<details id="fin"><summary>Başa baş satış hesabı</summary><small>İsteğe bağlı. Tüm alanları doldurun. Tutarlar TL cinsindendir.</small><label>Kira dahil aylık sabit gider<input type="number" min="1" id="cost"></label><label>Satış fiyatı eksi birim değişken maliyet<input type="number" min="0.01" step="0.01" id="margin"></label><label>Günlük satış adedi<input type="number" min="1" id="orders"></label><label>Ayda açık gün<input type="number" min="1" max="31" id="days"></label></details>
<button class="primary" id="send"><span>Bölgeleri karşılaştır</span></button></form>
<div class="tools" id="samples"><button>Erzincan · Kırtasiye</button><button>İstanbul · Çiçekçi</button><button>Konya · Kafe</button><button>Aile · Konya</button><button>Fırın · Ankara</button></div>
<div id="dialog" role="status"><div id="tag">Örnek analiz</div><p id="reply">Bölgeler inceleniyor…</p><div class="tools" id="options"></div></div><div id="list"></div></section>
<section><div class="panel mapPanel" id="chart"><div id="map" aria-label="Bölge, işletme ve taşınmaz haritası"></div>
<div class="key"><span><i class="dot"></i>Bölge</span><label><input id="show" type="checkbox" checked><i class="dot orange"></i>Rakip</label><span><i class="dot blue"></i>Yaklaşık taşınmaz</span><button id="balance">Şehir dengesi</button><span id="scope" class="muted">800 m çevre</span></div></div>
<div class="details"><article class="panel" id="focus"></article><section class="panel" id="housing"></section></div></section>
</main>
<footer><details><summary>Veri ve puanlama nasıl çalışıyor?</summary>
<p>Seçilen kuş uçuşu yarıçapındaki işletme sayısı, başka illerde benzer okul, park ve diğer çevre özelliklerine sahip 24 alanla karşılaştırılır. Uç değerler çıkarılır. Puan hedef kitle, hizmet açığı, rekabet, ulaşım ve ilçe yoğunluğunu profile göre ağırlıklandırır. Ailelerde çevre uyumu %80 ve erişim %20 ağırlıktadır. Az kayıt bulunan yerlerde puan düşer. Puan bir kâr olasılığı değildir.</p>
<p>9 Aralık 2026 harita kesiti kullanılır. Tüm işletmeler haritada kayıtlı olmayabilir. Bölge adı yakın bir yerleşim etiketidir. Numaralar dükkan adresi göstermez. Emlak kapsamı 14 Aralık 2026’da derlenen sınırlı sayıdaki kamu ihalesidir. Süresi geçenler listelenmez. Güncel ihale şartlarını kaynaktan kontrol edin.</p>
<p>Türkçe metin kuralları ve TF-IDF benzerliği kullanılır. Sohbet metni uygulama veritabanına yazılmaz. Kişisel bilgi girmeyin.</p></details>
<p><a href="/v4/sources">TÜİK, TÜBİTAK ve diğer kaynaklar</a> · © <a href="https://www.openstreetmap.org/copyright">OpenStreetMap katkıcıları</a> · Geofabrik / ODbL 1.0 · <a href="https://www.geoboundaries.org/">geoBoundaries TUR 2021</a> ADM1 CC BY-SA 2.0, ADM2 ODbL · <a href="https://turkiyeapi.dev">Türkiye API</a> · <a href="/v3/index" download="areas.json">Analiz verisini indir</a></p></footer>
<script>
const $=id=>document.getElementById(id),fmt=n=>Number(n).toLocaleString('tr-TR',{maximumFractionDigits:2}),point=p=>[p.lat,p.lon]
function el(parent,tag,text,cls){const x=document.createElement(tag);if(cls)x.className=cls;if(text!=null)x.textContent=text;parent.append(x);return x}
function clear(...ids){ids.forEach(i=>$(i).replaceChildren())}
const map=L.map('map',{scrollWheelZoom:false,zoomControl:false}).setView([39.05,35.2],5)
L.control.zoom({position:'topright'}).addTo(map)
L.tileLayer('https://tile.openstreetmap.org/{z}/{x}/{y}.png',{maxZoom:19,attribution:'© <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>'}).addTo(map)
const markers=L.layerGroup().addTo(map), rivals=L.layerGroup().addTo(map)
let state=null,query={},seq=0,current=0
const examples=[['Erzincan','Okullara yakın bir kırtasiye açmak istiyorum. Aylık en fazla 25 bin TL.'],['İstanbul','Kadıköy’de hastaneye yakın bir çiçekçi açacağım.'],['Konya',$('text').value],['Konya','Ailemle okula, parka ve markete yakın kiralık ev arıyorum. Aylık 20 bin TL.'],['Ankara','Kamyonla un gelen günlük 1200 kg ekmek fırını açacağım.']]
Array.from($('samples').children).forEach((b,i)=>b.onclick=()=>{const r=selectedRadius();$('ask').reset();r.checked=true;[$('city').value,$('text').value]=examples[i];send()})
fetch('/v2/cities').then(r=>r.json()).then(r=>r.items.forEach(c=>el($('cities'),'option').value=c.name)).catch(()=>{})
const selectedRadius=()=>document.querySelector('[name=radiusM]:checked')
const distanceLabel=m=>m===1500?'1,5 km':m+' m'
document.querySelectorAll('[name=radiusM]').forEach(r=>r.onchange=()=>{
 if($('text').value.trim())send(query?.text===$('text').value.trim()&&query.city===$('city').value.trim()?{}:undefined)
 else reset()
})
$('ask').onsubmit=e=>{e.preventDefault();send()}
$('show').onchange=()=>{if($('show').checked)rivals.addTo(map);else map.removeLayer(rivals)}
function reset(){
 markers.clearLayers();rivals.clearLayers();clear('focus','housing','list','options')
 $('focus').hidden=$('housing').hidden=true;$('scope').textContent=distanceLabel(+selectedRadius().value)+' çevre'
}
async function send(extra){
 const tick=++seq
 query=extra?{...query,...extra}:{city:$('city').value.trim(),text:$('text').value.trim()}
 query.radiusM=+selectedRadius().value
 delete query.economics
 query.includeBalance=true
 if($('profile').value)query.profile=$('profile').value
 if($('cost').value||$('margin').value||$('orders').value||$('days').value)query.economics={fixedCosts:+$('cost').value,unitMargin:+$('margin').value,dailyOrders:+$('orders').value,days:+$('days').value}
 $('send').disabled=true;$('tag').textContent='Muhit';$('reply').textContent='Bölgeler inceleniyor…'
 reset();state=null
 try{
  const response=await fetch('/v3/analyze',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(query)})
  const data=await response.json()
  if(tick!==seq)return
  if(!response.ok)throw Error(data.error||'Analiz yapılamadı.')
  state=data
  const a=data.intent
  $('reply').textContent=data.reply
  if(data.status==='clarify'){
   for(const o of data.question.options){
    const b=el($('options'),'button',o.label)
    b.onclick=()=>{if(data.question.field==='city')$('city').value=o.label;send({[data.question.field]:o.id})}
   }
   map.setView([39.05,35.2],5);return
  }
  $('tag').textContent=[a.city,a.district,a.sectorLabel,a.deal==='rent'?'Kiralık':'Satılık',a.budget?fmt(a.budget)+' TL':null,a.minArea?a.minArea+' m² ve üzeri':null].filter(Boolean).join(' · ')
  if(!data.locations.length){map.setView(point(data.cityCenter),11);housing(null);return}
  data.locations.forEach((z,i)=>{
   const b=el($('list'),'button',null,'place');b.onclick=()=>select(i,true)
   el(b,'span',i+1,'num');const body=el(b,'div');el(body,'strong',z.name)
   el(body,'small',[z.district,z.selection==='property_alternative'?'İhaleye yakın alternatif':a.profile==='family'?'Günlük yaşam':z.supply+' rakip',z.propertyIds.length?'◆ '+z.propertyIds.length+' aday':null].filter(Boolean).join(' · '))
   el(b,'b',fmt(z.score))
  })
  select(0)
 }catch(e){if(tick===seq)$('reply').textContent='İstek tamamlanamadı. '+e.message}
 finally{if(tick===seq)$('send').disabled=false}
}
$('balance').onclick=()=>{
 if(!state?.balance?.length)return
 markers.clearLayers();rivals.clearLayers()
 for(const z of state.balance){
 const title=document.createElement('div');title.textContent=z.name+' · '+fmt(z.score)+'/100'
 L.circleMarker(point(z),{radius:6,color:'#fff',weight:1,fillOpacity:.8,fillColor:(state.intent.profile==='family'?z.score>=60:z.belowPeers)?'#007764':'#748a99'}).bindTooltip(title).addTo(markers)
 }
 map.fitBounds(state.balance.map(point),{padding:[20,20],maxZoom:14})
 $('scope').textContent=state.intent.profile==='family'?'Yeşil • 60 ve üzeri erişim puanı':'Yeşil • benzer çevrelere göre düşük arz'
}
function select(i,scroll=false){
 current=i;const z=state.locations[i]
 markers.clearLayers();rivals.clearLayers()
 const ring=L.circle(point(z),{radius:z.radiusM,color:'#007764',fillOpacity:.09,weight:2,dashArray:'6 5',interactive:false}).addTo(markers)
 for(const p of state.competitors)if(p.locationIds.includes(z.id))L.circleMarker(point(p),{radius:5,color:'#fff',weight:1.6,fillColor:'#dc6418',fillOpacity:.96}).bindTooltip(state.intent.sectorLabel+' kaydı').addTo(rivals)
 state.locations.forEach((a,j)=>{
  const b=$('list').children[j];b.classList.toggle('active',j===i);b.setAttribute('aria-pressed',String(j===i))
  const label=document.createElement('div');label.textContent=a.name
  L.marker(point(a),{title:a.name,zIndexOffset:i===j?500:10,icon:L.divIcon({className:'pin'+(i===j?' on':''),html:String(j+1),iconSize:[33,33]})}).on('click',()=>select(j)).bindTooltip(label).addTo(markers)
 })
 for(const p of state.properties){
  const label=document.createElement('div');label.textContent='Yaklaşık konum · '+p.address
  L.marker(point(p),{title:'Taşınmaz referansı',icon:L.divIcon({className:'pin prop',html:'<span>◆</span>',iconSize:[24,24]})}).bindTooltip(label).addTo(markers)
 }
 map.fitBounds(ring.getBounds(),{padding:[20,20],animate:false,maxZoom:16})
 $('scope').textContent=state.intent.profile==='family'?'Günlük yaşam · '+distanceLabel(z.radiusM):distanceLabel(z.radiusM)+' · '+fmt(state.cityCompetitorCount)+' il geneli kaydı'
 const f=$('focus');f.hidden=false;clear('focus')
 el(f,'div','Bölge '+(i+1)+' / '+state.locations.length,'over');el(f,'h2',z.name)
 const family=state.intent.profile==='family'
 if(!family)el(f,'p',z.gapSignal==='below_peers'?'Benzer çevrelerden daha az işletme kaydı var.':'Belirgin bir arz açığı görülmedi.',z.gapSignal==='below_peers'?'good':'muted')
 const stats=el(f,'dl',null,'metrics')
 for(const [name,val] of family?[['Erişim / 100',z.score],['Okul',z.evidence.school],['Park',z.evidence.park]]:[['Puan / 100',z.score],[distanceLabel(z.radiusM)+' · Rakip',z.supply],['Benzer yerlerde',z.expectedSupply]]){const x=el(stats,'div');el(x,'dt',name);el(x,'dd',fmt(val))}
 for(const [h,items,c] of [['Neden burası?',z.reasons,''],['Fırsatlar',z.opportunities,'good'],['Riskler',z.risks,'risk']]){
  el(f,'h3',h,c);const list=el(f,'ul');items.forEach(t=>el(list,'li',t))
 }
 el(f,'h3','Erişim · kuş uçuşu')
 for(const [k,v] of Object.entries({transitM:'Durak',mainRoadM:'Ana yol',parkingM:'Otopark',serviceRoadM:'Servis yolu',crossingM:'Yaya geçidi'}))if(z.access[k]!=null)el(f,'p',v+' · '+fmt(z.access[k])+' m')
 if(z.districtStats)el(f,'p','İlçe nüfusu · '+fmt(z.districtStats.population)+' (2025)')
 if(family&&state.cityContext.scienceCentres.length)el(f,'p','İlde TÜBİTAK destekli merkezler · '+state.cityContext.scienceCentres.join(', '))
 if(z.businessFit){
 const check=el(f,'details');el(check,'summary','Ruhsat ve saha kontrolleri')
 for(const item of z.businessFit.requirements){const p=el(check,'p',item.label+' ');if(item.source?.url){const a=el(p,'a','Kaynak');a.href=item.source.url;a.target='_blank';a.rel='noopener'}}
 for(const item of z.businessFit.operations)el(check,'p',item)
 el(check,'p','Ön inceleme. Faaliyet ve yapı koşullarını yetkili idareye doğrulatın.','notice')
 }
 if(state.scenario){const q=state.scenario;el(f,'h3','Başa baş · günlük '+q.breakEvenDaily+' satış');el(f,'p',q.basis);el(f,'p',q.monthlyContribution.map(fmt).join(' / ')+' TL aylık sonuç · varsayım')}
 if(state.competitorsTruncated)el(f,'small','Haritada ilk 250 kayıt gösteriliyor.')
 housing(z)
 if(scroll&&innerWidth<=760)$('chart').scrollIntoView({block:'start'})
}
function housing(z){
 const h=$('housing');clear('housing');h.hidden=false
 el(h,'div','Taşınmaz eşleştirme','over');el(h,'h2','İhale adayları')
 if(!z?.propertyIds.length)el(h,'p','Bu çevrede filtrelerini karşılayan bir taşınmaz kaydı bulunamadı.')
 if(!state.properties.length&&!state.otherProperties.length)el(h,'p','İlan kapsamı sınırlı. Bu sonuç bölgede boş dükkan olmadığı anlamına gelmez.','notice')
 for(const p of [...state.properties,...state.otherProperties]){
  const a=el(h,'article'),i=state.locations.findIndex(l=>l.id===p.locationId)
  el(a,'small',i<0?'Yalnızca il eşleşti':'Bölge '+(i+1)+' · Yaklaşık '+fmt(p.distanceM)+' m · '+p.district)
  el(a,'h3',p.address);el(a,'p',fmt(p.priceTRY)+(p.deal==='rent'?' TL / ay':' TL'),'price')
  el(a,'small',(p.areaM2?p.areaM2+' m² · ':'')+(p.period==='year'?fmt(p.amountTRY)+' TL yıllık bedelin aylık karşılığı':'Muhammen bedel'))
  el(a,'small',p.source+' · Son tarih '+new Date(p.expiresAt).toLocaleString('tr-TR',{timeZone:'Europe/Istanbul',dateStyle:'short',timeStyle:'short'}))
  el(a,'p',p.risks.join(' '),'notice')
  if(i>=0)el(a,'button','Haritada gör').onclick=()=>{select(i,true);map.setView(point(p),16,{animate:false})}
  if(p.url){const link=el(a,'a','İlanı aç');link.href=p.url;link.target='_blank';link.rel='noopener noreferrer'}
 }
}
send()
</script></body></html>
`
