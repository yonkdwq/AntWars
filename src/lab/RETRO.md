# Retro de las especies (zona de pruebas)

Lo que dijo la persona dueña al probarlas. Lo de **Trece aprobadas** ya está programado en la zona de pruebas, y falta que lo pruebe en Studio. **Lo demás no está aprobado para programar:** primero se discute especie por especie. No se borra ninguna hormiga.

## Reglas para todas (23 dic 2026)

- Una sola habilidad por hormiga. Dos es demasiado; hay que simplificar. (El cómo se discute.)
- Nada automático: que picar el botón no haga que la hormiga corra sola a hacer su habilidad.
- Que se entienda qué hace con solo verla.
- Que no aparezcan cosas de la nada (hojas, hormiguitas).
- Cuidado con repetir "agarrar a alguien": ya hay muchas así.

- La obrera no tiene habilidad. Cada casta cambia la misma habilidad.
- Los aventones, moderados. Aventar a varias a la vez está roto.

## Patas, tamaños y aguijones (28 dic 2026)

- yona: las patas se veían "muy, muy delgaditas" y los tamaños disparejos. Patas 1.4 veces más gruesas, sin más piezas.
- Tres tamaños que escogió yona, contra las de su misma casta. Chicas: Solenopsis, Lasius y, desde el 29 dic, la Mielera (de mediana se veía enorme). Grandes: Camponotus, Paraponera, Atta, Cephalotes, Carebara y la Pheidole de Soldado en adelante. Medianas: las demás y la Pheidole obrera.
- Ser chica no da ventaja: la zona de golpe se queda como la de una mediana (lo pidió yona).
- El aguijón de la Solenopsis y el de la Bala regresan al curvo de antes. La púa recta no le gustó: no volver a ponerla.

## Patas rediseñadas (29 dic 2026, en prueba)

- yona: engrosarlas no bastó, son "muy rectas solamente". Le gustan las de la Tortuga y la Tejedora (tres partes, con pie): no tocarlas. Odontomachus, un retoque.
- Cabezona robusta y corta, Bala fuerte (sin espinas en las patas: a yona no le gustaron), Mielera larga y fina: vio la foto y dijo "subelas". Después las otras diez: Carebara y Camponotus robustas, Atta de grande (muslo gordo, más imponente; sin espinas en las patas, a yona no le gustaron), Legionaria larga y fina, Solenopsis, Lasius, Explosiva y Espinosa compactas, y un retoque a Odontomachus y Formica.

## Diez hormigas (30 dic 2026, pedido por yona, falta que las juegue)

yona pidió los cambios, vio la tabla completa y contestó "Ok, vas. Haz todo eso". Los números son nuestros, salvo donde dice yona.

| Hormiga | Antes | Ahora |
|---|---|---|
| Atta, sombrilla | Tapaba golpes de frente y azotaba al acabar | Ya no tapa (yona). 3 rayitas de 0.8 s; se azota picando otra vez o mordiendo (yona). Pega 1 / 1.5 / 2.5 / 4 mordidas con 0, 1, 2 o 3 rayitas; a los 4.5 s azota sola. Hoja 20 % más grande |
| Atta, hojas | Una cada 12 s | Una cada 9 s |
| Atta, huerto | No se sabía de quién era | Verde si es de tu equipo, rojo si no (yona). Nunca curó a las rivales: aplastan la comida, y ahora se nota |
| Mielera | Lanzaba la gota | Círculo de 12 studs que la sigue 4 s y cura 24 / 28 / 30 a las aliadas; a ella la mitad. La gota se le ve en la boca (yona) |
| Tortuga cerrada | 1/3 de mordida | 2/3, y en 12 studs sus aliadas reciben 30 % menos daño. A ella no le suma. Si se siente pesada, bajar primero la mordida |
| Lasius | Gota sin aviso; se recogía a 5.5 studs por escala | Rayita color miel sobre el pulgón (yona); se recoge a 8 por escala |
| Carpintera | Salto de 6; 9 clics, cuentan 3 por segundo | Salto de 8; 12 clics, cuentan 5 por segundo. Medido en Play: a 5 clics por segundo, 2.5 s; a 8, 2.3 s; a 3, 4.2 s. Las bots tardan lo mismo que antes |
| Legionaria | 20 % velocidad, 15 % daño | 25 % y 20 % |
| Cabezona | Aturdía a las de su tamaño o menores | Aturde 0.8 s a cualquiera (yona) |
| Espinosa | Rodando recibía todo | Rodando recibe la mitad |
| Bala | Carga en la barra de arriba | Barra al centro, abajo de tu hormiga (yona) |

Simulado con bots, veces que gana de cada 100, sola y en equipo de tres (el azar mueve unos 6 puntos). "Antes" es el commit 7d821bb.

| Hormiga | Antes | Ahora |
|---|---|---|
| Atta | 56 y 56 | 65 y 58 |
| Tortuga | 27 y 37 | 57 y 48 |
| Mielera | 18 y 48 | 16 y 43 |
| Legionaria | 40 y 56 | 40 y 57 |
| Lasius | 15 y 34 | 11 y 31 (igual, dentro del azar) |
| Espinosa | sin medir igual | 42 y 36 |

**Segunda vuelta, solo las de apoyo (30 dic, noche).** Esto manda sobre las tablas de arriba:

| | Antes | Ahora | Sola y en equipo, simulado |
|---|---|---|---|
| Atta, hoja | Rayitas de 0.8 s, azota sola a los 4.5 | 1.2 s y 5.5 (yona: "se carga MUY rápido") | 36 y 44 (con 1 s: 57 y 51) |
| Atta, huerto | Curaba la comida, 11 / 14 cada bolita | Cura el hongo, 4 / 5 por segundo a cada aliada adentro; la comida es adorno y ya no se aplasta (yona) | |
| Mielera | 24 / 28 / 30 en 12 studs | 30 / 36 / 42 en 14 studs (yona: que cure más y llegue un poquito más lejos) | 28 y 61 |
| Pastora | Gota de 24 / 32 / 42 | 20 / 22 / 25 % de la vida completa de quien la toma (idea de yona) | 10 y 32 (igual) |

- El hojazo de 2 / 3 / 3.5 que sugirió yona ganaba 39 y 50 esperando las tres rayitas, y 53 y 50 soltando a la primera: no convenía esperar. Por eso la última pega 4. Si la Atta se siente pasada, con 1.25 / 2 / 3 gana 43 y 53.
- Si la Mielera se cura completo ganaba 64 y 67, y 89 sola de Supermajor: por eso la mitad.
- La bot de la Atta azotaba al aire porque se abría a buscar la espalda; ahora se queda viendo a su blanco mientras baja la hoja.
- Los círculos que siguen a una hormiga grande quedaban enterrados en el piso (también el de la Crematogaster): corregido en `LabCliente`.

## Tiros en las rampas y pulgón (29 dic 2026)

- Los tiros (Formica, Tejedora) siguen la inclinación del piso: `A.alPiso`. yona lo prefirió a apuntar arriba y abajo con la cámara. Solo cuenta el piso inclinado que trae debajo; sobre cubos salen planos.
- Lasius: al evolucionar, el pulgón puesto se queda en su lugar y solo crece (`alCrecer`). Conserva su gota y las mordidas que ya le dieron.

## Trece aprobadas (programadas el 23 dic 2026, por probar)

"Pedido" es lo que dijo la persona dueña. "Tentativo" lo propuso Claude y se ajusta al probar.

