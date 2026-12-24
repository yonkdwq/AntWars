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

## Trece aprobadas (programadas el 23 dic 2026, por probar)

"Pedido" es lo que dijo la persona dueña. "Tentativo" lo propuso Claude y se ajusta al probar.

| Hormiga | Pedido | Tentativo |
|---|---|---|
| Fuego (Solenopsis) | Un piquete, recarga y vuelve a picar en cadena | Hasta 3 sobre la misma, recarga 4 s, ventana 6 s |
| Explosiva (Colobopsis) | Explotar no siempre mata; más grande, más radio y más charco | Con 10 mordidas atinadas el abdomen se rehace y vuelve a explotar (yona, 23 dic; antes era una vez por vida); corre 20 % más mientras se infla. Queda con 20 % de vida y lenta 2 s (antes 4 y 1.33; 23 dic yona lo subió a 2) |
| Espinosa (Polyrhachis) | Rodar sin frenarse con hormigas (como Wrecking Ball). 23 dic: va bien, pero las vueltas se sentían artificiales; después, que siguen algo extrañas y que se imagine como una esfera | 3 s; gira lo que avanza y sobre su centro, se recarga en la curva y al pedirle ir para atrás frena hasta la mitad y da la vuelta cerrada |
| Cabezona (Pheidole) | Si falla, se queda aturdida. 23 dic: no pegaba de frente y se quedaba corta | Avanza 7 por escala (antes 4) y mide de cuerpo a cuerpo (`A.topa`); al fallar queda parada a 90 grados con la cabeza en el piso, 1.5 s (`ATURDE`). Animación rehecha de corrido (se veía cortada): cabezazo, impacto o clavada, levanta |
| Odontomachus | Saltito a donde miras; avienta a una; si falla recarga antes | Brinco de 34 / 38 / 42 studs en 0.7 s (antes 17 / 19 / 21; 23 dic yona lo pidió mucho más largo); recarga 9 s o 7 s (antes 6 y 4: 23 dic yona la pidió más lenta); daño extra contra muro en Supermajor |
| Formica | Chorro recto, buen alcance, muerde flojo y poca vida | 42 studs (antes 30: 23 dic, yona lo sintió corto); balance por casta pendiente |
| Bala (Paraponera) | Cargar la mandíbula y a carga llena picar 1, 2 o 3 veces | 1.5 s de carga, aguanta 2 s |
| Cephalotes | Le gustó la puerta, dudó de la embestida. 23 dic: puerta más larga, que se abra cuando quieras y que se rompa con 400 de daño en Supermajor | Solo puerta, sin embestida. Hasta 6, 8 o 10 s (antes 3, 4 o 5); se abre con el mismo botón; aguanta 180, 290 o 400 de daño de frente (Soldado y Major los propuso Claude) y se le ven grietas al 75, 50 y 25 % |
| Camponotus | Agarra alzando la cabeza, máximo por casta, se puede mover | 3 s o 12 clics (antes 2 s u 8; 23 dic yona la sintió corta), aprieta 2, 3 o 4 de vida por segundo y camina 20 % más lento |
| Tejedora (Oecophylla) | Seda que solo frena, sin paralizar (23 dic; antes pegaba al piso) | 50 % por 2, 2.5 o 3 s, sin clics. Alcance 28 studs (antes 20: 23 dic, yona lo sintió corto) |
| Legionaria (Eciton) | Apoyo sin mejora grande | 20 % de velocidad 3 s a 2, 3 o 4 aliadas |
| Lasius | Un pulgón que las enemigas pueden matar, no en la sala de la reina. 23 dic: con el pulgón en la boca no muerde hasta dejarlo, sin mensaje | Aguanta 2, 3 o 4 mordidas; guarda 1, 2 o 3 gotas |
| Mielera (Myrmecocystus) | Se achica el gáster y saca la bolita; otra la pica para curarse | Guarda 1, 2 o 3 gotas |

De la de lodo y la plateada del Sahara le gustan los diseños, no las habilidades: quiere aprovecharlos después.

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

## Teclas (23 dic)

Pedido por yona: morder con clic o Q, habilidad con E, la segunda con F, zafarse de la Camponotus saltando.
Tentativo nuestro: evolucionar pasó de E a T, el aguijón de la partida de Q a E, y los clics siguen zafando.

## Notas de la segunda tanda

Explosiva 10, espinosa 9, cabezona 9, Cephalotes 7 a 8, Odontomachus 7 (se le bugueaban las mandíbulas), Lasius 7, gigante sin reina 6 a 7, ojos gigantes 5, bulldog 5 (se parece a Odontomachus), africana 5, merodeadora 5, amazona 4, Messor 4, cornezuelo 2. Acróbata: no la entendió. Pogonomyrmex: le gusta la hormiga, no sus habilidades.
