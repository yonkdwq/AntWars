-- Mapa "Río seco": un cauce en S cruza el bosque de nido a nido. Formato de LEEME.md.
-- Todo se escribe desde el centro: u = de un nido al otro (negativo = colonia 1), v = hacia los lados.
-- El lado de la colonia 2 es el mismo girado 180 grados: por eso cada función de aquí usa el signo de u.
return function(Config, P)
	local W = 82
	local C, R2 = (W - 1) / 2, math.sqrt(2)
	local function uv(i, k) return (i + k - 2 * C) / R2, (i - k) / R2 end
	local function suave(x, a, b)
		local t = math.clamp((x - a) / (b - a), 0, 1)
		return t * t * (3 - 2 * t)
	end
	-- distancia de (u, v) a una línea quebrada
	local function aLinea(u, v, linea)
		local d = math.huge
		for n = 1, #linea - 1 do
			local a, b = linea[n], linea[n + 1]
			local x, y = b[1] - a[1], b[2] - a[2]
			local t = math.clamp(((u - a[1]) * x + (v - a[2]) * y) / (x * x + y * y), 0, 1)
			d = math.min(d, math.sqrt((u - a[1] - x * t) ^ 2 + (v - a[2] - y * t) ^ 2))
		end
		return d
	end

	local CAMINO = 3.1
	local PLANOS, VEREDAS
	local Rio = {
		hondo = 1.35, vado = 0.5, -- bloques que baja el cauce, y lo que baja en el cruce del centro
		medio = 3.9, orilla = 2.8, -- mitad del ancho del fondo, y lo que tarda en subir a la orilla
		curva = 16, -- qué tanto se abre la S
	}
	-- centro del cauce
	local function cauce(u) return math.sign(u) * Rio.curva * math.sin(math.pi * math.min(math.abs(u), 28) / 28) end
	-- distancia al centro del cauce, corregida por lo inclinado que va
	local function alCauce(u, v)
		local pend = (cauce(u + 0.5) - cauce(u - 0.5))
		return math.abs(v - cauce(u)) / math.sqrt(1 + pend * pend)
	end
	-- el camino de en medio serpentea al revés que el río, para que no haya una recta de nido a nido
	local function central(u) return math.sign(u) * 2.6 * math.sin(math.pi * math.min(math.abs(u), 25) / 25) end
	-- orilla del mapa por el lado de v positiva; la otra es la misma girada
	local BORDE = { { -42, 9 }, { -32, 12.5 }, { -22, 20 }, { -12, 24 }, { 1, 24.4 }, { 6, 22.4 }, { 10, 27 }, { 14, 28.5 }, { 20, 26.5 }, { 29, 15 }, { 42, 9 } }
	local function borde(u)
		for n = 2, #BORDE do
			local a, b = BORDE[n - 1], BORDE[n]
			if u <= b[1] then return a[2] + (b[2] - a[2]) * suave(math.max(u, a[1]), a[1], b[1]) end
		end
		return BORDE[#BORDE][2]
	end
	local LARGO = 32.5 -- atrás de cada nido se cierra el mapa
	-- cuánto falta para salirse, en bloques. Negativo = afuera
	local function dentro(u, v)
		return math.min(borde(u) - v, borde(-u) + v, LARGO - math.abs(u))
	end
	-- la cueva abierta que el agua escarbó en la pared de afuera de cada curva: techo de tierra, abierta hacia el río
	local GALERIA = { { 8.8, 22 }, { 11, 24.8 }, { 17.2, 24.8 }, { 22, 18.4 } }
	local BAJO_TRONCO = { { -5, 16.5 }, { 4.2, 16.5 } }
	local TRONCO = { 0, 16.5 }

	local function ruidoJusto(i, k, f, s) return math.noise(i * f, k * f, s) + math.noise((W - 1 - i) * f, (W - 1 - k) * f, s) end
	-- 1 en el fondo del cauce, 0 en la orilla de arriba
	local function lecho(u, v)
		local d = alCauce(u, v)
		return (1 - suave(d, Rio.medio, Rio.medio + Rio.orilla)) * (1 - suave(math.abs(u), 20, 25.5))
			* suave(math.min(aLinea(u, v, BAJO_TRONCO), aLinea(-u, -v, BAJO_TRONCO)), 3, 5.5) -- el tronco se queda en la orilla de arriba
	end
	local function altura(i, k)
		local u, v = uv(i, k)
		local a, b = u, v
		if u < 0 then a, b = -u, -v end -- a, b: el mismo punto visto desde la mitad positiva
		local h = math.clamp(0.25 + ruidoJusto(i, k, 0.1, 3.3) * 1.1, 0, 1.1)
		-- parejo en el camino, las veredas y las zonas de pelea
		h *= suave(math.abs(v - central(u)), CAMINO, CAMINO + 3)
		for _, p in PLANOS do
			local pu, pv = uv(p[1], p[2])
			h *= suave(math.sqrt((u - pu) ^ 2 + (v - pv) ^ 2), p[3], p[3] + 4) * suave(math.sqrt((u + pu) ^ 2 + (v + pv) ^ 2), p[3], p[3] + 4)
		end
		local l = lecho(u, v)
		local hondo = Rio.vado + (Rio.hondo - Rio.vado) * suave(math.abs(u), 6, 11)
		h = h * (1 - l) - hondo * l
		-- pared de la galería: solo del lado de afuera de la curva
		if b > 16 then
			local d = aLinea(a, b, GALERIA)
			h = math.max(h, 5.3 * (1 - suave(d, 3.1, 4.6)) * suave(alCauce(a, b), Rio.medio + 0.6, Rio.medio + 1.9))
		end
		-- lomas del bosque que cierran el mapa
		local fuera = dentro(u, v) + ruidoJusto(i, k, 0.2, 6.2) * 0.8
		return math.max(h, 7 * (1 - suave(fuera, -1.8, 0.9)))
	end
	-- qué tan adentro del camino está un punto, en bloques. Negativo = afuera
	local function enCamino(i, k)
		local u, v = uv(i, k)
		local roto = math.noise(i * 0.31, k * 0.31, 9.3) * 2.2 + math.noise(i * 0.8, k * 0.8, 2.1) * 1.2
		local m = if math.abs(u) < 27 then CAMINO - math.abs(v - central(u)) - roto else -9
		for _, t in VEREDAS do
			for s = -1, 1, 2 do
				local au, av = uv(t[1][1], t[1][2])
				local bu, bv = uv(t[2][1], t[2][2])
				m = math.max(m, 1.7 - aLinea(u * s, v * s, { { au, av }, { bu, bv } }) - roto * 0.3)
			end
		end
		return m
	end
	-- tono del fondo del río (nil = no es río). m = azar de cada cuadro
	local TONOS = {
		[110] = Color3.fromRGB(206, 186, 146), [111] = Color3.fromRGB(188, 166, 126), -- arena
		[112] = Color3.fromRGB(160, 148, 130), -- grava donde corría más fuerte
		[113] = Color3.fromRGB(150, 122, 90), -- orilla húmeda
	}
	local function tono(u, v)
		local i, k = C + (u + v) / R2, C + (u - v) / R2
		local l = lecho(u, v) + math.noise(i * 0.9, k * 0.9, 4.4) * 0.22
		if l < 0.3 then return nil end
		if l < 0.62 then return TONOS[113] end
		local corriente = v - cauce(u) + math.noise(i * 0.25, k * 0.25, 7.7) * 3
		if math.abs(corriente) < 1 then return TONOS[112] end
		return TONOS[if math.noise(i * 0.35, k * 0.35, 1.9) > 0.05 then 111 else 110]
	end
	-- dónde no se siembra nada que tape
	local function libre(u, v)
		return dentro(u, v) > 1.5 and lecho(u, v) < 0.05 and math.abs(v - central(u)) > CAMINO + 2.5
			and math.min(aLinea(u, v, GALERIA), aLinea(-u, -v, GALERIA)) > 5
	end
	-- la orilla de medio mapa, de un extremo al otro. La pared invisible va dos bloques más afuera
	local CONTORNO = {}
	for n = -8, 8 do
		local u = n / 8 * (LARGO - 1)
		table.insert(CONTORNO, { u, borde(u) - 1.2 })
	end
	-- piezas de Bosque.lua: { pieza, u, v, hacia dónde corre (du, dv), tamaño, semilla }. Se repiten giradas
	local BOSQUE = {
		-- el centro, el cauce y las entradas de la araña van despejados: la cobertura queda a los lados
		{ "PiedraMusgo", 17.6, 18.5, 1, 0, 1, 3 }, { "Bellota", 22.6, -10.2, 1, 1, 1, 2 },
		{ "RaizSuelo", 21, 5.6, 1, -1, 1, 3 },
		-- atrás de los troncos y junto a los nidos: refugio, no terreno vacío
		{ "HojaEnrollada", 7.5, -21.2, 1, 0.15, 1.1, 3 }, { "HojaEnrollada", 28.5, 11.6, 1, -0.6, 1.1, 5 }, { "PiedraMusgo", -2, 21.8, 1, 1, 1, 7 }, { "Pina", 17.5, -18.6, 1, 0.5, 1, 4 },
		{ "HojaSeca", 16, 9, 1, 0, 1, 2 }, { "HojaSeca", 3, -9, 1, 1, 1.2, 3 }, { "HojaSeca", 13, 17.5, 2, 1, 1, 6 },
		{ "Musgo", 16, 5.5, 1, 0, 1.6, 1 }, { "Musgo", 21, -4.5, 1, 1, 1.6, 2 }, { "Musgo", 5, 13.2, 1, 1, 1.4, 3 }, { "Musgo", 11.5, -20, 0, 1, 1.5, 4 },
		{ "Hierba", 17, 7, 1, 1, 1, 2 }, { "Hierba", 19, -11.5, 1, 1, 1, 3 }, { "Hierba", 10, -20, 1, 1, 1, 4 }, { "Hierba", 23, 7.4, 1, 0, 1, 5 },
		{ "Hongos", 22.5, -8.5, 1, 1, 1, 2 }, { "Hongos", 3, 21.5, 1, 0, 1, 3 },
		-- en la orilla, sobre las lomas
		{ "Helecho", 27, 21.5, 1, 0, 1.2, 1 }, { "Helecho", 18, 30, 1, 1, 1.3, 2 }, { "Helecho", 8, 30.5, 0, 1, 1.2, 3 }, { "Helecho", 9, -27.5, 1, 1, 1.2, 4 }, { "Helecho", 21, -23.6, 1, 0, 1.2, 5 }, { "Helecho", 40, 4, 1, 0, 1.2, 6 },
		{ "HongoSombrilla", 24.5, 25.5, 1, 0, 1.2, 1 }, { "HongoSombrilla", 15.5, -25.5, 1, 1, 1.1, 2 }, { "HongoSombrilla", 1, 28.5, 1, 0, 1.2, 3 }, { "HongoSombrilla", 33, -18.5, 1, 0, 1.1, 4 },
		{ "TroncoCaido", 12, 34, 1, 0.1, 1, 2 }, { "TroncoCaido", 28, -25, 1, 0.35, 0.9, 4 },
	}
	for _, d in BOSQUE do -- el rumbo se pasa a grados
		d[4] = math.deg(math.atan2(d[4] + d[5], d[4] - d[5]))
		table.remove(d, 5)
	end

	---------------------------------------------------------------- lo que cambia de lugar
	local DESVIOS = { cueva = Color3.fromRGB(90, 225, 205), tronco = Color3.fromRGB(190, 235, 80), montana = Color3.fromRGB(196, 150, 255) } -- galería: violeta, porque el naranja es de las rivales
	local RAMPA_CUEVA = { a = P(-2, 6.9, 6), b = P(-12.6, 8, 0), medio = 2, alto = 3.8, hondo = 3, loma = 1.9 } -- loma baja, para ver quién anda detrás
	local TUNELES_MAPA = {}
	TUNELES_MAPA[1] = { P(-6, 0.5, 4.8), P(-17, 4.5, 4.8), P(-29.7, 10, 4.8), P(-35.1, 8.6, 4.8), radio = 1.5 }
	local gal = { radio = 2.7, piso = 0 }
	for _, p in GALERIA do table.insert(gal, P(p[1], p[2], -1)) end
	TUNELES_MAPA[2] = gal
	TUNELES_MAPA[3] = { P(14, 22, -1), P(14, 17.5, -1), radio = 2.3, piso = 0 }
	PLANOS = { P(-26, 0, 5), P(-21, 0, 5), P(-14, 8.1, 3), P(-18, 12.5, 3), P(-9, 16.5, 3), P(-4, 16.5, 3.5), P(4, 16.5, 3.5), P(0, 0, 7), P(22, 18, 2) }
	VEREDAS = {
		{ P(-22, 2), P(-14, 8), cueva = true },
		{ P(-22, 3), P(-17, 12.3) }, { P(-17, 12.3), P(-8, 16.5) }, -- al tronco
		{ P(7, 16.5), P(11, 16) }, -- del tronco al cauce
		{ P(22, 18), P(24, 7) }, -- de la galería al nido
	}
	local function entrada(u, v, du, dv, extra)
		local a, b = P(u, v), P(u + du, v + dv)
		local e = extra or {}
		e[1], e[2], e[3], e[4] = a[1], a[2], b[1] - a[1], b[2] - a[2]
		return e
	end
	local ENTRADAS = {
		entrada(-12.3, 8, 10, -1, { cueva = true, ancho = 25, tam = 0.55 }),
		entrada(-5.4, 16.5, 1, 0, { ancho = 31 }), entrada(5.4, 16.5, -1, 0, { ancho = 31 }), -- tronco: afuera de sus paredes, para que los hongos no estorben al entrar
		entrada(22.5, 18.4, -4.8, 6.4, { ancho = 19 }), -- galería
	}
	local function colorDesvio(pos, cueva)
		if cueva or pos.Y < -12 then return DESVIOS.cueva end
		local u = (pos.X + pos.Z) / R2 / Config.BLOQUE
		local v = (pos.X - pos.Z) / R2 / Config.BLOQUE
		if v < 0 then u = -u end
		return if u > 9 then DESVIOS.montana else DESVIOS.tronco
	end
	local PIEZAS = {}
	for _, p in {
		{ "TroncoHueco", TRONCO[1], TRONCO[2], 45 },
		{ "PiedraEscalable", -10.5, -7.6, 75, 0.7 }, -- a un lado del camino, lejos de la entrada de la araña
		{ "PastoAlto", -23, 13.5, 0 }, -- junto a la vereda
	} do
		local q = P(p[2], p[3])
		table.insert(PIEZAS, { p[1], q[1], q[2], p[4], tam = p[5] })
	end
	-- la mitad de los pulgones vive en lo que queda de humedad del cauce
	local PULGONES = { P(13, 15, 1), P(18, 14.5, 1), P(-14, 19.5, 0), P(-6, 21.5, 0), P(-26, 13, 0), P(-6, 10.5, 0) }
	local PULGON_TRONCO = P(0, 0, 0) -- solo hay uno: va en el vado del centro, a la misma distancia de las dos
	local ESCARABAJOS = { P(14, 24, 0) } -- uno en cada galería
	local ACORAZADOS = { P(-11, 19, 0) } -- a un lado de cada tronco, sin tapar el paso
	local TIERRA_TUNEL = { camino = { P(-7.6, 1.1), P(-17, 4.5), P(-29.7, 10), P(-34, 8.9) }, estrecho = P(-31.2, 9.7), sale = P(-35.1, 8.6) }
	local LUCES_NEUTRALES = { P(-4.5, -3, 5), P(2, 5.5, 5), P(12, 25.5, 0) }
	local PASOS = {
		{ P(-12.5, -3.6), P(-6, -4), P(0, 0), P(6, 4), P(12.5, 3.6), peso = 4 },
		{ P(-17, 12.3), P(-8, 16.5), P(7, 16.5), P(14, 14.8), P(20.5, 9), peso = 2 }, -- vereda, tronco y cauce
		{ P(-20.5, -9), P(-14, -14.8), P(-7, -16.5), P(8, -16.5), P(17, -12.3), peso = 2 }, -- al revés
	}
	-- el camino de en medio, por tramos: solo para repartir su pasto
	local medio = {}
	for u = -26, 0, 2 do table.insert(medio, { u, central(u) }) end
	return {
		ANCHO = W, NIDO = { 0, 0 }, CONTORNO = CONTORNO, FRENTE_NIDO = P(-21, 0),
		altura = altura, alturaCompleta = true, dentro = dentro, libre = libre, tonoSuelo = tono,
		enCamino = function(u, v) return enCamino(C + (u + v) / R2, C + (u - v) / R2) end,
		CAMINOS = { { puntos = medio, medio = CAMINO } },
		CUEVA = { estilo = "poza", salientes = { { 226, 2.4, 34 } }, poza = { 3.6, 2.8 }, pared = Color3.fromRGB(89, 96, 95), piso = Color3.fromRGB(106, 107, 96) }, -- la cueva de la araña: ver Cuevas.lua
		AGUA = { { u = 0, v = 0, ru = 3.8, rv = 2.9, nivel = -36.7 / 6, cueva = true } }, -- la poza de la cueva: solo frena, su agua la dibuja Cuevas.lua
		RAMPA_CUEVA = RAMPA_CUEVA, TUNELES_MAPA = TUNELES_MAPA, TIERRA_TUNEL = TIERRA_TUNEL,
		PLANOS = PLANOS, VEREDAS = VEREDAS, ENTRADAS = ENTRADAS, DESVIOS = DESVIOS, colorDesvio = colorDesvio,
		MUERTAS = { { 9, 5, "Solenopsis", 40 }, { -7, -2.5, "Pheidole", 200 }, { 16, -14.5, "Atta", 110 }, { -17, 14.5, "Oecophylla", 300 }, { 3, -10, "Paraponera", 15 } }, -- { u, v, especie, giro }
		PIEZAS = PIEZAS, BOSQUE = BOSQUE, PULGONES = PULGONES, PULGON_TRONCO = PULGON_TRONCO,
		ESCARABAJOS = ESCARABAJOS, ACORAZADOS = ACORAZADOS, LUCES_NEUTRALES = LUCES_NEUTRALES, PASOS = PASOS,
	}
end