| Hormiga | Pedido | Tentativo |
|---|---|---|
| Fuego (Solenopsis) | Un piquete, recarga y vuelve a picar en cadena | Hasta 3 sobre la misma, recarga 4 s, ventana 6 s |
| Explosiva (Colobopsis) | Explotar no siempre mata; más grande, más radio y más charco | Con 10 mordidas atinadas el abdomen se rehace, de casi nada a entero y de menos a más (24 dic, yona), y vuelve a explotar (yona, 23 dic; antes era una vez por vida); corre 20 % más mientras se infla. Mientras, quien la controla (y nadie más) ve en el piso hasta dónde va a llegar (24 dic, yona). Queda con 20 % de vida y lenta 2 s (antes 4 y 1.33; 23 dic yona lo subió a 2) |
| Espinosa (Polyrhachis) | Rodar sin frenarse con hormigas (como Wrecking Ball). 23 dic: va bien, pero las vueltas se sentían artificiales; después, que siguen algo extrañas y que se imagine como una esfera | 4.5 s y siempre arranque gradual, 1.2 s para agarrar vuelo (24 dic, yona; antes 3 s y se escogía); chocar con un muro solo la para, sin castigo; gira lo que avanza y sobre su centro, se recarga en la curva y al pedirle ir para atrás frena hasta la mitad y da la vuelta cerrada |
| Cabezona (Pheidole) | Si falla, se queda aturdida. 23 dic: no pegaba de frente y se quedaba corta | Avanza 7 por escala (antes 4) y mide de cuerpo a cuerpo (`A.topa`); al fallar queda parada a 90 grados con la cabeza en el piso, 1.5 s (`ATURDE`). Animación rehecha de corrido (se veía cortada): cabezazo, impacto o clavada, levanta |
| Odontomachus | Saltito a donde miras; avienta a una; si falla recarga antes | Brinco de 34 / 38 / 42 studs en 0.7 s (antes 17 / 19 / 21; 23 dic yona lo pidió mucho más largo); recarga 9 s o 7 s (antes 6 y 4: 23 dic yona la pidió más lenta); daño extra contra muro en Supermajor |
| Formica | Chorro recto, buen alcance, muerde flojo y poca vida | 54 studs (24 dic, yona lo sintió corto; antes 42 y 30); 24 dic, balance: 36, 48 o 62 cada 3.5 s (antes 24, 28 o 33 cada 5) y se frena menos al tirar (35 %, antes 70) |
| Bala (Paraponera) | Cargar la mandíbula y a carga llena picar 1, 2 o 3 veces | 1.5 s de carga, aguanta 2 s |
| Cephalotes | Le gustó la puerta, dudó de la embestida. 23 dic: puerta más larga, que se abra cuando quieras y que se rompa con 400 de daño en Supermajor | Solo puerta, sin embestida. Hasta 6, 8 o 10 s (antes 3, 4 o 5); se abre con el mismo botón; aguanta 180, 290 o 400 de daño de frente (Soldado y Major los propuso Claude); espera 12 s para volver a cerrarla (antes 8) y se le ven grietas al 75, 50 y 25 % |
| Camponotus | Agarra alzando la cabeza, máximo por casta, se puede mover | 3 s o 6 clics (26 dic: yona pidió menos de 10, el 6 lo pusimos nosotros; antes 12; al inicio 2 s u 8), aprieta 2, 3 o 4 de vida por segundo y camina 10 % más lento (antes 20: 24 dic, yona) |
| Tejedora (Oecophylla) | Seda que solo frena, sin paralizar (23 dic; antes pegaba al piso) | 50 % por 2, 2.5 o 3 s, sin clics. Alcance 38 studs (24 dic, yona lo sintió corto; antes 28 y 20). Una segunda seda antes de 4 s libre frena 25 % |
| Legionaria (Eciton) | Marcar presa (24 dic, yona; antes aceleraba a 2, 3 o 4 aliadas): muerde con los garfios y la presa queda marcada 3, 4 o 5 s; ella y sus aliadas corren 20 % más solo hacia ella. Recarga 10 s si atina, 5 si falla. Sin daño extra y sin acumularse | La mordida que marca pega 1.25 veces la normal: 25, 37 o 56 (24 dic: yona pidió más, el número salió del balance). Una presa ya marcada no se puede volver a marcar hasta que se le quite, y eso cuenta como falla. A la reina no se le marca |
| Lasius | Un pulgón que las enemigas pueden matar, no en la sala de la reina. 23 dic: con el pulgón en la boca no muerde hasta dejarlo, sin mensaje; con el mismo botón lo pone y, si está junto a él, lo recoge con su gota y mordidas. En el suelo, tras 20 s sin ataques, se cura una mordida cada 5 s; en la boca la cuenta se pausa | Aguanta 2, 3 o 4 mordidas, y las de lado de la Supermajor no cuentan. 24 dic, pedido por yona: una sola gota a la vez y cura más, sobre todo en Soldado. Tentativo: 24 / 32 / 42 (antes 16 / 20 / 26); simulado, gana cerca de la mitad |
| Mielera (Myrmecocystus) | Se achica el gáster y saca la bolita; otra la pica para curarse | Guarda 1, 2 o 3 gotas |

De la de lodo y la plateada del Sahara le gustan los diseños, no las habilidades: quiere aprovecharlos después.

## Balance (yona, 23 dic: "que sea balanceado pero que siga siendo padre ocupar una hormiga antes que otra")

Números tentativos, sacados de una simulación; falta jugarlos. Para moverlos: `vida` y `dano` están en la línea `stats` de cada especie (1 = la hormiga normal) y lo de la habilidad en las constantes de arriba de su archivo.

| Hormiga | Vida, antes y ahora | Mordida, antes y ahora | Lo que solo ella hace bien |
|---|---|---|---|
| Fuego | 0.88, igual | 0.85, igual | Cadena de piquetes sobre una sola |
| Explosiva | 1.22 → 0.95 | 1 → 0.86 | Daño a todo un grupo. La Soldado lleva 190 de vida y 21 de mordida (`formas`): no tiene cabeza de tapón |
| Espinosa | 1.06, igual | 0.84 → 0.86 | Cruzar una pelea rodando |
| Cabezona | 1.08 → 1.04 | 1.02 → 0.92 | Pegar fuerte de frente |
| Odontomachus | 0.95 → 0.92 | 1.08 → 1 | Entrar y salir de un brinco |
| Bala | 1.22 → 1.05 | 1.2 → 1.05 | El golpe cargado |
| Formica | 0.72 → 0.92 | 0.65, igual | Pegar de lejos |
| Cephalotes | 1.25 → 1.22 | 0.78 → 0.74 | La que más aguanta, y tapa el paso |
| Camponotus | 1.3 → 1.2 | 0.85 → 0.82 | Llevarse a una rival |
| Tejedora | 0.92 → 0.96 | 0.94 → 1.04 | Alcanzar a la que huye |
| Legionaria | 0.85 → 0.98 | 0.84 → 0.98 | Que todo el equipo alcance a una |
| Lasius | 0.68 → 0.95 | 0.68 → 0.8 | Un punto de cura fijo |
| Mielera | 1.02 → 1.04 | 0.7 → 0.84 | La cura más fuerte de un jalón |
| Atta | 0.98 → 1.1 | 0.68 → 0.94 | Cubrir a las de atrás. Nace con 1 hoja; cada aliada solo puede estar cubierta 3.5 s de cada 10 |
| Carebara | 1.18 → 1.12 | 1.02 → 0.88 | Pelear acompañada |

## Una por una (primera tanda)

| Hormiga | Veredicto | Qué dijo |
|---|---|---|
| Cortadora de hojas (Atta) | Idea sí, ejecución no | La hoja sale de la nada. Que recoja hojas que estén en el suelo. 23 dic, después de jugar: fue la que más le gustó. Acordado: trae hasta 3 hojas en la espalda, sale una cada 12 s, la sombrilla gasta 1 y el jardín 2, 4 s entre sombrillas; ya no junta pedacitos al morder |
| Argentina (Linepithema) | Idea sí, no se entiende | No le queda claro qué hace la carretera de olor. No le gusta que salgan hormiguitas |
| Matabele (Megaponera) | Idea sí, ejecución no | Cargar aliadas o presas está bien; aventarse sola y tan automático, no |
| Mielera (Myrmecocystus) | Idea sí, ejecución no | Quiere: picas el botón, se le achica el gáster y saca una bolita de miel en la boca; otra hormiga la pica para curarse |
| Loca (Nylanderia) | No se entendió | Ninguna de sus habilidades |
| De lodo (Basiceros) | Descartada de momento | Se entiende, pero está muy OP. Quizá con algo visual que delate que se mueve. (Dictó "hormiga lobo") |
| Plateada del Sahara (Cataglyphis) | Muy OP | Parece teletransporte. El zigzag no se entiende |
| Saltadora de la India (Harpegnathos) | Le gusta | El salto que levanta a la presa está padre. El duelo de antenas sobra |
| Drácula (Mystrium) | Decente | Sin cambios pedidos |
| Trampa diminuta (Strumigenys) | Decente | Solo entendió "Levantar y picar"; la otra no. Duda porque ya hay muchas que agarran |

## Retro después de jugar (23 dic, 21:28)

Pedido por yona. Los números marcados con * son tentativos nuestros.

- Atta: carga 1 / 2 / 3 hojas (Soldado / Major / Supermajor), huerto cuesta 2 y sigue siendo desde Major, cuenta regresiva de la sombrilla, hueco de la nuca más chico sin taparlo.
- Rivales: mismo naranja, contorno más tenue; se aviva solo la que ya tienes al alcance. Pantalla roja gradual desde 60 % de vida* con todas.
- Explosiva: el círculo vuelve a ser de cubitos sueltos. Legionaria: el rastro dura 6 s*. Bala: aguanta llena 4 s*, mismo daño.
- Formica: quema 2 / 2.5 / 3 s, mismo daño por segundo. Espinosa: un poco más de lomo.
- Pheidole: si atina corre 20 % más por 1 s; si falla deja un hoyito con terrones (antes un asterisco); las grietas en la presa ya no son blancas.
- Tejedora: la seda son cubitos que llegan girando y se aprietan.
- Saltar no avanza más rápido que caminar.
- Nombres nuevos de habilidades y dibujitos de 7 x 7 cuadritos en lugar de emojis.
- Mapas: raíces y hojas enrolladas chocan completas, piezas que flotaban o parpadeaban, escarabajos fuera del agua y del centro.
- Todavía NO: hormigas muertas de adorno, mapas más abiertos, entradas de la araña, fondos, rayo de sol y agua.

