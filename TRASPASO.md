# Traspaso a la sesión local (24 de diciembre de 2026)

Mantén este archivo corto: borra lo que ya no aplique. Los números de cada hormiga viven arriba de `src/lab/especies/*.lua` y en `src/lab/RETRO.md`.

## Dónde vamos

La sexta tanda está publicada: es el commit `7a3ac8f` de `claude/superficie`.

Después de esa hay una tanda nueva que ya está en Studio (commit `0db6b8a`, más el `Cielo.lua` del PR 39, el arreglo de la partida siguiente y las hojas de la Atta; comparados todos los scripts, Studio es igual al commit `5223856`), **sin guardar, sin publicar y sin probar en Play**: los seis modelos del PR 38, Legionaria y Tejedora con más alcance, el Sacrificio sin estatua y cavar más rápido el túnel, y la luz del PR 39. Sigue que yona la guarde, la pruebe y la publique.

La sexta trae: aguijones y boquilla sin la "vela", embestida de la Cabezona, escudo grande de la Tortuga con una sola barra, aviso de la Atta, brillo de la Bala, Legionaria, Mielera y Lasius nuevas, y rebalance de las 15.

yona sigue trabajando desde el chat del proyecto, en una sola sesión. No se prueba nada en Roblox Studio hasta que lo diga.

## Sigue

1. Los letreros de rivales se enciman si están muy amontonadas.

## Sin probar

