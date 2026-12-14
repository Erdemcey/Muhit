import {rules,stats,science,access,ext,menu,analyze,competitors} from './advisor.mjs'
import {chatHtml} from './chat.mjs'
import areas from '../data/areas.json' with {type:'json'}
import {catalog,listings,nearby,optimize,geo} from './national.mjs'
import {mapHtml} from './map.mjs'
import {leafletJS,leafletCSS} from './leaflet.mjs'
import {publicRegions,regions,snapshot,meta,categories,rank,family} from './engine.mjs'
import {interpret} from './nlp.mjs'
import {record,totals} from './storage.mjs'
import {html} from './page.mjs'
const headers={'Access-Control-Allow-Origin':'*','Access-Control-Allow-Methods':'GET, POST, OPTIONS',
 'Access-Control-Allow-Headers':'Content-Type','Access-Control-Max-Age':'600','Cache-Control':'no-store',
 'X-Content-Type-Options':'nosniff','Referrer-Policy':'no-referrer'}
const json=(data,status=200)=>Response.json(data,{headers,status})
function fail(status,message){throw Object.assign(Error(message),{httpStatus:status})}
function check(ok,msg){if(!ok)fail(400,msg)}
const isCat=c=>categories.some(v=>v.id===c)
const isZone=z=>regions.some(v=>v.id===z)
function int(s,max){
 check(/^\d{1,8}$/.test(s)&&Number(s)<=max,'Sayısal parametre geçersiz.')
 return Number(s)
}
async function body(req,limit=4096){
 if(req.headers.get('content-type')?.split(';')[0].trim().toLowerCase()!=='application/json')fail(415,'application/json kullanın.')
 if(Number(req.headers.get('content-length'))>limit)fail(413,'Gövde çok büyük.')
 const reader=req.body?.getReader()
 check(reader,'Gövde boş.')
 const decoder=new TextDecoder()
 let text='',len=0
 for(;;){
  const {value,done}=await reader.read()
  if(done)break
  len+=value.byteLength
  if(len>limit){await reader.cancel();fail(413,'Gövde çok büyük.')}
  text+=decoder.decode(value,{stream:true})
 }
 let data
 try{data=JSON.parse(text+decoder.decode())}catch{fail(400,'Geçersiz JSON.')}
 check(data&&typeof data==='object'&&!Array.isArray(data),'JSON nesnesi gerekli.')
 return data
}
export async function handle(req,db){
 try {
  const u=new URL(req.url),p=u.pathname.replace(/\/+$/,'')||'/',q=u.searchParams
  if(req.method==='OPTIONS')return new Response(null,{status:204,headers})
  if(req.method==='GET'){
   if(p==='/'||p==='/chat')return new Response(chatHtml,{headers:{...headers,'Content-Type':'text/html; charset=utf-8','Referrer-Policy':'strict-origin-when-cross-origin'}})
   if(p==='/v4/sources')return json({meta:menu().meta,stats:stats.sources,science:science.source,transport:access.meta,legal:rules.sources})
   if(p==='/v4/context')return json(ext)
   if(p==='/v4/rules')return json(rules)
   if(p==='/v4/sectors'||p==='/v3/sectors')return json(menu())
   if(p==='/v3/competitors')return json(competitors(Object.fromEntries(q)))
   if(p==='/v3/index')return json(areas)
   if(p==='/v3/example')return json(analyze({city:'Konya',text:'Kafe açmak istiyorum, aylık kiram en fazla 30 bin TL.'}))
   if(p==='/v3/analyze'||p==='/v4/analyze')fail(405,'POST kullanın.')
   if(p==='/map')return new Response(mapHtml,{headers:{...headers,'Content-Type':'text/html; charset=utf-8','Referrer-Policy':'strict-origin-when-cross-origin'}})
   if(p==='/leaflet.js'||p==='/leaflet.css')return new Response(p.endsWith('.js')?leafletJS:leafletCSS,{headers:{...headers,'Cache-Control':'public, max-age=86400','Content-Type':p.endsWith('.js')?'text/javascript; charset=utf-8':'text/css; charset=utf-8'}})
   if(p==='/v2/cities')return json(catalog())
   if(p==='/v2/nearby')return json(nearby(Object.fromEntries(q)))
   if(p==='/v2/listings')return json(listings(Object.fromEntries(q)))
   if(p==='/v2/recommend')return json(optimize(Object.fromEntries(q)))
   if(p==='/v2/grid')return json(geo)
   if(p==='/docs'||p==='/pilot')return new Response(html,{headers:{...headers,'Content-Type':'text/html; charset=utf-8'}})
   if(p==='/health'){
    await db.prepare('SELECT count(*) AS n FROM reports').all()
    return json({ok:true,version:meta.version,points:meta.uniquePoints,regions:regions.length,storage:'ok',advisor:menu().meta})
   }
   if(p==='/v1/regions')return json({meta,categories,items:publicRegions})
   if(p==='/v1/snapshot')return json(snapshot)
   if(p==='/v1/points'){
    const zone=int(q.get('zone'),999)
    const z=regions.find(r=>r.id===zone)
    check(z,'Geçersiz bölge.')
    return json({meta,zone,items:z.points})
   }
   if(p==='/v1/family')return json(family(q.has('budget')?int(q.get('budget'),99999999):null))
   if(p==='/v1/dashboard'||p==='/v1/opportunities'){
    const cat=q.get('category')??'stationery',extra=int(q.get('extra')??'0',10)
    check(isCat(cat),'category alanı stationery, cafe veya pastry olmalı.')
    const signals=await totals(db)
    const items=rank(cat,signals,extra)
    return json({meta,category:cat,extra,items,...(p==='/v1/dashboard'?{categories,regions:publicRegions,family:family().items}: {})})
   }
   if(p==='/v1/reports'||p==='/v1/interpret')fail(405,'POST kullanın.')
  }else if(req.method==='POST'){
   if(p==='/v3/analyze'||p==='/v4/analyze')return json(analyze(await body(req,49152)))
   if(p==='/v2/compare'){
    const data=await body(req,49152)
    check(Array.isArray(data.items),'items listesi gerekli.')
    return json(optimize(data,data.items))
   }
   if(p==='/v1/interpret'){
    const data=await body(req)
    check(Object.keys(data).length===1&&typeof data.text==='string'&&data.text.trim().length>=2&&data.text.length<=240,'Yalnız text alanını gönderin (2–240 karakter).')
    return json(interpret(data.text))
   }
   if(p==='/v1/reports'){
    const data=await body(req)
    check(Object.keys(data).every(k=>['zone','category','clientId','confirmed'].includes(k)),'Fazladan alan göndermeyin.')
    check(isZone(data.zone)&&isCat(data.category),'Geçersiz zone veya category.')
    check(data.confirmed===true,'Açık kullanıcı onayı gerekli.')
    check(typeof data.clientId==='string'&&/^[a-f\d]{8}-[a-f\d]{4}-4[a-f\d]{3}-[89ab][a-f\d]{3}-[a-f\d]{12}$/i.test(data.clientId),'Rastgele UUID v4 clientId gerekli.')
    const state=await record(db,{...data,clientId:data.clientId.toLowerCase()})
    if(state==='limit')return json({status:'limit',error:'Bu kategori ve bölge için 24 saatlik 5 bildirim sınırına ulaşıldı.'},429)
    const item=rank(data.category,await totals(db)).find(r=>r.zone===data.zone)
    return json({status:state,item},state==='accepted'?201:200)
   }
  }else fail(405,'Desteklenmeyen HTTP metodu.')
  return json({error:'Adres bulunamadı.',docs:'/docs'},404)
 }catch(e){
  return e.httpStatus?json({error:e.message},e.httpStatus):json({error:'Servis geçici olarak kullanılamıyor.'},503)
 }
}
export default {fetch(req,env){return handle(req,env.DB)}}