## Teclas (23 dic)

Pedido por yona: morder con clic o Q, habilidad con E, la segunda con F, zafarse de la Camponotus saltando.
Tentativo nuestro: evolucionar pasó de E a T, el aguijón de la partida de Q a E, y los clics siguen zafando.

## Notas de la segunda tanda

Explosiva 10, espinosa 9, cabezona 9, Cephalotes 7 a 8, Odontomachus 7 (se le bugueaban las mandíbulas), Lasius 7, gigante sin reina 6 a 7, ojos gigantes 5, bulldog 5 (se parece a Odontomachus), africana 5, merodeadora 5, amazona 4, Messor 4, cornezuelo 2. Acróbata: no la entendió. Pogonomyrmex: le gusta la hormiga, no sus habilidades.

## Plan para beta testers (24 dic): los 8 pasos programados y probados en Studio (c1033ea)
Pedido por yona: 8 especies en la partida, máximo 3 iguales, 18 minutos, cuenta regresiva, bots con especie, sacrificio de la Cephalotes, HUD más limpio, mapas más abiertos, tapa de piedra y tierra en el túnel, desierto.
Tentativo nuestro: bots que acompañan (2 por persona), retroceden, comen y evolucionan; charco 20 % más lento; niebla de los mapas nuevos a 60 %; tierra del túnel 130; habilidades de bots a 70 %.
Pendiente chico: un bot de vez en cuando va y viene cerca de su nido o se encima con quien acompaña.
Sin probar: celular real, otra persona conectada, partida completa de 18 minutos.

## Cuevas distintas y reina frágil al final (24 dic)
Pedido por yona: que la cueva de la araña no sea siempre la misma, y que las reinas reciban más daño en los últimos 5 minutos.
Tentativo nuestro: clásico igual; Tres claros raíces, Río seco poza (frena 20 %), Tronco caído madera podrida, Desierto cristales y huesos, Picnic sobras. Reinas: el doble de daño (`Config.REINA_FINAL`), con un aviso y el reloj en rojo claro.
Sin probar en Studio todavía: la araña persiguiendo entre los arcos de raíces y dentro de la poza, y cuadros por segundo.
Hormigueros (pedido por yona: "afínalo tantito", mismo modelo): cama de hojas para la reina, vetas en las paredes, raíces que suben por la pared, despensa con más comida y una raíz que enmarca la entrada. Todo es adorno sin choque; plano, rutas y medidas iguales.

## Castas nuevas de Chat (24 dic)
Aprobadas por yona: diez especies con cuerpo distinto por casta (codex/castas-1, 2 y 3). Mielera y explosiva, como las hizo Chat. Legionaria: desde el PR 38, el modelo de Chat tal cual.

## Atta (24 dic)
Pedido por yona: sus hojas de la espalda le tapaban la vista (ahora solo ella las ve transparentes) y el hojazo se veía chico (la hoja crece al azotar y pega más lejos).
Tentativo nuestro: 55 % de transparencia, hoja 30 % más grande, alcance 20 % mayor. El daño es el mismo: 18 / 26 / 38.
Pedido por yona después: las hojas de la espalda más transparentes para quien la juega, y también para sus compañeras de colonia. Las rivales las ven normales.
Tentativo nuestro: 75 % para quien la juega (antes 55) y 55 % para las aliadas (antes normales). Solo cambia lo que se ve en cada pantalla. Sin probar en Studio.

## Puntería de tejedora y Formica (24 dic)
Pedido por yona: en la tejedora no se podía apuntar durante la animación y era muy difícil darle a algo en movimiento; en la Formica, poder corregir tantito mientras dispara.
Hecho: mientras preparan el tiro, el cuerpo gira hacia donde ve la cámara (`A.apuntar`; lo gira LabCliente). Solo personas: las bots disparan como antes.
Tentativo nuestro: tejedora prepara 0.3 s (antes 0.45), hilo a 110 (antes 85) y grosor 1.8 (antes 1.4). Formica suelta 4 partes en 0.4 s que suman lo mismo (36 / 48 / 62) y puede girar 110 grados por segundo; la quemadura se renueva, no se suma.
Simulado: tejedora de 48 a 62 % en duelos y 50 a 56 % en equipo. Formica, si la puntería mejora 20 %, 66 a 76 % en duelos a campo abierto y 34 a 36 % en equipo: vigilar los duelos; si molesta, bajar DANO.
Corregido tras probar en Studio: el tiro salía desviado porque el servidor ve el cuerpo con retraso. Ahora el aparato manda hacia dónde ve la cámara (`LabPide` "mira") y el tiro sale hacia ahí (`A.punteria`).

## Dibujitos y detalles (24 dic)
Aprobados por yona: los 25 dibujitos de 12 x 12 (`src/Dibujitos.lua`). El letrero mide 230 pixeles: caben 7.
Corregido: la casa de la araña quedaba 34 studs corrida en los mapas nuevos (se medía con el ancho del clásico); semillas de la despensa que se metían en la pared o flotaban; pinzas de la legionaria que tocaban el piso al atacar.

## Retro en celular y PC (24 dic): curarse y crecer más rápido
Pedido por yona: curarse aburría por lento, costaba juntar ADN y crecer, y las enemigas aguantaban muchas mordidas. Decidió: Supermajor sigue en 16 ADN, matar una Obrera da 0.75 y al morir regresa 25 %.
Tentativo nuestro:

| | Antes | Ahora |
|---|---|---|
| Curarse en el nido | 6 % por segundo, tras 5 s sin golpes | 13 %, tras 3 s (de 35 % a llena: 16 a 8 s) |
| Curarse afuera (personas) | 1 % por segundo | 2 % |
| Vida base por forma | 90 / 140 / 250 / 430 | 70 / 105 / 190 / 320 |
| Mordidas entre iguales | 7 / 7 / 9 / 10 | 6 / 6 / 7 / 7 |
| ADN por matar | 0.5 / 0.75 / 1 / 2 | 0.75 / 1.1 / 1.5 / 3 |
| ADN por mordida | 0.04 | 0.05 (ahora caben menos por pelea) |
| Daño de escarabajo, acorazado, araña y reina | 14 / 18 / 24 / 22 | 11 / 14 / 18 / 17 (igual de peligrosos con menos vida) |

Se bajó la vida y no se subió la mordida: así las habilidades valen más, no menos, y la reina, la araña y los bichos aguantan las mismas mordidas de siempre. La explosiva sigue en 10 mordidas.
Simulado: el orden de las especies casi no cambia. Sube la Formica Soldado (60 a 71 % en duelos) y baja la Explosiva Soldado (41 a 24 %): vigilarlas.

## Que se entienda la pelea (24 dic)
Pedido por yona: no sabía contra qué hormiga peleaba, con muchas juntas no se veía la explosión y pasaban cosas sin enterarse.
Hecho: letrero con especie y forma sobre las rivales más cercanas, también las bots (antes solo salía en personas); al morir dice qué hormiga te mató y con qué; la explosiva truena con destello, onda hasta donde pega y goterones que suben, y le mueve más la cámara a quien le toca.
Tentativo nuestro: letreros de las 5 rivales más cercanas (3 en celular) a menos de 45 studs; desde 6 hormigas cerca los efectos chicos bajan poco a poco hasta un tercio de los cubitos, menos los que pasan pegados a ti. Tope de 300 cubitos en celular.
Sin probar en Studio.

## Luz, textura y salida del nido (24 dic)
Pedido por yona: cuevas un poquito más apagadas, colores más vivos, tantita textura sin que explote todo, y que la salida vista desde adentro no parezca una pantalla lisa ni que al salir cargue todo de golpe. El sol más marcado NO le gusta: se queda como estaba.
Hecho: la sombra de afuera baja un poco (antes Ambient la tapaba), una sola niebla que se adelgaza bajo tierra y cambia con la altura de la cámara, sin telón. Números en `Config.CIELO`; materiales en `Config.TEXTURA`.

## Símbolos y ajuste de dos Soldados (24 dic)
Pedido por yona: los símbolos salen mucho y tapan la pantalla, al menos en celular. Los dibujos no cambiaron: ya estaban aprobados.
Tentativo nuestro: los tuyos van abajo, junto a tu vida (3, o 2 en celular). Sobre las demás sale solo el más importante, a la derecha de su barra y no encima, y solo de cerca (rivales 45 studs, aliadas 25; en celular 35 y 18, y 30 % más chico); la presa marcada se sigue viendo de lejos. Un estado que se renueva ya no parpadea. Menos cruces de curación y más chicas, números de daño más chicos y avisos que no se repiten.
Para compensar el cambio de vida, solo en Soldado: Formica 82 de vida (le tocaban 97) y Explosiva muerde 25 (antes 21).
Simulado, duelos y equipo: Formica 73 a 61 % y 29 a 28 %; Explosiva 23 a 41 % y 36 a 41 %.
Sin probar en Studio.

