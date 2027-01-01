-- Mapa "Tocon": un claro de bosque donde talaron un árbol gigante. Formato de LEEME.md.
-- Se ve de lejos quién viene: donde se pelea todo es bajo y lo alto se queda en la orilla. El tocón del centro está rajado en dos:
-- por en medio se cruza y se ve de frente, y cada mitad es un mirador al que se sube por las raíces. Caminos: la rajada y uno por cada lado.
-- u = de un nido al otro (negativo = colonia 1), v = hacia los lados, en bloques desde el centro. Se repite girado.
return function(Config, P)
	local ANCHO = 82
	local C, R2 = (ANCHO - 1) / 2, math.sqrt(2)
	local function rgb(n) return Color3.fromRGB(n // 65536, n // 256 % 256, n % 256) end
	local function suave(x, a, b)
		local t = math.clamp((x - a) / (b - a), 0, 1)
		return t * t * (3 - 2 * t)
	end
	local function ruido(u, v, f, s) return math.noise(u * f, v * f, s) + math.noise(-u * f, -v * f, s) end
	-- lomitas bajas hacia los lados; el centro, los caminos y el frente de los nidos quedan parejos
	local function altura(i, k)
		local u, v = (i + k - 2 * C) / R2, (i - k) / R2
		local h = math.clamp(0.25 + ruido(u, v, 0.1, 4.7) * 0.9, 0, 1)
		return h * suave(math.abs(v), 15.5, 19) * suave(math.sqrt(u * u + v * v), 11, 15)
	end
	-- los tres caminos se escriben para un lado; el otro sale girado
	local CAMINOS = {
		{ puntos = { { -28, 0 }, { -9, 0 } }, medio = 2.3 },
		{ puntos = { { -24, 4 }, { -15.5, 11 }, { -7, 13.4 }, { 0, 14.2 } }, medio = 1.5 },
		{ puntos = { { -24, -4 }, { -18, -11.6 }, { -11, -15 }, { 0, -14.2 } }, medio = 1.5 },
		{ puntos = { { -20.5, -4 }, { -14.5, -8 } }, medio = 1.2 }, -- a la cueva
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
	-- alrededor del tocón quedó el aserrín de cuando lo cortaron
	local ASERRIN, ASERRIN2 = rgb(0xB98A56), rgb(0xA9774C)
	local function tonoSuelo(u, v)
		local r = math.sqrt(u * u + v * v) + ruido(u, v, 0.35, 3.1) * 1.6
		if r < 8.2 then return ASERRIN elseif r < 9.6 then return ASERRIN2 end
		return nil
	end
	local function entrada(u, v, du, dv, extra)
		local a, b = P(u, v), P(u + du, v + dv)
		extra[1], extra[2], extra[3], extra[4] = a[1], a[2], b[1] - a[1], b[2] - a[2]
		return extra
	end
	-- los mismos bichos de siempre con otra figura y otro nombre: vida, daño, ADN y paso no cambian (Config.BICHOS)
	for clase, d in { pulgon = { "cría de grillo topo", "CriaTopo", 0xE3BE82 }, escarabajo = { "grillo topo", "GrilloTopo", 0x6E4A2E }, acorazado = { "grillo topo grande", "GrilloTopo", 0x6E4A2E } } do
		local b = Config.BICHOS[clase]
		b.nombre, b.molde, b.tinte, b.color = d[1], d[2], nil, rgb(d[3])
	end
	return {
		PRESAS = "grillos topo y sus crías", -- como los llama la ayuda
		ANCHO = ANCHO, NIDO = { 0, 0 },
		tonoSuelo = tonoSuelo, altura = altura, enCamino = enCamino,
		libre = function(u, v) return math.abs(v) > 16.5 end, -- flores y tréboles altos, solo junto a la orilla
		CONTORNO = {
			{ -38, 0 }, { -36.8, 5 }, { -33.6, 9.6 }, { -28.8, 13.4 }, { -24, 17.8 }, { -17.5, 21.4 }, { -9.5, 23 }, { -1, 22.4 },
			{ 6.5, 22.8 }, { 13.5, 23 }, { 20, 20.6 }, { 25.4, 16.4 }, { 30, 12 }, { 34.4, 8.6 }, { 37.2, 4.4 },
		},
		CAMINOS = CAMINOS,
		FRENTE_NIDO = P(-20.5, 0),
		TIERRA_NIDO = { Color3.fromHex("6A4A2C"), Color3.fromHex("82663C") }, -- la tierra del hormiguero por dentro: pared y piso
		CUEVA = { -- Debajo del tocón: cuatro raíces bajan como muros y parten la orilla en gajos. En medio y alrededor queda amplio
			estilo = "micelio",
			salas = { { 0, 0, 10.2, 8.8 } },
			pilares = { { -4.4, -0.3, 0.4, -5.7, -0.5 }, { -3, 3.2, 0.4, -3.9, 4.2 } },
			pared = Color3.fromRGB(104, 76, 56), piso = Color3.fromRGB(122, 92, 66),
		},
		RAMPA_CUEVA = { a = P(-2, -6.9, 6), b = P(-12.6, -8, 0), medio = 2, alto = 3.8, hondo = 3, loma = 1.6 },
		TUNELES_MAPA = { { P(-5, 5, 4.8), P(-14, 9.5, 4.8), P(-29.7, 10, 4.8), P(-35.2, 8.6, 4.8), radio = 1.5 } },
		TIERRA_TUNEL = { camino = { P(-7.9, 6.5), P(-14, 9.5), P(-29.7, 10), P(-34.1, 8.9) }, estrecho = P(-31.2, 9.9), sale = P(-35.2, 8.6) },
		ENTRADAS = { entrada(-12.3, -8, 10, 1, { cueva = true, tam = 0.55 }) },
		VEREDAS = { { P(-20.5, -4), P(-14.5, -8), cueva = true } },
		DESVIOS = { cueva = Color3.fromRGB(90, 225, 205), montana = Color3.fromRGB(165, 140, 240), tronco = Color3.fromRGB(190, 235, 80) },
		PLANOS = { P(-20.5, 0, 5), P(-14, -8.1, 3) },
		LUCES_NEUTRALES = { P(-9, 1, 5), P(3.2, -7.6, 5) },
		PIEZAS = { (function()
			local q = P(-20.4, -15.4)
			return { "PastoAlto", q[1], q[2], 0, tam = 0.8 }
		end)() },
		PULGONES = { P(-13, 5, 0), P(-23, 14, 0), P(-23, -12, 0), P(-16, -19, 0), P(-8, -15, 0), P(-5, 9, 0) }, -- tres cerca del nido y tres lejos
		PULGON_TRONCO = P(0, 0, 0), -- en medio de la rajada
		ESCARABAJOS = { P(-14.5, 16.5, 0) },
		ACORAZADOS = { P(-6, 19, 0) },
		PASOS = {
			{ P(-10.5, 0), P(0, 0), P(10.5, 0), peso = 4 },
			{ P(-17, 9.8), P(-7, 13.4), P(0, 14.2), P(11, 15), P(18, 11.6), peso = 2 },
			{ P(-18, -11.6), P(-11, -15), P(0, -14.2), P(7, -13.4), P(17, -9.8), peso = 2 },
		},
		LIBRES = { { 0, 0, 12 } },
		MUERTAS = { { 9.4, -3.6, "Camponotus", 40 }, { -15, -2.6, "Formica", 200 }, { 14, -15.5, "Atta", 110 } }, -- { u, v, especie, giro }
		APARTADOS = { { 3, 30, 7 }, { -4, -32, 10 } }, -- { u, v, radio }: ahí no nacen troncos, son del hacha y del árbol talado
		-- { pieza, u, v, giro en grados, tamaño, semilla }
		BOSQUE = {
			{ "Tocon", 0, 0, 45, 1, 1, solo = true },
			{ "RayoDeSol", 0, 0, 0, 1.4, 1 },
			{ "RamaPuerta", -4.5, 13.7, 45, 1, 1 }, -- puerta calada del camino de afuera
			{ "Lenos", -14, 7.6, 80, 1, 1 }, { "Seta", -14.6, -17, 0, 1, 1 }, { "Seta", -3.4, 17.6, 0, 0.85, 2 },
			{ "PiedraMusgo", -17.4, 17.4, 30, 1, 1 }, { "Bellota", -4.6, -17.4, 100, 1, 1 },
			{ "FresaSilvestre", -21.6, 8.6, 200, 1, 1 },
			{ "Astillas", -9.8, 6.4, 20, 1, 1 }, { "Astillas", -12.6, -2.8, 80, 0.8, 2 }, { "Astillas", 1.6, 10.6, 140, 0.8, 3 },
			{ "Hacha", 3, 30, 135, 1.1, 1, solo = true }, { "TroncoTalado", -4, -32, 70, 1, 1, solo = true },
		},
	}
end
