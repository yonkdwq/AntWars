# Corre las pantallas de inicio, de morir y de los grupos sin Studio: toca sus botones, revisa que pase lo que debe y las dibuja en
# ocho tamaños para revisar que nada se salga, se encime ni quede cortado. Uso:
#   LUAU=ruta/a/luau python herramientas/prueba-pantallas/correr.py [carpeta para las imágenes]
# Las imágenes y las medidas necesitan node con playwright. FUENTES=carpeta con Montserrat (la letra de Roblox) y RETRATOS=carpeta con
# r_<especie>.png son opcionales; sin ellas la letra es otra y las hormigas salen como un cuadro.
import json,os,re,subprocess,sys,tempfile
AQUI=os.path.dirname(os.path.abspath(__file__))
R=os.path.join(AQUI,'..','..','src','')
H=os.path.join(AQUI,'..','prueba-habilidades','')
leer=lambda p:open(p,encoding='utf8').read()
# lo mismo que arma prueba-habilidades/correr.py para "menu", pero con las pantallas encima
os.environ['SOLO_ARMAR']='1'
base=subprocess.run([sys.executable,H+'correr.py','menu'],capture_output=True,text=True,encoding='utf8').stdout
mod=lambda n:f'do local m = nuevo("ModuleScript", "{n}") m.Parent = RSx fuentes[m] = function(script)\n{leer(R+n+".lua")}\nend end'
cli=lambda f,n:f'local function {f}(script)\n{leer(R+n+".lua")}\nend'
todo='\n'.join([base,leer(AQUI+'/roblox.lua')]+[mod(n) for n in ('Marcador','Bloques','ElegirHormiga','Amigos')]+[cli('CARGAR_EQUIPO','Equipo'),cli('CARGAR_RENACER','Renacer'),cli('CARGAR_MAPA','SelectorMapa'),leer(AQUI+'/pantallas.lua')])
salida=os.path.abspath(sys.argv[1]) if len(sys.argv)>1 else tempfile.mkdtemp()
os.makedirs(salida,exist_ok=True)
f=os.path.join(salida,'todo.lua')
open(f,'w',encoding='utf8').write(todo)
p=subprocess.run([os.environ.get('LUAU','luau'),'-O2',f],capture_output=True,text=True,encoding='utf8')
fotos=[l[5:] for l in p.stdout.splitlines() if l.startswith('FOTO ')]
print('\n'.join(l for l in p.stdout.splitlines()+p.stderr.splitlines() if not l.startswith('FOTO ')))
open(os.path.join(salida,'fotos.json'),'w',encoding='utf8').write('['+',\n'.join(fotos)+']')
print(len(fotos),'fotos en',salida,flush=True)
sys.exit(p.returncode or subprocess.run(['node',os.path.join(AQUI,'dibujar.js'),salida]).returncode)