## Sentir el daño (24 dic)
Pedido por yona: la orilla roja un poquito más visible al recibir daño y con poca vida, y que la barra de vida no baje de golpe, que se sienta punzante.
Tentativo nuestro: la orilla empieza a 65 % de vida (antes 60) y es algo más fuerte (a 35 %, de 0.16 a 0.23), se enciende un momento con cada mordida y late despacio debajo de 30 %. En la barra, lo que perdiste se queda claro 0.35 s y luego se vacía, con un piquete y un temblorcito. Las quemaduras casi no la mueven.
Sin probar en Studio.

## Aguijón de la Solenopsis (24 dic)
Pedido por yona: parecía que traía una vela atrás. Era una barra clara, recta y con punta negra. Ahora es café oscuro, se afina y se curva hacia abajo. En reposo sigue asomando en Soldado, Major y Supermajor; al picar sale igual que antes.
Misma pasada, también pedido por yona: la bala traía la misma "vela" (mismo arreglo) y la Formica una corona clara en cruz en la boquilla del ácido; ahora la boquilla es del color del abdomen. Revisadas las demás con punta atrás: la legionaria ya la tiene oscura y la explosiva conserva su punta amarilla, que es del diseño.
Cabezona aturdida (yona: las estrellitas quedaban atrás de ella): giraban a una altura fija sobre el centro del cuerpo, y al clavarse ahí queda el abdomen. Ahora siguen la pieza de la cabeza.

## Embestida de la Cabezona (24 dic)
Pedido por yona: que se aviente como toro, sin poder girar, tan lejos como la Aplanadora; que se detenga en la primera que tope y la aturda 0.8 s si es de su tamaño o menor. Daño 28 / 38 / 49 (antes 32 / 45 / 60).
Tentativo nuestro: 45 studs en 1.2 s, 0.4 s agachada como aviso antes de salir, espera 10 s (antes 6), la bot la usa desde 30 studs. Conserva lo de antes: avienta, corre 20 % más por 1 s si atina, y si no le da a nadie se clava 1.5 s. A la reina le pega, pero no la mueve ni la aturde.
La que ya quedó aturdida, aventada o atrapada no se puede volver a controlar por 4 s (regla de todas).
Tras verla en Studio: agacha menos la cabeza mientras más grande es (la Supermajor corría sin pisar), se clava en cuanto se detiene y la bot corre lo mismo que una jugadora.
Simulado: duelos 51 a 55 % (antes 51 a 56) y equipo 46 a 50 % (antes 48 a 50).
Sin probar en Studio.

## Golpe con escudo de la Cephalotes (24 dic)
Pedido por yona: con el escudo puesto se veía el golpe pero no hacía daño. Ahora sí pega, con el mismo empujón hacia adelante y sin mover las mandíbulas.
Pedido por yona: que empuje poquito, unos 2 o 3 pasos, para que pueda ir avanzando.
Tentativo nuestro: empuja 3.5 / 4.3 / 5.5 studs (a las más grandes que ella, la mitad; a la reina y a los bichos nada) y ella da un pasito de hasta 2 / 2.6 / 3.3 al pegar. No gasta la inmunidad de control. Media mordida de su forma, con la espera normal de la mordida. No aturde ni excava mientras tapa. Bots, reina y bichos igual.
Simulado con un tercio: si le dan la vuelta (30 % de las mordidas por atrás), duelos de 12 a 18 % a 31 a 39 %; si todas le pegan de frente, 87 a 93 %.
Sin probar en Studio.

## Avisos de la Bala y la Atta (24 dic)
Pedido por yona: que el amarillo de la Bala sea progresivo, tenue mientras carga y mucho más visible a carga llena, que siga encendido y que lo vean todas; y que la Atta vaya echando la cabeza hacia atrás poco a poco durante todo el conteo de la hoja, hasta llegar a 0 y azotar.
Bala: antes solo brillaba un segundo al llenarse; ahora salen cubitos chicos y tenues que van aumentando durante la carga, y ya llena salen más, más grandes y opacos hasta que suelta o se cansa (4 s). Atta: la cabeza sube de 4 a 48 grados en los 3.5 s. Tiempos y daño, iguales.
Sin probar en Studio.

## Escudo grande de la Cephalotes (24 dic)
Modelo de Chat (PR 37): plato de 2.59 / 2.95 / 3.3 de ancho, plano, que queda vertical al cerrar. No cambia el casco con el que choca ni los números.

## Quién pega en área (24 dic)
Pedido por yona: solo Odontomachus, legionaria y la tortuga con el escudo puesto; las demás muerden a una sola, también de Supermajor. El chasquido de la Odontomachus le pega a todas las que queden dentro de la boca. Las habilidades que ya pegaban en área siguen igual, y la Cabezona a una.
Nuestro: Odontomachus y legionaria muerden en área solo de Supermajor, como antes, y a las demás les toca la mitad. En el chasquido, completo a la primera (la única que avienta) y la mitad a las otras. No se subió vida a nadie.
Simulado: una Supermajor sola contra 3 Soldados al azar ganaba 0 a 24 %; sin área gana 0 a 6 %, y Odontomachus y legionaria se quedan en 20 a 23 %. Contra 4 Soldados ya perdía antes. En equipo casi todas cambian 6 puntos o menos; suben Odontomachus (53 a 64 %), legionaria (57 a 68 %) y tortuga (42 a 49 %).
Sin probar en Studio.

## Rebalance de las 15 (24 dic)
Pedido por yona: volver a balancearlas porque bajamos la vida, sin que ninguna quede inservible. Vio que un chorro de Formica Supermajor mataba a una Obrera.
Todo tentativo nuestro. No se tocó lo que dictó yona ni la Carebara. En las habilidades va Soldado / Major / Supermajor.

| Hormiga | Qué cambia | Antes | Ahora |
|---|---|---|---|
| Formica | Ácido | 36 / 48 / 62 | 30 / 40 / 50 |
| Formica | Vida y mordida (Soldado: vida 82 a 98) | 0.92 y 0.65 | 1 y 0.8 |
| Bala | Aguijón | 34 / 46 / 62 | 30 / 40 / 54 |
| Bala | Cada punzada | 12 / 14 / 16 | 10 / 12 / 13 |
| Bala | Mordida cargada, casi llena | 34 / 46 / 62 | 30 / 40 / 54 |
| Bala | Vida | 1.05 | 1.08 |
| Camponotus | Vida y mordida (Soldado: vida 144) | 1.2 y 0.82 | 1.28 y 0.94 |
| Atta | Mordida | 0.94 | 1.02 |
| Explosiva | Vida, y mordida de la Soldado | 0.95 y 25 | 0.96 y 27 |
| Lasius | Mordida | 0.8 | 0.82 |
| Espinosa | Vida y mordida | 1.06 y 0.86 | 1.03 y 0.85 |
| Tortuga | Vida | 1.22 | 1.18 |
| Legionaria | Mordida de la Supermajor | 45 | 43 |
| Cabezona | Vida de la Obrera | 58 | 62 |

Simulado (promedio de duelos y equipo, tres castas): antes de 34 a 61 %, ahora de 40 a 60 %. Abajo queda la Formica (duelos 48 a 60 %, equipo 22 a 32 %) y arriba la Carebara (55 a 60 %), que yona pidió no mover. En el simulador la Formica huye en equipo, y ahí sale peor de lo que probablemente es.
Sin probar en Studio.

## Legionaria, tortuga, mielera y Lasius (24 dic)
Pedido por yona: aprobó las cuatro propuestas; que la legionaria no recupere la habilidad si se muere la marcada; que la Lasius se vuelva invisible y corra más un momento, y que en ese tiempo alcance a moverse lo que salta la Odontomachus.

- Legionaria: marca sin morder a la rival de enfrente, a 16 studs de centro a centro y 45 grados a cada lado, por 3 / 4 / 5 s. Recarga 10 s siempre. Si no hay nadie enfrente cobra 1 s.
- Tortuga: el tiempo y los golpes gastan la misma barra. Si la abre antes puede cerrar a los 2.5 s con lo que lleve; si llega a 0, 12 s.
- Mielera: escupe la gota hacia la cámara. Aliada herida: 38 / 46 / 58 de vida. Rival: pegajosa. Si falla se queda en el piso.
- Lasius: invisible 34 / 38 / 42 studs; las rivales no la ven nada, ella y sus aliadas la ven transparente. El pulgón pasa al segundo botón: solo lo pone si lo trae en la boca, lo recoge estando junto, y si se lo matan espera 30 s.

