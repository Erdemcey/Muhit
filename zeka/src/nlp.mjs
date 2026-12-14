import training from '../data/training.json' with {type:'json'}
export function normalize(s){
 return s.normalize('NFKC').toLocaleLowerCase('tr').replaceAll('ı','i').normalize('NFKD')
  .replace(/\p{M}/gu,'').replace(/[^a-z0-9 ]/g,' ').replace(/\s+/g,' ').trim()
}
function features(text){
 const out=new Map()
 for(const word of normalize(text).split(' ')){
  if(word.length<3)continue
  const padded='^'+word+'$'
  for(const n of [3,4,5]) for(let i=0;i<=padded.length-n;i++){
   const key=padded.slice(i,i+n)
   out.set(key,1+(out.get(key)||0))
  }
 }
 return out
}
const corpus=Object.entries(training).flatMap(([label,rows])=>rows.map(s=>({label,tf:features(s)})))
const freq=new Map()
for(const {tf} of corpus)for(const k of tf.keys())freq.set(k,1+(freq.get(k)||0))
function vector(tf){
 const v=new Map()
 let norm=0
 for(const [k,f] of tf)if(freq.has(k)){
  const w=(1+Math.log(f))*(1+Math.log((corpus.length+1)/(freq.get(k)+1)))
  v.set(k,w); norm+=w*w
 }
 for(const [k,w] of v)v.set(k,w/Math.sqrt(norm))
 return v
}
const rows=corpus.map(({label,tf})=>({label,v:vector(tf)}))
function match(s){
 const v=vector(features(s)), scores={}
 for(const row of rows){
  let sim=0
  for(const [k,n] of row.v)sim+=n*(v.get(k)||0)
  scores[row.label]=Math.max(scores[row.label]||0,sim)
 }
 return Object.entries(scores).sort((a,b)=>b[1]-a[1])
}
export function interpret(text){
 const s=normalize(text)
 const [[label,sim],[,next]]=match(s)
 const topics=new Set(s.split(' ').filter(w=>w.length>=4).map(w=>match(w)[0]).filter(([l,n])=>n>=.61&&l!=='other').map(([l])=>l))
 const ambiguous=topics.size>1||sim<.38||sim-next<.12
 const denied=/\b(?:ihtiyac\w* yok|eksi[kg]\w* yok|gerek\w* yok|sorun\w* yok|lazim degil|yeterli(?!siz)\w*|istemiyor\w*|var|mevcut|acildi|yok degil)\b/.test(s)
 const need=/\b(?:yok\w*|eksik\w*|ariyor\w*|lazim\w*|gerek\w*|ihtiyac\w*|bulami\w*|olsa\w*|acilsa\w*|istiyor\w*|yetersiz\w*|uzak\w*|keske)\b/.test(s)
 const category=ambiguous||label==='other'?null:label
 return {category,similarity:+sim.toFixed(3),intent:denied?'not_need':need?'need':'unclear',
  reason:topics.size>1?'multiple':ambiguous?'uncertain':label==='other'?'unsupported':denied?'negation_or_supply':need?'possible_need':'check_intent',
  requiresConfirmation:true,canSuggestNeed:!!category&&!denied&&need,stored:false,model:'tr-char-tfidf-1nn-v1'}
}
