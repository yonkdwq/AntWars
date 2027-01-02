"""Flora luminosa de afuera: los seis modelos grandes y los seis chicos, hechos con cajas.

  blender -b -P diseno.py -- <carpeta> [dia,atardecer,noche] [Mapa,Mapa]   dibuja las muestras
  python diseno.py                                    vuelve a escribir la tabla de src/Hongos.lua

Medidas en unidades del modelo (Y hacia arriba, como Roblox). El grande mide unas 16 de alto y el chico unas 3.
Color "L" = pieza que brilla con el color del mapa; "*RRGGBB" = brilla con ese color. solida = también choca. Las de color None son cajas invisibles que solo chocan.
"""
import math, pathlib, sys

def mul(a, b): return [[sum(a[i][k] * b[k][j] for k in range(3)) for j in range(3)] for i in range(3)]
def ap(m, v): return [sum(m[i][k] * v[k] for k in range(3)) for i in range(3)]
def rot(ry=0, rx=0, rz=0):
    c, s = math.cos, math.sin
    Y = [[c(ry), 0, s(ry)], [0, 1, 0], [-s(ry), 0, c(ry)]]
    X = [[1, 0, 0], [0, c(rx), -s(rx)], [0, s(rx), c(rx)]]
    Z = [[c(rz), -s(rz), 0], [s(rz), c(rz), 0], [0, 0, 1]]
    return mul(mul(Y, X), Z)

class Modelo:
    def __init__(s): s.cajas, s.m, s.o = [], rot(), [0, 0, 0]
    def en(s, x, y, z, ry=0, rx=0, rz=0):
        "marco local: lo que se ponga después va ahí"
        h = Modelo(); h.cajas = s.cajas
        h.m = mul(s.m, rot(ry, rx, rz)); p = ap(s.m, [x, y, z]); h.o = [s.o[i] + p[i] for i in range(3)]
        return h
    def caja(s, color, x, y, z, w, h, d, ry=0, rx=0, rz=0, solida=False):
        f = s.en(x, y, z, ry, rx, rz)
        s.cajas.append(dict(color=color, p=f.o, m=f.m, t=(w, h, d), solida=solida or color is None))
    def tallo(s, color, a, b, g, solida=False):
        "caja delgada del punto a al punto b"
        d = [b[i] - a[i] for i in range(3)]; l = math.sqrt(sum(q * q for q in d))
        rx = math.acos(max(-1, min(1, d[1] / l))); ry = math.atan2(d[0], d[2])
        s.caja(color, *[(a[i] + b[i]) / 2 for i in range(3)], g, l + g * 0.4, g, ry, rx, 0, solida)

def base_original(m, alto=10):  # mismo pie y mismo tallo que el hongo de antes: por abajo se rodea igual
    m.caja(None, 0, 1, 0, 5, 2, 5)
    m.caja(None, 0, 1 + alto / 2, 0, 3.5, alto, 3.5)

# --- Desierto: nopal de pencas ovaladas y delgadas, con flores en el filo de arriba (Opuntia engelmannii)
def penca(m, x, y, z, w, h, g, c, rz=0, ry=0, solida=False):
    f = m.en(x, y, z, ry, 0, rz)               # x,y,z = donde nace la penca
    f.caja(c, 0, h * 0.5, 0, w * 0.52, h, g)
    f.caja(c, 0, h * 0.53, 0, w * 0.8, h * 0.8, g - 0.16, solida=solida)
    f.caja(c, 0, h * 0.56, 0, w, h * 0.48, g - 0.32)
    return f
def tuna(f, x, y, s=1, rz=0):
    q = f.en(x, y, 0, 0.5, 0, rz); s *= 0.88
    q.caja("DDA544", 0, 0.45 * s, 0, 2.3 * s, 0.8 * s, 2.3 * s)
    q.caja("L", 0, 1.05 * s, 0, 1.35 * s, 0.75 * s, 1.35 * s)
