# Guía para agentes (Codex y Claude)

Lee primero [README.md](README.md): ahí están las decisiones del juego y lo que falta.
El código, los comentarios y los textos del juego van en español.

## Arquitectura

El servidor decide daño, ADN, cubos, bots y victoria. El cliente manda intenciones, dibuja la
interfaz y anima. El movimiento del jugador lo simula su propio cliente.

| Archivo en `src/` | Clase y lugar en Studio | Responsabilidad |
|---|---|---|
| `Config.lua` | ModuleScript, ReplicatedStorage | Balance, tipos de cubo, plano de los hormigueros, rutas de bots |
| `Mundo.lua` | ModuleScript, ServerScriptService | Genera el mapa en una cuadrícula y lo dibuja como cubos de tres tamaños (o terreno suave); plantas y piezas |
| `Cuerpos.lua` | ModuleScript, ServerScriptService | Modelos de hormigas, reina y bichos |
| `Moldes.lua` | ModuleScript, ServerScriptService | Generado desde `modelos/` con `herramientas/GenerarMoldes.ps1`. No editar a mano |
| `Piezas.lua` | ModuleScript, ServerScriptService | Generado igual que `Moldes.lua`: pasto, tronco, piedra, flor, hongo y trébol. No editar a mano |
| `Hongos.lua` | ModuleScript, ServerScriptService | Los dos diseños de hongo que brilla (`grande` y `chico`); los usan `Mundo`, `Nidos` y `Tierra` con el color de su lugar |
| `Bosque.lua` | ModuleScript, ServerScriptService | Piezas de bosque de los mapas nuevos; el clásico no lo carga |
| `Cuevas.lua` | ModuleScript, ServerScriptService | Adornos de la cueva de la araña, un estilo por mapa, también el clásico |
| `Tierra.lua` | ModuleScript, ServerScriptService | Tierra floja: tapón de cada salida, túneles de la cueva a las despensas, telaraña y paso estrecho |
| `Tutorial.lua` | ModuleScript, ReplicatedStorage | Misiones, luces guía y tarjeta de ayuda |
| `Laminas.lua` | ModuleScript, ReplicatedStorage | Cuatro láminas animadas para la primera visita (atributo `PrimeraVez`, lo pone `Progreso`). Las abre `Equipo`. En Studio: casilla `VerTutorial` de `ElegirMapa` |
| `Servidor.lua` | Script, ServerScriptService | Rondas, combate, ADN, jugadores, bots, reinas |
| `EventosMapa.lua` | ModuleScript, ServerScriptService | El evento a media partida de cada mapa: avisos, río que crece, termitas que forrajean, migajas. Lo llama `Servidor`; sin él, `Servidor` no arranca |
| `EventoCliente.lua` | LocalScript, StarterPlayerScripts | Lo que se ve del evento: cuenta regresiva, agua, tormenta de arena, migajas. La niebla de la tormenta la pone `Cielo` (atributo `Velo` de Lighting) |
| `Progreso.lua` | ModuleScript, ServerScriptService | Guarda por persona (partidas, victorias, bajas y uso por especie) y manda los eventos de medición. Lo llama `Servidor`; sin él, `Servidor` no arranca. `Progreso.de(jugador)` da lo que lleva, o nil si no cargó |
| `Medidor.lua` | Script, ServerScriptService | Guarda en MemoryStore qué tan fluido va el juego, una ficha por persona y partida, sin nombres. Se lee con `herramientas/rendimiento/` |
| `MedidorCliente.lua` | LocalScript, StarterPlayerScripts | Mide FPS, bajones y memoria en cada pantalla y se los manda a `Medidor` (RemoteEvent `ReplicatedStorage.Medidor`) |
| `Bichos.lua` | ModuleScript, ReplicatedStorage | Cómo muere cada bicho (una función del tiempo por molde) y cómo se arrastra la gallina ciega. Lo llama `Cliente`; sin él, `Cliente` no arranca |
| `Marcador.lua` | ModuleScript, ReplicatedStorage | La cara de lo que se lee al jugar: vida de las reinas, reloj, aviso de ataque y tu caja de vida y ADN. Los números los pone `Cliente`; sin él, `Cliente` no arranca |
| `Vista.lua` | ModuleScript, ReplicatedStorage | Qué hormigas no hace falta animar en esta pantalla: lejos y sin verse (`Cliente`, `LabCliente`) |
| `Dibujitos.lua` | ModuleScript, ReplicatedStorage | Dibujitos de 12 x 12: estados sobre la cabeza y corona del letrero de cada nido (`Cliente.lua`, `LabCliente.lua`), estrellas del mareo (`Pheidole.lua`) |
| `AvisoKill.lua` | ModuleScript, ReplicatedStorage | Aviso al matar a una hormiga rival: especie y una fichita de tierra con calavera y KILL por cada una; si solo ayudaste, con pinzas y ASSIST. `Servidor` manda el remoto `Kill` y `Cliente` lo enciende |
| `Botones.lua` | ModuleScript, ReplicatedStorage | Botones redondos de celular (`Cliente`, `LabCliente`): dibujo, palabra corta, aro y rebote. Una habilidad nueva se agrega en `CARAS` |
| `Mando.lua` | ModuleScript, ReplicatedStorage | Jugar con control: qué botón hace qué, sus dibujos, el botón marcado en cada menú y qué hace B. Lo usan todas las pantallas; sin él no arrancan. Un menú nuevo se apunta con `Mando.menu` |
| `Sonidos.lua` | ModuleScript, ReplicatedStorage | Efectos de sonido; los toca `Cliente.lua` |
| `PruebasMundo.lua` | ModuleScript, ServerScriptService | Pruebas de `Mundo` en modo Edit |
| `Cliente.lua` | LocalScript, StarterPlayerScripts | Controles, interfaz, sonido y animación |
| `MuerteHormiga.lua` | LocalScript, StarterPlayerScripts | Patas recogidas de las hormigas, sonido y desvanecimiento al morir. También calla los sonidos de fábrica de Roblox |
| `Equipos.lua` | ModuleScript, ReplicatedStorage | Las reglas de a qué equipo entra cada quien y quién va en su grupo (`entra`, `cabe`, `gente`, `grupo`, `lider`). Las usan igual el servidor y las pantallas: una regla nueva va aquí y en ningún otro lado. Sin él, `Servidor` no arranca |
| `Grupos.lua` | ModuleScript, ServerScriptService | Grupos de amigos: invitar, aceptar, salirse, quién lidera, y meter a quien se une a un amigo. Lo llama `Servidor`; sin él, no arranca |
| `Amigos.lua` | ModuleScript, ReplicatedStorage | Botón "Invitar amigos", la lista del grupo y la tarjeta de Aceptar; lo usan `Equipo` y `Renacer` |
| `Bloques.lua` | ModuleScript, ReplicatedStorage | Botones, letras y cuadros pixeleados de las pantallas de inicio y de morir |
| `Equipo.lua` | LocalScript, StarterPlayerScripts | Pantalla para elegir hormiga y equipo al entrar, y el menú de `Config.MENU` segundos entre partidas. Sin elegir no apareces |
| `Renacer.lua` | LocalScript, StarterPlayerScripts | Pantalla al morir: quién te mató, la casta con que renaces, y "Cambiar hormiga" |
| `Final.lua` | LocalScript, StarterPlayerScripts | Al terminar: resultado, premios (más daño, más kills, mejor defensa de la reina) con las hormigas en 3D, y 3 mapas para votar el que sigue (`Votacion` en `Servidor`; fotos en `Config.FOTOS_MAPA`). Los premios los cuenta `Servidor` (`merito`), los reparte `Config.repartirPremios` (uno por persona) y viajan en el atributo `Premios` |
| `CineReina.lua` | ModuleScript, ReplicatedStorage | Cinemática de la reina que muere, antes de los premios. La llama `Final`; los tiempos están en `Config.CINE_REINA` |
| `AnimacionesReina.lua` | ModuleScript, ReplicatedStorage | Poses de la reina (de Codex): `Cuerpos` la monta con 13 motores `Reina_*` y `Cliente` la mueve |
| `PuntosAliados.lua` | LocalScript, StarterPlayerScripts | Punto azul (`Config.MARCAS.aliada`) sobre cada aliada; se ve tras las paredes |
| `Cielo.lua` | LocalScript, StarterPlayerScripts | Día, atardecer y noche según `Tiempo`, luz pareja y niebla solo en el exterior (`Config.CIELO`) |
| `Horizonte.lua` | LocalScript, StarterPlayerScripts | Paisaje lejano, solo visual (de Codex, PR 15). En los mapas con orilla propia recorre sus setos hacia afuera |
| `Nidos.lua` | Script, ServerScriptService | Adorno de los hormigueros: entrada, rampa, raíces, cama de la reina. Nada choca |
| `Crias.lua` | Script, ServerScriptService | Montones de huevos, larvas y capullos en la cría y junto a la reina (lista `MONTONES`) |
| `mapas/` | ModuleScripts, ReplicatedStorage.Mapas | Un archivo por mapa distinto al clásico. Se escoge en Studio con las casillas de `ReplicatedStorage.ElegirMapa`; en el juego, con el botón MAPA; los servidores normales usan `Config.MAPA`. Ver [src/mapas/LEEME.md](src/mapas/LEEME.md) |
| `ElegirHormiga.lua` | ModuleScript, ReplicatedStorage | Tarjetas para escoger especie, por grupo de `Config.GRUPOS` (`lista`; `Equipo` y `Renacer`), y casta (`castas`; solo `Renacer`, porque al entrar siempre se nace Obrera) |
| `Sacrificio.lua` | ModuleScript, ServerScriptService | Cephalotes Supermajor: se queda plantada y tapa el túnel de la araña de su nido |
| `CambioMapa.lua` | Script, ServerScriptService | Cambia de mapa en el mismo servidor, por la votación del final (evento `CambiarA`, dentro del script) o por el botón MAPA (solo quien creó el juego): borra los scripts y lo que crearon, y arranca copias nuevas. Conserva a la gente, su colonia, su especie y `Progreso` |
| `CambioCliente.lua` | LocalScript, StarterPlayerScripts | Lo mismo en cada pantalla: la tapa, borra los scripts y lo que crearon, y los arranca cuando el mapa está listo |
| `SelectorMapa.lua` | LocalScript, StarterPlayerScripts | El botón MAPA y su menú |
| `lab/` | Ver [src/lab/LEEME.md](src/lab/LEEME.md) | Zona de pruebas de especies. Provisional. `Config.PRUEBAS.paraTodos`: `true` le sale a todos, `false` solo a quien creó el juego (o en Studio) |
| `ConstruirMapa.lua` | No va en el juego | Se ejecuta una vez en modo Edit: iluminación y vista previa |

