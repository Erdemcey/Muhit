import {test} from 'node:test'
import assert from 'node:assert/strict'
import {analyze,competitors} from '../src/advisor.mjs'
import {meters} from '../src/geo.mjs'
const req={city:'Konya',text:'Kafe açacağım'}
test('Varsayılan 800 metre ve geçersiz seçimler',()=>{
 assert.deepEqual(analyze(req),analyze({...req,radiusM:800}))
 for(const radiusM of ['800',500,1.5,null,0])assert.throws(()=>analyze({...req,radiusM}),{httpStatus:400})
})
test('Yarıçapa göre pin, koordinat, işletme ve aile analizi',()=>{
 for(const sector of ['cafe','veterinary']){
  let offset=0,points=[]
  do{
   const page=competitors({city:42,sector,offset})
   points.push(...page.items)
   offset=page.nextOffset
  }while(offset!=null)
  for(const radiusM of [400,800,1500]){
   const d=analyze({...req,sector,radiusM})
   assert.equal(d.meta.radiusM,radiusM)
   assert.equal(d.intent.radiusM,radiusM)
   assert.ok(d.locations.length)
   for(const z of d.locations){
    assert.equal(z.radiusM,radiusM)
    const ids=points.filter(p=>meters(p,z)<=radiusM).map(p=>p.id)
    assert.equal(z.supply,ids.length)
    assert.deepEqual(d.competitors.filter(p=>p.locationIds.includes(z.id)).map(p=>p.id),ids)
   }
   const f=analyze({...req,text:'Ailemle okula yakın ev arıyorum',radiusM})
   assert.ok(f.locations.length&&f.locations.every(x=>x.radiusM===radiusM&&x.competition===null))
  }
 }
})