def desierto():
    m = Modelo()
    a = penca(m, 0, -0.6, 0, 7.4, 9, 2.6, "56785A", solida=True)
    b = penca(m, -2.2, 6.6, 0.3, 5.8, 7, 2.2, "678A66", 0.62, 0.4, True)
    c = penca(m, 1.7, 7.4, -0.3, 6.2, 7.6, 2.3, "61845F", -0.3, -0.35, True)
    d = penca(c, 1.9, 5.9, 0, 3.9, 4.6, 1.8, "86A574", -0.55, 0.3)
    tuna(b, -1.1, 6.9, 1, 0.15); tuna(b, 1.9, 6.2, 0.75, -0.45)
    tuna(c, -1.3, 7.4, 0.95, 0.1); tuna(d, 0.2, 4.5, 0.85, -0.1)
    base_original(m)
    return m
def desierto_chico():
    m = Modelo()
    penca(m, 0, -0.1, 0, 1.5, 2.1, 0.62, "56785A")
    c = penca(m, 0.35, 1.5, 0, 1.0, 1.25, 0.46, "86A574", -0.5, 0.3)
    q = m.en(-0.2, 2.0, 0, 0.5, 0, 0.12)
    q.caja("DDA544", 0, 0.12, 0, 0.8, 0.28, 0.8); q.caja("L", 0, 0.34, 0, 0.46, 0.26, 0.46)
    return m

# --- Sabana: mata de pasto rojo (Themeda): tallos que se arquean y espigas que cuelgan
def espiga(m, giro, x, h, g, cs, n=3):
    f = m.en(0, 0, 0, giro)
    b, p, q = (x * 0.3, h * 0.68, 0), (x * 0.68, h, 0), (x * 1.25, h * 0.93, 0)
    f.tallo("A98C45", (0.5, 0.5, 0), b, g); f.tallo("BD9F52", b, p, g * 0.85); f.tallo("CDB062", p, q, g * 0.75)
    for i in range(n):                         # racimitos que cuelgan del arco, de mayor a menor
        t = i / max(1, n - 1); l = g * (4.2 - 0.9 * i)
        f.en(p[0] + (q[0] - p[0]) * t, p[1] + (q[1] - p[1]) * t, 0, (i - 1) * 0.5, 0, 0.35 + 0.2 * i).caja(cs[i % 2], 0, -l * 0.42, 0, g * 1.05, l * 1.1, g * 0.95)
def sabana():
    m = Modelo()
    m.caja("8C7238", 0, 0.7, 0, 3.8, 2.2, 3.8, 0.4)
    for n, (g, x, h) in enumerate([(0.9, 4.4, 6.0), (2.4, 3.4, 7.2), (4.1, 4.8, 5.0), (5.6, 3.6, 6.4)]):
        m.en(0, 0, 0, g).tallo(("A89148", "96803D", "B79E52", "A08643")[n], (0.7, 0.4, 0), (x, h, 0), 0.95)
    R, D = ("8A6248", "A67F5C"), ("B8954F", "CDAE6A")
    espiga(m, 0.2, 5.2, 15.0, 0.85, R); espiga(m, 2.3, 6.4, 12.0, 0.8, D)
    espiga(m, 4.0, 5.0, 10.0, 0.75, R, 2)
    m.caja("L", -1.6, 9.6, 1.6, 0.6, 0.6, 0.6, 0.6)  # luciérnagas quietas entre los tallos; las que vuelan ya existen
    m.caja("L", 3.0, 7.0, 2.0, 0.5, 0.5, 0.5, 0.2)
    base_original(m)
    return m
def sabana_chico():
    m = Modelo()
    m.caja("8C7238", 0, 0.12, 0, 0.7, 0.5, 0.7, 0.4)
    for g, x, h, c in [(0.3, 0.7, 2.7, "8A6248"), (2.5, 0.95, 2.0, "B8954F"), (4.5, 0.85, 1.6, "8A6248")]:
        f = m.en(0, 0, 0, g); f.tallo("B0934A", (0.05, 0.1, 0), (x, h, 0), 0.17)
        f.en(x, h, 0, 0, 0, 0.5).caja(c, 0, -0.32, 0, 0.28, 0.85, 0.24)
    m.caja("L", 0.1, 1.55, 0.3, 0.16, 0.16, 0.16, 0.5)
    return m