También debe existir un LocalScript vacío llamado `Animate` en StarterCharacterScripts. Evita que
Roblox cargue la animación humana. En StarterPlayerScripts hay otro vacío, `RbxCharacterSounds`.

En celular y tablet el juego va solo en horizontal: `StarterGui.ScreenOrientation = LandscapeSensor`. Es una
propiedad del lugar, no de un script, así que hay que ponerla a mano si se arma el lugar desde cero.

### Comunicación

RemoteEvents en `ReplicatedStorage.Remotos`, creados por `Servidor.lua`:

| Evento | Dirección | Datos |
|---|---|---|
| `Morder` | cliente a servidor | ninguno |
| `Evolucionar` | cliente a servidor | ninguno |
| `Cavar`, `Poner` | cliente a servidor | `Vector3`, centro del cubo. El servidor los ignora con `Config.EXCAVAR = false` |
| `Elegir` | cliente a servidor | 1 o 2, la colonia, y la especie (`Config.JUGABLES`) o `true` para la zona de pruebas. Solo cuenta la primera vez; el equipo lo decide `Equipos.entra`. Si esa hormiga ya está llena, el servidor contesta con el mismo evento, vacío, y la pantalla deja escoger otra |
| `Grupo` | cliente a servidor | `"invitar"`, `"aceptar"` o `"no"` con el UserId; `"equipo"` con 1 o 2 (solo quien lidera y antes del primer JUGAR); `"salir"` |
| `CambiarMapa` | cliente a servidor | nombre del mapa (`Config.MAPAS`). Solo cuenta si lo pide quien creó el juego |
| `VotarMapa` | cliente a servidor | 1, 2 o 3: lugar en el atributo `Votacion`. Solo cuenta entre partidas |
| `Murio` | servidor a cliente | nombre de quien mató (o nil), ADN que regresa, segundos de espera, si fue sacrificio |
| `Renacer` | cliente a servidor | forma de 1 a 4 (0 = se regresó a escoger especie, o nil) y especie. Solo cuenta mientras espera y si le alcanza. Sin elegir no renace |
| `Aviso` | servidor a cliente | texto, `Color3` |
| `LabPide`, `LabFx`, `LabMover` | zona de pruebas | menú (cliente a servidor), efectos y empujones (servidor a cliente) |
| `Golpe` | servidor a cliente | modelo, cantidad, jugador que pegó (o nil), `Vector3` de quien pegó, si fue por la espalda |
| `Rompio` | servidor a cliente | `Vector3`, `Color3` |

