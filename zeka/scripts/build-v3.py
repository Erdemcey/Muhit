"""Build the Turkish context index. Run from zeka: python scripts/build-v3.py <folder>
Folder: Geofabrik Turkey 2026-12-09 free shp POI + places files, geoBoundaries TUR ADM1/2 simplified GeoJSON named g1 and g2.
Dependencies: pyshp, scipy, numpy, scikit-learn, shapely >= 2.
"""
from datetime import date
import sys,os,shapefile,json,math,struct,unicodedata,base64
from collections import defaultdict,Counter
from pathlib import Path
import numpy as np, shapely as sp
from scipy.spatial import cKDTree
from sklearn.neighbors import NearestNeighbors
root=Path(sys.argv[1])
day=date.fromisoformat(sys.argv[2]).isoformat() if len(sys.argv)>2 else '2026-12-09'
def read(f):return json.loads(f.read_text('utf8'))
def norm(s):return ''.join(c for c in unicodedata.normalize('NFD',s.lower().replace('ı','i')) if c.isalnum())
cities=read(Path('data/cities.json'))
kinds='school university market pharmacy park kindergarten bank hotel hospital playground mall library cafe restaurant stationery bakery hairdresser clothing butcher florist fitness laundry carwash phones optician bookshop shoes furniture jeweller beauty grocery pastry'.split()
rename=dict(supermarket='market',convenience='market',college='university',department_store='mall',fast_food='restaurant',clothes='clothing',fitness_centre='fitness',car_wash='carwash',mobile_phone_shop='phones',shoe_shop='shoes',furniture_shop='furniture',beauty_shop='beauty',greengrocer='grocery')
pts=[];seen=set();names=[]
for file in ['gis_osm_pois_free_1','gis_osm_pois_a_free_1','gis_osm_places_free_1']:
 r=shapefile.Reader(str(root/(file+'.shp')))
 handle=open(root/(file+'.shp'),'rb');handle.seek(100)
 for row in r.iterRecords():
  length=struct.unpack('>ii',handle.read(8))[1]*2
  b=handle.read(length)
  typ=struct.unpack_from('<i',b)[0]
  if typ not in (1,5):continue
  t=row['fclass'];name=row['name'] or ''
  if typ==1:x,y=struct.unpack_from('<dd',b,4)
  else:
   lo,la,hi,ha=struct.unpack_from('<dddd',b,4)
   x,y=(lo+hi)/2,(la+ha)/2
  if 'places' in file:
   if t in ('city','national_capital','town','suburb') and name:names.append([y,x,name,t])
   continue
  kind=rename.get(t,t)
  if kind not in kinds:continue
  if kind in ['bakery','cafe','restaurant'] and any(w in norm(name) for w in ['pastane','pastahane','baklava','tatlici','patisserie','patiseri']):kind='pastry'
  y,x=round(y,5),round(x,5)
  if (kind,x,y) in seen:continue
  if kind=='university' and 'burosu' in norm(name):continue
  seen.add((kind,x,y));pts.append((y,x,kinds.index(kind)))
print('POIs',len(pts),'named areas',len(names),flush=True)
def assign(v,fn):
 objs=read(root/fn)['features']
 geoms=[sp.make_valid(sp.geometry.shape(t['geometry'])) for t in objs]
 tree=sp.STRtree(geoms)
 coords=sp.points(v[:,1],v[:,0]); q,polys=tree.query(coords,predicate='intersects')
 indices=np.full(len(v),-1,dtype=int);indices[q]=polys
 # Minor shoreline simplification. Reject points farther than ~1 km outside all polygons.
 u=np.where(indices==-1)[0]
 if len(u):
  (i,j),dist=tree.query_nearest(coords[u],max_distance=.01,return_distance=True)
  indices[u[i]]=j
 props=[t['properties'] for t in objs]
 if fn=='g1':return np.array([int(props[i]['shapeISO'][3:]) if i>=0 else -1 for i in indices])
 return [props[i]['shapeName'] if i>=0 else '' for i in indices]
v=np.array(pts);pnames=np.array([p[:2] for p in names])
assignments=assign(np.vstack([v[:,:2],pnames]),'g1')
prov=assignments[:len(v)];nprov=assignments[len(v):]
def xyz(coords):
 ang=np.radians(coords[:,:2]);a=ang[:,0];b=ang[:,1]
 return 6371000*np.column_stack((np.cos(a)*np.cos(b),np.cos(a)*np.sin(b),np.sin(a)))
