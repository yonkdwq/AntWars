"""Bichos del Desierto (Pinacate y Cochinilla) y del Picnic (Mosca y LarvaMosca), hechos con cajas.

  python diseno.py                               escribe modelos/*.rbxmx; luego corre herramientas/GenerarMoldes.ps1
  blender -b -P diseno.py -- <carpeta> [picnic]  dibuja las muestras

Y hacia arriba, el frente es -Z y el piso está en y = 0. La primera pieza de cada grupo es su base.
Choca la caja que encierra a los grupos Torax, Gaster y Cabeza: debe quedar como la del Escarabajo (o la del Pulgon; a la Cochinilla y a la LarvaMosca, que son bajitas, Cuerpos.lua les sube la caja). Lo que va en "Adorno" no cuenta.
"""
import math, pathlib, sys
RAIZ = pathlib.Path(__file__).resolve().parents[2]

def mul(a, b): return [[sum(a[i][k] * b[k][j] for k in range(3)) for j in range(3)] for i in range(3)]
def ap(m, v): return [sum(m[i][k] * v[k] for k in range(3)) for i in range(3)]
def rot(rx=0, ry=0, rz=0):
    c, s = math.cos, math.sin
    return mul(mul([[c(ry), 0, s(ry)], [0, 1, 0], [-s(ry), 0, c(ry)]], [[1, 0, 0], [0, c(rx), -s(rx)], [0, s(rx), c(rx)]]), [[c(rz), -s(rz), 0], [s(rz), c(rz), 0], [0, 0, 1]])

class Bicho:
    def __init__(s): s.p = []
    def caja(s, g, n, t, p, c, r=(0, 0, 0), marco=None):
        m, q = rot(*r), list(p)
        if marco:
            o, a = marco; f = rot(*a); q = [o[i] + v for i, v in enumerate(ap(f, p))]; m = mul(f, m)
        s.p.append((g, n, t, q, m, c))
    def par(s, g, n, t, p, c, r=(0, 0, 0), marco=None):
        "a los dos lados. Si el grupo acaba en I, el otro es el D"
        s.caja(g, n, t, (-p[0], p[1], p[2]), c, (r[0], -r[1], -r[2]), marco)
        s.caja(otro(g), n, t, p, c, r, marco)
    def linea(s, g, n, a, b, w, c):
        "del punto a al b, a los dos lados (a y b son los de la derecha)"
        for k, gg in ((-1, g), (1, otro(g))):
            A, B = (a[0] * k, a[1], a[2]), (b[0] * k, b[1], b[2])
            d = [B[i] - A[i] for i in range(3)]; l = math.sqrt(sum(q * q for q in d))
            m = rot(-math.asin(d[1] / l), math.atan2(d[0], d[2]))
            s.p.append((gg, n, (w, w, l + w * 0.5), [(A[i] + B[i]) / 2 for i in range(3)], m, c))
def otro(g): return g.replace("I", "D") if g[-1] in "I123" else g

