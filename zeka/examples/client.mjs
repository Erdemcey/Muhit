// Tarayıcı veya fetch destekleyen mobil istemci. Sunucuya sadece kullanıcı onayından sonra yazın.
export const API='https://muhit-erzincan-api.wisefig4096.chatgpt.site'
async function request(path,data){
 const r=await fetch(API+path,data?{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(data)}:{})
 const result=await r.json()
 if(!r.ok) throw Object.assign(new Error(result.error||('HTTP '+r.status)),{status:r.status})
 return result
}
export const dashboard=(category='cafe',extra=0)=>request('/v1/dashboard?category='+encodeURIComponent(category)+'&extra='+encodeURIComponent(extra))
export const regions=()=>request('/v1/regions')
export const points=zone=>request('/v1/points?zone='+encodeURIComponent(zone))
export const family=(budget=null)=>request('/v1/family'+(budget===null?'':'?budget='+encodeURIComponent(budget)))
export const interpret=text=>request('/v1/interpret',{text})
export function report({zone,category,clientId,confirmed}){
 if(confirmed!==true)throw Error('Önce kullanıcıdan açık onay alın.')
 return request('/v1/reports',{zone,category,clientId,confirmed})
}
export function browserClientId(){
 const key='muhit-v1'
 const id=localStorage.getItem(key)||crypto.randomUUID()
 localStorage.setItem(key,id)
 return id
}
