import {test} from 'node:test'
import assert from 'node:assert/strict'
import {analyze,competitors,menu,stats,rules,access} from '../src/advisor.mjs'
import {handle} from '../src/api.mjs'
const now=Date.parse('2026-12-14T14:00:00+03:00')
const run=(text,extra={})=>analyze({city:42,text,...extra},now)
test('Aile profili, konut ve süre',()=>{
 const a=run('Ailemle okula ve parka yakın kiralık ev arıyorum. Aylık kira 20 bin')
 assert.equal(a.intent.profile,'family')
 assert.ok(a.locations.length&&a.properties.length)
 assert.ok(a.properties.every(p=>p.kind==='home'&&p.priceTRY<=20000))
 assert.ok(!a.competitors.length&&a.locations.every(l=>!l.businessFit))
 const q={city:10,profile:'family',text:'Satılık konut'}
 assert.equal(analyze(q,now).otherProperties.length,10)
 assert.equal(analyze(q,Date.parse('2026-12-25')).otherProperties.length,0)
})
test('Fırın üretim eşiği ve satış ayrımı',()=>{
 const a=run('Kamyonla un gelen günlük 1200 kg ekmek fırını açacağım.')
 assert.equal(a.intent.budget,null)
 assert.equal(a.locations[0].businessFit.bakery.minAreaM2,400)
 assert.equal(a.propertyCheck.excluded.area,1)
 assert.equal(run('Ekmek satış noktası açacağım').locations[0].businessFit.bakery,null)
})
test('43 sektör ve 3 rekabet halkası',()=>{
 for(const s of menu().items){
  assert.ok(rules.sectors[s.id])
  const a=run('İşyeri',{sector:s.id,includeBalance:true})
  assert.ok(a.locations.length)
  assert.equal(a.balance.length,a.scannedAreas)
  for(const z of a.locations){
   const c=z.competition
   assert.ok(c.rivalCount300<=c.rivalCount800&&c.rivalCount800<=c.rivalCount1500)
   assert.ok(Number.isFinite(z.score)&&z.score>=0&&z.score<=100)
   assert.ok(z.risks.length&&z.opportunities.length)
  }
 }
})
test('İlçe sayısı, ülke nüfusu, yol ve tekil rakip toplamı',()=>{
 assert.equal(Object.values(stats.provinces).reduce((s,c)=>s+c.population,0),86092168)
 assert.equal(Object.values(stats.provinces).reduce((s,c)=>s+Object.keys(c.districts).length,0),973)
 assert.ok(access.meta.roadsLoaded)
 assert.equal(Object.keys(access.data).length,7501)
 let n=0
 for(let city=1;city<=81;city++)n+=competitors({city,sector:'veterinary'}).total
 assert.equal(n,669)
})
test('İki mobil yol aynı yanıtı verir',async()=>{
 const input={text:'Kafe açacağım',city:'Erzincan',economics:{fixedCosts:60000,unitMargin:50,dailyOrders:40,days:30}}
 const replies=await Promise.all(['v3','v4'].map(async v=>(await handle(new Request('https://local/'+v+'/analyze',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(input)}))).json()))
 assert.deepEqual(replies[0],replies[1])
 assert.equal(replies[0].scenario.breakEvenDaily,40)
 assert.deepEqual(replies[0].scenario.monthlyContribution,[-12000,0,12000])
})