def pinacate():
    "como las dos fotos que mandó yona: gota negra acostillada con brillo vino, cuello redondo, cintura angosta y la cola en alto. El acorazado es este mismo, más grande"
    b = Bicho()
    # negro cálido: Cielo sube la viveza y un negro azulado se veía azul, que es el color de las aliadas
    OSC, CUE, VINO, LUZ, PATA = "28211C", "382E28", "3E2523", "584840", "30271F"
    b.caja("Torax", "Torax", (1.5, 1.2, 2.4), (0, 2.4, -0.6), OSC)                      # la cintura
    b.caja("Torax", "Pronoto", (2.9, 1.3, 1.25), (0, 2.65, -1.75), CUE)                 # cuello redondo: tres cajas cruzadas
    b.caja("Torax", "Pronoto", (2.2, 1.3, 1.75), (0, 2.65, -1.75), CUE)
    b.caja("Torax", "Lomo", (1.9, 0.34, 1.2), (0, 3.42, -1.72), "463A32")
    f, z = ((0, 3.1, 1.15), (-0.36, 0, 0)), (0, 0, 0)
    # la gota: angosta adelante, ancha en medio y en punta atrás
    for g, w, h, l, y, zz, c in (("Gaster", 2.7, 1.7, 3.9, -0.1, -0.15, CUE), ("Gaster", 3.6, 1.5, 2.9, -0.1, -0.15, CUE), ("Gaster", 4.2, 1.1, 1.7, -0.1, -0.15, CUE),
                                 ("Gaster", 2.0, 1.2, 0.7, -0.1, 2.1, CUE), ("Adorno", 1.1, 0.8, 0.6, -0.1, 2.7, OSC), ("Gaster", 2.6, 0.9, 3.0, -0.95, 0, OSC)):
        b.caja(g, "Gota", (w, h, l), (0, y, zz), c, z, f)
    b.caja("Gaster", "Brillo", (2.7, 0.4, 2.7), (0, 0.88, -0.15), VINO, z, f)
    b.caja("Adorno", "Costilla", (0.2, 0.2, 3.1), (0, 1.12, -0.1), LUZ, z, f)
    b.par("Adorno", "Costilla", (0.2, 0.2, 2.8), (0.62, 1.12, -0.12), LUZ, z, f)
    b.par("Adorno", "Costilla", (0.2, 0.2, 2.5), (1.2, 1.08, -0.15), LUZ, z, f)
    b.caja("Cabeza", "Cabeza", (1.4, 1.0, 1.1), (0, 2.25, -2.9), CUE, (-0.15, 0, 0))
    b.par("OjoI", "Ojo", (0.34, 0.42, 0.4), (0.68, 2.42, -3.0), "0E0B0C")
    b.par("OjoI", "Brillo", (0.13, 0.14, 0.12), (0.8, 2.54, -3.18), "FFE9C4")
    b.linea("AntenaI", "Antena", (0.45, 2.5, -3.3), (1.2, 2.75, -4.2), 0.19, PATA)
    b.linea("AntenaI", "Punta", (1.2, 2.75, -4.2), (1.75, 2.45, -4.9), 0.25, OSC)
    b.linea("MandibulaI", "Raiz", (0.32, 1.95, -3.25), (0.22, 1.85, -3.75), 0.28, OSC)
    # patas largas y delgadas; las de atrás se estiran
    for i, a, r, p in ((1, (0.9, 2.3, -1.6), (2.3, 2.75, -2.4), (3.1, 0.3, -3.3)), (2, (0.7, 2.2, -0.6), (2.6, 2.7, -0.3), (3.8, 0.3, 0.0)), (3, (0.8, 2.3, 0.5), (2.9, 2.9, 1.9), (3.7, 0.3, 3.7))):
        b.linea(f"PataI{i}", "Femur", a, r, 0.42, PATA)
        b.linea(f"PataI{i}", "Tibia", r, p, 0.27, OSC)
        b.par(f"PataI{i}", "Tarso", (0.6, 0.24, 0.36), (p[0] + 0.15, 0.12, p[2]), PATA)
    return b

def cochinilla():
    "la grana del nopal como la de la foto que mandó yona: un óvalo afelpado de cera blanca, con surcos grises y flecos. Sin rojo ni ojos"
    b = Bicho()
    SURCO, CERA, NATA, PELO = "8C8482", "EFEBE7", "DFD9D6", "F7F4F0"
    b.caja("Torax", "Torax", (1.62, 0.62, 2.4), (0, 0.61, 0.15), SURCO)
    b.caja("Adorno", "Surco", (1.0, 0.46, 3.3), (0, 0.53, 0.15), SURCO)
    # planita y ovalada (así la pidió yona). Los anillos de las puntas van en Adorno para que choque lo mismo de largo que el pulgón
    for g, z, w, h, c in (("Adorno", -1.55, 0.86, 0.5, NATA), ("Gaster", -1.03, 1.5, 0.7, CERA), ("Gaster", -0.45, 1.9, 0.84, NATA), ("Gaster", 0.15, 2.0, 0.9, CERA),
                          ("Gaster", 0.75, 1.9, 0.84, NATA), ("Gaster", 1.33, 1.5, 0.7, CERA), ("Adorno", 1.85, 0.86, 0.5, NATA)):
        b.caja(g, "Cera", (w, h, 0.48), (0, 0.24 + h / 2, z), c)
    for x, y, z, r in ((0.25, 0.98, -1.03, 0.5), (-0.4, 1.12, -0.45, -0.3), (0.38, 1.18, 0.15, 0.35), (-0.32, 1.12, 0.75, 0.6), (0.2, 0.98, 1.33, -0.4)):   # borlas de cera
        b.caja("Adorno", "Borla", (0.6, 0.18, 0.4), (x, y, z), PELO, (0, r, 0))
    for z, x, d in ((-1.1, 0.66, -0.3), (-0.17, 0.9, -0.08), (0.47, 0.9, 0.08), (1.4, 0.66, 0.3)):                 # flecos de la orilla
        b.linea("Adorno", "Fleco", (x, 0.45, z), (x + 0.38, 0.24, z + d), 0.14, PELO)
    b.linea("Adorno", "Filamento", (0.16, 0.45, 1.95), (0.3, 0.36, 2.8), 0.17, PELO)
    b.linea("AntenaI", "Antena", (0.2, 0.42, -1.7), (0.42, 0.34, -2.1), 0.13, PELO)
    for i, z, d in ((1, -0.63, -0.18), (2, 0.15, 0), (3, 0.93, 0.18)):                                          # patitas cortas, casi escondidas
        b.linea(f"PataI{i}", "Pata", (0.7, 0.45, z), (1.25, 0.08, z + d), 0.15, NATA)
    return b