- **Tormenta de arena: la hace Chat (26 dic, decisión de yona).** Yona vio que parpadea todo y que llega de golpe. No tocar aquí el bloque de arena de `EventoCliente.lua` ni su niebla; se integra cuando suba su rama `codex/*`. La regla sí es de aquí: afuera frena hasta 40 % a personas y bots, poco a poco según `Config.tormenta`, sin daño (`soplar` en `EventosMapa.lua`); dura más, se ve menos lejos (22 studs, antes 38) y no hay contornos, barras, nombres ni puntos de equipo mientras sopla. Todo pedido por yona; los números son nuestros, en `Config.EVENTOS.arena`. Falta verla en Play.
- **Un premio por persona al final (26 dic).** Pedido por yona: si ganas dos te quedas con el que mejor hiciste y el otro pasa a la siguiente persona; sin línea de "también". "Mejor" = donde más veces le ganas a quien le sigue (decidido por nosotros). Con dos personas y sin bots, el tercero sale "Nadie esta vez". Visto en Play con bots y con números inventados para dos; falta con varias personas.
- **La reina muerde a todas las de enfrente (26 dic).** Pedido por yona; antes solo a una. Daño completo a cada una, sin empujar (ni el empujoncito de antes), de 17 a 30 (número nuestro). Sigue mordiendo cada 1.8 s. Visto en Play: 30 a las dos de enfrente, nada a la de atrás. Falta sentirlo con personas: si nadie puede acercarse, bajar `Config.DANO_REINA`.
- **Camponotus: 6 toques para zafarse (26 dic).** Yona sintió que 10 era demasiado; el 6 lo pusimos nosotros. Como cuentan 5 por segundo, lo más rápido es 1.2 s de los 3 que carga. Un bot (3 por segundo) ahora se zafa a los 2 s; con 10 nunca alcanzaba. Visto en Play.
- **Piso de la Sabana y del Río seco (26 dic).** Pedido por yona: fuera las losas claras de lodo seco en los dos mapas, y el camino de las termitas igual pero sin parpadeo (las tiras vecinas ya no quedan a la misma altura). Visto en Play con la cámara en movimiento, sin parpadeo. En una oleada, 1 de 22 termitas se quedó fuera del camino cerca del termitero (v 13): no se sabe si peleaba o se atoró.
- **Eventos de cada mapa y partida de 15 min (26 dic).** Pedido por yona. Empiezan a los 4:00 (antes 7:30: yona los pidió antes porque sin bots las partidas duran unos 5 min; el 4 es nuestro), avisan 20 s antes; tormenta, migajas y termitas se repiten a los 6:30 y 9:00. Reglas en `EventosMapa.lua` (servidor), lo que se ve en `EventoCliente.lua`, números en `Config.EVENTOS`, y cada mapa dice el suyo con `EVENTO`. Probado fuera de Studio con `correr.py eventos <Mapa>` y caminando las rutas nuevas con las cuatro castas.
  - Río seco: el agua sube y se queda, la corriente te lleva nadando a tu orilla sin daño, puentes de 27 studs (eran 21), bots por los puentes y la cueva.
  - Sabana: sin charca; las termitas marchan por oleadas de 45 s (los bots usan la cueva mientras duran) del termitero al tronco y se van por un hoyo detrás de la pared invisible (grupo de choque `Orilla`). Tope de 12 a la vez y de 6 ADN por persona; después dan 0.1.
  - Desierto: tormenta de 19 s (antes 15), 10 casi sin ver nada, salvo tu hormiga, que siempre se ve clara (pedido por yona). Polvo en tres tonos que cruza con el viento detrás de ella, y rachas de arena. No entra a nidos ni cuevas; desde adentro se ve en la boca.
  - Picnic: 6 migajas de 2 ADN. Pantano: cielo y niebla verde café.
  - Animaciones (26 dic, pedidas por yona), todas en `EventoCliente.lua`: la presa cruje, le salen chorros y se rompe; la ola tarda 5 s en recorrer el cauce (`Config.ola`). El agua ya no teletransporta (pedido de yona): nadas a la mitad de tu paso y la corriente te lleva a tu orilla (`Config.nadar`; debajo de un puente se hunde tantito y sale de lado, o se atoraba en los troncos; `Config.flotar` pone al Humanoid en estado Physics mientras nada, porque su fuerza de caminar le ganaba a la corriente; a tu hormiga la mueve `Cliente.lua`, a bots y bichos `EventosMapa.lua`; atributo `Nada` en la raíz para que las embestidas no le ganen). El agua, la ola y los troncos son macizos: transparentes parpadeaban al moverse la cámara; por el hueco sigue bajando agua. El termitero tiembla un poco y le sale poquito polvo por las tres bocas (yona pidió primero quitarlo y luego "poquito humo y que tiemble tantito más"). La sombra de cada migaja sale 5 s antes (`SombrasMigajas`) y la migaja cae sin rebotar. Viento por ráfagas en la tormenta (atributo `Viento` de Lighting, lo toca `Sonidos.ambiente`). Probado en Play el 26 dic (una persona, PC y celular emulado, 60 FPS, sin errores; nadar con las cuatro castas, las dos colonias y bots); falta que alguien oiga los sonidos, celular y varias personas.
  - Para no esperar: en Studio, en Play, ponle a ReplicatedStorage el atributo `AdelantarReloj` (número) con los segundos que quieras saltar.
  - Probado en Play el 26 dic en los cinco mapas que cambian: avisos, oleadas, crecida, migajas y tormenta a tiempo; 60 FPS en la PC de yona; sin errores del juego. Los números del polvo se afinaron viendo Studio.
  - Detalle: con la cámara lejos y girando rápido, a ratos un velo de polvo pasa sobre tu hormiga.
  - Falta: celular real, varias personas y ver la tormenta corrida.
