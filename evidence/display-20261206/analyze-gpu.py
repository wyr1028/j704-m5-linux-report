import re,sys,collections,statistics
jobs={};st=collections.defaultdict(list);counts=collections.Counter();bins=collections.defaultdict(collections.Counter)
for l in open(sys.argv[1]):
 m=re.search(r'^\s*(.+)-(\d+)\s+\[\d+\].*? (\d+\.\d+): (\w+): (.*)',l)
 if not m:continue
 task,pid,t,e,s=m.groups();t=float(t)
 if e=='iomfb_swap_submit' and '2ad30000' in s:bins[int(t)]['external_submits']+=1
 if e.startswith('drm_sched_job_'):
  f=re.search(r'fence=(\d+:\d+)',s)
  if not f:continue
  f=f[1]
  if e=='drm_sched_job_queue':jobs[f]=[task,t,None];counts[task]+=1
  if e=='drm_sched_job_run' and f in jobs:jobs[f][2]=t
  if e=='drm_sched_job_done' and f in jobs:
   who,q,r=jobs.pop(f)
   st[who+' queue_to_done_ms'].append((t-q)*1000)
   if r is not None:
    st[who+' queue_to_run_ms'].append((r-q)*1000);st[who+' run_to_done_ms'].append((t-r)*1000)
   if who=='kwin_wayland':bins[int(t)]['kwin_gpu_jobs']+=1
print('queued',dict(counts))
for k,v in st.items():
 if not k.startswith('kwin'):continue
 v.sort();print(k,'n',len(v),'median',round(statistics.median(v),4),'p95',round(v[int((len(v)-1)*.95)],4),'p99',round(v[int((len(v)-1)*.99)],4),'max',round(max(v),4))
print('per second',dict(bins))
