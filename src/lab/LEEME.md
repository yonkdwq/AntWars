# Laboratorio: la zona de pruebas de especies

Todo lo de aquí vive en `src/lab` y solo existe en la zona de pruebas. Para borrarlo: quita la carpeta
`src/lab` y las líneas que dicen `LAB` en `Servidor.lua`, `Cliente.lua`, `Cuerpos.lua` y `Config.lua`.

| Archivo | Qué hace |
|---|---|
| `Laboratorio.lua` | Servidor: arena, muñecos, estados, daño, saltos, tiros, charcos, crías y cerebro de las rivales |
| `Vestidor.lua` | Servidor: arma el cuerpo con la lista de piezas de la especie |
| `LabCliente.lua` | Menú, botones, poses y efectos |
| `especies/<Id>.lua` | Una especie: modelo, números y habilidad. `Polyrhachis.lua` es un buen ejemplo del formato de una sola habilidad |

## Reglas acordadas (23 dic 2026)

- Una habilidad por especie, con un solo botón. La obrera no tiene. Cada casta cambia la misma habilidad.
- Nada automático y nada que invoque hormigas. Los aventones son moderados.
- Ya siguen esto 13: Solenopsis, Colobopsis, Polyrhachis, Pheidole, Odontomachus, Formica, Paraponera, Cephalotes, Camponotus, Oecophylla, Eciton, Lasius y Myrmecocystus. Sus números están en las tablas de arriba de cada archivo. Las otras 19 siguen con el formato viejo de dos habilidades hasta que se discutan.
- Lo compartido está en `AJUSTES`, arriba de `Laboratorio.lua`: inmunidad después de un control, daño de habilidades a la reina, zona de la reina y clics para zafarse.

## Orden del menú y del museo

`Config.PRUEBAS.enJuego` dice cuáles ya están en el juego: salen primero, y las demás van aparte, hasta atrás. Una especie nueva cae sola en las de atrás; cuando se apruebe, agrega su Id a esa lista.

## Archivo de una especie

Es un ModuleScript que corre en servidor y cliente: arriba del `return` solo constantes y funciones
locales, **sin** `require`, servicios ni `script`. Regresa una tabla:

- `nombre`, `cientifico`, `rol` (Tanque, Cazadora, Asesina, Apoyo, Tiradora, Invocadora, Control), `lema` (una frase corta con gancho), `real` (2 o 3 frases con lo que hace de verdad la especie: solo hechos ciertos).
- `stats`: multiplicadores contra la hormiga normal: `vida, dano, velocidad, espera, alcance, escala`. Entre 0.6 y 1.5. Quien tiene mucho de algo tiene poco de otra cosa.
- `salto` (opcional): multiplica qué tan alto brinca. `lejos` (opcional): studs a los que pelea la bot si ataca de lejos.
- **Tamaño que se ve (28 dic, yona):** `Config.TALLAS` pone a cada una de las 15 en chica (0.85), mediana (1) o grande (1.15) contra las de su casta; `Vestidor` la mide y la ajusta sola, aunque cambie su lista de piezas. Es solo lo que se ve: el atributo `Escala` (alcance, paso, números) no cambia y el `Casco` (zona de golpe) se queda del tamaño de una mediana. Lo pegado al cuerpo usa el atributo `Talla`. Las crías salen a su escala, sin ajuste.
- Las patas se dibujan `Config.PATAS` (1.4) veces más gruesas de lo que dice la lista.
- `crece = { Cabeza = { a, b, c, d } }`: tamaño de esa parte en Obrera, Soldado, Major y Supermajor. Úsalo para que las grandes sean cabezonas, como en la vida real.
- `articulaciones = { Cabeza = {x,y,z}, Gaster, Cola, MandibulaD, AntenaD }`: punto donde gira cada parte. Las patas y las antenas usan el primer punto de su primera línea si no lo pones. La izquierda se refleja sola.
- `padres = { MiGrupo = "Cabeza" }`: de qué cuelga un grupo extra (si no, del Torax). `ocultos = { "MiGrupo" }`: empieza invisible; se enseña con `A.mostrar`.

### `modelo`: piezas, una por renglón

Piso en y = 0, el frente es **-Z**, la derecha **+X**. Tamaño de obrera: tórax ~1 × 0.8 × 1.7 con centro en y ≈ 1.6; cabeza en z ≈ -1.8; abdomen en z ≈ 2.4; en total unos 7 de largo.

