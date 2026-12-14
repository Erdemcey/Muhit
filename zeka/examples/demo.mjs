// Canlı API'yi okur. Herhangi bir kayıt göndermez.
import {dashboard,interpret} from './client.mjs'
const data=await dashboard('cafe')
console.table(data.items.map(({zone,name,score,oneMoreScore,reports})=>({zone,name,score,oneMoreScore,reports})))
console.log(await interpret('Kampüste fotokopi lazım'))
