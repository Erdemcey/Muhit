"""Convert the Geofabrik Turkey free SHP's two POI layers to the offline national grid.
pip install pyshp. From zeka: python scripts/index-poi.py PATH_TO_EXTRACTED_FILES YYYY-MM-DD
"""
import base64,sys,json,struct,shapefile,collections,os
from pathlib import Path
from datetime import date
root=Path(sys.argv[1]); day=date.fromisoformat(sys.argv[2])
kinds='school university stationery cafe restaurant bakery market pharmacy library hospital playground park kindergarten bank hotel mall'.split()
alias={'college':'university','convenience':'market','supermarket':'market','fast_food':'restaurant','department_store':'mall'}
grid=collections.defaultdict(bytearray)
seen=set()
counts=collections.Counter()
for file in ['gis_osm_pois_free_1','gis_osm_pois_a_free_1']:
 r=shapefile.Reader(str(root/(file+'.shp')))
 handle=open(root/(file+'.shp'),'rb')
 handle.seek(100)
 for row in r.iterRecords():
  length=struct.unpack('>ii',handle.read(8))[1]*2
  b=handle.read(length)
  typ=struct.unpack_from('<i',b)[0]
  if typ not in (1,5): continue
  t=row['fclass']
  kind=alias.get(t,t)
  if kind not in kinds:continue
  if typ==1: x,y=struct.unpack_from("<dd",b,4)
  else:
   lo,la,hi,ha=struct.unpack_from("<dddd",b,4)
   x,y=(lo+hi)/2,(la+ha)/2
  y,x=round(y*100000),round(x*100000)
  if (kind,x,y) in seen: continue
  seen.add((kind,x,y))
  grid[str((y//10000)*1000+x//10000)]+=struct.pack('<I',(kinds.index(kind)<<28)|((y%10000)<<14)|(x%10000))
  counts[kind]+=1
out=dict(date=str(day),source='© OpenStreetMap contributors · Geofabrik Turkey / ODbL 1.0',license='https://www.openstreetmap.org/copyright',kinds=kinds,counts=counts,total=len(seen),grid={k:base64.b64encode(v).decode('ascii') for k,v in grid.items()})
print(len(seen),counts,len(grid))
if len(seen)<40000:raise ValueError('incomplete input')
Path('data/tr-grid.json').write_text(json.dumps(out,separators=(',',':')))
