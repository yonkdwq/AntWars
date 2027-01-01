"""Arma el mapa fuera de Studio y guarda la lista de todas sus piezas.

  python3 correr.py <carpeta src> <salida.txt> [mapa] [archivo.lua]

Con dos carpetas src se comparan las salidas con diff. "mapa" cambia Config.MAPA; "archivo.lua" es opcional,
si el mapa no está en src/mapas. Necesita "luau" (github.com/luau-lang/luau) en el PATH o en la variable LUAU.
"""
import os, pathlib, subprocess, sys, tempfile

src, salida = pathlib.Path(sys.argv[1]), sys.argv[2]
mapa = sys.argv[3] if len(sys.argv) > 3 else None
aqui = pathlib.Path(__file__).parent
partes = [(aqui / "roblox.luau").read_text("utf8")]
archivos = [(n, src / f"{n}.lua") for n in "Config Piezas Hongos Cuevas Mundo Tierra Nidos Crias".split()]
if mapa:
    archivos.append(("Bosque", src / "Bosque.lua"))
    archivos.append((mapa, pathlib.Path(sys.argv[4]) if len(sys.argv) > 4 else src / "mapas" / f"{mapa}.lua"))
for nombre, ruta in archivos:
    codigo = ruta.read_text("utf8").removeprefix("--!native")
    if nombre == "Config":  # sin mapa se revisa el clásico, no uno al azar
        codigo = codigo.replace("or casilla() or alAzar()", "or casilla() or Config.MAPA")
    if nombre == "Config" and mapa:
        assert 'Config.MAPA = "clasico"' in codigo
        codigo = codigo.replace('Config.MAPA = "clasico"', f'Config.MAPA = "{mapa}"')
    partes.append(f"MODULOS.{nombre} = function()\n{codigo}\nend")
partes.append((aqui / "final.luau").read_text("utf8"))
if os.environ.get("REVISAR"):
    partes.append((aqui / "revisar.luau").read_text("utf8"))
if os.environ.get("LUGARES"):  # LUGARES=1: dónde nacen los bichos y a cuánto queda cada nido; LUGARES=todos lista además los lugares posibles
    partes.append(f"TODOS = {str(os.environ['LUGARES'] == 'todos').lower()}\n" + (aqui / "lugares.luau").read_text("utf8"))
if os.environ.get("CAMINAR"):  # CAMINAR=parte/partes (desde 0). PUNTOS="x,z;x,z" revisa solo ahí; TRAMOS="x,z,x,z;..." camina de punto en punto; PASO = studs entre salidas
    def lista(nombre):
        v = os.environ.get(nombre)
        return "{" + ",".join("{%s}" % q for q in v.split(";")) + "}" if v else "nil"
    parte, cuantas = os.environ["CAMINAR"].split("/")
    partes.append(f"PARTE, PARTES, PUNTOS, TRAMOS, PASO_REJILLA = {int(parte)}, {int(cuantas)}, {lista('PUNTOS')}, {lista('TRAMOS')}, {os.environ.get('PASO', 14)}")
    partes.append((aqui / "caminar.luau").read_text("utf8"))
with tempfile.TemporaryDirectory() as t:
    todo = pathlib.Path(t) / "todo.luau"
    todo.write_text("\n".join(partes), "utf8")
    with open(salida, "w", encoding="utf8") as f:
        r = subprocess.run([os.environ.get("LUAU", "luau"), "--codegen", "-O2", str(todo)], stdout=f, stderr=subprocess.PIPE, text=True)
fin = pathlib.Path(salida).read_text("utf8").splitlines()
print(r.stderr, "\n".join(x[:300] for x in fin if x.startswith("#")) if fin else "sin salida")
sys.exit(r.returncode)