```lua
{ "Torax", "caja", ancho,alto,largo, x,y,z, 0xRRGGBB, rx = 10, ry = 0, rz = 0, esp = true, neon = true, alfa = 0.4 },
{ "PataD1", "linea", x1,y1,z1, x2,y2,z2, grosor, 0xRRGGBB, esp = true },
```

- Clases: `caja`, `bola` (usa los tres tamaños iguales), `cil` (a lo largo de X) y `linea`. El estilo del juego es de cajas: usa casi solo cajas y líneas.
- `esp = true` crea también el lado izquierdo (`PataD1` hace `PataI1`; en `Cabeza` duplica la pieza al otro lado).
- Los números van escritos tal cual (sin operaciones) y los colores en `0x…` o en locales `local A, B = 0x111111, 0x222222`: así los entiende el visor.
- Grupos obligatorios: `Torax`, `Cabeza`, `Gaster`, `Cola` (la mitad final del abdomen, para doblarlo en curva), `MandibulaD`, `AntenaD`, `PataD1`, `PataD2`, `PataD3`. Las patas llegan al piso (y ≈ 0.1).
- La primera pieza de `Torax` va sin giro. De 40 a 90 piezas contando los espejos; máximo 110.
- Dos caras en el mismo plano parpadean: que las piezas encimadas difieran en al menos 0.02.

### Reglas del servidor (todas opcionales)

`A` es la caja de herramientas y `u` la hormiga. `u.mem` es una tabla libre que se vacía al cambiar de forma o renacer.

- `alNacer(A, u)`, `alPulso(A, u)` (cada medio segundo), `alMorir(A, u, asesina)`, `alMatar(A, u, victima, opc)`
- `antesDeMorder(A, u, v, n, opc)` y `alRecibir(A, u, atacante, n, opc)`: regresan el daño nuevo. `opc.mordida` dice si fue mordida; `opc.porAtras` si fue por la espalda; `opc.deLado` si la Supermajor le dio sin ser su blanco.
- `alMorder(A, u, v, n)`: después de una mordida que sí pegó.
- `alPicar(A, u, v)`: picó con el aguijón normal; si regresa true, reemplaza el piquete de siempre.
- `alTapar(A, u, atacante, n)`: su puerta paró un golpe de `n` de daño. `alProbar(A, u, aliada)`: una aliada la mordió (así se cobra la miel).
- `pasiva = { nombre, texto }` la describe para el menú.

### `habilidades` (una, en E desde Soldado; las especies viejas tienen otra en F desde Major)

```lua
{ nombre = "…", texto = "qué hace, con números por forma", espera = 8, carga = 0.35, pose = "rocio", rango = 13,
  cuando = function(A, u) return true end, -- opcional: cuándo la usa la bot
  aviso = function(A, u, n) end,           -- opcional: corre al empezar la carga (señal visible, sonido)
  usar = function(A, u, n) end },          -- después de la carga. n = 1 Soldado, 2 Major, 3 Supermajor. Si regresa false casi no gasta
```

`usar` puede esperar con `A.esperar`. Escribe los valores por forma así: `({ 22, 30, 42 })[n]`. En la F, el primero no se usa (0).

Campos extra, todos opcionales:

- `ocupa = 3`: cuánto puede durar `usar`; la espera empieza a contar cuando termina.
- `mueve = true`: no se puede usar estando atrapada.
- `puede(A, u)`: si regresa false, no arranca ni gasta nada.
- `gasta = 2`: cuánto gasta de su barra (`A.recurso`): el botón se apaga si no le alcanza. El cobro lo hace la especie, con `puede` y `usar`.
- `cortada = 2`: espera que le queda si la interrumpen durante la carga.
- `area = true` (de la especie, no de la habilidad): su mordida agarra a todas las de enfrente; a las que no son la primera les entra `Config.DANO_AREA`.
- `mantener = true`: se deja apretado; `u.soltada` dice cuándo soltó el botón.
- `repite = { estado = "puerta", texto = "ABRIR" }`: mientras tenga ese estado, el botón dice ese texto y picarlo otra vez pone `u.repetida = true` (sin gastar ni esperar); `usar` decide qué hacer.
- Si `usar` regresa un número, esa es la espera (por ejemplo, menos si falló).

## Caja `A` (servidor)