Nuestro, tentativo: acelerón de 45 % por 1.2 s; barra que se llena sola en 12 s; gota de 30 studs, 40 % más lenta por 1.5 s, 10 s en el piso; Lasius invisible 0.9 / 1 / 1.1 s con recarga de 10 s, y morder o usar el pulgón la descubre. Ojo: ya corre 26 a 30 studs por segundo, así que con esa distancia no puede durar más de 1 s y a la vez correr más.
Balance: Legionaria vida 0.98 a 1.03 (perdió la mordida que marcaba). Lasius vida 0.95 a 0.93 y mordida 0.82 a 0.78.

Simulado, duelos / equipo en % (antes, y ahora):

| Hormiga | Soldado | Major | Supermajor |
|---|---|---|---|
| Legionaria | 53/53, 52/51 | 48/53, 52/55 | 46/65, 43/61 |
| Tortuga | 61/56, 58/54 | 55/52, 55/53 | 50/49, 55/46 |
| Mielera | 44/56, 42/49 | 32/60, 30/56 | 34/58, 28/57 |
| Lasius | 44/48, 53/59 | 43/51, 52/57 | 52/47, 52/55 |

Sin probar en Studio.

## Legionaria y Tejedora: alcance (24 dic, noche)
Pedido por yona después de jugar: la legionaria tiene que marcar desde más lejos (en Supermajor casi había que estar encima; que quepa un cuerpo de Supermajor entre las dos). La tejedora es muy difícil de atinar, su hilo se ve delgadito y feo, y alcanza poco.

- Legionaria: ya no se mide de centro a centro. Marca si quedan hasta 11 studs libres entre los dos cuerpos, en todas las formas. Contra una Messor de su talla son unos 17.5 / 19.4 / 22.4 de centro a centro (antes 16). Mismos 45 grados, duración y recarga.
- Tejedora: alcance 38 a 46, tiro de 110 a 143 y radio de golpe de 1.8 a 2 / 2.5 / 3. Hilo de 0.5 / 0.65 / 0.8 studs con nuditos, y una madeja girando en la punta del mismo ancho que pega, que se embarra al pegar. Daño, freno y recarga iguales.

Nuestro, tentativo: los 11 studs, los números de la tejedora y la forma de la madeja. Las bots tejedoras pegan igual de ancho (antes 1.4) y llegan igual de lejos, pero su tiro sigue a 85 porque apuntan solas. Distancia a la que las bots la usan: legionaria de 13 a 15, tejedora de 33 a 41.
Sin simular el balance y sin probar en Studio.

## Sacrificio sin estatua y cavar el túnel (24 dic, noche)
Pedido por yona: la Cephalotes sacrificada se queda ahí plantada tapando, con sus colores (lo de estatua "era como un decir"), y ya no le crece la cabeza porque el modelo nuevo la tiene enorme. Se tarda mucho cavando; a la mitad pareja le pareció muy poco tiempo.

- Tapón: el mismo cuerpo, del mismo tamaño, con el escudo cerrado hacia el túnel. Igual que antes: solo Supermajor, 170 de vida, uno por hormiguero, 2.5 s y regresa la mitad del ADN. Al romperla cae como cualquier hormiga.
- El hueco entre las rocas mide unos 8 de ancho por 7 de alto. Ella tapa del 80 al 83 %; se ven rendijas en las esquinas y arriba, de menos de 1 stud (hasta 1.8 abajo en Río seco). Una pared invisible de 10 x 9 cierra lo demás y se quita cuando la matan.

Nuestro, tentativo: en el túnel de la araña la Major quita 1.4 por mordida y la Supermajor 1.8 (antes 1 las dos). La tierra sigue en 130, y Obrera, Soldado y la salida del nido quedan igual. Segundos de una hormiga sola, sin contar lo que camina ni matar a la araña:

| | Obrera | Soldado | Major | Supermajor |
|---|---|---|---|---|
| Antes | 34 | 49 | 92 | 129 |
| Ahora | 34 | 49 | 66 | 71 |

Sin probar en Studio.

## Reina (26 dic)
Pedido por yona: que su mordida le pegue a todas las de enfrente. No la quiso con empuje. Nuestro: 30 de daño (antes 17 y a una sola), cada 1.8 s. Mordidas para matar: Obrera 3, Soldado 4, Major 7, Supermajor 11 (con la vida base; cada especie la cambia).

## Fuego, Explosiva, Camponotus y Lasius (26 dic)
Pedido por yona: sonido tipo espada en el aguijón; opinar de la explosiva; Camponotus sin daño por cargar, que la mordida desgarre a la que trae, cargar 5 s y un saltito para agarrar; Lasius con la miel más fácil de tomar, que se note la casta en el pulgón, algo vistoso al escurrirse e invisible 1.3 s. No quiso que la gota vuele hacia ti. Los números de abajo son nuestros salvo los 5 s y 1.3 s; yona aprobó los de la explosiva y la mitad de daño.

| | Antes | Ahora |
|---|---|---|
| Explosiva, daño pegada | 45 / 60 / 80 | 45 / 75 / 110 |
| Camponotus, cargando | 2 / 3 / 4 por segundo | 0; cada mordida, la mitad de la normal |
| Camponotus, carga | 3 s, 6 clics (cuentan 5 por segundo) | 5 s, 9 clics (cuentan 3 por segundo) |
| Camponotus, saltito | no | 6 studs en 0.22 s |
| Lasius, escurrirse | 0.9 / 1 / 1.1 s y 34 / 38 / 42 studs | 1.3 s y 46 / 50 / 54 studs |
| Lasius, alcance de la gota | 5.5 | 10 |
| Lasius, tamaño del pulgón | 1.12 / 1.24 / 1.36 | 1 / 1.4 / 1.8 |

Ojo: en 3 s una Camponotus alcanza unas 5 mordidas a medias (Soldado, cerca de 45 de vida más los 14 de agarrar). Si se siente rota, bajar `DESGARRE` o `CLICS`.

## ADN (26 dic)
Propuesto por nosotros y aprobado por yona:

| | Antes | Ahora |
|---|---|---|
| Pulgón | 0.2 | 0.25 |
| Acorazado y termita soldado | 1 | 1.25 |
| Araña | 2 | 4 |
| Migaja | 2 | 1 |
| Asistencia | 0.25 | 0.4 |
| Lo que rinde de Obrera / Soldado | igual que las demás | +30 % / +15 % |

Lo demás no cambió, tampoco lo que regresa al morir. Nuestro: el +30 % y +15 % cuenta para todo (muertes, mordidas, tiempo y migajas) y también para los bots; el tope de 6 de la marcha ya lo incluye; ayudar con un bicho no paga más que comérselo (un pulgón da 0.25 de asistencia).

## Eventos de cada mapa (26 dic)
Pedido por yona: partida de 15 min; eventos desde 7:30, unas 3 veces, con aviso de 20 s; migajas de 2 ADN (bajó a 1 el 26 dic, ver ADN); tormenta en la que no se vea nada unos segundos; termitas del evento un poco más duras y por oleadas (primero las pidió sin parar); que el río te regrese a tu orilla.

Nuestro, tentativo (`Config.EVENTOS` y `Config.BICHOS`):

| | Vida | Daño | ADN |
|---|---|---|---|
| Termita de siempre / soldado | 55 / 75 | 5 / 6 | 0.75 / 1.25 |
| Termita del evento / soldado / supermajor | 80 / 120 / 280 | 8 / 12 / 20 | 0.5 / 0.75 / 1.5 |