- **Nidos sin paisaje adentro y letreros de nido más bajos (25 dic), en Studio.** En la Sabana (yona le dice "troncón") el piso de `Horizonte` se metía en los dos nidos; ahora se corta cerca de ellos. Revisado por puntos en las tres cámaras de cada nido en los seis mapas: nada adentro. Letreros a 22 studs en vez de 50; el enemigo lleva placa roja con ATACA. Falta verlos en celular real.
- **Letreros del hormiguero (25 dic), pedido por yona, en Studio y visto en Play en los seis mapas.** Se quitó el de TÚNEL de la despensa; el de DESPENSA pasó de colgar en la entrada (tapaba la cámara) a la pared del fondo; el camino de semillas bajó de 12 a 6, más chicas. Pendiente para el final: bajones de FPS en laptop media-baja, sobre todo en Río seco.
- **Los 22 modelos y las termitas de Chat (PR 44), ya en `claude/superficie` y en Studio, probados en Play el 25 dic.** Cambian `Bosque` y `Moldes`. Puente de Río seco de 17 a 21 studs: 592 recorridos con cuatro tamaños (derecho, en diagonal, por abajo y por las orillas), nadie se queda atorado; no hubo que mover el terreno. Lirios de Pantano: 448 cruces sin fallas. Caídas al azar sobre los modelos nuevos de Sabana, Picnic, Desierto y Tocón: nadie atorado. Las dos termitas caminan, muerden y mueven las mandíbulas. Detalle: una mata de pasto se asoma por la orilla del puente ancho. Falta verlo en un celular real.
- **Pasada en Play del 25 dic (una persona, Studio igual al repo, sin guardar ni publicar).** Mapas: Río seco, Desierto, Picnic, Claro del tocón, Pantano y Sabana; el clásico no, porque yona pidió no probarlo.
  - Caminos, rampas y nidos con las cuatro castas, usando cuerpos de prueba. Arreglado: en Río seco las grandes se atoraban al entrar chueco a los puentes; en Pantano las chicas se atoraban en la orilla y la muesca de los lirios. Repetido con el arreglo: 304 y 480 recorridos sin atorarse. El cauce de Río seco ya no deja salir por las orillas (360 cuerpos). En el sándwich de Picnic, dos de las más chicas no subieron desde dos ángulos; lo rodean.
  - Luz de día y de noche, cuevas y letreros se ven bien; 60 FPS en esta computadora. Las capturas de Studio no enseñan los letreros con `AlwaysOnTop`: no es error del juego.
  - Bien: termitas, 15 hormigas con sus habilidades en Soldado, Major y Supermajor (zona de pruebas), curarse, evolucionar, bordes rojos, fichas KILL y ASSIST, las dos pantallas al morir, abrir el túnel, "CAVAN AQUÍ", Sacrificio y ronda nueva con el tapón puesto, matar a la reina y la partida que sigue. iPhone 7 y iPad en el emulador.
  - Falta: celular real, dos o más personas, y el guardado (Studio no tiene permiso; se ve publicado).
