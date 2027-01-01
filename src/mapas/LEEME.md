# Mapas

`Config.MAPA` dice cuál se juega. `"clasico"` es el de siempre y vive en `Config.lua` y `Mundo.lua`; no necesita archivo aquí.
Cualquier otro nombre es un archivo de esta carpeta (`Nombre.lua`). En Studio: un ModuleScript con ese nombre
dentro de una carpeta `Mapas` en ReplicatedStorage.

## Escoger mapa en Studio, sin tocar código
En Explorer: ReplicatedStorage > `ElegirMapa`. En Properties, abajo, en Attributes, palomea `RioSeco`,
`Desierto`, `Picnic`, `Tocon`, `Pantano` o `Sabana` y dale Play. Sin palomitas sale uno al azar de esos seis, igual que en un servidor nuevo del juego publicado. Solo funciona en Studio: el juego publicado ignora las casillas.
En el juego publicado, quien lo creó tiene un botón MAPA: cambia el mapa en el mismo servidor y empieza otra partida para todos. Un mapa nuevo
se agrega también a `Config.MAPAS`.
`ElegirMapa` es un Configuration con un atributo boolean por mapa, con el mismo nombre que su ModuleScript.
Los mapas nuevos necesitan además `Bosque.lua` y `Cuevas.lua` (ModuleScript en ServerScriptService).

Plantilla que ya se arma: `herramientas/prueba-mapa/Ejemplo.lua`. El archivo devuelve
`function(Config, P) return { ... } end` y lo que devuelve se copia encima de `Config`.

## Medidas
- 1 bloque = 6 studs. El clásico mide 74 bloques por lado.
- `u` va de un nido al otro (negativo = colonia 1) y `v` hacia los lados, en bloques desde el centro.
- `P(u, v)` lo convierte a `{ i, k }`, y `P(u, v, capa)` agrega la capa: 0 = sobre el suelo, 5 = piso de cueva o nido.
- Lo de la colonia 1 se repite girado 180 grados. Lo que existe una sola vez lleva `solo = true`.

## Obligatorio
- `ANCHO`: bloques por lado del cuadro que contiene todo. Número par.
- `NIDO = { i, k }`: bloques **enteros** que se recorre el hormiguero. `{ 0, 0 }` lo deja en la esquina, como en el clásico.
  Por dentro no cambia. Su boca queda en i 22.4, k 21.9 más ese corrimiento y siempre mira hacia +i y un poco +k. Debe caber completo en la mitad de su colonia.
- `CONTORNO`: orilla de medio mapa, lista de `{ u, v }` en orden; la otra mitad sale girada. Ahí van las paredes invisibles, y suben lomas.
- `altura(i, k)`: altura del suelo en bloques. Negativa = zanja (hasta -3). Debe dar lo mismo en el punto girado. Las lomas de nidos y cueva se agregan solas.
- `CAMINOS`: `{ { puntos = { { u, v }, ... }, medio = } }`. Pinta el camino y reparte su pasto.
- `FRENTE_NIDO`: `P(u, v)` frente a la boca, donde se juntan los bots.
- `PASOS`: rutas de los bots de un frente al otro, con `peso`. Se camina en línea recta entre puntos. `enEvento` es lo que pesa cuando ya se avisó el evento; `cueva = true` si va por abajo: su segundo y su penúltimo punto son las bocas de las rampas.
- `EVENTO`: opcional, el evento a media partida: `"rio"` (pide `RIO_CRECE`, ver `RioSeco`), `"termitas"` (por oleadas; pide `MARCHA`, la lista de puntos de su camino; el último es el hoyo), `"arena"` o `"migajas"`.
- `RAMPA_CUEVA`: `{ a = P(u, v, 6), b = P(u, v, 0), medio, alto, hondo, loma }`. La cueva de la araña siempre va en el centro.
- `TUNELES_MAPA`: túneles propios, con el formato de `Config.TUNELES`. **El primero va de la cueva de la araña a la despensa** (i 19.6, k 7.6 más el corrimiento).
- `TIERRA_TUNEL`: `{ camino, estrecho, sale }`: por dónde va la tierra floja de ese túnel, dónde se angosta y dónde sale a la despensa.
  Es requisito de yona en todo mapa: las dos colonias iguales, y que la Cephalotes pueda taparlo. Se revisa con `REVISAR=1` (abajo).
- `ENTRADAS`, `VEREDAS`, `PLANOS`, `PIEZAS`, `PULGONES`, `PULGON_TRONCO`, `ESCARABAJOS`, `ACORAZADOS`, `LUCES_NEUTRALES`: como en `Config.lua`.
  Si falta alguno se queda el del clásico, que casi seguro cae en mal lugar.

