-- Mapa "Tres claros": propuesta, todavía no está conectada al juego. ModuleScript de ReplicatedStorage.
-- Solo números: forma del suelo, caminos y dónde va cada cosa. No crea piezas ni toca el mapa actual.
-- Todo se mide desde el centro, en bloques: u = de un nido al otro (negativo = colonia 1), v = hacia los lados.
-- Lo que no diga "solo" se repite girado 180 grados para la colonia 2, igual que en Config.
local M = {}

M.ANCHO = 82 -- hoy son 74. El nido se dibuja desde su esquina, así que por dentro queda idéntico
M.BOCA = { -25.9, 0.35 } -- donde la rampa del nido llega a la superficie (sale de Config.BOCA con este ancho)
M.BORDE, M.ISLA = 7.5, 1.15 -- altura de la orilla del bosque y de las lomas de en medio

-- piso abierto: { u, v, radio }
M.CLAROS = {
	{ 0, 0, 11, nombre = "Claro del Sol", solo = true },
	{ 0, 27, 14.5, nombre = "Claro de los Hongos", solo = true },
	{ 0, -27, 14.5, nombre = "Claro del Charco", solo = true },
	{ -28.5, 0, 13, nombre = "Nido" },
	{ -15.5, -7.5, 4.5, nombre = "Entrada de la araña" },
}
-- pasos entre claros: puntos y mitad del ancho
M.PASOS = {
	{ { -30, 0 }, { 0, 0 }, medio = 5.2, nombre = "directo", solo = true },
	{ { -26, 6 }, { -17, 14 }, { -8, 20 }, medio = 3.7, nombre = "a los hongos" },
	{ { -26, -6 }, { -17, -14 }, { -8, -20 }, medio = 3.7, nombre = "al charco" },
	{ { 0, 6 }, { 0, 16 }, medio = 4.5, nombre = "puerta de raíces" }, -- del Sol a los hongos (y girada, al charco)
}
-- medio túnel: zanja entre raíces, con huecos para ver quién pasa
M.RAICES = { { -15.5, 14 }, { -12, 10.5 }, { -8, 7 }, medio = 2.2 }
M.LOMAS = { { -13, 10, 8 }, { -13, -10, 8 } } -- relleno entre pasos: se puede subir
M.CHARCO = { 0, -28, ru = 10.5, rv = 7, hondo = 0.7 } -- poca agua: se camina

-- lo que hay en cada lugar
M.TRONCO = { 0, -28, solo = true }
M.CUEVA = { baja = { -12.6, -8 }, llega = { -2, -6.9 } } -- la misma cueva de hoy, debajo del centro
M.SECRETO = { { -5, 5 }, { -14, 9.5 }, { -24, 10 }, { -35.2, 8.6 } } -- cueva a despensa: el de hoy, 5.7 bloques más largo
M.HONGOS = { { -8.5, 25, 1.8 }, { -7, 33.5, 2.3 }, { 0, 37, 1.8 }, { 7, 33.5, 2.2 }, { 8.5, 25, 1.9 }, { 3, 26, 1.2 }, { -3.5, 29.5, 1.35 } } -- { u, v, tamaño }
M.PIEDRAS = { { 0, 0, 0.7, solo = true }, { -13.5, 0.8, 0.5 } } -- { u, v, tamaño }: cortan la línea de tiro del camino directo
M.PASTO_ALTO = { { -35.5, 6.5 }, { -13, -28 }, { -10, 32 } }
M.PULGONES = { { -34, -7 }, { -4, 38 }, { -9, -36 }, { -33, 7 } }
M.ESCARABAJOS = { { -2.5, 25 } } -- hongos
M.ACORAZADOS = { { -3, -28 } } -- dentro del tronco
M.ARANA = { 0, 0, solo = true }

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
function M.abierto(u, v)
	local m = -99
	for s = 1, -1, -2 do
		local x, y = u * s, v * s
		for _, c in M.CLAROS do m = math.max(m, c[3] - math.sqrt((x - c[1]) ^ 2 + (y - c[2]) ^ 2)) end
		for _, p in M.PASOS do m = math.max(m, p.medio - alCamino(x, y, p)) end
	end
	return m + ruido(u, v, 0.21, 4.4) * 0.9
end
-- lo mismo, contando las lomas de en medio: adentro se juega, afuera es bosque
function M.dentro(u, v)
	local m = M.abierto(u, v)
	for s = 1, -1, -2 do
		for _, c in M.LOMAS do m = math.max(m, c[3] - math.sqrt((u * s - c[1]) ^ 2 + (v * s - c[2]) ^ 2)) end
	end
	return m
end
-- distancia al centro del medio túnel más cercano
function M.enRaices(u, v) return math.min(alCamino(u, v, M.RAICES), alCamino(-u, -v, M.RAICES)) end
function M.enCharco(u, v) return 1 - math.sqrt(((u - M.CHARCO[1]) / M.CHARCO.ru) ^ 2 + ((v - M.CHARCO[2]) / M.CHARCO.rv) ^ 2) - ruido(u, v, 0.3, 7.7) * 0.08 end
-- qué tan adentro de un camino pisado está un punto, para pintarlo
function M.enCamino(u, v)
	local m = -99
	for s = 1, -1, -2 do
		for _, p in M.PASOS do m = math.max(m, p.medio * 0.55 - alCamino(u * s, v * s, p)) end
	end
	return m - math.noise(u * 0.4, v * 0.4, 9.3) * 1.6
end

-- altura del suelo en bloques sobre y = 0, sin las lomas de los hormigueros (esas las pone Mundo)
function M.altura(u, v)
	local a, d = M.abierto(u, v), M.dentro(u, v)
	local h = math.clamp(0.15 + ruido(u, v, 0.12, 3.3) * 0.7, 0, 0.8) * suave(a, 0, 3) * suave(math.abs(v), 4, 7) -- ondas bajitas
	if a < 0 then h = (M.ISLA + ruido(u, v, 0.25, 8.1) * 0.5) * suave(-a, -0.2, 2.6) end
	h *= suave(M.enRaices(u, v), M.RAICES.medio, M.RAICES.medio + 1.3)
	h = math.max(h, (M.BORDE + ruido(u, v, 0.2, 6.2) * 1.4) * suave(-d, -0.3, 5))
	h += 0.9 * (1 - suave(math.sqrt(u * u + (v - 29) ^ 2), 3, 7)) -- lomita al centro de los hongos
	local agua = M.enCharco(u, v)
	if agua > 0 then h = math.min(h, -M.CHARCO.hondo * suave(agua, 0, 0.3)) end
	return h
end

return M
