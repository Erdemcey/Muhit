// Limits apply across all clients. Only an opaque topic-specific fingerprint is kept.
const day=86400000
export async function totals(db){
 const {results}=await db.prepare('SELECT zone, category, count(*) AS n FROM reports WHERE created>? GROUP BY zone,category').bind(Date.now()-day).all()
 return Object.fromEntries(results.map(t=>[t.zone+':'+t.category,t.n]))
}
export async function record(db,{zone,category,clientId}){
 const bytes=await crypto.subtle.digest('SHA-256',new TextEncoder().encode(zone+'|'+category+'|'+clientId))
 const key=Array.from(new Uint8Array(bytes),x=>x.toString(16).padStart(2,'0')).join('')
 const now=Date.now()
 const [,insert,check]=await db.batch([
  db.prepare('DELETE FROM reports WHERE created<=?').bind(now-day),
  db.prepare('INSERT OR IGNORE INTO reports(fingerprint,zone,category,created) SELECT ?,?,?,? WHERE (SELECT count(*) FROM reports WHERE zone=? AND category=?)<5')
   .bind(key,zone,category,now,zone,category),
  db.prepare('SELECT fingerprint FROM reports WHERE fingerprint=?').bind(key)
 ])
 return insert.meta.changes?'accepted':check.results.length?'duplicate':'limit'
}
