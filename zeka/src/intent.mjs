import {normalize} from './nlp.mjs'
import {cities} from './national.mjs'
const models={
 car_dealership:['Oto galeri','oto galeri|galerici|otomobil bayisi|araç satış|otomobil galerisi','carwash bank market furniture'],
 doityourself:['Yapı market / hırdavat','hırdavat|hırdavatçı|nalbur|yapı market|yapı malzemeleri','furniture market bank marketplace'],
 kiosk:['Büfe','büfe|gazete bayii|gazete bayisi|kiosk','park school bank hospital'],
 dentist:['Diş kliniği','diş kliniği|diş hekimi|dişçi|diş polikliniği|diş muayenehanesi','pharmacy hospital clinic market'],
 travel_agent:['Seyahat acentesi','seyahat acentesi|turizm acentesi|tur şirketi|tur acentesi','hotel museum bank restaurant'],
 gift_shop:['Hediyelik eşya','hediyelik eşya|hediyelik|hediye dükkanı|hediyelikçi','museum hotel mall cafe'],
 veterinary:['Veteriner kliniği','veteriner|veteriner kliniği|hayvan kliniği|veteriner hekim','dog_park park market pharmacy'],
 car_rental:['Araç kiralama','araç kiralama|oto kiralama|rent a car|araba kiralama','hotel museum restaurant bank'],
 computer_shop:['Bilgisayar mağazası','bilgisayarcı|bilgisayar mağazası|bilgisayar tamiri|bilgisayar dükkanı','university school phones bank'],
 bicycle_rental:['Bisiklet kiralama','bisiklet kiralama|kiralık bisiklet işletmesi','park hotel university museum'],
 bicycle_shop:['Bisiklet mağazası','bisikletçi|bisiklet mağazası|bisiklet tamiri|bisiklet dükkanı','park university sports_centre bicycle_rental'],
 sports_shop:['Spor malzemeleri','spor malzemeleri|spor mağazası|spor giyim','fitness sports_centre park mall'],
 cinema:['Sinema','sinema|sinema salonu','mall university cafe restaurant'],
 toy_shop:['Oyuncakçı','oyuncakçı|oyuncak|oyuncak mağazası|oyuncak dükkanı','playground kindergarten school mall'],
 garden_centre:['Bahçe merkezi','bahçe merkezi|bahçe malzemeleri|fidanlık|fidancı','park market marketplace doityourself'],
 outdoor_shop:['Kamp malzemeleri','kamp malzemeleri|outdoor mağazası|kamp mağazası|dağcılık mağazası','camp_site sports_centre park hotel'],
 camp_site:['Kamp alanı','kamp alanı|kamp tesisi|kamping|çadır kampı','park market restaurant hotel'],
 clinic:['Sağlık kliniği','klinik|poliklinik|sağlık kliniği|tıp merkezi','pharmacy hospital bank market'],
 sports_centre:['Spor tesisi','spor tesisi|spor kompleksi|çok amaçlı spor merkezi','school park university playground'],
 kindergarten:['Anaokulu','anaokulu|özel anaokulu|ana okulu','playground park school market'],
 cafe:['Kafe','kafe|kafeterya|coffee|kahve dükkânı|cafe|kahveci|kahve|kahvehane|kahve dükkanı|kahve evi|coffee shop|çay bahçesi|latte|espresso','university school park bank hotel library'],
 stationery:['Kırtasiye','kırtasiye|kırtasiyeci|fotokopi|fotokopici|çıktı|defter kalem|okul malzemeleri|yazıcı çıktısı|baskı merkezi','school university library kindergarten bank'],
 restaurant:['Restoran','restoran|restaurant|lokanta|döner|dönerci|dürüm|kebap|ev yemekleri|yemekçi|fast food|burger|pizzacı|pideci|pizza|yemek salonu','bank hotel university hospital mall market'],
 bakery:['Fırın','fırın|fırıncı|ekmek fırını|ekmek üretimi|sade pide|unlu mamuller|ekmek|simitçi|simit|börekçi','market school park kindergarten pharmacy'],
 pastry:['Pastane','pastane|pasta|patiseri|pastacı|tatlıcı|tatlı|baklava|baklavacı|künefe','park school playground mall market'],
 market:['Market','market|süpermarket|bakkal|bakkaliye|gıda dükkanı|mini market','school park playground pharmacy kindergarten'],
 hairdresser:['Kuaför / berber','kuaför|berber|saç salonu|erkek kuaförü|saç kesimi','market school university bank mall'],
 clothing:['Giyim','giyim|butik|kıyafet|tekstil mağazası|elbise|moda evi','mall bank university cafe hotel'],
 butcher:['Kasap','kasap|kasap dükkanı|et dükkanı|et marketi','market school pharmacy park'],
 florist:['Çiçekçi','çiçek|çiçekçi|çiçekçilik|buket','hospital bank hotel cafe park'],
 fitness:['Spor salonu','spor salonu|fitness|spor merkezi|gym|pilates|yoga stüdyosu|vücut geliştirme','university park market cafe bank'],
 laundry:['Çamaşırhane','çamaşırhane|çamaşır yıkama|kuru temizleme|kuru temizlemeci','university hotel bank market'],
 carwash:['Oto yıkama','oto yıkama|otomobil yıkama|araba yıkama|oto kuaför','market hotel mall restaurant'],
 phones:['Telefon mağazası','telefoncu|telefon tamiri|cep telefonu|telefon aksesuarı|telefon mağazası','university mall bank school cafe'],
 optician:['Optik','optik|gözlük|gözlükçü','hospital pharmacy bank mall'],
 bookshop:['Kitapçı','kitapçı|kitabevi|sahaf|kitap mağazası|kitap dükkanı','library university school cafe'],
 shoes:['Ayakkabı','ayakkabı|ayakkabıcı|kundura','mall clothing bank market'],
 furniture:['Mobilya','mobilya|mobilyacı|koltuk mağazası','mall market bank'],
 jeweller:['Kuyumcu','kuyumcu|mücevher|altın dükkanı|takı mağazası','bank mall clothing hotel'],
 beauty:['Güzellik salonu','güzellik salonu|güzellik merkezi|kozmetik|manikür|cilt bakımı','mall bank clothing cafe'],
 grocery:['Manav','manav|meyve sebze|sebze meyve|sebzeci','market park school pharmacy'],
 pharmacy:['Eczane','eczane|eczacılık|eczacı','hospital market bank school'],
 hotel:['Otel','otel|pansiyon|konaklama|hostel','restaurant cafe bank mall park']
}
export const sectors=Object.entries(models).map(([id,[label,terms,context]])=>({id,label,terms:terms.split('|').map(normalize),context:context.split(' ')}))
export const choices=sectors.map(({id,label})=>({id,label}))
export function guard(ok,message){if(!ok)throw Object.assign(Error(message),{httpStatus:400})}
const suffix='(?:si|i|im|ci|cisi|yi|sini|ni|ler|lar|lik|ciyi|sinda|inde|ye|de|da|deki|den|dan|mi|m|in|nin|imda|imizi)?'
const phrases=sectors.flatMap(s=>s.terms.map(term=>({id:s.id,term,rx:new RegExp('\\b'+term+suffix+'\\b','g')}))).sort((a,b)=>b.term.length-a.term.length)
// Character TF-IDF prototype model, used only for an unmatched single-category word.
function gram(s){const t='^'+s+'$';return [...new Set(Array.from({length:t.length-1},(_,i)=>t.slice(i,i+2)))]}
const docs=phrases.filter(x=>!x.term.includes(' ')&&x.term.length>=5).map(x=>({...x,g:gram(x.term)}))
const df=new Map()
for(const d of docs)for(const g of d.g)df.set(g,(df.get(g)||0)+1)
const w=g=>(1+Math.log((docs.length+1)/((df.get(g)||0)+1)))**2
const len=g=>Math.sqrt(g.reduce((s,x)=>s+w(x),0))
for(const d of docs)d.len=len(d.g)
function fuzzy(text){
 const best={}
 for(const t of text.split(' ').filter(s=>s.length>=5&&s.length<20).slice(0,30)){
  const g=gram(t),norm=len(g)
  for(const d of docs){
   if(Math.abs(d.term.length-t.length)>2||d.term[0]!==t[0])continue
   const sim=d.g.reduce((s,x)=>s+(g.includes(x)?w(x):0),0)/(norm*d.len)
   if(sim>.58)best[d.id]=Math.max(best[d.id]||0,sim)
  }
 }
 return Object.keys(best).sort((a,b)=>best[b]-best[a]).slice(0,3)
}
function detect(s){
 let selected=[],negated=[],occupied=[]
 for(const {rx,id} of phrases)for(const m of s.matchAll(rx)){
  const k=m.index,end=k+m[0].length
  if(occupied.some(([x,y])=>k<y&&end>x))continue
  occupied.push([k,end])
  const tail=s.slice(end)
  if(/^ (?:degil|istemiyorum|acmak istemiyorum|haric|dusunmuyorum|olmasin)\b/.test(tail)){negated.push(id);continue}
  const direct=/^ (?:dukkani |isi |mekani |salonu |magazasi )?(?:ac|kur|islet|dusun|istiyo|baslat|yatirim|sata)/.test(tail)
  const context=/^ (?:yakin|cevre|yanin|civar|bolge|karsisin|bulunan|olan|gibi|uzak)/.test(tail)
  selected.push({id,direct,context})
 }
 if(selected.length===1&&!negated.length&&selected[0].context&&/\b(?:acmak|acacagim|kurmak)\b/.test(s))return []
 const explicit=selected.some(t=>t.direct)
 const ids=[...new Set(selected.filter(t=>!t.context&&(!explicit||t.direct)).map(t=>t.id))]
 if(/\b(?:veya|ya da|arasinda|yoksa|mi .* mi)\b/.test(s))return [...new Set(selected.filter(t=>!t.context).map(t=>t.id))]
 return ids.length||negated.length||selected.length?ids:fuzzy(s).map(x=>'suggest:'+x)
}
const family={id:'family',label:'Aile ve yaşam',context:['school','park','playground','market','pharmacy','hospital','kindergarten','clinic']}
function amount(text){
 const s=text.toLocaleLowerCase('tr').replace(/([0-9])\.(?=\d{3}(?:\D|$))/g,'$1').replace(/(\d),(\d)/g,'$1.$2')
 const hits=[]
 for(const m of s.matchAll(/(\d+(?:\.\d+)?)\s*(milyon|bin|k\b|₺|tl\b|lira)?/gi)){
  const tail=s.slice(m.index+m[0].length).trimStart()
  if(!m[2]&&/^(?:m²|m2|metre|m\b|km|yaş|kat|kişi|adet|yıl|ay\b|kg|kilo|ton|gram|müşteri|adet|sipariş)/.test(tail))continue
  const n=Number(m[1])*({bin:1000,k:1000,milyon:1000000}[m[2]]||1)
  const left=normalize(s.slice(0,m.index)).slice(-48)
  const rent=/\b(kira\w*|aylik|yillik)\b(?: \w+){0,4}$/.test(left)
  if(n>=1000||m[2])hits.push({n,rent})
 }
 const matches=hits.some(x=>x.rent)?hits.filter(x=>x.rent):hits
 return matches.length?Math.max(...matches.map(x=>x.n)):null
}
export function parse(input){
 guard(input&&typeof input.text==='string'&&input.text.trim().length>=1&&input.text.length<=600,'text 1–600 karakter olmalı.')
 guard(input.city==null||['string','number'].includes(typeof input.city),'city alanı il adı veya plaka olmalı.')
 guard(!input.district||typeof input.district==='string','district yazı olmalı.')
 const text=input.text,s=normalize(text)
 const housing=/\b(?:tasina\w*|oturmak|yasamak|ev ar\w*|konut|ev tut\w*|ev bul\w*|ev bak\w*|kiralik ev|satilik ev|daire|ailem\w*|cocuklarim\w*|cocuklu|muhit ari\w*|ev istiyorum|ev kirala\w*)\b/.test(s)&&!/\b(?:acmak|kurmak|isletme\w*|sube\w*|acacagim)\b/.test(s)
 const profile=input.profile??(input.sector==='family'||!input.sector&&housing?'family':/sube|zincir/.test(s)?'branch':/esnaf|dukkani[m]|isletmem/.test(s)?'merchant':/hizmet dengesi|sehir planla/.test(s)?'planning':'entrepreneur')
 guard(['family','entrepreneur','branch','merchant','planning'].includes(profile),'Geçersiz profil.')
 const cityKey=String(input.city??'').trim()
 const found=cityKey?cities.filter(c=>c.id===Number(cityKey)||normalize(c.name)===normalize(cityKey)):cities.filter(c=>new RegExp('\\b'+normalize(c.name)+'(?:da|de|ta|te)?\\b').test(s))
 let city=found.length===1?found[0]:null
 if(!cityKey&&!found.length){
  const districts=cities.filter(c=>c.districts.some(d=>normalize(d).length>4&&normalize(d)!=='merkez'&&new RegExp('\\b'+normalize(d)+'(?:da|de|ta|te)?\\b').test(s)))
  if(districts.length===1)city=districts[0]
 }
 const selected=profile==='family'?family:input.sector?sectors.find(x=>x.id===input.sector):null
 if(input.sector)guard(selected,'Geçersiz sector. /v3/sectors listesinden seçin.')
 const ids=selected?[selected.id]:detect(s)
 const sector=selected??(ids.length===1?sectors.find(t=>t.id===ids[0]):null)
 const district=city?.districts.find(d=>input.district?normalize(d)===normalize(input.district):(normalize(d)!=='merkez'||/\bmerkez(?:de| ilce\w*)?\b/.test(s))&&normalize(d)!==normalize(city.name)&&new RegExp('\\b'+normalize(d)+'(?:da|de|ta|te)?\\b').test(s))
 if(input.district&&city)guard(district,'İlçe, seçilen il ile eşleşmedi.')
 const sale=/\b(?:satilik|satin al\w*|satinal\w*)\b/.test(s),rent=/\b(?:kira\w*|aylik|yillik)\b/.test(s)
 const deal=input.deal??(sale&&!rent?'sale':'rent')
 guard(['rent','sale'].includes(deal),'deal rent veya sale olmalı.')
 const raw=amount(text)
 const annual=/\byillik\b/.test(s)&&deal==='rent'
 const cash=input.budget??(annual&&raw!=null?Math.round(raw*100/12)/100:raw)
 const area=input.minArea??Number(text.toLocaleLowerCase('tr').match(/(\d+)\s*(?:m²|m2|metrekare|metre kare)/)?.[1]||0)
 guard(cash===null||typeof cash==='number'&&cash>0&&cash<=1e12,'budget TL cinsinden pozitif sayı olmalı.')
 guard(typeof area==='number'&&area>=0&&area<=100000,'minArea hatalı.')
 const focus=[]
 for(const [key,pattern] of [['university',/universite|kampus|fakulte/],['school',/\b(?:okul|lise|ilkokul|ortaokul)/],['kindergarten',/\b(?:anaokul|ana okul|kres)/],['playground',/oyun alani|cocuk parki/],['market',/\bmarket|bakkal/],['pharmacy',/eczane/],['stationery',/kirtasiye/],['transit',/otobus|ulasim|metro\b|durak|tramvay|toplu tasima/],['parking',/otopark/],['mainRoad',/ana yol|anayol|ana cadde|kamyon|\btir\b|yukleme/],['park',/\bpark(?:a|in|lar|ta)?\b|parki/],['hospital',/hastane/],['mall',/avm|alisveris merkez/],['library',/kutuphane/]])if(pattern.test(s)&&sector?.id!==key)focus.push(key)
 const groupWords={school:'okul|lise',kindergarten:'anaokul|kres',market:'market|bakkal',park:'park',hospital:'hastane',university:'universite|kampus',pharmacy:'eczane',stationery:'kirtasiye',transit:'otobus|metro|durak|tramvay',mall:'avm',library:'kutuphane',parking:'otopark',mainRoad:'ana yol|ana cadde',playground:'oyun alani'}
 const avoidKeys=focus.filter(k=>new RegExp('\\b(?:'+groupWords[k]+')\\w* (?:cok )?(?:uzak|olmasin|yakin olmasin|istemiyorum)\\b').test(s))
 const avoid=focus.length>0&&focus.length===avoidKeys.length
 const truck=/\b(?:kamyon\w*|tir|tirlar\w*|agir arac\w*|yukleme|sevkiyat)\b/.test(s)
 const mode=input.bakeryMode??(/sadece satis|yalnizca satis|satis noktasi|uretim yapmay/.test(s)?'retail':/son pisir/.test(s)?'finish':/ekmek|sade pide|uretim|imalat|un kamyon/.test(s)?'production':'unknown')
 guard(['production','retail','finish','unknown'].includes(mode),'bakeryMode geçersiz.')
 const capacity=input.dailyKg??Number(s.replace(/(\d) (\d{3})\b/g,'$1$2').match(/(\d+) (?:kg|kilo)/)?.[1]||0)
 guard(Number.isFinite(capacity)&&capacity>=0&&capacity<=10000000,'dailyKg geçersiz.')
 let question=null,field=null,options=[]
 if(!city){field='city';question='Hangi ilde iş yeri arıyorsun?';options=cities.map(x=>({id:x.id,label:x.name}))}
 else if(!sector){field='sector';question=ids.length>1?'Önce hangi iş kolunu inceleyelim?':'Hangi işletmeyi açmayı düşünüyorsun?';options=ids.length?choices.filter(x=>ids.includes(x.id)||ids.includes('suggest:'+x.id)):choices}
 else if((sale&&rent&&!input.deal)||(!rent&&!sale&&!input.deal&&cash!==null)){field='deal';question='Bütçeyi aylık kira olarak mı, satın alma bedeli olarak mı kullanayım?';options=[{id:'rent',label:'Aylık kira'},{id:'sale',label:'Satın alma'}]}
 return {profile,truck,mode,capacity,avoidKeys,city,sector,district:district??null,deal,budget:cash,minArea:area,focus,avoid,question,field,options,assumedDeal:!input.deal&&!sale&&!rent}
}