def mosca():
    "la doméstica de la foto que mandó yona: ojotes rojos, lomo gris con cuatro rayas, cola a cuadros y alas claras hacia atrás. El acorazado es esta misma, más grande"
    b = Bicho()
    OSC, GRIS, CLARO, COLA, OCRE, PATA = "2B2521", "5E564F", "8E8478", "4A4038", "A08558", "2F2823"
    ROJO, ROJO2, ALA, VENA = "9C2A1E", "C2442F", "E4E2DA", "A8A296"
    b.caja("Torax", "Torax", (2.5, 1.9, 2.5), (0, 3.0, -0.75), GRIS)
    b.caja("Torax", "Torax", (3.3, 1.4, 1.8), (0, 2.95, -0.75), GRIS)
    b.caja("Torax", "Lomo", (2.1, 0.4, 2.1), (0, 4.0, -0.75), CLARO)
    b.par("Adorno", "Raya", (0.28, 0.12, 2.14), (0.3, 4.2, -0.75), OSC)
    b.par("Adorno", "Raya", (0.28, 0.12, 2.0), (0.84, 4.2, -0.75), OSC)
    b.caja("Torax", "Escudo", (1.5, 0.6, 0.6), (0, 3.75, 0.6), COLA)
    f, z = ((0, 2.75, 1.9), (0.12, 0, 0)), (0, 0, 0)
    for w, h, l, zz, c in ((3.1, 1.8, 1.0, -0.75, COLA), (3.9, 2.0, 1.1, 0.15, COLA), (3.1, 1.6, 0.8, 1.0, COLA)):
        b.caja("Gaster", "Cola", (w, h, l), (0, 0, zz), c, z, f)
    b.caja("Gaster", "Punta", (1.7, 1.1, 0.5), (0, -0.05, 1.5), OSC, z, f)
    b.par("Adorno", "Cuadro", (1.1, 0.14, 0.75), (0.85, 1.0, 0.15), OCRE, z, f)
    b.par("Adorno", "Cuadro", (0.75, 0.14, 0.5), (0.62, 0.8, 1.0), OCRE, z, f)
    b.caja("Cabeza", "Cabeza", (1.7, 1.5, 0.9), (0, 2.95, -2.5), COLA)
    b.caja("Cabeza", "Cara", (0.62, 1.2, 0.5), (0, 2.85, -3.05), CLARO)
    # los ojotes: dos cajas cruzadas para que se vean redondos
    b.par("OjoI", "Ojo", (1.2, 1.05, 1.0), (0.95, 3.2, -2.75), ROJO)
    b.par("OjoI", "Ojo", (0.85, 1.45, 1.0), (0.95, 3.2, -2.75), ROJO)
    b.par("OjoI", "Ojo", (0.8, 0.95, 1.25), (0.95, 3.2, -2.78), ROJO2)
    b.par("OjoI", "Brillo", (0.26, 0.28, 0.1), (1.05, 3.42, -3.42), "FFF1DC")
    b.linea("AntenaI", "Antena", (0.16, 3.3, -3.25), (0.3, 3.0, -3.7), 0.16, OSC)
    b.linea("MandibulaI", "Trompa", (0.1, 2.35, -3.0), (0.1, 1.75, -3.25), 0.24, OSC)
    # alas claras y macizas (sin transparencia, por los celulares), abiertas hacia atrás
    m = ((0, 4.05, -0.1), (-0.06, 0.42, 0))
    for k, a in ((1, m), (-1, (m[0], (m[1][0], -m[1][1], 0)))):
        b.caja("Adorno", "Ala", (1.0, 0.12, 1.2), (0.95 * k, 0, 0.75), ALA, z, a)
        b.caja("Adorno", "Ala", (1.75, 0.12, 2.5), (1.15 * k, 0, 2.4), ALA, z, a)
        b.caja("Adorno", "Ala", (1.15, 0.12, 0.6), (1.2 * k, 0, 3.85), ALA, z, a)
        b.caja("Adorno", "Vena", (0.16, 0.18, 3.3), (1.95 * k, 0, 1.9), VENA, z, a)
        b.caja("Adorno", "Vena", (0.12, 0.18, 2.9), (1.2 * k, 0, 2.4), VENA, z, a)
    for i, a, r, p in ((1, (0.9, 2.3, -1.5), (2.3, 2.6, -2.4), (3.0, 0.3, -3.3)), (2, (1.0, 2.2, -0.7), (2.7, 2.6, -0.5), (3.7, 0.3, -0.3)), (3, (0.9, 2.2, 0.1), (2.7, 2.5, 1.5), (3.5, 0.3, 2.9))):
        b.linea(f"PataI{i}", "Femur", a, r, 0.38, PATA)
        b.linea(f"PataI{i}", "Tibia", r, p, 0.26, OSC)
        b.par(f"PataI{i}", "Tarso", (0.5, 0.24, 0.4), (p[0] + 0.1, 0.12, p[2]), PATA)
    return b

