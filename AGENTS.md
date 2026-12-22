# Guía para agentes (Codex y Claude)

Lee primero [README.md](README.md): ahí están las decisiones del juego y lo que falta.
El código, los comentarios y los textos del juego van en español.

## Arquitectura

El servidor decide daño, ADN, cubos, bots y victoria. El cliente manda intenciones, dibuja la
interfaz y anima. El movimiento del jugador lo simula su propio cliente.

| Archivo en `src/` | Clase y lugar en Studio | Responsabilidad |
|---|---|---|
| `Config.lua` | ModuleScript, ReplicatedStorage | Balance, tipos de cubo, plano de los hormigueros, rutas de bots |
| `Mundo.lua` | ModuleScript, ServerScriptService | Cuadrícula de cubos: construir, golpear, poner, restaurar |
| `Cuerpos.lua` | ModuleScript, ServerScriptService | Modelos de hormigas, reina y bichos |
| `Moldes.lua` | ModuleScript, ServerScriptService | Generado desde `modelos/` con `herramientas/GenerarMoldes.ps1`. No editar a mano |
| `Servidor.lua` | Script, ServerScriptService | Rondas, combate, ADN, jugadores, bots, reinas |
| `Sonidos.lua` | ModuleScript, ReplicatedStorage | Efectos de sonido; los toca `Cliente.lua` |
| `PruebasMundo.lua` | ModuleScript, ServerScriptService | Pruebas de `Mundo` en modo Edit |
| `Cliente.lua` | LocalScript, StarterPlayerScripts | Controles, interfaz, sonido y animación |
| `ConstruirMapa.lua` | No va en el juego | Se ejecuta una vez en modo Edit: iluminación y vista previa |

También debe existir un LocalScript vacío llamado `Animate` en StarterCharacterScripts. Evita que
Roblox cargue la animación humana.

### Comunicación

RemoteEvents en `ReplicatedStorage.Remotos`, creados por `Servidor.lua`:

| Evento | Dirección | Datos |
|---|---|---|
| `Morder` | cliente a servidor | ninguno |
| `Evolucionar` | cliente a servidor | ninguno |
| `Cavar`, `Poner` | cliente a servidor | `Vector3`, centro del cubo. El servidor los ignora con `Config.EXCAVAR = false` |
| `Aviso` | servidor a cliente | texto, `Color3` |
| `Golpe` | servidor a cliente | modelo, cantidad, jugador que pegó (o nil), `Vector3` de quien pegó |
| `Rompio` | servidor a cliente | `Vector3`, `Color3` |

Atributos que el cliente puede leer. Solo el servidor los escribe:

- **Player:** `ADN`, `Forma` (1 a 4), `Colonia` (1 o 2), `Tierra`, `Carga`
- **ReplicatedStorage:** `Fase` ("jugando" o "fin"), `Tiempo`, `Ganadora`, `Reina1` y `Reina2` (de 0 a 1)
- **Modelos con la etiqueta `Hormiga`:** `Colonia` (0 = bicho), `Tipo`, `Forma`, `Escala`, `Mordida` (contador)

### Cosas que ya nos mordieron

- `Humanoid.MoveDirection` vale cero en los NPC que usan `MoveTo`. Usa `WalkToPoint`.
- Para detectar paredes usa `Config.hayPared`, que revisa el centro y los hombros. Con un solo rayo se atoran.
- `Mundo` guarda todas las celdas en un `buffer`, pero solo crea las piezas que tocan aire. Nunca borres
  ni crees cubos a mano: usa `Mundo.golpear` y `Mundo.poner`.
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
8. No agregues excavación, especies, castas, correr, cristales ni comida sin que la persona dueña del juego lo pida.
9. No subas claves, cookies ni archivos `.env`.

## Tareas para Codex

C1 y C2 ya están en `main`. No hace falta ampliar las pruebas de cubos: la excavación está apagada.

### Para empezar ya

**C6. Piezas de superficie en `modelos/`** (un `.rbxmx` por pieza)
- Tres piezas: mata de pasto alto para esconderse, tronco caído hueco y piedra escalable.
- El hueco del tronco mide al menos 16 studs de ancho y alto: por ahí pasa la forma más grande.
- Ancladas, sin scripts, pocas partes por pieza (máximo 30). El pasto no choca; el tronco y la piedra sí.
- Solo los modelos. Claude los coloca en el mapa y ajusta bots, cámara y trepado.
- Listo cuando: abren en Studio y el pull request dice cuántas partes y qué tamaño tiene cada una.

**C1. `src/PruebasMundo.lua`** (ModuleScript, ServerScriptService)
- Expone `PruebasMundo.correr()` y devuelve `{ ok = number, fallas = { string } }`.
- Se ejecuta en modo Edit, sin partida activa, porque reconstruye `workspace.Mundo`.
- Cubre: ida y vuelta de `indiceDe` y `centro`; posiciones fuera del mapa devuelven nil; un cubo se rompe
  al llegar a su dureza; la roca madre no se rompe; `poner` exige celda vacía y un vecino sólido;
  `restaurar` regresa el mapa a su estado original.
- Listo cuando: corre sin fallas y detecta un error metido a propósito.

**C2. `src/Sonidos.lua`** (ModuleScript, ReplicatedStorage)
- Expone `Sonidos.tocar(nombre, donde)` con `morder`, `golpe`, `cavar`, `romper`, `poner`, `evolucionar`,
  `alerta` y `victoria`. Volumen y tono en una tabla, con ligera variación de tono.
- Solo sonidos incluidos en Roblox (`rbxasset://`) o con licencia comprobable. Anota el origen de cada uno.
- Listo cuando: todos suenan y repetirlos rápido no deja objetos `Sound` acumulados. Claude lo conecta en `Cliente.lua`.

**C3. `src/Tutorial.lua`** (ModuleScript, ReplicatedStorage). Esperar a que los controles queden fijos.
- Expone `Tutorial.iniciar(jugador, gui)`. Solo corre en el cliente.
- Tres mensajes cortos, uno a la vez, que desaparecen al cumplirse: consigue ADN, evoluciona, busca a la
  reina enemiga. Se basa en los atributos de Player. Debe leerse en celular.
- Listo cuando: alguien nuevo entiende qué hacer en el primer minuto y no tapa la interfaz actual.

### Después de cerrar la base

**C4. `src/Progreso.lua`**: guardar partidas, victorias y reinas eliminadas con DataStoreService, usando
el UserId como clave, reintentos y sin perder datos si falla la carga. No da ventajas en combate.

**C5. `src/Lobby.lua`**: votación de mapa y elección de equipo balanceada. Esperar a que exista un segundo mapa.
