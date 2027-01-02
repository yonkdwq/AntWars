-- Todos los números de balance viven aquí. Cambia esto para probar.
local Config = {}

Config.DURACION_PARTIDA = 900 -- segundos (15 minutos: empieza de día, atardece y acaba de noche)
Config.ENTRE_PARTIDAS = 24 -- segundos entre una partida y otra: los premios duran unos 14 y lo demás es para votar el mapa que sigue
-- segundos del menú entre votación y partida: escoges hormiga y equipo, y quien ya le dio JUGAR espera quieto en su nido. 0 lo apaga y la partida empieza como antes, sin menú
Config.MENU = 10
-- Cielo.lua: un solo día por partida, con tres momentos que se quedan quietos. Todo lo que cambia entre ellos va aquí
Config.CIELO = {
	atardece = { 300, 420 }, anochece = { 540, 600 }, -- segundos de partida en que empieza y termina cada cambio; fuera de ahí la luz no se mueve
	deDia = { lejos = Color3.fromRGB(104, 128, 150), hora = 14.2, sol = 2, afuera = Color3.fromRGB(134, 133, 134), sombra = Color3.fromRGB(116, 114, 114), niebla = 0.5, bruma = 3, aire = Color3.fromRGB(212, 206, 192), fondo = Color3.fromRGB(178, 170, 152), tinte = Color3.fromRGB(255, 251, 244) },
	-- niebla = a qué color se va el horizonte de cada mapa, y cuánto. Durazno, no naranja vivo: ese es el contorno de las rivales
	deTarde = { hora = 17.1, sol = 2.1, afuera = Color3.fromRGB(146, 120, 118), sombra = Color3.fromRGB(122, 104, 116), niebla = Color3.fromRGB(230, 148, 118), cuanto = 0.55, tinte = Color3.fromRGB(255, 230, 204), sombrea = 0.35 },
	-- El azul de Roblox no se pinta de atardecer: se tapa con el color de la niebla. { altura: 0 = horizonte y 1 = casi arriba de ti, cuánto tapa }
	cielo = { { 0, 1 }, { 0.08, 1 }, { 0.2, 0.82 }, { 0.35, 0.6 }, { 0.55, 0.34 }, { 0.78, 0.12 }, { 1, 0 } },
	ocaso = 18.3, luna = 50, -- el reloj del cielo llega a "ocaso" 10 segundos antes de que acabe de anochecer; la luna sube en los siguientes "luna"
	deNoche = { lejos = Color3.fromRGB(26, 40, 84), hora = 24, sol = 1.3, afuera = Color3.fromRGB(106, 120, 164), sombra = Color3.fromRGB(96, 108, 148), niebla = 0.42, bruma = 2.3, aire = Color3.fromRGB(98, 108, 138), fondo = Color3.fromRGB(70, 80, 112), tinte = Color3.fromRGB(240, 243, 255) },
	-- "afuera" es la luz de la sombra al aire libre y "sombra" la de lo tapado. Entre más bajas, más volumen; nunca más bajas de noche que lo que deja ver
	adentro = Color3.fromRGB(134, 124, 114), -- luz pareja de nidos y cuevas; no cambia de noche
	color = 0.14, contraste = 0.07, -- qué tan vivos salen los colores y qué tanto se separan claros y oscuros
	brillo = 0.05, -- reflejo del cuerpo de hormigas y bichos: poquito, para que no se vean de cartón
	abajo = 0.3, -- bajo tierra queda esta parte de la niebla: el nido se ve limpio y por la boca se alcanza a ver el cielo y las siluetas
	hondo = -16, alto = 3, -- entre estas alturas de la cámara la luz y la niebla cambian poco a poco, conforme subes la rampa
	bosque = 0.6, -- en los mapas de bosque hay esta parte de la niebla: son más grandes y hay que ver quién viene
	focos = 0.45, -- cuánto alumbran los hongos: más alto hace manchas
}
Config.HORMIGAS_POR_COLONIA = 8 -- personas y bots juntos: los bots rellenan lo que falte
-- cómo piensan los bots
Config.BOT = {
	vista = 40, ayuda = 58, -- studs a los que nota a una enemiga, y a una que ya está peleando
	herida = 0.35, sana = 0.85, -- con menos de esta vida se regresa a curarse; con esta otra vuelve a salir
	asalto = 0.6, -- cuántas van directo por la reina: no se quedan a pelear en medio
	guardias = 1, -- cuántas se quedan siempre con su reina, de Soldado para arriba (ninguna si la colonia solo tiene un bot). Con 2, una persona sola casi nunca gana
	alarma = 62, -- studs: con una enemiga así de cerca de su reina, las demás regresan a defenderla sin esperar a que la muerda
	defensoras = 5, -- cuántas la defienden a la vez, cuando mucho: dos más que las que atacan
	grupo = 3, espera = 9, -- compañeras que espera antes de entrar al nido enemigo, y segundos máximos. Mientras, ronda por ahí
	escuadra = 3, junta = 10, -- al salir de su nido se juntan tantas (o pasan tantos segundos) y se van juntas por el mismo camino
	esquiva = 0.3, -- de cada 10 habilidades que ve venir, cuántas trata de esquivar (0.3 = tres)
	vida = 0.85, dano = 0.8, lenta = 4, -- contra una jugadora de su forma: parte de la vida y del daño, y studs por segundo de menos
	reina = 0.25, apoyo = 0.6, -- parte de su daño que le hacen a la reina: solas, y con una persona de su colonia cerca
	renace = 6, -- segundos extra que tarda en volver: da tiempo a que un ataque sirva de algo
	habilidad = 0.7, -- parte del daño de sus habilidades
	miedo = 1.7, -- cuántas veces más fuerte tiene que ser el grupo enemigo para que se eche para atrás
	escolta = 2, -- cuántas acompañan a cada persona de su colonia cuando anda fuera del nido
	presa = 45, -- studs a los que se desvía por un pulgón o un escarabajo si no hay pelea
	cansancio = 7, -- segundos persiguiendo a alguien sin morderla antes de dejarla ir
	paso = 16, prisa = 3, -- las que van por la reina: studs a los que atacan a quien se cruce, y su cansancio
}
-- presas. Cada una vive en su zona: si te alejas, deja de seguirte y regresa
Config.BICHOS = { -- los dos escarabajos son para que una Obrera sola junte ADN: cualquiera de las 15 les gana
	pulgon = { nombre = "pulgón", vida = 20, valor = 0.25, velocidad = 9, escala = 0.9, color = Color3.fromRGB(125, 170, 70) },
	escarabajo = { nombre = "escarabajo", vida = 55, valor = 0.5, velocidad = 15, escala = 1.7, dano = 5, color = Color3.fromRGB(190, 135, 40) },
	-- vive en el tronco: más grande, oscuro y difícil de matar
	acorazado = { nombre = "escarabajo acorazado", vida = 75, valor = 0.75, velocidad = 14, escala = 2.1, dano = 6, molde = "Escarabajo", tinte = Color3.fromRGB(74, 76, 40), color = Color3.fromRGB(74, 76, 40) },
	-- cuida la cueva: hasta que muere, la tierra floja de los túneles no se puede romper. No vuelve en esa ronda
	arana = { nombre = "la araña", vida = 420, valor = 4, velocidad = 17, escala = 3.2, dano = 18, espera = 1.3, alcance = 11, alerta = 28, persigue = 40, molde = "Arana", unica = true, color = Color3.fromRGB(74, 58, 54) },
}
-- las termitas son los escarabajos del mapa Sabana: mismo ADN, vida y daño, otra figura. Si cambian unos, cambian las otras
for nueva, d in { termita = { "escarabajo", "termita", "Termita" }, termitaSoldado = { "acorazado", "termita soldado", "TermitaSoldado" } } do
	local b = table.clone(Config.BICHOS[d[1]])
	b.nombre, b.molde, b.tinte, b.color = d[2], d[3], nil, Color3.fromRGB(222, 200, 150)
	Config.BICHOS[nueva] = b
