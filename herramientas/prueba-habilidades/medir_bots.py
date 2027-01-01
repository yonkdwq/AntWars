# Corre muchas partidas de bots a la vez y saca promedios. Uso: LUAU=... python medir_bots.py Desierto 24 0 1 2
#   (mapa, partidas de cada una, y cuántas personas atacan: una lista. 4-2 = cuatro contra dos). SRC=carpeta/src mide otra versión.
import os,re,subprocess,sys
from concurrent.futures import ThreadPoolExecutor
AQUI=os.path.dirname(os.path.abspath(__file__))
mapa,n,gente=sys.argv[1],int(sys.argv[2]),sys.argv[3:]
def una(x):
    g,s=x
    p=subprocess.run([sys.executable,os.path.join(AQUI,'correr.py'),'bots',mapa,g,str(s)],capture_output=True,text=True,encoding='utf8',errors='replace')
    m=re.search(r'DATOS (.*)',p.stdout)
    return g,dict(c.split('=') for c in m[1].split()) if m else None,[l for l in p.stdout.splitlines() if 'ERROR' in l]+p.stderr.splitlines()[:3]
with ThreadPoolExecutor(9) as ex: todo=list(ex.map(una,[(g,s) for g in gente for s in range(1,n+1)]))
fallas=set()
for g in gente:
    r=[d for q,d,_ in todo if q==g and d]
    for q,d,e in todo: fallas.update(x.split('todo.lua')[-1][:200] for x in e if 'Progreso' not in x)
    f=lambda k:[float(d[k]) for d in r if d[k] not in('nunca','nil')]
    prom=lambda k:sum(f(k))/max(1,len(f(k)))
    c=[d for d in r if d['cayo']!='nil']
    print(f"personas {g}: {len(r)} partidas, caen {len(c)} reinas (rival {sum(d['cayo']=='2' for d in r)}), dura {prom('dura')/60:.1f} min [{min(f('dura'))/60:.1f} a {max(f('dura'))/60:.1f}]")
    ent=[float(d['dura'])-float(d['primera2']) for d in c if d['cayo']=='2']
    if ent: print(f"   de la primera mordida a que cae: {sum(ent)/len(ent):.0f} s")
    print('   '+'  '.join(f"{k} {prom(k):.2f}" for k in ('vida1','vida2','gente2','bots1','bots2','primera2','llego2','llego3','llego4','super','botsSuper','defienden','solas','bajas1','bajas2','habilidades','daHab')))
for x in sorted(fallas)[:8]: print('  FALLA',x)
