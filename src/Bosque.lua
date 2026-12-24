-- ModuleScript en ServerScriptService. Piezas de bosque vistas desde el tamaño de una hormiga, para el mapa nuevo.
-- No toca el mapa actual: nadie lo llama todavía. Ejemplo:
--   Bosque.poner(padre, solidos, "RaizTunel", CFrame.new(piso) * CFrame.Angles(0, giro, 0), { tam = 1, semilla = 3 })
-- padre = workspace.Mapa (adorno que se atraviesa); solidos = workspace.Mundo (lo que choca: ahí lo ven los rayos).
-- El piso de cada pieza está en y = 0 y su largo corre sobre Z. La misma semilla da siempre la misma pieza,
-- así las dos mitades del mapa salen iguales.
-- Colores: nada de naranja vivo ni azul brillante, que son de las marcas de rival y aliada (Config.MARCAS).
local Bosque = {}
local V, C, A = Vector3.new, CFrame.new, CFrame.Angles
local function hex(n) return Color3.fromRGB(n // 65536, n // 256 % 256, n % 256) end

local CORTEZA, CORTEZA2, CORTEZA3, MADERA = hex(0x4E382C), hex(0x64483A), hex(0x7A5A44), hex(0xB89468)
local RAIZ, RAIZ2 = hex(0x6B4E3A), hex(0x82624A)
local MUSGO, MUSGO2, MUSGO3 = hex(0x4F7038), hex(0x6B8C42), hex(0x8CA650)
local ROCA, ROCA2 = hex(0x6E6C66), hex(0x84817A)
local HOJAS = { { hex(0x7A5A3C), hex(0x92704A) }, { hex(0x7E7A42), hex(0x989352) }, { hex(0xA68F5E), hex(0xBCA672) }, { hex(0x6A4440), hex(0x80554C) } }
local VERDES = { hex(0x39673E), hex(0x4C7F3C), hex(0x689240), hex(0x8FB652) }

-- Lo que choca va con S; lo chiquito sin sombra, con N
local S, N = { solida = true }, { sinSombra = true }

-- viga de "a" a "b"; "g" ancho, "h" alto
local function viga(pon, a, b, g, h, color, op)
	pon(V(g, h, (b - a).Magnitude + math.min(g, h) * 0.5), CFrame.lookAt(a, b) * C(0, 0, -(b - a).Magnitude / 2), color, op)
end

-- media vuelta de raíz sobre el paso. Choca completa: se puede trepar y nadie la atraviesa
local function arco(pon, z, medio, alto, g, r)
	local p = {}
	for n = 0, 6 do
		local a = math.pi * n / 6
		p[n] = V(-math.cos(a) * medio, math.sin(a) ^ 0.7 * alto - (if n % 6 == 0 then 2 else 0), z + r:NextNumber(-1.6, 1.6))
	end
	for n = 0, 5 do
		local grueso = g * (if n == 0 or n == 5 then 1.35 elseif n == 1 or n == 4 then 1.1 else 0.9)
		viga(pon, p[n], p[n + 1], grueso, grueso, if n % 2 == 0 then RAIZ else RAIZ2, S)
	end
	return p
end

-- cada una: función que dibuja, y datos para acomodarla. radio y alto en studs con tam = 1
local P = {}
Bosque.CATALOGO = P

P.HojaSeca = { radio = 9, alto = 1, uso = "tirada en el piso; se camina encima", dibujar = function(pon, r)
	local t = HOJAS[r:NextInteger(1, #HOJAS)]
	for n, w in { 4.5, 8.5, 10, 7.5, 3.5 } do
		local z, dobla = (n - 3) * 3.4, (n - 3) * 0.07
		for _, l in { -1, 1 } do
			pon(V(w / 2 + 0.1, 0.3, 3.5), C(0, 0.15 + math.abs(n - 3) * 0.12, z) * A(-dobla, 0, l * 0.13) * C(l * w / 4, 0, 0), t[(n + (l + 1) // 2) % 2 + 1], N)
		end
	end
	pon(V(0.5, 0.35, 21), C(0, 0.35, 2), t[1]:Lerp(Color3.new(), 0.3), N)
end }

P.HojaEnrollada = { radio = 17, alto = 15, uso = "medio túnel corto; paso de 23 de ancho", dibujar = function(pon, r)
	local t = HOJAS[r:NextInteger(1, 3)]
	-- hoja abarquillada: cubre un lado y la mitad del techo, el otro lado queda abierto
	local p = { V(-13, -1, 0), V(-14.5, 6, 0), V(-11, 12, 0), V(-4, 15, 0), V(4, 14.5, 0) }
	for n = 1, 4 do
		local a, b = p[n], p[n + 1]
		local d = b - a
		local largo = ({ 26, 30, 28, 20 })[n]
		pon(V(d.Magnitude + 0.5, 0.8, largo), C((a + b) / 2) * A(0, 0, math.atan2(d.Y, d.X)), t[n % 2 + 1], S)
	end
	for _, z in { -8, 0, 8 } do
		viga(pon, p[2] + V(0.7, 0, z), p[3] + V(0.7, -0.6, z + 1), 0.6, 0.6, t[1]:Lerp(Color3.new(), 0.3), N)
		viga(pon, p[3] + V(0, 0.7, z + 1), p[4] + V(0, 0.7, z + 2), 0.6, 0.6, t[1]:Lerp(Color3.new(), 0.3), N)
	end
end }

P.RaizArco = { radio = 18, alto = 18, uso = "puerta sobre una vereda; paso de 26 de ancho", dibujar = function(pon, r)
	local p = arco(pon, 0, 15, 17, 3.6, r)
	pon(V(5, 0.9, 4), C(p[3] + V(-2, 2, 0)) * A(0, 0, 0.12), MUSGO2, N)
	pon(V(2.6, 0.8, 3), C(p[3] + V(1.5, 2.4, 0)), MUSGO3, N)
	viga(pon, p[5], p[5] + V(1, -6, 2), 0.7, 0.7, RAIZ, N)
end }

P.RaizTunel = { radio = 27, alto = 18, uso = "medio túnel de costillas; largo 44, paso de 26", dibujar = function(pon, r)
	local antes
	for n = 0, 3 do
		local p = arco(pon, -19.5 + n * 13, 15, 15 + (n % 2) * 2, 3.2, r)
		if antes then -- raíces que corren a lo largo y dejan ver entre una y otra
			viga(pon, antes[3], p[3], 2.6, 2.2, RAIZ2, S)
			viga(pon, antes[1 + n % 2], p[1 + n % 2], 1.6, 1.6, RAIZ, S)
			viga(pon, antes[5], p[5], 1.4, 1.4, RAIZ, S)
		end
		if n % 2 == 0 then pon(V(4.5, 0.8, 5), C(p[3] + V(0, 1.7, 1)), MUSGO2, N) end
		antes = p
	end
	for _, l in { -1, 1 } do -- zoclo bajo: guía el paso y tapa poco
		viga(pon, V(l * 15.4, 0.8, -21), V(l * 15.4, 0.8, 21), 3, 3.4, CORTEZA3, S)
	end
end }

P.RaizSuelo = { radio = 20, alto = 3, uso = "borde bajo que guía sin tapar; largo 38", dibujar = function(pon, r)
	local antes = V(0, 0.2, -19)
	for n = 1, 5 do
		local b = V(math.sin(n * 1.7 + r:NextNumber()) * 3, 1.2 - math.abs(n - 2.5) * 0.35, -19 + n * 7.6)
		local g = 4.4 - n * 0.5
		viga(pon, antes, b, g, g * 0.9, if n % 2 == 0 then RAIZ else RAIZ2, S)
		if n == 2 then pon(V(2.6, 0.5, 5), CFrame.lookAt(antes, b) * C(0.3, g * 0.45 + 0.1, -4), MUSGO2, N) end -- pegado a la raíz
		antes = b
	end
end }

P.Hongos = { radio = 5, alto = 8, uso = "racimo opaco: los que brillan siguen marcando desvíos", dibujar = function(pon, r)
	local giro = r:NextNumber(0, 6)
	for n, d in { { 0, 6.2, 1 }, { 3.2, 3.8, 0.68 }, { 3.4, 2.6, 0.5 } } do
		local a = giro + n * 2.4
		local x, z, h, s = math.cos(a) * d[1], math.sin(a) * d[1], d[2], d[3]
		pon(V(1.6 * s, h + 0.6, 1.6 * s), C(x, h / 2 - 0.3, z), hex(0xD9C9A6), S)
		pon(V(6 * s, 1.1 * s, 4.4 * s), C(x, h, z), hex(0x8A6A52), S)
		pon(V(4.4 * s, 1.08 * s, 6 * s), C(x, h, z), hex(0x8A6A52))
		pon(V(4 * s, 1 * s, 4 * s), C(x, h + 1 * s, z), hex(0xA5856A))
	end
end }

P.HongoSombrilla = { radio = 9, alto = 24, uso = "solo en la orilla: el sombrero tapa", dibujar = function(pon, r)
	pon(V(3.4, 12, 3.4), C(0, 5, 0), hex(0xCDBB96), S)
	pon(V(2.8, 9, 2.8), C(0.5, 15, 0), hex(0xE0D1AE), S)
	pon(V(4.4, 0.7, 4.4), C(0.4, 14, 0), hex(0xEFE4C8))
	pon(V(16, 1, 11), C(0.5, 19.4, 0), hex(0xD8C8A2))
	pon(V(18, 2, 12), C(0.5, 20.8, 0), hex(0x7C4B48))
	pon(V(12, 1.96, 18), C(0.5, 20.8, 0), hex(0x7C4B48))
	pon(V(12.5, 1.8, 12.5), C(0.5, 22.6, 0), hex(0x91605A))
	pon(V(6.5, 1.3, 6.5), C(0.5, 24.1, 0), hex(0xA2736A))
	for n = 1, 4 do
		local a = n * 1.57 + r:NextNumber()
		pon(V(1.7, 0.5, 1.7), C(0.5 + math.cos(a) * 4.4, 23.7, math.sin(a) * 4.4), hex(0xEADFC4), N)
	end
end }

P.Helecho = { radio = 13, alto = 14, uso = "orilla y rincones; se atraviesa", dibujar = function(pon, r)
	for n = 1, 6 do
		local giro = A(0, n * math.pi / 3 + r:NextNumber(-0.2, 0.2), 0)
		local e = r:NextNumber(0.8, 1.1)
		local p = { V(0, 0, 0), V(0, 7, -2.4), V(0, 11, -6.5), V(0, 10.5, -11.5), V(0, 7, -15) }
		for m = 1, 4 do
			local a, b = giro * (p[m] * e), giro * (p[m + 1] * e)
			viga(pon, a, b, ({ 0.8, 5.4, 4.4, 2.2 })[m], 0.4, VERDES[({ 1, 1, 2, 3 })[m]], if m == 1 then N else nil)
		end
	end
end }

P.PiedraMusgo = { radio = 8, alto = 8, uso = "cobertura; se puede trepar", dibujar = function(pon, r)
	pon(V(13, 5, 11), C(0, 1.9, 0) * A(0, 0.2, 0), ROCA, S)
	pon(V(8.5, 3, 8), C(-0.8, 5.6, 0.4) * A(0, 0.5, 0), ROCA2, S)
	pon(V(5, 3.4, 5), C(6, 1, 4) * A(0, 0.8, 0), ROCA2, S)
	pon(V(6.6, 0.7, 6), C(-1.2, 7.2, 0.6) * A(0, 0.5, 0), MUSGO2, N)
	pon(V(5, 0.7, 4), C(4, 4.6, -2.6) * A(0, 0.2, 0), MUSGO, N)
	pon(V(3, 3.4, 0.6), C(-3, 3.2, -5.4) * A(0, 0.2, 0), MUSGO, N)
end }

P.Ramita = { radio = 16, alto = 4, uso = "estorbo bajo; se brinca o se trepa", dibujar = function(pon)
	viga(pon, V(-1, 1, -15), V(0.6, 1.5, 1), 2.4, 2.4, CORTEZA3, S)
	viga(pon, V(0.6, 1.5, 1), V(-0.8, 1, 14), 1.9, 1.9, CORTEZA2, S)
	viga(pon, V(0.4, 1.4, -1), V(6.5, 3.4, 6), 1.1, 1.1, CORTEZA3, S)
	pon(V(1.7, 1.7, 0.3), CFrame.lookAt(V(-1.1, 1, -15.7), V(-2.7, 0.5, -31.7)), MADERA, N)
	pon(V(3.6, 0.3, 2.2), C(7.5, 3.9, 6.9) * A(0.3, 0.8, 0.2), VERDES[2], N)
end }

P.Bellota = { radio = 6, alto = 8, uso = "cobertura chica acostada", dibujar = function(pon)
	local b = C(0, 3.4, 0) * A(0.12, 0, 0)
	pon(V(6.6, 5, 7), b * C(0, 0, -1.6), hex(0x8D6B42), S)
	pon(V(5, 6.6, 6.4), b * C(0, 0, -1.6), hex(0x9A774B), S)
	pon(V(4, 4, 2), b * C(0, 0, -5.8), hex(0xA98757))
	pon(V(0.9, 0.9, 1.2), b * C(0, 0, -7.2), hex(0x5E4530), N)
	pon(V(7.8, 6, 3.2), b * C(0, 0, 3), hex(0x5F4A36), S)
	pon(V(6, 7.8, 2.6), b * C(0, 0, 3), hex(0x6E573F), S)
	pon(V(5, 5, 1.4), b * C(0, 0, 5.2), hex(0x5F4A36))
	pon(V(1, 1, 3), b * C(0, 0.3, 7) * A(0.3, 0, 0), hex(0x4B392B), N)
end }

P.Pina = { radio = 9, alto = 11, uso = "piña de pino acostada; cobertura grande", dibujar = function(pon)
	local b = C(0, 4.4, 0) * A(-0.08, 0, 0)
	pon(V(5.6, 5.6, 15), b, hex(0x4A372B), S)
	for n, w in { 6.4, 8.6, 9.8, 9.4, 7.6, 5 } do -- escamas: anillos cruzados que se abren hacia la punta
		local z = 7 - n * 2.5
		pon(V(w, w * 0.62, 1.3), b * C(0, 0, z), if n % 2 == 0 then hex(0x86664A) else hex(0x9A7A58), if n % 2 == 0 then S else nil)
		pon(V(w * 0.62, w, 1.2), b * C(0, 0, z - 0.5), if n % 2 == 0 then hex(0x9A7A58) else hex(0x86664A))
	end
end }

P.Hierba = { radio = 4, alto = 7, uso = "relleno; se atraviesa y no esconde", dibujar = function(pon, r)
	for n = 1, 4 do
		local alto = r:NextNumber(3.5, 7)
		pon(V(1.1, alto, 0.4), A(0, n * 1.57 + r:NextNumber(), 0) * C(0, 0, 0.8) * A(r:NextNumber(0.12, 0.4), 0, 0) * C(0, alto / 2 - 0.4, 0), VERDES[r:NextInteger(2, 4)], N)
	end
end }

P.Musgo = { radio = 6, alto = 1, uso = "tapete para romper el piso; se camina encima", dibujar = function(pon, r)
	for n = 1, 4 do
		local a = n * 1.57 + r:NextNumber()
		pon(V(r:NextNumber(4, 7), 0.35 + n * 0.32, r:NextNumber(4, 7)), C(math.cos(a) * 2.8, 0.1, math.sin(a) * 2.8) * A(0, a, 0), ({ MUSGO, MUSGO2, MUSGO, MUSGO3 })[n], N)
	end
end }

P.TroncoGigante = { radio = 38, alto = 120, uso = "SOLO límite del mapa; mira hacia -Z", dibujar = function(pon, r)
	-- el fuste es una "cruz" de dos bloques: se ve redondo con pocas piezas
	pon(V(46, 122, 30), C(0, 58, 10), CORTEZA, S)
	pon(V(32, 120, 43.8), C(0, 58, 10), CORTEZA2, S)
	for _, x in { -19, -9, 3, 14 } do -- vetas de corteza
		local z = if math.abs(x) > 16 then -5.3 else -12.2
		pon(V(4, r:NextNumber(60, 105), 1.4), C(x, 52 + r:NextNumber(-6, 14), z), if x % 2 == 0 then CORTEZA else CORTEZA3)
	end
	for n, x in { -26, -9, 11, 27 } do -- raíces que se abren hacia el mapa
		local a, m, b = V(x * 0.62, 20, -6), V(x * 0.95, 8, -18), V(x * 1.25, -1, -33 + math.abs(x) * 0.4)
		viga(pon, a, m, 9, 11, if n % 2 == 0 then CORTEZA2 else CORTEZA3, S)
		viga(pon, m, b, 6.5, 7.5, if n % 2 == 0 then CORTEZA3 else CORTEZA2, S)
	end
	pon(V(17, 24, 1.2), C(-3, 15, -12.8), MUSGO, N)
	pon(V(9, 13, 1.2), C(5, 30, -13), MUSGO2, N)
	for n = 1, 3 do -- repisas de hongo
		pon(V(11 - n * 2, 1.6, 6), C(13 - n * 2, 24 + n * 7, -14), hex(0xC9B58C))
	end
end }

P.TroncoCaido = { radio = 40, alto = 22, uso = "límite bajo de los lados; largo 78", dibujar = function(pon)
	pon(V(24, 14, 76), C(0, 7, 0), CORTEZA, S)
	pon(V(16, 21, 75), C(0, 8, 0), CORTEZA2, S)
	for _, z in { -38.3, 38.3 } do
		pon(V(20, 12, 0.8), C(0, 7, z), MADERA)
		pon(V(11, 15.5, 1), C(0, 8, z), hex(0xCDAA7C))
	end
	pon(V(12, 1.4, 30), C(-1, 18.8, -14), MUSGO, N)
	pon(V(7, 1.2, 15), C(1, 19.8, -10), MUSGO2, N)
	pon(V(9, 1.2, 16), C(0, 18.7, 22), MUSGO, N)
	viga(pon, V(9, 12, 12), V(19, 21, 5), 5, 5, CORTEZA3, S)
end }

-- rayo de sol que baja entre las copas. Puesto en los claros, ayuda a ubicarse
P.RayoDeSol = { radio = 10, alto = 90, uso = "en claros y cruces; pocos (6 a 8 en todo el mapa)", dibujar = function(pon)
	for n, w in { 15, 8 } do
		pon(V(w, 100, w * 0.7), A(0.32, 0, 0.12) * C(n * 2 - 3, 46, 0), hex(0xFFF3C4), { sinSombra = true, luz = true })
	end
end }

---------------------------------------------------------------- desierto
local ARENISCA = { hex(0xA65F3E), hex(0xBC7448), hex(0xD08D58), hex(0x94523A) }
local CACTO, CACTO2, CACTO3 = hex(0x4E7A52), hex(0x5F8F5A), hex(0x7DA868)
local HUESO, HUESO2 = hex(0xE6D9BC), hex(0xCDBB98)

P.Mesa = { radio = 38, alto = 95, uso = "SOLO límite del desierto: peñón de capas", dibujar = function(pon, r)
	local alto = r:NextNumber(58, 95)
	local y, w = -14, r:NextNumber(54, 72)
	local n = 0
	while y < alto do
		n += 1
		local h = r:NextNumber(12, 22)
		pon(V(w, h, w * r:NextNumber(0.62, 0.8)), C(r:NextNumber(-3, 3), y + h / 2, 10 + r:NextNumber(-2, 2)) * A(0, r:NextNumber(-0.16, 0.16), 0), ARENISCA[n % 4 + 1], if n < 3 then S else nil)
		y += h - 0.3
		w *= r:NextNumber(0.84, 0.97)
	end
	for m = -1, 1, 2 do
		local t = r:NextNumber(14, 24)
		pon(V(t, t * 0.8, t), C(m * r:NextNumber(24, 34), t * 0.2, -16) * A(0, m * 0.6, 0.1), ARENISCA[2 + m % 2], S)
	end
end }

P.Saguaro = { radio = 9, alto = 40, uso = "cactus alto de la orilla", dibujar = function(pon, r)
	local alto = r:NextNumber(28, 40)
	pon(V(5, alto, 3.4), C(0, alto / 2 - 1, 0), CACTO, S)
	pon(V(3.4, alto + 1, 5), C(0, alto / 2 - 1, 0), CACTO2, S)
	pon(V(3.6, 1, 3.6), C(0, alto + 0.2, 0), CACTO3, N)
	for m = -1, 1, 2 do
		local y, sube = alto * r:NextNumber(0.35, 0.6), r:NextNumber(7, 13)
		pon(V(6, 3, 3), C(m * 4.6, y, 0), CACTO, S)
		pon(V(3.2, sube, 3.2), C(m * 7.2, y + sube / 2 - 1.5, 0), CACTO2, S)
		pon(V(2, 0.8, 2), C(m * 7.2, y + sube - 1.3, 0), CACTO3, N)
	end
end }

P.Nopal = { radio = 8, alto = 15, uso = "cobertura; pencas anchas que dejan ver entre ellas", dibujar = function(pon, r)
	for _, q in { { 0, 0, 0, 7, 0 }, { -3.6, 5.4, 0.6, 5.6, 0.5 }, { 3.4, 5.8, -0.5, 5.8, -0.45 }, { -5.4, 10, 1, 4.4, 0.2 }, { 1.6, 10.6, -0.6, 4.6, -0.1 } } do
		local b = C(q[1], q[2] - 0.6, q[3]) * A(0, r:NextNumber(-0.35, 0.35), q[5])
		pon(V(q[4], q[4] * 0.7, 1.5), b * C(0, q[4] / 2, 0), if q[2] > 6 then CACTO3 else CACTO2, S)
		pon(V(q[4] * 0.7, q[4], 1.46), b * C(0, q[4] / 2, 0), if q[2] > 6 then CACTO3 else CACTO2, S)
		if q[2] > 6 then pon(V(1.2, 1.5, 1.2), b * C(q[4] * 0.2, q[4] + 0.5, 0), hex(0xB8456A), N) end
	end
end }

P.Costillas = { radio = 28, alto = 20, uso = "medio túnel de huesos: se ve entre una costilla y otra", dibujar = function(pon, r)
	pon(V(3, 2.6, 58), C(0, 19.4, 0), HUESO2, S)
	for n = 0, 5 do
		local z = -24 + n * 9.6
		local alto, abre = 18.5 - math.abs(n - 2.5) * 0.7, 15 - math.abs(n - 2.5) * 0.8
		pon(V(4.6, 3.8, 3.4), C(0, 19.8, z), HUESO, S)
		for m = -1, 1, 2 do
			local a, b, c, d = V(m, alto, z), V(m * abre * 0.75, alto * 0.88, z + 1), V(m * abre, alto * 0.48, z + 1.6), V(m * abre * 0.9, -2, z + 1)
			viga(pon, a, b, 2.4, 2.2, HUESO, S)
			viga(pon, b, c, 2.3, 2.1, HUESO2, S)
			if n ~= 4 or m == 1 then viga(pon, c, d, 2, 1.9, HUESO, S) end -- una quedó rota
		end
	end
end }

P.PiedraArena = { radio = 9, alto = 9, uso = "cobertura baja; se puede trepar", dibujar = function(pon, r)
	pon(V(17, 4.4, 13), C(0, 1.4, 0) * A(0, 0.15, 0), ARENISCA[1], S)
	pon(V(13, 3, 10), C(-1, 4.9, 0.6) * A(0, -0.2, 0), ARENISCA[2], S)
	pon(V(8, 2.4, 6.6), C(0.6, 7.4, 0.2) * A(0, 0.4, 0), ARENISCA[3], S)
	pon(V(5, 3, 5), C(8.6, 0.6, 5) * A(0, r:NextNumber(0, 1), 0), ARENISCA[4], S)
end }

P.Matojo = { radio = 4, alto = 5, uso = "relleno seco; se atraviesa y no esconde", dibujar = function(pon, r)
	for n = 1, 5 do
		local alto = r:NextNumber(3, 5.4)
		pon(V(0.5, alto, 0.5), A(0, n * 1.26 + r:NextNumber(), 0) * C(0, 0, 0.5) * A(r:NextNumber(0.3, 0.8), 0, 0) * C(0, alto / 2 - 0.4, 0), if n % 2 == 0 then hex(0x9C7A4A) else hex(0xB8955C), N)
	end
end }

-- lista de { tamaño, CFrame, color, opciones } con el piso en y = 0
function Bosque.piezas(nombre, semilla)
	local lista = {}
	P[nombre].dibujar(function(tam, marco, color, op) table.insert(lista, { tam, marco, color, op or {} }) end, Random.new(semilla or 1))
	return lista
end

function Bosque.poner(padre, solidos, nombre, base, op)
	op = op or {}
	local tam = op.tam or 1
	local grupo, macizo = Instance.new("Model"), nil
	grupo.Name = nombre
	for _, d in Bosque.piezas(nombre, op.semilla) do
		local p, o = Instance.new("Part"), d[4]
		p.Name = nombre
		p.Anchored, p.CanTouch = true, false
		p.CanCollide, p.CanQuery = o.solida == true, o.solida == true
		p.CastShadow = not o.sinSombra
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.Material = if o.luz then Enum.Material.Neon else Enum.Material.SmoothPlastic
		p.Transparency = if o.luz then 0.95 else 0
		p.Size, p.CFrame, p.Color = d[1] * tam, base * (d[2].Rotation + d[2].Position * tam), d[3]
		if o.solida then
			if not macizo then
				macizo = Instance.new("Model")
				macizo.Name = nombre
			end
			p.Parent = macizo
		else
			p.Parent = grupo
		end
	end
	grupo.Parent = padre
	if macizo then macizo.Parent = solidos end
	return grupo, macizo
end

-- hojitas que caen despacio. "zona": tamaño en studs; con 4 o 5 zonas alcanza para todo el mapa
function Bosque.hojasCayendo(padre, centro, zona)
	local p = Instance.new("Part")
	p.Name = "HojasCayendo"
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Transparency = true, false, false, false, false, 1
	p.Size, p.Position = V(zona, 1, zona), centro + V(0, 45, 0)
	local e = Instance.new("ParticleEmitter")
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	e.Color = ColorSequence.new(hex(0xBCA672), hex(0x7E7A42))
	e.LightInfluence, e.LightEmission = 1, 0
	e.Size, e.Squash = NumberSequence.new(0.9), NumberSequence.new(-0.6)
	e.EmissionDirection = Enum.NormalId.Bottom
	e.Lifetime, e.Rate = NumberRange.new(9, 12), 2
	e.Speed, e.SpreadAngle = NumberRange.new(3, 5), Vector2.new(25, 25)
	e.Rotation, e.RotSpeed = NumberRange.new(0, 360), NumberRange.new(-60, 60)
	e.Parent = p
	p.Parent = padre
	return p
end

-- Luz de bosque: mismos campos que Config.CIELO.deDia y deNoche, para cambiarlos ahí cuando entre el mapa.
-- Sombra verdosa y sol cálido, con MENOS niebla que hoy: el mapa crece y hay que ver quién viene
Bosque.CIELO = {
	deDia = { lejos = hex(0x7F9A86), hora = 14.8, sol = 2.2, afuera = hex(0x8E9A86), niebla = 0.4, bruma = 2.2, aire = hex(0xC8D2B4), fondo = hex(0x9FB08A), tinte = hex(0xFFFAEC) },
	deNoche = { lejos = hex(0x1C3244), hora = 24, sol = 1.3, afuera = hex(0x6E86A0), niebla = 0.38, bruma = 2, aire = hex(0x5E7684), fondo = hex(0x445C68), tinte = hex(0xEEF5FF) },
}

return Bosque
