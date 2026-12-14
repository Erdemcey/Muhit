import radii from '../data/v4/radii.json' with {type:'json'}
import ext from '../data/v4/context.json' with {type:'json'}
import access from '../data/v4/access.json' with {type:'json'}
import stats from '../data/v4/stats.json' with {type:'json'}
import science from '../data/v4/science.json' with {type:'json'}
import rules from '../data/v4/rules.json' with {type:'json'}
export {rules,stats,science,ext,access}
import index from '../data/areas.json' with {type:'json'}
import {cities,tenders} from './national.mjs'
import {meters} from './geo.mjs'
import {parse,guard,sectors,choices} from './intent.mjs'
import {normalize} from './nlp.mjs'
const features={school:'okul',university:'üniversite / yüksekokul',park:'park',library:'kütüphane',mall:'AVM / mağaza',market:'market',hotel:'otel',pharmacy:'eczane',kindergarten:'anaokulu',bank:'banka',hospital:'hastane',playground:'oyun alanı',clothing:'giyim mağazası',restaurant:'yemek işletmesi',cafe:'kafe'}
const round=n=>Math.round(n*10)/10
const money=n=>n.toLocaleString('tr-TR',{maximumFractionDigits:2})+' TL'
const kinds=[...index.kinds,...ext.extra]
Object.assign(features,Object.fromEntries(choices.map(c=>[c.id,c.label])),{dog_park:'köpek parkı',marketplace:'pazar',museum:'müze',transit:'durak',mainRoad:'ana yol',parking:'otopark'})
const column=Object.fromEntries(kinds.map((x,i)=>[x,i]))
const summary={version:'4.1',radiusOptionsM:[400,800,1500],cityCount:cities.length,areaCount:index.areas,poiCount:ext.total,merged:ext.merged,populationYear:stats.year,sectorCount:choices.length,
 radiusM:800,snapshot:index.date,source:index.source,sourceUrl:'https://www.openstreetmap.org/copyright',
 model:'24 benzer çevre (il dışı kNN) + ağırlıklı karar puanı',listingSnapshot:'2026-12-14',
 caveat:'Sayılar harita kesitine aittir. Talep, satış veya kâr ölçülmedi.'}
export function menu(){return {meta:summary,items:choices}}
const store=new Map()
function prepare(city,radiusM){
 const key=city.id+'-'+radiusM
 if(store.has(key))return store.get(key)
 const raw=radiusM===800?null:atob(radii[radiusM][city.id])
 const read=n=>raw.charCodeAt(n*2)+256*raw.charCodeAt(n*2+1)
 const data=index.data[city.id]
 const delta=atob(ext.data[city.id].delta),patch=[]
 const u=i=>delta.charCodeAt(i)+256*delta.charCodeAt(i+1)
 for(let i=0;i<delta.length;i+=7)(patch[u(i)]??=[]).push([delta.charCodeAt(i+2),u(i+3),u(i+5)])
 const rows=data.areas.map(([lat,lon,name,d,encoded],i)=>{
  const bytes=atob(encoded)
  const counts=Object.fromEntries(index.kinds.map((k,j)=>[k,bytes.charCodeAt(j)]))
  const expected={}
  for(const [j,k] of kinds.entries()){
   const o=32+j*2
   expected[k]=j<32?(bytes.charCodeAt(o)+256*bytes.charCodeAt(o+1))/10:0
   counts[k]??=0
  }
  for(const [k,n,e] of patch[i]||[]){counts[kinds[k]]=n;expected[kinds[k]]=e/10}
  const a=access.data[city.id+'-'+i]
  const transport=Object.fromEntries(access.meta.fields.map((k,j)=>[k,a[j]]))
  counts.transit=a[1]||0
  if(raw){
   const start=i*(2*kinds.length+1)
   for(let j=0;j<kinds.length;j++){
    counts[kinds[j]]=read(start+j)
    expected[kinds[j]]=read(start+kinds.length+1+j)/10
   }
   counts.transit=read(start+kinds.length)
  }
  transport.transitCount=counts.transit
  counts.mainRoad=+(a[2]!=null&&a[2]<=radiusM)
  counts.parking=+(a[4]!=null&&a[4]<=radiusM)
  return {transport,expected,id:city.id+'-'+i,lat,lon,name,district:city.districts[d]??null,counts,total:Object.values(counts).reduce((a,b)=>a+b,0),bytes}
 })
 if(store.size>=5)store.delete(store.keys().next().value)
 store.set(key,rows)
 return rows
}
function cityPoints(city,sector){
 const field=column[sector.id],extra=ext.data[city.id],skip=new Set(extra.omit[field]),s=atob(index.data[city.id].points[field]||extra.points[field]||'')
 const val=i=>(s.charCodeAt(i)+s.charCodeAt(i+1)*256+s.charCodeAt(i+2)*65536)/100000
 const result=[]
 for(let i=0;i<s.length;i+=6)if(!skip.has(i/6))result.push({id:city.id+'-'+field+'-'+i/6,lat:val(i),lon:val(i+3)})
 return result
}
export function competitors(q){
 const city=cities.find(c=>c.id===Number(q.city)||normalize(c.name)===normalize(String(q.city)))
 const sector=sectors.find(c=>c.id===q.sector)
 guard(city&&sector,'city veya sector hatalı.')
 const start=Number(q.offset??0),limit=Number(q.limit??250)
 guard(Number.isInteger(start)&&start>=0&&Number.isInteger(limit)&&limit>=1&&limit<=500,'Sayfalama sınırı 1–500.')
 const points=cityPoints(city,sector)
 return {city:city.name,sector:sector.id,total:points.length,items:points.slice(start,start+limit),nextOffset:start+limit<points.length?start+limit:null,source:summary.source}
}
const fmt=n=>n.toLocaleString('tr-TR')

