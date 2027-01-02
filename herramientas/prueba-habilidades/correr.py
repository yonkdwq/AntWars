# Junta el laboratorio con un Roblox de mentiras y una prueba, y la corre con Luau. Uso:
#   LUAU=ruta/a/luau python herramientas/prueba-habilidades/correr.py especies   (o quijada, punteria, hojas, sacrificio, ronda, menu, grupos, mordidas, progreso)
#   ... correr.py eventos RioSeco   (o Sabana, Desierto, Picnic): el evento de ese mapa, con el Servidor.lua de verdad
#   ... correr.py bots Desierto 1 7   (mapa, personas en la colonia 1, o en las dos: 4-2, y semilla): una partida completa de bots, y al final sus números
import glob,os,subprocess,sys,tempfile
AQUI=os.path.dirname(os.path.abspath(__file__))
R=os.path.join(os.environ.get('SRC') or os.path.join(AQUI,'..','..','src'),'')
out=[open(os.path.join(AQUI,'stubs.lua'),encoding='utf8').read()]
def mod(path,parent,name):
    src=open(path,encoding='utf8').read().replace('or casilla() or alAzar()','or casilla() or Config.MAPA') # las pruebas no arrancan en un mapa al azar
    out.append(f'do local m = nuevo("ModuleScript", "{name}") m.Parent = {parent} fuentes[m] = function(script)\n{src}\nend end')
out.append('local RSx, SSx = game:GetService("ReplicatedStorage"), game:GetService("ServerScriptService") local ESP = nuevo("Folder", "Especies") ESP.Parent = RSx')
if sys.argv[1] in ('eventos','bots'):
    out.append(f'local MAPA = "{sys.argv[2]}" local MAPASx = nuevo("Folder", "Mapas") MAPASx.Parent = RSx')
    mod(R+'mapas/'+sys.argv[2]+'.lua','MAPASx',sys.argv[2])
    out.append('do local m = nuevo("ModuleScript", "Config") m.Parent = RSx fuentes[m] = function(script)\n'+open(R+'Config.lua',encoding='utf8').read().replace('Config.MAPA = "clasico"',f'Config.MAPA = "{sys.argv[2]}"').replace('or casilla() or alAzar()','or casilla() or Config.MAPA')+'\nend end')
else: mod(R+'Config.lua','RSx','Config')
out.append('do local m = nuevo("ModuleScript", "Sonidos") m.Parent = RSx fuentes[m] = function() return { tocar = function() end } end end')
mod(R+"Dibujitos.lua","RSx","Dibujitos")
if os.path.exists(R+"Mando.lua"): mod(R+"Mando.lua","RSx","Mando")
if os.path.exists(R+"Vista.lua"): mod(R+"Vista.lua","RSx","Vista")
mod(R+"AnimacionesReina.lua","RSx","AnimacionesReina")
mod(R+"CineReina.lua","RSx","CineReina")
if os.path.exists(R+'Equipos.lua'): mod(R+'Equipos.lua','RSx','Equipos')
if os.path.exists(R+'Grupos.lua'): mod(R+'Grupos.lua','SSx','Grupos')
for n in ('Cuerpos','Moldes'): mod(R+n+'.lua','SSx',n)
for n in ('Vestidor','Laboratorio'): mod(R+'lab/'+n+'.lua','SSx',n)
out.append('do local m = nuevo("ModuleScript", "Tierra") m.Parent = SSx fuentes[m] = function() return TIERRA end end')
mod(R+'Sacrificio.lua','SSx','Sacrificio')
mod(R+'Progreso.lua','SSx','Progreso')
mod(R+'EventosMapa.lua','SSx','EventosMapa')
for p in sorted(glob.glob(R+'lab/especies/*.lua')): mod(p,'ESP',os.path.basename(p)[:-4])
out.append('local function CARGAR_CLIENTE()\n'+open(R+'lab/LabCliente.lua',encoding='utf8').read()+'\nend')
if sys.argv[1] in ('ronda','menu','grupos','eventos','bots','mordidas'): out.append('local function CARGAR_SERVIDOR(script)\n'+open(R+'Servidor.lua',encoding='utf8').read()+'\nend') # la partida completa, no el laboratorio
elif sys.argv[1]=='progreso': pass # solo Progreso.lua, con un guardado de mentiras
else: out.append(open(os.path.join(AQUI,'mundo.lua'),encoding='utf8').read())
if sys.argv[1] in ('menu','grupos'): out.append(open(os.path.join(AQUI,'ronda.lua'),encoding='utf8').read().split('local guion =')[0]) # el mismo Roblox de mentiras que la ronda
out.append(open(os.path.join(AQUI,sys.argv[1]+'.lua'),encoding='utf8').read())
if sys.argv[1]=='bots': out.insert(0,'local PERSONAS, ENFRENTE, SEMILLA = %s, %s, %s local DUELO, PARTE, PARTES = %s, %s, %s' % (*(sys.argv[3]+'-0').split('-')[:2],sys.argv[4],os.environ.get('DUELO') or 'nil',os.environ.get('PARTE') or 0,os.environ.get('PARTES') or 1))
if os.environ.get('SOLO_ARMAR'): # lo usa prueba-pantallas: el mundo armado, sin la prueba
    sys.stdout.reconfigure(encoding='utf8') ; print('\n'.join(out[:-1])) ; sys.exit()
todo=os.path.join(tempfile.mkdtemp(),'todo.lua')
open(todo,'w',encoding='utf8').write('\n'.join(out))
sys.exit(subprocess.run([os.environ.get('LUAU','luau'),'-O2','--codegen',todo]).returncode)