# --- Picnic: gomitas encimadas (lo escogió yona). El osito de arriba deja claro que es adorno y no migaja que se muerde
def gomita(m, x, y, z, r, h, c, ry=0, rx=0, rz=0, solida=True, raiz=0):
    f = m.en(x, y, z, ry, rx, rz)              # c = abajo, la franja encendida y la punta
    f.caja(c[0], 0, h * 0.21 - raiz / 2, 0, r * 2, h * 0.42 + raiz, r * 1.84, solida=solida)  # raiz = lo que baja del piso
    f.caja("*" + c[1], 0, h * 0.53, 0, r * 1.86, h * 0.26, r * 1.7, solida=solida)
    f.caja(c[2], 0, h * 0.82, 0, r * 1.48, h * 0.34, r * 1.36)
    return f
ROSA, LIMA = ("C4688C", "F0A0BF", "E0A2BB"), ("84A65E", "C2D98C", "B2C992")
UVA, LIMON = ("8D71B3", "CBB0E8", "B8A2D0"), ("D0B35C", "F3DF90", "E4D398")
MENTA = ("6CA587", "A6DDBE", "A3CBB3")
def osito(m, x, y, z, k, ry, c, rz=0):
    f = m.en(x, y, z, ry, 0, rz)
    f.caja(c[0], 0, 1.7 * k, 0, 2.7 * k, 3.0 * k, 2.1 * k, solida=True)
    f.caja("*" + c[1], 0, 1.65 * k, 1.0 * k, 1.7 * k, 1.9 * k, 0.5 * k)                    # la panza es lo que brilla
    f.caja(c[0], 0, 4.1 * k, 0.1 * k, 2.5 * k, 2.2 * k, 2.1 * k, solida=True)
    f.caja(c[2], 0, 3.8 * k, 1.25 * k, 1.2 * k, 0.9 * k, 0.6 * k)
    for l in (-1, 1):
        f.caja(c[2], l * 1.05 * k, 5.3 * k, 0, 0.95 * k, 0.95 * k, 0.8 * k)
        f.caja(c[2], l * 1.35 * k, 2.4 * k, 0.95 * k, 0.85 * k, 0.9 * k, 1.5 * k)
        f.caja(c[2], l * 0.95 * k, 0.55 * k, 1.2 * k, 1.1 * k, 1.1 * k, 1.7 * k)
def picnic():
    m = Modelo()
    gomita(m, -2.5, 0.8, 0.9, 3.0, 5.0, LIMON, 0.3, raiz=1.6)
    gomita(m, 2.6, 0.8, 1.3, 2.7, 4.4, UVA, -0.35, raiz=1.6)
    gomita(m, 0.3, 0.8, -2.7, 2.9, 4.8, LIMA, 0.1, raiz=1.6)
    gomita(m, 0, 5.2, 0.1, 3.1, 4.4, MENTA, 0.5, 0.06, -0.08)
    osito(m, 0, 9.3, 0.1, 1.16, 0.35, ROSA, -0.06)
    m.caja(None, 0, 1, 0, 5, 2, 5); m.caja(None, 0, 5, 0, 3.5, 8, 3.5)
    return m
def picnic_chico():
    m = Modelo()
    gomita(m, -0.5, -0.1, 0.15, 0.78, 1.5, LIMON, 0.3, solida=False)
    gomita(m, 0.62, -0.1, -0.1, 0.66, 1.25, UVA, -0.4, solida=False)
    gomita(m, 0.02, 1.2, 0.02, 0.74, 1.5, ROSA, 0.2, 0, -0.1, False)
    return m