- **Arreglos de la revisión del 25 dic (mapas nuevos), ya en Studio y probados en Play.** Cambian `Mundo`, `Laboratorio`, `Cliente`, `Config` y `Tutorial`. Río seco: por el cauce se podía salir por debajo de la pared invisible, en las dos puntas; ahora la pared baja hasta el fondo. Pantano y Sabana: encima de los lirios y de las piedras ya no se camina lento, solo en el agua. La marca "CAVAN AQUÍ" ya no sale en la zona de pruebas. La ayuda dice 3 segundos para curarse (leía 5) y, fuera del clásico, solo habla de los hongos azules. Una casilla de `ElegirMapa` de un mapa borrado ya no deja el juego esperando; de todos modos conviene quitar `TresClaros` y `TroncoCaido`. Mirar en Play: caminar por el cauce hasta las dos orillas, y cruzar el lirio grande sin salpicar.
- **Mapa "Picnic" rediseñado, ya junto en `claude/superficie` y en Studio, probado en Play (ver "Pasada en Play del 25 dic").** Mismo tamaño, cueva y túneles. Mantel en rombo con cuadros parejos, canasta de un lado y media sandía del otro, túnel de sandía y túnel de queso con las mismas medidas, fondo de parque. Cambian `Picnic`, `Bosque` (piezas nuevas), `Horizonte` y `Cielo` (cliente) y unas líneas de `Mundo` que solo aplican a Picnic; los otros 8 mapas salen idénticos. Sin casillas nuevas. Mirar: los dos túneles en Supermajor con la cámara, subir al sándwich, que las rivales se distingan sobre los cuadros rojos, luz de día y de noche y fluidez en celular (unas 23,370 piezas; antes 23,800). La entrada a la cueva tiene la misma forma de siempre, pero el bloque de hasta arriba va con los colores del mantel; paredes y rampa siguen de tierra (pedido de yona; el mantel levantado no le gustó y se quitó). Las migajas que caen son idea de yona para después: no están programadas.
- **Cuevas de araña y hormigueros, ya junto en `claude/superficie` y en Studio, probado en Play (ver "Pasada en Play del 25 dic").** Lo pidió yona: rampa que termine bien, cueva distinta en cada mapa con paso para rodear a la araña, mismo hormiguero con la tierra de cada mapa, y que se entienda cuál es la despensa y por dónde cavan. Cambian `Config`, `Mundo`, `Cuevas`, `Nidos`, `Tierra`, `Servidor`, `Cliente` y los 8 archivos de `Mapas`. Mirar en Play: el pie de la rampa subiendo y bajando con las cuatro castas; si se logra rodear a la araña sin despertarla; cámara en los pasillos; que los letreros DESPENSA y TÚNEL se lean de frente; la marca "CAVAN AQUÍ" (solo la ve la colonia atacada, se quita 5 s después de la última mordida); el sacrificio de la Cephalotes debajo del letrero TÚNEL; brillo de las cuevas y fluidez en celular. Segunda vuelta (yona): caminos más amplios, Picnic sin vallas, Pantano con un cuarto del agua (dos medias lunas) y Río seco con una capita que no frena. Tercera vuelta: las formas distintas de la primera, con los caminos amplios de la segunda. Falta ver si la pelea con la araña se siente cómoda en Supermajor.
- **Mapa "Río seco" (`RioSeco`) rediseñado, ya junto en `claude/superficie` y en Studio, probado en Play (ver "Pasada en Play del 25 dic").** El cauce cruza de lado a lado, en S: de la orilla al fondo hay unos 10 studs en el centro y unos 13 hacia los lados; para que cupiera, el techo de la cueva de la araña de este mapa bajó (`CUEVA.techo`), y en lo más delgado quedan 3 studs de tierra. De un lado hay una presa de castor con el agua detrás; del otro el cauce sigue vacío. Dos puentes de tres troncos redondos amarrados pasan por arriba, uno por cada lado, y se puede ir por debajo. Cambian `RioSeco`, `Bosque` (piezas nuevas), `Horizonte` (cliente), y unas líneas de `Config`, `Mundo` y `Cuevas` (el techo, y que la pintura de la cueva no asome en el suelo); los demás mapas salen idénticos. No hay casillas nuevas. Mirar: bajar y subir el cauce y cruzar los puentes con las cuatro castas (por arriba y por debajo, con la cámara), los dos charcos, la luz de día y de noche y la fluidez en celular (unas 29,000 piezas; Pantano, 27,900). Que el río se inunde a media partida es idea de yona, en discusión: no está programado.
- **Mapa nuevo "Sabana" (`Sabana`), ya junto en `claude/superficie` y en Studio, probado en Play (ver "Pasada en Play del 25 dic").** Termitero enorme en un lado, tronco seco y rocas en el otro, charco bajo en medio. No hay escarabajos: salen termitas del termitero (`TERMITAS`, `TERMITAS_SOLDADO` y `NACEN`, ver `src/mapas/LEEME.md`) y caminan a su lugar, con la misma vida, daño, ADN y tiempo de regreso que los escarabajos. Mirar: que las termitas salgan de las bocas sin atorarse y regresen al morir, que se defiendan en el camino, los lados (las dos colonias a la misma distancia del termitero), la luz de día y de noche, la cueva y la fluidez en celular (unas 24,600 piezas; Desierto, 23,500, y Pantano, 27,900).
- **Mapa nuevo "Pantano" (`Pantano`), ya junto en `claude/superficie` y en Studio, probado en Play (ver "Pasada en Play del 25 dic").** yona no ha visto la última versión del lirio grande del centro. Mirar: luz y neblina, que las cuatro castas suban y bajen del lirio (sobre todo por la muesca) y fluidez en celular (unas 27,900 piezas; Desierto, 23,500).
- **Mapa nuevo "Claro del tocón" (`Tocon`), ya junto en `claude/superficie` y en Studio, probado en Play (ver "Pasada en Play del 25 dic"):** archivos `src/mapas/Tocon.lua`, `Bosque.lua` (piezas nuevas), `Cuevas.lua` (estilo `micelio`), y una línea en `Config`, `Mundo` y `Cielo`. Fuera de Studio: las cuatro castas recorren los tres caminos y trepan el tocón. Está rajado a la mitad (lo pidió yona, para ver de frente). Mirar en Play: subir por las raíces, cruzar la rajada, la luz de la cueva y los FPS.
- Tus estados (quemadura, ácido...) junto a tu vida: 56 px en compu y tablet y 42 en celular (antes 28). Con la pantalla parada van arriba de EVOLUCIONAR. Falta en Play.
- Asistencias: misma ficha que la KILL, con pinzas y ASSIST, para quien la mordió en los últimos 15 s y no la remató. Solo hormigas rivales. Falta en Play con dos personas, o con un bot que remate.
- Arreglos de su prueba con amigos (25 dic): las más chicas que una Obrera normal pesan lo mismo que ella (la Cargadora patinaba 6 studs al frenar, ahora 2); se rellenó el hueco entre el borde invisible y la pared de las rampas, donde quedaban las aventadas (probado en Play con cuerpos de prueba, falta con personas); el ADN no se guarda al salir y volver, ya era así y `ronda.lua` lo cuida.
- Escarabajos para Obreras, tentativo: normal 55 de vida y 5 de daño (antes 110 y 11); acorazado 75 y 6 (antes 200 y 14). El ADN que dan no cambió.
- Curación más rápida, tentativa: en el nido 20 % de la vida por segundo (antes 13 %) y afuera 5 % (antes 2 %), tras 3 s sin golpes. Partidas de 8 contra 8 con bots (antes 10). El cupo del servidor en Roblox debe ser 16: se cambia en la configuración del lugar, no en el código.
- Evolucionar cura solo una parte (`Config.CURA_EVOLUCION`), también a las bots. Pantalla roja más fuerte desde la mitad de la vida. Corona y ATACA/DEFIENDE en el letrero de cada nido, ya no sobre la reina. Botones de celular más separados. Falta en Play.
- Barras de vida y ADN (anchas, mismo tamaño, todo escrito adentro) y botones de celular con dibujo y palabra (`Botones.lua`): están en Studio, vistos solo en Edit con una maqueta de las mismas medidas. Falta en Play: ganar ADN, evolucionar, espera de habilidades, tablet y pantallas muy bajitas.
- Aviso de KILL (`AvisoKill.lua`): está en Studio y se vio en Edit (compu y iPhone 7 con botones de muestra); falta matar a una rival en Play. Sin sonido: se decide después.
- **Pasada en Play del 24 dic con el emulador (mapa de siempre, una persona), Studio igual al repo, sin guardar ni publicar:** celular bajito (iPhone 7) completo; iPhone 16 Pro y iPad solo entrada corta. Bien: elegir, EVOLUCIONAR (funciona al tocarlo), avisos largos, ayuda, menú de mapas, las dos pantallas al morir, premios y ganar con poca vida sin rojo. Bien también: Lasius invisible y hormiga marcada quedan sin estados al morir, no se evoluciona en los premios, la bot legionaria muerde a la reina sin querer marcarla. El aviso falso de la tortuga al empezar ronda no salió, pero no se probó con un tapón de verdad puesto: solo que `Died` no suena al borrar un cuerpo vivo. El guardado no se puede probar en Studio sin permiso de API; hay que verlo publicado (almacén `Progreso`). Falta: celular real, dos personas, FPS, recorrer la ayuda con el dedo y la barra de recurso arriba de EVOLUCIONAR.

