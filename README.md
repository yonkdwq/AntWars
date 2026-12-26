# Guerra de Hormigas (nombre provisional)

Juego PvP de Roblox en tercera persona. Dos colonias de hormigas pelean por la superficie y los túneles.
Consigues ADN, creces hasta ser la más OP y matas a la reina enemiga.

**Etapa actual:** cerrar la base. Dos colonias iguales, sin especies, en un mapa natural con relieve.
La meta es que funcione, divierta y no tenga errores antes de agregar contenido.

## Decisiones tomadas

- 2 colonias, 1 reina por hormiguero. Gana quien mata a la reina enemiga.
- No se cava ni se pone tierra. Se probó y se decidió quitarlo el 22 de diciembre de 2026: el juego es pelear, explorar y evolucionar. El código queda apagado (`Config.EXCAVAR = false`). La única excepción es la tierra floja: tapa la salida de cada nido al empezar y, en la cueva, dos túneles a las despensas que se abren al matar a la araña.
- El mapa usa cubos de tres tamaños (6, 3 y escalones de 1.5 studs). Un camino despejado une los dos nidos; a los lados hay tres desvíos: una cueva bajo el centro, un túnel en la montaña y un tronco hueco. `Config.TERRENO` acepta `"mixto"`, `"suave"` y `"parejo"`.
- Es justo para los dos equipos: cada lado es el otro girado 180 grados. El túnel y el tronco son únicos y quedan a la misma distancia de ambos nidos.
- Apuntar es trabajo del jugador: la mordida no voltea a la hormiga y solo pega a lo que tiene enfrente (`Config.CONO_MORDIDA`).
- Lo que está encima o debajo de tu cuerpo sí recibe la mordida.
- Rival siempre naranja (barra, nombre y contorno) y aliada siempre azul (barra, nombre y punto), según quién mira (`Config.MARCAS`). Solo en hormigas que pelean; bichos, reinas y pulgones siguen igual. El contorno no atraviesa paredes ni delata a quien está escondida, para que sirvan las emboscadas. El punto azul sí se ve tras las paredes.
- Una obrera debe poder contra una grande: hace más daño a formas mayores y por la espalda.
- La reina voltea hacia donde hay más enemigas y solo muerde al frente.
- Pantalla en español: DEFIENDE y ATACA sobre las reinas.
- Hay varias formas de crecer: bichos, golpes a hormigas aunque otro remate, bajas, asistencias, defender a tu reina y dañar a la enemiga.
- Sin colina: no se entendía y la quitamos.
- Un clic es una mordida: el clac y el daño entran cuando se cierran las pinzas (`Config.CIERRE`).
- Apareces al fondo de la sala, a un lado de la reina y con la rampa de salida enfrente. A la reina se le puede rodear por todos lados.
- Nada de banderas ni marcos: los lugares se reconocen por cosas naturales (hormiguero de tierra, hongos que brillan, veredas).
- Los bichos viven en zonas fijas: pulgones bajo sus plantas (0.2 ADN) y escarabajos en los desvíos (0.75 ADN). Si te alejas, dejan de seguirte.
- Cada nido tiene una sola entrada.
- El pasto alto esconde hasta que muerdes o te muerden.
- Si se acaba el tiempo gana la reina con más vida; si empatan, la colonia con más bajas.
- Los controles deben ser simples en celular: morder y evolucionar.
- La recolección de comida está apagada (`Config.COMIDA_ACTIVA = false`). El código se conserva para Atta.
- Las 4 formas (Obrera, Soldado, Major, Supermajor) son provisionales. No diseñar castas todavía.
- No hay botón de correr ni cristales de ADN. Se quitaron a propósito.

**Idea a futuro, todavía no se construye:** se vota el mapa, el mapa define qué especies se
enfrentan y luego cada quien elige equipo. Cada especie tendría sus fases y un solo poder,
explicable en una frase corta.

## Qué está implementado

| Sistema | Estado |
|---|---|
| Mapa con camino principal, cueva, túnel, tronco y plantas | Probado; unos 7,900 cubos y 60 FPS en la PC de desarrollo |
| Bichos, escondite, daño por la espalda, marcador y resultados | Probado con un jugador y bots |
| Tutorial de 4 misiones y tarjeta de ayuda (H) | Probado en PC; falta en celular |
| Reina que voltea hacia el grupo más grande | Probado |
| Dos hormigueros: sala de la reina, rincones de cría y reservas, y rampa de salida | Probado con obrera y Supermajor |
| Quitar y poner cubos | Apagado por decisión |
| Sonidos | Conectados y probados en Studio |
| Trepar paredes y subir rampas | Probado; se sube parejo por el centro y pegado a las orillas |
| Morder, ADN, evolucionar | Probado |
| ADN por dañar a la reina, victoria y reinicio de ronda | Probado |
| Morir baja una forma y reapareces a los 3 s | Probado |
| Bots, bichos neutrales y reina que se defiende | Funcionan; falta balance |
| Fin por tiempo (15 min, oscurece y aclara poco a poco cada 3 min) | Probado con una partida corta; el desempate por bajas falta |
| Botones de celular y control | Programados, sin probar |
| Partida con 2 o más jugadores reales | Sin probar |

## Pendientes, en orden

1. Que una persona juegue partidas completas y anote lo que se siente mal.
2. Probar con 2 o más jugadores: equipos, daño entre jugadores, asistencias y empujón.
3. Revisar en pantalla los letreros flotantes y las coronas.
4. Balance: un piloto automático llegó a Soldado en 38 s y a Major en 72 s (después subió el costo de las grandes). Falta medir con personas.
5. Probar en celular: controles, cámara en túneles y rendimiento.
6. Revisar trampas: el movimiento lo controla el cliente y el servidor no valida velocidad.
7. Medir el mapa de cubos en un celular. Salir del nido toma de 4.5 a 7 s.
8. Después: votación de mapa y especies.

## Controles

| Acción | PC |
|---|---|
| Morder hacia el frente | Clic o Q (mantener) |
| Habilidad (en la partida es el aguijón, hoy apagado) | E |
| Segunda habilidad (solo especies viejas de la zona de pruebas) | F |
| Zafarse de la Camponotus | Espacio (también clic); en celular, el botón de saltar |
| Evolucionar | T |
| Trepar | Caminar contra un muro |
| Ayuda | H |

La arquitectura y las tareas para trabajar en paralelo están en [AGENTS.md](AGENTS.md).