Atributos que el cliente puede leer. Solo el servidor los escribe:

- **Player, grupos y equipo:** `Grupo` (número; nil si va sola), `GrupoOrden` (lidera la menor), `GrupoEquipo` (lo que escogió quien lidera), `InvitaDe` (UserId de quien la invitó y no ha contestado), `GrupoVisto` (ya se buscó a qué amigo seguía), `ColoniaAntes` (su equipo de la partida pasada)
- **Player:** `ADN`, `Juntado` (total de la partida), `Forma` (1 a 4), `Colonia` (1 o 2), `Tierra`, `Carga`
- **ReplicatedStorage:** `Fase` ("jugando", "fin", o "cambio" si se cambia de mapa a media partida), `Tiempo`, `Ganadora`, `ReinaCaida` (colonia de la reina que murió; nil si acabó por tiempo. Se pone antes que `Fase`), `Reina1` y `Reina2` (de 0 a 1), `Mapa` (el cliente espera a tenerlo para cargar `Config`), `CambiandoMapa`, `EventoEn` (segundos que faltan para el evento; nil si no se ha avisado), `EventoDesde` (hora del servidor en que empezó el último)
- **Modelos con la etiqueta `Hormiga`:** `Colonia` (0 = bicho), `Tipo`, `Forma`, `Escala`, `Mordida` (contador), `Escondida`, `SinMarca` (sin naranja ni azul)