globalTree=cKDTree(xyz(v))
areaRows=[];perCity={};typeIds=v[:,2].astype(int)
for city in cities:
 id=city['id'];idx=np.where(prov==id)[0];here=v[idx];d=defaultdict(list)
 for lat,lon,k in here:
  d[int(k)].append([round(lat*1e5),round(lon*1e5)])
 def pack(pairs):
  return base64.b64encode(b''.join(y.to_bytes(3,'little')+x.to_bytes(3,'little') for y,x in pairs)).decode()
 perCity[id]={'points':{k:pack(a) for k,a in d.items()},'areas':[]}
 localNames=[names[j] for j in np.where(nprov==id)[0]]
 named=[[city['lat'],city['lon'],city['name']+' merkez','city']]+[n for n in localNames if n[3] not in ('city','national_capital')]
 nmXYZ=xyz(np.array([p[:2] for p in named]));nmTree=cKDTree(nmXYZ)
 density=globalTree.query_ball_point(xyz(here),800,return_length=True)
 # Extra centres cover large neighbourhoods and commercial clusters.
 buckets=defaultdict(list)
 def accept(p,threshold):
  a,b,_=p;i,j=math.floor(a/800),math.floor(b/800)
  for m in range(i-1,i+2):
   for n in range(j-1,j+2):
    for prev in buckets.get((m,n),[]):
     if np.sum((prev-p)**2)<threshold**2:return False
  buckets[i,j].append(p);return True
 def add(p,lat,lon,label):
  indices=globalTree.query_ball_point(p,800)
  counts=np.bincount(typeIds[indices],minlength=len(kinds))
  if len(indices)<6 or (counts>0).sum()<3:return False
  areaRows.append([id,round(lat,5),round(lon,5),label[:58],counts])
  return True
 for row,p in zip(named,nmXYZ):
  if len(globalTree.query_ball_point(p,800))>=6 and accept(p,410):add(p,*row[:3])
 extras=0
 for j in np.argsort(-density.astype(float)):
  if density[j]<9 or extras>=130:break
  lat,lon,_=here[j];p=xyz(here[j:j+1])[0]
  if not accept(p,770):continue
  dist,where=nmTree.query(p)
  if dist>4000:continue
  label=named[where][2]+' çevresi'
  if add(p,lat,lon,label):extras+=1
print('candidate areas',len(areaRows),flush=True)
districts=assign(np.array([[r[1],r[2]] for r in areaRows]),'g2')
D=np.array([r[-1] for r in areaRows])
C=np.array([r[0] for r in areaRows])
# Leave the query province out. Neighbours are chosen on structural context
# and non-target amenities. Target business counts never enter these features.
X=np.log1p(D[:,[0,1,4,5,6,8,9,10,11]])
X=X/np.maximum(X.std(axis=0),.7)
for i,city in enumerate(cities):
 id=city['id'];indices=np.where(C==id)[0];other=np.where(C!=id)[0]
 if not len(indices):continue
 knn=NearestNeighbors(n_neighbors=24,algorithm='kd_tree').fit(X[other])
 dist,nn=knn.kneighbors(X[indices])
 for j,ix in enumerate(indices):
  a=areaRows[ix];dt=districts[ix]
  if norm(dt)==norm(city["name"])+"merkez":dt="Merkez"
  district=next((k for k,x in enumerate(city['districts']) if norm(x)==norm(dt)),-1)
  count=a[-1]
  # Trim extreme peers to prevent one shopping centre from controlling the result.
  expected=np.sort(D[other[nn[j]]],axis=0)[1:-2].mean(axis=0)
  enc=base64.b64encode(np.minimum(count,255).astype('uint8').tobytes()+np.rint(expected*10).astype('<u2').tobytes()).decode()
  perCity[id]['areas'].append([a[1],a[2],a[3],district,enc])
print('smallest',sorted((len(d['areas']),id) for id,d in perCity.items())[:4],flush=True)
out={'kinds':kinds,'date':day,'areas':len(areaRows),'pois':int(sum(prov>0)),'source':'© OpenStreetMap contributors via Geofabrik (ODbL 1.0) · geoBoundaries TUR ADM1/ADM2 (2021) · TurkiyeAPI','data':perCity}
Path('data/areas.json').write_text(json.dumps(out,separators=(',',':'),ensure_ascii=False))