## Opcional
- `dentro(u, v)`: distancia a la orilla en bloques, si el contorno no basta para dar forma a las lomas.
- `enCamino(u, v)`: qué tan adentro del camino está un punto, en lugar de calcularlo con `CAMINOS`.
- `tonoSuelo(u, v)`: `Color3` para pintar una zona (arena, hojarasca), o `nil`.
- `LIBRES`: `{ { u, v, radio } }`, donde no se ponen plantas.
- `colorDesvio(pos, cueva)`: color de los hongos de cada desvío.
- `alturaCompleta = true`: `altura` ya trae los planos y las lomas de la orilla; el juego no agrega los suyos.
- `libre(u, v)`: `false` donde no se ponen plantas.
- `BOSQUE`: `{ { pieza, u, v, giro en grados, tamaño, semilla, solo =, y = } }`, con piezas de `Bosque.lua`. `y` = altura fija en studs, para lo que flota.
- `BORDE`: `{ { pieza, cuántas, distancia mínima, máxima, hueco } }`, lo que crece afuera de la pared invisible en lugar de los troncos de siempre.
- `RELLENO`: `{ Pieza = cuántas }`, adornos chicos regados en lugar de los de siempre.
- `orilla(u, v, fuera, h)`: altura de la orilla según qué tan afuera está el punto, en lugar de la loma alta. Atrás de los nidos debe quedar arriba del suelo: abajo están sus cámaras.
- `FONDO = false`: sin los troncos y copas de siempre detrás de la orilla; el mapa pone los suyos en `macizos` y, lo más lejano, en `Horizonte.lua`.
- `LOMA`: `{ húmeda, seca }`, color de la tierra de los hormigueros por fuera.
- `CUEVA`: forma, adornos y colores de la cueva de la araña. Todo se repite girado, así las dos colonias quedan iguales.
  - `salas = { { u, v, ru, rv, alto =, caja = } }`: cuartos ovalados, o cuadrados con `caja`. `galerias = { { { u, v }, ..., radio =, alto = } }`: pasillos. Medidas en bloques.
  - `pilares = { { u, v, radio } }` o `{ u, v, radio, u2, v2 }` para un muro. `lisa = true` quita lo disparejo de las orillas.
  - `poza`: `{ ru, rv, isla =, vados = { { a, b, medio } } }` (ovalada) o `{ puntos =, medio = }` (cauce). Con `capa = true` no se cava: agua que solo moja el piso y no frena.
  - `estilo` es una función de `Cuevas.lua`; `pared` y `piso`, sus colores.
  - Regla: debe quedar un paso a 28 studs o más de la araña entre las dos bajadas. `REVISAR=1` lo dice en "rodeo"; hoy en los 7 mapas pasa con 6 studs libres a cada lado, y yona pidió no hacerlos más angostos. Por el lado de adentro de la bajada, pasa cerca de `u 5, v 3.3`.
  - Si cambias la forma junto a la boca del túnel, vuelve a medir el primer punto de `TIERRA_TUNEL.camino`.
- `TIERRA_NIDO`: `{ pared, piso, material opcional }`. Tiñe el hormiguero por dentro; la forma es la misma en todos.
- `HONGOS`: `{ { u, v, tamaño, tono } }`, hongos grandes que van una sola vez.
- `AGUA`: `{ { u, v, ru, rv, nivel, tono = { medio, orilla }, espuma = } }`, óvalos de agua poco honda que no choca y donde se camina más lento. Los colores son opcionales; `hojas = false` quita las hojitas que flotan y `reflejos = false`, los brillos; `antes = true` pone el agua antes que el `BOSQUE`, para que la espuma no se suba a los lirios. El hoyo lo hace `altura`.
- `macizos(dentro)`: cubos propios, `{ tamaño, CFrame, color, choca, transparencia, sombra }`, en studs desde el centro. `dentro(u, v)` da la distancia a la orilla, negativa afuera. Aquí van los dos lados.
- `MUERTAS`: `{ { u, v, especie, giro } }`, hormigas muertas de adorno. Pocas: cada una es una figura completa.
- `TERMITAS`, `TERMITAS_SOLDADO` y `NACEN`: las termitas van en lugar de `ESCARABAJOS` y `ACORAZADOS` (que se dejan en `{}`) y valen lo mismo. Nacen en un punto al azar de `NACEN` (`{ i, k, capa, sale = P(u, v, 0) }`), salen derecho hasta `sale` y de ahí caminan en línea recta hasta su lugar.
- `PRESAS`: opcional, cómo llama la ayuda a los bichos del mapa. En `Desierto`, `Picnic`, `Pantano`, `RioSeco` y `Tocon` el pulgón y los escarabajos llevan otra figura, y en `Sabana` el pulgón: al principio del archivo se les cambia `nombre` y `molde` en `Config.BICHOS`.
- `PULGONES`: la primera mitad son lugares cerca del nido (unos 90 studs caminando) y la segunda, lejos (unos 145); cada colonia tiene uno de cada uno. Revisa con `LUGARES=1` en `herramientas/prueba-mapa/correr.py`.
- `gemela` en un punto de `PULGONES`: el que le toca a la colonia 2 si no es el mismo girado. Sirve cuando los dos lados del mapa son distintos.
- `limpio(u, v)`: `true` donde no van hierbas ni piedritas (el mantel del Picnic).
- `APARTADOS`: `{ { u, v, radio } }`, lugares de la orilla donde no nacen troncos, para poner ahí otra cosa.
- `TEMA`: `{ suelo = { claro, oscuro }, seco = Color3 }` para mapas sin pasto (Desierto): lo verde se pinta seco, la orilla y el fondo son de piedra.
- `TIPOS`: colores propios del suelo, con el formato de `Config.TIPOS`.
- `tam` en una pieza de `PIEZAS`: número o `Vector3`.

## Comprobar sin Studio
`python3 herramientas/prueba-mapa/correr.py src salida.txt TuMapa` lo arma y escribe todas sus piezas.
Con `REVISAR=1` por delante comprueba además el túnel de la araña: que con la tierra puesta no se pase, que sin ella se llegue y que los dos lados midan lo mismo. También camina las rutas de los bots.
`CAMINAR=0/1 TRAMOS="x,z,x,z"` por delante camina con las reglas del juego de punto en punto y dice qué forma no llega y contra qué choca.
Para ver que el clásico no cambió, correrlo sin nombre con el `src` de antes y el de ahora, y comparar las dos salidas.
No es Roblox: no prueba cómo se camina, cómo se ve ni qué tan pesado es.