const mean=a=>a.length?a.reduce((x,y)=>x+y,0)/a.length:0
function rank(row,intent){
 const {sector,focus,avoidKeys,profile,city}=intent,c=row.counts,t=row.transport
 const family=profile==='family'
 const supply=c[sector.id]||0,expected=row.expected[sector.id]||0
 const context=sector.context.filter(k=>k!==sector.id)
 const focusMatches=focus.filter(k=>avoidKeys.includes(k)?!c[k]:c[k]>0).length
 const base=mean(context.map(k=>1-Math.exp(-c[k]/(family||k==='university'?1:2))))
 const demand=focus.length?.53*base+.47*focusMatches/focus.length:base
 const gap=Math.max(0,expected-supply)/(1+expected)
 const districtStats=stats.provinces[city.id].districts[row.district]??null
 const density=districtStats?Math.min(1,Math.log1p(districtStats.density)/9):.5
 const logistics=intent.truck||['bakery','furniture','doityourself','car_dealership','carwash'].includes(sector.id)
 const proximity=m=>m==null||m>intent.radiusM?0:Math.exp(-m/600)
 const mobility=logistics&&access.meta.roadsLoaded?.5*proximity(t.mainRoadM)+.3*proximity(t.serviceRoadM)+.2*proximity(t.parkingM):.7*proximity(t.transitM)+.3*proximity(family?t.crossingM:t.parkingM)
 const near=[]
 for(const p of intent.points){
  if(Math.abs(p.lat-row.lat)>.014||Math.abs(p.lon-row.lon)>.019)continue
  const d=meters(p,row)
  if(d<=1500)near.push({p,d})
 }
 const inner=near.filter(x=>x.d<=intent.radiusM),short=inner.filter(x=>x.d<=300).length
 const distance=inner.length?Math.min(...inner.map(x=>x.d)):null
 const clustered=inner.filter(x=>inner.some(y=>y!==x&&meters(x.p,y.p)<=120)).length
 const cluster=inner.length?clustered/inner.length:0
 const pressure=inner.reduce((s,x)=>s+Math.exp(-x.d/450),0)
 const relief=1/(1+pressure*(1-.15*cluster))
 const competition=family?null:{rivalCount300:short,radiusM:intent.radiusM,rivalCount:supply,rivalCount800:near.filter(x=>x.d<=800).length,rivalCount1500:near.length,nearestM:distance,meanDistanceM:inner.length?Math.round(mean(inner.map(x=>x.d))):null,clusterPct:round(cluster*100),cityAverage:intent.average,cityAverage800:intent.originalAverage,perKm2:round(supply/(Math.PI*(intent.radiusM/1000)**2))}
 const complement=mean(context.slice(-2).map(k=>Math.min(1,c[k]/3)))
 const strength=.55+.45*Math.min(1,Math.log1p(row.total)/Math.log(42))
 const branchDistance=intent.branch?meters(row,intent.branch):null
 const expansion=branchDistance===null?relief:Math.min(1,branchDistance/2500)
 const weights={entrepreneur:[36,22,15,14,6,7,0],merchant:[32,17,12,16,6,17,0],branch:[30,16,12,14,7,6,15],planning:[26,36,14,12,9,3,0],family:[80,0,0,20,0,0,0]}[profile]
 const factors=Object.fromEntries(['context','gap','competitionRelief','access','districtDensity','complements','expansion'].map((k,i)=>[k,round([demand,gap,relief,mobility,density,complement,expansion][i]*weights[i]*strength)]))
 const score=round(Object.values(factors).reduce((a,b)=>a+b))
 return {row,demand,gap,expected,supply,score,focusMatches,competition,districtStats,branchDistance,factors}
}
function choose(rows,limit){
 const selected=[]
 for(const x of rows){
  if(selected.every(y=>meters(y.row,x.row)>=900))selected.push(x)
  if(selected.length===limit)break
 }
 return selected
}
function bread(ctx,district){
 if(ctx.sector.id!=='bakery'||ctx.mode!=='production')return null
 const b=rules.bakeryThresholds,high=ctx.capacity>=b.dailyKg
 const k=b.metroCityIds.includes(ctx.city.id)?'metro':district==='Merkez'?'province':'district'
 return {minAreaM2:(high?b.high:b.low)[k],heightM:high?b.highMinHeightM:null,capacityKg:ctx.capacity||null,zone:b.classes[k],scope:b.scope}
}
function explain(x,intent){
 const {row,score,supply,expected,gap,focusMatches,competition,districtStats,factors,branchDistance}=x
 const {id,name,district,lat,lon,total,counts,transport:t}=row
 const family=intent.profile==='family',k=intent.sector.id
 const keys=[...new Set([...intent.focus,...intent.sector.context])]
 const evidence=Object.fromEntries(keys.map(key=>[key,counts[key]]))
 const present=keys.filter(key=>counts[key])
 const reasons=[intent.radiusM+' m içinde '+present.slice(0,6).map(key=>counts[key]+' '+features[key]).join(', ')+'.']
 const opportunities=[],risks=[]
 if(family){
  reasons.push('Günlük ihtiyaçlar için '+intent.sector.context.filter(a=>counts[a]).length+' farklı hizmet türü '+intent.radiusM+' m içinde.')
  if(counts.school&&counts.park)opportunities.push('Okul ve park aynı çevrede. Gündelik rotaları birleştirebilirsiniz.')
  if(counts.market&&counts.pharmacy)opportunities.push('Market ve eczane aynı erişim alanında.')
  const missing=intent.sector.context.filter(a=>!counts[a]).map(a=>features[a])
  if(missing.length)risks.push(intent.radiusM+' m dışındaki seçenekleri de araştırın — '+missing.join(', ')+'.')
  risks.push('Okulun kayıt bölgesini ve yaya geçişlerini yerinde kontrol edin.')
 }else{
  reasons.push('Benzer 24 çevrede kırpılmış ortalama '+fmt(expected)+', burada '+supply+' '+intent.sector.label+' kaydı var.')
  reasons.push(intent.radiusM+' m içinde '+supply+' rakip var. Aynı yarıçapta il ortalaması '+fmt(competition.cityAverage)+'.')
  if(gap&&expected>=1)opportunities.push('Benzer çevrelere göre '+fmt(round(expected-supply))+' daha az işletme kaydı var. Hizmet açığını sahada sınayın.')
  else risks.push('Benzer çevrelerle karşılaştırma belirgin bir arz açığı göstermiyor.')
  if(competition.nearestM!=null)(competition.nearestM<=300?risks:opportunities).push('En yakın aynı tür işletme '+competition.nearestM+' m uzakta.')
  if(competition.clusterPct>=50)risks.push('Rakiplerin %'+fmt(competition.clusterPct)+' kadarı başka bir rakibe 120 m içinde. Bu kümelerin dışındaki sokakları karşılaştırın.')
  if(['cafe','restaurant','stationery','bookshop','bakery'].includes(k)&&(counts.school||counts.university)){
   opportunities.push('Eğitim noktaları çevresinde ders giriş ve çıkış saatlerini değerlendirin.')
   risks.push('Tatillerde öğrenci hareketi azalabilir.')
  }
  if(branchDistance!=null)(branchDistance<2*intent.radiusM?risks:opportunities).push('Mevcut şubeye uzaklık '+fmt(branchDistance)+' m. Müşteri alanlarının örtüşmesini kontrol edin.')
  if(intent.truck||k==='bakery')risks.push('Kamyon için güzergâh izni, dönüş çapı ve yükleme cebini teslimat saatinde teyit edin.')
  if(t.mainRoadM!=null)reasons.push('En yakın ana yol '+t.mainRoadM+' m, kuş uçuşu.')
  risks.push(rules.sectors[k].field[0])
 }
 if(t.transitM!=null)(t.transitM<=400?opportunities:risks).push('En yakın toplu taşıma noktası kuş uçuşu '+t.transitM+' m.')
 if(focusMatches<intent.focus.length)risks.push('Şu tercihler tam karşılanmadı — '+intent.focus.filter(a=>intent.avoidKeys.includes(a)?counts[a]:!counts[a]).map(a=>features[a]).join(', ')+'.')
 if(!opportunities.length)opportunities.push('Yakındaki '+features[present[0]]+' çevresini yerinde inceleyin.')
 const b=bread(intent,district),spec=rules.sectors[k]
 if(b)risks.push('Standart yeni ekmek üretimi için ön eleme sınırı '+b.minAreaM2+' m². Kapasite ve belediye statüsünü teyit edin.')
 const businessFit=family?null:{status:'conditional',bakery:b,operations:spec.operations,field:spec.field,requirements:[...rules.common,...spec.legal].filter(a=>k!=='bakery'||!a.startsWith('bread')||intent.mode==='unknown'||intent.mode==='production'||intent.mode==='finish'&&a==='breadRegistration').map(a=>({id:a,...rules.checks[a],source:rules.sources[rules.checks[a].sourceId]}))}
 return {id,name,district,lat,lon,radiusM:intent.radiusM,score,supply,expectedSupply:expected,gapIndex:round(gap*100),gapSignal:expected>=1&&gap>0?'below_peers':'not_established',contextIndex:round(x.demand*100),coverage:total<18?'limited':'partial',poiCount:total,evidence,reasons,opportunities,risks,propertyIds:[],competition,access:t,districtStats,factors,businessFit,branchDistance}
}
function validateOffer(r,city,i,deal){
 guard(r&&typeof r.id==='string'&&/^[a-zA-Z0-9_-]{1,140}$/.test(r.id),'Aday kimliği hatalı.')
 guard(['shop','shop_office','restaurant','office','home'].includes(r.kind)&&r.city===city.id,'Taşınmaz türünü ve plaka kodunu kontrol edin.')
 guard(['sale','rent'].includes(r.deal)&&(r.deal==='rent'?['month','year'].includes(r.period):r.period==='total'),'Adayın bedel dönemi hatalı.')
 guard(Number.isFinite(r.amountTRY)&&r.amountTRY>0&&r.amountTRY<1e12&&(r.areaM2==null||Number.isFinite(r.areaM2)&&r.areaM2>0),'Aday bedelini veya alanını kontrol edin.')
 guard(Number.isFinite(r.lat)&&Number.isFinite(r.lon)&&r.lat>35.5&&r.lat<42.5&&r.lon>25.5&&r.lon<45&&meters(r,city)<350000,'Konum hatalı.')
 guard(['exact','street','complex','approximate','neighborhood','district'].includes(r.precision)&&typeof r.expiresAt==='string'&&/^\d{4}-\d{2}-\d{2}T.+(?:Z|[+-]\d{2}:\d{2})$/.test(r.expiresAt)&&Number.isFinite(Date.parse(r.expiresAt)),'precision ve expiresAt gerekli.')
 return {id:r.id,city:city.id,district:String(r.district||'').slice(0,70),areaM2:r.areaM2??null,kind:r.kind,deal:r.deal,period:r.period,
 amountTRY:r.amountTRY,lat:r.lat,lon:r.lon,precision:r.precision,expiresAt:r.expiresAt,priceType:'supplied',source:'İstemci adayı · doğrulanmadı',inputIndex:i}
}
function matchOffers(context,locations,custom,now){
 const {city,sector,deal,budget,minArea,district}=context
 const supplied=custom.map((r,i)=>validateOffer(r,city,i,deal))
 const seen=new Set(),matched=[],others=[]
 const excluded={expired:0,deal:0,kind:0,budget:0,area:0,district:0,duplicate:0}
 const pool=[...tenders.filter(t=>t.city===city.id),...supplied]
 for(const r of pool){
  const net=r.period==='year'?r.amountTRY/12:r.amountTRY
  const minimum=bread(context,r.district)?.minAreaM2||0
  const field=seen.has(r.id)?'duplicate':Date.parse(r.expiresAt)<=now?'expired':r.deal!==deal?'deal':
    (sector.id==='family'?r.kind!=='home':!(['shop','shop_office'].includes(r.kind)||r.kind==='restaurant'&&sector.id==='restaurant')||['hotel','camp_site'].includes(sector.id))?'kind':
    district&&district!==r.district?'district':budget!==null&&net>budget?'budget':(r.areaM2??0)<Math.max(minArea,minimum)?'area':null
  if(field){excluded[field]++;continue}
  seen.add(r.id)
  const close=locations.map(l=>({l,d:meters(l,r)})).sort((a,b)=>a.d-b.d)[0]
  const within=close&&close.d<=context.radiusM&&['exact','street','complex'].includes(r.precision)
  const terms=[r.priceType==='auction_estimate'?'İhale muhammen bedeli kesin fiyat değildir.':'Şartları ilan sahibinden doğrulayın.',
    sector.id==='family'?'Konutun teslim durumunu ve toplam masrafı teyit edin.':'Seçilen faaliyete izin verildiğini ve ruhsat koşullarını doğrulayın.']
  if(within&&r.district&&close.l.district&&r.district!==close.l.district)terms.push('Yakındaki referans noktası komşu ilçede.')
  if(r.precision!=='exact')terms.push('Referans konumu yaklaşık. Kapı konumu doğrulanmadı.')
  const p={...r,priceTRY:Math.round(net*100)/100,unit:deal==='rent'?'TRY/month':'TRY',locationId:within?close.l.id:null,
   distanceM:within?close.d:null,match:within?(r.precision==='exact'?'point':'approximate'):'city_only',risks:terms,
   score:within?round(.7*close.l.score+.2*(budget?100*(1-net/budget):50)+.1*(r.areaM2?Math.min(100,r.areaM2):50)):null}
  if(within){matched.push(p);close.l.propertyIds.push(p.id)}else others.push(p)
 }
 matched.sort((a,b)=>b.score-a.score||a.priceTRY-b.priceTRY)
 return {properties:matched,bestProperty:matched[0]??null,otherProperties:others.sort((a,b)=>a.priceTRY-b.priceTRY),propertyCheck:{records:pool.length,excluded,
 status:matched.length?'potential_match':others.length?'city_only':'none',note:matched.length?'Adayların kullanım iznini yerinde teyit edin.':others.length?'Aynı ilde aday var fakat seçilen '+context.radiusM+' m çevresinde konumu doğrulanamadı.':'Bu filtrelerde eşleşen kayıt yok. İlan kapsamı sınırlı.'}}
}
export function analyze(input,now=Date.now()){
 const ctx=parse(input)
 const radiusM=input.radiusM===undefined?800:input.radiusM
 guard(summary.radiusOptionsM.includes(radiusM),'radiusM metre olarak 400, 800 veya 1500 olmalı.')
 ctx.radiusM=radiusM
 const {city,district,sector,deal,budget,minArea,focus,avoid,assumedDeal}=ctx
 const intent={radiusM,profile:ctx.profile,avoidKeys:ctx.avoidKeys,bakeryMode:sector?.id==='bakery'?ctx.mode:null,city:city?.name??null,cityId:city?.id??null,district,sector:sector?.id??null,sectorLabel:sector?.label??null,deal,budget,minArea,focus,avoid,assumedDeal}
 const base={meta:{...summary,radiusM},intent}
 if(ctx.question)return {...base,status:'clarify',reply:ctx.question,question:{field:ctx.field,options:ctx.options},locations:[],properties:[],otherProperties:[],competitors:[]}
 const custom=input.candidates??[]
 guard(Array.isArray(custom)&&custom.length<=40,'En fazla 40 aday gönderilebilir.')
 const count=input.limit??3
 guard(Number.isInteger(count)&&count>=1&&count<=6,'limit 1–6 olmalı.')
 const family=ctx.profile==='family'
 const points=family?[]:cityPoints(city,sector)
 ctx.points=points
 ctx.average=round(mean(prepare(city,radiusM).map(x=>x.counts[sector.id]||0)))
 ctx.originalAverage=radiusM===800?ctx.average:round(mean(prepare(city,800).map(x=>x.counts[sector.id]||0)))
 if(input.branch){guard(Number.isFinite(input.branch.lat)&&Number.isFinite(input.branch.lon)&&meters(input.branch,city)<350000,'Şube konumu geçersiz.');ctx.branch=input.branch}
 const rows=prepare(city,radiusM).filter(r=>!district||r.district===district)
 const scores=rows.map(r=>rank(r,ctx)).sort((a,b)=>b.score-a.score||b.row.total-a.row.total)
 const pool=scores.filter(x=>x.demand>0&&sector.context.some(k=>x.row.counts[k]>0))
 const focused=focus.length?pool.filter(x=>x.focusMatches===focus.length):pool
 const eligible=focused.length?focused:pool
 const selected=choose(eligible,count)
 // Keep the top area. When possible add a property-linked alternative to the shortlist.
 if(count>1&&selected.length){
  const available=matchOffers(ctx,[],custom,now).otherProperties.filter(p=>['street','complex','exact'].includes(p.precision))
  const linked=x=>available.some(p=>meters(p,x.row)<=radiusM)
  if(available.length&&!selected.some(linked)){
   const keep=selected.slice(0,count-1)
   const alternative=eligible.find(x=>linked(x)&&keep.every(y=>meters(x.row,y.row)>=900))
   if(alternative){alternative.nearOffer=true;selected.splice(keep.length,1,alternative)}
  }
 }
 const locations=selected.map(x=>({...explain(x,ctx),selection:x.nearOffer?'property_alternative':'area_rank'}))
 const comp=[]
 for(const p of points){
  const ids=locations.filter(z=>meters(z,p)<=radiusM).map(z=>z.id)
  if(ids.length)comp.push({...p,locationIds:ids})
 }
 const offers=matchOffers(ctx,locations,custom,now)
 const top=locations[0]
 const {districts,...province}=stats.provinces[city.id]
 const cityContext={year:stats.year,province,scienceCentres:science.items[city.id]||[],scienceSource:science.source}
 const balance=scores.map(x=>({id:x.row.id,name:x.row.name,lat:x.row.lat,lon:x.row.lon,score:x.score,supply:x.supply,expected:x.expected,belowPeers:x.gap>0&&x.expected>=1}))
 let scenario=null
 if(input.economics&&!family){
  const {fixedCosts,unitMargin,dailyOrders,days}=input.economics
  guard([fixedCosts,unitMargin,dailyOrders,days].every(x=>Number.isFinite(x)&&x>0&&x<=1e9)&&Number.isInteger(days)&&days<=31,'Gider, katkı, günlük satış ve ayda açık gün sayısını kontrol edin.')
  scenario={breakEvenDaily:Math.ceil(fixedCosts/(unitMargin*days)),monthlyContribution:[.8,1,1.2].map(k=>Math.round(k*dailyOrders*unitMargin*days-fixedCosts)),basis:'Girilen sabit gider (kira dahil) ve birim katkı ile −%20, temel, +%20 satış varsayımı.'}
 }
 let reply=top?(district||city.name)+' için '+rows.length+' çevreyi karşılaştırdım. İlk inceleme alanı '+top.name+'. '+top.reasons[1]:'Bu talebe uygun bir bölge sıralamak için yeterli kayıt yok.'
 if(assumedDeal&&top)reply+=' Kiralık varsaydım.'
 if(!focused.length&&focus.length&&top)reply+=' Yakınlık şartını sağlayan nokta bulamadım. Gösterilenler alternatif.'
 if(locations.some(x=>x.selection==='property_alternative'))reply+=' Son sıraya bir taşınmaza yakın alternatifi ekledim.'
 if(!family&&top&&top.gapSignal==='not_established')reply+=' Belirgin bir hizmet açığı doğrulanmadı.'
 reply+=' '+offers.propertyCheck.note
 return {...base,status:top?'ok':'insufficient_data',reply,cityCenter:{lat:city.lat,lon:city.lon},scannedAreas:rows.length,
  cityContext,scenario,balance:input.includeBalance?balance:undefined,cityCompetitorCount:points.length,competitors:comp.slice(0,250),competitorsTruncated:comp.length>250,competitorUrl:family?null:'/v3/competitors?city='+city.id+'&sector='+sector.id,
  focusSatisfied:!!focused.length,locations,...offers}
}
