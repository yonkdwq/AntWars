-- Mapa "Pantano": un claro de lodo casi plano entre charcos bajitos, rodeado de cipreses y espadañas. Formato de LEEME.md.
-- Lo alto va solo en la orilla: adentro nada tapa la vista. En el agua se camina más lento; por los lirios se cruza en seco.
-- u = de un nido al otro (negativo = colonia 1), v = hacia los lados, en bloques desde el centro. Se repite girado.
return function(Config, P)
	local ANCHO = 82
	local C, R2 = (ANCHO - 1) / 2, math.sqrt(2)
	local function rgb(n) return Color3.fromRGB(n // 65536, n // 256 % 256, n % 256) end
	-- lodo claro donde se pelea, para que las hormigas se distingan; lo mojado es más oscuro
	local LODO, CLARO, PISADO, MOJADO = rgb(0x868064), rgb(0x969070), rgb(0xA39A78), rgb(0x5C5B45)
	local MUSGO, MUSGO2, FONDO = rgb(0x7C8A44), rgb(0x64794A), rgb(0x46574A)
	local function suave(x, a, b)
		local t = math.clamp((x - a) / (b - a), 0, 1)
		return t * t * (3 - 2 * t)
	end
	local function ruido(u, v, f, s) return math.noise(u * f, v * f, s) + math.noise(-u * f, -v * f, s) end
	-- charcos: { u, v, radio u, radio v, hondo }. El de en medio existe una vez; los demás se repiten girados
	local NIVEL, CHARCOS = -0.2, { { 0, 0, 6.2, 5.2, 0.5 }, { -6.6, 15, 9, 4.8, 0.45 }, { 18.6, 14.6, 3.6, 2.6, 0.45 }, { -14.2, 3.6, 2.6, 1.6, 0.45 } }
	-- 1 en medio del charco, 0 en su orilla, negativo afuera
	local function agua(u, v)
		local mejor, hondo = -9, 0
		for n, c in CHARCOS do
			for s = 1, if n == 1 then 1 else -1, -2 do
				local d = 1 - math.sqrt(((u * s - c[1]) / c[3]) ^ 2 + ((v * s - c[2]) / c[4]) ^ 2) - ruido(u, v, 0.3, 7.7) * 0.07
				if d > mejor then mejor, hondo = d, c[5] end
			end
		end
		return mejor, hondo
	end
	local function altura(i, k)
		local u, v = (i + k - 2 * C) / R2, (i - k) / R2
		local w, hondo = agua(u, v)
		if w > 0 then return -hondo * suave(w, 0, 0.3) end
		local h = math.clamp(0.25 + ruido(u, v, 0.11, 4.7) * 0.8, 0, 1)
		return h * suave(math.abs(v), 3.5, 7.5) * suave(math.sqrt(u * u + v * v), 6, 11) * suave(-w, 0.12, 0.7)
	end
	local function tonoSuelo(u, v)
		local w = agua(u, v)
		local n = ruido(u, v, 0.13, 8.4)
		if w > 0.12 then return FONDO end
		if w > -0.16 + n * 0.08 then return MOJADO end
		if math.abs(v + 1.2 * math.sin(u * 0.2)) < 2.6 + n and math.abs(u) < 27 then return PISADO end
		if n > 0.26 then return if n > 0.56 then MUSGO2 else MUSGO end
		return if n < -0.36 then CLARO else LODO
	end
	local function entrada(u, v, du, dv, extra)
		local a, b = P(u, v), P(u + du, v + dv)
		extra[1], extra[2], extra[3], extra[4] = a[1], a[2], b[1] - a[1], b[2] - a[2]
		return extra
	end
	local AGUA = {}
	for n, c in CHARCOS do
		for s = 1, if n == 1 then 1 else -1, -2 do
			table.insert(AGUA, { u = c[1] * s, v = c[2] * s, ru = c[3], rv = c[4], nivel = NIVEL, tono = { rgb(0x3E7468), rgb(0x64937C) }, espuma = rgb(0xA6BC9C) })
		end
	end
	local tipos = table.clone(Config.TIPOS)
	tipos[2] = { nombre = "Tierra", dureza = 4, color = rgb(0x6E5C48) }
	tipos[3] = { nombre = "Tierra profunda", dureza = 4, color = rgb(0x564C40) }
	tipos[7] = { nombre = "Camino", dureza = 4, color = PISADO }
	-- de día, luz verdosa entre los árboles; de noche, azul profundo
	local D, N = Config.CIELO.deDia, Config.CIELO.deNoche
	D.lejos, D.aire, D.fondo, D.tinte = rgb(0x9DB49C), rgb(0xC4D2B4), rgb(0x7E9A80), rgb(0xF8FFEE)
	N.aire, N.fondo = rgb(0x3E6480), rgb(0x284A62)
	local flota = NIVEL * Config.BLOQUE + 0.1
	return {
		ANCHO = ANCHO, NIDO = { 0, 0 },
		LOMA = { rgb(0x5F5441), rgb(0x968666) }, -- la tierra de los hormigueros por fuera, de húmeda a seca
		TIPOS = tipos, tonoSuelo = tonoSuelo, altura = altura, AGUA = AGUA,
		CONTORNO = {
			{ -38.2, 0 }, { -37, 5 }, { -33.8, 9.6 }, { -29, 13.4 }, { -25, 17.6 }, { -19, 20.8 }, { -12, 22.2 }, { -5, 21.6 },
			{ 1.5, 22 }, { 8, 23.4 }, { 14.5, 22.4 }, { 20.5, 19.4 }, { 25.5, 15.4 }, { 30, 11.4 }, { 34.6, 8.4 }, { 37.4, 4.3 },
		},
		CAMINOS = {
			{ puntos = { { -26, 0 }, { 0, 0 } }, medio = 2.4 },
			{ puntos = { { -23, 5 }, { -17, 10 }, { -13, 11 } }, medio = 1.6 },
		},
		FRENTE_NIDO = P(-20.5, 0),
		CUEVA = { estilo = "limo", salientes = { { 196, 4, 34 } }, pared = Color3.fromRGB(86, 92, 80), piso = Color3.fromRGB(98, 104, 82) }, -- la cueva de la araña: ver Cuevas.lua
		RAMPA_CUEVA = { a = P(-2, -6.9, 6), b = P(-12.6, -8, 0), medio = 2, alto = 3.8, hondo = 3, loma = 1.6 },
		TUNELES_MAPA = { { P(-5, 5, 4.8), P(-14, 9.5, 4.8), P(-29.7, 10, 4.8), P(-35.2, 8.6, 4.8), radio = 1.5 } },
		TIERRA_TUNEL = { camino = { P(-6.4, 5.7), P(-14, 9.5), P(-29.7, 10), P(-34.1, 8.9) }, estrecho = P(-31.2, 9.9), sale = P(-35.2, 8.6) },
		ENTRADAS = { entrada(-12.3, -8, 10, 1, { cueva = true, tam = 0.55 }) },
		VEREDAS = { { P(-20.5, -4), P(-14.5, -8), cueva = true } },
		DESVIOS = { cueva = Color3.fromRGB(90, 225, 205), montana = Color3.fromRGB(165, 140, 240), tronco = Color3.fromRGB(190, 235, 80) },
		PLANOS = { P(-20.5, 0, 5), P(-14, -8.1, 3) },
		LUCES_NEUTRALES = { P(-4.5, 3, 5), P(2, 5.5, 5) },
		PIEZAS = { (function()
			local q = P(-20, -13.8)
			return { "PastoAlto", q[1], q[2], 0, tam = 0.8 }
		end)() },
		PULGONES = { P(-19.6, 14.6, 0), P(-25, 9.6, 0), P(2.4, 20, 0), P(-19.6, -17.4, 0), P(-22.5, -10, 0) },
		PULGON_TRONCO = P(0, 0, 0),
		ESCARABAJOS = { P(3.9, 15.2, 0) }, -- en seco: a la salida del tronco hueco
		ACORAZADOS = { P(9.5, 16.6, 0) },
		PASOS = {
			{ P(-13, -2), P(-4, 0), P(4, 0), P(13, 2), peso = 4 },
			{ P(-17.5, 9), P(-7, 14.6), P(4, 16), P(14.5, 16.4), P(18, 9), peso = 2 },
			{ P(-18, -9), P(-14.5, -16.4), P(-4, -16), P(7, -14.6), P(17.5, -9), peso = 2 },
		},
		LIBRES = { { 0, 0, 10 } },
		-- hierbas y flores solo cerca de la orilla: donde se pelea se ve quién viene
		libre = function(u, v) return (u / 27) ^ 2 + (v / 16.5) ^ 2 > 1 and agua(u, v) < -0.15 and math.abs(u * math.sign(v) - 9.4) + math.abs(math.abs(v) - 16.6) > 7.5 end, -- ni tapando el tronco hueco
		MUERTAS = { { 9, 4, "Atta", 40 }, { -8, -3, "Solenopsis", 200 }, { 16, -12, "Pheidole", 110 } }, -- { u, v, especie, giro }
		-- la orilla: lo alto queda afuera de la pared invisible
		BORDE = { { "Cipres", 13, 7, 11, 5 }, { "Tule", 16, 2.4, 6, 1.7 }, { "Helecho", 7, 2.2, 6, 1.6 } },
		RELLENO = { Cana = 11, Musgo = 9, HojaSeca = 5 },
		-- { pieza, u, v, giro en grados, tamaño, semilla }. "y" = altura fija en studs, para lo que flota
		BOSQUE = {
			{ "LirioGigante", 0, 0, 20, 1, 1, solo = true, y = flota },
			{ "Lirio", -13, 14.6, 100, 1, 1, y = flota }, { "Lirio", -8.9, 15.5, 200, 1.05, 2, y = flota }, { "Lirio", -4.7, 14.4, 320, 1.1, 3, y = flota }, { "Lirio", -0.6, 15.3, 60, 1, 4, y = flota },
			{ "FlorLirio", -6, 18.2, 0, 1, 1, y = flota }, { "FlorLirio", 19.4, 14.2, 40, 0.8, 2, y = flota },
			{ "TroncoMusgo", 9.4, 16.6, 45, 1, 1 }, -- medio túnel del camino de afuera
			{ "RocaMusgo", -8, 5, 20, 1, 1 }, { "RocaMusgo", 18.6, 11.6, 70, 1.1, 2 }, { "RocaMusgo", -18.4, 18.2, 130, 1.2, 3 },
			{ "RaizLodo", -1.8, 9.6, 150, 1, 1 },
			{ "HuevosRana", -10.6, 12.2, 0, 1, 1, y = flota },
			{ "RayoDeSol", 7, -14, 0, 1, 1 }, { "RayoDeSol", -7, 14, 0, 1, 1 },
		},
	}
end
