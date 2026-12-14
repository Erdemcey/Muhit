// Execute manually only. One request per run, no background polling.
import {readFileSync,writeFileSync,rmSync,mkdtempSync} from 'node:fs'
import {tmpdir} from 'node:os'
import {join} from 'node:path'
import {execFileSync} from 'node:child_process'
const url=process.argv[2]
if(!url||new URL(url).protocol!=='https:')throw Error('Seçtiğiniz, kullanıma izin veren Overpass uç noktasını belirtin.')
const data=readFileSync('data/erzincan.ql','utf8')
const res=await fetch(url,{method:'POST',body:new URLSearchParams({data}),headers:{'User-Agent':'Muhit-EBYU-Erzincan-1.0 (manual data refresh)'},signal:AbortSignal.timeout(70000)})
if(!res.ok)throw Error('HTTP '+res.status+' — son veriyi kullanın.')
const dir=mkdtempSync(join(tmpdir(),'muhit-'))
try{
 const file=join(dir,'data.json')
 writeFileSync(file,JSON.stringify(await res.json()))
 execFileSync(process.execPath,['scripts/import.mjs',file],{stdio:'inherit'})
}finally{rmSync(dir,{recursive:true,force:true})}