- Termitas (27 dic, yona pidió que salieran muchas más y forrajeando, no en fila; los números son nuestros): oleadas de 45 s a los 4:00, 6:30 y 9:00. Hasta 32 a la vez: 21 obreras que van por comida al hoyo y la cargan al termitero, 8 soldado a los lados (atacan a 11 studs) y 3 supermajor más afuera (a 20). Obreras: solo se defienden. Las que cuidan no vuelven en esa oleada si las matas. Cada persona les saca hasta 6 ADN por partida; luego 0.1 por termita.
- Más bravas (28 dic, yona pidió más soldado y más supermajor, que ataquen de más lejos y que brincando no se les quite; los números son nuestros): 18 obreras (antes 21), 12 soldado (8) y 5 supermajor (3), hasta 35 a la vez. Las soldado atacan a 18 studs (antes 11) y las supermajor a 28 (20). Persiguen a la misma hasta 3 a la vez. La obrera da una mordida si le pasas pegado (4 studs) y no la repite en 5 s. No cuentan la altura del salto, le cortan el paso a quien corre y no se cansan mientras la alcancen. Simulado, cruzando sola y derecho por en medio, vida que pierde una Supermajor (tiene 320): corriendo 230 a 340 (antes 150 a 334), brincando 220 a 320 (antes 0 a 21).
- Las tres del evento pegan más a las grandes (28 dic, yona pidió subirles el daño contra Soldado, Major y Supermajor; los multiplicadores son nuestros): x1 a Obrera, x1.5 a Soldado, x2 a Major, x2.5 a Supermajor (`contra`, en `Config`). La termita supermajor: 20 / 30 / 40 / 50. Las termitas de siempre no cambian.
- Termita supermajor (nueva): vida 280, daño 20 cada 1.4 s, velocidad 21, 1.5 ADN, escala 3.4. Medido en Play: una Obrera que cruza corriendo derecho pierde de 0 a 44 de sus 70.
- Antes (hasta el 27 dic): una cada 2 s en fila, 12 a la vez, todas atacaban a 9 studs.
- Río: tarda 12 s en subir; la ola recorre el cauce en 5 s. Nadas a la mitad de tu paso; la corriente te lleva a la orilla más cercana de donde caíste (28 dic, pedido por yona) y jala 5 studs/s junto a ella y, desde 5 bloques adentro, 9 más de lo que nadas (números nuestros). Sombra de las migajas: 8 s antes y 3 s de caída (26 dic, yona pidió verlas antes y que cayeran más lento; antes 5 y 1.4). Tormenta: 8 s entra, 17 s tapada, 5 s se va (26 dic: 30 s en total lo aprobó yona; antes 15); tu hormiga siempre se ve y lo demás se pierde unos 22 studs más allá de ella (antes 38); los bots ven 25 % (antes 35). Afuera frena 40 %, sin daño, y no hay marcas de color de equipo (26 dic, pedido por yona; los números son nuestros).
- Migajas: se comen mordiéndolas, una mordida (26 dic, yona pidió morderlas; el uno es nuestro). 3 por lado, los bots esperan 10 s, se quitan a los 90 s.

## Bots (27 dic): defender a la reina, atacar juntas, usar habilidades

yona: "Arranca con los bots" (casi no defendían y la reina caía rápido). `Config.BOT`:

- `guardias` 1 (nuevo): una por colonia no sale, da vueltas junto a su reina. Con 2, una persona sola casi nunca gana.
- `alarma` 62 y `defensoras` 5 (antes 4): si una rival entra al cuarto de la reina regresan las más cercanas, dos más que las atacantes, máximo 5. Primero van sobre la que muerde a la reina.
- `escuadra` 3, `junta` 10: se esperan en la boca del nido hasta ser 3, o 10 s, y salen por el mismo camino.
- Habilidades: pausa de 0.8 a 1.6 s (antes 1.2 a 2.5); las que curan también curan sin rival enfrente; al huir no usan las que avanzan, salvo la Lasius.

Medido con `python herramientas/prueba-habilidades/medir_bots.py Desierto 12 0 1 2` (12 partidas; mapa plano, la "persona" va directo a la reina: sirve para comparar, no son minutos exactos):

| Personas | Antes | Ahora |
|---|---|---|
| 1 | gana 11 de 12, 11.4 min | gana 8 de 12, 13.4 min |
| 2 | gana 12 de 12, 4.7 min | gana 12 de 12, 8.3 min |

**30 dic, pedido por yona ("te tienen enfrente y pasan de largo"):** las que van por la reina ya atacan a quien se cruce a `paso` 16 studs (antes 4) y la sueltan si en `prisa` 3 s no la muerden; a quien tengan pegada no la ignora ninguna. Los dos números son nuestros, aprobados por yona. Simulado en Desierto con una persona parada en su camino: se siguen de largo 27 % antes (56 de 204) y 15 % ahora (10 de 68). Con una persona en `medir_bots.py`, la persona gana 9 de 12 antes y 5 de 12 ahora: más difícil, con pocas partidas. Si se siente pesado, bajar `paso`.

## Rework, primera tanda (28 dic)
Pedido por yona: la rueda toma su máxima velocidad en 0.8 s y le pega más de una vez a la misma; la de fuego sin los 3 piquetes, girando más; aguijones rectos en la de fuego y la Bala; la Legionaria ve en morado, solo ella, a las rivales con 25 % de vida, se nota más su camino, y su botón es un impulso para el equipo, con otra animación. Explosiva, Bala y Formica: que se arreglen.
Tortuga y Mielera: "ahorita vemos". No se tocaron.

- Explosiva: la Major mordía 26 y la Soldado 27; ahora 200 de vida y 30 de mordida (antes 182 y 26).
- Espinosa: vuelo en 0.8 s (antes 1.2); 2 golpes por enemiga con 1.2 s entre uno y otro; avienta menos (28 / 32 / 40, antes 36 / 42 / 54). yona dudaba entre 2 y 3 por los combos.
- Bala: carga en 1 s (antes 1.5), camina menos lenta (35 %, antes 55), aguijón 40 / 53 / 70 (antes 30 / 40 / 54), mordida casi llena 34 / 46 / 62.
- Formica: 4.2 s entre chorros (antes 3.5); quema 2 por segundo durante 1.5 / 2 / 2.5 s (antes 3, por 2 / 2.5 / 3).
- De fuego: un piquete de 34 / 52 / 76 que arde 4 por segundo, 3 s. Ya no paraliza.
- Legionaria: olfato a 60 studs, corre 20 % más hacia la marcada. Grito: ella y sus aliadas a 28 / 32 / 36 studs corren 20 % más y muerden 15 % más, 4 / 5 / 6 s; recarga 14.

Los números son nuestros salvo los que se dicen arriba. Duelos de bots, promedio de las tres castas, antes y ahora: Explosiva Major 27 a 70 %, Bala 44 a 68, Formica 82 a 60, de fuego 20 a 35, Legionaria 28 a 44, Espinosa 34 a 30 (la bot sigue derecho y casi nunca da el segundo golpe).

Aguijones, después de verlos yona ("ahora parece una vela nada más"): recto, pero de un solo color (el del cuerpo) y afilándose en cuatro pasos desde la cola. Lo que parecía vela era la base clara con la punta delgada y oscura.

## Votación de mapa (29 dic)

`Config.ENTRE_PARTIDAS` 24 (antes 32): unos 14 s de premios, que no cambiaron, y unos 10 para votar, como pidió yona.

## Menú antes de la partida (29 dic)

`Config.MENU` 10 (nuevo): segundos para escoger, los pidió yona. El servidor cuenta uno más, que es lo que tarda cada pantalla en destaparse. Con 0 no hay menú.

## Balance de ADN y castas (30 dic, por aprobar jugando)

yona: llegó muy rápido a Supermajor, le gustó guardar solo 10 de ADN, siente que salen demasiados bichos, que al evolucionar sube demasiado la vida y que quizá la mordida por la espalda está pasada. Los números son nuestros salvo los 30 s de los bichos (de yona) y el tope de 10, que propusimos y le gustó. Las partidas ganadas se midieron con 45 s.

| | Antes | Ahora |
|---|---|---|
| ADN que se puede guardar | 16 | 10 |
| Lo que rinde de Soldado / Major y Supermajor | +15 % / igual | igual / -30 % |
| Escarabajo / acorazado (y sus parecidos de cada mapa) | 0.75 / 1.25 | 0.5 / 0.75 |
| Lo que tarda en volver un bicho | 17.5 s | 30 s (`BICHO_VUELVE` 24.5 + `CUERPO`; lo pidió yona, primero pusimos 45) |
| Supermajor, vida y mordida base | 320 y 46 | 290 y 42 (Legionaria 43 a 39) |
| Extra al morder a una más grande, por casta | 20 % | 30 % |
| Mordida por la espalda (solo personas) | x1.5 | x1.25 |
| Vida extra al evolucionar | 25 % | 10 % |
| Fuego, vida y mordida | 0.88 y 0.85 | 0.92 y 0.9 |
| Espinosa, vida y mordida | 1.03 y 0.85 | 1.08 y 0.95 |
| Explosiva Soldado, vida y mordida | 142 y 27 | 130 y 23 |

Simulado (bots; la "persona" juega perfecto y sin paredes, sirve para comparar y no son minutos reales):

| | Antes | Ahora |
|---|---|---|
| Tiempo en Supermajor, quien pelea / quien caza bichos | 72 / 68 % | 36 / 60 % (con 45 s: 37 / 47) |
| Una Supermajor le gana a 3 Obreras / 2 Soldados / 3 Soldados | 93 / 82 / 11 % | 82 / 63 / 4 % |
| Una Supermajor le gana a una Obrera / Soldado / Major | 100 / 100 / 98 % | 100 / 98 / 89 % |
| Duelos ganados: Fuego, Espinosa, Explosiva Soldado | 36, 28, 92 % | 54, 37, 81 % |
| Una persona sola gana la partida (Desierto) | 11 de 16 | 6 de 16 |
| Dos personas ganan la partida | 15 de 16 | 14 de 16 |

