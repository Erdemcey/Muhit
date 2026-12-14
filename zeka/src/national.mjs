import geo from '../data/tr-grid.json' with {type:'json'}
import cities from '../data/cities.json' with {type:'json'}
import extra from '../data/v4/offers.json' with {type:'json'}
import previous from '../data/tenders.json' with {type:'json'}
import {meters} from './geo.mjs'
const tenders=[...new Map([...previous,...extra].map(r=>[r.id,r])).values()]
export {cities,tenders,geo}
export const info={version:'2.0',cities:cities.length,districts:cities.reduce((s,p)=>s+p.districts.length,0),
 poiCount:geo.total,poiDate:geo.date,poiSource:geo.source,license:geo.license,citiesSource:'https://turkiyeapi.dev',
 snapshot:'2026-12-14',priceNote:'İhalede muhammen bedel kesin fiyat değildir. Yıllık kira 12’ye bölünür. KDV, ek giderler ve kullanım iznini kaynaktan kontrol edin.',
 precisionNote:'Konum referansları yaklaşık olabilir. exact dışındaki noktalar kapı konumu değildir. Mesafeler kuş uçuşudur.'}
const cache=new Map()
function cell(key){
 if(cache.has(key))return cache.get(key)
 const packed=geo.grid[key]
 if(!packed)return []
 const b=atob(packed),rows=[]
 for(let i=0;i<b.length;i+=4){
  const word=b.charCodeAt(i)|(b.charCodeAt(i+1)<<8)|(b.charCodeAt(i+2)<<16)|(b.charCodeAt(i+3)<<24)
  rows.push({kind:geo.kinds[word>>>28],lat:(Math.floor(key/1000)*10000+((word>>>14)&16383))/100000,lon:((key%1000)*10000+(word&16383))/100000})
 }
 if(cache.size>=16)cache.delete(cache.keys().next().value)
 cache.set(key,rows)
 return rows
}
function check(v,message){if(!v)throw Object.assign(new Error(message),{httpStatus:400})}
function number(v,low,high,key){
 check((typeof v==='number'||typeof v==='string'&&v.trim()!=='')&&Number.isFinite(+v)&&+v>=low&&+v<=high,key+' geçersiz.')
 return +v
}
export function nearby(input){
 const lat=number(input.lat,35.5,42.5,'lat'),lon=number(input.lon,25.5,45,'lon'),radius=number(input.radius??800,200,2000,'radius')
 const counts=Object.fromEntries(geo.kinds.map(k=>[k,0])),nearestM={},items=[]
 for(let i=Math.floor((lat-radius/110000)*10);i<=Math.floor((lat+radius/110000)*10);i++){
  for(let j=Math.floor((lon-radius/80000)*10);j<=Math.floor((lon+radius/80000)*10);j++){
   for(const p of cell(1000*i+j)){
    if(Math.abs(lat-p.lat)>radius/110000||Math.abs(lon-p.lon)>radius/80000)continue
    const distanceM=meters(p,{lat,lon})
    if(distanceM>radius)continue
    counts[p.kind]++
    nearestM[p.kind]=Math.min(nearestM[p.kind]??Infinity,distanceM)
    items.push({...p,distanceM})
   }
  }
 }
 items.sort((a,b)=>a.distanceM-b.distanceM)
 return {lat,lon,radius,total:items.length,counts,nearestM,items:items.slice(0,150),source:geo.source,date:geo.date,coverage:items.length<5?'insufficient':'partial',warning:'En yakın 150 nokta gösterilir. Sıfır kayıt hizmetin olmadığı anlamına gelmez.'}
}
const active=(r,now)=>Date.parse(r.expiresAt)>now
export function catalog(now=Date.now()){
 const records=tenders.filter(t=>active(t,now))
 return {meta:info,active:records.length,items:cities.map(c=>({...c,listings:records.filter(t=>t.city===c.id).length}))}
}
export function listings(input,now=Date.now()){
 const c=cities.find(c=>c.id===Number(input.city))
 check(c,'city alanı için plaka kodu (1–81) gerekli.')
 return {meta:info,city:c,items:tenders.filter(t=>t.city===c.id&&active(t,now))}
}
const types=['home','shop','office','restaurant','shop_office','commercial']
const profiles={
 family:{school:.35,market:.27,park:.18,pharmacy:.12,playground:.08},
 cafe:{university:.3,school:.14,bank:.14,park:.12,mall:.15,hotel:.15},
 stationery:{school:.5,university:.3,library:.2},
 restaurant:{bank:.2,hotel:.2,mall:.2,university:.15,hospital:.15,park:.1},
 pastry:{school:.18,park:.2,market:.22,playground:.2,hotel:.2},
 office:{bank:.4,restaurant:.2,market:.2,cafe:.2}
}
const round=n=>Math.round(n*100)/100
function locationScore(profile,area){
 const weights=profiles[profile]
 if(!area||area.total<5)return null
 let sum=0
 for(const [k,w] of Object.entries(weights)){
  const intensity=1-Math.exp(-area.counts[k]/2)
  const closeness=1-(area.nearestM[k]??area.radius)/area.radius
  sum+=w*(.55*intensity+.45*closeness)
 }
 // No pastry class exists in this national layer. Do not count conventional bakeries as exact rivals.
 if(['cafe','stationery','restaurant'].includes(profile))sum*=.7+.3/(1+area.counts[profile]/3)
 return round(sum*100)
}
function normalizeItem(row,index,c){
 check(row&&typeof row==='object','Aday nesne olmalı.')
 const amountTRY=number(row.amountTRY,1,1e12,'amountTRY')
 const areaM2=row.areaM2==null?null:number(row.areaM2,1,1000000,'areaM2')
 const kind=row.kind,deal=row.deal,period=row.period
 check(types.includes(kind)&&['sale','rent'].includes(deal),'kind veya deal hatalı.')
 check(deal==='rent'?['year','month'].includes(period):period==='total','Bedel dönemi ve işlem uyuşmuyor.')
 const lat=number(row.lat,35.5,42.5,'lat'),lon=number(row.lon,25.5,45,'lon')
 check(Number(row.city)===c.id&&meters(c,{lat,lon})<350000,'İl kodu veya konum uyuşmuyor.')
 check(['exact','complex','street','neighborhood','district','approximate'].includes(row.precision),'precision gerekli.')
 check(typeof row.id==='string'&&/^[\w-]{1,140}$/.test(row.id),'Geçersiz aday kimliği.')
 check(typeof row.expiresAt==='string'&&Number.isFinite(Date.parse(row.expiresAt)),'expiresAt tarihini belirtin.')
 return {id:row.id,city:c.id,kind,areaM2,deal,period,amountTRY,lat,lon,precision:row.precision,
  expiresAt:row.expiresAt,priceType:'supplied',source:'İstemciden gelen aday • doğrulanmadı',district:String(row.district||'').slice(0,64),inputIndex:index}
}
export function optimize(input,provided=null,now=Date.now()){
 const c=cities.find(x=>x.id===Number(input.city))
 check(c,'city alanı için plaka kodu (1–81) gerekli.')
 const {kind,deal}=input
 check(types.includes(kind)&&['rent','sale'].includes(deal),'kind veya deal geçersiz.')
 const profile=input.profile??(kind==='home'?'family':kind==='restaurant'?'restaurant':kind==='office'?'office':'cafe')
 check(Object.hasOwn(profiles,profile)&&(kind==='home'?profile==='family':kind==='office'?profile==='office':kind==='restaurant'?profile==='restaurant':profile!=='family'),'Uygunsuz profil.')
 const budget=number(input.budget,1,1e12,'budget'),minArea=number(input.minArea??0,0,100000,'minArea')
 const priority=input.priority??'balanced'
 check(['balanced','cost','access'].includes(priority),'priority geçersiz.')
 const district=input.district||''
 check(!district||c.districts.includes(district),'İlçe adı bilinmiyor.')
 let rows=tenders.filter(t=>t.city===c.id)
 if(provided!==null){
  check(Array.isArray(provided)&&provided.length>=1&&provided.length<=40,'1–40 aday gönderin.')
  rows=provided.map((x,i)=>normalizeItem(x,i,c))
  check(new Set(rows.map(x=>x.id)).size===rows.length,'Kimlikler benzersiz olmalı.')
 }
 const eligible=[],areas=new Map(),excluded={expired:0,wrongDeal:0,wrongKind:0,district:0,budget:0,area:0,precision:0}
 for(const r of rows){
  const cost=r.period==='year'?r.amountTRY/12:r.amountTRY
  let why=!active(r,now)?'expired':r.deal!==deal?'wrongDeal':!(r.kind===kind||r.kind==='shop_office'&&['office','shop'].includes(kind))?'wrongKind':district&&district!==r.district?'district':cost>budget?'budget':minArea&&(r.areaM2??0)<minArea?'area':String(input.exact)==='1'&&r.precision!=='exact'?'precision':null
  if(why){excluded[why]++;continue}
  const key=r.lat+','+r.lon
  if(!areas.has(key))areas.set(key,r.precision==='district'?null:nearby(r))
  const a=areas.get(key),score=locationScore(profile,a)
  const confidence={exact:1,complex:.85,street:.65,neighborhood:.35,district:0,approximate:.35}[r.precision]
  const access=score==null?50:50+(score-50)*confidence
  eligible.push({...r,priceTRY:round(cost),pricePerM2:r.areaM2?round(cost/r.areaM2):null,
   accessIndex:score,counts:a?.counts??null,nearestM:a?.nearestM??null,
   factors:{saving:round(100*(1-cost/budget)),space:r.areaM2?round(100*Math.min(1,r.areaM2/Math.max(100,minArea*1.5))):50,access:round(access)},
   warnings:[...(r.precision==='exact'?[]:['Konum yaklaşık. Bina girişini teyit edin.']),...(r.priceType==='auction_estimate'?['Muhammen bedel, kesin fiyat değil.']:['Aday verisi kullanıcıdan geldi.']),...(score==null?['Çevre puanı için veri yetersiz.']:[]),...(!r.areaM2?['Alan bilinmiyor.']:[]),...(profile==='pastry'?['Pastane rakip sayısı bu veri setinde yok.']:[])]})
 }
 const weights={balanced:[.4,.25,.35],cost:[.7,.15,.15],access:[.2,.15,.65]}[priority]
 const items=eligible.map(a=>{
  const f=a.factors
  const dominated=eligible.some(b=>b.priceTRY<=a.priceTRY&&b.factors.space>=f.space&&b.factors.access>=f.access&&
   (b.priceTRY<a.priceTRY||b.factors.space>f.space||b.factors.access>f.access))
  return {...a,pareto:!dominated,score:round(weights[0]*f.saving+weights[1]*f.space+weights[2]*f.access),
   reasons:['Bütçeden kalan '+round(budget-a.priceTRY)+' TL',a.areaM2?a.areaM2+' m²':'Alan bilinmiyor',a.accessIndex==null?'Yetersiz çevre verisi':'Çevre göstergesi '+a.accessIndex+'/100']}
 }).sort((a,b)=>b.score-a.score||Number(b.pareto)-Number(a.pareto)||a.priceTRY-b.priceTRY||a.id.localeCompare(b.id))
 const countActive=rows.filter(r=>active(r,now)).length
 return {meta:info,city:c.name,cityId:c.id,kind,deal,budget,minArea,profile,priority,weights:{saving:weights[0],space:weights[1],access:weights[2]},unit:deal==='rent'?'TRY/month':'TRY',
  inventory:countActive,excluded,status:items.length?'ranked':countActive?'no_match':'no_inventory',best:items[0]??null,
  ties:items.filter(r=>r.score===items[0]?.score).map(r=>r.id),items,
  note:!countActive?'Bu ilde süresi geçmemiş ilan yok. Haritadan çevre analizi yapabilirsiniz.':!items.length?'Koşullara uyan ilan bulunamadı.':items.length===1?'Tek uygun aday. Alternatifler arasında seçim yapılmadı.':'Puanlar yalnız listedeki uygun adayları karşılaştırır.'}
}
