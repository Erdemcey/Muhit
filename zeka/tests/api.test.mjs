import {test} from 'node:test'
import assert from 'node:assert/strict'
import {handle} from '../src/api.mjs'
import {localDB} from '../local.mjs'
import {interpret} from '../src/nlp.mjs'
import {regions,rank,categories,meta} from '../src/engine.mjs'
import {meters} from '../src/geo.mjs'
import {html} from '../src/page.mjs'
const db=localDB()
async function call(url,data,status=200,storage=db){
 const req=new Request('http://localhost'+url,data?{method:'POST',body:JSON.stringify(data),headers:{'Content-Type':'application/json'}}:{})
 const res=await handle(req,storage)
 const body=await res.json()
 assert.equal(res.status,status,JSON.stringify(body).slice(0,180))
 assert.equal(res.headers.get('access-control-allow-origin'),'*')
 return body
}
test('API ana sayfa JavaScript ve servis',async()=>{
 new Function(html.split('<script>')[1].split('</script>')[0])
 assert.equal((await call('/health')).ok,true)
 assert.equal((await call('/v1/dashboard')).regions.length,5)
 assert.equal((await call('/v1/regions')).categories.length,3)
})
test('Coğrafya ve eksik veri',async()=>{
 assert.equal(meters(regions[1],regions[1]),0)
 assert.equal(rank('cafe',{}).find(r=>r.zone===0).score,null)
 assert.ok((await call('/v1/points?zone=1')).items.every(p=>p.distanceM<=meta.radiusM))
 const snap=await call('/v1/snapshot')
 assert.equal(new Set(snap.points.map(p=>p.id)).size,snap.points.length)
 assert.equal((await call('/v1/family?budget=17000')).items.length,0)
 assert.equal((await call('/v1/family')).items.length,5)
})
test('Yeni rakip puanı arttıramaz',()=>{
 for(const cat of categories)for(const row of rank(cat.id,{})){
  assert.ok(row.score===null||row.oneMoreScore<=row.score&&row.score<=100&&row.score>=0)
 }
})
test('Yazım, olumsuzluk ve belirsizlik',async()=>{
 assert.equal((await call('/v1/interpret',{text:'Kampüste FOTOKOPİ lazım'})).category,'stationery')
 for(const s of ['Kırtasiye eksiği yok','kahveci var','pastane istemiyorum','kafe ve pastane lazım','otobüs yok','???'])assert.equal(interpret(s).canSuggestNeed,false,s)
 assert.equal(interpret('kafe ve pastane lazım').category,null)
})
test('Aynı cihaz ikinci kere sayılmaz ve üst sınır geçilmez',async()=>{
 const r={clientId:crypto.randomUUID(),zone:2,category:'cafe',confirmed:true}
 const before=rank('cafe',{}).find(t=>t.zone===2).score
 const d=await call('/v1/reports',r,201)
 assert.equal(d.item.score,before+3)
 assert.equal((await call('/v1/reports',r)).status,'duplicate')
 assert.equal((await call('/v1/dashboard?category=cafe')).items.find(t=>t.zone===2).reports,1)
 for(let i=0;i<4;i++)await call('/v1/reports',{...r,clientId:crypto.randomUUID()},201)
 await call('/v1/reports',{...r,clientId:crypto.randomUUID()},429)
 db.prepare('UPDATE reports SET created=0').bind().run()
 assert.equal((await call('/v1/reports',r,201)).item.reports,1)
})
test('Hatalı istekler ve kişisel metnin kaydedilmemesi',async()=>{
 await call('/v1/points',null,400)
 await call('/v1/opportunities?category=bank',null,400)
 await call('/v1/dashboard?extra=-1',null,400)
 await call('/v1/interpret',{text:'a'.repeat(241)},400)
 await call('/v1/reports',{text:'deneme'},400)
 await call('/v1/reports',{zone:1,category:'cafe',clientId:crypto.randomUUID(),confirmed:false},400)
 await call('/test',null,404)
})
test('CORS preflight',async()=>{
 const res=await handle(new Request('https://example.org/v1/reports',{method:'OPTIONS'}),db)
 assert.equal(res.status,204)
 assert.ok(res.headers.get('access-control-allow-methods').includes('POST'))
})