A vigilar: jugar solo se vuelve más difícil (se suma a los bots que ya no pasan de largo); la Cabezona gana 81 % de sus duelos y la Trampa 33 %, aunque en partidas completas salieron normal y fuerte; la Espinosa sigue floja y con números no se arregla.

Por qué la Espinosa es floja (30 dic, solo medido): su rueda la empeora. En duelos de bots gana 46 / 23 / 35 % (Soldado / Major / Supermajor) usándola y 40 / 42 / 60 % sin usarla. Rueda 4.5 s sin morder, le quita 32 / 44 / 60 como mucho a una misma rival y mientras recibe todo el daño. Probado en copia: recibir la mitad mientras rueda, 56 / 46 / 52 %; pegar 26 / 36 / 48, 54 / 51 / 53 %; las dos, 59 / 63 / 66 %; rodar 2.5 s, 30 / 32 / 29 %. Nada de esto está en el juego: falta que yona decida.
Corregido: sus espinas quitaban el extra por la espalda dividiendo entre 1.5; con el extra en 1.25 quedaba recibiendo menos que de frente. Igual en Myrmecia y Gigantiops, que no están en el juego.

**Apoyos que se noten (31 dic, aprobado por yona).**

| | Antes | Ahora |
|---|---|---|
| Atta, hojazo con 1 / 2 / 3 rayitas (mordidas) | 1.5 / 2.5 / 4 | 1.5 / 2 / 3 |
| Atta, huerto por segundo (Major / Supermajor) | 4 / 5 | 5 / 6 |
| Atta, radio del huerto | 9 / 11 | 11 / 13 |
| Mielera, pedazos de cada cura | 8 cada 0.5 s | 4 cada 1 s, mismo total |
| Mielera, gotas | se guardan enteras | barra partida que se llena sola, 9 s por parte |

Simulado con bots, la Atta: sola 37 → 20 %, en equipo 45 → 41 %. yona la sintió muy fuerte jugando; vigilar que no quede floja. Se quitó la gota en la boca (pedido de yona). Los números de cura se suman como el daño (grandes para quien cura y quien la recibe) y la Legionaria deja un aro lila en los pies de cada una, que se va cerrando, y le dice cuántas lo traen. La Cortadora no marca en verde a quien cura: yona no lo quiso.

**Mielera, barra como la de la Tortuga (31 dic, idea de yona).** Cambia lo de "4 pedazos" y "9 s por gota": picas y abre el círculo, picas otra vez y lo cierra; solo gasta abierta. Cura una vez por segundo 7.5 / 9 / 10.5 (Soldado / Major / Supermajor), barra llena 4 / 8 / 12 s, y cerrada se rellena a 9 s por cada 4 s de miel. Alcanza completa para 2 aliadas heridas; con más se reparte (ella se cura su mitad aparte). El reparto lo propusimos nosotros y yona dijo que sí. Sin medir con bots.

**Hoja de la Atta más corta (31 dic, yona).** La aguanta máximo 3 s (antes 5.5) y las rayitas se llenan cada 0.85 s (antes 1.2), para que la tercera alcance. La más cercana recibe el hojazo completo; las demás, 2/3 (una cría solo cuenta como primera si no hay nadie más). Sin medir con bots.

**Atta con vida y daño de la Legionaria (31 dic, yona).** vida 1.1 → 1.03 (Supermajor 319 → 299) y mordida 1.02 → 0.98 (43 → 41); el hojazo lleno baja de 128 a 123. Velocidad y alcance, iguales. Sin medir con bots.

**Cabezona que avisa y es más tanque, Espinosa con más vida (31 dic, yona: "Ok, hazlo").**

| | Antes | Ahora |
|---|---|---|
| Cabezona, aviso antes del cabezazo | 0.4 s, podía girar hasta salir | 0.6 s; a los 0.4 ya no gira (0.8 le pareció mucho a yona) |
| Cabezona, franja en el piso | no había | 45 studs, solo la ve quien la juega (yona) |
| Cabezona, vida y mordida | 1.04 y 0.92 (Supermajor 302 y 39) | 1.14 y 0.76 (331 y 32) |
| Espinosa, vida y mordida | 1.08 y 0.95 (313 y 40) | 1.16 y 0.82 (336 y 34) |

El cabezazo sigue en 28 / 38 / 49. Duelos de bots (no esquivan): Cabezona 88 a 77 %, Espinosa 51 a 46 %. A yona se le hace excesivo que las espinas devuelvan daño: bajó a 20 % en la tanda del 31 dic.

## Tanda del 31 dic (pedida por yona: "Prográmalo"; falta que la juegue)

| | Antes | Ahora | Quién |
|---|---|---|---|
| Carebara | en el juego | fuera del selector y de los bots, no se borra | yona |
| Atta, hojazo en Supermajor | 123 | 60 | yona |
| Atta, hojazo con 0 / 1 / 2 / 3 rayitas (mordidas) | 1 / 1.5 / 2 / 3 | 0.5 / 0.75 / 1 / 1.45 | nosotros |
| Atta, aventón | casi nada | unos 19 studs a una de su talla; menos a las grandes | "lejos", yona; cuánto, nosotros |
| Atta, frena | 40 % por 2 s | igual | 2 s, yona |
| Lasius | sin aviso | puntito verde en su pulgón, solo para ella; "Pon tu pulgón para atacar" al intentar morder y 5 s la primera vez que lo trae | yona; los 5 s, nosotros |
| Mielera, gotas | 1 / 2 / 3, se abre y se cierra | 3 en todas; cada clic gasta una entera | yona |
| Mielera, cura por gota a cada una (4 s) | 30 / 36 / 42 | 20 / 30 / 42 | nosotros |
| Mielera, recarga | 9 s por gota | igual, no mientras cura | nosotros |
| Cabezona | sale a los 0.6 s | igual con clic; si dejas apretado apunta hasta 2 s y sale 0.2 s después de soltar | yona; los 0.2 s son los que ya tenía |
| Cabezona, paso mientras apunta | | 70 % más lenta | nosotros |
| Evolucionar | la parte de vida que traías, más 10 % | completa: al máximo nuevo; si no, la que traías | yona |
| Mordida en área (Trampa, Legionaria) | solo Supermajor, mitad a las demás | todas las castas, un cuarto | yona |
| Tortuga tapada | dos tercios parejo | dos tercios a la primera, un cuarto de eso a las demás | yona |
| Espinosa, espinas | 35 % | 20 % | yona |

Duelos de bots, tres castas (son pocos, sirven para comparar): Atta 17 → 12 %, Mielera 20 → 31, Espinosa 48 → 46, Cabezona 75 → 77. Los duelos son de una contra una: no miden el aventón ni el área. Vigilar que la Atta no quede floja.

**Atta: la hoja pega siempre igual y lo que se carga es el aventón (31 dic en la noche, idea de yona).** Cambia lo de la tabla de arriba. "Que pegue tantito más que un mordisco: 40 y 60. Con nada de carga empujas como la Tortuga; con 3, los mandas a volar."

| Rayitas | Daño en Supermajor | Studs que avienta a una de su talla |
|---|---|---|
| 0 | 60 | 2 (mismo impulso que la Tortuga tapada) |
| 1 | 60 | 5 |
| 2 | 60 | 16 |
| 3 | 60 | 36 |

Los studs de 1, 2 y 3 son nuestros (medidos en Play contra un muñeco Supermajor). Igual que antes: 0.85 s por rayita, 2/3 del daño a las demás, lentas 2 s. La bot azota sin cargar si tiene a una sola enfrente, y espera las tres si hay varias (nuestro). Duelos de bots: 12 a 41 %.

**Cabezona, franja de antes y apuntado (31 dic en la noche, yona: "quita todos esos cambios").** Se quitó la franja de flechas de la Cabezona, la Formica y la Tejedora. La Cabezona vuelve a las 15 barras, en celeste (escogido por nosotros, visto en los seis mapas) y un poco menos transparentes: 0.45 apuntando y 0.2 ya fija (antes 0.6 y 0.3). "Parece que tiene aimbot": no hay ayuda de puntería para personas. Salía hacia donde el servidor la veía, con retraso; ahora sale hacia donde tenía el cuerpo al soltar. Y se llevaba a una rival pegada hasta a 50 grados de donde apuntaba; ahora hasta 30 (`LADO`, número nuestro).

## Bala, Tortuga, Legionaria y Camponotus (31 dic en la noche, pedido por yona)

