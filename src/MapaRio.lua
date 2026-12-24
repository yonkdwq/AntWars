-- ModuleScript en ReplicatedStorage. Mapa "río seco": un cauce en S cruza el bosque de nido a nido.
-- Solo se usa con Config.MAPA = "rio"; con "clasico" no cambia nada del mapa de siempre.
-- Todo se escribe desde el centro: u = de un nido al otro (negativo = colonia 1), v = hacia los lados.
-- El lado de la colonia 2 es el mismo girado 180 grados: por eso cada función de aquí usa el signo de u.
return function(Config)
	Config.ANCHO = 82
	local W = Config.ANCHO
	local C, R2 = (W - 1) / 2, math.sqrt(2)
	local function P(u, v, ...) return { C + (u + v) / R2, C + (u - v) / R2, ... } end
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
	Rio.dentro, Rio.uv, Rio.cauce, Rio.alCauce = dentro, uv, cauce, alCauce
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
	function Rio.altura(i, k)
		local u, v = uv(i, k)
		local a, b = u, v
		if u < 0 then a, b = -u, -v end -- a, b: el mismo punto visto desde la mitad positiva
		local h = math.clamp(0.25 + ruidoJusto(i, k, 0.1, 3.3) * 1.1, 0, 1.1)
		-- parejo en el camino, las veredas y las zonas de pelea
		h *= suave(math.abs(v - central(u)), Config.CAMINO, Config.CAMINO + 3)
		for _, p in Config.PLANOS do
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
	function Rio.enCamino(i, k)
		local u, v = uv(i, k)
		local roto = math.noise(i * 0.31, k * 0.31, 9.3) * 2.2 + math.noise(i * 0.8, k * 0.8, 2.1) * 1.2
		local m = if math.abs(u) < 27 then Config.CAMINO - math.abs(v - central(u)) - roto else -9
		for _, t in Config.VEREDAS do
			for s = -1, 1, 2 do
				local au, av = uv(t[1][1], t[1][2])
				local bu, bv = uv(t[2][1], t[2][2])
				m = math.max(m, 1.7 - aLinea(u * s, v * s, { { au, av }, { bu, bv } }) - roto * 0.3)
			end
		end
		return m
	end
	-- tono del fondo del río (nil = no es río). m = azar de cada cuadro
	Rio.TONOS = {
		[110] = Color3.fromRGB(206, 186, 146), [111] = Color3.fromRGB(188, 166, 126), -- arena
		[112] = Color3.fromRGB(160, 148, 130), -- grava donde corría más fuerte
		[113] = Color3.fromRGB(150, 122, 90), -- orilla húmeda
	}
	function Rio.tono(i, k)
		local u, v = uv(i, k)
		local l = lecho(u, v) + math.noise(i * 0.9, k * 0.9, 4.4) * 0.22
		if l < 0.3 then return nil end
		if l < 0.62 then return 113 end
		local corriente = v - cauce(u) + math.noise(i * 0.25, k * 0.25, 7.7) * 3
		if math.abs(corriente) < 1 then return 112 end
		return if math.noise(i * 0.35, k * 0.35, 1.9) > 0.05 then 111 else 110
	end
	-- dónde no se siembra nada que tape
	function Rio.libre(i, k)
		local u, v = uv(i, k)
		return dentro(u, v) > 1.5 and lecho(u, v) < 0.05 and math.abs(v - central(u)) > Config.CAMINO + 2.5
			and math.min(aLinea(u, v, GALERIA), aLinea(-u, -v, GALERIA)) > 5
	end
	-- paredes invisibles: pares de puntos { i, k }
	Rio.PAREDES = {}
	for s = -1, 1, 2 do
		local antes
		for u = -40, 40, 4 do
			local p = P(u * s, (borde(u) + 0.8) * s)
			if antes then table.insert(Rio.PAREDES, { antes, p }) end
			antes = p
		end
		table.insert(Rio.PAREDES, { P(s * (LARGO + 1), -17), P(s * (LARGO + 1), 17) })
	end
	-- piezas de Bosque.lua, para la mitad positiva; la otra sale girada. { pieza, u, v, hacia dónde corre (du, dv), tamaño, semilla }
	Rio.LOMA = 1.9 -- alto de la loma sobre la bajada a la cueva: baja, para ver quién anda detrás
	Rio.BOSQUE = {
		{ "RaizTunel", 5.9, 9.7, 1, 1.2, 1, 4 }, -- costillas de raíz en medio del cauce: medio túnel que no tapa
		{ "RaizArco", 18.6, 1.1, 1, -0.2, 1.15, 2 }, -- puerta del camino de en medio
		{ "PiedraMusgo", 17.6, 18.5, 1, 0, 1, 3 }, { "PiedraMusgo", 13, 10.2, 0, 1, 0.8, 6 }, { "PiedraMusgo", 6, 1.4, 1, 1, 1, 9 }, -- cobertura del cauce y del vado
		{ "Pina", 4.4, 5.6, 1, -1, 1, 1 }, { "Bellota", 22.6, -10.2, 1, 1, 1, 2 }, { "Ramita", 15, -14.5, 1, 1, 1, 5 }, { "Bellota", 8.5, -2.4, 1, 0, 1, 7 },
		{ "RaizSuelo", 9.5, 7.2, 1, 0.6, 1, 2 }, { "RaizSuelo", 21, 5.6, 1, -1, 1, 3 }, { "RaizSuelo", 14, -5.6, 1, -0.3, 1, 8 },
		-- atrás de los troncos y junto a los nidos: refugio, no terreno vacío
		{ "HojaEnrollada", 7.5, -21.2, 1, 0.15, 1.1, 3 }, { "HojaEnrollada", 28.5, 11.6, 1, -0.6, 1.1, 5 }, { "PiedraMusgo", -2, 21.8, 1, 1, 1, 7 }, { "Pina", 17.5, -18.6, 1, 0.5, 1, 4 },
		{ "HojaSeca", 11, 0, 1, 2, 1.2, 1 }, { "HojaSeca", 16, 9, 1, 0, 1, 2 }, { "HojaSeca", 3, -9, 1, 1, 1.2, 3 }, { "HojaSeca", 19, -5, 0, 1, 1.1, 5 }, { "HojaSeca", 13, 17.5, 2, 1, 1, 6 },
		{ "Musgo", 16, 5.5, 1, 0, 1.6, 1 }, { "Musgo", 21, -4.5, 1, 1, 1.6, 2 }, { "Musgo", 5, 13.2, 1, 1, 1.4, 3 }, { "Musgo", 11.5, -20, 0, 1, 1.5, 4 },
		{ "Hierba", 7, 5.2, 1, 0, 1, 1 }, { "Hierba", 17, 7, 1, 1, 1, 2 }, { "Hierba", 19, -11.5, 1, 1, 1, 3 }, { "Hierba", 10, -20, 1, 1, 1, 4 }, { "Hierba", 23, 7.4, 1, 0, 1, 5 },
		{ "Hongos", 22.5, -8.5, 1, 1, 1, 2 }, { "Hongos", 3, 21.5, 1, 0, 1, 3 },
		-- en la orilla, sobre las lomas
		{ "Helecho", 27, 21.5, 1, 0, 1.2, 1 }, { "Helecho", 18, 30, 1, 1, 1.3, 2 }, { "Helecho", 8, 30.5, 0, 1, 1.2, 3 }, { "Helecho", 9, -27.5, 1, 1, 1.2, 4 }, { "Helecho", 21, -23.6, 1, 0, 1.2, 5 }, { "Helecho", 40, 4, 1, 0, 1.2, 6 },
		{ "HongoSombrilla", 24.5, 25.5, 1, 0, 1.2, 1 }, { "HongoSombrilla", 15.5, -25.5, 1, 1, 1.1, 2 }, { "HongoSombrilla", 1, 28.5, 1, 0, 1.2, 3 }, { "HongoSombrilla", 33, -18.5, 1, 0, 1.1, 4 },
		{ "TroncoCaido", 12, 34, 1, 0.1, 1, 2 }, { "TroncoCaido", 28, -25, 1, 0.35, 0.9, 4 },
	}
	-- pone cada pieza sobre el piso; "piso" y "poner" vienen de Mundo
	function Rio.sembrar(piso, poner)
		for _, d in Rio.BOSQUE do
			local dx, dz = d[4] + d[5], d[4] - d[5]
			for c = 1, 2 do
				local s = if c == 1 then -1 else 1 -- escrito para la mitad positiva, que es la de la colonia 2
				local p = P(d[2] * s, d[3] * s)
				poner(d[1], piso(1, p[1], p[2]), math.atan2(dx * s, dz * s), d[6], d[7])
			end
		end
	end
	-- árboles gigantes: solo afuera, entre la orilla y el fondo. { i, k, grueso en studs, alto }
	Rio.ARBOLES = {}
	for n, a in { { -29, 6.5, 20, 120 }, { -20, 6, 26, 150 }, { -9, 7, 22, 130 }, { 2, 6.5, 28, 160 }, { 13, 6, 24, 140 }, { 24, 7, 26, 150 }, { 33, 7, 20, 125 }, { -14, 14, 24, 150 }, { 8, 13, 24, 150 }, { 28, 15, 24, 150 } } do
		for s = -1, 1, 2 do
			local p = P(a[1] * s, (borde(a[1]) + a[2]) * s)
			table.insert(Rio.ARBOLES, { p[1], p[2], a[3], a[4], n })
		end
	end
	Config.FORMA = Rio

	---------------------------------------------------------------- lo que cambia de lugar
	local function solo(p) p.solo = true return p end
	Config.CAMINO = 3.1
	Config.DESVIOS.montana = Color3.fromRGB(196, 150, 255) -- galería: violeta, porque el naranja es de las rivales
	Config.CAMARAS.cueva.i, Config.CAMARAS.cueva.k = C, C
	Config.RAMPAS[2] = { a = P(-2, 6.9, 6), b = P(-12.6, 8, 0), medio = 2, alto = 3.8, hondo = 3 }
	Config.TUNELES[3] = { P(-6, 0.5, 4.8), P(-17, 4.5, 4.8), P(-29.7, 10, 4.8), P(-35.1, 8.6, 4.8), radio = 1.5 }
	local gal = { radio = 2.7, piso = 0 }
	for _, p in GALERIA do table.insert(gal, P(p[1], p[2], -1)) end
	Config.TUNELES[4] = gal
	Config.TUNELES[5] = { P(14, 22, -1), P(14, 17.5, -1), radio = 2.3, piso = 0 }
	Config.PLANOS = { P(-26, 0, 5), P(-21, 0, 5), P(-14, 8.1, 3), P(-18, 12.5, 3), P(-9, 16.5, 3), P(-4, 16.5, 3.5), P(4, 16.5, 3.5), P(0, 0, 7), P(22, 18, 2) }
	Config.VEREDAS = {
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
	Config.ENTRADAS = {
		entrada(-12.3, 8, 10, -1, { cueva = true, ancho = 25 }),
		entrada(-6, 16.5, 1, 0, { ancho = 20 }), entrada(6, 16.5, -1, 0, { ancho = 20 }), -- tronco
		entrada(22.5, 18.4, -4.8, 6.4, { ancho = 19 }), -- galería
	}
	function Config.colorDesvio(pos, cueva)
		if cueva or pos.Y < -12 then return Config.DESVIOS.cueva end
		local u = (pos.X + pos.Z) / R2 / Config.BLOQUE
		local v = (pos.X - pos.Z) / R2 / Config.BLOQUE
		if v < 0 then u = -u end
		return if u > 9 then Config.DESVIOS.montana else Config.DESVIOS.tronco
	end
	Config.PIEZAS = {}
	for _, p in {
		{ "TroncoHueco", TRONCO[1], TRONCO[2], 45 },
		{ "PiedraEscalable", -11.5, 1.6, 75 }, -- corta la recta de nido a nido
		{ "PastoAlto", -23, 13.5, 0 }, { "PastoAlto", 14.2, 7.4, 80 }, -- junto a la vereda, y adentro de la curva del río
	} do
		local q = P(p[2], p[3])
		table.insert(Config.PIEZAS, { p[1], q[1], q[2], p[4] })
	end
	-- la mitad de los pulgones vive en lo que queda de humedad del cauce
	Config.PULGONES = { P(13, 15, 1), P(18, 14.5, 1), P(-14, 19.5, 0), P(-6, 21.5, 0), P(-26, 13, 0), P(-6, 10.5, 0) }
	Config.PULGON_TRONCO = P(0, 0, 0) -- solo hay uno: va en el vado del centro, a la misma distancia de las dos
	Config.ESCARABAJOS = { P(14, 24, 0) } -- uno en cada galería
	Config.ACORAZADOS = { P(0, 16.5, 0) } -- uno en cada tronco
	Config.ARANAS = { solo(P(0, 0, 5)) }
	Config.TIERRA_FLOJA.tunel.camino = { P(-7.6, 1.1), P(-17, 4.5), P(-29.7, 10), P(-34, 8.9) }
	Config.TIERRA_FLOJA.tunel.estrecho, Config.TIERRA_FLOJA.tunel.sale = P(-31.2, 9.7), P(-35.1, 8.6)
	Config.LUCES_NEUTRALES = { P(-4.5, -3, 5), P(2, 5.5, 5), P(12, 25.5, 0) }
	Config.RUTA_SALIDA[4] = P(-21, 0, -1)
	Config.PASOS = {
		{ P(-12.5, -3.6), P(-6, -4), P(0, 0), P(6, 4), P(12.5, 3.6), peso = 6 },
		{ P(-17, 12.3), P(-8, 16.5), P(7, 16.5), P(14, 14.8), P(20.5, 9), peso = 1 }, -- vereda, tronco y cauce
		{ P(-20.5, -9), P(-14, -14.8), P(-7, -16.5), P(8, -16.5), P(17, -12.3), peso = 1 }, -- al revés
	}
	Config.RUTA_ATAQUE[1] = P(-21, 0)
end