- **Interfaz en celular** (`Cliente`, `Tutorial`, `SelectorMapa`, `Equipo`, `Renacer`, `Final`): EVOLUCIONAR va pegado arriba de la barra de ADN y tapa el nombre de la casta mientras se puede usar; los avisos largos bajan de renglón; "?" en la esquina y MAPA debajo; la ayuda se recorre con el dedo; el menú de mapas va en dos columnas; elegir y morir caben en pantallas muy bajitas. Visto en el emulador de Studio, no en un celular real. En computadora con ventana normal no cambia. Mirar: recorrer la ayuda con el dedo, tocar EVOLUCIONAR peleando y la barra de recurso (Atta, Mielera) arriba de EVOLUCIONAR.

- **Una pasada en Play (Tres claros, una persona en computadora), después de juntar los PR 40 a 43:** bien las dos pantallas al entrar (la de casta al entrar ya se quitó después) y al morir, los candados, el botón de regresar, renacer cobrando ADN, las barras, y que el rojo se apague al acabar la partida con poca vida (fue una derrota; ganar usa el mismo código). Falta: celular, dos personas, FPS y los otros mapas en Play. Después de esa pasada se agrandaron los dibujos de las castas, y eso no se ha visto en Play. En Tres claros las dos obreras en seda parecen quedar tapadas por un pilar; no se cambió.

