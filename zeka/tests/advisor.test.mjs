import {test} from 'node:test'
import assert from 'node:assert/strict'
import {handle} from '../src/api.mjs'
import {analyze,competitors,menu} from '../src/advisor.mjs'
import {parse,sectors} from '../src/intent.mjs'
import {cities} from '../src/national.mjs'
import {chatHtml} from '../src/chat.mjs'
import {meters} from '../src/geo.mjs'
const now=Date.parse('2026-12-14T12:15:00+03:00')
const testCase={city:'Erzincan',text:'Üniversiteye yakın bir kafe açmak istiyorum, aylık kiram en fazla 25 bin TL'}
const konya={city:42,text:'Kafe açmak istiyorum, aylık kiram en fazla 30 bin TL.'}
async function call(payload,status=200){
 const res=await handle(new Request('https://local/v3/analyze',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(payload)}))
 const reply=await res.json()
 assert.equal(res.status,status,reply.error)
 assert.equal(res.headers.get('access-control-allow-origin'),'*')
 return reply
}
test('Sohbet, şehir, yakınlık, sektör, ilçe ve fiyat',async()=>{
 const d=await call(testCase)
 assert.equal(d.status,'ok');assert.equal(d.intent.sector,'cafe');assert.equal(d.intent.budget,25000);assert.equal(d.intent.cityId,24)
 assert.ok(d.locations.length&&d.locations.every(p=>p.evidence.university>0&&p.risks.length&&p.opportunities.length&&p.reasons.length))
 assert.equal(d.properties.length,0);assert.equal(d.bestProperty,null)
 const p=parse({text:'İstanbul Kadıköy’de 50 m² kırtasiye açmak istiyorum. Kira 20.000 TL.'})
 assert.deepEqual([p.city.id,p.district,p.sector.id,p.minArea,p.budget],[34,'Kadıköy','stationery',50,20000])
 assert.equal(parse({city:24,text:'kafe değil çiçekçi'}).sector.id,'florist')
 assert.equal(parse({text:'İstanbulda satılık 1,5 milyon lira oto yıkama'}).budget,1500000)
 assert.equal(parse({text:'Konya yıllık kira 240 bin TL kırtasiye'}).budget,20000)
 for(const c of sectors)assert.equal(parse({city:24,text:c.terms[0]+' açacağım'}).sector.id,c.id)
})
test('Eksik ve birden çok niyet sorularla çözülebilir',async()=>{
 const q={text:'Kafe mi fırın mı açayım? 30 bin lira'}
 assert.equal((await call(q)).question.field,'city')
 q.city='Ankara'
 const a=await call(q)
 assert.equal(a.question.field,'sector');assert.equal(a.question.options.length,2)
 q.sector='bakery';assert.equal((await call(q)).question.field,'deal')
 q.deal='rent';assert.equal((await call(q)).status,'ok')
 const b=await call({city:24,text:'kırtasye'})
 assert.equal(b.status,'clarify');assert.equal(b.question.options[0].id,'stationery')
})
test('Şehirler, sektörler, konumlar ve mesafeler',()=>{
 assert.equal(menu().meta.sectorCount,43)
 assert.equal(cities.length,81)
 let n=0
 for(const city of cities){
  const r=analyze({city:city.id,text:'kafe'},now)
  assert.ok(r.scannedAreas>0);n+=r.scannedAreas
  for(const p of r.locations){
   assert.ok(p.score>=0&&p.score<=100&&p.expectedSupply>=0&&p.expectedSupply<500)
   assert.ok(r.locations.every(y=>y===p||meters(y,p)>=900))
  }
  for(const p of r.competitors)assert.ok(r.locations.some(y=>meters(y,p)<=800))
 }
 assert.equal(n,menu().meta.areaCount)
 const first=competitors({city:34,sector:'cafe',limit:4})
 const next=competitors({city:34,sector:'cafe',offset:first.nextOffset,limit:4})
 assert.equal(first.nextOffset,4);assert.notEqual(first.items[0].id,next.items[0].id)
})
test('İhale adresi, yıllık bedel, süre, bütçe ve alan',()=>{
 const r=analyze(konya,now)
 assert.ok(r.bestProperty);assert.equal(r.bestProperty.priceTRY,20166.67)
 assert.equal(r.bestProperty.match,'approximate')
 assert.ok(r.locations.some(l=>l.propertyIds.includes(r.bestProperty.id)))
 assert.equal(analyze({...konya,budget:20000},now).properties.length,0)
 assert.equal(analyze({...konya,minArea:165},now).properties.length,0)
 assert.equal(analyze(konya,Date.parse(r.bestProperty.expiresAt)).properties.length,0)
})
test('Kullanıcının getirdiği aday, mükerrer, hatalı ve yaklaşık konum',()=>{
 const z=analyze(testCase,now).locations[0]
 const p={id:'A',lat:z.lat,lon:z.lon,city:24,deal:'rent',period:'month',kind:'shop',amountTRY:20000,areaM2:90,precision:'exact',expiresAt:'2026-12-30T12:00:00+03:00'}
 const d=analyze({...testCase,candidates:[p,p,{...p,id:'B',precision:'district'},{...p,id:'C',kind:'home'}]},now)
 assert.equal(d.properties.length,1);assert.equal(d.bestProperty.match,'point')
 assert.equal(d.otherProperties.length,1);assert.equal(d.otherProperties[0].distanceM,null)
 assert.equal(d.propertyCheck.excluded.duplicate,1);assert.equal(d.bestProperty.priceType,'supplied')
})
test('HTTP, boyut sınırları, CORS, harita',async()=>{
 for(const extra of [{text:'x'.repeat(601)},{limit:0},{budget:-10},{district:4},{city:[]},{candidates:[{}]},{sector:'invalid'}])await call({...testCase,...extra},400)
 await call({text:'x'.repeat(50000)},413)
 const options=await handle(new Request('https://local/v3/analyze',{method:'OPTIONS'}))
 assert.equal(options.status,204)
 for(const path of ['/','/v3/sectors','/v3/example','/v3/competitors?city=24&sector=cafe','/map','/v2/cities'])assert.equal((await handle(new Request('https://local'+path))).status,200)
 new Function(chatHtml.split('<script>')[1].split('</script>')[0])
})
test('İzinli JSON kaynağının alanları süzülür, harici kayıt saklanmaz',async()=>{
 const {adapt}=await import('../scripts/analyze-feed.mjs')
 const z=analyze(testCase,now).locations[0]
 const offer={id:'agent-test',city:'24',kind:'shop',deal:'rent',period:'month',amountTRY:'15600',areaM2:'75',lat:z.lat,lon:z.lon,precision:'exact',expiresAt:'2026-12-20T19:00:00+03:00',phone:'NEVER-TRANSFER'}
 const data=adapt({items:[offer]},testCase,now)
 assert.equal(data.bestProperty.priceTRY,15600)
 assert.ok(!JSON.stringify(data).includes('NEVER-TRANSFER'))
 assert.equal(analyze(testCase,now).bestProperty,null)
})