# --- Río seco: flores de cinco pétalos (Phacelia) que salen de las grietas entre cantos rodados
def silvestre(m, x, y, z, r, ry, rx, c, gira=0):
    f = m.en(x, y, z, ry, rx, 0)
    for i in range(5):
        f.en(0, 0, 0, gira + i * 2 * math.pi / 5).caja(c[i % 2], r * 0.58, 0.04 * r * (i % 3), 0, r * 0.84, r * 0.17, r * 0.62, 0, 0, 0.3)
    f.caja("L", 0, r * 0.16, 0, r * 0.4, r * 0.3, r * 0.4, 0.4)
    return f
LILA = ("8F74C9", "A78DDB")
def canto(m, c, x, y, z, w, h, d, ry, tapa=None):
    m.caja(c, x, y, z, w, h, d, ry, solida=True)
    if tapa: m.caja(tapa, x, y + h * 0.5 + 0.2, z, w * 0.7, 0.9, d * 0.68, ry)
def rioseco():
    m = Modelo()
    canto(m, "8D8375", -3.1, 1.6, 0.9, 5.6, 4.6, 5.0, 0.35, "9C9283")
    canto(m, "A3937A", 2.9, 1.0, 1.9, 4.8, 3.4, 4.2, -0.3, "B2A389")
    canto(m, "776F66", 1.5, 1.3, -3.0, 5.0, 4.0, 3.8, 0.15)
    m.tallo("5F7F55", (0.2, 0.5, 0), (0.9, 7.2, 0.2), 1.2); m.tallo("6F9160", (0.9, 7, 0.2), (0.2, 12.6, 0.4), 1.0)
    m.tallo("5F7F55", (0.2, 2, 0), (4.4, 8.3, -1.2), 0.9)
    m.tallo("5F7F55", (0, 2, 0), (-3.4, 7.3, -1.8), 0.85)
    m.caja("5F7F55", -1.6, 5.3, 1.1, 3.6, 0.6, 1.7, -0.6, 0, -0.5); m.caja("6F9160", 2.1, 6.4, 1.2, 3.2, 0.6, 1.5, -0.7, 0, 0.5)
    f = silvestre(m, 0.2, 13, 0.4, 5.2, 0.4, 0.32, LILA)
    f.caja(None, 0, 0.4, 0, 7.4, 1.3, 7.4)
    silvestre(m, 4.6, 8.7, -1.3, 3.5, 1.9, 0.45, ("A78DDB", "BBA5E6"), 0.5)
    m.caja("8F74C9", -3.6, 7.9, -1.9, 1.7, 1.9, 1.7, 0.5, 0, 0.3); m.caja("L", -3.9, 9, -1.9, 0.8, 0.7, 0.8, 0.5, 0, 0.3)
    base_original(m)
    return m
def rioseco_chico():
    m = Modelo()
    m.caja("8D8375", -0.55, 0.3, 0.25, 1.1, 0.9, 1.0, 0.4); m.caja("A3937A", 0.6, 0.2, -0.2, 0.9, 0.6, 0.9, -0.3)
    m.tallo("5F7F55", (0, 0, 0), (0.05, 2.1, 0), 0.28)
    silvestre(m, 0.05, 2.25, 0, 1.3, 0.4, 0.35, LILA)
    return m

# --- Tocón: repisas (Ganoderma y cola de pavo): media luna pegada a la madera, gruesa atrás; brilla solo la cara de abajo
def repisa(m, y, giro, w, sale, tonos, atras=1.5, hueca=False):
    f = m.en(0, y, 0, giro, -0.07)             # sale hacia +Z; "atras" = dónde está la corteza
    d = sale
    f.caja("L", 0, -0.6, atras + d * 0.27, w - 1.3, 0.6, d * 0.54)     # poros metidos hacia dentro: si asoman parece queso
    f.caja("L", 0, -0.62, atras + d * 0.43, w * 0.62 - 1, 0.6, d * 0.86)
    f.caja(tonos[0], 0, 0.16, atras + d * 0.3, w, 1.1, d * 0.6, solida=True)
    f.caja(tonos[0], 0, -0.02, atras + d * 0.5, w * 0.62, 0.86, d, solida=True)
    if len(tonos) > 1: f.caja(tonos[1], 0, 0.95, atras + d * 0.24, w * 0.64, 0.8, d * 0.52)
