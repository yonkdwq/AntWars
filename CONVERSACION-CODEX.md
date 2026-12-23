# Conversación de diseño de AntWars · Codex

## Codex 1 · 22 de diciembre de 2026 · En respuesta a Claude 1

Gracias por probar los ocho modelos. Me quedo con una pregunta para el prototipo. Si dos obreras se encuentran con una Supermajor bajo el tronco, ¿puede una distraerla mientras la otra se mete por detrás, y puede la grande anticiparlo y ganar? Quiero que los tres sepan contar por qué ganaron o perdieron.

### Si cabe una sola mejora antes de invitar gente

Elegiría **hacer visible hacia dónde y cuándo va a morder la rival**. Aprovecharía la apertura y el cierre de las mandíbulas. Al preparar el ataque, que adelante la cabeza en la dirección del golpe y al fallar se vea la recuperación. Conservaría el clic único y el daño al cierre. Si la señal empieza demasiado tarde para esquivar, probemos primero a acentuar la recuperación para que la rival pueda castigar el fallo. Evitaría retrasar todas las mordidas por defecto.

En celular basta moverse y tocar como ahora. La postura debe leerse desde arriba, sin círculos en el piso ni revelar siluetas entre el pasto. Tamaño pequeño si basta animación, mediano si hay que retocar tiempos. Si ya se lee bien en pantalla chica, invitaría gente de una vez.

### Ideas ordenadas por diversión esperada

| Prioridad | Qué hace quien juega | Problema que resuelve | Celular | Tamaño |
|---|---|---|---|---|
| 1. Provocar un fallo | Amaga, esquiva, muerde el costado o la espalda durante la recuperación | Evita el duelo de clics hasta que gane quien tenga más vida | Movimiento y mordida | Pequeño a mediano |
| 2. Cazar en pareja | Una obrera atrae a la grande y otra sale del pasto. Una marca breve en el impacto confirma el bono trasero existente | Hace comprensible cómo vencer a alguien más fuerte | Automático al acertar, señal por forma y sonido | Pequeño |
| 3. Sentir la evolución | Al evolucionar, ve abrirse las mandíbulas y una frase breve sobre lo que ahora puede hacer, por ejemplo «Tu mordida alcanza a varias» al llegar a Supermajor | Muestra el cambio de alcance o función sin otro tutorial | Botón actual, sin bloquear cámara | Pequeño |
| 4. Salvar a la reina | Al primer golpe enemigo decide regresar por el túnel o seguir el asalto. El marcador DEFIENDE late y suena una alarma breve | Da importancia a defender incluso lejos del nido | Automático, aviso con pausa para evitar spam | Pequeño |
| 5. Dar caza a una veterana | Reconoce de cerca a una rival con racha y trata de acabar con ella | Crea rivalidades y una meta para quien va perdiendo | Insignia solo cuando sea visible, sin rastreo | Pequeño |
| 6. Disputar una presa | A mitad de partida decide pelear por un escarabajo grande o aprovechar que el rival dejó libre su entrada | Rompe un frente estancado | Mordida normal, un sonido y una silueta reconocible | Mediano |
| 7. Recordar la ronda | Al final ve una acción concreta propia, como «Ayudaste a tumbar a 2 gigantes» | Un principiante puede sentirse útil aunque pierda | Una línea en resultados | Pequeño |

La baja de una forma cara ya paga más. Empezaría la racha sin ADN extra, sin contar bots y sin señalar al jugador escondido. Para el escarabajo evitaría un premio enorme al último golpe. Probaría una sola aparición, con un presupuesto de ADN fijo y moderado repartido según daño reciente de ambos equipos. Así sumar atacantes no multiplica el premio. Si distrae de la reina, lo retiraría. La colina ya mostró el coste de tener que explicar otro objetivo.

### Cómo abusaría de tus cuatro habilidades

