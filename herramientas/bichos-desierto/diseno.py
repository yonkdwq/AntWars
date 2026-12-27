"""Bichos del Desierto (Pinacate y Cochinilla), del Picnic (Mosca y LarvaMosca), del Pantano (Zancudo y LarvaZancudo) y de la Sabana (Termita, TermitaSoldado y Garrapata), hechos con cajas.

  python diseno.py                               escribe modelos/*.rbxmx; luego corre herramientas/GenerarMoldes.ps1
  blender -b -P diseno.py -- <carpeta> [picnic | pantano | sabana]  dibuja las muestras

Y hacia arriba, el frente es -Z y el piso está en y = 0. La primera pieza de cada grupo es su base.
Choca la caja que encierra a los grupos Torax, Gaster y Cabeza: debe quedar como la del Escarabajo (o la del Pulgon; a la Cochinilla y a las larvas, que son bajitas, Cuerpos.lua les sube la caja). Lo que va en "Adorno" no cuenta.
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
    """la doméstica, según la foto de yona y el modelo del museo de Berlín (Wikimedia Commons, "2013 Naturkundemuseum Berlin musca domestica"):
    ojos ovalados e inclinados con filo dorado, lomo abombado de cuatro rayas, cola ámbar con franja oscura, alas largas con su vena y trompa de esponja. El acorazado es esta misma, más grande"""
    b = Bicho()
    OSC, GRIS, CLARO, AMBAR, AMBAR2, PATA = "3D2B1C", "5E4F3F", "A89C8C", "B98A48", "94692F", "402E1F"
    ROJO, ROJO2, LUZ, ORO, ALA, VENA = "8E2A20", "B23A2A", "DB7A64", "D9BC82", "E6E6E0", "A98C5C"
    z = (0, 0, 0)
    b.caja("Torax", "Torax", (2.7, 1.8, 2.5), (0, 2.9, -0.6), GRIS)
    b.caja("Torax", "Torax", (3.3, 1.2, 1.7), (0, 2.9, -0.6), GRIS)
    # lomo abombado: una placa plana en medio y otra que baja al frente y atrás. Oscuro con tres claras: quedan cuatro rayas
    b.caja("Torax", "Lomo", (2.2, 0.6, 1.3), (0, 4.0, -0.5), OSC)
    b.caja("Torax", "Lomo", (2.0, 0.6, 0.9), (0, 3.82, -1.45), OSC, (-0.42, 0, 0))
    b.caja("Torax", "Escudo", (1.5, 0.55, 0.9), (0, 3.8, 0.4), GRIS, (0.4, 0, 0))
    for x in (-0.6, 0, 0.6):
        b.caja("Adorno", "Raya", (0.26, 0.1, 1.3), (x, 4.32, -0.5), CLARO)
        b.caja("Adorno", "Raya", (0.26, 0.1, 0.9), (x, 4.11, -1.58), CLARO, (-0.42, 0, 0))
    f = ((0, 2.75, 1.75), (0.16, 0, 0))
    for w, h, l, zz, c in ((3.0, 1.7, 0.9, -0.75, AMBAR2), (3.8, 1.8, 1.1, 0.2, AMBAR), (3.0, 1.5, 0.8, 1.1, AMBAR2)):
        b.caja("Gaster", "Cola", (w, h, l), (0, 0, zz), c, z, f)
    b.caja("Gaster", "Punta", (1.8, 1.0, 0.5), (0, -0.05, 1.7), OSC, z, f)
    b.caja("Adorno", "Franja", (1.0, 0.3, 2.3), (0, 0.84, 0.25), OSC, z, f)
    b.caja("Adorno", "Anillo", (3.2, 1.74, 0.2), (0, 0, 0.78), OSC, z, f)
    b.caja("Adorno", "Anillo", (3.2, 1.76, 0.2), (0, 0, -0.4), OSC, z, f)
    b.caja("Cabeza", "Cabeza", (1.6, 1.6, 0.9), (0, 3.0, -2.35), OSC)
    b.caja("Cabeza", "Frente", (0.5, 1.0, 0.6), (0, 3.4, -2.85), OSC)
    b.caja("Cabeza", "Cara", (0.8, 0.75, 0.5), (0, 2.5, -2.9), ORO)
    # cada ojo: el filo y tres cajas cruzadas, para que se vea ovalado; mira hacia afuera y se recarga en la frente
    for k, g in ((-1, "OjoI"), (1, "OjoD")):
        m = ((0.9 * k, 3.12, -2.7), (0, -0.5 * k, 0.22 * k))
        b.caja(g, "Filo", (1.3, 1.65, 0.3), (0, 0, 0.2), ORO, z, m)
        b.caja(g, "Ojo", (1.32, 1.1, 1.0), (0, 0, -0.05), ROJO, z, m)
        b.caja(g, "Ojo", (0.92, 1.68, 1.0), (0, 0, -0.05), ROJO, z, m)
        b.caja(g, "Ojo", (0.9, 1.08, 1.26), (0, 0, -0.05), ROJO2, z, m)
        b.caja(g, "Luz", (0.26, 0.26, 0.1), (0.14 * k, 0.28, -0.69), LUZ, z, m)
    b.linea("AntenaI", "Antena", (0.13, 3.1, -3.2), (0.2, 2.65, -3.35), 0.17, OSC)
    b.par("MandibulaI", "Trompa", (0.2, 0.8, 0.36), (0.1, 1.95, -2.95), AMBAR)
    b.par("MandibulaI", "Esponja", (0.42, 0.24, 0.62), (0.21, 1.5, -3.0), ORO)
    # alas largas y macizas (sin transparencia, por los celulares): bajan tantito hacia afuera y hacia atrás
    for k in (-1, 1):
        a = ((0.75 * k, 4.12, -0.1), (0.05, 0.4 * k, -0.14 * k))
        b.caja("Adorno", "Ala", (0.8, 0.1, 0.8), (0.4 * k, 0, 0.4), VENA, z, a)
        b.caja("Adorno", "Ala", (1.6, 0.1, 3.1), (0.5 * k, 0, 2.3), ALA, z, a)
        b.caja("Adorno", "Ala", (1.05, 0.1, 0.8), (0.66 * k, 0, 4.25), ALA, z, a)
        b.caja("Adorno", "Vena", (0.16, 0.16, 3.9), (1.25 * k, 0, 2.15), VENA, z, a)
        b.caja("Adorno", "Vena", (0.1, 0.15, 3.4), (0.5 * k, 0, 2.5), VENA, z, a)
    b.par("Adorno", "Escama", (0.7, 0.16, 0.7), (1.35, 3.55, 0.6), ALA, (0.2, 0, -0.35))
    # patas de tres tramos: muslo hacia arriba, canilla hacia abajo y pie largo
    for i, q in ((1, ((0.9, 2.3, -1.4), (2.0, 2.75, -2.3), (2.6, 0.9, -3.0), (3.0, 0.12, -3.7))), (2, ((1.1, 2.2, -0.6), (2.6, 2.75, -0.5), (3.3, 0.9, -0.3), (4.0, 0.12, -0.1))), (3, ((0.9, 2.2, 0.2), (2.5, 2.7, 1.4), (3.1, 0.9, 2.5), (3.6, 0.12, 3.4)))):
        for n, x, y, w, c in (("Femur", 0, 1, 0.42, PATA), ("Tibia", 1, 2, 0.3, OSC), ("Tarso", 2, 3, 0.22, PATA)): b.linea(f"PataI{i}", n, q[x], q[y], w, c)
    return b

def larva():
    "la de mosca doméstica de la foto, regordeta y tierna: amarilla como miel clara y carita caramelo claro: de café oscuro no se le veían los ojos"
    b = Bicho()
    MIEL, MIEL2, PLIEGUE, CAFE, PANZA = "F0CB72", "F7DA90", "D9A94E", "E0A867", "E6BC62"
    b.caja("Torax", "Torax", (1.4, 1.1, 2.7), (0, 0.78, 0.2), PLIEGUE)
    # anillos gorditos, más altos en medio; angosta hacia la cabeza y redonda atrás
    for g, zz, w, h, y, c in (("Gaster", -1.05, 1.15, 1.0, 0.72, MIEL2), ("Gaster", -0.5, 1.5, 1.35, 0.86, MIEL), ("Gaster", 0.06, 1.74, 1.6, 0.96, MIEL2),
                              ("Gaster", 0.62, 1.76, 1.62, 0.96, MIEL), ("Gaster", 1.18, 1.6, 1.4, 0.86, MIEL2), ("Gaster", 1.68, 1.15, 0.95, 0.7, MIEL)):
        b.caja(g, "Anillo", (w, h, 0.46), (0, y, zz), c)
    b.caja("Cabeza", "Cabeza", (0.8, 0.72, 0.5), (0, 0.66, -1.5), CAFE)
    b.par("OjoI", "Ojo", (0.2, 0.2, 0.1), (0.22, 0.76, -1.76), "0E0B0A")   # un punto negro y ya: así lo pidió yona
    for i, zz in ((1, -0.5), (2, 0.34), (3, 1.18)):                 # bolitas de la panza, con las que se arrastra
        b.par(f"PataI{i}", "Pata", (0.42, 0.28, 0.4), (0.6, 0.14, zz), PANZA)
    return b

def zancudo():
    """según fotos de Wikimedia Commons ("Mosquito Tasmania crop" y "Aedes aegypti CDC-Gathany"): jorobado, cabeza chica y baja, trompa larga, panza roja,
    rodillas más altas que el cuerpo y puntas de las patas claras. Gordito y de alas grandes para que se vea en el lodo. El acorazado es este mismo, más grande"""
    b = Bicho()
    OSC, PARDO, CLARO, ROJO, ROJO2, ALA, z = "3D2B1C", "6B4E36", "D8C49A", "B8322A", "8E2A20", "DADCCB", (0, 0, 0)
    b.caja("Torax", "Torax", (2.3, 2.2, 2.2), (0, 3.3, -1.1), PARDO)
    b.caja("Torax", "Torax", (2.9, 1.5, 1.5), (0, 3.3, -1.1), PARDO)
    b.caja("Torax", "Joroba", (1.6, 0.4, 1.5), (0, 4.5, -1.1), OSC)
    b.par("Adorno", "Raya", (0.22, 0.1, 1.5), (0.4, 4.73, -1.1), CLARO)
    f = ((0, 2.95, 1.45), (0.1, 0, 0))
    for w, h, l, zz, c in ((2.6, 1.7, 1.0, -0.8, ROJO2), (3.5, 2.0, 1.4, 0.3, ROJO), (2.5, 1.5, 0.8, 1.3, ROJO2)):
        b.caja("Gaster", "Panza", (w, h, l), (0, 0, zz), c, z, f)
    b.caja("Gaster", "Punta", (1.3, 0.9, 0.5), (0, 0, 1.85), OSC, z, f)
    b.caja("Cabeza", "Cabeza", (1.3, 1.2, 1.0), (0, 2.55, -2.65), PARDO)
    b.par("OjoI", "Ojo", (0.5, 0.85, 0.75), (0.62, 2.7, -2.85), "1C120D")
    b.par("OjoI", "Brillo", (0.2, 0.2, 0.1), (0.68, 2.92, -3.24), "FFF1DC")
    b.linea("AntenaI", "Antena", (0.25, 3.05, -3.0), (1.0, 3.5, -4.2), 0.15, OSC)
    b.linea("MandibulaI", "Trompa", (0.08, 2.3, -3.0), (0.08, 0.9, -4.7), 0.17, OSC)
    for k in (-1, 1):
        a = ((0.5 * k, 4.4, -0.5), (0.03, 0.48 * k, -0.1 * k))
        b.caja("Adorno", "Ala", (1.35, 0.1, 3.5), (0.45 * k, 0, 1.9), ALA, z, a)
        b.caja("Adorno", "Ala", (0.9, 0.1, 0.8), (0.55 * k, 0, 4.0), ALA, z, a)
        b.caja("Adorno", "Vena", (0.16, 0.16, 3.7), (1.1 * k, 0, 2.4), OSC, z, a)
    for i, q in ((1, ((0.9, 2.7, -1.6), (2.5, 4.3, -2.7), (3.3, 1.5, -3.6), (3.9, 0.12, -4.2))), (2, ((1.1, 2.7, -1.0), (2.9, 4.5, -0.9), (3.8, 1.5, -0.7), (4.5, 0.12, -0.5))), (3, ((0.9, 2.7, -0.4), (3.3, 4.7, 0.9), (4.0, 1.5, 2.6), (4.5, 0.12, 3.8)))):
        for n, x, y, w, c in (("Femur", 0, 1, 0.3, OSC), ("Tibia", 1, 2, 0.26, OSC), ("Tarso", 2, 3, 0.24, CLARO)): b.linea(f"PataI{i}", n, q[x], q[y], w, c)
    return b

def larvazancudo():
    'el maromero, según "Culex sp larvae" y el esquema de "Culex restuans" (Wikimedia Commons): dorado, cabeza y pecho anchos, cola delgada de anillos y el sifón parado'
    b = Bicho()
    ORO, ORO2, MIEL, CAFE = "E2B04A", "F0C96C", "C98F38", "8A5A2A"
    b.caja("Torax", "Torax", (1.7, 1.15, 0.9), (0, 0.76, -0.4), ORO)
    b.caja("Cabeza", "Cabeza", (1.2, 0.9, 0.7), (0, 0.72, -1.2), ORO2)
    b.par("OjoI", "Ojo", (0.2, 0.24, 0.1), (0.34, 0.82, -1.58), "0E0B0A")
    b.caja("Adorno", "Bigote", (0.7, 0.2, 0.25), (0, 0.42, -1.62), CAFE)
    for zz, w, h, y, c in ((0.28, 1.2, 0.85, 0.68, ORO2), (0.76, 1.05, 0.76, 0.7, ORO), (1.22, 0.9, 0.68, 0.76, ORO2), (1.65, 0.75, 0.6, 0.86, ORO)):
        b.caja("Gaster", "Anillo", (w, h, 0.5), (0, y, zz), c)
    b.caja("Adorno", "Sifon", (0.36, 0.36, 1.5), (0, 1.5, 2.1), CAFE, (-0.95, 0, 0))
    for i, x, zz, d in ((1, 0.8, -0.5, -0.25), (2, 0.55, 0.4, 0.1), (3, 0.42, 1.2, 0.3)):   # pelitos de los lados
        b.linea(f"PataI{i}", "Pelo", (x, 0.62, zz), (x + 0.6, 0.1, zz + d), 0.13, MIEL)
    return b

def patas(b, femur, tibia, *q):
    for i, (x, y, w, w2) in enumerate(q, 1):
        b.linea(f"PataI{i}", "Femur", x, y[0], w, femur); b.linea(f"PataI{i}", "Tibia", y[0], y[1], w2, tibia)

def termita():
    """obrera de Macrotermes, según "TermiteAnatomy" y "Megaponera analis major killing macrotermes soldier" (Wikimedia Commons): cabezota redonda color miel, cuerpo pálido,
    panza hinchada de anillos y patas cortas. Las de verdad son ciegas: los ojos son para que se entienda dónde está la cara"""
    b = Bicho()
    MIEL, MIEL2, CREMA, CREMA2, PIEL, PATA, OSC, z = "D08A3E", "E09F50", "F6E3B4", "E2C68C", "D5B47B", "BA8A52", "4A2A18", (0, 0, 0)
    b.caja("Torax", "Torax", (1.9, 1.4, 2.4), (0, 2.25, 0), PIEL)
    b.caja("Torax", "Pronoto", (2.5, 1.0, 0.9), (0, 2.8, -0.85), CREMA2)
    b.caja("Torax", "Placa", (2.2, 0.9, 1.0), (0, 2.85, 0.35), CREMA)
    for w, h, l, y, zz, c in ((3.1, 2.3, 1.1, 2.15, 1.5, CREMA2), (4.0, 3.0, 1.4, 2.4, 2.7, CREMA), (3.7, 2.7, 1.2, 2.35, 3.95, CREMA2), (2.6, 1.9, 1.1, 2.1, 5.05, CREMA)):
        b.caja("Gaster", "Anillo", (w, h, l), (0, y, zz), c)
    b.caja("Cabeza", "Cabeza", (3.5, 2.2, 1.9), (0, 2.85, -2.6), MIEL)
    b.caja("Cabeza", "Frente", (2.7, 2.8, 1.7), (0, 2.85, -2.6), MIEL2)
    b.caja("Cabeza", "Cara", (2.7, 2.0, 2.6), (0, 2.8, -2.65), MIEL2)
    b.caja("Cabeza", "Clipeo", (1.5, 0.6, 0.4), (0, 2.05, -4.0), CREMA2)
    b.par("OjoI", "Ojo", (0.5, 0.6, 0.12), (0.95, 3.05, -3.98), "1C120D")
    b.par("OjoI", "Brillo", (0.18, 0.18, 0.08), (0.88, 3.18, -4.05), "FFF1DC")
    b.linea("MandibulaI", "Mandibula", (0.75, 1.75, -3.8), (0.3, 1.65, -4.6), 0.4, OSC)
    b.linea("AntenaI", "Antena", (0.8, 3.7, -3.5), (1.5, 4.3, -4.5), 0.26, PATA); b.linea("AntenaI", "Antena", (1.5, 4.3, -4.5), (2.1, 4.1, -5.6), 0.22, MIEL)
    patas(b, PATA, PIEL, ((0.9, 2.1, -0.8), ((2.3, 2.7, -1.7), (3.2, 0.12, -2.7)), 0.44, 0.36), ((0.95, 2.1, 0), ((2.5, 2.7, 0), (3.5, 0.12, 0.1)), 0.44, 0.36), ((0.9, 2.1, 0.8), ((2.4, 2.7, 1.6), (3.3, 0.12, 2.8)), 0.44, 0.36))
    return b

def termitasoldado():
    'soldado de Macrotermes, mismas fotos: la cabeza ocupa casi la mitad del cuerpo, larga, lisa y anaranjada; las pinzas son sables que se cruzan. En la foto son oscuras; aquí claras para que se vean'
    b = Bicho()
    ROJO, ROJO2, NUCA, AMBAR, AMBAR2, PATA, HUESO, OSC = "B4501F", "CB6529", "8A3A1A", "E0A455", "C68640", "A8662F", "F3E0B5", "4A2115"
    b.caja("Torax", "Torax", (2.1, 1.6, 2.8), (0, 2.5, 0.1), AMBAR2)
    b.caja("Torax", "Pronoto", (3.0, 1.2, 1.0), (0, 3.1, -0.85), NUCA)
    b.caja("Torax", "Placa", (2.5, 1.0, 1.2), (0, 3.2, 0.5), AMBAR)
    for w, h, l, y, zz, c in ((2.8, 2.1, 1.2, 2.3, 1.9, AMBAR2), (3.2, 2.4, 1.5, 2.5, 3.2, AMBAR), (3.0, 2.2, 1.4, 2.45, 4.55, AMBAR2), (2.1, 1.5, 1.2, 2.2, 5.75, AMBAR)):
        b.caja("Gaster", "Anillo", (w, h, l), (0, y, zz), c)
    b.caja("Cabeza", "Cabeza", (4.5, 2.7, 3.2), (0, 3.1, -3.4), ROJO)
    b.caja("Cabeza", "Frente", (3.7, 3.4, 3.0), (0, 3.15, -3.4), ROJO2)
    b.caja("Cabeza", "Cara", (3.7, 2.5, 4.3), (0, 3.05, -3.4), ROJO2)
    b.caja("Cabeza", "Boca", (2.2, 0.8, 0.4), (0, 2.2, -5.6), OSC)
    b.par("OjoI", "Ojo", (0.55, 0.65, 0.12), (1.35, 3.6, -5.58), "1C120D")
    b.par("OjoI", "Brillo", (0.2, 0.2, 0.08), (1.27, 3.75, -5.65), "FFF1DC")
    b.linea("MandibulaI", "Raiz", (1.35, 2.45, -5.4), (1.95, 2.4, -6.8), 0.8, OSC)
    b.linea("MandibulaI", "Sable", (1.95, 2.4, -6.8), (1.55, 2.4, -8.2), 0.62, HUESO)
    b.linea("MandibulaI", "Punta", (1.55, 2.4, -8.2), (0.5, 2.4, -9.0), 0.42, HUESO)
    b.linea("AntenaI", "Antena", (1.5, 4.4, -4.7), (2.3, 5.1, -5.7), 0.28, PATA); b.linea("AntenaI", "Antena", (2.3, 5.1, -5.7), (3.0, 4.9, -6.9), 0.24, AMBAR)
    patas(b, PATA, AMBAR2, ((1.0, 2.4, -0.7), ((2.7, 3.1, -1.6), (3.7, 0.12, -2.9)), 0.5, 0.4), ((1.0, 2.4, 0.1), ((2.9, 3.1, 0.2), (4.0, 0.12, 0.3)), 0.5, 0.4), ((1.0, 2.4, 0.9), ((2.8, 3.1, 1.9), (3.8, 0.12, 3.3)), 0.5, 0.4))
    return b

def garrapata():
    'según "Amblyomma americanum tick" y "Klopa med parjenjem" (Wikimedia Commons): redonda, rojo oscuro, cabecita hundida, mancha clara en el lomo y ocho patas'
    b = Bicho()
    GRANA, GRANA2, CAFE, PATA = "7E1D1A", "A02C22", "9A5A34", "6B3420"
    b.caja("Torax", "Escudo", (1.2, 0.5, 0.8), (0, 1.25, -0.55), CAFE)
    b.caja("Gaster", "Panza", (2.1, 0.9, 1.5), (0, 0.95, 0.35), GRANA)
    b.caja("Gaster", "Panza", (1.5, 0.9, 2.2), (0, 0.95, 0.35), GRANA)
    b.caja("Gaster", "Lomo", (1.5, 0.45, 1.4), (0, 1.5, 0.4), GRANA2)
    b.caja("Adorno", "Mancha", (0.45, 0.1, 0.45), (0, 1.74, 0.45), "F3E3B0")
    b.caja("Cabeza", "Cabeza", (0.8, 0.55, 0.55), (0, 0.9, -1.0), "C27E4C")
    b.par("OjoI", "Ojo", (0.16, 0.18, 0.08), (0.22, 1.0, -1.29), "0E0B0A")
    b.caja("Adorno", "Pico", (0.2, 0.18, 0.35), (0, 0.72, -1.4), PATA)
    for g, x, zz, d in (("PataI1", 0.6, -0.5, -0.75), ("PataI2", 0.85, -0.05, -0.25), ("PataI3", 0.9, 0.5, 0.25), ("PataI3", 0.75, 1.0, 0.65)):   # la cuarta se mueve con la tercera: con 8 sueltas el cliente la trata como araña
        b.linea(g, "Pata", (x, 0.8, zz), (x + 0.8, 0.08, zz + d), 0.2, PATA)
    return b

BICHOS = {"Pinacate": pinacate(), "Cochinilla": cochinilla(), "Mosca": mosca(), "LarvaMosca": larva(), "Zancudo": zancudo(), "LarvaZancudo": larvazancudo(), "Termita": termita(), "TermitaSoldado": termitasoldado(), "Garrapata": garrapata()}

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
    n, c = ("Mosca", "LarvaMosca") if "picnic" in sys.argv else ("Zancudo", "LarvaZancudo") if "pantano" in sys.argv else ("Pinacate", "Cochinilla")
    muestra = ((BICHOS[n], 0, 1), (BICHOS[c], -7, 1), (BICHOS[n], 11, 2.1 / 1.7))
    if "sabana" in sys.argv: muestra = ((BICHOS["Termita"], 0, 1), (BICHOS["Garrapata"], -7, 1), (BICHOS["TermitaSoldado"], 11, 1))
    for b, dx, k in muestra:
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
