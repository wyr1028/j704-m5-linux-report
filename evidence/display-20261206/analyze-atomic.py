import re,collections,statistics,sys
pending={};stat=collections.defaultdict(list);taildev={};lastatomic={};flush={}
for l in open(sys.argv[1]):
 m=re.search(r'^\s*(.+)-(\d+)\s+\[\d+\].*? (\d+\.\d+): (\w+): (.*)',l)
 if not m:continue
 task,pid,t,e,msg=m.groups();t=float(t)
 if e.endswith('_enter'):
  base=e[:-6];pending[(pid,base)]=t
  if base=='atomic' and task=='DP-2':lastatomic['DP-2']=t
  if base=='flush':
   taildev[pid]='unknown'
  if base=='tail':taildev[pid]='unknown'
 if e=='iomfb_push' and 'Method dcpep_swap_start:' in msg:
  dev=msg.split(':')[0];taildev[pid]=dev
  if dev=='506e00000.dcp' and 'DP-2' in lastatomic:stat['DP-2 atomic_enter_to_swap_start_ms'].append((t-lastatomic['DP-2'])*1000)
 if e.endswith('_exit'):
  base=e[:-5];key=(pid,base)
  if key in pending:
   who=task if base=='atomic' else taildev.get(pid,task)
   stat[who+' '+base+'_ms'].append((t-pending.pop(key))*1000)
for k,v in stat.items():
 v.sort(); print(k,'n',len(v),'median',round(statistics.median(v),4),'p95',round(v[int(.95*(len(v)-1))],4),'max',round(max(v),4))