**Buscar:** `A.enemigos(u, pos, radio)`, `A.aliadas(u, pos, radio, conmigo)`, `A.enCono(u, alcance, grados)`, `A.enLinea(u, largo, ancho)`, `A.objetivo(u, alcance, grados)` (una o nil), `A.punto(u, alcance)` (dónde cae algo lanzado), `A.frente(u, dist, lado)`, `A.pos(u)`, `A.pies(u)`, `A.suelo(pos)`, `A.mira(u)`, `A.escala(u)` (1 a 2.2), `A.radio(u)`, `A.viva(u)`, `A.azar` (Random). De una unidad `v`: `v.hum.Health`, `v.hum.MaxHealth`, `v.forma`, `v.especie.id`, `v.jugador`, `v.cria`, `v.colonia`.

**Daño y vida:** `A.danar(u, v, n, "ETIQUETA", { empuje = 0, perfora = true })`, `A.curar(u, v, n, "etiqueta")`.

**Estados:** `A.estado(v, nombre, segs, valor, u)`, `A.tiene(v, nombre)` (valor o nil), `A.quitar(v, nombre)`, `A.limpiar(v)` (quita lo malo, regresa cuántos).
- Malos: `paralizada` (no se mueve, sí muerde), `aturdida` (nada), `enredada` (no se mueve); `agarrada`; después de uno de estos, o de un aventón, hay `AJUSTES.inmunidad` segundos (4) sin que nadie la controle. Lo que una se hace sola no cuenta. `lenta`, `debil`, `marcada` (recibe más) con fracción 0.3 = 30 %. `veneno`, `acido`, `sangrado`, `ardor` con vida por segundo. `silenciada` (sin habilidades). Para correr más hacia algunas rivales: `u.mem.presas[v] = fracción` (Eciton); el servidor le pone `cazando` solo mientras avanza hacia una de ellas, y no se suma con `rapida`.
- Buenos: `rapida`, `furia` (más daño), `armadura` con fracción; `escudo` (vida que aguanta); `regenera` (vida por segundo); `invisible`; `inmune`; `firme` (no la mueven ni paralizan); `plantada` (se queda quieta por gusto, puede actuar); `puerta` (para todo lo que llega de frente).
- Propios de una habilidad: `pesada` (va más lenta por gusto, con fracción) y `rodando` (velocidad fija en studs).

**Moverse:** `A.embestir(u, distancia, segs)`, `A.saltar(u, destino, segs, fnAlCaer, alto)`, `A.mover(v, velocidad, segs, salto, recto)`, `A.empujar(v, desdePos, fuerza, alto)` (fuerza 30 a 60), `A.jalar(v, haciaPos, segs, dejaStuds)`. Quien embiste o salta no puede girar hasta caer; `recto` son los segundos que se queda derecha.

**Controlar:** `A.atrapar(v, estado, segs, clics, u)` (se zafa picando), `A.agarrar(u, v, segs, clics, freno)` (la carga en las mandíbulas y espera a que termine), `A.aventar(u, v, dir, fuerza, alto, segs)` (aventón que respeta la inmunidad), `A.presa(v)`, `A.tapada(v, desdePos)`. Regresan false si no entró.

**Otras:** `A.colar(u, true)` (atraviesa hormigas, no muros; para terminar usa `A.separar(u)`, que espera a que no esté encimada), `A.muro(u, dir, largo)` (distancia al muro o nil), `A.zonaReina(pos)`, `A.recargar(u, n, segs)`.

**Tiempo:** `if not A.esperar(u, segs) then return end`, `A.durante(u, dura, paso, fn)`, `A.ocupar(u, segs)` (no puede morder).

**Cosas:**
- `A.tirar(u, { hacia = pos, vel = 70, g = 60, radio = 1.5, dura = 1.6, color =, tam = 1, rastro = true, neon =, atraviesa =, alPegar = function(v, pos) end, alCaer = function(pos) end })`. Sin `hacia` va derecho (`dir` opcional, `g = 0`).
- `local z = A.charco(u, { pos =, radio =, dura =, cada = 0.5, color =, alfa =, alto =, tipo = "charco"|"nube"|"red"|"anillo", sigue = unidad, enemiga = function(v) end, aliada = function(v) end, alFinal = function() end })`; `z.fin()`.
- `A.bloque({ cf =, tam =, color =, dura = 6 })`: muro sólido temporal.
- `A.invocar(u, { especie = "Id", forma = 1, pos =, dura = 10, vida = 40, dano = 7, escala = 0.8, velocidad =, max = 6, ia = "pelea"|"sigue" })`: cría aliada; regresa la unidad.
- `A.mostrar(u, "Grupo", true)`: enseña o esconde piezas del modelo.
- `A.recurso(u, "Miel", 3, 5, color)`: barrita de recurso para la jugadora; `A.recurso(u, nil)` la quita.

