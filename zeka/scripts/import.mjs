// Run from zeka/. Import a complete Overpass "out center" export or OSM map JSON files.
import fs from 'node:fs'
import {meters} from '../src/geo.mjs'
const regions=JSON.parse(fs.readFileSync('data/regions.json','utf8'))
const radiusM=800
const files=process.argv.slice(2)
if(!files.length)throw Error('node scripts/import.mjs export.json')
const all=new Map(),bounds=[]
let raw=0
for(const file of files){
 const doc=JSON.parse(fs.readFileSync(file,'utf8').replace(/^\uFEFF/,''))
 if(doc.remark||doc.error||!doc.elements?.length)throw Error('Eksik veri. Eski sürüm korundu.')
 if(doc.bounds)bounds.push(doc.bounds)
 for(const o of doc.elements){
  all.set(o.type+'/'+o.id,o)
  raw++
 }
}
function location(o){
 if(o.center)return o.center
 if(o.type==='node')return o
 const ways=o.type==='way'?[o]:(o.members||[]).filter(m=>m.type==='way'&&m.role!=='inner').map(m=>all.get('way/'+m.ref))
 const pts=ways.flatMap(w=>w?.nodes||[]).map(id=>all.get('node/'+id)).filter(Boolean)
 if(!pts.length)return null
 const mid=k=>(Math.min(...pts.map(p=>p[k]))+Math.max(...pts.map(p=>p[k])))/2
 return {lat:mid('lat'),lon:mid('lon')}
}
const kinds=new Map(Object.entries({school:'school',university:'university',college:'university',cafe:'cafe',pharmacy:'pharmacy',restaurant:'restaurant',library:'library',stationery:'stationery',copyshop:'stationery',pastry:'pastry',confectionery:'pastry',bakery:'bakery',supermarket:'market',convenience:'market',mall:'mall'}))
const points=[]
for(const [id,o] of all){
 const t=o.tags||{},kind=kinds.get(t.amenity)||kinds.get(t.shop)
 if(!kind||t.disused==='yes'||t.access==='private')continue
 const name=t['name:tr']||t.name||null
 if(kind==='university'&&/bürosu|ofisi/i.test(name||''))continue
 const xy=location(o)
 if(!xy||!Number.isFinite(xy.lat)||!Number.isFinite(xy.lon))continue
 const p={id,kind,name,lat:+xy.lat.toFixed(6),lon:+xy.lon.toFixed(6)}
 if(!regions.some(z=>meters(p,z)<=radiusM))continue
 if(name&&points.some(q=>q.kind===kind&&q.name?.toLocaleLowerCase('tr')===name.toLocaleLowerCase('tr')&&meters(p,q)<45))continue
 points.push(p)
}
if(points.length<15||regions.some(r=>!points.some(p=>meters(r,p)<=radiusM)))throw Error('Bölge kapsamı eksik. Son geçerli dosya korundu.')
const date=new Date().toISOString()
const snapshot={source:'© OpenStreetMap contributors',license:'ODbL 1.0',url:'https://www.openstreetmap.org/copyright',importedAt:date,bounds,radiusM,regions,points}
fs.writeFileSync('data/snapshot.tmp',JSON.stringify(snapshot,null,2)+'\n')
fs.renameSync('data/snapshot.tmp','data/snapshot.json')
console.log({raw,unique:all.size,points:points.length})
for(const r of regions){
 const items=points.filter(p=>meters(p,r)<=radiusM)
 console.log(r.name,items.length,Object.fromEntries([...new Set(items.map(p=>p.kind))].map(k=>[k,items.filter(p=>p.kind===k).length])))
}
