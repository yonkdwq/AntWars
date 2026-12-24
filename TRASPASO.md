# Traspaso a la sesión local (24 de diciembre de 2026)

Mantén este archivo corto: borra lo que ya no aplique. Los números de cada hormiga viven arriba de `src/lab/especies/*.lua` y en `src/lab/RETRO.md`.

## Dónde vamos

La sexta tanda está publicada. El código es el del commit `7a3ac8f` de `claude/superficie`; los cambios posteriores hasta este archivo son solo documentos y herramientas. Falta la opinión de la persona después de jugarla.

Trae: aguijones y boquilla sin la "vela", embestida de la Cabezona, escudo grande de la Tortuga con una sola barra, aviso de la Atta, brillo de la Bala, Legionaria, Mielera y Lasius nuevas, y rebalance de las 15.

## Sigue

1. **PR 38 de Chat (`codex/pulido-seis`):** pulido visual de seis especies (Camponotus, Cephalotes, Colobopsis, Eciton, Formica y Oecophylla). Chat dice que está aprobado; confírmalo con la persona antes de juntarlo. Se hizo antes de los últimos cambios: puede chocar con la boquilla de la Formica, con la Tortuga y con la Legionaria. Conserva los números y habilidades vigentes y toma solo el modelo.
2. En celulares de pantalla muy bajita, un aviso largo se encima con EVOLUCIONAR (`src/Cliente.lua`). Idea: bajar el renglón de avisos.
3. Los letreros de rivales se enciman si están muy amontonadas.

## Sin probar

- Celular real y varias personas a la vez.
- El brillo de la Bala y la Lasius invisible, vistos desde la pantalla de otra persona.
- Una bot Legionaria usando su habilidad.
- La Tortuga Supermajor tapada empujó menos de lo escrito (2.2 studs contra 5.5) con un muñeco; no se sabe la causa.

## Decidido por la persona

- **15 hormigas**, abiertas desde el inicio, máximo 3 iguales por colonia. La obrera no tiene habilidad y mejora por casta. Las demás de la zona de pruebas no están en el juego, pero no se borran.
- Partidas de 18 min. En celular, solo horizontal. Los mapas **no** se turnan: solo el botón MAPA.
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

## Propuesto, sin respuesta: no hacerlo sin permiso

- Habilidades contra la reina al 50 % (hoy 30 %) con la reina en 2250 de vida.
- Desbloqueos, misiones diarias, votación de mapas, más mapas, agrandar Río seco.
- Música de alarma cuando atacan a la reina. No le gustaron los audios de Roblox que oyó, ni el latido; quiere que se sienta alarma y que la reina suene a insecto.
- Archivar la experiencia sobrante de pruebas.

## A vigilar cuando juegue

- Formica floja en equipo y fuerte en campo abierto; Tortuga muy fuerte de frente.
- Mielera floja sola y buena en equipo.
- De los mapas, preguntarle: ¿tamaño correcto?, ¿dan ganas de ir a los lados?, ¿pierde de vista a la gente?
