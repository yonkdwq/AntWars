-- Mapa "Desierto": un óvalo disparejo y un poco largo, de arena casi plana y con muy poco encima. Formato de LEEME.md.
-- Se ve de lejos quién viene y qué hormiga es: la cobertura son piedras bajas, nopales y unas costillas enterradas.
-- u = de un nido al otro (negativo = colonia 1), v = hacia los lados, en bloques desde el centro. Se repite girado.
return function(Config, P)
	local ANCHO = 82
	local C, R2 = (ANCHO - 1) / 2, math.sqrt(2)
	local function rgb(n) return Color3.fromRGB(n // 65536, n // 256 % 256, n % 256) end
	local ARENA, CLARA, OSCURA, PISADA = rgb(0xD9AF72), rgb(0xE1BA80), rgb(0xCD9E60), rgb(0xD1A367)
	local function suave(x, a, b)
		local t = math.clamp((x - a) / (b - a), 0, 1)
		return t * t * (3 - 2 * t)
	end
	local function ruido(u, v, f, s) return math.noise(u * f, v * f, s) + math.noise(-u * f, -v * f, s) end
	-- dunas bajas y alargadas; el centro y el frente de los nidos quedan parejos
	local function altura(i, k)
		local u, v = (i + k - 2 * C) / R2, (i - k) / R2
		local lomo = 0.5 + 0.5 * math.sin(v * 0.62 + ruido(u, v, 0.06, 2.2) * 3) * math.cos(u * 0.09)
		local h = math.clamp(0.1 + lomo * 0.75 + ruido(u, v, 0.1, 5.1) * 0.35, 0, 1.15)
		return h * suave(math.abs(v), 3.5, 7.5) * suave(math.sqrt(u * u + v * v), 6, 11)
	end
	-- manchas grandes de arena: pocos tonos, para que el piso se arme con menos piezas
	local function tonoSuelo(u, v)
		local n = ruido(u, v, 0.11, 8.4)
		if math.abs(v + 1.4 * math.sin(u * 0.2)) < 2.4 + n and math.abs(u) < 27 then return PISADA end
		return if n > 0.42 then CLARA elseif n < -0.42 then OSCURA else ARENA
	end
	local function entrada(u, v, du, dv, extra)
		local a, b = P(u, v), P(u + du, v + dv)
		extra[1], extra[2], extra[3], extra[4] = a[1], a[2], b[1] - a[1], b[2] - a[2]
		return extra
	end
	local tipos = table.clone(Config.TIPOS)
	tipos[1] = { nombre = "Arena", dureza = 3, color = ARENA }
	tipos[2] = { nombre = "Tierra", dureza = 4, color = rgb(0xA8703F) }
	tipos[7] = { nombre = "Camino", dureza = 4, color = PISADA }
	-- los mismos bichos de siempre con otra figura y otro nombre: vida, daño, ADN y paso no cambian (Config.BICHOS)
	for clase, d in { pulgon = { "cochinilla", "Cochinilla", 0xF4EFE6 }, escarabajo = { "pinacate", "Pinacate", 0x382E28 }, acorazado = { "pinacate acorazado", "Pinacate", 0x382E28 } } do
		local b = Config.BICHOS[clase]
		b.nombre, b.molde, b.tinte, b.color = d[1], d[2], nil, rgb(d[3])
	end
	-- cielo cálido y limpio
	local D, N = Config.CIELO.deDia, Config.CIELO.deNoche
	D.lejos, D.aire, D.fondo, D.tinte = rgb(0xDDB98C), rgb(0xEAD2AC), rgb(0xD9A777), rgb(0xFFF6E6)
	N.aire, N.fondo = rgb(0x6A6484), rgb(0x584C68)
	return {
		ANCHO = ANCHO, NIDO = { 0, 0 },
		TEMA = { suelo = { CLARA, OSCURA }, seco = rgb(0xC9A65E) },
		TIPOS = tipos, tonoSuelo = tonoSuelo, altura = altura,
		CONTORNO = {
			{ -38.4, 0 }, { -37.2, 5 }, { -34, 9.4 }, { -29, 12.6 }, { -24, 16 }, { -18, 19.6 }, { -11.5, 22 }, { -4, 22.2 },
			{ 2.5, 20.6 }, { 8.5, 20.8 }, { 14.5, 22.6 }, { 20, 20.4 }, { 25.5, 15 }, { 30.5, 11 }, { 35, 8 }, { 37.6, 4.2 },
		},
		CAMINOS = {
			{ puntos = { { -26, 0 }, { 0, 0 } }, medio = 2.4 },
			{ puntos = { { -23, 5 }, { -14, 12 }, { 0, 14.5 }, { 14, 14 } }, medio = 1.6 },
		},
		EVENTO = "arena",
		PRESAS = "cochinillas y pinacates", -- como los llama la ayuda
		FRENTE_NIDO = P(-20.5, 0),
		TIERRA_NIDO = { Color3.fromHex("A06E3E"), Color3.fromHex("B4864E"), Enum.Material.Sand }, -- la tierra del hormiguero por dentro: pared y piso
		CUEVA = { -- Una grieta alta en zigzag, ancha para pelear, con un cuarto de cristales en cada punta
			estilo = "cristales",
			salas = { { -12.4, -2.4, 4, 4 }, { 0, 0, 3.6, 3.6, alto = 4.6 } },
			galerias = { { { -12.4, -2.4 }, { -6.8, 4.6 }, { 0, 0 }, radio = 2.5, alto = 4.6 }, { { -3.4, 5.6 }, { 0, 6 }, radio = 1.8, alto = 4 }, { { -0.8, -6.8 }, { -2.2, -5 }, { -5, -3.4 }, { -8, -2.8 }, { -12, -2.4 }, radio = 2.3, alto = 3.8 }, { { -1, -7.2 }, { 4.2, -7.4 }, { 6.8, -4.6 }, radio = 2.1, alto = 3.8 } },
			pilares = { { -6.6, 0.4, 0.45, -5, -0.4 } },
			pared = Color3.fromRGB(185, 132, 80), piso = Color3.fromRGB(208, 164, 104),
		},
		RAMPA_CUEVA = { a = P(-2, -6.9, 6), b = P(-12.6, -8, 0), medio = 2, alto = 3.8, hondo = 3, loma = 1.6 },
		TUNELES_MAPA = { { P(-5, 5, 4.8), P(-14, 9.5, 4.8), P(-29.7, 10, 4.8), P(-35.2, 8.6, 4.8), radio = 1.5 } },
		TIERRA_TUNEL = { camino = { P(-8.9, 6.9), P(-14, 9.5), P(-29.7, 10), P(-34.1, 8.9) }, estrecho = P(-31.2, 9.9), sale = P(-35.2, 8.6) },
		ENTRADAS = { entrada(-12.3, -8, 10, 1, { cueva = true, tam = 0.55 }) },
		VEREDAS = { { P(-20.5, -4), P(-14.5, -8), cueva = true } },
		DESVIOS = { cueva = Color3.fromRGB(90, 225, 205), montana = Color3.fromRGB(165, 140, 240), tronco = Color3.fromRGB(190, 235, 80) },
		PLANOS = { P(-20.5, 0, 5), P(-14, -8.1, 3) },
		LUCES_NEUTRALES = { P(-11.6, 0.6, 5), P(2.8, -8, 5) },
		PIEZAS = { (function()
			local q = P(-19, -13.5)
			return { "PastoAlto", q[1], q[2], 0, tam = 0.8 }
		end)() },
		PULGONES = { P(-14, 6, 0), P(-18, -10, 0), P(-21, 12, 0), P(-5, 7, 0), P(-16, -19, 0), P(-8, -14, 0) }, -- tres cerca del nido y tres lejos
		PULGON_TRONCO = P(0, 0, 0),
		ESCARABAJOS = { P(-3, 17.5, 0) },
		ACORAZADOS = { P(-13, 17.5, 0) },
		PASOS = {
			{ P(-13, -2), P(0, 0), P(13, 2), peso = 4 },
			{ P(-17.5, 9), P(-9, 13.5), P(0, 14.8), P(10, 13.8), P(18, 9), peso = 2 },
			{ P(-18, -9), P(-10, -13.8), P(0, -14.8), P(9, -13.5), P(17.5, -9), peso = 2 },
		},
		LIBRES = { { 0, 0, 10 } },
		MUERTAS = { { 8, 4, "Paraponera", 40 }, { -6, -3, "Atta", 200 }, { 15, -12, "Solenopsis", 110 } }, -- { u, v, especie, giro }
		-- { pieza, u, v, giro en grados, tamaño, semilla }
		BOSQUE = {
			{ "Costillas", -4, 11.2, 48, 1.05, 1 }, -- medio túnel junto al camino de afuera
			{ "PiedraArena", -7.5, 4.2, 70, 1, 1 }, { "PiedraArena", -17, 16.8, 20, 1.2, 2 },
			{ "Nopal", -13.5, 8.6, 30, 1.1, 1 }, { "Nopal", 5, 18.6, 80, 1.2, 2 }, { "Nopal", -22, -11.4, 10, 1, 3 },
			{ "Saguaro", -10.5, 19.6, 0, 1, 1 },
		},
	}
end
