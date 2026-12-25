-- Mapa "Picnic": un mantel tendido en el pasto, casi plano y abierto, con la comida que dejaron. Formato de LEEME.md.
-- La rebanada de sandía es el túnel, el tenedor es el puente para subirse al sándwich y el plato marca el centro.
-- u = de un nido al otro (negativo = colonia 1), v = hacia los lados, en bloques desde el centro. Se repite girado.
return function(Config, P)
	local ANCHO = 82
	local C, R2 = (ANCHO - 1) / 2, math.sqrt(2)
	local function rgb(n) return Color3.fromRGB(n // 65536, n // 256 % 256, n % 256) end
	-- cuadros claros: las dos colonias y sus marcas se distinguen encima
	local CREMA, ROSA, ROJO, FILO = rgb(0xEFE5D0), rgb(0xE3B9AB), rgb(0xCF8B7E), rgb(0xF6EFE0)
	local function suave(x, a, b)
		local t = math.clamp((x - a) / (b - a), 0, 1)
		return t * t * (3 - 2 * t)
	end
	local function ruido(u, v, f, s) return math.noise(u * f, v * f, s) + math.noise(-u * f, -v * f, s) end
	-- cuánto falta para salirse del mantel, en bloques
	local function mantel(u, v) return math.min(19.5 + v * 0.06 * math.sign(u) - math.abs(u), 17 - u * 0.05 * math.sign(v) - math.abs(v)) end
	local function altura(i, k)
		local u, v = (i + k - 2 * C) / R2, (i - k) / R2
		local h = math.clamp(0.3 + ruido(u, v, 0.12, 6.3) * 0.9, 0, 1.1) * suave(-mantel(u, v), 0.5, 3.5)
		return h * suave(math.abs(v), 3.5, 7)
	end
	local function tonoSuelo(u, v)
		local m = mantel(u, v)
		if m < 0 then return nil end
		if m < 0.7 then return FILO end
		-- los cuadros van con la cuadrícula del piso: así se arma con menos piezas
		local i, k = C + (u + v) / R2 + 0.5, C + (u - v) / R2 + 0.5
		local a, b = i // 4 % 2, k // 4 % 2
		return if a + b == 2 then ROJO elseif a + b == 1 then ROSA else CREMA
	end
	local function entrada(u, v, du, dv, extra)
		local a, b = P(u, v), P(u + du, v + dv)
		extra[1], extra[2], extra[3], extra[4] = a[1], a[2], b[1] - a[1], b[2] - a[2]
		return extra
	end
	return {
		ANCHO = ANCHO, NIDO = { 0, 0 },
		tonoSuelo = tonoSuelo, altura = altura,
		limpio = function(u, v) return mantel(u, v) > -0.6 end,
		libre = function(u, v) return mantel(u, v) < -1.2 end,
		CONTORNO = {
			{ -38, 0 }, { -36.8, 5 }, { -33.6, 9.6 }, { -28.5, 13.6 }, { -24.5, 18.5 }, { -19, 22 }, { -12, 23.6 }, { -5, 22.4 },
			{ 1, 21.4 }, { 7, 22.6 }, { 13, 24.4 }, { 19.5, 22.8 }, { 25, 17.6 }, { 29.5, 12.6 }, { 34.2, 8.8 }, { 37.2, 4.4 },
		},
		CAMINOS = { { puntos = { { -28, 0 }, { -20, 0 } }, medio = 3 }, { puntos = { { -24, 5 }, { -19.5, 9 } }, medio = 1.6 } },
		FRENTE_NIDO = P(-20.5, 0),
		TIERRA_NIDO = { Color3.fromHex("7E5A48"), Color3.fromHex("946E54") }, -- la tierra del hormiguero por dentro: pared y piso
		CUEVA = { -- Una canasta enterrada: el único cuarto cuadrado, de paredes rectas. Los terrones de azúcar sirven para esconderse de la araña
			estilo = "sobras", lisa = true, salas = { { 0, 0, 7.5, 7.5, alto = 4.4, caja = true } },
			pared = Color3.fromRGB(96, 69, 52), piso = Color3.fromRGB(110, 81, 56),
		},
		RAMPA_CUEVA = { a = P(-2, -6.9, 6), b = P(-12.6, -8, 0), medio = 2, alto = 3.8, hondo = 3, loma = 1.6 },
		TUNELES_MAPA = { { P(-5, 5, 4.8), P(-14, 9.5, 4.8), P(-29.7, 10, 4.8), P(-35.2, 8.6, 4.8), radio = 1.5 } },
		TIERRA_TUNEL = { camino = { P(-6.0, 5.5), P(-14, 9.5), P(-29.7, 10), P(-34.1, 8.9) }, estrecho = P(-31.2, 9.9), sale = P(-35.2, 8.6) },
		ENTRADAS = { entrada(-12.3, -8, 10, 1, { cueva = true, tam = 0.55 }) },
		VEREDAS = { { P(-20.5, -4), P(-14.5, -8), cueva = true } },
		DESVIOS = { cueva = Color3.fromRGB(90, 225, 205), montana = Color3.fromRGB(165, 140, 240), tronco = Color3.fromRGB(190, 235, 80) },
		PLANOS = { P(-20.5, 0, 5), P(-14, -8.1, 3) },
		LUCES_NEUTRALES = { P(-7.8, 0.6, 5), P(3.4, -5, 5) },
		PIEZAS = { (function()
			local q = P(-22.6, -13.4)
			return { "PastoAlto", q[1], q[2], 0, tam = 0.8 }
		end)() },
		PULGONES = { P(-22, 13.5, 0), P(-12, 20.5, 0), P(3, 19.6, 0), P(-22.5, -9.5, 0), P(-6, -20, 0) },
		PULGON_TRONCO = P(0, 0, 0),
		ESCARABAJOS = { P(-14.5, 14.5, 0) },
		ACORAZADOS = { P(-10, 18.6, 0) },
		PASOS = {
			{ P(-13, -2), P(-4, 0), P(4, 0), P(13, 2), peso = 4 },
			{ P(-17.5, 9), P(-10, 13), P(-4, 13), P(6, 12.6), P(18, 9), peso = 2 },
			{ P(-18, -9), P(-6, -12.6), P(4, -13), P(10, -13), P(17.5, -9), peso = 2 },
		},
		LIBRES = { { 0, 0, 10 } },
		MUERTAS = { { 8, 4, "Oecophylla", 40 }, { -7, -2.5, "Solenopsis", 200 }, { 15, -13, "Pheidole", 110 } }, -- { u, v, especie, giro }
		APARTADOS = { { -4, 30, 7 }, { 21, 29, 4 } }, -- { u, v, radio }: ahí no nacen troncos, son de la canasta y la manzana
		-- { pieza, u, v, giro en grados, tamaño, semilla }
		BOSQUE = {
			{ "Plato", 0, 0, 0, 1, 1, solo = true },
			{ "Sandia", -4, 13, 45, 1, 1 }, -- medio túnel del camino de afuera
			{ "Sandwich", -15.5, -16.4, 135, 0.9, 1 },
			{ "Queso", -9, 5.4, 20, 1, 1 }, { "Uvas", -16.8, 5.2, 0, 1, 2 },
			{ "Canasta", -4, 29.5, 135, 1.1, 1 }, { "Manzana", 21, 28, 160, 1.2, 1 },
		},
	}
end