def larva():
    "la de mosca doméstica de la foto, regordeta y tierna: amarilla como miel clara y cabecita café"
    b = Bicho()
    MIEL, MIEL2, PLIEGUE, CAFE, PANZA = "F0CB72", "F7DA90", "D9A94E", "7A4A2A", "E6BC62"
    b.caja("Torax", "Torax", (1.4, 1.1, 2.7), (0, 0.78, 0.2), PLIEGUE)
    # anillos gorditos, más altos en medio; angosta hacia la cabeza y redonda atrás
    for g, zz, w, h, y, c in (("Gaster", -1.05, 1.15, 1.0, 0.72, MIEL2), ("Gaster", -0.5, 1.5, 1.35, 0.86, MIEL), ("Gaster", 0.06, 1.74, 1.6, 0.96, MIEL2),
                              ("Gaster", 0.62, 1.76, 1.62, 0.96, MIEL), ("Gaster", 1.18, 1.6, 1.4, 0.86, MIEL2), ("Gaster", 1.68, 1.15, 0.95, 0.7, MIEL)):
        b.caja(g, "Anillo", (w, h, 0.46), (0, y, zz), c)
    b.caja("Cabeza", "Cabeza", (0.8, 0.72, 0.5), (0, 0.66, -1.5), CAFE)
    b.par("OjoI", "Ojo", (0.2, 0.26, 0.12), (0.24, 0.76, -1.76), "1C1411")
    b.par("OjoI", "Brillo", (0.08, 0.09, 0.06), (0.28, 0.83, -1.82), "FFF1DC")
    b.linea("MandibulaI", "Gancho", (0.12, 0.42, -1.7), (0.09, 0.34, -1.9), 0.1, "2B1C14")
    for i, zz in ((1, -0.5), (2, 0.34), (3, 1.18)):                 # bolitas de la panza, con las que se arrastra
        b.par(f"PataI{i}", "Pata", (0.42, 0.28, 0.4), (0.6, 0.14, zz), PANZA)
    return b

BICHOS = {"Pinacate": pinacate(), "Cochinilla": cochinilla(), "Mosca": mosca(), "LarvaMosca": larva()}

def casco(piezas):
    a, z = [1e9] * 3, [-1e9] * 3
    for g, _, t, p, m, _ in piezas:
        if g not in ("Torax", "Gaster", "Cabeza"): continue
        for i in range(3):
            q = sum(abs(m[i][k]) * t[k] / 2 for k in range(3)); a[i] = min(a[i], p[i] - q); z[i] = max(z[i], p[i] + q)
    return [round(v, 2) for v in a], [round(v, 2) for v in z]