end
-- las que salen en el evento de la Sabana: más duras y bravas que las de siempre, y dan menos porque no se acaban.
-- La supermajor es la misma figura de la soldado, más grande
for nueva, d in {
	termitaMarcha = { "termita", 80, 8, 0.5 },
	termitaMarchaSoldado = { "termitaSoldado", 120, 12, 0.75 },
	termitaMarchaMayor = { "termitaSoldado", 280, 20, 1.5, escala = 3.4, velocidad = 21, espera = 1.4, alcance = 9, nombre = "termita supermajor" },
} do
	local b = table.clone(Config.BICHOS[d[1]])
	b.vida, b.dano, b.valor = d[2], d[3], d[4]
	b.contra = { 1, 1.5, 2, 2.5 } -- por cuánto se multiplica su mordida según la forma de la víctima: a las grandes les pegan más
	b.escala, b.velocidad, b.espera, b.alcance, b.nombre = d.escala or b.escala, d.velocidad or b.velocidad, d.espera, d.alcance, d.nombre or b.nombre
	Config.BICHOS[nueva] = b
end
-- Eventos de cada mapa (EventosMapa.lua en el servidor, EventoCliente.lua en pantalla). El mapa dice cuál le toca con EVENTO
Config.EVENTOS = {
	inicio = 240, cada = 150, aviso = 20, -- segundos de partida en que empieza, cada cuánto se repite y con cuánta anticipación se avisa
	rio = { veces = 1, sube = 12, hondo = 2.5, ola = 5, -- segundos que tarda en crecer, studs de agua en que ya nadas y segundos que tarda la ola en recorrer el cauce
		nado = 0.5, jala = 5, gana = 9 }, -- parte de tu paso al nadar, studs/s de la corriente pegada a la orilla, y cuánto más rápido que tú va lejos de ella
	-- forrajean por oleadas: segundos que dura cada una, una cada tantos segundos y cuántas obreras a la vez. Van por comida al hoyo y la cargan al termitero.
	-- Las obreras se defienden y, si les pasas pegado, te dan una mordida sin dejar su camino ("roza" = studs, "otra" = segundos para volver a darla). "carril" = qué tan separadas van las que van de las que vienen, en bloques
	termitas = { veces = 3, juntas = 3, -- las que cuidan que persiguen a la misma a la vez: las demás la dejan pasar
		dura = 45, cadaUna = 0.6, obreras = 18, carril = 0.6, roza = 4, otra = 5,
		-- las que cuidan, a los lados del camino: { u desde el centro del camino, v }. alerta = studs a los que atacan, seAleja = cuánto se salen de su lugar
		soldados = { alerta = 18, seAleja = 26, { 1.9, 13 }, { -1.9, 9.5 }, { 1.9, 5.5 }, { -1.9, 1 }, { 1.9, -2.5 }, { -1.9, -6 }, { 1.9, -9.5 }, { -1.9, 16 }, { 1.9, 9.2 }, { -1.9, 5.2 }, { 1.9, 1.5 }, { -1.9, -2.4 } },
		mayores = { alerta = 28, seAleja = 32, { -3.1, 5.2 }, { 3.1, 1.5 }, { 3.1, 9.5 }, { -3.1, -3.5 }, { 3.1, -6 } },
		junta = 6, luego = 0.1 }, -- ADN que cada persona puede sacarles por partida, y lo que da cada una después
	arena = { veces = 3, entra = 8, densa = 17, sale = 5, ve = 22, bots = 0.25, freno = 0.4, sinMarcas = 0.15 }, -- segundos, studs que alcanzas a ver más allá de tu hormiga, parte de su vista que les queda a los bots, velocidad que pierde quien anda afuera, y desde qué tan densa se apagan los colores de equipo
	migajas = { veces = 3, porLado = 3, valor = 1, cae = 3, sombra = 8, bots = 10, dura = 90 }, -- segundos: lo que tarda en caer, cuánto antes se ve su sombra, cuándo empiezan a buscarlas los bots y cuándo se quitan
}
-- la orilla del río más cercana a "p": la del lado de la colonia 1 o 2. Se escoge al caer y ya no cambia hasta salir: así nadie cruza nadando
function Config.orillaCerca(p)
	local u, v = (p.X + p.Z) / math.sqrt(2) / Config.BLOQUE, (p.X - p.Z) / math.sqrt(2) / Config.BLOQUE
	return if select(3, Config.RIO_CRECE.corriente(1, u, v)) < select(3, Config.RIO_CRECE.corriente(2, u, v)) then 1 else 2
end
-- nadar en el río crecido: flotas, avanzas despacio y la corriente te lleva a la orilla del lado de la colonia "c". Pegada a ella jala poquito;
-- a unos pasos ya le gana a cualquiera, así que por el agua no se cruza. Lo usan el servidor (bots) y el cliente (tu hormiga).
-- quiere = hacia dónde camina (0 a 1), t = segundos desde que creció, ya = venía nadando. Regresa la velocidad, o nil si no está en el agua
function Config.nadar(raiz, c, escala, paso, quiere, t, ya, filtro)
	local RIO, D, p, nivel = Config.RIO_CRECE, Config.EVENTOS.rio, raiz.Position, Config.crecida(t)
	local pies = p.Y - 1.5 * escala
	if p.Y < -14 or pies > nivel + (if ya then 2 else -D.hondo) then return nil end -- más abajo ya es la cueva, que no se inunda
	local u, v = (p.X + p.Z) / math.sqrt(2) / Config.BLOQUE, (p.X - p.Z) / math.sqrt(2) / Config.BLOQUE
	if v < Config.ola(t) or not RIO.enAgua(u, v) then return nil end -- la ola todavía no llega ahí
	local a, b, lejos = RIO.corriente(c, u, v)
	local orilla = Vector3.new((a + b) / math.sqrt(2), 0, (a - b) / math.sqrt(2))
	local nada = math.min(paso, 32) * D.nado
	local jala = D.jala + (math.max(nada, 11) + D.gana - D.jala) * math.clamp((lejos - 1) / 4, 0, 1)
	local vel = orilla * jala + quiere * nada
	local sube = math.clamp((nivel - 0.35 + 0.5 * escala - p.Y) * 5, -14, 12) + 1.6 -- medio cuerpo adentro; lo que sobra compensa la gravedad de un cuadro
	-- debajo de un puente la orilla no tiene salida: por en medio del cauce te saca de lado y ya libre te lleva.
	-- Hacia el centro del mapa; si ya ibas saliendo del lado de la presa, por ahí
	local deLado = math.abs(v) - RIO.puente.v
	local fuera = math.abs(deLado) - (RIO.puente.medio + 0.3 * escala + 0.4)
	local bajoPuente = fuera < 0
	if bajoPuente then
		local sigue = Vector3.new(orilla.Z, 0, -orilla.X) -- a lo largo del río
		if (sigue.X - sigue.Z) * v * (if deLado > 1.2 then -1 else 1) > 0 then sigue = -sigue end
		vel = sigue * 20 + orilla * math.clamp((lejos - 7.6) * 6, -14, 14)
		sube = math.min(sube, math.clamp((RIO.puente.techo - 1.6 * escala - p.Y) * 5, -14, 12) + 1.6) -- por abajo de los troncos
	elseif fuera < 4 then -- recién salida del puente: que se aleje, cada vez menos. Si se corta de golpe se queda pegada ahí
		vel += Vector3.new(1, 0, -1).Unit * math.sign(v) * math.sign(deLado) * 10 * (1 - fuera / 4)
	end
	local trepa = lejos < 5 and not bajoPuente and Config.subida(raiz, orilla, escala, filtro) -- al llegar se sale sola
	return Vector3.new(vel.X, if trepa then math.max(sube, trepa) else sube, vel.Z)