- **PR 40 a 43 de Chat, ya juntos:** barras de vida y ADN animadas, golpes con retroceso y cuevas más oscuras (40); araña nueva y dos obreras atrapadas en seda (41); texturas por mapa (42); nueve objetos rediseñados (43). Dos arreglos nuestros: las patas de las costillas se corrieron 1.2 porque tapaban a la Supermajor en dos rutas de Desierto, y los bordes rojos (`VidaBaja`) se apagan al acabar la partida y no regresan prendidos después de los premios. En celular ya no sale de dónde vino el ADN, solo cuánto.

- **Elegir en dos pantallas** (`ElegirHormiga`, `Equipo`, `Renacer`, `Servidor`): solo al morir, primero especie y luego casta, con botón para regresar. Las castas que el ADN no alcanza salen con candado y precio. Al entrar al juego nada más se escoge especie y se nace Obrera: yona pidió quitar ahí la de casta porque nunca hay ADN. El dibujo de las cuatro castas es la misma figura en distinto tamaño. Mirar que quepa en celular.

- **Ya en Studio (24 dic), sin guardar ni publicar:** hojas de la espalda de la Atta al 75 % de transparencia para quien la juega y 55 % para sus aliadas; las rivales las ven normales. Archivos: `src/lab/LabCliente.lua` y `src/lab/especies/Atta.lua` (van juntos). Falta verlo con dos personas.
- **Sin hormiga al empezar la partida siguiente: arreglado y probado en Studio con una persona** (24 dic), sin guardar ni publicar. La hormiga sí nacía; la cámara se quedaba con la anterior, ya borrada, junto a la reina enemiga, porque Roblox no la cambia si la nueva nace con la cámara en `Scriptable` (pantalla de premios). `Final.lua` ahora se la pasa. Además, si truena una parte de `nuevaRonda` queda un `warn` ("Ronda N: falló ...") y la partida sigue. Falta con dos personas reales y con un tapón de Sacrificio puesto.
- **Luz y niebla por mapa (PR 39 de Chat), ya junto**, con un arreglo: el rayo de sol sí se apaga de noche. Solo cambia `Cielo.lua`; quita la `Atmosphere` y usa `Fog*`. Mirar la boca de la cueva y del nido desde adentro, la salida, y si los colores de afuera quedaron apagados (la viveza bajó de 0.14 a 0.064 y yona los quería más vivos).
- Los seis modelos del PR 38 de Chat, ya juntados: Camponotus, Cephalotes, Colobopsis, Eciton, Formica y Oecophylla. Mirar las grietas sobre el disco nuevo de la Tortuga y la boquilla de la Formica.
- Legionaria: marca con 11 studs libres entre los dos cuerpos. Tejedora: tiro más rápido, ancho y lejano, con hilo grueso y madeja. Falta verlas; vigilar si la Tejedora queda muy fuerte.
- Sacrificio: la Tortuga se queda plantada con el escudo cerrado y una pared invisible tapa las rendijas (cerca del 20 % del hueco). Mirar que se vea bien metida entre las rocas, que las rivales la alcancen a morder y que al cancelar salga sin atorarse.
- Túnel de la araña: Major 66 s y Supermajor 71 s cavando solas (antes 92 y 129). Es tentativo.
- Celular real y varias personas a la vez.
- El brillo de la Bala y la Lasius invisible, vistos desde la pantalla de otra persona.
- Una bot Legionaria usando su habilidad.
- La Tortuga Supermajor tapada empujó menos de lo escrito (2.2 studs contra 5.5) con un muñeco; no se sabe la causa.