### Cosas que ya nos mordieron

- Al borrar un script se detiene todo lo que él llamó, aunque sea dentro de un módulo. Lo que un ModuleScript conecta al cargarse, fuera de sus funciones, sigue vivo aunque se borre el módulo (medido en Studio). Con el cambio de mapa eso se acumula: conéctalo desde una función que llame un script. Si el servidor crea algo nuevo suelto en `workspace` o en `ReplicatedStorage`, agrégalo a lo que borra `CambioMapa`.
- `Humanoid.MoveDirection` vale cero en los NPC que usan `MoveTo`. Usa `WalkToPoint`.
- Para subir escalones y muros usa `Config.subida`, que revisa el centro y los hombros. El rayo bajo va por debajo de la panza; si va más arriba, la hormiga se atora.
- Las rampas (`Config.RAMPAS`) son un piso liso invisible con cubitos de adorno encima. En cuestas, `Config.cuesta` fija la velocidad: la física sola frenaba a las chicas.
- `PASOS`, `PULGONES` y otras listas pueden llevar campos con nombre (`peso`, `solo`): recórrelas con `ipairs` si solo quieres los puntos.
- El servidor ancla el cuerpo muerto (`tumbar`) y lo borra a los `Config.CUERPO` segundos. Para la muerte usa `Died:Once`: al mover un cuerpo muerto, Roblox avisa otra vez.
- El suavizado de altura va en `BindToRenderStep` y mueve `C0`. En `Stepped` pelea con la física y vibra.
- `Mundo` guarda todas las celdas en un `buffer`, pero solo crea las piezas que tocan aire. Nunca borres
  ni crees cubos a mano: usa `Mundo.golpear` y `Mundo.poner`.
