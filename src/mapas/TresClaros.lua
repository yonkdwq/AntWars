-- Mapa "Tres claros". Formato de LEEME.md: lo que devuelve se copia encima de Config.
-- Medidas en bloques desde el centro: u = de un nido al otro (negativo = colonia 1), v = hacia los lados.
-- Una sola vez en el mapa: los hongos (v > 0) y el charco (v < 0). Quedan a la misma distancia de los dos nidos.
local CLAROS = {
	{ 0, 0, 13, 7.5, nombre = "Claro del Sol", solo = true },
	{ 0, 24, 22.5, 14.5, nombre = "Claro de los Hongos", solo = true },
	{ 0, -24, 22.5, 14.5, nombre = "Claro del Charco", solo = true },
	{ -26.5, 0, 11.5, nombre = "Nido" },
	{ -15.5, -7.5, 4.5, nombre = "Entrada de la araña" },
}
local PASOS_ABIERTOS = {
	{ { -28, 0 }, { 0, 0 }, medio = 5.2, nombre = "directo", solo = true },
	{ { -26, 6 }, { -18, 12 }, { -10, 16.5 }, medio = 4, nombre = "a los hongos" },
	{ { -26, -6 }, { -18, -12 }, { -10, -16.5 }, medio = 4, nombre = "al charco" },
	{ { 0, 4 }, { 0, 13 }, medio = 2.6, nombre = "tronco corto" }, -- atajo del Sol a los hongos (y girado, al charco)
}
local RAICES = { { -17, 7.3 }, { -12.7, 9.5 }, { -8.5, 11.7 }, medio = 2.4 } -- medio túnel: rodea la pelea del centro
local CHARCO = { 0, -18.5, ru = 11, rv = 6, hondo = 0.7 } -- poca agua: se camina
local T1, T2 = Color3.fromRGB(79, 216, 200), Color3.fromRGB(165, 140, 240) -- hongos: turquesa y violeta
local ISLA = 1.15 -- altura de las lomas de en medio

