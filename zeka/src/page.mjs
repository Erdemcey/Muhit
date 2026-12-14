export const html=String.raw`<!doctype html>
<html lang="tr"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Muhit • Erzincan API</title>
<style>
*{box-sizing:border-box}body{margin:0;background:#f3f7f7;color:#102934;font:16px/1.55 system-ui,sans-serif}header{background:#fff;border-bottom:1px solid #dce7e6}
main,nav{width:min(1130px,92vw);margin:auto}nav,.line,.actions{display:flex;gap:16px;align-items:center;flex-wrap:wrap}
nav{padding:16px 0}nav strong{font-size:22px;letter-spacing:1px;margin-right:auto;display:flex;align-items:center;gap:9px}nav span{color:#547073;font-size:14px;letter-spacing:0}
nav a,a{color:#036654}nav a{text-decoration:none;font-weight:600}main{padding:32px 0}h1,h2,h3,p{margin:0}h1{font-size:clamp(28px,4vw,42px);letter-spacing:-.05em;line-height:1.18}h2{font-size:21px;letter-spacing:-.03em;margin-bottom:14px}p{margin:8px 0 18px;color:#496068}
.line{justify-content:space-between}.url{padding:10px 12px 10px 18px;margin:22px 0;background:#102934;color:#d6fff4;border-radius:13px;overflow-wrap:anywhere}.url button{background:#d2f7ea;color:#104338}
.grid{display:grid;grid-template-columns:1.36fr 1fr;gap:20px}section{padding:24px;background:white;border:1px solid #dce7e6;border-radius:18px;min-width:0}
button,input,select{font:inherit;padding:10px 14px;min-height:44px;border-radius:9px;border:1px solid #bfd3d1;background:white;color:inherit;max-width:100%}button{background:#057864;color:white;cursor:pointer;font-weight:600;border:0}button:disabled{opacity:.6}button:hover{filter:brightness(.94)}select{appearance:none;background:white url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='16' height='16'%3E%3Cpath d='m3 6 5 5 5-5' stroke='%23143438' stroke-width='2' fill='none'/%3E%3C/svg%3E") no-repeat right 11px center;padding-right:34px}label{display:grid;gap:5px;margin-bottom:14px;font-size:15px;font-weight:600}input{width:100%}
article{padding:14px 0;border-bottom:1px solid #e6eded}article:last-child{border:0}article strong{font-size:21px;color:#057864}small,.muted{font-size:14px;color:#526971}progress{width:100%;accent-color:#068471;height:11px;display:block;margin:6px 0}output{display:block;background:#eaf8f3;color:#115844;margin:12px 0;padding:12px;border-radius:10px}output:empty{display:none}#routes{margin-top:20px}details{border-top:1px solid #dce7e6;padding:13px 0}summary{cursor:pointer;font-weight:600;overflow-wrap:anywhere}pre{color:#d6fff4;background:#102934;padding:16px;overflow:auto;max-height:340px;border-radius:10px;font-size:14px}code{font-size:14px}
footer{padding:24px 0}#state{font-weight:600;color:#086450}.secondary{background:#e4f5ef;color:#135945}
@media(max-width:820px){.grid{grid-template-columns:1fr}section{padding:18px}nav{gap:10px}nav span{display:none}main{padding:22px 0}.actions{gap:10px}nav a{font-size:14px}}
</style></head>
<body><header><nav><strong><svg width="32" height="36" viewBox="0 0 32 38" aria-hidden="true"><path fill="#007763" d="M16 38Q0 23 0 16a16 16 0 1 1 32 0Q32 23 16 38"/><path stroke="white" stroke-width="3" fill="none" d="M9 22V10l7 8 7-8v12"/></svg>MUHİT <span>Analiz API · v1</span></strong><a href="#routes">Uç noktalar</a><a href="/health">Durum</a></nav></header>
<main>
<div class="line"><h1>Erzincan bölge analizi</h1><span id="state">Bağlanıyor…</span></div>
<div class="line url"><code id="url"></code><button id="copy">API adresini kopyala</button></div>
<div class="grid"><section><div class="line"><h2>Fırsat puanları</h2><select id="kind" aria-label="İşletme türü"><option value="stationery">Kırtasiye</option><option value="cafe" selected>Kafe</option><option value="pastry">Pastane</option></select></div>
<p id="info"></p><div id="list" aria-live="polite"></div>
<small>Yeni rakip senaryosu her bölge için ayrı hesaplanır. Eksik harita kayıtları puanı etkiler. Bu bir kâr tahmini değildir.</small></section>
<section><h2>Saha bildirimi</h2>
<label>Bölge<select id="zone"></select></label>
<label>Gözlem<input id="note" maxlength="240" value="Burada ders çalışacak kafe lazım."></label>
<small>Kişisel bilgi girmeyin. Metin yalnızca sınıflandırılır.</small>
<div class="actions" style="margin-top:14px"><button id="guess">Metni analiz et</button></div><output id="result" aria-live="polite"></output>
<div hidden id="choice"><label>İhtiyaç duyulan hizmet<select id="cat"><option value="">Kategori seçin</option><option value="stationery">Kırtasiye</option><option value="cafe">Kafe</option><option value="pastry">Pastane</option></select></label>
<small>Onayınız herkese açık demo puanını 24 saat etkileyebilir. Aynı cihaz ve konu için tek kayıt sayılır.</small>
<button id="send" style="margin-top:12px">İhtiyacı onayla ve gönder</button></div>
<output id="status" aria-live="polite"></output>
<p><a id="raw" href="/v1/dashboard?category=cafe">Ham JSON verisini aç</a></p>
</section></div>
<section id="routes"><h2>API bağlantıları</h2><p>GET bağlantılarını tarayıcıda açabilirsiniz. POST örnekleri için JavaScript kullanın.</p>
<div id="links"></div>
<details><summary>POST /v1/interpret · Türkçe metin analizi</summary><pre id="p1"></pre></details>
<details><summary>POST /v1/reports · Onaylanan ihtiyacı gönder</summary><pre id="p2"></pre></details>
</section>
<footer><small id="source"></small> <a href="https://www.openstreetmap.org/copyright">© OpenStreetMap contributors · ODbL</a> · <a href="/v1/snapshot">Veri seti</a></footer>
</main>
<script>
const $=id=>document.getElementById(id),base=location.origin
$('url').textContent=base
$('copy').onclick=async()=>{try{await navigator.clipboard.writeText(base);$('copy').textContent='Kopyalandı'}catch{$('copy').textContent='Adresi seçip kopyalayın'}}
async function api(path,data){
 const r=await fetch(path,data?{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(data)}:{})
 const d=await r.json();if(!r.ok)throw Error(d.error||'Bağlantı hatası');return d
}
let busy=false
async function refresh(){
 if(busy)return
 busy=true
 try{
  const cat=$('kind').value,path='/v1/dashboard?category='+cat
  const d=await api(path)
  if(cat!==$('kind').value){setTimeout(refresh,0);return}
  $('state').textContent='API çalışıyor'
  $('raw').href=path
  $('info').textContent=d.regions.length+' bölge · '+d.meta.radiusM+' m yarıçap · '+d.meta.uniquePoints+' kayıt'
  $('source').textContent='Harita verisi '+new Date(d.meta.importedAt).toLocaleDateString('tr-TR')+' · '
  if(!$('zone').options.length){for(const z of d.regions)$('zone').add(new Option(z.name,z.id));$('zone').value='2'}
  $('list').replaceChildren()
  for(const r of d.items){
   const a=document.createElement('article')
   const row=document.createElement('div');row.className='line'
   const title=document.createElement('b');title.textContent=r.name
   const score=document.createElement('strong');score.textContent=r.score===null?'—':r.score+' / 100'
   row.append(title,score);a.append(row)
   if(r.score!==null){const v=document.createElement('progress');v.max=100;v.value=r.score;a.append(v)}
   const info=document.createElement('small')
   info.textContent=r.score===null?'Veri yetersiz':r.schools+' okul · '+r.competitors+' rakip kaydı · '+r.reports+' bildirim · +1 rakiple '+r.oneMoreScore+' puan'
   a.append(info);$('list').append(a)
  }
 }catch{$('state').textContent='API yanıtı alınamadı'}finally{busy=false}
}
$('kind').onchange=refresh;refresh();setInterval(()=>{if(!document.hidden)refresh()},15000)
function reset(){$('choice').hidden=true;$('result').textContent='';$('status').textContent=''}
$('note').oninput=reset;$('zone').onchange=reset
$('guess').onclick=async()=>{
 reset();const text=$('note').value
 try{
 const r=await api('/v1/interpret',{text});if(text!==$('note').value)return
 $('cat').value=r.category||''
 $('result').textContent=r.canSuggestNeed?'Olası ihtiyaç · '+$('cat').selectedOptions[0].text:r.intent==='not_need'?'İhtiyaç doğrulanmadı. Metni kontrol edin.':'Tür veya niyet belirsiz. Gerçek bir ihtiyaç varsa elle seçin.'
 $('choice').hidden=r.intent==='not_need'
 }catch(e){$('result').textContent=e.message}
}
$('send').onclick=async()=>{
 if(!$('cat').value){$('status').textContent='Önce kategori seçin.';return}
 $('send').disabled=true
 try{
 const clientId=localStorage.getItem('muhit-v1')||crypto.randomUUID()
 localStorage.setItem('muhit-v1',clientId)
 const d=await api('/v1/reports',{zone:Number($('zone').value),category:$('cat').value,clientId,confirmed:true})
 $('status').textContent=d.status==='accepted'?'Kaydedildi.':'Aynı bildirim daha önce kaydedildi.'
 $('kind').value=d.item.category;$('choice').hidden=true;await refresh()
 }catch(e){$('status').textContent=e.message}finally{$('send').disabled=false}
}
for(const path of ['/health','/v1/dashboard?category=cafe','/v1/regions','/v1/points?zone=2','/v1/opportunities?category=stationery&extra=1','/v1/family','/v1/snapshot']){
 const p=document.createElement('p'),a=document.createElement('a');a.href=path;a.textContent='GET '+path;a.style.overflowWrap='anywhere';p.append(a);$('links').append(p)
}
$('p1').textContent='await fetch("'+base+'/v1/interpret", {\n  method:"POST", headers:{"Content-Type":"application/json"},\n  body:JSON.stringify({text:"Kafe lazım"})\n}).then(r=>r.json())'
$('p2').textContent='// Kullanıcı onayladıktan sonra\nconst clientId=localStorage.getItem("muhit-v1") || crypto.randomUUID()\nlocalStorage.setItem("muhit-v1",clientId)\nawait fetch("'+base+'/v1/reports", {\n  method:"POST", headers:{"Content-Type":"application/json"},\n  body:JSON.stringify({zone:2,category:"cafe",clientId,confirmed:true})\n}).then(r=>r.json())'
</script></body></html>`