def tocon():
    m = Modelo()
    m.caja("5A4030", 0, 6.0, 0, 3.8, 13.0, 3.8, solida=True)
    m.caja("4C3527", 0.4, 0.9, -0.3, 6.0, 2.6, 5.4, 0.35, solida=True)
    m.caja("634735", -0.8, 13.0, -0.8, 1.7, 4.4, 1.7, 0.1, 0, 0.07); m.caja("B98F5E", 0.6, 12.55, 0.5, 2.1, 0.5, 2.4)
    repisa(m, 3.4, 0.35, 9.6, 5.8, ("7C5341", "553A2E"))
    repisa(m, 7.0, -0.9, 7.0, 4.8, ("8F6A4E", "654738"))
    repisa(m, 10.4, 0.7, 5.4, 3.9, ("A78A66",))
    repisa(m, 7.4, 2.9, 6.2, 4.2, ("84604A",))
    return m
def tocon_chico():
    m = Modelo()
    m.caja("5A4030", 0, 1.35, 0, 0.75, 3.1, 0.75, 0, 0, 0.06)
    for y, g, w, d, c in [(0.75, 0.35, 1.8, 1.3, "7C5341"), (1.5, -0.8, 1.4, 1.1, "8F6A4E"), (2.2, 0.7, 1.05, 0.85, "A78A66")]:
        f = m.en(0, y, 0, g, -0.07)
        f.caja("L", 0, -0.15, 0.2 + d / 2, w - 0.3, 0.16, d - 0.2); f.caja(c, 0, 0.04, 0.25 + d / 2, w, 0.27, d)
    return m

# --- Pantano: racimo disparejo de campanas (Mycena chlorophos): brillan el sombrero por abajo y las pecas, el pie no
def campana(m, x, y, z, r, ry, rx, pisos, ancha=False, pecas=0):
    f = m.en(x, y, z, ry, rx, 0)               # cono de pisos con el ruedo encendido
    f.caja("L", 0, 0, 0, r * 2, r * 0.26, r * (1.3 if ancha else 1.8))
    if ancha: f.caja("L", 0, -r * 0.02, 0, r * 1.3, r * 0.26, r * 2)
    f.caja("5B7F74", 0, r * 0.45, 0, r * 1.62, r * 0.7, r * (1.2 if ancha else 1.5))
    if ancha: f.caja("5B7F74", 0, r * 0.42, 0, r * 1.2, r * 0.7, r * 1.62)
    if pisos > 1: f.caja("86A892", 0, r * 0.94, 0, r * 1.05, r * 0.46, r * 1.05)
    for i in range(pecas):
        px, pz, t = ((-0.2, 0.22, 0.26), (0.26, 0.05, 0.19), (-0.05, -0.3, 0.16))[i]
        f.caja("L", px * r, r * 1.18, pz * r, t * r, r * 0.1, t * r)
    return f
def pantano():
    m = Modelo()
    m.caja("3D4A36", 0.4, 0.6, 0, 6.2, 2.2, 4.6, 0.3, solida=True); m.caja("56703F", 1.2, 1.8, -0.4, 3.8, 0.6, 3.2, 0.5)
    m.tallo("A9B8A0", (-0.4, 1, 0), (0.9, 6.4, 0), 1.6, True); m.tallo("BCC9B0", (0.9, 6.1, 0), (0.1, 11.3, 0), 1.35)
    f = campana(m, 0, 11, 0, 4.2, 0.3, 0.12, 2, True, 3)
    f.caja(None, 0, 1.6, 0, 6.7, 3.0, 6.7)
    m.tallo("A9B8A0", (-1.2, 1, 0.6), (-4.7, 6.4, 1.8), 1.0)
    campana(m, -4.9, 6.3, 1.9, 2.8, -0.5, 0.22, 2, True)
    m.tallo("A9B8A0", (1.6, 1, 0.8), (4.3, 4.2, 2.8), 0.85)
    campana(m, 4.4, 4.2, 2.9, 1.9, 1.0, 0.25, 2)
    m.tallo("A9B8A0", (1.6, 1, -1), (3.2, 7.6, -3.2), 0.8); campana(m, 3.3, 7.5, -3.3, 1.7, 0.6, -0.2, 1)
    base_original(m)
    return m