local function suave(x, a, b)
	local t = math.clamp((x - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end
local function alTramo(u, v, a, b)
	local x, y = b[1] - a[1], b[2] - a[2]
	local t = math.clamp(((u - a[1]) * x + (v - a[2]) * y) / (x * x + y * y), 0, 1)
	return math.sqrt((u - a[1] - x * t) ^ 2 + (v - a[2] - y * t) ^ 2)
end
local function alCamino(u, v, p)
	local d = math.huge
	for n = 1, #p - 1 do d = math.min(d, alTramo(u, v, p[n], p[n + 1])) end
	return d
end
-- ruido igual para las dos colonias
local function ruido(u, v, f, s) return math.noise(u * f, v * f, s) + math.noise(-u * f, -v * f, s) end

-- qué tan adentro del piso abierto está un punto; negativo = afuera
local function abierto(u, v)
	local m = -99
	for s = 1, -1, -2 do
		local x, y = u * s, v * s
		for _, c in CLAROS do
			local ru, rv = c[3], c[4] or c[3]
			m = math.max(m, (1 - math.sqrt(((x - c[1]) / ru) ^ 2 + ((y - c[2]) / rv) ^ 2)) * math.min(ru, rv))
		end
		for _, p in PASOS_ABIERTOS do m = math.max(m, p.medio - alCamino(x, y, p)) end
	end
	return m + ruido(u, v, 0.21, 4.4) * 0.9
end
-- distancia al centro del medio túnel más cercano
local function enRaices(u, v) return math.min(alCamino(u, v, RAICES), alCamino(-u, -v, RAICES)) end
local function enCharco(u, v) return 1 - math.sqrt(((u - CHARCO[1]) / CHARCO.ru) ^ 2 + ((v - CHARCO[2]) / CHARCO.rv) ^ 2) - ruido(u, v, 0.3, 7.7) * 0.08 end
local function altura(u, v)
	local a = abierto(u, v)
	local h = math.clamp(0.15 + ruido(u, v, 0.12, 3.3) * 0.7, 0, 0.8) * suave(a, 0, 3) * suave(math.abs(v), 4, 7) -- ondas bajitas
	if a < 0 then h = (ISLA + ruido(u, v, 0.25, 8.1) * 0.5) * suave(-a, -0.2, 2.6) end
	h *= suave(enRaices(u, v), RAICES.medio, RAICES.medio + 1.3)
	h += 0.9 * (1 - suave(math.sqrt(u * u + (v - 28) ^ 2), 3, 7)) -- lomita entre los hongos
	local agua = enCharco(u, v)
	return if agua > 0 then math.min(h, -CHARCO.hondo * suave(agua, 0, 0.3)) else h
end

return function(Config, P)
	local ANCHO = 82
	local function solo(p)
		p.solo = true
		return p
	end
	local function entrada(u, v, du, dv)
		local a, b = P(u, v), P(u + du, v + dv)
		return { a[1], a[2], b[1] - a[1], b[2] - a[2] }
	end
	-- "tam" = tamaño de la pieza; Vector3 si no crece parejo
	local function pieza(nombre, u, v, giro, tam, unica)
		local p = P(u, v)
		return { nombre, p[1], p[2], giro, tam = tam, solo = unica }
	end
	local cueva = entrada(-12.3, -8, 10, 1)
	cueva.cueva, cueva.tam = true, 0.55
	return {
		ANCHO = ANCHO,
		NIDO = { 0, 0 },
		CONTORNO = {
			{ 37.7, 0.0 }, { 37.0, 2.6 }, { 36.3, 5.1 }, { 35.2, 7.5 }, { 33.3, 9.5 }, { 30.7, 11.2 },
			{ 26.6, 11.8 }, { 23.8, 12.6 }, { 22.1, 13.8 }, { 21.0, 15.2 }, { 20.8, 17.4 }, { 22.4, 21.7 },
			{ 21.9, 24.3 }, { 22.0, 28.1 }, { 20.4, 30.3 }, { 18.8, 32.5 }, { 16.7, 34.2 }, { 14.0, 34.7 },
			{ 11.7, 36.0 }, { 9.3, 37.5 }, { 6.8, 38.5 }, { 4.0, 38.3 }, { 1.4, 38.8 }, { -1.3, 38.2 },
			{ -4.0, 38.0 }, { -6.7, 37.9 }, { -9.3, 37.5 }, { -11.8, 36.3 }, { -14.3, 35.4 }, { -16.5, 33.8 },
			{ -18.5, 32.0 }, { -20.3, 30.1 }, { -21.7, 27.8 }, { -22.6, 25.1 }, { -20.6, 19.9 }, { -19.2, 16.1 },
			{ -20.4, 14.8 }, { -21.9, 13.7 }, { -23.8, 12.7 }, { -25.9, 11.6 }, { -29.4, 10.7 }, { -33.5, 9.6 },
			{ -35.6, 7.6 }, { -36.6, 5.1 }, { -37.4, 2.6 },
		},
		altura = function(i, k)
			local c = (ANCHO - 1) / 2
			return altura((i + k - 2 * c) / math.sqrt(2), (i - k) / math.sqrt(2))
		end,
		CAMINOS = {
			{ puntos = { { -26, 0 }, { 26, 0 } }, medio = 3 },
			{ puntos = { { -24, 5 }, { -18, 11.5 }, { -10, 15.5 }, { 0, 17 } }, medio = 2.2 },
			{ puntos = { { -24, -5 }, { -20, -11.5 }, { -10, -16 }, { -6, -17 } }, medio = 2.2 },
			{ puntos = { { 0, 0 }, { 0, 14 } }, medio = 1.6 },
		},
		FRENTE_NIDO = P(-20.5, 0),

		-- la cueva de hoy, sin cambios; solo se alarga el túnel secreto porque los nidos quedan más lejos
		TIERRA_NIDO = { Color3.fromHex("624A30"), Color3.fromHex("74603C") }, -- la tierra del hormiguero por dentro: pared y piso
		CUEVA = { -- Tres cuartos en fila, como los tres claros de arriba. La araña vive en el de en medio; por las orillas se le da la vuelta
			estilo = "raices",
			salas = { { 0, 0, 4.6, 4.4 }, { -11.2, -0.8, 4.4, 4.8 } },
			galerias = { { { 0, 0 }, { -11.2, -0.8 }, radio = 2.3, alto = 4 }, { { -1, -7 }, { -3.4, -4.7 }, { -6.2, -3.4 }, { -9, -2 }, radio = 2.1, alto = 3.8 }, { { -0.6, -7.4 }, { 5, -7.4 }, { 9.4, -5.2 }, { 11.2, -1 }, radio = 2.2, alto = 3.8 } },
			pared = Color3.fromRGB(80, 57, 45), piso = Color3.fromRGB(84, 72, 50),
		},
		RAMPA_CUEVA = { a = P(-2, -6.9, 6), b = P(-12.6, -8, 0), medio = 2, alto = 3.8, hondo = 3, loma = 1.9 }, -- loma baja: no tapa el centro
		TUNELES_MAPA = { { P(-5, 5, 4.8), P(-14, 9.5, 4.8), P(-29.7, 10, 4.8), P(-35.2, 8.6, 4.8), radio = 1.5 } },
		TIERRA_TUNEL = { camino = { P(-10.5, 7.8), P(-14, 9.5), P(-29.7, 10), P(-34.1, 8.9) }, estrecho = P(-31.2, 9.9), sale = P(-35.2, 8.6) },
		ENTRADAS = { cueva, solo(entrada(-6, -17, 1, 0)), solo(entrada(6, -17, -1, 0)) },
		VEREDAS = { { P(-20.5, -4), P(-14.5, -8), cueva = true } },
		DESVIOS = { cueva = Color3.fromRGB(90, 225, 205), montana = Color3.fromRGB(165, 140, 240), tronco = Color3.fromRGB(190, 235, 80) }, -- sin naranja: es del rival
		PLANOS = { P(-20.5, 0, 5), P(-14, -8.1, 3) },
		LUCES_NEUTRALES = { P(-9, 2.2, 5), P(-0.5, -3.6, 5) },

		PIEZAS = {
			pieza("TroncoHueco", 0, -17, 45, 1, true), -- la ruta del charco pasa por dentro
			pieza("TroncoHueco", 0, 9.3, -45, Vector3.new(1.2, 0.62, 0.48)), -- tronco corto: atajo del Sol a cada claro
			pieza("PiedraEscalable", 0, 0, 34, 0.7, true), -- las piedras cortan la línea de tiro del camino directo
			pieza("PiedraEscalable", -13.5, 2.6, 34, 0.45), -- a un lado: deja ver de nido a nido
			pieza("PastoAlto", -17, -24, 0), pieza("PastoAlto", -9, 31, 0),
		},
		-- ninguno atrás de un nido: ahí se juntaba ADN sin riesgo
		PULGONES = { P(-17, -14, 0), P(-19, 14.5, 0), P(-17, 26, 0), P(17, 26, 0), P(-5, 35, 0), P(6, 34, 0), P(-4, 25.5, 0) },
		PULGON_TRONCO = P(0, -17, 0),
		ESCARABAJOS = { solo(P(-6, 18, 0)), solo(P(6, 18, 0)) }, -- a los lados de los hongos
		ACORAZADOS = { solo(P(-14, -17, 0)), solo(P(14, -17, 0)) }, -- en tierra, a cada lado del charco

		-- rodean la piedra del centro y la loma de la bajada a la cueva
		PASOS = {
			{ P(-13.5, -2.6), P(0, -3.6), P(13.5, 2.6), peso = 4 },
			{ P(-17.5, 12), P(-10, 15.8), P(0, 17), P(10, 16), P(17.5, 14.3), P(22.5, 8), peso = 2 },
			{ P(-22.5, -8), P(-17.5, -14.3), P(-10, -16.6), P(0, -17), P(10, -16.6), P(17.5, -12), peso = 2 },
		},
		MUERTAS = { { 7, 4.5, "Atta", 40 }, { -9, 2, "Solenopsis", 200 }, { 18, -14, "Oecophylla", 110 }, { -6, 22, "Pheidole", 300 }, { 13, 24, "Polyrhachis", 15 } }, -- { u, v, especie, giro }
		LIBRES = { { 0, 0, 11 }, { -12.7, 9.5, 5 }, { 0, 9.3, 5 }, { 0, 17, 5 }, { 10, 16, 4 }, { -10, 15.8, 4 } },

		AGUA = { { u = CHARCO[1], v = CHARCO[2], ru = CHARCO.ru, rv = CHARCO.rv, nivel = -0.2 } },
		HONGOS = { { -11.5, 22.5, 2, T1 }, { -6, 30, 2.3, T2 }, { 2, 33, 1.7, T1 }, { 9, 29, 2.2, T2 }, { 12.5, 21, 1.9, T1 }, { -3.5, 12.6, 1.3, T2 }, { 3.5, 12.6, 1.4, T1 }, { 1, 23, 1.5, T2 } },
		-- piezas de Bosque.lua: { pieza, u, v, giro en grados, tamaño, semilla }. Se repiten giradas
		BOSQUE = {
			{ "RayoDeSol", 0, 0, 0, 1.2, 1, solo = true },
			{ "RaizTunel", -12.7, 9.5, 73, 1.12, 1 }, { "RaizSuelo", -19, -16.5, 109, 1, 3 },
			{ "Bellota", -9, -19, 29, 1.2, 1 }, { "Pina", -16.5, 29.5, 115, 1.2, 1 }, { "Bellota", 9, 27, 52, 1.2, 1 },
			{ "Ramita", -21, -9.5, 23, 1, 1 }, { "HojaEnrollada", -13.5, 23.5, 52, 1, 2 }, { "PiedraMusgo", 5, -29, 29, 1.1, 2 }, { "Pina", -8, -29, 57, 1.2, 1 },
		},
	}
end