**Verse y oírse:** `A.pose(u, "nombre", ritmo)` (nil suelta una que se mantiene), `A.sonido("siseo", u o pos, tono)`, `A.texto(u, "¡TEXTO!", color)`, `A.fx(nombre, datos)`, `A.fxPropio(u, "nombre", datos)`.
- Sonidos que hay: `morder` (chasquido), `golpe`, `herida`, `muerte` (crujido), `caida`, `aguijon`, `siseo`, `alas`, `cavar`, `romper` (arena), `desplome` (derrumbe), `poner`, `alerta` (tambores), `aviso`, `evolucionar`, `adn`. El tono cambia mucho el carácter: 0.5 grave, 2 agudo.
- `A.fx`: `estallido {pos,color,n,fuerza,tam,dura,neon}`, `polvo {pos,n}`, `anillo {pos,radio,color,dura,alto,neon}`, `aviso {pos,radio,color,dura}` (círculo de peligro), `cono {pos,dir,largo,grados,color o {colores},n,tam,neon}`, `linea {de,a,color,grosor,dura,neon}`, `lazo {a=modelo,b=modelo,color,grosor,dura}`, `tajo {modelo,color,tam}`, `aura {modelo,color,n,dura}`, `estela {modelo,color,dura}`, `temblor {fuerza,pos}`, `texto {pos,texto,color,tam}`. Los modelos son `u.modelo`.

### Poses

`poses = { nombre = { { 0 }, { 0.3, Cuerpo = {x,y,z, gx,gy,gz}, Gaster = {gx,gy,gz}, … }, { 0.8 } } }`: cuadros clave con el segundo y los giros en grados; lo que no se menciona vuelve a su lugar. `mantiene = true` la deja en el último cuadro hasta `A.pose(u, nil)`. `suave = true` pasa por los cuadros sin frenarse en cada uno; `entra = 0.1` son los segundos para llegar desde la pose anterior sin brincar (`acelera = true`: cada vez más rápido, para caídas).
- Partes: `Cuerpo` (6 números, x y z en studs), `Cabeza`, `Gaster`, `Cola`, `Antenas`, `Mandibulas` (un número: grados que abre), `Patas1`, `Patas2`, `Patas3` (o `PataD1`…), y tus grupos extra por nombre.
- Signos: giro X **positivo levanta la cabeza / el frente**; en `Gaster` y `Cola` es al revés: X negativo sube la punta (hasta ponerla sobre la espalda) y positivo la mete por debajo hacia el frente. En `Cuerpo`, z negativo avanza, z positivo retrocede. Giro Y positivo manda el abdomen a la derecha y la cabeza a la izquierda.
- Ya hechas: `embestida, rugido, cabezazo, rocio, rociar_arriba, aguijonazo, salto, giro, agachada` (se mantiene).
- El golpe se siente si el cuadro del impacto cae justo al terminar `carga`.

### Efectos propios (cliente)

`fx = { nombre = function(C, p) end }`, se llaman con `A.fxPropio(u, "nombre", { … })`. `A.fxSolo` es igual, pero solo lo ve quien juega `u`.
`C.pieza({ Size=, CFrame=, Color=, … }, dura)`, `C.tween(obj, segs, { props }, "Quad", "Out")`, `C.cuadros(segs, function(k) end, alFinal)` (k de 0 a 1), `C.sonido(nombre, pos, tono)`, `C.temblar(fuerza, pos)`, `C.raiz(modelo)`, `C.azar`, `C.efectos.estallido({…})` y los demás. No dejes piezas sin duración.

## Balance

Vida normal: 90 / 140 / 250 / 430. Mordida: 13 / 20 / 30 / 46, cada 0.55 a 1.05 s.
- Una habilidad de golpe único: 30 a 70 en Supermajor. En área: 20 a 45. Curar: 25 a 90. Nada mata de un golpe a una obrera llena.
- Todo lo fuerte se avisa (carga ≥ 0.3 s con señal) y tiene cómo evitarse o castigarse.
- Espera de 5 a 12 s según qué tan fuerte es. En las viejas, F cada 12 a 25 s. Paralizar o aturdir: 0.4 a 1.2 s.
- La idea la entiende un niño en una frase. Que se note qué especie es por cómo pelea.