end
-- la mueve con esa velocidad. Nadando, el Humanoid no camina ni frena: su fuerza le ganaba a la corriente y la dejaba pegada a las paredes
function Config.flotar(raiz, hum, vel, quiere, dt)
	if hum:GetState() ~= Enum.HumanoidStateType.Physics then hum:ChangeState(Enum.HumanoidStateType.Physics) end
	local mira = raiz.CFrame.LookVector * Vector3.new(1, 0, 1)
	mira = if mira.Magnitude > 0.05 then mira.Unit else Vector3.new(0, 0, 1)
	if hum.AutoRotate and quiere.Magnitude > 0.1 then
		local d = mira:Lerp(quiere.Unit, 1 - math.exp(-8 * dt))
		mira = if d.Magnitude > 0.05 then d.Unit else quiere.Unit
	end
	raiz.CFrame = CFrame.lookAt(raiz.Position, raiz.Position + mira)
	raiz.AssemblyLinearVelocity, raiz.AssemblyAngularVelocity = vel, Vector3.zero
end
-- qué tan tapado está todo a los "t" segundos de empezar la tormenta: 0 nada, 1 no se ve
function Config.tormenta(t)
	local A = Config.EVENTOS.arena
	local x = if t < A.entra then t / A.entra elseif t < A.entra + A.densa then 1 else 1 - (t - A.entra - A.densa) / A.sale
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end
-- la migaja en el piso, ¿tapa el paso a esta hormiga? era = cómo estaba; p, s = lugar y escala de la hormiga; cf, tam = caja de la migaja.
-- A quien le cae encima (o crece o aparece adentro) no la empuja ni la atora: para ella sigue blanda hasta que se salga
function Config.migajaTapa(era, p, s, cf, tam)
	local l = cf:PointToObjectSpace(p)
	local x, z = math.max(0, math.abs(l.X) - tam.X / 2), math.max(0, math.abs(l.Z) - tam.Z / 2)
	if math.abs(l.Y) > tam.Y / 2 + 0.5 * s then return true end -- pasa por arriba, o ya está parada en ella
	return math.sqrt(x * x + z * z) > (if era then 0.5 * s else 1.5 * s + 0.6) -- el cuerpo que choca mide 1 de medio ancho
end
-- por dónde va la ola del río a los "t" segundos de romperse la presa, en v: de la presa (28) al otro lado. Más adelante de ella sigue seco
function Config.ola(t) return 28 - 70 * math.clamp(t / Config.EVENTOS.rio.ola, 0, 1) end
-- altura del agua del río a los "t" segundos de empezar a crecer
function Config.crecida(t)
	local x = math.clamp(t / Config.EVENTOS.rio.sube, 0, 1)
	return Config.RIO_CRECE.abajo + (Config.RIO_CRECE.arriba - Config.RIO_CRECE.abajo) * (1 - (1 - x) ^ 2)
end
Config.ZONA_ALERTA = 22 -- los que muerden atacan a la jugadora que se acerque a estos studs
Config.ZONA_PASEO = 9 -- studs que pasea alrededor de su casa
Config.ZONA_PERSIGUE = 40 -- studs de su casa hasta donde te sigue
Config.COMIDA_ACTIVA = false -- apagada; se guarda para la especie que la use
Config.COMIDAS = 22
Config.VIDA_REINA = 1500
Config.DANO_REINA = 30 -- cada mordida de la reina, a todas las que tenga enfrente
Config.REINA_FINAL = { segundos = 300, dano = 2 } -- en el último tramo de la partida las dos reinas reciben este tanto más de daño (1 = igual que siempre)
-- cuando cae una reina, antes de los premios (CineReina.lua). Segundos desde la última mordida
Config.CINE_REINA = {
	oscurece = 0.5, negra = 1.8, -- suenan los tambores con todo congelado, y de aquí a aquí se va el color y se oscurece la pantalla desde las orillas
	prepara = 1.2, -- se ponen las luces de la reina y se copian las que la mataron; al quedar en negro la cámara brinca con ella
	entra = 2.25, aclara = 0.35, llega = 3.6, -- cuándo se empieza a ver, en cuánto se aclara, y hasta cuándo se acerca la cámara sin cortes
	tambor = 2.35, -- otra vez los tambores, cuando ya se ve la reina
	pelicula = { { 0, 0 }, { 2.25, 0 }, { 6.6, 2.4 } }, -- { segundo de verdad, segundo de la animación }: congelada y luego en cámara lenta, siempre al mismo ritmo (yona la probó casi normal y se sentía rapidísima). En 1.36 toca el piso
	velo = 1, tapa = 1, -- qué tan transparentes se ven las demás hormigas, y las que quedan justo entre la cámara y la reina (1 = no se ven)
	abre = 1.7, -- lo que tarda la cámara en abrirse para ver caer el cuerpo
	sube = 5.3, -- ya en el piso, la cámara se eleva de aquí a que se cierra la pantalla
	rematan = 5, recientes = 25, -- cuántas de las que la mordieron salen atrás de ella, y hace cuántos segundos a lo más
	musica = 5.1, -- a los tantos segundos entra la música de victoria o derrota, subiendo poco a poco: cuando ya cayó
	cierra = 7.5, -- cuándo se empieza a cerrar la pantalla
	dura = 8.6, -- lo que se suma a la espera entre partidas para que alcance el tiempo de escoger
}
Config.REINA_VISTA = 45 -- studs en los que nota enemigas y voltea hacia donde hay más
Config.REINA_GIRO = 75 -- grados por segundo
Config.MODELOS_NUEVOS = true -- false regresa las hormigas de piezas simples

Config.CURA, Config.CURA_ESPERA = 0.2, 3 -- en tu nido: parte de tu vida por segundo, y segundos sin que te peguen para que empiece
-- al evolucionar: con la vida completa llegas al máximo nuevo; si te falta, te quedas con la que traías. Personas y bots
function Config.vidaAlCrecer(vida, maxima, nueva) return if vida >= maxima - 0.5 then nueva else math.min(vida, nueva) end
Config.CURA_AFUERA = 0.05 -- lo mismo, pero fuera de tu nido. Solo personas
Config.CUERPO = 5.5 -- segundos que el cuerpo se queda en el piso
Config.EMPUJE = 40 -- qué tanto avienta una mordida
Config.MARGEN_MORDIDA = 2 -- studs extra de hitbox para las mordidas de jugadores
Config.CONO_MORDIDA = 0.35 -- qué tan de frente hay que estar: 0 = media vuelta, 0.35 = 70 grados a cada lado, 1 = exacto

-- El ADN cuesta: Soldado sale con 2 o 3 muertes, y una Supermajor debe imponer respeto
Config.ADN_COMIDA = 0.25
Config.ADN_TOPE = 10 -- lo más que se puede guardar: justo lo que cuesta pasar de Major a Supermajor. Como renacer de Supermajor cuesta 16, a esa forma solo se llega evolucionando
Config.ADN_MORDIDA = 0.05 -- cada mordida que le entra a una hormiga o a la reina
Config.ADN_MATAR = { 0.75, 1.1, 1.5, 3 } -- según la forma de la víctima
Config.ADN_REINA = 2
Config.ADN_ASISTENCIA = 0.4
Config.ADN_DEFENSA = 0.25 -- extra por matar cerca de tu reina
Config.ADN_TIEMPO, Config.ADN_CADA = 0.1, 15 -- por seguir en la partida: tanto cada tantos segundos
Config.ADN_FORMA = { 1.3, 1.1, 1.2, 1.2 } -- cuánto te rinde todo lo que juntas según tu forma. Ya no castiga a las grandes: el salto a Supermajor es el más caro. Lo que regresa al morir no cambia
Config.ADN_FINAL = 2 -- en el último tramo (REINA_FINAL.segundos) todo el ADN que se junta rinde este tanto
function Config.adnFinal()
	local RS = game:GetService("ReplicatedStorage")
	local queda = RS:GetAttribute("Tiempo")
	return queda ~= nil and queda > 0 and queda <= Config.REINA_FINAL.segundos and RS:GetAttribute("Fase") ~= "fin"
