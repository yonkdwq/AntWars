"""Bichos del Desierto (Pinacate y Cochinilla), del Picnic (Mosca y LarvaMosca), del Pantano (Zancudo y LarvaZancudo), de la Sabana (Garrapata) , del Río seco (Mayate y GallinaCiega) y del Tocón (GrilloTopo y CriaTopo), hechos con cajas.

  python diseno.py                               escribe modelos/*.rbxmx; luego corre herramientas/GenerarMoldes.ps1
  blender -b -P diseno.py -- <carpeta> [picnic | pantano | sabana | rio | tocon]  dibuja las muestras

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
def otro(g): return g.replace("I", "D") if g[-1] in "I1234" else g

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
    """Trompa al frente, rodillas altas y abdomen de rubí entre las alas."""
    b = Bicho()
    tinta, sepia, hueso = "281D21", "544038", "F2DFB3"
    b.caja("Torax","Torax",(1.85,1.92,2.25),(0,3.48,-1.1),sepia)
    b.caja("Torax","Joroba",(1.32,0.65,1.65),(0,4.375,-1.18),tinta)
    b.par("Adorno","Raya",(0.19,0.09,1.38),(0.37,4.71,-1.18),hueso)
    b.par("Torax","Hombro",(0.96,0.55,0.88),(1.27,3.5,-0.95),sepia)
    b.caja("Cabeza","Cabeza",(1.14,1.16,1.04),(0,3.12,-2.63),tinta)
    b.par("OjoI","Ojo",(0.58,0.89,0.8),(0.56,3.17,-2.88),"100E15")
    b.par("OjoI","Luz",(0.18,0.17,0.11),(0.57,3.39,-3.3),"E0C69E")
    b.linea("AntenaI","Antena",(0.22,3.45,-3.06),(1.25,4.18,-4.25),0.13,sepia)
    b.linea("MandibulaI","Trompa",(0.086,2.99,-3),(0.086,1.45,-6.37),0.17,tinta)
    b.caja("Adorno","BaseTrompa",(0.43,0.39,0.7),(0,2.78,-3.47),"AA7948",(-0.43,0,0))
    f = ((0,2.95,1.45),(0.1,0,0))
    for z,w,h,l,c in [(-0.84,1.04,1,1.12,tinta),(0.06,1.55,1.45,0.91,"9B222C"),(0.87,1.72,1.48,0.78,"CB3F38"),(1.4,1.3,1.12,0.48,"8A1D28"),(1.85,0.83,0.9,0.5,tinta)]:
        b.caja("Gaster","Panza",(w,h,l),(0,0,z),c,marco=f)
    b.caja("Adorno","Aguja",(0.51,0.54,1.15),(0,2.7,4),tinta,(0.1,0,0))
    for k in (-1,1):
        ala=((0.52*k,4.21,-0.66),(0.09,0.38*k,0.14*k))
        b.caja("Adorno","Ala",(1.04,0.13,4.15),(0.46*k,0,2.04),"C9D3BC",marco=ala)
        b.caja("Adorno","Punta",(0.63,0.11,0.85),(0.5*k,0,4.45),"ACC2B2",marco=ala)
        b.caja("Adorno","Nervio",(0.14,0.16,4.04),(0.93*k,0.03,2.02),sepia,marco=ala)
    for i,rodilla,pie in [(1,(2.48,4.47,-3.04),(3.62,0.1,-4.32)),(2,(3.42,4.83,-0.65),(4.95,0.1,-0.16)),(3,(3.03,5.44,2.6),(4.53,0.1,4.75))]:
        tobillo=tuple(a*0.18+d*0.82 for a,d in zip(rodilla,pie))
        g=f"PataI{i}"
        b.linea(g,"Femur",(0.76,3.08,i*0.65-2.42),rodilla,0.235,tinta)
        b.linea(g,"Tibia",rodilla,tobillo,0.19,tinta)
        b.linea(g,"Tarso",tobillo,pie,0.19,hueso)
    return b

def larvazancudo():
    """Maromero: tórax ámbar, cola en curva y sifón oscuro."""
    b = Bicho()
    b.caja("Torax","Torax",(1.7,1.15,0.9),(0,0.76,-0.4),"BF7733")
    b.caja("Cabeza","Cabeza",(1.14,0.86,0.7),(0,0.71,-1.2),"775034")
    b.par("OjoI","Ojo",(0.25,0.26,0.22),(0.42,0.8,-1.49),"1D1516")
    b.par("Adorno","Cepillo",(0.24,0.21,0.47),(0.27,0.49,-1.72),"463028",(0,-0.3,0))
    for i,(z,w,y,x) in enumerate([(0.26,1.12,0.68,0),(0.73,0.91,0.57,0.11),(1.19,0.71,0.59,0.26),(1.65,0.54,0.86,0.35)]):
        b.caja("Gaster","Anillo",(w,0.68,0.5),(x,y,z),("F4CB69","D89A41")[i%2])
    b.caja("Adorno","Sifon",(0.31,0.34,1.48),(0.36,1.51,2.02),"5E3C25",(-1.08,0,0))
    b.caja("Adorno","Cola",(0.48,0.21,0.72),(0.35,0.78,2.1),"EFBA5B")
    for i,x,z in [(1,0.7,-0.53),(2,0.41,0.28),(3,0.25,0.84)]:
        b.linea(f"PataI{i}","Cerda",(x,0.56,z),(x+0.47,0.08,z+0.24),0.13,"8A5026")
    return b

def garrapata():
    """según la foto que mandó yona (garrapata de patas negras): óvalo naranja rojizo con orilla clara y brillo, escudo negro adelante, pico negro,
    ocho patas articuladas de punta clara, con las delanteras largas"""
    b = Bicho()
    # negro tirando a café: en la sombra de la Sabana uno más frío se veía azul de aliada
    ORILLA, LOMO, ALTO, HONDO, LUZ = "E8581A", "C9430E", "DB4F10", "8E2F0C", "FF9C66"
    NEGRO, NEGRO2, GRIS, PATA, NUDO, UNA = "35230F", "3B2812", "7A5C38", "37240F", "4A3218", "C79A62"
    # cada óvalo son cajas cruzadas; las alturas varían un poquito para que las caras no parpadeen
    for w, h, l, z, c in ((1.4, 0.36, 0.5, -0.02, NEGRO), (1.18, 0.4, 0.92, -0.05, NEGRO), (0.8, 0.44, 1.26, -0.06, NEGRO2)):
        b.caja("Torax", "Escudo", (w, h, l), (0, 1.43, z), c)
    b.par("Adorno", "Surco", (0.08, 0.05, 0.66), (0.48, 1.63, -0.06), GRIS, (0, 0.14, 0))
    b.caja("Gaster", "Panza", (1.5, 0.5, 1.7), (0, 0.64, 0.6), HONDO)
    # la orilla clara asoma alrededor del lomo
    for g, w, h, l, z in (("Gaster", 2.1, 0.36, 0.95, 0.8), ("Gaster", 1.9, 0.39, 1.5, 0.7), ("Adorno", 1.55, 0.42, 2.05, 0.6), ("Adorno", 1.0, 0.45, 2.6, 0.5)):
        b.caja(g, "Orilla", (w, h, l), (0, 0.98, z), ORILLA)
    for g, w, h, l, z in (("Gaster", 1.74, 0.36, 0.85, 0.79), ("Gaster", 1.52, 0.39, 1.36, 0.69), ("Adorno", 1.18, 0.42, 1.84, 0.61), ("Adorno", 0.74, 0.45, 2.3, 0.51)):
        b.caja(g, "Lomo", (w, h, l), (0, 1.24, z), LOMO)
    b.caja("Gaster", "Alto", (1.24, 0.22, 0.66), (0, 1.48, 0.78), ALTO)
    b.caja("Gaster", "Alto", (0.92, 0.25, 1.02), (0, 1.48, 0.78), ALTO)
    b.par("Adorno", "Brillo", (0.11, 0.06, 0.46), (0.74, 1.42, 0.74), LUZ)
    b.caja("Adorno", "Surco", (0.09, 0.05, 0.42), (0, 1.61, 0.96), HONDO)
    b.par("Adorno", "Surco", (0.09, 0.05, 0.3), (0.3, 1.61, 0.9), HONDO)
    b.caja("Cabeza", "Cabeza", (0.7, 0.4, 0.475), (0, 1.02, -1.0375), NEGRO2)
    b.par("Adorno", "Palpo", (0.23, 0.28, 0.66), (0.19, 0.98, -1.5), PATA, (-0.12, 0.1, 0))
    b.caja("Adorno", "Pico", (0.15, 0.14, 0.78), (0, 0.86, -1.52), "6B2A1A", (-0.12, 0, 0))
    b.par("OjoI", "Ojo", (0.1, 0.12, 0.12), (0.34, 1.13, -1.14), "F2C67A")
    # cadera, rodilla, tobillo y punta de cada pata; la primera pieza es la que gira
    for i, q in enumerate((((0.45, 0.8, -0.62), (0.95, 1.42, -1.3), (1.3, 0.95, -2.1), (1.45, 0.1, -2.65)),
                           ((0.75, 0.8, -0.25), (1.45, 1.3, -0.7), (2.05, 0.1, -1.1)),
                           ((0.9, 0.8, 0.35), (1.6, 1.25, 0.45), (2.25, 0.1, 0.65)),
                           ((0.8, 0.8, 0.95), (1.4, 1.35, 1.5), (1.85, 0.75, 2.05), (2.1, 0.1, 2.45))), 1):
        for k in range(len(q) - 1):
            b.linea(f"PataI{i}", "Pata", q[k], q[k + 1], (0.25, 0.2, 0.15)[k], NUDO if k == 1 and len(q) == 4 else PATA)
        a, z = q[-2], q[-1]
        b.linea(f"PataI{i}", "Punta", tuple(z[n] + (a[n] - z[n]) * 0.16 for n in range(3)), (z[0], 0.08, z[2]), 0.18 if len(q) == 4 else 0.23, UNA)
    return b

def mayate():
    """el mayate verde, según "Cotinus Texana Mexp1" y "Figeater beetle" (Wikimedia Commons): ancho y plano como escudo, verde metálico con orilla ocre,
    filo claro entre el cuello y las alas, patas verdes y antenas de abanico. El acorazado es este mismo, más grande"""
    b = Bicho()
    VERDE, VERDE2, LUZ, OSC, OCRE, PATA, ABANICO, z = "12674B", "288D57", "87BB58", "133B33", "BA863B", "3E5434", "E2AD52", (0, 0, 0)
    b.caja("Torax", "Torax", (2.8, 1.1, 5.0), (0, 2.05, 0.3), OSC)                        # la panza
    # cuello: angosto adelante, ancho atrás, con la orilla ocre
    b.caja("Torax", "Cuello", (3.3, 1.2, 1.0), (0, 2.95, -1.1), OCRE)
    b.caja("Torax", "Cuello", (2.7, 1.4, 1.2), (0, 3.0, -1.1), VERDE2)
    b.caja("Torax", "Cuello", (2.0, 1.2, 0.8), (0, 2.85, -1.95), VERDE2)
    # alas duras: tres cajas cruzadas hacen el óvalo; la raya de en medio las parte
    b.caja("Gaster", "Orilla", (4.2, 0.62, 2.5), (0, 2.9, 1.1), OCRE)
    b.caja("Gaster", "Orilla", (3.2, 0.57, 3.9), (0, 2.87, 1.45), OCRE)
    b.caja("Gaster", "Ala", (3.6, 1.5, 2.4), (0, 3.25, 1.05), VERDE)
    b.caja("Gaster", "Ala", (2.7, 1.5, 3.6), (0, 3.2, 1.35), VERDE)
    # Dos élitros separados por la sutura oscura.
    b.caja("Gaster","Sutura",(0.26,0.48,3.16),(0,4.16,1.27),OSC)
    b.par("Gaster","Elitro",(1.18,0.52,2.78),(0.69,4.09,1.2),VERDE2,(0,0,-0.08))
    b.par("Adorno","Hombro",(0.36,0.14,1.23),(1,4.32,0.78),LUZ,(0,0,-0.08))
    b.par("Adorno","Borde",(0.28,0.17,2.22),(1.74,3.91,1.17),OCRE)
    b.caja("Adorno","Escudete",(0.59,0.21,0.59),(0,4.27,-0.28),OCRE,(0,0.785,0))
    b.caja("Cabeza", "Cabeza", (1.72, 1.08, 1.0), (0, 2.5, -2.8), VERDE)
    b.caja("Adorno", "Frente", (0.8, 0.2, 0.9), (0, 3.02, -2.85), LUZ)
    b.par("OjoI", "Ojo", (0.36, 0.44, 0.44), (0.84, 2.6, -2.75), "1A0F0A")
    b.par("OjoI", "Brillo", (0.12, 0.14, 0.1), (0.91, 2.72, -2.99), "FFF1DC")
    b.linea("AntenaI", "Antena", (0.5, 2.6, -3.2), (1.1, 2.9, -3.8), 0.17, OSC)
    for x, r in ((0.95, 0.15), (1.2, -0.3), (1.42, -0.75)):                                 # el abanico: tres hojitas
        b.par("AntenaI", "Hoja", (0.16, 0.26, 0.8), (x, 2.95, -4.15 + (x - 0.95) * 0.35), ABANICO, (0, r, 0))
    for i, a, r, q in ((1, (1.2, 2.0, -1.5), (2.4, 2.1, -2.3), (3.0, 0.15, -3.0)), (2, (1.4, 2.0, 0.0), (2.8, 2.1, 0.2), (3.6, 0.15, 0.5)), (3, (1.3, 2.0, 1.4), (2.6, 2.1, 2.4), (3.3, 0.15, 3.5))):
        b.linea(f"PataI{i}", "Femur", a, r, 0.5, PATA)
        b.linea(f"PataI{i}", "Tibia", r, q, 0.32, OSC)
    return b


def gallinaciega():
    'la larva del mayate, según "Engerling (Melolontha melolontha)" (Wikimedia Commons): blanca, gordita y acostada en C, cabeza caramelo, seis patitas adelante y la punta de la cola gris'
    b = Bicho()
    CREMA, CREMA2, GRIS, MIEL, CAFE = "F3EAD2", "E2D5B6", "A8A08E", "AA5623", "7A4520"
    b.caja("Torax", "Torax", (1.7, 0.4, 0.7), (0, 0.4, 1.25), CREMA2)                     # panza: junta la C por abajo
    # Arco alrededor del vientre y punta recogida junto a la cabeza.
    anillos = [(-0.58,-0.47,0.9,0.09),(-0.68,0.11,1,0),(-0.6,0.8,1.08,0.32),
               (-0.11,1.4057,1.16,1.1),(0.6,1.56,1.13,1.72),(1.23,1.19,1.07,2.31),
               (1.46,0.55,0.97,3.02),(1.34,-0.07,0.84,3.53),(0.99,-0.49,0.68,3.93)]
    for k,(x,zz,w,giro) in enumerate(anillos):
        if k == 3:
            a = math.radians(75)
            x, zz, giro = 0.35-0.92*math.cos(a), 0.15+1.45*math.sin(a), math.atan2(0.92*math.sin(a),1.45*math.cos(a))
        b.caja("Gaster" if k==3 else "Adorno","Anillo",(w,w,0.7 if k==3 else 0.81),(x,w/2+0.08,zz),GRIS if k>=7 else (CREMA,CREMA2)[k%2],(0,giro,0))
    b.caja("Cabeza","Cabeza",(0.9,0.97,0.76),(-0.42,0.63,-0.87),MIEL)
    b.caja("Adorno","Nuca",(0.67,0.2,0.48),(-0.43,1.11,-0.92),"D58A38")
    b.par("OjoI", "Ojo", (0.17, 0.2, 0.1), (0.22, 0.74, -1.26), "0E0B0A", marco=((-0.42, 0, 0), (0, 0, 0)))
    b.caja("Adorno", "Boca", (0.54, 0.29, 0.36), (-0.42, 0.3, -1.25), CAFE)
    for i, zz, d in ((1, -0.62, -0.25), (2, -0.3, 0.0), (3, 0.05, 0.25)):
        for lado, g in ((-1, f"PataI{i}"), (1, f"PataD{i}")):
            b.caja(g, "Pata", (0.7, 0.17, 0.17), (-0.5 + 0.62 * lado, 0.3, zz + d * 0.5), MIEL, (0, -d * lado, -0.6 * lado))
    return b


def grillotopo():
    """según "Scapteriscus vicinus" y "Neoscapteriscus borellii" (Wikimedia Commons): cuello enorme y aterciopelado, manos de pala con dientes, alas pálidas
    con venas que no tapan la cola, anillos, muslos traseros gordos y dos colitas. El acorazado es este mismo, más grande"""
    b = Bicho()
    CAFE, CAFE2, OSC, MIEL, MIEL2, ALA, VENA, UNA, z = "593427", "865431", "39251B", "CC9349", "9D5929", "BC955C", "8C6A44", "2A1A12", (0, 0, 0)
    # cuello: tres cajas cruzadas, el barril que lo distingue
    b.caja("Torax", "Cuello", (3.6, 1.8, 1.9), (0, 2.3, -1.35), CAFE)
    b.caja("Torax", "Cuello", (2.7, 1.8, 2.7), (0, 2.35, -1.35), CAFE)
    b.caja("Torax", "Lomo", (2.2, 0.5, 1.9), (0, 3.3, -1.35), CAFE2)
    b.par("Adorno", "Mancha", (0.4, 0.1, 1.0), (0.5, 3.56, -1.35), OSC)
    b.caja("Cabeza", "Cabeza", (1.7, 1.3, 0.9), (0, 2.1, -2.95), MIEL2)
    b.caja("Adorno", "Cara", (0.9, 0.6, 0.3), (0, 1.75, -3.45), MIEL)
    b.par("OjoI", "Ojo", (0.36, 0.4, 0.4), (0.72, 2.45, -3.25), "0E0B0A")
    b.par("OjoI", "Brillo", (0.13, 0.14, 0.1), (0.8, 2.55, -3.48), "FFF1DC")
    b.linea("AntenaI", "Antena", (0.35, 2.5, -3.4), (1.33, 3.22, -5.29), 0.14, MIEL)
    # cola de anillos, más ancha en medio
    b.caja("Gaster", "Cola", (2.5, 1.4, 1.5), (0, 2.05, 0.6), MIEL2)
    for zz, w, h, c in ((1.55, 2.4, 1.35, CAFE2), (2.1, 2.2, 1.25, MIEL2), (2.65, 1.95, 1.1, CAFE2), (3.2, 1.5, 0.9, MIEL2)):
        b.caja("Gaster", "Anillo", (w, h, 0.6), (0, 2.0, zz), c)
    b.linea("Adorno", "Colita", (0.45, 2.1, 3.4), (1.0, 2.3, 4.9), 0.17, MIEL)
    for k in (-1, 1):                                                                    # alas dobladas, se juntan en medio
        a = ((0.6 * k, 2.98, 0.0), (0.09, -0.07 * k, -0.16 * k))
        b.caja("Adorno", "Ala", (1.3, 0.16, 2.6), (0, 0, 1.2), ALA, z, a)
        b.caja("Adorno", "Vena", (0.12, 0.1, 2.5), (0.3 * k, 0.11, 1.2), VENA, z, a)
    # manos de topo: brazo gordo, pala y tres dientes
    b.linea("PataI1", "Brazo", (1.2, 1.6, -1.9), (2.13, 1.31, -2.78), 0.92, MIEL)
    b.par("PataI1", "Pala", (1.58, 1.24, 1.1), (2.26, 0.98, -3.16), MIEL2, (0, -0.18, 0.26))
    for x,y in ((1.75,0.42),(2.24,0.54),(2.73,0.66)):
        b.par("PataI1","Diente",(0.35,0.38,1.08),(x,y,-3.95+(2.24-x)*0.18),UNA,(-0.32,-0.18,0))
    b.par("PataI1","Canto",(1.35,0.28,0.65),(2.28,1.54,-3.25),MIEL,(0,-0.18,0.26))
    b.linea("PataI2", "Femur", (1.1, 1.6, -0.4), (2.3, 1.7, -0.2), 0.45, MIEL)
    b.linea("PataI2", "Tibia", (2.3, 1.7, -0.2), (2.9, 0.15, 0.2), 0.32, MIEL2)
    b.linea("PataI3", "Femur", (1.1, 1.7, 0.4), (2.52, 2.74, 1.9), 0.88, CAFE2)
    b.linea("PataI3", "Tibia", (2.3, 2.3, 1.9), (2.8, 0.15, 3.0), 0.34, MIEL)
    return b


def criatopo():
    "la cría (el grillo topo no tiene larva): igual al adulto pero sin alas, clarita, cabezona y con la cola de anillos a la vista"
    b = Bicho()
    ARENA, ARENA2, CANELA, MIEL, UNA = "D3934B", "F0C881", "8B512B", "D69C58", "5A3A24"
    b.caja("Torax", "Cuello", (1.55, 1.15, 1.0), (0, 1.0, -0.35), CANELA)
    b.caja("Cabeza", "Cabeza", (1.35, 1.1, 0.75), (0, 1.0, -1.15), ARENA2)
    b.par("OjoI", "Ojo", (0.22, 0.26, 0.1), (0.47, 1.12, -1.55), "0E0B0A")
    b.linea("AntenaI", "Antena", (0.3, 1.45, -1.4), (0.88, 1.98, -2.24), 0.11, CANELA)
    for zz, w, h, c in ((0.38, 1.4, 0.95, ARENA), (0.83, 1.35, 0.9, ARENA2), (1.28, 1.15, 0.78, ARENA), (1.68, 0.85, 0.6, ARENA2)):
        b.caja("Gaster", "Anillo", (w, h, 0.5), (0, 0.85, zz), c)
    b.linea("Adorno", "Colita", (0.25, 0.9, 1.8), (0.55, 1.05, 2.5), 0.12, CANELA)
    b.caja("Torax","Nuca",(1.22,0.28,0.86),(0,1.6,-0.38),"AD6931")
    b.linea("PataI1","Brazo",(0.52,0.92,-0.58),(1.01,0.57,-1.12),0.4,CANELA)
    b.par("PataI1","Pala",(0.74,0.58,0.58),(1.04,0.45,-1.32),MIEL,(0,-0.12,0.21))
    for x in (0.88,1.2):
        b.par("PataI1","Diente",(0.21,0.21,0.48),(x,0.2,-1.72),UNA,(-0.26,-0.12,0))
    b.linea("PataI2", "Pata", (0.6, 0.7, 0.05), (1.3, 0.08, 0.1), 0.2, MIEL)
    b.linea("PataI3", "Pata", (0.55, 0.8, 0.5), (1.12, 1.1, 1.04), 0.31, CANELA)
    b.linea("PataI3","Tibia",(1.12,1.1,1.04),(1.52,0.09,1.68),0.2,MIEL)
    return b

BICHOS = {"Pinacate": pinacate(), "Cochinilla": cochinilla(), "Mosca": mosca(), "LarvaMosca": larva(), "Zancudo": zancudo(), "LarvaZancudo": larvazancudo(), "Garrapata": garrapata(), "Mayate": mayate(), "GallinaCiega": gallinaciega(), "GrilloTopo": grillotopo(), "CriaTopo": criatopo()}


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
    n, c = ("Mosca", "LarvaMosca") if "picnic" in sys.argv else ("Zancudo", "LarvaZancudo") if "pantano" in sys.argv else ("Mayate", "GallinaCiega") if "rio" in sys.argv else ("GrilloTopo", "CriaTopo") if "tocon" in sys.argv else ("Pinacate", "Cochinilla")
    muestra = ((BICHOS[n], 0, 1), (BICHOS[c], -7, 1), (BICHOS[n], 11, 2.1 / 1.7))
    if "sabana" in sys.argv: muestra = ((BICHOS["Garrapata"], 2, 3),)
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
