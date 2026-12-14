import snapshot from '../data/snapshot.json' with {type:'json'}
import rents from '../data/rents.json' with {type:'json'}
import {meters} from './geo.mjs'
export {snapshot}
export const categories=[
 {id:'stationery',name:'Kırtasiye / fotokopi',school:.25,university:.50},
 {id:'cafe',name:'Kafe',school:.1,university:.7},
 {id:'pastry',name:'Pastane / tatlıcı',school:.2,university:.1}
]
export const regions=snapshot.regions.map(z=>{
 const points=snapshot.points.map(p=>({...p,distanceM:meters(p,z)})).filter(p=>p.distanceM<=snapshot.radiusM).sort((a,b)=>a.distanceM-b.distanceM)
 const counts={},nearest={}
 for(const kind of ['school','university','stationery','market','cafe','pastry','mall','bakery','library','restaurant','pharmacy']){
  const items=points.filter(p=>p.kind===kind)
  counts[kind]=items.length
  nearest[kind]=items[0]?.distanceM??null
 }
 const rent=rents[z.id]
 const validRent=rent&&Number.isFinite(rent.monthlyTRY)&&rent.monthlyTRY>0&&rent.source&&rent.date
 return {...z,pointCount:points.length,coverage:points.length<5?'insufficient':points.length<20?'limited':'mapped',
  counts,nearest,rent:validRent?rent:null,points}
})
export const publicRegions=regions.map(({points,...r})=>r)
export const meta={version:'1.0',city:'Erzincan',radiusM:snapshot.radiusM,source:snapshot.source,license:snapshot.license,
 sourceUrl:snapshot.url,importedAt:snapshot.importedAt,uniquePoints:snapshot.points.length,
 warning:'Harita kayıtları eksik olabilir. Puan satış veya kâr olasılığı değildir. Bölgeler kesişebilir. Mesafeler kuş uçuşudur.'}
export function evaluate(z,cat,n=0,extra=0){
 const count=z.counts[cat.id]
 // Distance weight falls from 1 at the centre to 0.5 at the boundary.
 const weight=m=>1-m/(2*meta.radiusM)
 const schools=z.points.filter(p=>p.kind==='school').reduce((a,p)=>a+weight(p.distanceM),0)
 const campus=z.nearest.university==null?0:weight(z.nearest.university)
 const demand=1-Math.exp(-(schools*cat.school+campus*cat.university))
 const bonus=3*Math.min(5,Math.max(0,n))
 const estimate=k=>z.coverage==='insufficient'?null:Math.round(85*demand*3/(3+count+k)+bonus)
 const warnings=[]
 if(z.coverage==='insufficient')warnings.push('Beşten az kayıt var. Bu bölgeyi puanlamadık.')
 if(!count)warnings.push('Bu kategoride kayıt bulunamadı. Sahada doğrulama gerekli.')
 if(n)warnings.push('Kullanıcı bildirimleri bağımsız doğrulamadan geçmedi.')
 return {zone:z.id,name:z.name,lat:z.lat,lon:z.lon,category:cat.id,coverage:z.coverage,
  score:estimate(extra),currentScore:estimate(0),oneMoreScore:estimate(1),extra,
  competitors:count,schools:z.counts.school,universityPresent:!!z.counts.university,
  schoolWeight:+schools.toFixed(3),campusWeight:+campus.toFixed(3),demandIndex:+demand.toFixed(3),reports:n,reportBonus:bonus,
  reasons:[z.counts.school+' okul kaydı',z.counts.university?'Üniversite kaydı var':'Üniversite kaydı bulunamadı',
    count+' rakip kaydı',n+' bildirim (+'+bonus+' puan)'],warnings}
}
const byScore=(a,b)=>(b.score??-1)-(a.score??-1)||a.zone-b.zone
export function rank(category,totals,extra=0){
 const cat=categories.find(c=>c.id===category)
 return regions.map(z=>evaluate(z,cat,totals[z.id+':'+category]||0,extra)).sort(byScore)
}
export function family(budget=null){
 const result=regions.map(z=>{
  const d={school:z.nearest.school,stationery:z.nearest.stationery,market:z.nearest.market}
  const known=Object.values(d).filter(v=>v!=null).length
  const near=m=>m==null?0:Math.max(0,1-m/1000)
  const score=known===0||z.coverage==='insufficient'?null:Math.round(50*near(d.school)+25*near(d.stationery)+25*near(d.market))
  const budgetStatus=budget===null?'not_requested':!z.rent?'unknown':z.rent.monthlyTRY<=budget?'within':'above'
  return {zone:z.id,name:z.name,lat:z.lat,lon:z.lon,nearestM:d,known,score,rent:z.rent,budgetStatus}
 }).sort(byScore)
 return {meta,budget,items:budget===null?result:result.filter(r=>r.budgetStatus==='within'),
 unknownRent:result.filter(r=>!r.rent).map(r=>r.zone),
 note:'Erişim puanında yalnız haritada bulunan hizmetler katkı verir. Eksik mesafeler null. Kirası bilinmeyenler bütçe filtresinden geçmez.'}
}
