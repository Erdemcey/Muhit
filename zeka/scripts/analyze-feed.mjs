// Run on your own server/terminal only. It sends nothing to the hosted API.
// Input is an authorized normalized JSON array or {items:[...]}. No HTML scraping.
import {readFile} from 'node:fs/promises'
import {analyze} from '../src/advisor.mjs'
import {parse} from '../src/intent.mjs'
async function load(file){
 if(file)return JSON.parse((await readFile(file,'utf8')).replace(/^\uFEFF/,''))
 if(!process.env.MUHIT_FEED_URL)throw Error('Dosya adı veya MUHIT_FEED_URL gerekli.')
 const url=new URL(process.env.MUHIT_FEED_URL)
 if(url.protocol!=='https:'||url.username||url.password)throw Error('Kimlik bilgisi içermeyen bir HTTPS adresi kullanın.')
 const headers={Accept:'application/json'}
 if(process.env.MUHIT_FEED_TOKEN)headers.Authorization='Bearer '+process.env.MUHIT_FEED_TOKEN
 const r=await fetch(url,{redirect:'error',signal:AbortSignal.timeout(15000),headers})
 if(!r.ok)throw Error('Sağlayıcı yanıtı HTTP '+r.status)
 return r.json()
}
export function adapt(data,request,now=Date.now()){
 const {city,question}=parse(request)
 if(question)return analyze(request,now)
 const all=Array.isArray(data)?data:data.items
 if(!Array.isArray(all))throw Error('JSON dizisi veya items dizisi bekleniyor.')
 const candidates=all.filter(r=>Number(r.city)===city.id&&Date.parse(r.expiresAt)>now)
 if(candidates.length>40)throw Error('Önce sağlayıcıdan gelen listeyi filtreleyin. En fazla 40 aktif taşınmaz.')
 const prepared=candidates.map(({id,city,district,lat,lon,precision,areaM2,amountTRY,deal,period,kind,expiresAt})=>
 ({id:String(id??''),city:Number(city),district,lat:lat==null?null:Number(lat),lon:lon==null?null:Number(lon),precision,
 areaM2:areaM2==null?null:Number(areaM2),amountTRY:Number(amountTRY),deal,period,kind,expiresAt}))
 const out=analyze({...request,candidates:prepared},now)
 return out
}
if(import.meta.main){
 const [city,text,file]=process.argv.slice(2)
 if(!city||!text)throw Error('node scripts/analyze-feed.mjs "Konya" "Kafe, kira 30000 TL" dosya.json')
 const request={city,text}
 console.log(JSON.stringify(parse(request).question?analyze(request):adapt(await load(file),request),null,2))
}
