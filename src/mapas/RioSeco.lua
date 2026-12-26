-- Mapa "Río seco": un cauce ancho y bajito cruza el mapa de lado a lado, en S, entre las dos colonias. Formato de LEEME.md.
-- Se secó porque un castor lo tapó: de un lado (v > 0) está la presa, con el agua atrapada detrás; del otro el cauce sigue vacío hasta perderse.
-- Se baja al fondo y se vuelve a subir por donde sea, o se cruza por los dos puentes de los lados. Lo alto se queda en la orilla.
-- El terreno es el mismo girado 180 grados; lo que se ve en cada lado, no.
-- u = de un nido al otro (negativo = colonia 1), v = hacia los lados, en bloques desde el centro.
return function(Config, P)
	local ANCHO = 82
	local C, R2, B = (ANCHO - 1) / 2, math.sqrt(2), Config.BLOQUE
	local function rgb(n) return Color3.fromRGB(n // 65536, n // 256 % 256, n % 256) end
	local function suave(x, a, b)
		local t = math.clamp((x - a) / (b - a), 0, 1)
		return t * t * (3 - 2 * t)
	end
	local function ruido(u, v, f, s) return math.noise(u * f, v * f, s) + math.noise(-u * f, -v * f, s) end

	---------------------------------------------------------------- el cauce
	local RIO = {
		curva = 6.4, -- qué tanto se abre la S
		medio = 4, -- mitad del ancho del fondo
		hondo = 1.5, vado = 1, -- bloques que baja; en el centro menos, porque abajo está la cueva
		borde = 0.6, -- lo que sube la orilla junto al cauce: así se nota sin tener que escarbar más
	}
	-- u del centro del cauce: abre hasta la curva y de ahí se endereza poco a poco hasta salir del mapa
	local function cauce(v)
		local a = math.abs(v)
		local f = if a < 9 then math.sin(a / 9 * math.pi / 2) else 1 - 0.6 * suave(a, 9, 27) + math.sin(math.max(0, a - 27) * 0.16) * 0.7
		return math.sign(v) * RIO.curva * f
	end
	-- distancia al centro del cauce; positiva = lado de afuera de la curva
	local function alCauce(u, v)
		local pend = cauce(v + 0.5) - cauce(v - 0.5)
		return (u - cauce(v)) / math.sqrt(1 + pend * pend) * (if v < 0 then -1 else 1)
	end
	-- 1 en el fondo, 0 arriba. Por fuera de la curva el agua cortó la orilla casi a plomo; por dentro dejó una playa
	local function lecho(u, v)
		local d, g = alCauce(u, v), suave(math.abs(v), 3, 9) * (1 - suave(math.abs(v), 17, 24))
		local ancho = 2.4 + g * (if d > 0 then -1 else 1.4)
		return 1 - suave(math.abs(d) + ruido(u, v, 0.23, 2.9) * 0.5, RIO.medio, RIO.medio + ancho), d
	end
	local function hondura(v) return RIO.vado + (RIO.hondo - RIO.vado) * suave(math.abs(v), 7.5, 10.5) end
	-- lo último de agua: un charco en cada curva, del lado de afuera
	local POZA = { u = 8.3, v = 10.6, ru = 2.1, rv = 3 }
	local function poza(u, v)
		local m = -9
		for s = -1, 1, 2 do m = math.max(m, 1 - math.sqrt(((u * s - POZA.u) / POZA.ru) ^ 2 + ((v * s - POZA.v) / POZA.rv) ^ 2) - ruido(u, v, 0.4, 7.7) * 0.08) end
		return m
	end
	local function altura(i, k)
		local u, v = (i + k - 2 * C) / R2, (i - k) / R2
		local l, d = lecho(u, v)
		local h = math.clamp(0.2 + ruido(u, v, 0.1, 4.1) * 0.8, 0, 0.9) * suave(math.abs(v), 3.5, 7.5)
		h = math.max(h, RIO.borde * (1 - suave(math.abs(d), 7.5, 11.5)))
		return h * (1 - l) - hondura(v) * l - 0.5 * suave(poza(u, v), 0, 0.25)
	end
	-- la orilla: bordo bajo y, atrasito, otro más alto; atrás de los nidos, loma (abajo están sus cámaras).
	-- El cauce la atraviesa: se ve de dónde venía el río y hacia dónde se iba
	local NIVEL_PRESA = 2.5 -- bloques; el agua atrapada detrás de la presa
	local function orilla(u, v, fuera, h)
		if fuera < -1.5 then return h end
		local nido = suave(math.abs(u), 23, 28) * (1 - suave(math.abs(v), 17, 21))
		local bordo = math.clamp(1.4 + ruido(u, v, 0.17, 3.9) * 1.2, 0.7, 2.1)
		local segundo = (3.6 + ruido(u, v, 0.13, 6.1) * 0.9) * suave(fuera, 2.6, 4.6)
		local alto = math.max(bordo + (0.45 - bordo) * suave(fuera, 2.2, 3.4) * 0.5, segundo + (0.45 - segundo) * suave(fuera, 6.5, 10))
		if v > 22 then alto = math.max(alto, (3.9 + ruido(u, v, 0.15, 1.3) * 0.7) * (1 - suave(math.abs(u - cauce(v)), 17, 25)) * suave(fuera, 1.5, 4)) end -- lo que contiene el agua de la presa
		alto += (5.5 - alto) * nido
		local l = lecho(u, v) * suave(math.abs(v), 15, 18)
		alto += (-RIO.hondo - alto) * l
		return math.max(h * (1 - suave(fuera, -1.5, 1)) , alto * suave(fuera, -1.5, 1.2)) * (1 - l) + (if l > 0 then -RIO.hondo * l else 0)
	end

	---------------------------------------------------------------- la crecida, a media partida: el agua llena el cauce y se queda
	local CRECE = {
		abajo = -RIO.hondo * B - 0.6, arriba = 1.5, -- studs: de dónde sale y hasta dónde llega. El puente queda 6 studs arriba
		puente = { u = 5.6, v = 14.6, medio = 2.2, largo = 9, techo = 0.6 }, -- el de la presa; el otro es este girado. techo = altura a la que se pasa por debajo
		enAgua = function(u, v) return math.abs(v) < 27 and math.abs(alCauce(u, v)) < 7.6 and altura((u + v) / R2 + C, (u - v) / R2 + C) * B < 0.6 end,
	}
	-- hacia la orilla de cada colonia, derecho (du, dv), y a cuántos bloques queda
	function CRECE.corriente(c, u, v)
		local pend, s = cauce(v + 0.5) - cauce(v - 0.5), if c == 1 then -1 else 1
		local largo = math.sqrt(1 + pend * pend)
		return s / largo, -s * pend / largo, 7.6 - s * (u - cauce(v)) / largo
	end
	-- el agua, en tablas de lado a lado: { u, v, ancho en u, largo en v }. EventoCliente las sube
	function CRECE.tiras()
		local lista, paso = {}, 1.5
		for v = -40, 26, paso do
			local c, a, b = cauce(v), 0, 0
			-- hasta donde el fondo ya sube más que el agua
			local function moja(u) return (lecho(u, v - paso / 2)) > 0.25 or (lecho(u, v + paso / 2)) > 0.25 end
			while a < 12 and moja(c - a) do a += 0.25 end
			while b < 12 and moja(c + b) do b += 0.25 end
			table.insert(lista, { c + (b - a) / 2, v, a + b + 0.4, paso })
		end
		return lista, cauce
	end

	---------------------------------------------------------------- colores
	-- franjas que siguen la orilla, como las marcas que deja el agua al bajar: tierra, costra clara y barro
	local CORTE, GRAVA = Color3.fromRGB(150, 122, 90), Color3.fromRGB(160, 148, 130) -- Mundo.lua les pone otra textura a estos dos
	local COSTRA, ARENA, BARRO, GRIETA, MOJADO, VERDIN = rgb(0xD6C7A2), rgb(0xC3B08A), rgb(0xAE9774), rgb(0x7D674E), rgb(0x6B5A47), rgb(0x7C8455)
	local PASTO, PASTO2, VERDE, PISADA = rgb(0x9DA256), rgb(0xB4AD66), rgb(0x86974C), rgb(0xBD9D6C)
	local CAMINOS = {
		{ puntos = { { -28, 0 }, { -7, 0 } }, medio = 2.3 },
		{ puntos = { { -24, 5 }, { -17, 12 }, { -9, 14.4 }, { -2, 14.6 } }, medio = 1.5 },
		{ puntos = { { -24, -5 }, { -17.5, -11 }, { -14, -14.4 } }, medio = 1.5 },
		{ puntos = { { -20.5, 4 }, { -14.5, 8 } }, medio = 1.2 }, -- a la cueva
	}
	local function enCamino(u, v)
		local m, orilla = -9, ruido(u, v, 0.19, 9.3) * 0.9 + ruido(u, v, 0.6, 2.1) * 0.2
		for s = -1, 1, 2 do
			for _, r in CAMINOS do
				for n = 1, #r.puntos - 1 do
					local a, b = r.puntos[n], r.puntos[n + 1]
					local x, z = b[1] - a[1], b[2] - a[2]
					local t = math.clamp(((u * s - a[1]) * x + (v * s - a[2]) * z) / (x * x + z * z), 0, 1)
					m = math.max(m, r.medio - math.sqrt((u * s - a[1] - x * t) ^ 2 + (v * s - a[2] - z * t) ^ 2) - orilla)
				end
			end
		end
		return m
	end
	-- dónde el barro se partió en placas
	local function cuarteado(u, v)
		local d = math.abs(alCauce(u, v))
		return d < 3.5 and math.abs(v) > 10.8 and poza(u, v) < -0.35 and ruido(u, v, 0.16, 6.6) > -0.22
	end
	local function tonoSuelo(u, v)
		local l, d = lecho(u, v)
		local w = poza(u, v)
		if w > 0.05 then return MOJADO elseif w > -0.22 then return VERDIN elseif w > -0.4 then return MOJADO end
		local n = ruido(u, v, 0.13, 8.4)
		if l > 0.93 then
			if cuarteado(u, v) then return GRIETA end
			-- por donde corrió lo último: un hilo de grava
			local hilo = d - 1.2 * math.sin(v * 0.45) * math.sign(v)
			if math.abs(hilo) < 0.9 + n * 0.5 then return GRAVA end
			return if n > 0.1 then ARENA else BARRO
		elseif l > 0.62 then return ARENA
		elseif l > 0.3 then return COSTRA
		elseif l > 0.05 then return CORTE end
		if enCamino(u, v) > 0 then return PISADA end
		return if n > 0.36 then PASTO2 elseif n < -0.3 then VERDE else PASTO
	end

	---------------------------------------------------------------- cubos sueltos: barro cuarteado y el agua de la presa
	local function macizos(dentro)
		local lista, azar, V = {}, Random.new(19), Vector3.new
		local function en(u, v, y) return V((u + v) / R2 * B, y, (u - v) / R2 * B) end
		local giro = CFrame.Angles(0, math.pi / 4, 0)
		-- placas: no chocan, son solo la costra. Mitad del mapa, y la otra es la misma girada
		local piso, paso = -RIO.hondo * B, 1.12
		for f = 8, 23 do
			for c = -4, 4 do
				local v = f * paso + azar:NextNumber(-0.09, 0.09)
				local u = cauce(v) + (c + f % 2 * 0.5) * paso + azar:NextNumber(-0.09, 0.09)
				local t, l, g, a = azar:NextNumber(5.1, 6.2), azar:NextNumber(5.1, 6.2), azar:NextNumber(-0.13, 0.13), azar:NextNumber(-0.035, 0.035)
				if cuarteado(u, v) and lecho(u, v) > 0.97 then
					local color = COSTRA:Lerp(BARRO, azar:NextNumber(0.1, 0.75))
					for s = -1, 1, 2 do
						table.insert(lista, { V(t, 0.5, l), CFrame.new(en(u * s, v * s, piso + 0.12)) * giro * CFrame.Angles(a, g + (if s < 0 then math.pi else 0), -a), color, false, 0, false })
					end
				end
			end
		end
		-- río arriba: ahí sí hay agua
		for f = 0, 15 do
			local v = 28 + f * 2
			local mitad = 8.6 + math.sin(f * 1.3) * 0.5
			table.insert(lista, { V(2 * B + 0.1, 0.6, mitad * 2 * B), CFrame.new(en(cauce(v), v, NIVEL_PRESA * B - 0.3)) * giro, if f % 2 == 0 then rgb(0x4E8E9C) else rgb(0x5C9CA6), false, 0.08, false })
			if f % 2 == 1 then table.insert(lista, { V(1, 0.2, azar:NextNumber(14, 34)), CFrame.new(en(cauce(v) + azar:NextNumber(-4, 4), v, NIVEL_PRESA * B + 0.1)) * giro, rgb(0xA9D0CE), false, 0.35, false }) end
		end
		return lista
	end

	---------------------------------------------------------------- lo demás
	local function entrada(u, v, du, dv, extra)
		local a, b = P(u, v), P(u + du, v + dv)
		extra[1], extra[2], extra[3], extra[4] = a[1], a[2], b[1] - a[1], b[2] - a[2]
		return extra
	end
	local AGUA = {} -- la capita de la cueva no va aquí: no frena
	local NIVEL = -RIO.hondo - 0.12
	for s = -1, 1, 2 do
		table.insert(AGUA, { u = POZA.u * s, v = POZA.v * s, ru = POZA.ru, rv = POZA.rv, nivel = NIVEL, hojas = false, antes = true, tono = { rgb(0x4F7F78), rgb(0x7BA08C) }, espuma = rgb(0xA9A878) })
	end
	local tipos = table.clone(Config.TIPOS)
	tipos[2] = { nombre = "Tierra", dureza = 4, color = rgb(0x9A7450) }
	tipos[4] = { nombre = "Piedra", dureza = 9, color = rgb(0x968C7B) } -- las que asoman en el fondo
	tipos[7] = { nombre = "Camino", dureza = 4, color = PISADA }
	-- final del verano: sol claro y aire limpio; de noche, azul de sierra
	local D, N = Config.CIELO.deDia, Config.CIELO.deNoche
	D.lejos, D.aire, D.fondo, D.tinte = rgb(0xC8D2C4), rgb(0xE2E4CE), rgb(0xB4BE9E), rgb(0xFFFBEC)
	N.aire, N.fondo = rgb(0x52688C), rgb(0x3E5072)
	return {
		ANCHO = ANCHO, NIDO = { 0, 0 },
		LOMA = { rgb(0x7E5C42), rgb(0xAE8759) }, -- la tierra de los hormigueros por fuera, de húmeda a seca
		TIPOS = tipos, tonoSuelo = tonoSuelo, altura = altura, orilla = orilla, FONDO = false, AGUA = AGUA, macizos = macizos,
		EVENTO = "rio", RIO_CRECE = CRECE,
		CONTORNO = {
			{ -38.2, 0 }, { -37, 5 }, { -33.8, 9.6 }, { -29, 13 }, { -24.5, 17 }, { -18.5, 20.4 }, { -11.5, 22 }, { -4, 21.8 },
			{ 4, 21.8 }, { 11.5, 21.8 }, { 18.5, 20 }, { 24.5, 16.4 }, { 29, 12.6 }, { 33.8, 9.2 }, { 37, 5 },
		},
		CAMINOS = CAMINOS, enCamino = enCamino,
		FRENTE_NIDO = P(-20.5, 0),
		TIERRA_NIDO = { Color3.fromHex("6C6054"), Color3.fromHex("85786A") }, -- la tierra del hormiguero por dentro: pared y piso
		CUEVA = { -- Un río subterráneo en S. Ya casi no trae agua: una capita que solo se ve, no frena. En medio vive la araña; por la orilla se rodea
			estilo = "poza",
			salas = { { 0, 0, 5, 4.2, alto = 3.5 } },
			galerias = { { { -11.6, -5.6 }, { -7.4, -4.4 }, { -3.4, -2 }, { 0, 0 }, radio = 3, alto = 2.9 }, { { -1, 6.7 }, { -4, 4.4 }, { -7.4, 1.6 }, { -10.4, -3 }, radio = 2.2, alto = 2.9 }, { { -1, 6.9 }, { 3, 5.8 }, { 5.6, 3.4 }, radio = 2.3, alto = 2.9 } },
			poza = { puntos = { { -11.6, -5.8 }, { -7.4, -4.6 }, { -3.4, -1.9 }, { 0, 0 } }, medio = 1.2, capa = true },
			pared = Color3.fromRGB(89, 96, 95), piso = Color3.fromRGB(106, 107, 96),
		},
		RAMPA_CUEVA = { a = P(-2, 6.9, 6), b = P(-12.6, 8, 0), medio = 2, alto = 3.8, hondo = 3, loma = 1.6 },
		TUNELES_MAPA = { { P(-6, 0.5, 4.8), P(-17, 4.5, 4.8), P(-29.7, 10, 4.8), P(-35.1, 8.6, 4.8), radio = 1.5 } },
		TIERRA_TUNEL = { camino = { P(-10.5, 2.1), P(-17, 4.5), P(-29.7, 10), P(-34, 8.9) }, estrecho = P(-31.2, 9.7), sale = P(-35.1, 8.6) },
		ENTRADAS = { entrada(-12.3, 8, 10, -1, { cueva = true, tam = 0.55 }) },
		VEREDAS = { { P(-20.5, 4), P(-14.5, 8), cueva = true } },
		DESVIOS = { cueva = Color3.fromRGB(90, 225, 205), montana = Color3.fromRGB(165, 140, 240), tronco = Color3.fromRGB(190, 235, 80) },
		PLANOS = { P(-20.5, 0, 5), P(-14, 8.1, 3) },
		LUCES_NEUTRALES = { P(-6.4, 2.6, 5), P(2.6, 6, 5) },
		PIEZAS = { (function()
			local q = P(-21.4, -13.4)
			return { "PastoAlto", q[1], q[2], 0, tam = 0.8 }
		end)() },
		PULGONES = { P(-15.6, -16.6, 0), P(-19.5, 13.6, 0), P(-9, 18.6, 0), P(-12.4, -18.4, 0), P(-15.5, -7.6, 0) },
		PULGON_TRONCO = P(0, 0, 0), -- en medio del vado
		ESCARABAJOS = { P(-3.4, 17.6, 0) },
		ACORAZADOS = { P(-14.4, 17.6, 0) },
		PASOS = {
			-- "enEvento": lo que pesa con el río crecido. "cueva": uno por abajo, sin acercarse a la araña
			{ P(-13, -1), P(0, 0), P(13, 1), peso = 4, enEvento = 0 },
			{ P(-18, 10.4), P(-6, 14.6), P(5.6, 14.6), P(15.4, 14.4), P(18.4, 10.4), peso = 2 },
			{ P(-18.4, -10.4), P(-15.4, -14.4), P(-5.6, -14.6), P(6, -14.6), P(18, -10.4), peso = 2 },
			{ P(-15.5, 8.3), P(-12.6, 8), P(-2, 6.9), P(-3.6, 4.6), P(-4.8, 2.6), P(-6.6, 0.2), P(-8.6, -2.2), P(-8.2, -4.2), P(-6, -5.4), P(-3.4, -6.4), P(1, -6.9), P(2, -6.9), P(12.6, -8), P(15.5, -8.3), peso = 0, enEvento = 3, cueva = true },
		},
		LIBRES = { { 0, 0, 10 }, { 5.6, 14.6, 12 } },
		-- hierbas solo cerca de la orilla y nunca adentro del cauce
		libre = function(u, v) return (u / 27) ^ 2 + (v / 16.5) ^ 2 > 1 and lecho(u, v) < 0.02 end,
		limpio = function(u, v) return lecho(u, v) > 0.3 end,
		MUERTAS = { { 9.5, 3, "Formica", 40 }, { -14, -3, "Atta", 200 }, { 2.6, -8.6, "Camponotus", 110 } }, -- { u, v, especie, giro }
		APARTADOS = { { 3, 29, 14 }, { -3, -29, 9 } }, -- { u, v, radio }: ahí no nacen árboles, son de la presa y del cauce
		BORDE = { { "Alamo", 9, 8, 17, 6 }, { "PastoSeco", 18, 2.3, 7, 1.6 }, { "Tule", 6, 2.4, 6, 2 }, { "RocaRio", 5, 3, 7, 2 } },
		RELLENO = { PastoCorto = 16, HojaSeca = 5 },
		-- { pieza, u, v, giro en grados, tamaño, semilla }
		BOSQUE = {
			-- lado de la presa
			{ "Presa", 3.4, 27.6, 135, 1, 1, solo = true, y = -4 },
			{ "PalosRoidos", 3.4, 20.3, 20, 1, 1, solo = true },
			-- lado por donde se iba el agua: piedras que cierran el paso, y el cauce sigue
			{ "PezSeco", -4.8, -20.4, 20, 1, 1, solo = true },
			{ "RocaRio", -8, -25.2, 10, 1.5, 4, solo = true }, { "RocaRio", -3.4, -25.8, 60, 1.7, 5, solo = true }, { "RocaRio", 1.4, -25, 120, 1.4, 6, solo = true },
			-- en los dos lados
			{ "PuenteTroncos", 5.6, 14.6, 45, 1, 1, y = RIO.borde * B },
			{ "RocaRio", -14.2, -5.4, 30, 1, 1 }, { "RocaRio", 3.6, 9.8, 80, 0.9, 2 }, { "RocaRio", -17.6, 17, 130, 1.1, 3 },
			{ "Cantos", 1.6, 3.4, 20, 1, 1 }, { "Cantos", 6.4, 6.8, 70, 1.1, 2 }, { "Cantos", 6.6, 18.6, 140, 1, 3 }, { "Cantos", -3, 1.8, 200, 0.9, 4 },
			{ "Cantos", 4, 23.6, 90, 1.2, 5 },
		},
	}
end
