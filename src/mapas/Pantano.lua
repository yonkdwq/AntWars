-- Mapa "Pantano": un claro de lodo casi plano entre charcos bajitos, rodeado de cipreses y espadañas. Formato de LEEME.md.
-- Lo alto va solo en la orilla: adentro nada tapa la vista. Afuera de un bordo bajito sigue el agua, con mangles y cipreses. En el agua se camina más lento; por los lirios se cruza en seco.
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
	local NIVEL, CHARCOS = -0.2, { { 0, 0, 6.6, 5.7, 0.5 }, { -6.6, 14.8, 9.4, 5, 0.45 }, { 18.6, 14.6, 3.6, 2.6, 0.45 }, { -14.2, 3.6, 2.6, 1.6, 0.45 } }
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
		if w > 0 then return -hondo * suave(w, 0, 0.16) end
		local h = math.clamp(0.25 + ruido(u, v, 0.11, 4.7) * 0.8, 0, 1)
		return h * suave(math.abs(v), 3.5, 7.5) * suave(math.sqrt(u * u + v * v), 6, 11) * suave(-w, 0.12, 0.7)
	end
	-- la orilla, según qué tan afuera está el punto en bloques: un bordo disparejo que se ve por encima, y detrás el agua.
	-- Atrás de los nidos sigue siendo loma: abajo están sus cámaras
	local function orilla(u, v, fuera, h)
		if fuera < -1.5 then return h end
		local nido = suave(math.abs(u), 23, 28) * (1 - suave(math.abs(v), 17, 21))
		local bordo = math.clamp(1.6 + ruido(u, v, 0.17, 3.9) * 1.6, 0.8, 2.6)
		local alto = bordo + (5.5 - bordo) * nido
		local sube = math.max(h * (1 - suave(fuera, -1.5, 1)), alto * suave(fuera, -1.5, 1.2))
		return sube + (-1.8 - sube) * suave(fuera, 3, 6) * (1 - nido)
	end
	-- el fondo: agua oscura hasta perderse, árboles parados en ella cada vez más pálidos y neblina pegada al agua.
	-- "dentro(u, v)" da la distancia a la orilla en bloques, negativa afuera
	local function macizos(dentro)
		local lista, azar, V = {}, Random.new(31), Vector3.new
		local function pon(tam, cf, color, alfa) table.insert(lista, { tam, cf, color, false, alfa or 0, false }) end
		local B, y = Config.BLOQUE, NIVEL * Config.BLOQUE
		local AGUA1, AGUA2, BRUMA = rgb(0x3F5140), rgb(0x4C614A), rgb(0x8E9268)
		-- el agua va en tiras y se corta donde empieza el mapa
		local paso = 4
		for n = -21, 20 do
			local z, desde = (n + 0.5) * paso, nil
			for x = -84, 86, 2 do
				local libre = x < 86 and math.sqrt(x * x + z * z) < 86
				for _, d in { -paso / 2, paso / 2 } do libre = libre and dentro((x + z + d) / R2, (x - z - d) / R2) < -3 end
				if libre and not desde then desde = x
				elseif not libre and desde then
					pon(V((x - desde) * B, 0.6, paso * B), CFrame.new((desde + x) / 2 * B, y - 0.3, z * B), if n % 2 == 0 then AGUA1 else AGUA2, 0.06)
					desde = nil
				end
			end
		end
		-- "fuera" bloques lejos de la orilla en ese rumbo
		local function lugar(g, fuera)
			local r = 18
			while r < 90 and dentro(math.cos(g) * r, math.sin(g) * r) > -fuera do r += 0.5 end
			local u, v = math.cos(g) * r, math.sin(g) * r
			return V((u + v) / R2 * B, y, (u - v) / R2 * B)
		end
		for fila, f in { { 28, 17, 0.2 }, { 34, 27, 0.42 }, { 40, 39, 0.62 } } do
			for n = 1, f[1] do
				local g = (n + azar:NextNumber(-0.35, 0.35)) / f[1] * 2 * math.pi
				local base = CFrame.new(lugar(g, f[2] + azar:NextNumber(-3, 3))) * CFrame.Angles(0, azar:NextNumber(0, 6), 0)
				local function tono(c) return c:Lerp(BRUMA, f[3]) end
				local tronco, tronco2, copa = tono(rgb(0x584E42)), tono(rgb(0x6B6051)), tono(if n % 2 == 0 then rgb(0x4E5B2C) else rgb(0x5E6B38))
				local w, alto = azar:NextNumber(10, 17), azar:NextNumber(120, 190)
				local chueco = base * CFrame.Angles(azar:NextNumber(-0.07, 0.07), 0, azar:NextNumber(-0.07, 0.07))
				pon(V(w, alto + 8, w * 0.8), chueco * CFrame.new(0, alto / 2 - 4, 0), tronco)
				pon(V(w * 1.7, 34, w * 1.3), chueco * CFrame.new(0, 11, 0), tronco2)
				pon(V(w * 2.7, 14, w * 2.2), chueco * CFrame.new(0, 2, 0) * CFrame.Angles(0, 0.5, 0), tronco)
				-- copa plana, en dos repisas, con barbas de heno que cuelgan
				for m = -1, 1, 2 do
					local c = chueco * CFrame.new(m * w * 1.3, alto - 14 + m * 9, m * 5)
					pon(V(w * 5, 9, w * 4), c, copa)
					for q = 1, 2 do
						local l = azar:NextNumber(28, 74)
						pon(V(azar:NextNumber(4, 9), l, 2), c * CFrame.new((q - 1.5) * w * 2.8 + azar:NextNumber(-4, 4), -l / 2 - 2, azar:NextNumber(-w, w)), tono(rgb(0x87927A)))
					end
				end
			end
		end
		for n = 1, 26 do -- neblina: capas delgadas a distintas alturas
			local g = n / 26 * 2 * math.pi
			pon(V(azar:NextNumber(90, 170), azar:NextNumber(3, 7), azar:NextNumber(50, 90)), CFrame.new(lugar(g, 15 + n % 3 * 9)) * CFrame.new(0, 6 + n % 4 * 5, 0) * CFrame.Angles(0, g, 0), BRUMA, 0.72)
		end
		for n = 1, 34 do -- lirios y troncos hundidos cerca de la orilla
			local pos, t = lugar(n / 34 * 2 * math.pi + azar:NextNumber(-0.08, 0.08), azar:NextNumber(6.5, 11)), azar:NextNumber(9, 16)
			for m = 0, 2 do pon(V(t, 0.4, t * 0.56), CFrame.new(pos) * CFrame.Angles(0, n + m * math.pi / 3, 0) * CFrame.new(0, 0.2 + m * 0.06, 0), if n % 2 == 0 then rgb(0x5C7A3C) else rgb(0x6E8C46)) end
		end
		return lista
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
	local AGUA = { { u = -5.1, v = 0, ru = 1.6, rv = 3.7, nivel = -36.7 / 6, cueva = true }, { u = 5.1, v = 0, ru = 1.6, rv = 3.7, nivel = -36.7 / 6, cueva = true } } -- la de la cueva: solo frena, su agua la dibuja Cuevas.lua
	for n, c in CHARCOS do
		for s = 1, if n == 1 then 1 else -1, -2 do
			table.insert(AGUA, { u = c[1] * s, v = c[2] * s, ru = c[3], rv = c[4], nivel = NIVEL, hojas = false, antes = true, reflejos = false, espumaLigera = true, transparencia = 0.7, brillo = 0.02, tono = { rgb(0x28695F), rgb(0x4B8271) }, espuma = rgb(0x729882) })
		end
	end
	local tipos = table.clone(Config.TIPOS)
	tipos[2] = { nombre = "Tierra", dureza = 4, color = rgb(0x6E5C48) }
	tipos[3] = { nombre = "Tierra profunda", dureza = 4, color = rgb(0x564C40) }
	tipos[7] = { nombre = "Camino", dureza = 4, color = PISADO }
	-- los mismos bichos de siempre con otra figura y otro nombre: vida, daño, ADN y paso no cambian (Config.BICHOS)
	for clase, d in { pulgon = { "larva", "LarvaZancudo", 0xE2B04A }, escarabajo = { "zancudo", "Zancudo", 0x6B4E36 }, acorazado = { "zancudo grande", "Zancudo", 0x6B4E36 } } do
		local b = Config.BICHOS[clase]
		b.nombre, b.molde, b.tinte, b.color = d[1], d[2], nil, rgb(d[3])
	end
	-- de día, luz verdosa entre los árboles; de noche, azul profundo
	local D, N = Config.CIELO.deDia, Config.CIELO.deNoche
	D.lejos, D.aire, D.fondo, D.tinte = rgb(0x8E9268), rgb(0xBFC08E), rgb(0x7C8058), rgb(0xF6F8DC)
	N.aire, N.fondo = rgb(0x4A5A4C), rgb(0x34443A)
	local flota = NIVEL * Config.BLOQUE + 0.1
	return {
		PRESAS = "larvas y zancudos", -- como los llama la ayuda
		ANCHO = ANCHO, NIDO = { 0, 0 },
		LOMA = { rgb(0x5F5441), rgb(0x968666) }, -- la tierra de los hormigueros por fuera, de húmeda a seca
		TIPOS = tipos, tonoSuelo = tonoSuelo, altura = altura, orilla = orilla, AGUA = AGUA, macizos = macizos, FONDO = false,
		CONTORNO = {
			{ -38.2, 0 }, { -37, 5 }, { -33.8, 9.6 }, { -29, 13.4 }, { -25, 17.6 }, { -19, 20.8 }, { -12, 22.2 }, { -5, 21.6 },
			{ 1.5, 22 }, { 8, 23.4 }, { 14.5, 22.4 }, { 20.5, 19.4 }, { 25.5, 15.4 }, { 30, 11.4 }, { 34.6, 8.4 }, { 37.4, 4.3 },
		},
		CAMINOS = {
			{ puntos = { { -26, 0 }, { 0, 0 } }, medio = 2.4 },
			{ puntos = { { -23, 5 }, { -17, 10 }, { -13, 11 } }, medio = 1.6 },
		},
		FRENTE_NIDO = P(-20.5, 0),
		TIERRA_NIDO = { Color3.fromHex("565240"), Color3.fromHex("6A664C") }, -- la tierra del hormiguero por dentro: pared y piso
		CUEVA = { -- Un islote en medio, con un foso en media luna de cada lado. Todo se puede caminar en seco
			estilo = "limo",
			salas = { { 0, 0, 10.4, 8.2 } },
			poza = { puntos = { { -4.4, -2.9 }, { -5.6, 0 }, { -4.4, 2.9 } }, medio = 1.2 },
			pared = Color3.fromRGB(86, 92, 80), piso = Color3.fromRGB(98, 104, 82),
		},
		RAMPA_CUEVA = { a = P(-2, -6.9, 6), b = P(-12.6, -8, 0), medio = 2, alto = 3.8, hondo = 3, loma = 1.6 },
		TUNELES_MAPA = { { P(-5, 5, 4.8), P(-14, 9.5, 4.8), P(-29.7, 10, 4.8), P(-35.2, 8.6, 4.8), radio = 1.5 } },
		TIERRA_TUNEL = { camino = { P(-7.7, 6.4), P(-14, 9.5), P(-29.7, 10), P(-34.1, 8.9) }, estrecho = P(-31.2, 9.9), sale = P(-35.2, 8.6) },
		ENTRADAS = { entrada(-12.3, -8, 10, 1, { cueva = true, tam = 0.55 }) },
		VEREDAS = { { P(-20.5, -4), P(-14.5, -8), cueva = true } },
		DESVIOS = { cueva = Color3.fromRGB(90, 225, 205), montana = Color3.fromRGB(165, 140, 240), tronco = Color3.fromRGB(190, 235, 80) },
		PLANOS = { P(-20.5, 0, 5), P(-14, -8.1, 3) },
		LUCES_NEUTRALES = { P(-8.2, 2.6, 5), P(1.8, -6.4, 5) },
		PIEZAS = { (function()
			local q = P(-20, -13.8)
			return { "PastoAlto", q[1], q[2], 0, tam = 0.8 }
		end)() },
		PULGONES = { P(-24, -13, 0), P(-19, 13, 0), P(-16, -11, 0), P(-5, 5, 0), P(-9.5, 9.5, 0), P(-15, 18, 0) }, -- tres cerca del nido y tres lejos
		PULGON_TRONCO = P(0, 0, 0),
		ESCARABAJOS = { P(3.9, 15.2, 0) }, -- en seco: a la salida del tronco hueco
		ACORAZADOS = { P(12.6, 16.8, 0) },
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
		BORDE = { { "Mangle", 9, 7.5, 12, 6 }, { "Cipres", 6, 8, 13, 6 }, { "TroncoSeco", 6, 6, 10, 4 }, { "Tule", 17, 2.4, 6, 1.7 }, { "Helecho", 6, 2.2, 5, 1.6 } },
		RELLENO = { Cana = 11, Musgo = 9, HojaSeca = 5 },
		-- { pieza, u, v, giro en grados, tamaño, semilla }. "y" = altura fija en studs, para lo que flota
		BOSQUE = {
			{ "LirioGigante", 0, 0, 20, 1, 1, solo = true, y = flota + 0.2 },
			{ "Lirio", -11.4, 14.4, 100, 1, 1, y = flota }, { "Lirio", -6.9, 15.6, 200, 1.05, 2, y = flota }, { "Lirio", -2.4, 14.4, 320, 1, 3, y = flota },
			{ "FlorLirio", -9.4, 17.2, 0, 1, 1, y = flota }, { "FlorLirio", 19.4, 14.2, 40, 0.8, 2, y = flota },
			{ "TroncoMusgo", 9.4, 16.6, 45, 1, 1 }, -- medio túnel del camino de afuera
			{ "RocaMusgo", -8, 5, 20, 1, 1 }, { "RocaMusgo", 18.6, 11.6, 70, 1.1, 2 }, { "RocaMusgo", -18.4, 18.2, 130, 1.2, 3 },
			{ "RaizLodo", -1.8, 9.6, 150, 1, 1 },
			{ "HuevosRana", -11.7, 12, 0, 1, 1, y = flota },
			{ "RayoDeSol", 7, -14, 0, 1, 1 }, { "RayoDeSol", -7, 14, 0, 1, 1 },
		},
	}
end