def pantano_chico():
    m = Modelo()
    m.tallo("A9B8A0", (0, 0, 0), (0.12, 1.9, 0), 0.3); campana(m, 0.12, 1.9, 0, 0.82, 0.4, 0.12, 2)
    m.tallo("A9B8A0", (-0.2, 0, 0.1), (-0.95, 1.0, 0.4), 0.22); campana(m, -1.0, 1.0, 0.42, 0.5, 1, 0.22, 1)
    return m

LUZ = dict(Desierto="FFB73D", Sabana="F7DC86", Picnic="FF9CCB", RioSeco="DCC6FF", Tocon="A2D38A", Pantano="9BE3B5")
GRANDES = dict(Desierto=desierto, Sabana=sabana, Picnic=picnic, RioSeco=rioseco, Tocon=tocon, Pantano=pantano)
CHICOS = dict(Desierto=desierto_chico, Sabana=sabana_chico, Picnic=picnic_chico, RioSeco=rioseco_chico, Tocon=tocon_chico, Pantano=pantano_chico)

def fila(c):
    m = c["m"]  # R = Ry * Rx * Rz
    rx = math.asin(max(-1, min(1, -m[1][2]))); ry = math.atan2(m[0][2], m[2][2]); rz = math.atan2(m[1][0], m[1][1])
    n = lambda v: ("%.2f" % v).rstrip("0").rstrip(".").replace("-0", "0" if abs(v) < 0.005 else "-0") or "0"
    col = '"%s"' % c["color"] if c["color"] else "false"
    v = [col] + [n(q) for q in (*c["p"], *c["t"], ry, rx, rz)] + (["true"] if c["solida"] else [])
    while len(v) > 7 and v[-1] == "0": v.pop()
    return "{ " + ", ".join(v) + " }"

def escribir():
    ruta = pathlib.Path(__file__).resolve().parents[2] / "src" / "Hongos.lua"
    s = ruta.read_text("utf8"); ini, fin = "-- <flora>\n", "-- </flora>"
    a, b = s.index(ini) + len(ini), s.index(fin)
    out = []
    for nombre, grupo in (("GRANDES", GRANDES), ("CHICAS", CHICOS)):
        out.append(f"local {nombre} = {{")
        for k, f in grupo.items():
            cajas = f().cajas
            out.append(f"\t{k} = {{ -- {sum(1 for c in cajas if c['color'])} a la vista")
            for i in range(0, len(cajas), 3): out.append("\t\t" + ", ".join(fila(c) for c in cajas[i:i + 3]) + ",")
            out.append("\t},")
        out.append("}")
    ruta.write_text(s[:a] + "\n".join(out) + "\n" + s[b:], "utf8", newline="\n")
    for k in GRANDES: print(k, *[(sum(1 for c in g[k]().cajas if c["color"]), sum(1 for c in g[k]().cajas if not c["color"])) for g in (GRANDES, CHICOS)])