end
function Config.adnRinde(forma) return Config.ADN_FORMA[forma] * (if Config.adnFinal() then Config.ADN_FINAL else 1) end
Config.ESPERA_MUERTE = 5 -- lo mínimo que esperas al morir; sin elegir forma no renaces
Config.REGRESO = 0.25 -- parte del ADN gastado en tu forma que recuperas al morir

-- para que una obrera pueda contra una grande
Config.BONO_CHICA = 0.3 -- daño extra por cada forma que te lleve de ventaja la víctima
Config.CIERRE = 0.16 -- segundos entre el clic y el clac: ahí suenan las pinzas y ahí entra el daño
Config.MORDIDA_GUARDA = 0.25 -- segundos: una mordida pedida así de antes de tiempo no se pierde, sale en cuanto se puede
Config.ESPALDA = 1.25 -- morder por atrás
Config.DANO_AREA = 0.25 -- parte del daño que les toca a las demás cuando una mordida agarra a varias. Muerden en área las especies con "area" (Odontomachus y Eciton, todas sus castas) y la Cephalotes con el escudo cerrado

-- costo = ADN para llegar a esa forma desde la anterior. cava = fuerza contra bloques
Config.FORMAS = {
	{ nombre = "Obrera", costo = 0, vida = 70, dano = 13, velocidad = 29, espera = 0.55, escala = 1.0, alcance = 6, cava = 2 },
	{ nombre = "Soldado", costo = 2, vida = 105, dano = 20, velocidad = 27, espera = 0.6, escala = 1.4, alcance = 8, cava = 1.5 },
	{ nombre = "Major", costo = 4, vida = 190, dano = 30, velocidad = 25, espera = 0.75, escala = 1.7, alcance = 10, cava = 1 },
	{ nombre = "Supermajor", costo = 10, vida = 290, dano = 42, velocidad = 24, espera = 1.05, escala = 2.2, alcance = 13, cava = 1 },
}

-- aguijón de la Solenopsis: botón aparte, desde Soldado. dano y alcance van por forma
Config.AGUIJON = {
	enPartida = false, -- mientras se prueba solo existe en la zona de pruebas
	dano = { 0, 36, 50, 65 },
	alcance = { 0, 6.5, 8.5, 11 },
	espera = 6, carga = 0.35, -- segundos entre uno y otro, y lo que tarda en curvar el abdomen antes de picar
	paraliza = 0.5, inmune = 4, -- solo la Supermajor. Después nadie la puede paralizar durante "inmune" segundos
}

-- zona de pruebas: una arena lejos del mapa.
-- paraTodos = true: le sale a cualquiera que entre al juego. false: solo a quien lo creó, o a cualquiera desde Studio
Config.PRUEBAS = { centro = Vector3.new(2500, 200, 2500), lado = 480, paraTodos = false, enJuego = {} }
-- las que sí están en el juego: salen primero en el menú y en el museo. Las demás van aparte, hasta atrás
for _, id in { "Solenopsis", "Pheidole", "Cephalotes", "Odontomachus", "Colobopsis", "Myrmecocystus", "Camponotus", "Polyrhachis", "Paraponera", "Eciton", "Formica", "Oecophylla", "Atta", "Lasius" } do
	Config.PRUEBAS.enJuego[id] = true
end

-- las que se pueden escoger en la partida normal: qué hace cada una, en corto (frase: la pantalla de inicio) y completo
Config.JUGABLES = {
	{ id = "Solenopsis", corto = "Fuego", de = "de fuego", frase = "Pica fuerte y quema", hace = "Gira y clava su aguijón: pega duro y deja ardiendo." },
	{ id = "Pheidole", corto = "Cabezona", frase = "Embiste y aturde", hace = "Embiste derecho y aturde a la primera que tope: deja presionado para apuntar. Si falla, se queda clavada." },
	{ id = "Colobopsis", corto = "Explosiva", frase = "Se infla y truena", hace = "Se infla y truena. Luego hay que morder para volver a llenar el abdomen." },
	{ id = "Atta", corto = "Cortadora", frase = "Azota con su hoja", hace = "Azota con una hoja: entre más la cargas, más lejos las avienta. Desde Major, su huerto cura a su equipo." },
	{ id = "Oecophylla", corto = "Tejedora", frase = "Lanza seda y frena", hace = "Lanza seda de lejos y frena a la que atrape." },
	{ id = "Paraponera", corto = "Bala", frase = "Clava un aguijonazo durísimo", hace = "Deja presionado para cargar un aguijonazo durísimo." },
	{ id = "Polyrhachis", corto = "Espinosa", frase = "Se hace bola y atropella", hace = "Se hace bola y rueda contra las demás." },
	{ id = "Cephalotes", corto = "Tortuga", frase = "Tapa el paso con la cabeza", hace = "Tapa el paso con la cabeza. La Supermajor puede sacrificarse y cerrar el túnel de la araña." },
	{ id = "Odontomachus", corto = "Trampa", de = "de quijada trampa", frase = "Brinca y cierra las quijadas", hace = "Brinca con las quijadas abiertas y las cierra en la primera que encuentre." },
	{ id = "Myrmecocystus", corto = "Mielera", frase = "Cura con su miel", hace = "Guarda hasta 3 gotas de miel. Con cada una cura unos segundos a las aliadas que se queden cerca." },
	{ id = "Camponotus", corto = "Gigante", frase = "Carga a la enemiga y la muerde", hace = "Se avienta, carga a la enemiga y la desgarra a mordidas mientras se la lleva." },
	{ id = "Eciton", corto = "Legionaria", frase = "Anima a su equipo", hace = "Ve marcadas a las enemigas heridas y hace correr y morder más a su equipo." },
	{ id = "Formica", corto = "Ácida", frase = "Tira ácido de muy lejos", hace = "Tira un chorro de ácido recto y de muy lejos. De cerca es débil." },
	{ id = "Lasius", corto = "Pastora", frase = "Cura con su pulgón", hace = "Se escurre sin que la vean. Su pulgón da gotas que curan: cuídalo. Desde Soldado, pon tu pulgón para atacar." },
	-- fuera del juego por ahora (yona, 31 dic); para regresarla, esta línea y su nombre en "enJuego":
	-- { id = "Carebara", corto = "Cargadora", hace = "Trae hermanitas en el lomo y las avienta a pelear. Desde Major, también aplana todo." },
}
-- cómo se agrupan en las pantallas para escoger, y el dibujito de cada grupo (Dibujitos.lua). Una hormiga nueva va aquí y en JUGABLES;
-- con más de cuatro en un grupo, su lista se desliza
Config.GRUPOS = {
	{ nombre = "Daño", dibujo = "pinzas", "Solenopsis", "Paraponera", "Odontomachus", "Colobopsis" },
	{ nombre = "Tanque", dibujo = "escudo", "Pheidole", "Polyrhachis", "Cephalotes", "Camponotus" },
	{ nombre = "Distancia", dibujo = "acido", "Formica", "Oecophylla" },
	{ nombre = "Apoyo", dibujo = "regenera", "Myrmecocystus", "Atta", "Eciton", "Lasius" },
}
-- qué tan grande se dibuja cada una contra las de su misma casta. Solo es lo que se ve: ni la zona de golpe, ni el paso, ni los números cambian.
-- Las que no están aquí son medianas (1). Una lista es por forma: la Pheidole obrera es mediana y de Soldado en adelante es grande
Config.TALLAS = {
	Solenopsis = 0.85, Lasius = 0.85, Myrmecocystus = 0.85,
	Camponotus = 1.15, Paraponera = 1.15, Atta = 1.15, Cephalotes = 1.15, Carebara = 1.15,
	Pheidole = { 1, 1.15, 1.15, 1.15 },
}
Config.TALLA_MEDIANA = { 3.45, 5.5, 7, 9.4 } -- lo que mide una mediana de cada forma, en studs (así se mide: Vestidor.medir)
Config.PATAS = 1.4 -- las patas de las 15 y las del laboratorio, más gruesas que en su lista de piezas
Config.IGUALES = 3 -- cuántas de la misma especie caben por colonia. Las bots se quitan para dejarle lugar a una persona
-- sacrificio de la Cephalotes: se queda tapando el túnel de la araña de su nido
Config.SACRIFICIO = { tarda = 2.5, vida = 170, regreso = 0.5, cerca = 26 }