- **Camponotus:** se zafa con 9 clics (antes 12); siguen contando 5 por segundo. Número de yona ("unos 9, yo creo").
- **Tortuga:** al romperle el escudo se acaba la habilidad en ese instante (también el freno y el círculo) y tarda los 12 s completos. Era un error: entre el golpe y el cierre el escudo se recargaba por todo el tiempo que estuvo cerrada.
- **Círculos de las rivales:** la orilla sale roja y con picos en todos (Tortuga, Mielera, huerto de la Atta, onda y charco de la Explosiva, grito de la Legionaria). Los de tu equipo se quedan con su color de siempre: miel, amarillo, azulado, verde y lila. Yona pidió distinguirlos porque confundió unas enemigas con aliadas, y que solo cambiaran las enemigas; el rojo y los picos los pusimos nosotros.
- **Bala y Tortuga:** la barrita ya no sigue la cola; solo se acomoda si acercas o inclinas la cámara.
- **Números de curación:** los de las rivales ya no salen, con ninguna hormiga. Siguen los tuyos, los que tú curas (grandes) y los de tu equipo (chicos). Pedido por yona.

## Mielera, Atta y Cabezona (1 ene, pedido por yona)

- **Mielera:** espera 3 s entre que se acaba una gota y puede usar otra (antes 0.5). Cada gota sigue tardando 9 s en juntarse. No se han medido los duelos de bots con esto.
- **Miel y hojas:** ya no son una barra lisa: sale el dibujo, cuántas trae y una parte por cada una. La miel dice cuántos segundos faltan para la siguiente.
- **Carga de la hoja:** sale en la barrita de la Bala y el escudo, partida en 3. No cambian los números.
- **Cabezona:** ya no quedan las rayas negras sobre la mordida. Las grietas siguen contando igual (10 % más por grieta, hasta 3); solo se avisa con "¡AGRIETADA!" a la tercera.
- **Mielera, ajuste (1 ene, yona):** guarda 1, 2 y 3 gotas (Soldado, Major, Supermajor; antes 3 todas). La Soldado sigue en 9 s por gota; Major 12 y Supermajor 15 (números de yona). La barra ya no dice cuánto falta. La de Melaza del pulgón tiene el mismo estilo. Sin medir duelos de bots.

## Bots completas del lado con menos personas (1 ene, acordado con yona)

**Quitado el mismo 1 ene por pedido de yona:** se sentía muy difícil. Todas las bots llevan otra vez la misma rebaja.

Si un equipo tiene más personas, en el otro pelean sin rebaja tantas bots como personas le faltan (`fuertesQueTocan`): vida, daño y paso de una hormiga de verdad. A la reina le pegan como cuando van en grupo (`BOT.apoyo`, 0.6). Si faltan dos o más, también renacen sin los 6 s de más. Con una sola de diferencia sí los esperan: sin ellos, a quien jugaba sola no se le caía la reina rival en ninguna de 16 partidas (número nuestro).

Desierto, 16 partidas por caso; las "personas" son simuladas y van derecho a la reina:

| Personas | Antes: cae la reina rival | Ahora | Duraba | Dura |
|---|---|---|---|---|
| 1 contra 0 | 3 | 6 | 14.5 min | 14.2 |
| 2 contra 0 | 13 | 12 | 10.2 | 11.4 |
| 4 contra 2 | 13 | 8 | 5.7 | 6.9 |
| 4 contra 0 | 16 | 16 | 5.8 | 7.8 |
| 6 contra 0 | 16 | 16 | 3.2 | 7.0 |

4 contra 2 queda parejo. Cuatro o más coordinadas contra puras bots siguen ganando siempre, pero ya no en tres minutos.
- **Mielera, alcance (1 ene, yona: "debería tener más rango su cura"):** el círculo pasa de 14 a 18 studs (el 18 lo escogimos nosotros). La curación no cambia. Sin medir duelos de bots.
- **Pulgón de la Pastora (1 ene, yona: "la gente no entiende que eso cura"):** el puntito verde ahora es un círculo con cruz y lo ve todo su equipo (antes, solo la dueña); se apaga mientras no tiene gota. A quien se bebe la gota le suben cruces verdes. Ningún número cambia.

## Que las curas se sientan, y círculos más grandes (1 ene, pedido por yona)

- **Círculos (studs; los números los escogimos nosotros):** miel de la Mielera 18 → 22, huerto de la Cortadora 11 / 13 → 15 / 18 (también frena a las rivales en todo ese círculo), pulgón de la Pastora 10 → 15, escudo de la Tortuga a sus aliadas 12 → 18. Cuánto curan y cuánto protegen no cambia. Sin medir duelos de bots.
- **Al curar:** glup con campanita para quien cura y quien recibe (en las curas largas el glup se repite cada 2.5 s), orilla verde, la barra de vida salta tantito y brilla el pedazo recuperado, y el +N más grande. yona no quiso gotitas de quien cura a la curada.
- **"¡LA SALVASTE!":** le sale a quien cura si la aliada tenía 25 % de vida o menos y le dio al menos 5 % en 6 s. Una vez cada 10 s por aliada.

## Más ADN (1 ene, yona: "se consigue muy lentamente, tantito más")

| | Antes | Ahora |
|---|---|---|
| Lo que rinde todo, por casta (`ADN_FORMA`) | 1.3 / 1 / 0.7 / 0.7 | 1.625 / 1.25 / 0.875 / 0.875 (+25 %) |
| Últimos 5 minutos | igual | x2 (`ADN_FINAL`, también los bots) |
| Simulado, una persona contra bots: llega a Soldado / Major / Supermajor | 24 s / 66 s / 8:05 | 23 s / 44 s / 3:56 |
| Simulado, una persona sola tumba a la reina rival | 1 de 8 | 5 de 8 |

Simulado en Desierto, 8 partidas de cada una; esa persona juega perfecto, sirve para comparar y no son minutos reales. A vigilar: que una sola no gane demasiado fácil.

## ADN por casta (1 ene, aprobado por yona: "me gusta, intégralo")

yona: 25 % más es mucho, pero entre más creces más cuesta. El 30 dic bajaron a la vez los escarabajos (0.75 a 0.5) y lo que rinde Major (1 a 0.7): de Major a Supermajor pasó de 14 escarabajos a 29; con el +25 % son 23. Quedó 1.3 / 1.1 / 1.2 / 1.2, que pide 17; el x2 de los últimos 5 minutos sigue.

Simulado en Desierto, 24 partidas, 3 personas contra bots (juegan perfecto; sirve para comparar), cuándo sale la primera Supermajor: 30 dic 7:03, +25 % 5:02, propuesta 3:23. Con los bots rivales sin pelear completos, 4:52 con el +25 %: no son lo que frena el ADN. Una persona sola tumba a la reina en 4 de 16 con el +25 % y 14 de 24 con la propuesta: vigilar que no quede fácil.

**Mielera a 9 / 11 / 13 s por gota (1 ene, yona):** antes 9 / 12 / 15. Con el tiempo cura 9 % más en Major y 15 % más en Supermajor. Sin medir duelos de bots.

## Menos reglas que nadie ve (1 ene, yona: "es un juego para niños")

- **Fuera:** bots completas; grietas de la Cabezona; "Coraza vieja" de la Gigante (25 % menos daño con menos de 40 % de vida); correr 20 % más hacia las heridas de la Legionaria (la marca morada se queda).
- **Se quedan, dicho por yona:** termitas de la Sabana más bravas con las grandes.
- **Por decidir:** el 25 % menos de frente de la Explosiva (Major y Supermajor) y de la Tortuga. Vienen de la primera versión del laboratorio (23 dic), por la cabeza de tapón y el plato de las hormigas reales; no fue pedido de yona.
- **Duelos entre bots:** Cabezona de 70 a 39 %. Gigante de 90 a 63 %, medido quitando a la vez lo de Explosiva y Tortuga; falta medirla sola. Legionaria sin medir.
- Una persona sola contra bots gana 17 de 24 en simulación (antes 4 de 16). Siguen 8 por equipo: a yona le gusta el caos.

## Salida del hormiguero (1 ene, pedido por yona)

yona: lenta, y dejando de cavar se podía saltar por encima. Medido en Play: se abría a los 42 s y sí se salía trepando con 35 de 313 cubos puestos.

- Se cava desde el nido, capa por capa y de arriba hacia abajo en todo el ancho. Antes se quitaba lo más cercano a la hormiga.
- Una pared invisible por capa, que se va con ella, y una tapa fija sobre la zanja sin techo (`encerrar` en `Tierra.lua`, altura `salida.tapa`). No tapan la cámara ni los rayos.
- Cada mordida suelta tierra donde muerdes y tiembla poquito; al caer una capa suena el derrumbe y saltan más terrones.
- `salida.vida` 340 a 330 y `porJugadora` 41 a 45. Casi no cambian: lo que la hace más rápida es que ahora todas muerden la misma capa. Queda en unos 31 s mordiendo todo el tiempo. Sigue abriéndose sola a los 60 s.
- Probado brincando con Obrera en Picnic, Desierto y Tocón. Sin probar: Pantano, Río seco, Sabana, celular y varias personas.