def escribir():
    for nombre, b in BICHOS.items():
        s = ['<roblox version="4">', f'<Item class="Model" referent="0"><Properties><string name="Name">{nombre}</string><Ref name="PrimaryPart">1</Ref></Properties>']
        n = 0
        for g in dict.fromkeys(x[0] for x in b.p):
            s.append(f'<Item class="Model" referent="G{g}"><Properties><string name="Name">{g}</string></Properties>')
            for gg, nom, t, p, m, c in b.p:
                if gg != g: continue
                n += 1
                cf = "".join(f"<{e}>{round(v, 6):g}</{e}>" for e, v in zip("X Y Z R00 R01 R02 R10 R11 R12 R20 R21 R22".split(), [*p, *m[0], *m[1], *m[2]]))
                s.append(f'<Item class="Part" referent="{n}"><Properties><string name="Name">{nom}</string><bool name="Anchored">true</bool><token name="BottomSurface">0</token><CoordinateFrame name="CFrame">{cf}</CoordinateFrame>'
                         f'<bool name="CanCollide">false</bool><bool name="CanQuery">false</bool><bool name="CanTouch">false</bool><Color3uint8 name="Color3uint8">{int(c, 16)}</Color3uint8><bool name="Massless">true</bool><token name="Material">272</token>'
                         f'<Vector3 name="size"><X>{t[0]:g}</X><Y>{t[1]:g}</Y><Z>{t[2]:g}</Z></Vector3><token name="TopSurface">0</token></Properties></Item>')
            s.append("</Item>")
        (RAIZ / "modelos" / f"{nombre}.rbxmx").write_text("\n".join([*s, "</Item>", "</roblox>", ""]), "utf8", newline="\n")
        print(nombre, len(b.p), "piezas; choca", *casco(b.p))

def dibujar(salida):
    import bpy
    from mathutils import Matrix
    bpy.ops.wm.read_factory_settings(use_empty=True)
    esc = bpy.context.scene; mats = {}
    def mat(c):
        if c not in mats:
            m = bpy.data.materials.new(c); m.use_nodes = True
            l = [((int(c[i:i + 2], 16) / 255 + 0.055) / 1.055) ** 2.4 for i in (0, 2, 4)]
            m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (*l, 1); m.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 0.7; mats[c] = m
        return mats[c]
    def caja(t, p, m, c, dx, k):
        x, y, z = [q / 2 for q in t]; me = bpy.data.meshes.new("c")
        me.from_pydata([(a, b, d) for a in (-x, x) for b in (-y, y) for d in (-z, z)], [], [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)])
        me.materials.append(mat(c)); o = bpy.data.objects.new("c", me); esc.collection.objects.link(o)
        M = Matrix([[*m[0], p[0]], [*m[1], p[1]], [*m[2], p[2]], [0, 0, 0, 1]])
        o.matrix_world = Matrix.Translation((dx, 0, 0)) @ Matrix.Rotation(math.pi / 2, 4, "X") @ Matrix.Scale(k, 4) @ M
    # en la muestra: el normal, el chico y el acorazado (con "picnic" al final, los del Picnic)
    n, c = ("Mosca", "LarvaMosca") if "picnic" in sys.argv else ("Pinacate", "Cochinilla")
    for b, dx, k in ((BICHOS[n], 0, 1), (BICHOS[c], -7, 1), (BICHOS[n], 11, 2.1 / 1.7)):
        for g, n, t, p, m, c in b.p: caja(t, p, m, c, dx, k)
    caja((60, 0.2, 60), (0, -0.1, 0), rot(), "D9B074", 0, 1)
    s = bpy.data.lights.new("s", "SUN"); s.energy = 3; so = bpy.data.objects.new("s", s); esc.collection.objects.link(so); so.rotation_euler = (0.7, 0.3, 0.5)
    w = bpy.data.worlds.new("w"); esc.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (0.7, 0.75, 0.85, 1); w.node_tree.nodes["Background"].inputs[1].default_value = 0.7
    cam = bpy.data.cameras.new("c"); co = bpy.data.objects.new("c", cam); esc.collection.objects.link(co); esc.camera = co; cam.type = "ORTHO"; cam.ortho_scale = 27
    esc.render.engine = "CYCLES"; esc.cycles.samples = 12
    esc.render.resolution_x, esc.render.resolution_y = 1500, 600; esc.view_settings.view_transform = "Standard"
    from mathutils import Vector
    for v, d in (("frente", (-0.7, 1, 0.55)), ("arriba", (-0.3, 0.5, 1.6)), ("lado", (1, 0.05, 0.12)), ("atras", (0.6, -1, 0.6))):
        c = Vector((2, 0, 2.5)); d = Vector(d).normalized(); co.location = c + d * 60; co.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
        esc.render.filepath = str(pathlib.Path(salida) / f"{v}.png"); bpy.ops.render.render(write_still=True)

if "--" in sys.argv: dibujar(sys.argv[sys.argv.index("--") + 1])
else: escribir()