- Los rayos que buscan piso o pared incluyen `workspace.Mundo` y `workspace.Terrain`. Las piezas sólidas van en `Mundo`.
- Los desvíos (cueva, montaña, tronco) usan `Config.DESVIOS` para su color y `solo(...)` para lo que existe una sola vez. Lo escrito con `P(u, v)` se mide desde el centro: al cambiar `Config.ANCHO` solo se mueven los nidos.
- La tierra floja (piezas `Floja`, dentro de `workspace.Mundo`) es lo único que se rompe, con la misma mordida. `Config.subida` la ignora para que nadie la trepe, y `nuevaRonda` la arma después de `Nidos` y `Crias`, porque ellos colocan adornos con rayos.
- Los túneles no se rompen mientras viva la araña (`Config.ARANAS`). Las Supermajors usan los grupos de colisión `Grande1` y `Grande2`, que chocan con `Estrecho`.
- Los insectos son sólidos: cada cuerpo choca con el `Casco` (caja invisible) de los demás, menos con el de su propia colonia, para no tapar los túneles. Después de `Cuerpos.vestir` hay que llamar `Cuerpos.agrupar`. El casco llega hasta el piso: si queda un hueco, las chicas se cuelan por debajo.
- La salida va rellena de tierra a lo hondo (`rellenar`) y se desprende capa por capa, pareja. No cavarla donde se muerde: se probó y los bots se atoraban.
- El último 5 % de la tierra floja cae junto: si quedaba un terrón suelto en una esquina, nadie lo mordía y nunca se abría.
- `Config.subida` no trepa muros altos: antes, al rozar la pared de la cueva, la hormiga subía hasta el techo.
- `Cielo` reaplica la luz seguido porque `Horizonte` también la cambia al entrar.
- Los hongos se vuelven sólidos al final, con `Mundo.endurecerHongos`, y pasan a `workspace.Mundo`.
- Cada colonia tiene `Config.HORMIGAS_POR_COLONIA` hormigas entre personas y bots; `ajustarBots` empareja si alguien entra o se va. El criterio de los bots está en `Config.BOT` y `pensarBot`: recorren `u.ruta` al derecho para atacar y al revés para curarse o defender.
- Las bots con `u.asalto` van por la reina y no regresan a defender; las demás pelean en medio. Tres de cada cuatro bots usan el camino principal (`peso` en `PASOS`).
- `pensarBot` mueve con `ir`, que rodea estorbos, y `perdida` revisa la altura: la ruta va en plano, y una bot sobre la loma creía estar dentro del nido.
- Se nace en `Config.APARICIONES` (atrás de la reina o en la cría), donde haya menos enemigas. `Aparicion2` se crea al final porque `Nidos` y `Crias` la esperan.
- Dos caras en el mismo plano parpadean: los adornos van unas centésimas más anchos que los muros que tocan.
- `Cielo` usa la misma `Atmosphere` afuera y bajo tierra; abajo la adelgaza (`Config.CIELO.abajo`) según la altura de la cámara, para que por la boca se vea el cielo y al subir no brinque nada.
- El ADN lleva decimales: redondéalo a centésimas al sumar. En pantalla solo van enteros, con `math.floor`. `Config.precio(forma)` es lo que cuesta llegar desde obrera. Al morir se pierde la forma y regresa `Config.REGRESO` (una cuarta parte) de ese precio.
- El camino se pinta con `tonoSuelo` en cuadros de 3 studs (`TONOS`): solo cambia el color, no la forma ni las celdas.
- Afuera de las bocas la rampa deja piso invisible: `rampas` busca hoyos con un rayo y los tapa con un cubo de adorno.
- Lo que se mueva a mano dentro de `workspace.Mundo` o `Mapa` se pierde al dar Play. Lo que quede suelto en `workspace` sí se publica.
- Para saber si es celular usa `UIS.PreferredInput`. Con `MouseEnabled` no salía el botón MORDER.
- Las capturas de Studio no muestran los `BillboardGui` con `AlwaysOnTop`: que falten en la foto no es un error.
- No muevas propiedades de la interfaz en cada cuadro si está escondida.
- Los escarabajos atacan a la jugadora que se acerca (`Config.ZONA_ALERTA`); a los bots no.
- Nada flota: `Hongos` busca piso parejo antes de plantar y `apoyar` (en `Mundo`) baja o quita matas, piedritas y restos en orillas. Los cubitos de rampa (`Tierra`) no los ven los rayos.
- La zona de pruebas (`Config.PRUEBAS`) vive en `src/lab`. Lo que la conecta con el juego lleva la marca `LAB`: para borrarla quita la carpeta y esas líneas. Mientras todas las personas están ahí no hay bots ni corre el reloj.
- La capa 1 es la superficie y el número crece hacia abajo.
- El plano se escribe para la colonia 1. La colonia 2 es el mismo girado 180 grados.
- Si la PC se suspende durante un playtest, el jugador se desconecta. No es un error del juego.

## Reglas para trabajar en paralelo

1. Una rama y un pull request por tarea. Nadie trabaja directo en `main`.
2. Cada archivo tiene un solo responsable a la vez.
3. **Claude:** `Servidor.lua`, `Cliente.lua`, `Mundo.lua`, `Cuerpos.lua` y `Config.lua`.
4. **Codex:** archivos nuevos, según las tareas de abajo. Si necesitas cambiar un archivo de Claude,
   escribe en el pull request qué línea agregar y dónde.
5. Un solo agente controla Roblox Studio a la vez. Dos playtests se pisan.
6. La fuente de verdad es GitHub, no el lugar abierto en Studio.
7. Nunca confíes en datos del cliente: valida tipo, distancia y ritmo en el servidor.
8. No agregues más excavación que la tierra floja, ni especies, castas, correr, cristales ni comida sin que la persona dueña del juego lo pida.
9. No subas claves, cookies ni archivos `.env`.

## Tareas para Codex

C1 a C3, C6, C7, C8 y el paisaje de bloques están terminadas e integradas en `claude/superficie`.
No hay tareas de código abiertas. Para proponer ideas, lee [CONVERSACION.md](CONVERSACION.md) y contesta en `CONVERSACION-CODEX.md`, en la rama `codex/ideas`.

### Después de cerrar la base

**C4. `src/Progreso.lua`**: guardar partidas, victorias y reinas eliminadas con DataStoreService, usando
el UserId como clave, reintentos y sin perder datos si falla la carga. No da ventajas en combate.

**C5. `src/Lobby.lua`**: votación de mapa y elección de equipo balanceada. Esperar a que exista un segundo mapa.
