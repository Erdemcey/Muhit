import {interpret} from '../src/nlp.mjs'
const samples={
stationery:['Sınav notlarını fotokopi çektirecek yer arıyorum','Renkli çıktı çıkaramıyorum','Okulda kırtasiye olsa','Yakında defter satan yer lazım','Belge bastırmak istiyorum'],
cafe:['Çevrede kahve içebileceğimiz mekan yok','Sessiz bir kafe istiyoruz','Kahveci çok uzak','Kütüphane yanında cafe lazım','Oturalım çay içelim'],
pastry:['Buralarda tatlı alacak yer bulamıyorum','Doğum günü için pasta sipariş etmek istiyorum','Yeni pastane açılsa','Mahallede baklavacı lazım','Akşam tatlıcı arıyorum'],
other:['Park gerek','Otobüs saatleri çok seyrek','Spor salonu arıyorum','Banka şubesi yok','Meyve satan manav lazım']}
let good=0,uncertain=0,n=0
for(const [label,phrases] of Object.entries(samples))for(const text of phrases){
 const result=interpret(text)
 const predicted=result.category??(result.reason==='unsupported'?'other':'uncertain')
 n++
 if(predicted==='uncertain')uncertain++
 if(label===predicted)good++
 console.log(text,label,predicted)
}
console.log({total:n,correct:good,uncertain,incorrect:n-good-uncertain})
