import re,sys,glob,os,collections,json
D=sys.argv[1]
files=glob.glob(D+'/*.txt')
hdr=re.compile(r'^package ([0-9a-f]{64})',re.M)
blocks={}  # (pkg,mod,name)->text
pkgname={}
for f in files:
    t=open(f).read()
    m=hdr.search(t)
    if not m: continue
    pkg=m.group(1)
    mm=re.search(r'^metadata (\S+)',t,re.M); pkgname[pkg]=mm.group(1) if mm else os.path.basename(f)
    mod=None; cur=None; buf=[]
    def flush():
        if cur: blocks[cur]='\n'.join(buf)
    for line in t.split('\n'):
        if line.startswith('module '):
            flush(); cur=None; buf=[]; mod=line.split()[1]; continue
        if line and not line[0].isspace():
            flush(); buf=[line]
            w=line.split()
            if w[0] in('def',) : cur=(pkg,mod,w[1])
            elif w[0]=='template': cur=(pkg,mod,'template:'+w[1])
            elif w[0]=='interface': cur=(pkg,mod,'interface:'+w[1].strip('('))
            elif w[0] in('record','variant','enum','synonym') :
                nm=[x for x in w[1:] if not x.startswith('@')][0]; cur=(pkg,mod,'type:'+nm)
            elif w[0] in('exception',): cur=(pkg,mod,'exception:'+w[1])
            else: cur=None
        else: buf.append(line)
    flush()
byname=collections.defaultdict(list)
for k in blocks: byname[(k[0],k[1],k[2].split(':',1)[-1])].append(k)
refre=re.compile(r'(?:\b([0-9a-f]{64}):)?\b((?:[A-Z][A-Za-z0-9_]*\.)*[A-Z][A-Za-z0-9_]*):([^\s()<>,;{}@]+)')
def refs(pkg,text):
    out=set()
    for p,mod,nm in refre.findall(text):
        p=p or pkg
        nm=nm.split('.')[0]  # Type.field -> Type
        for k in byname.get((p,mod,nm),[]): out.add(k)
        # constructor Mod:Type:Ctor
        if ':' in nm:
            for k in byname.get((p,mod,nm.split(':')[0]),[]): out.add(k)
    return out
roots=[k for k in blocks if pkgname.get(k[0],'').startswith(('ntt-0.13','wormhole-core-0.15'))]
seen=set(roots); stack=list(roots)
while stack:
    k=stack.pop()
    for r in refs(k[0],blocks[k]):
        if r not in seen: seen.add(r); stack.append(r)
per=collections.Counter(); lines=collections.Counter()
for k in seen: per[pkgname[k[0]]]+=1; lines[pkgname[k[0]]]+=blocks[k].count('\n')+1
print('reachable blocks',len(seen),'lines',sum(lines.values()))
for n,c in per.most_common(): print(f'{c:5} blocks {lines[n]:6} lines  {n}')
alltext='\n'.join(blocks[k] for k in seen)
B=collections.Counter(re.findall(r'\b[A-Z][A-Z0-9]*(?:_[A-Z0-9]+)+\b',alltext))
print('builtins',len(B)); print(sorted(B.items(),key=lambda x:-x[1]))
KW=r'\b(upure|ubind|create|exercise|exercise_interface|fetch|fetch_interface|signatory_interface|observer_interface|view_interface|call_interface|to_interface|from_interface|unsafe_from_interface|to_required_interface|from_required_interface|interface_template_type_rep|throw|try|catch|to_any_exception|from_any_exception|to_any|from_any|type_rep|case|let|letrec|rec|loc|uget_time|get_time|choice_controller|choice_observer|ledger_time_lt|embed_expr|lookup_by_key|fetch_by_key|exercise_by_key|archive|nil|cons|some|none)\b'
print(sorted(collections.Counter(re.findall(KW,alltext)).items(),key=lambda x:-x[1]))
print('templates',sum(1 for k in seen if k[2].startswith('template:')),'interfaces',sum(1 for k in seen if k[2].startswith('interface:')),'exceptions',sum(1 for k in seen if k[2].startswith('exception:')))
print('Numeric types',sorted(set(re.findall(r'Numeric \d+',alltext))))
print('tyabs',alltext.count('/\\'),'lambdas',alltext.count('\\('),'struct dict',alltext.count('<m_'))
# recursion: SCCs over reachable def graph
G={k:[r for r in refs(k[0],blocks[k]) if r in seen and r!=k] for k in seen}
selfrec=[k for k in seen if k in refs(k[0],blocks[k]) and k[2].startswith(('$','')) and not k[2].startswith(('template:','type:','interface:'))]
idx={};low={};st=[];on=set();sccs=[];c=[0]
sys.setrecursionlimit(100000)
def sc(v):
    idx[v]=low[v]=c[0];c[0]+=1;st.append(v);on.add(v)
    for w in G[v]:
        if w not in idx: sc(w); low[v]=min(low[v],low[w])
        elif w in on: low[v]=min(low[v],idx[w])
    if low[v]==idx[v]:
        comp=[]
        while True:
            w=st.pop();on.discard(w);comp.append(w)
            if w==v:break
        sccs.append(comp)
for v in G:
    if v not in idx: sc(v)
rec=[s for s in sccs if len(s)>1]+[[k] for k in selfrec]
fns=[s for s in rec if any(not x[2].startswith(('type:','template:','interface:','exception:')) for x in s)]
print('recursive groups (functions)',len(fns))
cnt=collections.Counter(pkgname[s[0][0]] for s in fns); print(cnt)
for s in fns:
    if pkgname[s[0][0]].startswith(('ntt-0.13','wormhole-core')): print('  ',[x[1]+':'+x[2] for x in s][:4])
