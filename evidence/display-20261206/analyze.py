import re,sys,collections,statistics,json
path=sys.argv[1]
lo=float(sys.argv[2]) if len(sys.argv)>2 else 0
hi=float(sys.argv[3]) if len(sys.argv)>3 else float('inf')
rows=[]; starts={}; pending={}; prev={}; stats=collections.defaultdict(lambda:collections.defaultdict(list)); counts=collections.Counter()
mapdev={'ffff00002ad30000':'506e00000.dcp','ffff00002ab90000':'286e00000.dcp'}
for l in open(path):
 m=re.search(r'(\d+\.\d+): (\w+): (.*)',l)
 if not m:continue
 t=float(m[1]); event=m[2]; msg=m[3]
 if not lo<t<hi:continue
 if event=='tracing_mark_write': print('MARK',t,msg)
 if event=='iomfb_push' and 'Method dcpep_swap_start:' in msg:
  dev=msg.split(':')[0];starts[dev]=t
  if dev in prev:stats[dev]['complete_to_start_ms'].append((t-prev[dev])*1000)
 if event=='iomfb_swap_submit':
  p,s=re.search(r'dcp=(\w+), swap_id=(\d+)',msg).groups();dev=mapdev.get(p,p)
  pending[(dev,s)]=t;counts[dev]+=1
  stats[dev]['times'].append(t)
  if dev in starts:stats[dev]['start_to_submit_ms'].append((t-starts[dev])*1000)
  if dev in prev:stats[dev]['complete_to_submit_ms'].append((t-prev[dev])*1000)
 if event=='iomfb_swap_complete':
  p,s=re.search(r'dcp=(\w+), swap_id=(\d+)',msg).groups();dev=mapdev.get(p,p);prev[dev]=t
  if (dev,s) in pending:stats[dev]['submit_to_complete_ms'].append((t-pending.pop((dev,s)))*1000)
for dev,ss in stats.items():
 ts=ss.pop('times',[])
 if len(ts)>1:
  ss['submit_interval_ms']=[(b-a)*1000 for a,b in zip(ts,ts[1:])]
  print(dev,'submits',len(ts),'rate',round((len(ts)-1)/(ts[-1]-ts[0]),2))
 for k,v in ss.items():
  v.sort();print(k,'n',len(v),'median',round(statistics.median(v),3),'p95',round(v[int((len(v)-1)*.95)],3),'min',round(v[0],3),'max',round(v[-1],3))