-- el ADN como se lee en pantalla: de .25 en .25 y hacia abajo, para que nunca parezca que ya te alcanza
function Config.adnTexto(adn)
	local n = math.floor(adn * 4) / 4
	return if n % 1 == 0 then tostring(math.floor(n)) else ("%.2f"):format(n)
end
-- ADN que cuesta llegar a una forma desde obrera
function Config.precio(forma)
	local n = 0
	for f = 2, forma do n += Config.FORMAS[f].costo end
	return n
end

Config.COLONIAS = {
	{ nombre = "Colonia Roja", color = Color3.fromRGB(165, 48, 32), brillo = Color3.fromRGB(255, 120, 70) },
	{ nombre = "Colonia Azul", color = Color3.fromRGB(72, 76, 118), brillo = Color3.fromRGB(110, 170, 255) },
}
-- barra, nombre, punto y contorno: dependen de quién mira, no de la colonia. Se ven igual desde las dos
Config.MARCAS = { rival = Color3.fromRGB(255, 138, 0), aliada = Color3.fromRGB(63, 169, 255) }

---------------------------------------------------------------- bloques
-- Qué mapa se juega. "clasico" es el que está escrito en este archivo. Cualquier otro nombre es un ModuleScript
-- de ReplicatedStorage.Mapas (en GitHub, src/mapas/) que cambia solo lo suyo. Ver src/mapas/LEEME.md
Config.MAPA = "clasico"
-- En inglés, para cuando se traduzca el juego: Dead River, Bone Valley, The Feast, The Fallen Tree, Murky Waters, Termite Kingdom
Config.MAPAS = { { "clasico", "El de siempre" }, { "RioSeco", "Río Muerto" }, { "Desierto", "Valle de Huesos" }, { "Picnic", "El Banquete" }, { "Tocon", "El Árbol Caído" }, { "Pantano", "Aguas Turbias" }, { "Sabana", "Reino Termita" } }
-- id de la foto de cada mapa en la votación (las originales están en docs/mapas/). Sin foto, la tarjeta sale lisa
Config.FOTOS_MAPA = { clasico = "114815541422791", RioSeco = "83427043040610", Desierto = "80860171249200", Picnic = "120102311254844", Tocon = "97795366566159", Pantano = "117782767662163", Sabana = "103761574430115" }
-- los que salen a votación: tres al azar, sin el que se acaba de jugar y sin "El de siempre" (lo pidió yona). r es un Random
function Config.mapasAVotar(actual, r)
	local otros = {}
	for _, m in Config.MAPAS do if m[1] ~= actual and m[1] ~= "clasico" then table.insert(otros, m[1]) end end
	r:Shuffle(otros)
	return { otros[1], otros[2], otros[3] }