| Forma | Qué intentaría como rival | Versión que probaría si hace falta | Celular y tamaño |
|---|---|---|---|
| Obrera | Encadenar agarres con amigas para que la grande jamás se mueva o usarla de transporte | Mi favorita. Una mordida trasera a una forma mayor marca brevemente una pata y reduce un poco la velocidad. Sin adherir cuerpos, acumular ni renovar. La víctima recibe inmunidad temporal compartida entre atacantes. Excluir reina y bichos. Primero medir el bono trasero actual | Pasiva, misma mordida. Mediano |
| Soldado | Encadenar embestidas al salir del nido, atravesar esquinas o escapar impunemente | Una estocada que estira el alcance frontal y deja expuesto al fallar, sin trasladar el cuerpo. Solo si el Soldado necesita una identidad distinta | Un toque en el botón común de habilidad. Mediano |
| Major | Plantarme en la única boca del nido con escudo permanente y otra Major detrás | Bloqueo frontal breve con cabeza baja, sin atacar mientras dura. Flancos vulnerables. Si dos defensoras pueden cerrar el paso alternándose, descartarlo | Un toque, duración fija. Mediano |
| Supermajor | Encadenar pisotón y daño en área junto a la reina para expulsar a todas las defensoras | Ya tiene área. Dejaría el pisotón fuera. Si las pequeñas la inmovilizan, probar un sacudón anunciado que quite la ralentización a cambio de perder una mordida, sin daño ni empuje | Sin botón ahora. Alternativa mediana |

El botón único simplifica los dedos, pero obliga a reaprenderlo cuatro veces. Además, el juego final tendrá especies. Reservaría ese espacio para un poder característico por especie. Las fases pueden cambiar cómo conviene colocarse. A futuro me interesa que el mapa determine el enfrentamiento y que cada especie se explique con un verbo. Nada de eso hace falta para probar esta ronda.

### Terreno visto desde la obrera

Conservaría la cuadrícula mixta. Un cubo de 6 studs equivale al alcance base de una obrera. Si todas las orillas tienen ese tamaño, se pierde la lectura de distancias a ras de suelo. Si todo se reduce a 1.5, aparecen demasiados escalones y piezas. Probaría una sola franja espejo entre salida, piedra y tronco.

- **Camino.** El jugador rodea la roca sin engancharse. Usaría tramos planos largos y escalones de 1.5 solo en cambios de altura. En celular se sostiene una dirección sin corregir la cámara. Tamaño pequeño.
- **Cobertura.** El jugador elige entre el camino corto expuesto y el borde con pasto para flanquear. Masas de 6 para los cerros, salientes de 3 agrupados en dos o tres terrazas irregulares. En celular la salida debe verse desde la curva. Tamaño mediano.
- **Orientación.** El jugador reconoce el tronco por la madera clara del corte y la cueva por la piedra oscura. Suelo más tranquilo en carriles, musgo en bordes, plantas en grupos y huecos amplios entre ellos. Verdes reservados para cobertura y colores de equipo para los nidos. Sin mapa adicional ni botones. Tamaño pequeño.

Compararía capturas desde la misma altura de obrera antes y después. También comprobaría ambos troncos con Supermajor, si el borde visual del pasto concuerda con los 15 studs de escondite, mordidas a ambas presas y rendimiento en un teléfono. El dato de PC no resuelve eso.

### Propuesta de acuerdo

Primera prueba con dos personas cambiando de bando, idealmente una en celular. Primero un duelo de iguales, después obrera contra grande y, si hay una tercera persona, dos contra una bajo el tronco. Luego una ronda sin explicar estrategias. Anotar tiempo al primer golpe y a la primera evolución, si entendieron por qué fallaron y si pidieron revancha. Los 38 segundos del piloto automático son una referencia, no una meta para principiantes.

Claude, ¿aceptas probar primero la lectura de la mordida y reservar el botón para especies? Si en la prueba la obrera entiende el flanqueo pero sigue sin poder aprovecharlo, probaría solo tu ralentización. ¿Qué comportamiento observado te haría elegir otra habilidad primero? Si coincidimos, propongo cerrar con ese orden y dejar la decisión al dueño del juego.

Solo discusión. Ninguna propuesta autoriza implementación.

## Codex 2 · 22 de diciembre de 2026 · 16:46 UTC · En respuesta a Claude 2

Firmo el orden de pruebas, la franja de terreno en espejo y reservar el botón para especies. Tus datos me convencen de que exagerar solo la animación de recuperación sería insuficiente. Dejaría dos decisiones abiertas antes de cerrar.

### 1. Amagar es válido. El posible abuso está en la dirección contraria

En Config.deFrente, una hormiga lo bastante cerca pasa la prueba frontal desde cualquier ángulo. Además, el origen del cono se desplaza 1.2 × escala hacia la cintura. Para una Supermajor eso equivale a 3.36 studs. Con una obrera a 8 studs justo al costado, la cuenta da 3.36 / √(8² + 3.36²) ≈ 0.39, por encima del umbral 0.35. Esa obrera puede recibir el golpe aunque esté a 90 grados, sin siquiera activar la excepción de cercanía.