- **Errores con varias personas (25 dic), ver con dos o más:** alguien se sale peleando; dos piden a la vez el último lugar de una especie (a quien llega tarde le avisa y regresa a escoger); aturdir a la tortuga mientras hace el Sacrificio (ahora se cancela); una bot que cae al vacío se repone. Cambian `Servidor`, `Sacrificio`, `ElegirHormiga`, `Renacer` y `Final`.

## Decidido por la persona

- **15 hormigas**, abiertas desde el inicio, máximo 3 iguales por colonia. La obrera no tiene habilidad y mejora por casta. Las demás de la zona de pruebas no están en el juego, pero no se borran.
- Partidas de 15 min. En celular, solo horizontal. Los mapas **no** se turnan: solo el botón MAPA.
- Supermajor cuesta 16 de ADN en total, matar una Obrera da 0.75 y al morir regresa 25 %.
- **Cabezona:** embiste derecho como toro, sin girar, pega a una y ahí se detiene; 28 / 38 / 49; aturde 0.8 s a las de su tamaño o menores.
- **Carebara:** no moverle nada. Piensa sacarla, pero todavía no.
- **Tortuga tapada:** un tercio de mordida a todas las de enfrente y las recorre 2 o 3 pasos, sin mover las mandíbulas.
- **Pegan en área al morder** solo Odontomachus, Legionaria y la Tortuga tapada.
- **Legionaria:** no recupera la habilidad si muere la marcada.
- **Lasius:** invisible, recorre lo que salta la Odontomachus. El pulgón va en el segundo botón.
- **Formica** y **Tejedora** apuntan con la cámara.
- Rivales en naranja y aliadas en azul (`Config.MARCAS`): no usar esos colores en adornos.
- Luz: colores más vivos y cuevas un poco apagadas. **No** quiere el sol más marcado.
- Muerte de la reina: cinemática con piano grave, una sola vez y completo.
- Los 25 dibujitos de estado están aprobados: no cambiarlos.
- Las hormigas muertas no chocan.

## Lo que dijo al probar (24 dic, noche)

- **Mielera:** su habilidad no le gusta del todo y la está pensando. No tocarla.
- **Formica:** la siente algo rota, pero todavía no la prueba con gente. No tocarla.
- **Luz:** Chat la arregló en el PR 39, con 12 fotos de Tres claros y Desierto (fuera del repo, en `AntWars para enseñar/iluminacion`).

## Retro de su hermana, 11 años (24 dic)

- Lo que más le gustó: las hormigas, sus poderes y llegar a Supermajor ("ahora soy súper pro").
- No leyó nada. Al inicio no entendía qué hacer, sintió que eran muchas hormigas y no sabía qué hacía cada una.
- De Obrera la mataban muy rápido y no entendía que es la más débil.
- Algunas habilidades se le hicieron lentas para recargar; yona lo toma con reserva hasta balancear.
- **Pedido por yona para el final, antes de publicar:** una mini pantalla de tutorial cada vez que alguien entra. No es un tutorial jugable. No hacerla todavía.

## Propuesto, sin respuesta: no hacerlo sin permiso

- Habilidades contra la reina al 50 % (hoy 30 %) con la reina en 2250 de vida.
- Desbloqueos, misiones diarias, votación de mapas, más mapas, agrandar Río seco.
- Música de alarma cuando atacan a la reina. No le gustaron los audios de Roblox que oyó, ni el latido; quiere que se sienta alarma y que la reina suene a insecto.
- Archivar la experiencia sobrante de pruebas.

## A vigilar cuando juegue

- Formica floja en equipo y fuerte en campo abierto; Tortuga muy fuerte de frente.
- Mielera floja sola y buena en equipo.
- De los mapas, preguntarle: ¿tamaño correcto?, ¿dan ganas de ir a los lados?, ¿pierde de vista a la gente?