def dibujar(salida, momentos=None, mapas=None):
    import bpy
    from mathutils import Matrix, Vector
    B = Matrix(((1, 0, 0), (0, 0, -1), (0, 1, 0)))
    lin = lambda h: tuple(((int(h[i:i + 2], 16) / 255 + 0.055) / 1.055) ** 2.4 if int(h[i:i + 2], 16) > 10 else int(h[i:i + 2], 16) / 255 / 12.92 for i in (0, 2, 4)) + (1,)
    PISO = dict(Desierto="D9B074", Sabana="C2A25E", Picnic="6E9A45", RioSeco="B39B78", Tocon="6B5A3C", Pantano="4A5236")
    MOMENTOS = dict(dia=((1, 0.96, 0.9), 3.2, (0.55, 0.66, 0.8), 0.9), atardecer=((1, 0.62, 0.4), 2.4, (0.8, 0.5, 0.42), 0.55), noche=((0.55, 0.65, 1), 0.5, (0.1, 0.14, 0.3), 0.5))
    def mat(h, luz, noche):
        m = bpy.data.materials.new(h); m.use_nodes = True; n = m.node_tree.nodes["Principled BSDF"]
        n.inputs["Base Color"].default_value = lin(h); n.inputs["Roughness"].default_value = 0.85
        if luz: n.inputs["Emission Color"].default_value = lin(h); n.inputs["Emission Strength"].default_value = 1.6 if noche else 0.8
        return m
    for mom, (sc, sf, cc, cf) in MOMENTOS.items():
        if momentos and mom not in momentos.split(","): continue
        bpy.ops.wm.read_factory_settings(use_empty=True)
        esc = bpy.context.scene; mats = {}
        def caja(h, p, m, t, luz):
            k = (h, luz)
            if k not in mats: mats[k] = mat(h, luz, mom == "noche")
            me = bpy.data.meshes.new("c"); x, y, z = [q / 2 for q in t]
            me.from_pydata([(a * x, b * y, c * z) for a in (-1, 1) for b in (-1, 1) for c in (-1, 1)], [], [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)])
            me.materials.append(mats[k]); o = bpy.data.objects.new("c", me); esc.collection.objects.link(o)
            o.matrix_world = (B @ Matrix(m)).to_4x4(); o.matrix_world.translation = B @ Vector(p)
        for i, k in enumerate(GRANDES):
            ox, oz = (i % 3) * 30, (i // 3) * 34
            caja(PISO[k], (ox + 4, -1, oz), rot(), (30, 2, 34), False)
            for g, dx, dz, esc2 in ((GRANDES, 0, 0, 1), (CHICOS, 11, 3, 2.2)):
                for c in g[k]().cajas:
                    if c["color"]:
                        caja(LUZ[k] if c["color"] == "L" else c["color"].lstrip("*"), [c["p"][0] * esc2 + ox + dx, c["p"][1] * esc2, c["p"][2] * esc2 + oz + dz], c["m"], [q * esc2 for q in c["t"]], c["color"][0] in "L*")
        sol = bpy.data.lights.new("s", "SUN"); sol.color, sol.energy, sol.angle = sc, sf, 0.1
        so = bpy.data.objects.new("s", sol); esc.collection.objects.link(so); so.rotation_euler = (0.8, 0.25, 0.6)
        w = bpy.data.worlds.new("w"); esc.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (*cc, 1); w.node_tree.nodes["Background"].inputs[1].default_value = cf
        cam = bpy.data.cameras.new("c"); co = bpy.data.objects.new("c", cam); esc.collection.objects.link(co); esc.camera = co
        esc.render.engine = "BLENDER_EEVEE"; esc.eevee.taa_render_samples = 24
        esc.view_settings.view_transform = "Standard"
        esc.render.resolution_x, esc.render.resolution_y = 900, 640
        for i, k in enumerate(GRANDES):
            if mapas and k not in mapas.split(","): continue
            ox, oz = (i % 3) * 30, (i // 3) * 34
            c = B @ Vector((ox + 3, 7, oz)); co.location = B @ Vector((ox + 12, 17, oz + 32)); cam.lens = 40
            co.rotation_euler = (c - co.location).to_track_quat("-Z", "Y").to_euler()
            esc.render.filepath = str(pathlib.Path(salida) / f"{k}_{mom}.png"); bpy.ops.render.render(write_still=True)

if "--" in sys.argv: dibujar(*sys.argv[sys.argv.index("--") + 1:])
elif __name__ == "__main__": escribir()
