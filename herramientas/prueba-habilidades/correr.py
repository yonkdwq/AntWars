# Junta el laboratorio con un Roblox de mentiras y una prueba, y la corre con Luau. Uso:
#   LUAU=ruta/a/luau python herramientas/prueba-habilidades/correr.py especies   (o quijada, punteria, hojas, sacrificio, ronda, progreso)
import glob,os,subprocess,sys,tempfile
AQUI=os.path.dirname(os.path.abspath(__file__))
R=os.path.join(AQUI,'..','..','src','')
out=[open(os.path.join(AQUI,'stubs.lua'),encoding='utf8').read()]
def mod(path,parent,name):
    src=open(path,encoding='utf8').read()
    out.append(f'do local m = nuevo("ModuleScript", "{name}") m.Parent = {parent} fuentes[m] = function(script)\n{src}\nend end')
out.append('local RSx, SSx = game:GetService("ReplicatedStorage"), game:GetService("ServerScriptService") local ESP = nuevo("Folder", "Especies") ESP.Parent = RSx')
mod(R+'Config.lua','RSx','Config'); 
out.append('do local m = nuevo("ModuleScript", "Sonidos") m.Parent = RSx fuentes[m] = function() return { tocar = function() end } end end')
mod(R+"Dibujitos.lua","RSx","Dibujitos")
mod(R+"AnimacionesReina.lua","RSx","AnimacionesReina")
mod(R+"CineReina.lua","RSx","CineReina")
for n in ('Cuerpos','Moldes'): mod(R+n+'.lua','SSx',n)
for n in ('Vestidor','Laboratorio'): mod(R+'lab/'+n+'.lua','SSx',n)
out.append('do local m = nuevo("ModuleScript", "Tierra") m.Parent = SSx fuentes[m] = function() return TIERRA end end')
mod(R+'Sacrificio.lua','SSx','Sacrificio')
mod(R+'Progreso.lua','SSx','Progreso')
for p in sorted(glob.glob(R+'lab/especies/*.lua')): mod(p,'ESP',os.path.basename(p)[:-4])
out.append('local function CARGAR_CLIENTE()\n'+open(R+'lab/LabCliente.lua',encoding='utf8').read()+'\nend')
if sys.argv[1]=='ronda': out.append('local function CARGAR_SERVIDOR(script)\n'+open(R+'Servidor.lua',encoding='utf8').read()+'\nend') # la partida completa, no el laboratorio
elif sys.argv[1]=='progreso': pass # solo Progreso.lua, con un guardado de mentiras
else: out.append(open(os.path.join(AQUI,'mundo.lua'),encoding='utf8').read())
out.append(open(os.path.join(AQUI,sys.argv[1]+'.lua'),encoding='utf8').read())
todo=os.path.join(tempfile.mkdtemp(),'todo.lua')
open(todo,'w',encoding='utf8').write('\n'.join(out))
sys.exit(subprocess.run([os.environ.get('LUAU','luau'),todo]).returncode)
