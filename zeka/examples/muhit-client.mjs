// Ortak istemci. Tarayıcı, React Native veya Node.js 24+. Harici paket gerekmez.
export const BASE='https://muhit-erzincan-api.wisefig4096.chatgpt.site'

export function muhit(base=BASE){
 let controller=null, request=null, last=null
 async function analyze(input){
  controller?.abort()
  const current=new AbortController()
  controller=current
  const timer=setTimeout(()=>current.abort(),18000)
  try{
   const response=await fetch(base+'/v3/analyze',{
    method:'POST',headers:{'Content-Type':'application/json','Accept':'application/json'},
    signal:current.signal,body:JSON.stringify(input)
   })
   const data=await response.json()
   if(!response.ok)throw Error(data.error||'Analiz alınamadı.')
   if(current.signal.aborted||current!==controller)throw Error('İstek iptal edildi.')
   request={...input}
   last=data
   return data
  }finally{clearTimeout(timer)}
 }
 function answer(id){
  if(last?.status!=='clarify')throw Error('Bekleyen soru yok.')
  const option=last.question.options.find(x=>String(x.id)===String(id))
  if(!option)throw Error('Geçersiz seçenek.')
  return analyze({...request,[last.question.field]:option.id})
 }
 function cancel(){controller?.abort();last=request=null}
 async function cityPage(city,sector,offset=0,limit=250){
  const path='/v3/competitors?city='+encodeURIComponent(city)+'&sector='+encodeURIComponent(sector)+'&offset='+offset+'&limit='+limit
  const response=await fetch(base+path)
  const data=await response.json()
  if(!response.ok)throw Error(data.error||'Rakipler alınamadı.')
  return data
 }
 return {analyze,answer,cancel,cityPage}
}
export function markers(data){
 const pin=(p,type)=>({key:type+'-'+p.id,type,id:p.id,coordinate:{latitude:p.lat,longitude:p.lon},source:p})
 return [
  ...data.locations.map(x=>pin(x,'area')),
  ...data.competitors.map(x=>pin(x,'competitor')),
  ...data.properties.filter(x=>x.locationId).map(x=>pin(x,x.match==='point'?'property':'approximate'))
 ]
}
export function selectedArea(data,id){
 const area=data.locations.find(p=>p.id===id)
 if(!area)return null
 return {area,offers:data.properties.filter(p=>p.locationId===id),
  rivals:data.competitors.filter(p=>p.locationIds.includes(id))}
}
