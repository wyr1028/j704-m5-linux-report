import re,sys,collections,statistics
last={};sent={};loops={};st=collections.defaultdict(list)
for l in open(sys.argv[1]):
 m=re.search(r'(\d+\.\d+): (\w+): (.*)',l)
 if not m:continue
 t=float(m[1]);e=m[2];s=m[3]
 if e=='pageflip':
  p,ns=re.search(r'dcp=(0x\w+) timestamp=(0x\w+)',s).groups();last['p']=p;last['ns']=int(ns,16)
 if e=='send_event' and 'p' in last:
  ns=int(re.search(r'timestamp=(0x\w+)',s)[1],16);p=last['p'];sent[ns//1000]=(p,t,ns)
  st[p+' timestamp_compensation_ms'].append((last['ns']-ns)/1e6)
 if e=='frame_complete':
  loop,ns=re.search(r'loop=(0x\w+) timestamp=(0x\w+)',s).groups();ns=int(ns,16)
  k=ns//1000
  if k in sent:
   p,ts,original=sent[k];st[p+' event_to_kwin_ms'].append((t-ts)*1000);loops[loop]=p
for k,v in st.items():
 v.sort();print(k,'n',len(v),'median',round(statistics.median(v),4),'p95',round(v[int((len(v)-1)*.95)],4),'max',round(max(v),4))
print('loops',loops)
