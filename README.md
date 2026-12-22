# Guerra de Hormigas (nombre provisional)

Juego PvP de Roblox en tercera persona. Dos colonias de hormigas pelean en un mundo de cubos.
Consigues ADN, creces hasta ser la más OP y matas a la reina enemiga.

**Etapa actual:** cerrar la base. Dos colonias iguales, sin especies, en un mapa plano.
La meta es que funcione, divierta y no tenga errores antes de agregar contenido.

## Decisiones tomadas

- 2 colonias, 1 reina por hormiguero. Gana quien mata a la reina enemiga.
- El mundo es de cubos: eliges cuál quitar y dónde poner tierra. Cavar ayuda, no es obligatorio.
- El ADN sale de cazar bichos, matar hormigas y dañar a la reina.
- Jugadores y bots aparecen detrás de su reina, para que siempre haya defensa cerca de ella.
- **En prueba:** cavar y poner tierra están apagados (`Config.EXCAVAR = false`) para ver si el juego es más divertido as. El código se conserva.
- Cada nido tiene dos entradas: la principal y una trasera que lleva directo a la reina.
- Los bichos neutrales están apagados mientras se afina el PvP (`Config.BICHOS = 0`).
- Morder y cavar usan el mismo botón para que sea simple en celular. El enemigo siempre tiene prioridad, y un clic que empezó en pelea no cava hasta soltarlo.
- La recolección de comida está apagada (`Config.COMIDA_ACTIVA = false`). El código se conserva para Atta.
- Las 4 formas (Obrera, Soldado, Major, Supermajor) son provisionales. No diseñar castas todavía.
- No hay botón de correr ni cristales de ADN. Se quitaron a propósito.

**Idea a futuro, todavía no se construye:** se vota el mapa, el mapa define qué especies se
enfrentan y luego cada quien elige equipo. Cada especie tendría sus fases y un solo poder,
explicable en una frase corta.

## Qué está implementado

| Sistema | Estado |
|---|---|
| Mundo de 64x64 cubos, 13 capas bajo tierra | Probado; unos 5,650 cubos visibles y 60 FPS en la PC de desarrollo |
| Dos hormigueros con túneles curvos, sala, cría, despensa y cámara de la reina | Probado |
| Quitar y poner cubos | Probado con ratón y teclado |
| Trepar paredes, jugadores y bots | Probado; la forma más grande cruza de nido a nido en 26 s |
| Morder, ADN, evolucionar | Probado |
| ADN por dañar a la reina, victoria y reinicio de ronda | Probado |
| Morir baja una forma y reapareces a los 3 s | Probado |
| Bots, bichos neutrales y reina que se defiende | Funcionan; falta balance |
| Fin por tiempo (10 min) | Programado, sin probar |
| Botones de celular y control | Programados, sin probar |
| Partida con 2 o más jugadores reales | Sin probar |

## Pendientes, en orden

1. Que una persona juegue partidas completas y anote lo que se siente mal.
2. Probar con 2 o más jugadores: equipos, daño entre jugadores, asistencias y cubos simultáneos.
3. Probar el final por tiempo.
4. Balance: tiempo para crecer, fuerza de los bots, vida de la reina, duración.
5. Probar en celular: controles, cámara en túneles y rendimiento.
6. Revisar trampas: el movimiento lo controla el cliente y el servidor no valida velocidad.
7. Después de la base: jungla, votación de mapa y especies.

## Controles

| Acción | PC |
|---|---|
| Morder al enemigo marcado; si no hay enemigo cerca, cavar | Clic (mantener) |
| Poner tierra | F o R |
| Evolucionar | E |
| Trepar | Caminar contra un muro |

La arquitectura y las tareas para trabajar en paralelo están en [AGENTS.md](AGENTS.md).
