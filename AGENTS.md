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
| `Piezas.lua` | ModuleScript, ServerScriptService | Generado igual que `Moldes.lua`: pasto, tronco y piedra. No editar a mano |
| `Tutorial.lua` | ModuleScript, ReplicatedStorage | Misiones, luces guía y tarjeta de ayuda |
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
| `Golpe` | servidor a cliente | modelo, cantidad, jugador que pegó (o nil), `Vector3` de quien pegó, si fue por la espalda |
| `Rompio` | servidor a cliente | `Vector3`, `Color3` |

Atributos que el cliente puede leer. Solo el servidor los escribe:

- **Player:** `ADN`, `Forma` (1 a 4), `Colonia` (1 o 2), `Tierra`, `Carga`
- **ReplicatedStorage:** `Fase` ("jugando" o "fin"), `Tiempo`, `Ganadora`, `Reina1` y `Reina2` (de 0 a 1), `Colina` (0 vacía, 1 o 2 la colonia que la tiene, 3 en disputa)
- **Modelos con la etiqueta `Hormiga`:** `Colonia` (0 = bicho), `Tipo`, `Forma`, `Escala`, `Mordida` (contador), `Escondida`

### Cosas que ya nos mordieron

- `Humanoid.MoveDirection` vale cero en los NPC que usan `MoveTo`. Usa `WalkToPoint`.
- Para subir escalones y muros usa `Config.subida`, que revisa el centro y los hombros. El rayo bajo va por debajo de la panza; si va más arriba, la hormiga se atora.
- El suavizado de altura va en `BindToRenderStep` y mueve `C0`. En `Stepped` pelea con la física y vibra.
- `Mundo` guarda todas las celdas en un `buffer`, pero solo crea las piezas que tocan aire. Nunca borres
  ni crees cubos a mano: usa `Mundo.golpear` y `Mundo.poner`.
- Los rayos que buscan piso o pared incluyen `workspace.Mundo` y `workspace.Terrain`. Las piezas sólidas van en `Mundo`.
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

C1, C2, C3 (la hizo Claude en `src/Tutorial.lua`) y C6 están terminadas.

### Para empezar ya

**C7. Bichos en `modelos/`: `Pulgon.rbxmx` y `Escarabajo.rbxmx`**
- Mismo estilo y mismos 15 grupos que `Obrera.rbxmx`, con el piso en y = 0 y mirando hacia -Z. Si no lleva mandíbulas visibles, deja esos grupos con una pieza pequeña.
- Pulgón verde, escala 0.9, máximo 25 partes. Escarabajo café con caparazón, escala 1.7, máximo 45 partes.
- Listo cuando: el pull request dice cuántas partes y qué tamaño tiene cada uno. Claude los conecta en `Cuerpos.lua`.

**C8. Plantas en `modelos/`: `Flor.rbxmx`, `Hongo.rbxmx` y `Trebol.rbxmx`**
- Mismas reglas que C6: ancladas, sin scripts, sin colisión y con CanQuery apagado. Máximo 12 partes cada una.
- Altura de 15 a 26 studs. Reemplazan las que `Mundo.lua` arma con código.
### Después de cerrar la base

**C4. `src/Progreso.lua`**: guardar partidas, victorias y reinas eliminadas con DataStoreService, usando
el UserId como clave, reintentos y sin perder datos si falla la carga. No da ventajas en combate.

**C5. `src/Lobby.lua`**: votación de mapa y elección de equipo balanceada. Esperar a que exista un segundo mapa.