end
-- votos = cuántos lleva cada uno. Regresa el lugar del que ganó; si empatan se sortea entre los empatados y si nadie votó, nil
function Config.masVotado(votos, r)
	local tope, mejores = math.max(unpack(votos)), {}
	if tope == 0 then return nil end
	for n, v in votos do if v == tope then table.insert(mejores, n) end end
	return mejores[r:NextInteger(1, #mejores)]
end
-- El mapa se decide al cargar este archivo: un servidor nuevo arranca con uno al azar de los que salen a votación. Quien creó el juego lo cambia con el botón MAPA: CambioMapa.lua pone cuál en el
-- atributo Mapa y carga una copia nueva de este archivo y de los demás, en el mismo servidor.
-- En Studio también se escoge palomeando una casilla de ReplicatedStorage.ElegirMapa
do
	local Correr, RS, Players = game:GetService("RunService"), game:GetService("ReplicatedStorage"), game:GetService("Players")
	local estudio = Correr:IsStudio()
	local editando = estudio and not Correr:IsRunning()
	local function valido(m)
		for _, q in Config.MAPAS do if q[1] == m then return m end end
		return nil
	end
	local function encargado()
		local reservado = game.PrivateServerId ~= "" and game.PrivateServerOwnerId == 0
		if not reservado and not estudio then return nil end
		if not estudio then
			for n = 1, 3 do
				local ok, m = pcall(function() return game:GetService("MemoryStoreService"):GetHashMap("MapaDelServidor"):GetAsync(game.PrivateServerId) end)
				if ok then
					if valido(m) then return m end
					break
				end
				task.wait(n)
			end
		end
		-- si no se pudo leer, lo trae la primera persona que llega. En Studio es la única forma
		local antes = os.clock()
		while #Players:GetPlayers() == 0 and os.clock() - antes < (if estudio then 5 else 20) do task.wait(0.1) end
		local j = Players:GetPlayers()[1]
		local ok, datos = pcall(function() return j:GetJoinData().TeleportData end)
		return if ok and type(datos) == "table" then valido(datos.mapa) else nil
	end
	local function casilla()
		local casillas = RS:FindFirstChild("ElegirMapa")
		local elegidos = {}
		for nombre, si in if estudio and casillas then casillas:GetAttributes() else {} do
			if si == true and valido(nombre) then table.insert(elegidos, nombre) end -- la casilla de un mapa borrado no cuenta: se quedaba esperándolo para siempre
		end
		table.sort(elegidos)
		if #elegidos > 1 then warn("ElegirMapa: hay varias casillas palomeadas; se usa " .. elegidos[1]) end
		return elegidos[1]
	end
	local function alAzar() return Config.mapasAVotar(nil, Random.new())[1] end
	if editando then
		Config.MAPA = casilla() or Config.MAPA
	elseif Correr:IsServer() then
		-- si ya está escrito se respeta: lo puso CambioMapa, o este archivo se cargó otra vez (la consola de Studio) y no debe sortear de nuevo
		Config.MAPA = valido(RS:GetAttribute("Mapa")) or encargado() or casilla() or alAzar()
		RS:SetAttribute("Mapa", Config.MAPA)
	else -- el cliente siempre usa el que diga el servidor
		while not RS:GetAttribute("Mapa") do RS:GetAttributeChangedSignal("Mapa"):Wait() end
		Config.MAPA = RS:GetAttribute("Mapa")
	end
end
Config.NIDO = { i = 0, k = 0 } -- bloques enteros que se recorren los hormigueros respecto a la esquina del mapa
Config.BLOQUE = 6 -- studs por lado
Config.ANCHO = 74 -- bloques por lado del mapa
Config.ORILLA = 27 -- hasta dónde se puede ir hacia los lados del camino, en bloques; después hay lomas
-- La superficie se mide desde el centro: u = de un nido al otro (negativo = colonia 1), v = hacia los lados.
-- Lo que sobra se agrega al final: P(u, v, capa) da { i, k, capa }
local function P(u, v, ...)
	local c, r = (Config.ANCHO - 1) / 2, math.sqrt(2)
	return { c + (u + v) / r, c + (u - v) / r, ... }
end
-- marca algo que existe una sola vez, sin copia girada
local function solo(p)
	p.solo = true
	return p
end
Config.PROFUNDO = 13-- capas bajo tierra (la última es irrompible)
Config.ALTO = 9 -- capas sobre el suelo, para los cerros
Config.TERRENO = "mixto" -- "mixto" = cubos de tres tamaños, "suave" = terreno de Roblox, "parejo" = cubos iguales
Config.EXCAVAR = false -- decidido: no se cava ni se pone tierra
Config.TIERRA_MAXIMA = 30
Config.ESPERA_CAVAR = 0.25

-- textura ligera de Roblox en los cubos del piso y las paredes, por número de tipo. "otro" es para los tonos del camino y el pasto.
-- Las piezas chicas y las hormigas siguen lisas. Para quitarla toda: Config.TEXTURA = {}
Config.TEXTURA = { otro = "Sand", "Sand", "Concrete", "Concrete", "Concrete", "Concrete", "Concrete", "Sand", "Concrete", "Concrete" } -- Ground y Rock se veían sucios de cerca
Config.TIPOS = {
	{ nombre = "Pasto", dureza = 3, color = Color3.fromRGB(96, 150, 62) },
	{ nombre = "Tierra", dureza = 4, color = Color3.fromRGB(134, 94, 60) },
	{ nombre = "Tierra profunda", dureza = 4, color = Color3.fromRGB(104, 76, 56) },
	{ nombre = "Piedra", dureza = 9, color = Color3.fromRGB(92, 84, 78) },
	{ nombre = "Barro real", dureza = 16, color = Color3.fromRGB(150, 116, 84) },
	{ nombre = "Roca madre", dureza = math.huge, color = Color3.fromRGB(48, 46, 48) },
	{ nombre = "Camino", dureza = 4, color = Color3.fromRGB(152, 112, 72) },
}

-- :lower() no cambia las letras con acento: "Ácida" se quedaba con mayúscula a media frase
function Config.minusculas(t)
	return (t:lower():gsub("\195([\128-\158])", function(c) return "\195" .. string.char(c:byte() + 32) end))
end
function Config.alcanceBloque(escala) return 15 + 3 * escala end

-- Plano del hormiguero en bloques: { i, k, capa }. Capa 1 = superficie, crece hacia abajo.
-- Se escribe para la colonia 1; la 2 es el mismo girado 180 grados (justo para ambos).
-- El nido: apareces atrás, con la rampa derecho enfrente. La reina está al centro de la sala
-- y se le puede rodear por todos lados.
Config.CAMARAS = { -- centro y radios de cada cámara (ovaladas, con piso parejo)
	reina = { i = 10, k = 10.5, capa = 5, ri = 7.4, rk = 7.4, rc = 3.6 },
	-- cría y despensa son cuartos aparte. Cada uno abre a la sala y al pie de la rampa: se puede
	-- llegar a la reina por el centro o rodeando por cualquiera de los dos lados
	cria = { i = 7, k = 20.4, capa = 5, ri = 3.9, rk = 3.7, rc = 2.7 },
	despensa = { i = 19.6, k = 7.6, capa = 5, ri = 3.7, rk = 3.9, rc = 2.7 },	cueva = { i = (Config.ANCHO - 1) / 2, k = (Config.ANCHO - 1) / 2, capa = 5, ri = 7, rk = 7, rc = 2.8 }, -- neutral, debajo del centro. Su forma la da Config.CUEVA
}
-- La cueva de la araña del clásico. Cada mapa trae la suya: ver CUEVA en mapas/LEEME.md
-- Reloj de arena: dos cuartos y una cintura en medio, donde vive ella. Un pasadizo le da la vuelta
Config.CUEVA = {
	estilo = "reloj",
	salas = { { -8.6, -2.6, 5.2, 5.2 }, { 0, 0, 3.4, 3.4 } },
	galerias = { { { -8.6, -2.6 }, { 0, 0 }, radio = 2.7, alto = 4.2 }, { { 0, -7.4 }, { 5.8, -7.6 }, { 9.4, -2 }, radio = 2.3, alto = 3.6 } },
	pared = Color3.fromRGB(104, 76, 58), piso = Color3.fromRGB(120, 90, 64),
}
Config.REINA = { i = 11, k = 9.3, capa = 6 }
-- dónde se nace: junto a la reina o en la cría, donde haya menos enemigas. "sale" = primer punto rumbo a la rampa
-- atrás de cada uno deben quedar unos 13 studs libres para la cámara. En k = 6.7 solo había 7.5 y la pared tapaba a tu hormiga
Config.APARICIONES = {
	{ i = 7.1, k = 8.2, capa = 6, sale = { 7, 13.4, 5 } },
	{ i = 7.2, k = 19.8, capa = 5, sale = { 10.2, 20.2, 5 } },
}
Config.BOCA = { i = 22.4, k = 21.9 } -- donde la rampa del nido llega a la superficie-- piso liso inclinado: de "a" sube hasta "b". { i, k, piso en bloques bajo la superficie }
-- medio = mitad del ancho y alto = altura libre, en bloques
Config.RAMPAS = {
	{ a = { 13.6, 17, 6 }, b = { 22.4, 21.9, 0 }, medio = 2.2, alto = 4, hondo = 3.8, abierta = true }, -- salida del nido
	{ a = P(-2, -6.9, 6), b = P(-12.6, -8, 0), medio = 2, alto = 3.8, hondo = 3 }, -- baja a la cueva; la boca mira al nido
}
-- el desvío de la montaña: cruza a nivel del suelo y sus bocas se abren hacia el camino.
-- Solo hay uno; del otro lado está el tronco
Config.TUNELES = {
	{ { 15.2, 15.4, 4.8 }, { 18.4, 13.6, 4.8 }, { 20, 10, 4.8 }, radio = 2.4 }, -- pie de la rampa a la despensa
	{ { 12.8, 18, 4.8 }, { 10.2, 20.2, 4.8 }, { 8, 20.8, 4.8 }, radio = 2.4 }, -- pie de la rampa a la cría
	{ P(-5, 5, 4.8), P(-14, 9.5, 4.8), P(-24, 10, 4.8), P(-29.5, 8.6, 4.8), radio = 1.5 }, -- secreto: de la cueva a la despensa. Lo tapa la tierra floja
	{ P(-12, 16.5, -1), P(-4, 19.5, -1), P(4, 19.5, -1), P(12, 16.5, -1), radio = 2.8, piso = 0, solo = true },
}
Config.RADIO_TUNEL = 1.55
Config.CAMINO = 3.6 -- mitad del ancho del camino principal, en bloques
-- veredas angostas que llevan del camino a cada desvío (se repiten giradas)
Config.VEREDAS = { { P(-18.5, -2), P(-13.6, -8), cueva = true }, { P(-19, -4), P(-15.5, -13.5) }, { P(-15.5, -13.5), P(-7, -19.3) }, { P(-19, 2), P(-12.5, 15.5) }, { P(-12.5, 15.5), P(-7, 18.4) } }
-- bocas de los desvíos: { i, k, hacia dónde se entra (di, dk) }. Llevan hongos que brillan y nada las tapa
local function entrada(u, v, du, dv)
	local a, b = P(u, v), P(u + du, v + dv)
	return { a[1], a[2], b[1] - a[1], b[2] - a[2] }
end
Config.ENTRADAS = {
	entrada(-12.3, -8, 10, 1),
	solo(entrada(-7.6, 18.2, 8, 3)), solo(entrada(7.6, 18.2, -8, 3)), -- montaña
	solo(entrada(-6, -19.5, 1, 0)), solo(entrada(6, -19.5, -1, 0)), -- tronco
}
Config.ENTRADAS[1].cueva = true
-- cada desvío tiene su color: en sus hongos, sus luciérnagas y su vereda
Config.DESVIOS = { cueva = Color3.fromRGB(90, 225, 205), montana = Color3.fromRGB(255, 190, 80), tronco = Color3.fromRGB(190, 235, 80) }
function Config.colorDesvio(pos, cueva)
	return Config.DESVIOS[if cueva or pos.Y < -10 then "cueva" elseif pos.X > pos.Z then "montana" else "tronco"]
end

-- superficie. Se escribe para un lado y se repite girado en el otro, menos lo marcado "solo"
Config.PLANOS = { P(-21, 0, 5), P(-16, 0, 5), P(-14, -8.1, 3), P(-12.5, 16, 2.5), P(-9, -19, 3) } -- zonas parejas: { i, k, radio }
local tronco = P(0, -19.5)
Config.PIEZAS = { -- { modelo, i, k, giro en grados }
	{ "TroncoHueco", tronco[1], tronco[2], 45, solo = true },
}
for _, p in { { "PiedraEscalable", -23, -14, 75 }, { "PastoAlto", -14.5, 21.5, 0 }, { "PastoAlto", -20, -20, 80 } } do
	local q = P(p[2], p[3])
	table.insert(Config.PIEZAS, { p[1], q[1], q[2], p[4] })
end
-- dónde viven los bichos: los pulgones bajo sus plantas, los escarabajos en los desvíos
-- Pulgones: pocos y dispersos. Cada colonia tiene uno cerca y uno lejos: la primera mitad de la lista son los lugares cerca del nido
-- y la segunda, los de lejos. Ninguno queda a menos de 38 studs de otro bicho. Se revisan con LUGARES=1 en herramientas/prueba-mapa. Hay uno más en el tronco
Config.PULGONES = { P(-9, 10, 0), P(-22, 14, 0), P(-20, -12, 0), P(-15, -22, 0), P(-17, 22, 0), P(-26, 22, 0) }
Config.PULGONES_POR_LADO = 2
Config.BICHO_VUELVE = 24.5 -- segundos que tarda en salir otro desde que se quita el cuerpo del anterior (Config.CUERPO): 30 en total, como pidió yona
Config.PULGON_TRONCO = P(0, -19.5, 0)
Config.ESCARABAJOS = { solo(P(-4, 19.5, 0)), solo(P(4, 19.5, 0)) } -- montaña
Config.ACORAZADOS = { solo(P(-6.5, -19.5, 0)), solo(P(6.5, -19.5, 0)) } -- tronco
Config.ARANAS = { solo(P(0, 0, 5)) } -- cueva
-- Tierra que se rompe a mordidas (ver Tierra.lua). "vida" se gasta con el número "cava" de cada forma; el túnel trae el suyo.
-- "cabenTodas": la Supermajor también pasa por el túnel de la despensa (lo pidió yona). En falso, el paso estrecho la detiene como antes
Config.TIERRA_FLOJA = {
	-- "largo": studs de relleno a lo largo; "medio", "abajo" y "arriba": hasta dónde se busca hueco; "tapa": a qué altura sobre el final de la rampa va el techo invisible; "maximo": a los tantos segundos se abre sola
	salida = { donde = 0.62, largo = 35, lado = 5, medio = 20, abajo = 24, arriba = 36, loma = true, tapa = 10, vida = 330, porJugadora = 45, maximo = 60 },
	tunel = { camino = { P(-9.5, 7.3), P(-14, 9.5), P(-24, 10), P(-28.4, 8.9) }, lado = 6, medio = 12, abajo = 12, arriba = 14, vida = 100, cava = { 2, 1.5, 1.4, 1.8 }, cabenTodas = true, estrecho = P(-25.5, 9.9), sale = P(-29.5, 8.6) },
}
Config.LUCES_NEUTRALES = { P(-4.5, 3, 5), P(2, 5.5, 5), P(-7, 17, 0) }Config.RADIO_PASTO = 15 -- studs desde el centro de cada mata donde una hormiga queda escondida
-- por donde caminan los bots, y donde el tutorial pone las luces guía (el tercer número es la capa)
Config.RUTA_SALIDA = { { 7, 13.4, 5 }, { 13.6, 17, 5 }, { 22.4, 21.9, -1 }, P(-16, 0, -1) }
-- formas de llegar al otro nido: el camino principal, la montaña o el tronco
Config.PASOS = {
	{ P(0, 0), peso = 6 },
	{ P(-12, 16.5), P(-4, 19.5), P(4, 19.5), P(12, 16.5), peso = 1 },
	{ P(-12, -16.5), P(-4, -19.5), P(4, -19.5), P(12, -16.5), peso = 1 },
}Config.RUTA_ATAQUE = { P(-16, 0), { 22.4, 21.9 }, { 13.6, 17 }, { 11.5, 12 } }
-- centro de una columna, con Y = piso debajo de "capa"
-- Forma de canal de las rampas: cuántos studs baja el piso en ese punto. s = avance desde abajo y
-- lado = distancia al centro, en bloques. Se empareja con el suelo al llegar arriba.
local function suave(x, a, b)
	local t = math.clamp((x - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end
function Config.canal(r, s, lado)
	local largo = math.sqrt((r.b[1] - r.a[1]) ^ 2 + (r.b[2] - r.a[2]) ^ 2)
	-- la bajada a la cueva llega pareja al piso: con canal hasta abajo quedaba un hoyo al pie
	local fuerza = if not r.abierta then suave(s / largo, 0, 0.3) * (1 - suave(s / largo, 0.55, 1)) elseif s < 0 then 1 - suave(-s, 0, 4) else 1 - suave(s / largo, 0.55, 1)
	return r.hondo * fuerza * math.max(0, 1 - (lado / (r.medio + 0.6)) ^ 2)
end
-- La sala de la reina es un tazón: todo el piso baja un cubo y sube suave hacia las paredes.
Config.COLUMNAS = { -- tierra que se deja entre la sala y los cuartos: { extremo, extremo, grosor } en bloques
	{ { 16.6, 10.2 }, { 15.8, 12 }, 1.1 },
	{ { 8.2, 16.9 }, { 10.2, 17 }, 1.15 },
}
Config.TAZON = { fondo = 4.2, orilla = 7.1 } -- radios en bloques, desde el centro de la sala

-- Mapa distinto al clásico: se copia encima de lo anterior. Los hormigueros son los mismos, solo cambian de lugar
if Config.MAPA ~= "clasico" then
	local M = require(game:GetService("ReplicatedStorage"):WaitForChild("Mapas"):WaitForChild(Config.MAPA))
	-- se llama dos veces: P mide desde el centro y necesita saber antes el ancho
	Config.ANCHO = M(Config, P).ANCHO
	M = M(Config, P)
	assert(Config.ANCHO % 2 == 0, "ANCHO debe ser par")
	for _, n in { "ANCHO", "NIDO", "CONTORNO", "altura", "CAMINOS", "RAMPA_CUEVA", "TIERRA_TUNEL", "TUNELES_MAPA", "FRENTE_NIDO", "PASOS" } do
		assert(M[n] ~= nil, "al mapa " .. Config.MAPA .. " le falta " .. n)
	end
	for n, v in M do Config[n] = v end
	Config.NIDO = { i = M.NIDO[1], k = M.NIDO[2] }
	local di, dk = Config.NIDO.i, Config.NIDO.k
	local function mover(p) p[1] += di p[2] += dk end
	for nombre, q in Config.CAMARAS do
		if nombre == "cueva" then q.i, q.k = (Config.ANCHO - 1) / 2, (Config.ANCHO - 1) / 2 else q.i += di q.k += dk end
	end
	for _, q in { Config.REINA, Config.BOCA, Config.APARICIONES[1], Config.APARICIONES[2] } do q.i += di q.k += dk end
	for _, a in Config.APARICIONES do mover(a.sale) end
	for _, q in Config.COLUMNAS do mover(q[1]) mover(q[2]) end
	local nido = Config.RAMPAS[1]
	mover(nido.a) mover(nido.b)
	Config.RAMPAS = { nido, M.RAMPA_CUEVA }
	-- los dos primeros túneles son del nido; luego los del mapa: el primero va de la cueva a la despensa
	local T = Config.TUNELES
	for n = 1, 2 do for _, p in ipairs(T[n]) do mover(p) end end
	Config.TUNELES = { T[1], T[2] }
	for _, t in M.TUNELES_MAPA do table.insert(Config.TUNELES, t) end
	for _, n in { "camino", "estrecho", "sale" } do Config.TIERRA_FLOJA.tunel[n] = M.TIERRA_TUNEL[n] end
	Config.ARANAS = { { (Config.ANCHO - 1) / 2, (Config.ANCHO - 1) / 2, 5, solo = true } } -- en medio de su cueva: la de arriba se midió con el ancho del clásico
	local f = M.FRENTE_NIDO
	for n = 1, 3 do mover(Config.RUTA_SALIDA[n]) mover(Config.RUTA_ATAQUE[n + 1]) end
	Config.RUTA_SALIDA[4], Config.RUTA_ATAQUE[1] = { f[1], f[2], -1 }, { f[1], f[2] }
end
-- colores de la cueva de la araña: su pared y su piso (tipos 8 y 9)
table.insert(Config.TIPOS, { nombre = "Pared de cueva", dureza = 9, color = Config.CUEVA.pared })
table.insert(Config.TIPOS, { nombre = "Piso de cueva", dureza = 9, color = Config.CUEVA.piso })
-- cuántos studs quedó movido el hormiguero 1 comparado con el mapa clásico
Config.CORRIMIENTO = Vector3.new(Config.NIDO.i - Config.ANCHO / 2 + 37, 0, Config.NIDO.k - Config.ANCHO / 2 + 37) * Config.BLOQUE

function Config.punto(colonia, i, k, capa)
	if colonia == 2 then i, k = Config.ANCHO - 1 - i, Config.ANCHO - 1 - k end
	local B, m = Config.BLOQUE, Config.ANCHO / 2
	return Vector3.new((i - m + 0.5) * B, -capa * B, (k - m + 0.5) * B)
end

-- punto del cuerpo más cercano a "desde". La reina es larga: cuenta también su abdomen
function Config.puntoCercano(raiz, tipo, escala, desde)
	if tipo == "tapon" then -- la tortuga que tapa el túnel: por enfrente se le muerde el escudo, que queda lejos de su centro
		local frente = raiz.CFrame.LookVector
		return raiz.Position + frente * math.clamp((desde - raiz.Position):Dot(frente), 0, 3.3 * escala)
	end
	if tipo ~= "reina" then return raiz.Position end
	local atras = -raiz.CFrame.LookVector
	return raiz.Position + atras * math.clamp((desde - raiz.Position):Dot(atras), 0, 5.5 * escala)
end

-- true si la mordida alcanza a un enemigo que está en la dirección "d". No cuenta la altura.
-- Lo que tienes encima o debajo del cuerpo siempre cuenta; con los bichos, hasta bajo el abdomen
function Config.deFrente(raiz, d, escala, radioEl, esBicho)
	local a, m = Vector3.new(d.X, 0, d.Z), raiz.CFrame.LookVector * Vector3.new(1, 0, 1)
	if a.Magnitude < (if esBicho then 3 else 1.1) * escala + radioEl * 0.5 then return true end
	if m.Magnitude < 0.01 then return false end
	a += m.Unit * 1.2 * escala -- se mide desde la cintura, no desde el centro
	return a.Unit:Dot(m.Unit) > Config.CONO_MORDIDA
end
-- true si el punto está dentro de una mata de pasto alto
function Config.enPasto(pos)
	if pos.Y < -3 then return false end
	for _, p in Config.PIEZAS do
		if p[1] == "PastoAlto" then
			for c = 1, 2 do
				local d = pos - Config.punto(c, p[2], p[3], 0)
				if d.X * d.X + d.Z * d.Z < Config.RADIO_PASTO ^ 2 then return true end
			end
		end
	end
	return false
end

-- velocidad para subir lo que hay enfrente, o nil si el paso está libre.
-- Mira al centro y a los dos hombros. Lo que pasa bajo el cuerpo se camina solo; un escalón
-- más alto pide apenas lo que falta para librarlo; un muro, trepar.
function Config.subida(raiz, dir, escala, filtro)
	local d = dir.Unit
	local lado = Vector3.new(-d.Z, 0, d.X) * 0.95 * escala
	local alto = Vector3.new(0, escala, 0)
	local bajo = raiz.Position - alto * 0.85 -- un poco más abajo que la panza, para librarla con margen
	local largo = d * (1.6 * escala + 1)
	local r
	for n = -1, 1 do
		local t = workspace:Raycast(bajo + lado * n, largo, filtro)
		if t and t.Instance.Name ~= "Floja" and t.Normal.Y < 0.75 and d:Dot(t.Normal) < -0.45 then -- si solo la rozas, te deslizas
			local arriba = raiz.Position + alto + lado * n
			if workspace:Raycast(arriba, largo, filtro) then
				-- un muro alto no se trepa: en las rampas te subía hasta el techo. Bajo tierra solo escalones
				local cabe = raiz.Position + lado * n + Vector3.new(0, if raiz.Position.Y < -4 then 5 else 9, 0)
				if t.Instance.Name ~= "Part" and workspace:Raycast(cabe, largo, filtro) then continue end
				return 22
			end
			local tope = workspace:Raycast(Vector3.new(t.Position.X, arriba.Y, t.Position.Z) + d * 0.3, alto * -2.5, filtro)
			local falta = if tope then tope.Position.Y + 0.85 * escala - raiz.Position.Y else escala
			if falta > 0 then r = math.max(r or 0, math.clamp(falta * 14, 13, 24)) end
		end
	end
	return r
end

-- velocidad para caminar parejo en una rampa (nil si el piso es plano o vas en el aire).
-- La física sola frena a las chicas de subida y las hace rebotar de bajada
function Config.cuesta(raiz, dir, escala, velocidad, filtro)
	local t = workspace:Raycast(raiz.Position, Vector3.new(0, -2.1 * escala - 0.4, 0), filtro)
	if not t or t.Normal.Y > 0.97 or t.Normal.Y < 0.75 then return nil end
	local v = dir.Unit * velocidad
	local altura = raiz.Position.Y - t.Position.Y - 1.6 * escala -- corrige poco a poco si flota o se hunde
	return Vector3.new(v.X, -(t.Normal.X * v.X + t.Normal.Z * v.Z) / t.Normal.Y - altura * 8, v.Z)
end

-- premios del final: { dano, bajas, defensa } = a quién le toca. Una persona (o una bot) se lleva solo uno.
-- Quien va primero en varios se queda con el que mejor hizo, donde más veces le gana a quien le sigue, y los otros pasan a la siguiente.
-- Las bots solo ganan lo que ninguna persona sin premio hizo
function Config.repartirPremios(meritos)
	local r, tiene, faltan = {}, {}, { "dano", "bajas", "defensa" }
	-- la mejor sin premio, sin contar a "menos". bots: si no hay ninguna persona, la mejor bot
	local function mejor(que, menos, bots)
		local a
		for _, m in meritos do
			if m[que] <= 0 or tiene[m] or m == menos or (m.bot and not bots) then continue end
			if not a or (a.bot and not m.bot) or (a.bot == m.bot and (m[que] > a[que] or (m[que] == a[que] and m.dano > a.dano))) then a = m end
		end
		return a
	end
	local function ventaja(m, que, bots)
		local otra = mejor(que, m, bots)
		return if otra then m[que] / otra[que] else math.huge
	end
	repeat
		local elige = {} -- [quién] = lo que mejor hizo de lo que va ganando
		for _, que in faltan do
			local m = mejor(que, nil, true)
			if not m then continue end
			local q = { que = que, a = ventaja(m, que, false), b = ventaja(m, que, true) }
			local antes = elige[m]
			if not antes or q.a > antes.a or (q.a == antes.a and q.b > antes.b) then elige[m] = q end
		end
		for m, q in elige do
			r[q.que], tiene[m] = m, true
			table.remove(faltan, table.find(faltan, q.que))
		end
	until next(elige) == nil
	return r
end
return Config
