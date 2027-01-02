# Compara a las 15: duelos de todas contra todas por casta, y lo que hace cada una en partidas completas de bots.
#   LUAU=... python medir_especies.py duelos 12     (veces que se pelea cada pareja en cada casta)
#   LUAU=... python medir_especies.py partidas 6 Desierto Sabana   (partidas por mapa)
# La juega el cerebro de los bots, sin paredes: dice cómo se comparan, no lo que hará una persona que apunta bien.
import os,re,subprocess,sys
from collections import defaultdict
from concurrent.futures import ThreadPoolExecutor
AQUI=os.path.dirname(os.path.abspath(__file__)); modo,n=sys.argv[1],int(sys.argv[2])
def una(x):
    mapa,semilla,duelo,parte=x
    e=dict(os.environ,**({'DUELO':str(duelo),'PARTE':str(parte),'PARTES':'5'} if duelo else {}))
    p=subprocess.run([sys.executable,os.path.join(AQUI,'correr.py'),'bots',mapa,'0',str(semilla)],capture_output=True,text=True,encoding='utf8',errors='replace',env=e)
    return duelo,p.stdout.splitlines()
with ThreadPoolExecutor(8) as ex:
    if modo=='duelos': todo=list(ex.map(una,[('Desierto',s,f,q) for f in (2,3,4) for s in range(1,n+1) for q in range(5)]))
    else: todo=list(ex.map(una,[(m,s,None,0) for m in sys.argv[3:] for s in range(1,n+1)]))
fallas={l.split('todo.lua')[-1][:200] for _,ls in todo for l in ls if l.startswith('ERROR') and 'Progreso' not in l}
if modo=='duelos':
    g=defaultdict(lambda:[0,0]); par=defaultdict(lambda:[0,0]); t=defaultdict(list); hab=defaultdict(list)
    for f,ls in todo:
        for l in ls:
            if not l.startswith('DUELO'): continue
            _,a,b,x,y,s,ha,hb=l.split(); hab[a].append(float(ha)); hab[b].append(float(hb)); x,y=float(x),float(y); p=1 if x>y else 0 if y>x else .5
            t[f].append(float(s))
            for h,o,q in ((a,b,p),(b,a,1-p)):
                g[h,f][0]+=q; g[h,f][1]+=1; par[h,o][0]+=q; par[h,o][1]+=1
    pc=lambda v:100*v[0]/max(1,v[1])
    hs=sorted({h for h,_ in g},key=lambda h:-sum(pc(g[h,f]) for f in (2,3,4)))
    print('gana %           Soldado Major Super  todas  hab | mejor contra / peor contra')
    for h in hs:
        o=sorted((pc(par[h,x]),x) for x in hs if x!=h)
        print(f"{h:15s} "+' '.join(f"{pc(g[h,f]):6.0f}" for f in (2,3,4))+f" {sum(pc(g[h,f]) for f in (2,3,4))/3:6.0f} {100*sum(hab[h])/len(hab[h]):4.0f} | "+', '.join(f'{x} {v:.0f}' for v,x in o[-2:])+' / '+', '.join(f'{x} {v:.0f}' for v,x in o[:3]))
    print('segundos por duelo',{f:round(sum(v)/len(v),1) for f,v in t.items()})
else:
    c=defaultdict(lambda:[0]*7)
    for _,ls in todo:
        for l in ls:
            if l.startswith('ESP'):
                p=l.split(); 
                for k in ((p[1],p[2]),(p[1],'T'),('TODAS',p[2])): c[k]=[a+float(b) for a,b in zip(c[k],p[3:])]
    print('por minuto viva: daño a hormigas, a la reina, a bichos, con habilidad; bajas por muerte')
    for k in sorted(c,key=lambda k:(k[1],-c[k][1]/max(1,c[k][0]))):
        t,h,r,b,hab,ba,m=c[k]; q=60/max(t,1)
        print(f"{k[0]:15s}{k[1]} min {t/60:6.0f}  {h*q:6.1f} {r*q:6.1f} {b*q:6.1f} {hab*q:6.1f}   {ba/max(m,1):.2f}  vive {t/max(m,1):.0f} s")
for x in list(fallas)[:6]: print('FALLA',x)