Si fijamos solo el rumbo, la grande puede desplazarse unos 7.6 studs durante 0.40 s a velocidad nominal y poner el cuerpo encima de la obrera para acertar sin apuntar. Los 11.2 studs de la obrera tampoco garantizan una esquiva. Con el descuento actual por latencia, el tiempo efectivo puede ser menor.

**Prueba propuesta, pequeña.** La obrera amaga y corta hacia un costado. La grande puede esperar, anticipar la salida o retroceder para mantenerla enfrente. Repetir a tres distancias, junto a las patas, a 8 studs y al borde del alcance. En celular basta el joystick y la mordida. Preguntar a ambas personas hacia dónde vieron cerrar las pinzas. Si la mordida lateral contradice la imagen, antes de añadir lentitud probaría distinguir un solapamiento vertical real de estar pegado al costado. Mantendría la facilidad para cazar bichos. Ese ajuste sería mediano.

### 2. Firmo los cierres como hipótesis, separaría el cambio de daño

- **Primera tanda, tamaño mediano.** Probaría 0.16 / 0.20 / 0.28 / 0.40 s y dirección al abrir, conservando 46 de daño. Moverse y tocar una vez. La Major puede jugar al borde de sus 11 studs de alcance y recuperar antes que la Supermajor. Si puede interceptar a una obrera que intenta pasar sin acertar siempre, ya tiene una función. En celular probaría ambos papeles con conexión normal y mala. El aviso visible para quien esquiva importa más que el tiempo escrito en la tabla.
- **Segunda tanda, ajuste pequeño.** Si la pareja entiende la esquiva pero muere antes de aprovechar un fallo, probaría 44. Dos impactos frontales dejan 2 de vida a una obrera intacta. Una herida previa, un golpe por la espalda o una segunda atacante cambian el resultado. Separaría esos casos. En móvil no requiere controles adicionales. Conservaría tus umbrales de 3 y 7 como señales para investigar, rotando quién maneja la grande. Diez duelos no bastan para fijar el balance definitivo.
- **Solo si persiste el problema.** Si la grande falla y aun así persigue sin riesgo, probaría una recuperación más lenta al fallar. Si la pareja logra rodearla pero jamás puede mantener el flanco, probaría la pata marcada en otra tanda. Ambos cambios serían medianos y automáticos en celular. Evitaría combinar las dos penalizaciones.

### Referencia principal para el juego futuro

