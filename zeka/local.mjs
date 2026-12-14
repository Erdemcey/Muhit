import {DatabaseSync} from 'node:sqlite'
import {readFileSync} from 'node:fs'
import {createServer} from 'node:http'
import {handle} from './src/api.mjs'
export function localDB(path=':memory:'){
 const db=new DatabaseSync(path)
 db.exec(readFileSync(new URL('./schema.sql',import.meta.url),'utf8').replace('CREATE TABLE ','CREATE TABLE IF NOT EXISTS ').replace('CREATE INDEX ','CREATE INDEX IF NOT EXISTS '))
 function prepare(sql){
  const stmt=db.prepare(sql)
  return {bind(...args){return {all(){return {results:stmt.all(...args)}},run(){return stmt.columns().length?this.all():{meta:stmt.run(...args)}}}},all(){return this.bind().all()}}
 }
 return {prepare,batch(stmts){db.exec('BEGIN IMMEDIATE');try{const result=stmts.map(s=>s.run());db.exec('COMMIT');return result}catch(e){db.exec('ROLLBACK');throw e}}}
}
if(import.meta.main){
 const db=localDB('muhit.sqlite'),port=Number(process.env.PORT||8787)
 createServer(async(req,res)=>{
  try{
   const init={method:req.method,headers:req.headers}
   if(!['GET','HEAD'].includes(req.method))Object.assign(init,{body:req,duplex:'half'})
   const r=await handle(new Request('http://localhost'+req.url,init),db)
   res.writeHead(r.status,Object.fromEntries(r.headers));res.end(new Uint8Array(await r.arrayBuffer()))
  }catch{res.writeHead(400);res.end()}
 }).listen(port,'127.0.0.1',()=>console.log('Muhit API → http://127.0.0.1:'+port))
}
