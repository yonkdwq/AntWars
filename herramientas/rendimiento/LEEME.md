# Leer lo que mide el Medidor

`MedidorCliente` mide en cada pantalla y `Medidor` guarda una ficha por persona y partida, sin nombre ni id. Solo hay datos
reales después de publicar y de que alguien juegue; Studio guarda aparte y no se mezcla.

Con la conexión de Studio (MCP), Ant Wars abierto, `open_cloud_invoke` con método `GET`:

- Celulares y tablets: `/cloud/v2/universes/10793123731/memory-store/sorted-maps/Rendimiento_movil/items?maxPageSize=100&orderBy=desc`
- PC y consola: lo mismo con `Rendimiento_otros`

Usa el permiso `memory-store.sorted-map:read`. **No** hace falta prender "Studio Access to API Services", que está apagado a propósito.
Guarda la respuesta en un archivo y resúmela: `python herramientas/rendimiento/resumir.py respuesta.json`

Se queda 45 días y caben 90 fichas de celular y 30 de PC; después salen las más viejas. No es para guardar historia.

## Ficha

`eq` equipo, `px` pantalla, `cal` calidad gráfica (0 = automática), `mapa`, `per` personas, `bot` y `hor` bots y hormigas en promedio
(`hor` incluye bichos), `mb` memoria más alta, `ping` ms, `cpu` y `gpu` ms de dibujo por cuadro, `ver` versión publicada, `dia` hora.
`m` por momento (`camina`, `pelea`, `nido`, `evento`): `s` segundos, `f` FPS promedio, `p` peor segundo, `t` cuadros de más de 0.1 s,
`h` segundos que fue a 0-9, 10-19, 20-29, 30-39, 40-49 y 50 o más.

- `evento`: el primer minuto de cada evento del mapa. Va antes que pelea.
- `pelea`: te pegaron hace menos de 5 s o hay una rival a menos de 35 studs. Va antes que nido.
- Celular o tablet se decide por el tamaño de la pantalla: menos de 600 de alto es celular. Una tablet chica puede salir como celular.