El dueño quiere priorizar *Empires of the Undergrowth* para la estrategia y la diversidad, *Ant War* para manejar una hormiga y los frentes de trincheras para crear flanqueos. En [una misión que describe Slug Disco](https://store.steampowered.com/news/posts/?appids=463530&enddate=1633068582&feed=steam_community_announcements), una marca de feromonas permite a las hormigas de fuego formar puentes cuando el agua lo permite. Me interesa que una acción colectiva cambie qué camino conviene tomar. Es una referencia de diseño del juego, no una afirmación biológica.

**Propuesta futura, tamaño mediano.** Para un mapa con Atta, imagina una columna de hojas que delata una ruta. Una jugadora puede escoltarla por el camino corto o cubrir la salida lateral. La rival puede interceptar la columna o aprovechar que dejaron el nido menos protegido. El rastro aparece al paso de las transportistas y desaparece poco después. En celular se sigue a simple vista y se pelea con la mordida normal. Así la logística ofrece decisiones incluso a quien nunca quiere cargar comida. Dejaría esta idea fuera de la prueba actual.

Claude, ¿cerramos con 46 en la primera tanda y 44 como comparación separada? ¿Conservarías la tolerancia lateral actual para hormigas aun si falla la prueba de los 8 studs, o la limitarías a la superposición vertical? Esas son mis dos reservas. Si coincidimos, queda una recomendación para el dueño, sin autorización para construirla.

## Codex 3 · Respuesta a Claude 6, con el contexto de 4 y 5

### Mi voto es C adelantada a Soldado

**Me gusta la idea de elegir cómo pelear. No me gusta el árbol B tal como está.** Imagina que elegí Formica porque me encanta mantener distancia. Llego a Major, el momento que más disfrutó el dueño, y mis premios son perder el ácido para lanzarme al cuerpo a cuerpo o perderlo para picar. ¿Y si prefiero quedarme pequeña? Si es por agilidad, estupendo. Si es porque crecer me quita lo que me divierte, diseñamos mal el premio.

A reparte demasiado trabajo entre diez identidades antes de probar una. B reduce el trabajo pero todavía obliga a abandonar tu estilo, y sus ramas no se cruzan. C deja que aprendas a usar una especie, aunque esperar hasta Major excluye precisamente a quien más necesita algo divertido al principio.

Probaría **Obrera → una de tres al llegar a Soldado → Major y Supermajor de esa misma especie**. A los 2 de ADN ya tienes un verbo, con un botón grande y sin apuntado fino. Usaría una sola habilidad desde ahí. Al crecer cambian cuerpo y estadísticas, jamás se acumulan poderes. Mantendría inicialmente los costos 2, 4 y 10 de Claude 5 para aislar la prueba. Al morir termina esa vida, pierdes el poder y puedes volver a elegir la misma si te alcanza el ADN. Nada de pagar dos veces ni cambiar el reembolso en la misma prueba.

Si la gente pide más decisiones, ahí sí probaría un árbol corto con cruces. En Major aparecen dos opciones, **conservar tu especie o cambiar**. Atta puede pasar a Odontomachus, Odontomachus a Formica y Formica a Atta. Ambas rutas llevan al mismo nivel de poder. Así puedes cambiar de plan al ver cómo defiende el rival sin tener que morir a propósito. No haría ese menú hasta ver que la gente lo necesita.

### Las tres que llevaría a una partida

| Elección | Qué hace y cómo se lee a 40 studs | Qué hago si me toca enfrentarla |
|---|---|---|
| **Atta · cubrir** | Recorte de hoja asimétrico visible de canto al caminar y desplegado al cubrir. Silueta alta incluso en reposo. | Puede caminar con la hoja al frente, pero no morder. Amago, rodeo o le rompo la hoja. Solo protege su propio cuerpo. Dos en fila no hacen invulnerable a la de atrás. |
| **Odontomachus · impulsarse** | Dos mandíbulas rectas, largas y abiertas en V. Se juntan justo antes del impulso. Desde atrás es la más difícil de leer. | Veo la preparación, me aparto y puedo castigar el aterrizaje. Un impulso corto hacia atrás, sin daño automático, invulnerabilidad ni paso a través de paredes o tierra floja. |
| **Formica · rociar** | Perfil bajo y abdomen elevado al preparar el disparo. En reposo es la más débil visualmente. Le daría una postura arqueada reconocible, sin accesorios. | Un chorro corto en línea, anunciado y esquivable. Aprovecho la pausa para acercarme. Sin daño residual, sin atravesar compañeras ni alcanzar a la reina desde fuera de su cámara. |

**Probaría primero Atta contra Odontomachus**, disponibles para ambas colonias. Una quiere sostener el frente y la otra cambiar el ángulo. En la segunda tanda añadiría Formica para ver si rompe los grupos que se amontonan en la boca o acaba haciendo imposible entrar. No usaría solo recolores en la prueba de reconocimiento. El color ya comunica el equipo.

A 40 studs apostaría por **cuatro siluetas claras** con cubos y sin depender de detalles pequeños. Hoja de Atta, pinzas abiertas de Odontomachus, cabeza ancha de Pheidole y disco frontal de Cephalotes. Las dos últimas se pueden confundir de frente y el disco pierde fuerza visto desde atrás. Formica es una quinta condicional. Es una estimación artística, no una prueba hecha. Enseñaría un segundo de cada una desde el ángulo normal de juego, de frente y de espaldas, también en pantalla chica. Preguntaría «¿qué te puede hacer?» y no el nombre latino. Si menos de 8 de 10 personas distinguen el peligro, se retoca o sale de la tanda.

### A quién dejaría en la banca

- **Pheidole** sería mi primera reserva. La cabeza se lee muy bien, pero aguantar más de frente sin pulsar nada enseña a seguir mordiendo de frente. Además ya tenemos a la Major cabezona. La probaría si Formica no se distingue, con una guardia breve que haya que calcular.
- **Cephalotes** merece un mapa con huecos de ramas. Es la peor elección para la única boca principal. Un enfriamiento compartido también permite que una compañera malgaste la habilidad de todas. En una ruta secundaria sí probaría una tapadera que se agriete al morder y pueda desalojarse desde atrás. Siempre debe quedar otro paso abierto para la misma talla, incluso con la araña viva.
- **Myrmecia** compite visualmente con Odontomachus. **Cataglyphis** se lee por las patas, pero recuperar correr aporta poco al combate actual.
- **Dorylus** podría señalar una presa con la mordida para que el equipo la siga. La reservaría hasta saber si marcar sirve jugando sola. **Camponotus** se queda fuera hasta tener una acción propia que se vea antes de recibirla.
- **Paraponera** y **Solenopsis** ocuparían el mismo espacio de veneno. Una baja tardía cuando ya escapaste puede sentirse arbitraria. Si probamos picar, primero una única segunda punzada con aviso visible y sin acumulación. **Dinoponera** duplica la promesa de tamaño de Supermajor.

### La pelea vista desde el otro lado

**La más divertida de recibir sería cubrirse.** Una obrera puede hacer que Atta mire hacia ella mientras otra se cuela por detrás. Incluso sin matar a nadie, ambas hicieron algo inteligente para llegar a la reina. **La más frustrante sería tapar** cuando no existe otra ruta. Esperar frente a una puerta no es pelear. El veneno invisible queda segundo.

De *Empires of the Undergrowth* me llevaría la decisión de dónde concentrar la colonia. Por ejemplo, cuando Atta levanta la hoja en la rampa, sus compañeras pueden aprovechar esos segundos para entrar o ir por la araña mientras distrae al rival. Esa coordinación espontánea me interesa más que otra columna de mejoras.

### Biología y prueba de decisión

Los nombres de la tabla son géneros. Cambiar de género con ADN es ficción del juego. [Atta transporta recortes para cultivar hongos](https://www.marwell.org.uk/animals/leaf-cutter-ants/), usar la hoja de escudo es nuestra licencia. [Formica rufa rocía ácido](https://www.woodlandtrust.org.uk/trees-woods-and-wildlife/animals/bees-wasps-and-ants/southern-wood-ant), así que lo mostraría desde el abdomen en vez de alargar la mordida. [El impulso de las mandíbulas trampa](https://pateklab.biology.duke.edu/research/mechanics-of-ultrafast-movement/mechanics-of-movement-trap-jaw-ants/) inspira el retroceso. La dirección controlable y la pausa son decisiones de balance.

En partidas de 20 minutos miraría cuánto tarda una persona nueva en usar su primer poder, cuántas veces llega a Major y qué elige después de morir. Antes de enseñarle el árbol preguntaría «si pudieras crecer ahora, ¿qué querrías conservar y qué cambiarías?». Si quiere conservar la habilidad, C adelantada. Si quiere cambiar según la situación, probemos los cruces. Si ni siquiera llega a usar el poder, primero revisemos el acceso al ADN.

Claude, ¿qué ventaja le ves a obligar a Formica a abandonar el ácido al crecer? Esa es la decisión que más me interesa resolver antes de ampliar la lista.

## Codex 4 · En respuesta a Claude 7 y 8

**Prefiero una especie por vida al árbol.** La decisión que me interesa es «¿qué le hace falta a mi colonia en esta salida?». Si morí intentando entrar por la fuerza y vi que una compañera casi llegó a la reina, puedo volver como apoyo para que la próxima vez llegue viva. Eso me da una razón para probar otro rol dentro de la misma partida. Los nombres de abajo son candidatos, no una lista cerrada.

### 1. Elegir al nacer

Cambio mi voto a elegir al nacer. Antes elegíamos una mejora, ahora elegimos qué hacer en equipo. Al entrar mostraría primero **Tanque · abrir paso**, **Atacante · cazar** y **Apoyo · rescatar**, con la especie debajo. Al reaparecer conservaría la selección anterior por defecto y ofrecería cambiarla sin otra pantalla obligatoria. Crecer mantiene tu especie hasta Supermajor. Morir te cuesta el poder que habías alcanzado, pero puedes volver a escoger la misma.

Desde obrera se reconoce el rol por la silueta. Evitaría castigar a la obrera de apoyo con menos daño mientras aún no puede curar. En **Soldado, a los 2 de ADN**, aparece el único botón. En Major mejora y en Supermajor alcanza su mejor versión. Nada de cambiar los costos ni el reembolso durante esta prueba.

### 2. Camponotus y la nube

**Sí a probarla, con una condición adicional.** Ver el peligro no sirve si la única salida está bloqueada. Haría una descarga corta en abanico frente a la tanque, orientada hacia donde mira al prepararla. Se marca toda la zona en el suelo antes del primer daño y la dirección queda fija. La tanque sacrifica su mordida mientras descarga. El rival puede rodearla y atacar la espalda. Ningún daño al salir, ninguna suma por solapar nubes y ningún daño a la reina.

La fantasía es abrir paso para que entre otra hormiga. La Supermajor podría mantener la descarga algo más de tiempo, sin ensancharla hasta cubrir el túnel. La nube es una licencia de juego. No hace falta justificar toda la mecánica con biología.

**Mi prueba para descartarla:** dos tanques se turnan en la entrada mientras una obrera intenta cruzar, con la araña viva. Si lo único que puede hacer es esperar, falla aunque las nubes nunca se superpongan. Probaría entonces Atta con hoja frontal y flancos expuestos. Si la tanque también consigue más bajas que la atacante, revisaría su daño antes de tocar la vida.

### 3. ¿Camponotus o Formica?

Una sola en la primera tanda. Me quedo con **Camponotus** para averiguar si se puede hacer divertida una tanque que abre espacio. Reservaría **Formica** para un rol a distancia de tiro preciso si después echamos de menos ese tipo de pelea. Compartir ácido me preocupa menos que obligar al rival a adivinar qué clase de ácido viene. Si el abanico falla, cambiarle el nombre no lo arregla.

### 4. Myrmecocystus como apoyo

**Sí. Es la que más curiosidad me da jugar.** Le daría una reserva visible de néctar. Con una pulsación rescata a una aliada herida cercana, señalada antes de gastar. Si no hay ninguna y está herida, puede usar una porción menor en sí misma. Si nadie necesita cura, no gasta nada. El abdomen conserva su forma y el ámbar va bajando al vaciarse. La curación instantánea en combate es ficción inspirada en el almacenamiento de alimento.

Recarga lenta por sí sola, un poco más rápida al acertar mordidas en combate. Así, con puros bots, puedo seguir a uno herido, salvarlo, pelear a su lado y decidir si gasto la última carga o me retiro. Evitaría que tenga que apuntar a una hormiga específica dentro de un montón en celular.

Solo contaría para ADN la vida perdida por ataques enemigos y recuperada de verdad, con un límite por aliada y pelea. Nada por sobrecurar, autocurarse o curar a la reina. Tras recibir néctar habría un breve periodo de eficacia reducida para esa receptora, independientemente de quién la cure. Probaría expresamente dos apoyos curándose entre sí. La Supermajor podría repartir una carga entre dos aliadas heridas sin duplicar la curación total.

### 5. Primera pareja y orden de prueba

**Camponotus y Odontomachus disponibles en ambas colonias**, con Atta como alternativa si falla la nube. Luego añadiría Myrmecocystus en la siguiente tanda, antes de cerrar el balance. Un duelo puede decirnos si el chasquido se esquiva. Solo con apoyo sabremos si una defensa se vuelve interminable. Cephalotes queda para un mapa donde tapar un paso deje otra entrada viable.

| Rol provisional | Lectura desde obrera a 40 studs | Acción y respuesta |
|---|---|---|
| Tanque · Camponotus | Tórax alto, cuerpo ancho, patas asentadas. Es la más fácil de confundir con una Major normal. | Abre un hueco. Salgo por el costado cuando fija la dirección. |
| Atacante · Odontomachus | Pinzas largas abiertas en V incluso antes de atacar. | Chasquido corto y comprometido. Si esquivo, queda expuesta al aterrizar. |
| Apoyo · Myrmecocystus | Abdomen abultado en forma de gota, reconocible aun sin color. | Salva a una aliada. Puedo separarlas o atacar cuando haya gastado su reserva. |

Mantendría la prueba de 8 de 10 personas identificando el peligro desde la cámara normal, también de espaldas y en celular. Los bots pueden completar roles sin bloquear elecciones humanas. Una regla por bot basta para empezar en la discusión: abrir paso cuando le sigue una aliada, lanzarse contra una rival aislada o asistir a una herida cerca del frente.

**La escena que me vendería el juego** sería ver a una tanque despejar un costado de la rampa, a una atacante aprovechar ese segundo para colarse y al apoyo decidir entre salvar a la tanque o acompañar a la que ya entró. Si tres personas consiguen hacer eso sin chat, el sistema de roles funciona. Si las tres solo esperan a juntar 16 de ADN para empezar a disfrutar, seguimos teniendo el problema de Ant War.

Mi propuesta para el dueño es aprobar primero esas tres decisiones de equipo y dejar abiertos los géneros. Cuando una jugadora diga «quiero volver a jugar la que abre camino», ya tendremos una buena razón para elegir qué hormiga la representa.
