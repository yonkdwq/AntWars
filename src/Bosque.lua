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
local function arco(pon, z, alto, g)
	pon(V(17.6, g * 0.8, g), C(0, alto, z), RAIZ2, S)
	for s = -1, 1, 2 do
		pon(V(g * 1.28, alto - 2.5, g * 1.28), C(s * 15, (alto - 6.5) / 2, z), RAIZ, S)
		pon(V(5.6, 4.3, g * 1.12), C(s * 12.8, alto - 4.1, z), RAIZ2, S)
		pon(V(5.4, 3.4, g * 1.04), C(s * 9.5, alto - 1.8, z), RAIZ, S)
	end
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
	local t = { hex(0x797C36), hex(0xA59B45) }
	-- Pliegues de la lámina y una nervadura clara que recorre el lomo.
	for i, p in { { -13.8, 3, 1.5, 9, 24 }, { -12.6, 9.3, 1.6, 4.4, 30 },
		{ -10.4, 11.9, 5.8, 1.4, 28 }, { -7.5, 13.4, 3.5, 1.8, 26 },
		{ -3, 14.7, 7.2, 1.4, 27 }, { 2.9, 14, 5, 1.3, 20 }, { 6, 12.5, 1.4, 2.1, 13 } } do
		pon(V(p[3], p[4], p[5]), C(p[1], p[2], 0), t[i % 2 + 1], S)
	end
	pon(V(1.5, 0.7, 29), C(-3, 15.6, 0), hex(0xD7B361), N)
	for _, z in { -6, 5 } do pon(V(0.75, 7, 0.8), C(-12.7, 7.9, z), t[1], N) end
end }

P.RaizArco = { radio = 18, alto = 18, uso = "puerta sobre una vereda; paso de 26 de ancho", dibujar = function(pon, r)
	arco(pon, 0, 17, 3.6)
	pon(V(8, 1, 4), C(-2, 18.8, 0), MUSGO2, N)
	pon(V(4, 0.8, 3), C(-3, 19.5, 0), MUSGO3, N)
end }

P.RaizTunel = { radio = 27, alto = 18, uso = "medio túnel de costillas; largo 44, paso de 26", dibujar = function(pon, r)
	for n = 0, 3 do
		local z = -19.5 + 13 * n
		arco(pon, z, 15 + n % 2 * 2, 3.2)
		if n % 2 == 0 then pon(V(7, 1, 4), C(-3, 16.55, z), MUSGO2, N) end
	end
	pon(V(3.4, 2.8, 43), C(1.3, 16.4, 0), CORTEZA2, S)
	for s = -1, 1, 2 do
		pon(V(3, 3.4, 43), C(s * 15.4, 0.8, 0), CORTEZA3, S)
		pon(V(2.3, 2, 41), C(s * 13, 10.7, 0), RAIZ, S)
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
		local a, h, s = giro + n * 2.4, d[2], d[3]
		local base = C(math.cos(a) * d[1], h, math.sin(a) * d[1])
		pon(V(1.6 * s, h + 0.6, 1.6 * s), base * C(0, -h / 2 - 0.3, 0), hex(0xDEC9A0), S)
		pon(V(5, 0.8, 5) * s, base, hex(0xE4B57C), S)
		pon(V(5.9, 1.15, 5.9) * s, base * C(0, 0.85 * s, 0), hex(0x934937))
		pon(V(3.8, 1, 3.8) * s, base * C(0, 1.89 * s, 0), hex(0xBE6D46))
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
	for s = -1, 1, 2 do
		pon(V(20, 11, 0.8), C(0, 7, s * 38.3), MADERA)
		pon(V(12, 15, 1), C(0, 8, s * 38.33), hex(0xCEA36F))
		pon(V(7, 7, 0.45), C(0, 7.5, s * 39), hex(0xA37047))
		pon(V(1.2, 3.1, 45), C(11.8 * s, 8, s * 8), CORTEZA3, N)
	end
	pon(V(12, 1.4, 30), C(-1, 18.8, -14), MUSGO, N)
	pon(V(7, 1.2, 15), C(1, 19.8, -10), MUSGO2, N)
	pon(V(9, 1.2, 16), C(0, 18.7, 22), MUSGO, N)
	pon(V(10, 5, 6), C(12, 14.5, 11), CORTEZA2, S)
	pon(V(6, 8, 5.5), C(16, 18, 10), CORTEZA3, S)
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
	pon(V(3.2, 2.8, 58), C(0, 19.4, 0), HUESO2, S)
	for n = 0, 5 do
		local z = -24 + n * 9.6
		local ancho = 15 - math.abs(n - 2.5) * 0.8
		local h = 18.6 - math.abs(n - 2.5) * 0.55
		pon(V(4.6, 4.1, 3.8), C(0, 19.65, z), HUESO, S)
		pon(V(ancho * 2 - 8, 2.8, 3.1), C(0, h, z), HUESO, S)
		for s = -1, 1, 2 do
			pon(V(5.7, 3.8, 3), C(s * (ancho - 3.1), h - 2.7, z), HUESO, S)
			pon(V(3, 6.9, 2.7), C(s * ancho, h - 6.7, z + 1.2), HUESO, S) -- 1.2 corridas: en z tapaban a la Supermajor en dos rutas de Desierto
			if n ~= 4 or s == 1 then
				local alto = h - 8.8
				pon(V(2.2, alto + 1, 2.3), C(s * (ancho - 0.75), (alto - 1) / 2, z + 1.2), HUESO2, S)
			end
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

---------------------------------------------------------------- picnic
local CASCARA, CASCARA2, BLANCA = hex(0x3F6B3A), hex(0x5C8C48), hex(0xE4E8CC)
local PULPA, PULPA2, PAN, CORTEZAPAN = hex(0xC94F4B), hex(0xD9645C), hex(0xE3C894), hex(0xB9854E)
local METAL, METAL2 = hex(0xB9BDC0), hex(0x9CA2A8)

local SEMILLA, QUESO, QUESO2, HOYO, COSTRA = hex(0x2F2622), hex(0xF0CC62), hex(0xE6BD50), hex(0xBE9032), hex(0xC58F3C)
local MIMBRE, MIMBRE2, MIMBRE3 = hex(0xC08C4E), hex(0x9C6C38), hex(0xD6A668)
local TELA, TELA2, TELA3 = hex(0xF6EEDC), hex(0xE2A093), hex(0xC9615A)

-- disco parado de dieciséis lados, con su cara hacia -Z: ocho tablas cruzadas, cada una un pelo más delgada para que no parpadeen
local function rueda(pon, marco, radio, grueso, color, color2, op)
	for n = 0, 7 do
		pon(V(radio * 2, radio * 2 * math.tan(math.pi / 16), grueso - n * 0.05), marco * A(0, 0, n * math.pi / 8), if n % 2 == 0 then color else color2 or color, op)
	end
end
-- bola de tres cubos cruzados; solo choca el de en medio
local function bola(pon, marco, d, color, op)
	pon(V(d, d * 0.72, d * 0.72), marco, color, N)
	pon(V(d * 0.72, d, d * 0.72), marco, color, N)
	pon(V(d * 0.74, d * 0.74, d), marco, color, op)
end

P.Sandia = { radio = 24, alto = 24, uso = "rebanada de sandía mordida: túnel de 26 de ancho, abierto por arriba", dibujar = function(pon, r)
	for n = 0, 7 do
		local m = math.pi * (n + 0.5) / 8
		-- la mordida: arriba, en medio, para que entre luz y se vea quién va adentro
		local hueco = ({ [2] = 5, [3] = 13, [4] = 15, [5] = 7 })[n] or 0
		local function capa(radio, grueso, largo, color, op, z)
			local ancho = 2 * radio * math.sin(math.pi / 16) + grueso * 0.42
			local base = C(-math.cos(m) * radio, math.sin(m) * radio * 1.06 - 1, 0) * A(0, 0, math.pi / 2 - m)
			if hueco == 0 then pon(V(ancho, grueso, largo), base, color, op) return end
			local l = (largo - hueco - (z or 0)) / 2
			for s = -1, 1, 2 do pon(V(ancho, grueso, l), base * C(0, 0, s * (largo - l) / 2), color, op) end
		end
		capa(15.2, 3.4, 30 + n % 3 * 0.7, if n % 2 == 0 then PULPA else PULPA2, S)
		capa(17.6, 1.6, 31.6, BLANCA, S, -1.6)
		capa(19.2, 1.8, 32.6, CASCARA2, S, -2.6)
		-- la raya oscura de la cáscara, quebrada
		local lomo = C(-math.cos(m) * 20.2, math.sin(m) * 20.2 * 1.06 - 1, 0) * A(0, 0, math.pi / 2 - m)
		for k = -2, 2 do
			if math.abs(k) * 6.4 + 3 > hueco / 2 + 3 or hueco == 0 then pon(V(3.6 + (k + n) % 2 * 1.4, 0.4, 6.5), lomo * C(if k % 2 == 0 then 0.7 else -0.7, 0, k * 6.5), CASCARA, N) end
		end
		for _, l in { -1, 1 } do -- semillas en las dos caras
			pon(V(0.9, 1.6, 0.4), C(-math.cos(m) * 15.4, math.sin(m) * 16.2 - 1, l * 15.9) * A(0, 0, math.pi / 2 - m), SEMILLA, N)
		end
		for _, z in { -11.5 + n % 2 * 2, 10 - n % 3 * 1.5 } do
			pon(V(0.8, 0.4, 1.5), C(-math.cos(m) * 13.5, math.sin(m) * 14.3 - 1, z) * A(0, 0, math.pi / 2 - m), SEMILLA, N)
		end
	end
end }

P.QuesoTunel = { radio = 27, alto = 25, uso = "queso con un hoyo que lo cruza: túnel de 26 de ancho como la Sandia, con ventanas y abierto por arriba", dibujar = function(pon, r)
	for s = -1, 1, 2 do
		local x, afuera = s * 16.6, s * 20.3
		pon(V(7.2, 5, 32), C(x, 1.5, 0), QUESO, S)
		pon(V(7.2, 6.5, 32), C(x, 14.2, 0), QUESO, S)
		for _, q in { { -13.4, 5.2 }, { 0.8, 7 }, { 13.6, 4.8 } } do pon(V(7.2, 7, q[2]), C(x, 7.5, q[1]), QUESO2, S) end
		for _, z in { -10.2, -3.3, 5, 10.6 } do for _, y in { 4.6, 10.4 } do pon(V(7, 1.6, 1.6), C(x, y, z), QUESO2, N) end end -- redondea las ventanas
		pon(V(6.4, 6, 32), C(s * 11.6, 17.4, 0) * A(0, 0, s * -0.7), QUESO2, S)
		pon(V(1, 3, 32.6), C(afuera, 0.6, 0), COSTRA, N) -- costra
		pon(V(7, 1, 32.8), C(s * 17, 17.9, 0), COSTRA, S)
		for _, h in { { 14.6, -8, 1.5 }, { 14, 3, 1.9 }, { 1.9, 8, 1.3 }, { 2, -4, 1.1 } } do -- hoyos que no pasan
			for k = 0, 1 do pon(V(0.5 - k * 0.04, h[3] * (2.2 - k * 0.8), h[3] * (1.4 + k * 0.8)), C(s * 20.1, h[1], h[2]), HOYO, N) end
		end
		for _, z in { -16.1, 16.1 } do
			for k = 0, 1 do pon(V(4 - k * 1.4, 2.6 + k * 1.4, 0.5 - k * 0.04), C(s * 16.8, 11 + s * 2, z), HOYO, N) end
		end
	end
	-- techo con dos hoyos de lado a lado
	for _, q in { { -13.2, 5.6 }, { 0.6, 5 }, { 13.4, 5.2 } } do pon(V(22, 5, q[2] + 0.4), C(0, 20.4, q[1]), QUESO, S) end
	for _, z in { -6.2, 7 } do for s = -1, 1, 2 do
		pon(V(6, 5, 8.6), C(s * 8, 20.35, z), QUESO2, S)
		for l = -1, 1, 2 do pon(V(2.4, 4.8, 2.4), C(s * 4.4, 20.3, z + l * 3.2), QUESO2, N) end
	end end
	pon(V(23, 0.8, 5), C(0, 23.2, -14), COSTRA, S)
	pon(V(23, 0.8, 5), C(0, 23.2, 14), COSTRA, S)
end }

P.Sandwich = { radio = 16, alto = 12, uso = "plataforma: se sube por el tenedor", dibujar = function(pon, r)
	local MIGA, JAMON, TOMATE = hex(0xF0DCAE), hex(0xDB948A), hex(0xC24A40)
	local function rebanada(y, alto) -- pan de esquinas redondas: orilla dorada y miga clara
		pon(V(28, alto - 0.5, 23), C(0, y, 0), CORTEZAPAN, S)
		pon(V(23, alto - 0.55, 28), C(0, y, 0), CORTEZAPAN, S)
		for g = 0, 3 do pon(V(3.6, alto - 0.6, 3.6), A(0, g * math.pi / 2, 0) * C(11.4, y, 11.4) * A(0, math.pi / 4, 0), CORTEZAPAN, N) end
		pon(V(25.6, alto, 21), C(0, y, 0), MIGA, S)
		pon(V(21, alto - 0.05, 25.6), C(0, y, 0), MIGA, S)
	end
	rebanada(1.1, 3)
	for n = 0, 11 do -- lechuga ondulada
		local g = n * math.pi / 6
		pon(V(8, 0.7, 5), A(0, g, 0) * C(0, 3 + n % 2 * 0.5, 12.6 + n % 4 // 2 * 1.3) * A(r:NextNumber(0, 0.4), 0, (n % 2 - 0.5) * 0.3), VERDES[3 + n % 2], N)
	end
	pon(V(27, 1, 27), C(0, 3.9, 0) * A(0, 0.12, 0), QUESO, S)
	for g = 0, 3 do pon(V(4.6, 3, 0.8), A(0, g * math.pi / 2 + 0.12, 0) * C(5 - g * 2.4, 2.8, 13.7), QUESO, N) end -- queso que escurre
	for g = 0, 3 do for k = 0, 1 do -- jitomate que se asoma
		pon(V(9.6, 1, 9.6), A(0, g * math.pi / 2, 0) * C(5.4, 4.7 - k * 0.04, 10) * A(0, k * math.pi / 4, 0), TOMATE, N)
	end end
	pon(V(26, 1.2, 26), C(0, 5.5, 0) * A(0, -0.06, 0), JAMON, S)
	rebanada(7.3, 3)
	for n = 1, 5 do pon(V(1.2, 0.2, 1.2), C(r:NextNumber(-9, 9), 8.85, r:NextNumber(-9, 9)) * A(0, n, 0), hex(0xD9BC86), N) end
	-- tenedor recargado: es la rampa
	local arriba, abajo = V(2, 9.2, 4), V(6, 0.4, 58)
	local marco, l = CFrame.lookAt(abajo, arriba), (arriba - abajo).Magnitude
	pon(V(6.4, 1.1, l * 0.62), marco * C(0, 0, -l * 0.31), METAL, S)
	pon(V(3.6, 0.3, l * 0.4), marco * C(0, 0.6, -l * 0.24), METAL2, N)
	pon(V(8, 1.05, 6), marco * C(0, 0, -l * 0.65), METAL2, S)
	pon(V(10.4, 1.1, 8), marco * C(0, 0, -l * 0.74), METAL, S)
	for x = -1.5, 1.5 do pon(V(1.7, 0.9, l * 0.24), marco * C(x * 2.9, 0, -l * 0.89), METAL2, S) end
end }

P.Plato = { radio = 27, alto = 1.2, uso = "plano: se camina encima", dibujar = function(pon, r)
	local LOZA, LOZA2, RAYA = hex(0xF7F1E2), hex(0xE9E0CB), hex(0x6FA08E)
	local acostado = A(-math.pi / 2, 0, 0)
	rueda(pon, C(0, 0.05, 0) * acostado, 21, 1, LOZA, nil, S)
	rueda(pon, C(0, 0.1, 0) * acostado, 9.5, 1.2, LOZA2, nil, N) -- la marca del fondo
	rueda(pon, C(0, 0.12, 0) * acostado, 8.6, 1.28, LOZA, nil, N)
	for n = 0, 15 do -- el borde, un escaloncito más alto, con su raya
		local g = A(0, n * math.pi / 8, 0)
		pon(V(10.9, 1.2, 6.6), g * C(0, 0.4 + n % 2 * 0.03, 23.4), LOZA, S)
		pon(V(10.3, 0.2, 1.3), g * C(0, 1 + n % 2 * 0.03, 25), RAYA, N)
		pon(V(3, 0.2, 1.5), g * C(0, 1.02, 22.4) * A(0, math.pi / 4, 0), RAYA, N)
	end
	for _ = 1, 9 do
		local a, d, t = r:NextNumber(0, 6.28), r:NextNumber(11, 19), r:NextNumber(1, 2)
		pon(V(t, t * 0.7, t * 1.2), C(math.cos(a) * d, 0.5 + t * 0.35, math.sin(a) * d) * A(0, a, 0), if t > 1.4 then PAN else CORTEZAPAN, N)
	end
end }

P.Queso = { radio = 9, alto = 8, uso = "cobertura baja; se puede trepar", dibujar = function(pon, r)
	for n = 0, 7 do pon(V(16.4 - n * 1.9, 7.4 - n * 0.02, 2.4), C(0, 3, -7.6 + n * 2.1), if n % 2 == 0 then QUESO else QUESO2, S) end
	pon(V(16.8, 7.7, 0.9), C(0, 3, -9), COSTRA, S)
	pon(V(16.6, 0.4, 2), C(0, 6.8, -8), COSTRA, N)
	for _, h in { { 3.4, 6.7, -4.6, 1.5 }, { -2.6, 6.7, -1, 1.2 }, { 0.6, 6.7, 3.4, 0.9 } } do
		for k = 0, 1 do pon(V(h[4] * (2.2 - k * 0.8), 0.3 - k * 0.04, h[4] * (1.4 + k * 0.8)), C(h[1], h[2], h[3]), HOYO, N) end
	end
	for s = -1, 1, 2 do for _, h in { { 4.4, -5.2, 1.3 }, { 2.4, 0.6, 1.5 }, { 4.8, 4.6, 0.9 } } do
		local x = (16.4 - (h[2] + 7.6) / 2.1 * 1.9) / 2 + 0.55
		for k = 0, 1 do pon(V(0.5 - k * 0.04, h[3] * (2.2 - k * 0.8), h[3] * (1.4 + k * 0.8)), C(s * x, h[1], h[2]) * A(0, s * -0.42, 0), HOYO, N) end
	end end
end }

P.Uvas = { radio = 8, alto = 9, uso = "cobertura chica", dibujar = function(pon, r)
	local tonos = { hex(0x74447E), hex(0x8E5792), hex(0x5C3C6C) }
	for i, p in { { -5, 2.2, 0.4 }, { 0, 2.2, 0 }, { 5, 2.2, -0.4 }, { -2.5, 2.2, -4.7 }, { 2.6, 2.2, -4.9 }, { 0.2, 2.2, 4.9 },
		{ -4.6, 2, 5 }, { 4.8, 2, 4.6 }, { -2.4, 6, 1.6 }, { 2.4, 6, 1 }, { 0, 6, -2.8 } } do
		local color, base = tonos[i % 3 + 1], C(p[1], p[2], p[3]) * A(0, i * 0.5, 0)
		bola(pon, base, 5.6, color, S)
		pon(V(1.3, 0.3, 1.3), base * C(-0.8, 2.75, -0.7), color:Lerp(hex(0xF9C8EA), 0.45), N)
	end
	viga(pon, V(0, 8, 0), V(-1.4, 12, 0.6), 1.1, 1.1, CORTEZA3, N)
	pon(V(5.4, 0.6, 4), C(2.6, 9.6, 1) * A(0, 0.5, -0.25), MUSGO2, N)
	pon(V(3.4, 0.6, 5.6), C(3, 9.7, 1) * A(0, 0.5, -0.25), MUSGO3, N)
end }

P.Canasta = { radio = 58, alto = 100, uso = "SOLO orilla: canasta de mimbre con pan, manzana y su servilleta; mira hacia -Z", dibujar = function(pon, r)
	local ANCHO, FONDO, FILA, FILAS = 104, 56, 7.4, 6
	pon(V(ANCHO - 4, FILA * FILAS - 2, FONDO - 4), C(0, FILA * FILAS / 2 - 3, 0), MIMBRE2, S)
	-- tejido: cuadros que salen y se meten, como tablero
	local function pared(marco, ancho, columnas)
		local w = ancho / columnas
		for f = 0, FILAS - 1 do for c = 0, columnas - 1 do
			local sale = (f + c) % 2 == 0
			pon(V(w + 0.2, FILA - 0.7, 3), marco * C(-ancho / 2 + (c + 0.5) * w, (f + 0.5) * FILA - 2, if sale then -1 else 0), if sale then MIMBRE else MIMBRE2, N)
		end end
		for c = 0, columnas do pon(V(1.7, FILA * FILAS, 1.7), marco * C(-ancho / 2 + c * w, FILA * FILAS / 2 - 2, -1.7), MIMBRE3, N) end
	end
	pared(C(0, 0, -FONDO / 2), ANCHO, 11)
	for s = -1, 1, 2 do pared(C(s * ANCHO / 2, 0, 0) * A(0, -s * math.pi / 2, 0), FONDO, 6) end
	pon(V(ANCHO, FILA * FILAS, 3), C(0, FILA * FILAS / 2 - 2, FONDO / 2), MIMBRE2)
	-- borde trenzado
	local alto = FILA * FILAS - 1
	for n = 0, 11 do pon(V(10, 4.8, 5.6), C(-ANCHO / 2 + (n + 0.5) * ANCHO / 12, alto, -FONDO / 2 - 0.6) * A(0, 0, (n % 2 - 0.5) * 0.22), if n % 2 == 0 then MIMBRE3 else MIMBRE, N) end
	for s = -1, 1, 2 do for n = 0, 5 do pon(V(5.6, 4.8, 10), C(s * (ANCHO / 2 + 0.6), alto, -FONDO / 2 + (n + 0.5) * FONDO / 6) * A((n % 2 - 0.5) * 0.22, 0, 0), if n % 2 == 0 then MIMBRE3 else MIMBRE, N) end end
	pon(V(ANCHO + 4, 4.8, 5), C(0, alto, FONDO / 2), MIMBRE)
	-- asa
	local antes
	for n = 0, 12 do
		local g = math.pi * n / 12
		local p = V(-math.cos(g) * (ANCHO / 2 - 1), alto - 2 + math.sin(g) * 52, 6)
		if antes then viga(pon, antes, p, 6.4, 4.4, if n % 2 == 0 then MIMBRE else MIMBRE3) end
		antes = p
	end
	-- servilleta de cuadros colgada del borde
	for x = 0, 5 do for y = 0, 3 do
		local suma = x % 2 + y % 2
		if y == 3 and (x == 0 or x == 5) then continue end
		pon(V(6.1, 6.1, 1), C(-31 + x * 6, alto + 0.6 - y * 6, -FONDO / 2 - 4.4 - (x % 2) * 0.5), if suma == 2 then TELA3 elseif suma == 1 then TELA2 else TELA, N)
	end end
	for x = 0, 5 do pon(V(6.1, 1, 16), C(-31 + x * 6, alto + 3.4 + x % 2 * 0.3, -FONDO / 2 + 3.4), if x % 2 == 0 then TELA else TELA2, N) end
	-- lo de adentro: dos panes largos y una manzana
	for n, q in { { 14, 0.4, 0.2 }, { 31, 0.24, -0.1 } } do
		local m = C(q[1], alto + 12, 4) * A(0, 0, -q[2]) * A(q[3], 0, 0) * A(0, n * 0.4, 0)
		for k, d in { { 66, 6.8 }, { 73, 5.2 }, { 78, 3 } } do -- redondo y con las puntas más angostas
			for g = 0, 3 do pon(V(d[2] * 2, d[1] - g * 0.06, d[2] * 0.828), m * A(0, g * math.pi / 4, 0), if k == 1 then hex(0xCB9854) else hex(0xDDB06C), N) end
		end
		for k = -1, 2 do pon(V(7.4, 2, 1), m * A(0, -n * 0.4, 0) * C(0, k * 12 + 4, -6.7) * A(0, 0, 0.42), hex(0xF2DFB4), N) end
	end
	P.Manzana.dibujar(function(t, m, color) pon(t * 0.72, C(-19, alto - 7, 2) * (m.Rotation + m.Position * 0.72), color) end, r)
end }

P.Manzana = { radio = 18, alto = 42, uso = "SOLO orilla: manzana mordida; la mordida mira hacia -Z", dibujar = function(pon, r)
	local ROJA, ROJA2, CARNE = hex(0xC24A40), hex(0xAE3F3A), hex(0xF3E6BE)
	for k, radio in { 9.5, 14, 16.8, 17.6, 16.8, 14.6, 10.5 } do
		for n = 0, 3 do pon(V(radio * 2, 5.1 - n * 0.04, radio * 0.828), C(0, k * 4.9 - 3, 0) * A(0, n * math.pi / 4, 0), if (k + n) % 5 == 0 then ROJA2 else ROJA, S) end
	end
	for k, q in { { 9.4, 6 }, { 13, 6 }, { 12.4, 6 }, { 8, 5 } } do -- la mordida, por gajos
		pon(V(q[1], q[2], 5), C(6 + (k % 2) * 1.4, 7 + k * 5, -15.6 + math.abs(k - 2.5) * 0.5) * A(0, -0.35, 0), if k % 2 == 0 then CARNE else hex(0xE8D7A8), N)
	end
	pon(V(3, 10, 1), C(-9, 21, -13.7) * A(0, 0.6, 0), hex(0xE58A78), N)
	pon(V(7, 1, 7), C(0, 33.4, 0), hex(0x7E4A34), N)
	viga(pon, V(0, 32, 0), V(3, 43, 1), 2, 2, CORTEZA2)
	pon(V(8, 0.8, 6), C(7, 38.6, 1) * A(0, 0.3, 0.35), VERDES[2], N)
	pon(V(7, 0.8, 4), C(12.6, 40.2, 1) * A(0, 0.3, 0.05), VERDES[3], N)
end }

P.SandiaGrande = { radio = 52, alto = 82, uso = "SOLO orilla: media sandía parada en el pasto, con lo rojo hacia -Z", dibujar = function(pon, r)
	local m = C(0, 32, 0) * A(0.14, 0, 0)
	for k = 0, 4 do -- la cáscara, por rodajas cada vez más chicas hacia atrás
		local radio = 50 * math.sqrt(1 - (k * 9.6 / 50) ^ 2)
		rueda(pon, m * C(0, 0, 5 + k * 9.4), radio, 10, CASCARA, CASCARA2, if k == 0 then S else nil)
	end
	rueda(pon, m * C(0, 0, -0.6), 47.4, 2.6, BLANCA, nil, N)
	rueda(pon, m * C(0, 0, -1), 44.4, 3, hex(0xDF7A6C), nil, N)
	rueda(pon, m * C(0, 0, -1.4), 42, 3.6, PULPA2, nil, N)
	rueda(pon, m * C(0, 0, -1.8), 22, 4.2, PULPA, nil, N)
	for anillo, q in { { 15, 6 }, { 27, 11 }, { 36, 16 } } do
		for n = 1, q[2] do
			local g = (n + anillo * 0.37) / q[2] * 2 * math.pi
			if math.sin(g) * q[1] < -29 then continue end
			local s = m * A(0, 0, g) * C(q[1], 0, -4.1)
			pon(V(4.4, 2.2, 1), s, SEMILLA, N)
			pon(V(1.6, 0.8, 1.1), s * C(0.4, 0.4, -0.06), hex(0x6B5A50), N)
		end
	end
end }

P.Briznas = { radio = 11, alto = 70, uso = "orilla: mata de pasto alto que se dobla; se atraviesa", dibujar = function(pon, r)
	local tonos = { hex(0x4F8F3E), hex(0x66A646), hex(0x82BC50), hex(0x9CCB5E) }
	for n = 1, 6 do
		local alto, w = r:NextNumber(26, 58) * (if n == 1 then 1.2 else 1), r:NextNumber(3.4, 5.4)
		local m = A(0, n * 1.05 + r:NextNumber(-0.3, 0.3), 0) * C(0, 0, -r:NextNumber(2, 7)) * A(-r:NextNumber(0.03, 0.14), 0, 0)
		local tono = r:NextInteger(1, 2)
		for k = 0, 2 do
			local l = alto * ({ 0.45, 0.35, 0.28 })[k + 1]
			pon(V(w * (1 - k * 0.27), l + 1, 0.9), m * C(0, l / 2 - (if k == 0 then 1.5 else 0), 0), tonos[tono + k], N)
			m = m * C(0, l - 0.6, 0) * A(-r:NextNumber(0.16, 0.4), 0, 0)
		end
	end
end }

P.Margarita = { radio = 14, alto = 74, uso = "orilla: margarita gigante; se atraviesa", dibujar = function(pon, r)
	local alto, ladeo = r:NextNumber(44, 72), r:NextNumber(-0.12, 0.12)
	local medio, punta = V(ladeo * 30, alto * 0.55, 2), V(ladeo * 60, alto, -1)
	viga(pon, V(0, -2, 0), medio, 2.2, 2.2, VERDES[2], N)
	viga(pon, medio, punta, 1.8, 1.8, VERDES[3], N)
	for s = -1, 1, 2 do pon(V(11, 0.7, 4), C(medio) * A(0, s * 0.6 + 0.4, 0) * A(0, 0, 0.5) * C(5, 0, 0), VERDES[3], N) end
	local cara = C(punta) * A(-0.75, r:NextNumber(-0.5, 0.5), 0) -- la flor se asoma hacia -Z
	for n = 0, 9 do pon(V(4.6, 0.8, 10), cara * A(0, n * math.pi / 5, 0) * C(0, n % 2 * 0.3, 7.6) * A(-0.12, 0, 0), if n % 2 == 0 then hex(0xFBF6E8) else hex(0xEEE6D4), N) end
	for k = 0, 1 do pon(V(6.6, 2.4 - k * 0.1, 6.6), cara * C(0, 0.9, 0) * A(0, k * math.pi / 4, 0), hex(0xE9BE46), N) end
	pon(V(4, 1, 4), cara * C(0, 2.3, 0), hex(0xD9A238), N)
end }

P.FlorChica = { radio = 4, alto = 5, uso = "relleno: florecita del pasto; se atraviesa y no esconde", dibujar = function(pon, r)
	for n = 1, 2 do
		local b = C(n * 3.4 - 5, 0, r:NextNumber(-2, 2)) * A(0, r:NextNumber(0, 3), 0)
		local h = r:NextNumber(2.4, 4.4)
		pon(V(0.5, h, 0.5), b * C(0, h / 2, 0), VERDES[3], N)
		for k = 0, 1 do pon(V(3.4, 0.4, 1.3), b * C(0, h + k * 0.05, 0) * A(0, k * math.pi / 2, 0), hex(0xFBF6E8), N) end
		pon(V(1.1, 0.7, 1.1), b * C(0, h + 0.2, 0), hex(0xE9BE46), N)
	end
end }

---------------------------------------------------------------- tocón
local TABLA, TABLA2, ANILLO = hex(0xCEA97A), hex(0xDDBE90), hex(0x9C7048)
local VINO, VINO2, CREMA = hex(0x74303E), hex(0x8E4150), hex(0xE9DDBE)
local FRESA, FRESA2, VENDA, VENDA2 = hex(0xA83F3C), hex(0xBB524A), hex(0x99423C), hex(0x7F3532)
local FILO, FIERRO = hex(0xDDE0DF), hex(0x6F757B)

-- rollo de ocho lados sobre Z: cuatro tablas cruzadas. "a" = del centro a la cara; cada tabla sale un pelo menos que la otra
local function rollo(pon, marco, a, largo, color, op)
	for n = 0, 3 do
		pon(V(a * 2, a * 0.828, largo - n * 0.12), marco * A(0, 0, n * math.pi / 4), color, op)
	end
end

P.Hacha = { radio = 36, alto = 79, uso = "SOLO orilla: hacha clavada en un leño; se reconoce de frente (-Z)", dibujar = function(pon)
	-- marco del hacha: +Y corre por el mango y +X hacia el filo
	local h = C(-17, 31, 0) * A(0, 0, math.rad(-44))
	pon(V(11, 15, 9.6), h * C(-1, 0, 0), FIERRO, S)
	pon(V(3.4, 12.6, 10.6), h * C(-7, 0, 0), METAL2, S)
	pon(V(20, 13.6, 6.4), h * C(12, 0, 0), hex(0x8A9096), S)
	for s = -1, 1, 2 do -- la hoja se abre hacia el filo
		pon(V(20, 9, 4.6 + s * 0.2), h * C(17.4, s * 8, 0) * A(0, 0, s * 0.5), METAL2, S)
		pon(V(4.6, 15, 2.6 + s * 0.1), h * C(26, s * 12, 0) * A(0, 0, s * 0.3), FILO, S)
	end
	pon(V(6, 17, 3.6), h * C(23.6, 0, 0), METAL2, S)
	pon(V(4.8, 14, 2.9), h * C(27.2, 0, 0), FILO, S)
	-- mango: tres tramos con una curva leve y remate ancho
	pon(V(6.6, 28, 5.6), h * C(-1, 1.5, 0), hex(0x9A6C42), S)
	pon(V(6, 26, 5), h * C(-1.4, 27, 0) * A(0, 0, 0.05), hex(0xAD7E50), S)
	pon(V(5.8, 22, 4.8), h * C(-1.2, 48, 0) * A(0, 0, -0.07), hex(0x9A6C42), S)
	pon(V(9, 5.5, 6.6), h * C(0.2, 60, 0) * A(0, 0, -0.2), hex(0x865B37), S)
	for n = 0, 4 do -- vendaje
		pon(V(7.4 + n % 2 * 0.5, 3.5, 6.4 + n % 2 * 0.5), h * C(-1.5 + n * 0.12, 38 + n * 3.4, 0) * A(0, 0, if n % 2 == 0 then 0.12 else -0.1), if n % 2 == 0 then VENDA else VENDA2)
	end
	pon(V(2.4, 9, 0.8), h * C(3.6, 33.5, -3.4) * A(0, 0, 0.75), VENDA, N)
	-- el leño que muerde
	local l = C(8, 9.2, 15.4) -- empieza justo tras la hoja, así de frente se ve el hacha entera
	rollo(pon, l, 10.6, 30, CORTEZA2, S)
	rollo(pon, l, 9.1, 31, TABLA)
	rollo(pon, l, 6, 31.7, ANILLO)
	rollo(pon, l, 4.5, 32.4, TABLA2)
	pon(V(8, 1, 13), l * C(-1, 10.8, 4), MUSGO2, N)
	for _, d in { { -6, 6, -24, 0.4 }, { 24, 5, -9, 1.1 }, { -9, 4, 12, 2 } } do -- astillas al pie
		pon(V(d[2], 1.2, 3), C(d[1], 0.5, d[3]) * A(0, d[4], 0.12), TABLA2, N)
	end
end }

P.TroncoTalado = { radio = 57, alto = 40, uso = "SOLO orilla: el árbol que se cortó; largo 110 sobre Z", dibujar = function(pon)
	local t = C(0, 18.6, 0)
	rollo(pon, t, 19.5, 108, CORTEZA2, S)
	rollo(pon, t, 17.2, 109, TABLA)
	rollo(pon, t, 12.4, 109.8, ANILLO)
	rollo(pon, t, 10.8, 110.6, TABLA2)
	rollo(pon, t, 5.6, 111.4, ANILLO)
	pon(V(6, 6, 112), t * A(0, 0, 0.4), TABLA)
	for n, d in { { -8, 46, -24 }, { -8, 38, 28 }, { 0, 60, 14 }, { 8, 44, -26 }, { 8, 40, 24 }, { 4, 30, 34 }, { -4, 34, -32 }, { 0, 26, -38 } } do
		-- vetas: van sobre las caras de los lados, las de arriba y las inclinadas
		local cara = ({ 90, 90, 90, -90, -90, -45, 45, 0 })[n]
		pon(V(3.4, 1.6, d[2]), t * A(0, 0, math.rad(cara)) * C(if n == 3 or n > 5 then 0 else d[1] * 0.62, 19.7, d[3]), if n % 2 == 0 then CORTEZA else CORTEZA3)
	end
	pon(V(13, 1.4, 36), t * C(-0.5, 19.9, -10), MUSGO, N)
	pon(V(8, 1.4, 20), t * C(1, 20.7, -15), MUSGO2, N)
	pon(V(9, 1.2, 20), t * A(0, 0, math.rad(45)) * C(3, 19.7, -4), MUSGO, N)
	pon(V(7, 1.2, 13), t * A(0, 0, math.rad(-45)) * C(-3.5, 19.7, -20), MUSGO, N)
	for _, s in { 1, -1 } do -- ramas cortadas
		local a, b = V(s * 13, 27, s * 22), V(s * 25, 36, s * 27)
		viga(pon, a, b, 7, 7, CORTEZA3, S)
		pon(V(5.4, 5.4, 0.8), CFrame.lookAt(b, b * 2 - a) * C(0, 0, -3.6), TABLA2, N)
	end
end }

P.Lenos = { radio = 9, alto = 9, uso = "cobertura: tres leños cortados; se trepa", dibujar = function(pon, r)
	for n, d in { { -2.55, 2.3, 0.3 }, { 2.55, 2.3, -0.4 }, { 0, 6.4, 0.1 } } do
		local m = C(d[1], d[2], d[3])
		rollo(pon, m, 2.4, 15, if n == 3 then CORTEZA3 else CORTEZA2, S)
		rollo(pon, m, 1.95, 15.7, TABLA2)
		pon(V(2.3, 2.3, 16), m * A(0, 0, 0.3), ANILLO, N)
		pon(V(1.5, 1.5, 16.3), m * A(0, 0, 0.3), TABLA2, N)
	end
	pon(V(1.6, 0.35, 5), C(0, 8.8, -2.5), MUSGO2, N)
	pon(V(0.35, 1.5, 4), C(-5, 2.6, 3), MUSGO, N)
end }

P.Astillas = { radio = 9, alto = 1, uso = "astillas y aserrín en el piso; se camina encima", dibujar = function(pon, r)
	for n, d in { { 0, 0, 11, 8 }, { 3.6, 3, 7, 6 }, { -3.8, -2.4, 7, 7 }, { -2.6, 4, 5, 4 } } do -- aserrín
		pon(V(d[3], 0.1 + n * 0.12, d[4]), C(d[1], 0.03 + n * 0.06, d[2]) * A(0, n * 0.7, 0), if n % 2 == 0 then TABLA else hex(0xC0986A), N)
	end
	for n = 1, 13 do
		local g, d = n * 2.4 + r:NextNumber(-0.3, 0.3), 1.6 + n * 0.5
		local m = C(math.cos(g) * d, 0.5, math.sin(g) * d) * A(0, r:NextNumber(0, 6.28), 0) * A(0, 0, r:NextNumber(-0.09, 0.09))
		local l = r:NextNumber(2, 3.6)
		pon(V(l, 0.34, 1.5), m, ({ TABLA2, MADERA, ANILLO })[n % 3 + 1], N)
		if n % 3 == 0 then pon(V(l * 0.6, 0.3, 0.8), m * C(l * 0.55, 0.06, 0.3), TABLA2, N) end -- punta astillada
	end
end }

P.Seta = { radio = 7, alto = 9, uso = "cobertura: solo choca el tallo", dibujar = function(pon, r)
	local giro = C(0, 0, 0) * A(0, r:NextNumber(0, 1.5), 0)
	local function disco(a, y, alto, color) -- ocho lados, acostado
		for n = 0, 3 do pon(V(a * 2, alto - n * 0.1, a * 0.828), giro * C(0, y, 0) * A(0, n * math.pi / 4, 0), color) end
	end
	pon(V(5, 5.7, 5), giro * C(0, 2.6, 0), CREMA, S)
	pon(V(6, 1.6, 6), giro * C(0, 0.6, 0), hex(0xD2C29C), S)
	disco(5.4, 5.3, 0.8, hex(0xD2C29C))
	disco(6.8, 6.3, 1.5, VINO)
	disco(5.3, 7.5, 1.3, VINO2)
	pon(V(6, 0.6, 6), giro * C(0, 8.35, 0), VINO2)
	for _, d in { { 0.4, 8.65, 0.3, 2 }, { 3.9, 8.15, 1.2, 1.5 }, { -3.7, 8.15, -1.6, 1.7 }, { -1, 8.15, 4, 1.4 }, { 1.4, 8.15, -4, 1.5 } } do
		pon(V(d[4], 0.5, d[4]), giro * C(d[1], d[2], d[3]), CREMA, N)
	end
	for n = 0, 7, 2 do
		pon(V(1.7, 0.9, 0.5), giro * A(0, (n + 0.5) * math.pi / 4 + 0.39, 0) * C(0.5, 6.35, -6.75), CREMA, N)
	end
end }

P.RamaPuerta = { radio = 20, alto = 25, uso = "puerta calada del camino lateral; paso de 30 de ancho y 15 de alto", dibujar = function(pon)
	local p = { V(-17, -0.6, 0), V(-17.4, 8, 0), V(-15.4, 15.8, 0), V(-7, 19.8, -0.6), V(3, 20.6, 0), V(11, 18.8, 0), V(16.4, 13.6, 0), V(17.8, 6, 0), V(17.4, -0.6, 0) }
	for n = 1, #p - 1 do
		local g = 2.7 - n * 0.17
		viga(pon, p[n], p[n + 1], g, g, if n % 2 == 0 then RAIZ else RAIZ2, if n < 3 or n > 6 then S else nil)
	end
	pon(V(4.4, 1.6, 4), C(-17, 0.5, 0), RAIZ, S)
	viga(pon, V(-7, 19.8, -0.6), V(-10.6, 23, -1.5), 0.9, 0.9, RAIZ2, N)
	viga(pon, V(5, 20.4, 0), V(9, 23, 0.8), 0.8, 0.8, RAIZ2, N)
	for n, d in { { -11.8, 23, -1.5, 0.5 }, { 10.6, 22.8, 0.8, -0.4 }, { 17.6, 14.4, 0.6, -0.9 } } do -- hojas dobladas por la nervadura
		local m = C(d[1], d[2], d[3]) * A(0, 0, d[4]) * A(-0.9, 0, 0)
		for _, l in { -1, 1 } do pon(V(5.4 + l * 0.3, 0.35, 1.9), m * A(l * 0.35, 0, 0) * C(0, 0, l * 0.95), VERDES[if l == 1 then 3 else 2], N) end
	end
	pon(V(3, 0.5, 2), C(-11.5, 18.9, -0.3) * A(0, 0, 0.45), MUSGO2, N)
end }

P.FresaSilvestre = { radio = 9, alto = 7, uso = "cobertura chica: dos fresas; las hojas se atraviesan", dibujar = function(pon, r)
	for n, d in { { -2.7, -0.8, 0.94, 0.45 }, { 2.9, -2.2, 0.76, -0.5 } } do -- fresas recargadas, con la punta hacia delante
		local e = d[3]
		local m = C(d[1], 0, d[2]) * A(0, d[4], 0) * C(0, 3 * e, 0) * A(0.5, 0, 0)
		for k, w in { 1.7, 3.3, 4.7, 5.4 } do
			pon(V(w, 1.5, w * 0.92) * e, m * C(0, (k - 2.6) * 1.4 * e, 0), if k % 2 == 0 then FRESA2 else FRESA, S)
		end
		for _, q in { { -1.7, 1.9, -2.5 }, { 0.1, 2.1, -2.5 }, { 1.8, 1.8, -2.5 }, { -0.9, 0.5, -2.18 }, { 1, 0.6, -2.18 }, { 0, -0.9, -1.54 } } do -- semillas
			pon(V(0.32, 0.55, 0.2) * e, m * C(V(q[1], q[2], q[3]) * e), CREMA, N)
		end
		for g = 0, 1 do pon(V(6.6, 0.45 + g * 0.24, 1.7) * e, m * C(0, 2.9 * e, 0) * A(0, 0.75 + g * math.pi / 2, 0), VERDES[3], N) end
		pon(V(3, 0.7, 3) * e, m * C(0, 3 * e, 0), VERDES[2], N)
	end
	for _, g in { -1.75, 0, 1.75 } do -- hojas de tres dedos, atrás y a los lados
		local m = C(0, 0, 0.6) * A(0, g + r:NextNumber(-0.12, 0.12), 0)
		viga(pon, m * V(0, 0.2, 0), m * V(0, 2.1, 3.6), 0.5, 0.5, VERDES[1], N)
		for k = -1, 1 do
			pon(V(2.6, 0.35, 3.4), m * C(0, 2.3 - k * 0.12, 3.4) * A(0, k * 0.95, 0) * A(0.14, 0, 0) * C(0, 0, 1.9), VERDES[if k == 0 then 3 else 2], N)
		end
	end
end }

-- El centro del mapa Tocon: un tocón gigante que tronó y quedó en dos mitades. Se escribe una (x positiva) y la otra es la misma girada.
-- Por la rajada se cruza y se ve de un nido al otro (a lo largo de Z): "RAJA" da su orilla, chueca, pero nunca a menos de 9.5 studs del
-- eje, para que la vista de frente quede libre. Arriba mide 10.4: más alto que 10.5 la Obrera ya no lo trepa (Config.subida) y se atora.
local RAJA = { { -39, 19 }, { -29, 14.5 }, { -21, 15.6 }, { -13, 10 }, { -5, 9.8 }, { 3, 14 }, { 10, 14.6 }, { 17, 10 }, { 27, 11 }, { 39, 16.5 } }
local function orillaRaja(z)
	for n = 1, #RAJA - 1 do
		local p, q = RAJA[n], RAJA[n + 1]
		if z <= q[1] then return p[2] + (q[2] - p[2]) * math.clamp((z - p[1]) / (q[1] - p[1]), 0, 1) end
	end
	return RAJA[#RAJA][2]
end
P.Tocon = { radio = 68, alto = 11, uso = "centro del claro: dos miradores bajos con un paso en medio", dibujar = function(poner, r)
	local function pon(tam, marco, color, op) poner(tam, marco + V(0, -1.6, 0), color, op) end -- hundido: así las raíces salen de la tierra
	local CLARA, MEDIA, ANILLO = hex(0xE0BF8A), hex(0xCFA870), hex(0x946537)
	local VETA = { hex(0xB88B58), hex(0xC79C66), hex(0xA87A4A) } -- la madera rota por dentro
	-- medio ancho de un ocho lados de "a" (medio diámetro) a la altura z
	local function octagono(a, z)
		z = math.abs(z)
		return if z > a then 0 elseif z < a * 0.414 then a else a * 1.414 - z
	end
	-- raíz: "tapa" es la línea por donde se camina, así que el cubo cuelga de ella
	local function raiz(a, b, ancho, grueso, color)
		local marco, l = CFrame.lookAt(a, b), (b - a).Magnitude
		pon(V(ancho, grueso, l), marco * C(0, -grueso / 2, -l / 2), color, S)
	end
	-- medidas al azar una sola vez, para que las dos mitades salgan iguales
	local tiras, z = {}, -37.4
	while z < 36.5 do
		local l = math.min(r:NextNumber(3.4, 5.6), 37.4 - z)
		table.insert(tiras, { z + l / 2, l, r:NextNumber(-0.3, 1.1), r:NextNumber(3, 7.5), r:NextNumber(1.2, 3.4), r:NextNumber() })
		z += l
	end
	local placas = {}
	for n = 1, 24 do placas[n] = r:NextNumber(11.4, 15.2) end
	for lado = 0, 1 do
		local giro = A(0, lado * math.pi, 0)
		local function q(x, y, zz) return giro * V(x, y, zz) end
		for n, t in tiras do -- la mitad va en rebanadas: cada una se rompió a su medida
			local x1, x2 = orillaRaja(t[1]) + t[3], octagono(38, math.abs(t[1]))
			if x2 - x1 < 1.5 then continue end
			local color = VETA[n % 3 + 1]
			pon(V(x2 - x1, 15, t[2] + 0.02), giro * C((x1 + x2) / 2, 3.5, t[1]), color, S)
			pon(V(x2 - x1, 0.6, t[2] + 0.02), giro * C((x1 + x2) / 2, 11.05, t[1]), if n % 2 == 0 then CLARA else MEDIA, S)
			if t[6] < 0.7 then -- escalón de madera que quedó prendido abajo
				pon(V(t[5] + 2, t[4] + 4, t[2] * 0.8), giro * C(math.max(x1 - t[5] / 2 + 1, 10.4 + t[5] / 2), t[4] / 2 - 2, t[1]) * A(0, 0, -0.05), VETA[(n + 1) % 3 + 1], S)
			end
			if t[6] > 0.6 then -- astillas paradas en el filo
				pon(V(0.8, 2 + t[6] * 3, t[2] * 0.36), giro * C(x1 + 0.5, 11.6, t[1] + 0.4) * A(0, 0, 0.16 + t[6] * 0.2), if n % 2 == 0 then CLARA else ANILLO, N)
			end
		end
		-- anillos: barras que siguen los lados del tocón y se cortan justo en la rajada. La de afuera es la corteza y tapa los escalones de las rebanadas
		for m, c in { { 37.6, 5.4, 4, CORTEZA2 }, { 29.6, 1.7, 0.5, ANILLO }, { 23, 1.5, 0.5, ANILLO }, { 16.6, 1.5, 0.5, ANILLO } } do
			for n = -4, 0 do
				local marco, medio, desde, hasta = A(0, n * math.pi / 4, 0), c[1] * 0.414 + c[2] * 0.2, nil, nil
				for x = -medio, medio, 0.4 do
					local p = marco * V(x, 0, -c[1])
					if p.X > orillaRaja(p.Z) + 0.4 then desde, hasta = desde or x, x end
				end
				if desde and hasta - desde > 1 then
					pon(V(hasta - desde, c[3], c[2]), giro * marco * C((desde + hasta) / 2, 11.62 - c[3] / 2 - m * 0.05, -c[1]), c[4], if m == 1 then S else N)
				end
			end
		end
		-- dos rampas por mitad, una hacia cada nido. La de atrás va derecha para no tapar la bajada a la cueva
		for n, d in { { V(22, 11.4, -27), V(25.5, 5.4, -46), V(30, -0.8, -63) }, { V(20.5, 11.4, 28), V(20, 5.4, 46), V(19.5, -0.8, 63) } } do
			raiz(giro * d[1], giro * d[2], 12, 9, RAIZ2)
			raiz(giro * d[2], giro * d[3], 9, 7, RAIZ2)
			local baja = V(4.6, -1.8, 0)
			raiz(giro * (d[1] + baja), giro * (d[2] + baja), 6, 8, RAIZ)
			raiz(giro * (d[2] + baja * 0.8), giro * (d[3] + baja * 0.8), 4.6, 6, RAIZ)
			pon(V(3.6, 0.5, 7), CFrame.lookAt(giro * d[1], giro * d[2]) * C(if n == 1 then 3 else -3, 0.12, -13), MUSGO2, N)
		end
		-- raíces que se tuercen hacia el lado: { grados, ancho, alto donde nace, largo }
		for n, d in { { 66, 11, 9.5, 63 }, { 97, 12, 10.4, 57 } } do
			local g, dobla = math.rad(d[1]), if n % 2 == 0 then 0.16 else -0.14
			local function p(radio, y, mas) return q(math.sin(g + (mas or 0)) * radio, y, -math.cos(g + (mas or 0)) * radio) end
			raiz(p(35, d[3]), p(47, d[3] * 0.56, dobla * 0.4), d[2], 8, if n % 2 == 0 then CORTEZA3 else RAIZ)
			raiz(p(46, d[3] * 0.6, dobla * 0.4), p(d[4], -0.8, dobla), d[2] * 0.66, 5, if n % 2 == 0 then RAIZ else RAIZ2)
			pon(V(d[2] * 0.6, 0.5, 6), CFrame.lookAt(p(36, d[3]), p(47, d[3] * 0.56, dobla * 0.4)) * C(0, 0.12, -5), if n % 2 == 0 then MUSGO3 else MUSGO, N)
		end
		-- placas de corteza, cada una de su alto, solo por fuera
		for n = -3, -1 do
			for m = -1, 1 do
				local h, marco = placas[(n + 4) * 3 + m - 1], A(0, n * math.pi / 4, 0) * C(m * 10.7, 0, -39 - (m + 1) * 0.12)
				if marco.X > orillaRaja(marco.Z) + 4.6 then pon(V(10.6, h, 3), giro * marco * C(0, h / 2 - 4, 0), ({ CORTEZA, CORTEZA3, CORTEZA2 })[(n + m) % 3 + 1], S) end
			end
		end
		-- repisas de hongo y musgo en el costado
		for n = 0, 2 do pon(V(8 - n * 1.6, 0.9, 5), giro * A(0, -2.15, 0) * C(n * 2.2 - 2, 2.6 + n * 2.7, -41.2), if n % 2 == 0 then hex(0xE6D6B0) else hex(0xCDB88A)) end
		pon(V(12, 1, 5), giro * C(35, 11.2, 5) * A(0, math.pi / 2, 0), MUSGO, N)
		pon(V(6, 1.1, 3.6), giro * C(35.4, 11.4, 3) * A(0, math.pi / 2, 0), MUSGO3, N)
		-- rajaditas que salen de la grande, y un brote nuevo
		pon(V(15, 0.3, 1), giro * C(18, 11.62, -9) * A(0, 0.35, 0), hex(0x6B4A2E), N)
		pon(V(13, 0.3, 0.9), giro * C(18, 11.62, 17) * A(0, -0.3, 0), hex(0x6B4A2E), N)
		pon(V(0.7, 5, 0.7), giro * C(31, 13.6, -13), VERDES[2], N)
		for s = -1, 1, 2 do pon(V(4.2, 0.4, 2.2), giro * C(31 + s * 2, 16.1, -13) * A(0, 0.4, s * 0.4), VERDES[4], N) end
		-- lo que cayó adentro: pedazos planos que no estorban
		for n, d in { { 5, -9, 7, 0.4 }, { -3, -20, 5.4, 1.2 }, { 7, 4, 4.4, 2.2 } } do
			pon(V(1.6, 0.5, d[3]), giro * C(d[1], 1.85, d[2]) * A(0, d[4], 0), VETA[n], N)
		end
	end
end }

---------------------------------------------------------------- pantano
local CREMAHONGO = hex(0xC9B58C)
local CIPRES, CIPRES2, CIPRES3 = hex(0x4F473E), hex(0x665B4E), hex(0x7E7160)
local HENO, HENO2 = hex(0x87927A), hex(0xA0A98C)
local OLIVA, OLIVA2, OLIVA3 = hex(0x4E5B2C), hex(0x6C7836), hex(0x8E9545)
local LAMA, LAMA2 = hex(0x7F8038), hex(0xA19C4A) -- musgo amarillento
local LIRIO, LIRIO2, LIRIO3 = hex(0x5F7F3C), hex(0x789548), hex(0xA9B76A)
local VINO, VINO2 = hex(0x743F46), hex(0x8D545A)
local CREMA, CREMA2 = hex(0xD9CBA4), hex(0xBFAE86)
local LODO, LODO2, LODO3 = hex(0x352C26), hex(0x453A31), hex(0x574A3D)

P.Cipres = { radio = 45, alto = 190, uso = "SOLO orilla: ciprés de pantano; el pie mide 31 de radio y las ramas empiezan arriba de 85", dibujar = function(pon, r)
	local alto = r:NextNumber(174, 189)
	-- fuste en tres tramos que se adelgazan; cada uno es una cruz de dos bloques
	for n, t in { { 19, 14, -4, 72 }, { 15.4, 11, 68, 128 }, { 12, 8.4, 124, alto - 4 } } do
		local h, y = t[4] - t[3], (t[3] + t[4]) / 2
		pon(V(t[1], h, t[2]), C(0, y, 0), CIPRES, S)
		pon(V(t[2], h + 3, t[1]), C(0, y, 0), CIPRES2, S)
	end
	-- contrafuertes: aletas que bajan en tres escalones y se abren hacia el lodo
	for n = 0, 5 do
		local giro = A(0, (n + 0.5) * math.pi / 3 + r:NextNumber(-0.12, 0.12), 0)
		local e = r:NextNumber(0.85, 1.15)
		local a, b, c, d = V(0, 82 * e, -5), V(0, 38 * e, -10.5), V(0, 15 * e, -16.5), V(0, -1.5, -27)
		viga(pon, giro * a, giro * b, 6, 7, CIPRES2, S)
		viga(pon, giro * b, giro * c, 7.2, 9, CIPRES3, S)
		viga(pon, giro * c, giro * d, 6, 7.4, if n % 2 == 0 then CIPRES2 else CIPRES3, S)
	end
	-- rodillas: muñones que salen del lodo entre un contrafuerte y otro
	for n, q in { { 0, 14, 5.6, 25 }, { 0.92, 9, 4.6, 27 }, { -1.02, 11, 5, 26 }, { 0.25, 6, 3.8, 30 }, { -1.3, 5, 3.4, 30 } } do
		local h, g = q[2], q[3]
		local b = A(0, q[1], 0) * C(0, 0, -q[4]) * A(0, r:NextNumber(-0.3, 0.3), 0)
		pon(V(g, h * 0.62 + 2, g), b * C(0, h * 0.31 - 1, 0), CIPRES2, S)
		if n < 4 then pon(V(g * 0.7, h * 0.46, g * 0.7), b * C(0, h * 0.75, 0), CIPRES3, S) end
	end
	pon(V(8, 26, 1), C(-1, 23, -9.9), LAMA, N)
	-- ramas altas con barbas de heno
	for n, q in { { -1, 128, 33, -6 }, { 1, 148, 29, -9 } } do
		local a, b = V(0, q[2], 0), V(q[1] * q[3], q[2] + 10, q[4])
		viga(pon, a, b, 4.4, 4, CIPRES2)
		pon(V(25, 5, 20), C(b) * C(-q[1] * 3, 4, 0), OLIVA)
		for m, d in { { 0.98, 42, 6.5 }, { 0.72, 27, 5 }, { 0.45, 17, 3.6 } } do
			local p, l = a + (b - a) * d[1], d[2] * r:NextNumber(0.85, 1.12)
			pon(V(d[3], l, 1.8), C(p) * C(0, 1 - l / 2, 0) * A(0, m * 0.5, 0), if m % 2 == 1 then HENO else HENO2)
		end
	end
	pon(V(34, 6, 28), C(0, alto - 5, 0) * A(0, 0.3, 0), OLIVA)
	pon(V(22, 5, 20), C(1, alto - 1, 0) * A(0, -0.2, 0), OLIVA2)
end }

P.Tule = { radio = 14, alto = 42, uso = "orilla: mata de espadañas; se atraviesa", dibujar = function(pon, r)
	for n, q in { { 0, -0.6, 39 }, { -2.6, 1.6, 33 }, { 2.8, 1, 35.5 } } do
		local alto = q[3] + r:NextNumber(-1, 1.5)
		local b = C(q[1], 0, q[2]) * A(r:NextNumber(-0.05, 0.05), 0, -q[1] * 0.025)
		pon(V(0.8, alto - 6, 0.8), b * C(0, (alto - 6) / 2 - 0.5, 0), OLIVA3)
		pon(V(2.5, 8, 2.5), b * C(0, alto - 7, 0), hex(0x5E4030))
		pon(V(0.6, 4, 0.6), b * C(0, alto - 1.2, 0), CREMA2, N)
	end
	for n = 1, 6 do -- hojas: suben derechas, se abren y las largas se doblan en la punta
		local giro = A(0, n * math.pi / 3 + r:NextNumber(-0.3, 0.3), 0)
		local e = r:NextNumber(0.88, 1.12)
		local p = { V(0, -0.5, -1.3), V(0, 17, -3), V(0, 29, -6.6), V(0, 27, -12) }
		if n > 4 then p[2], p[3] = V(0, 12, -3.4), V(0, 21, -7.5) end
		for m = 1, if n > 4 then 2 else 3 do
			viga(pon, giro * (p[m] * e), giro * (p[m + 1] * e), ({ 2, 1.7, 1.2 })[m], 0.45, ({ if n % 2 == 0 then OLIVA else OLIVA2, OLIVA2, OLIVA3 })[m], if m == 3 then N else nil)
		end
	end
end }

-- Hoja redonda: diámetros cruzados (cada uno 0.1 más alto que otro) y una orilla por lado.
-- El lado que falta, hacia -Z, es la muesca. "olas": orden de alturas para que dos vecinos casi no se noten
local function hojaAgua(pon, radio, olas, piso, orilla, colores)
	local medio = #olas
	local paso = math.pi / medio
	local ancho = 2 * radio * math.tan(paso / 2)
	for k, ola in olas do
		local y = piso + ola * 0.1
		local largo = if k == medio then radio - 0.5 else radio * 2 - 1
		pon(V(ancho, y + 1.3 + ola * 0.02, largo), A(0, k * paso, 0) * C(0, (y - 1.3 - ola * 0.02) / 2, if k == medio then -largo / 2 else 0), colores[1], S)
	end
	for k = 1, medio * 2 - 1 do
		local ola = olas[(k - 1) % medio + 1]
		local y = piso + ola * 0.1 + orilla[1]
		pon(V(ancho + 0.2, y + 1.5 - ola * 0.02, orilla[2]), A(0, k * paso, 0) * C(0, (y - 1.5 + ola * 0.02) / 2, orilla[2] / 2 - radio), colores[2 + k % 2], S)
	end
	return paso, ancho
end

P.Mangle = { radio = 34, alto = 150, uso = "SOLO orilla: mangle parado en sus raíces, con el pie en el agua", dibujar = function(pon, r)
	local alto = r:NextNumber(112, 128)
	pon(V(13, alto - 26, 9.6), C(0, (alto + 26) / 2, 0), CIPRES, S)
	pon(V(9.6, alto - 22, 13), C(0, (alto + 26) / 2, 0), CIPRES2, S)
	-- raíces de zanco: salen del tronco, se arquean y bajan al agua
	for n = 0, 7 do
		local giro, e = A(0, n * math.pi / 4 + r:NextNumber(-0.16, 0.16), 0), r:NextNumber(0.85, 1.15)
		local a, b, c, d = V(0, 40 + n % 3 * 7, -4), V(0, 35 * e + n % 2 * 5, -14), V(0, 20 * e, -23 * e), V(0, -7, -28 * e)
		viga(pon, giro * a, giro * b, 4.6, 5, CIPRES2, S)
		viga(pon, giro * b, giro * c, 4.2, 4.6, if n % 2 == 0 then CIPRES3 else CIPRES2, S)
		viga(pon, giro * c, giro * d, 3.6, 4, if n % 2 == 0 then CIPRES2 else CIPRES, S)
		if n % 3 == 0 then pon(V(5, 1.2, 9), giro * C(0, 38 * e + n % 2 * 5, -10), OLIVA2, N) end
	end
	-- ramas abiertas con copa aplanada, raíces que cuelgan y barbas de heno
	for n = 0, 3 do
		local giro = A(0, n * math.pi / 2 + r:NextNumber(-0.3, 0.3), 0)
		local a, b = giro * V(0, alto - 14, 0), giro * V(0, alto + 4 + n % 2 * 9, -27)
		viga(pon, a, b, 5, 5, CIPRES2)
		pon(V(38, 7, 32), C(b) * giro * C(0, 5, 0), if n % 2 == 0 then OLIVA else OLIVA2)
		pon(V(24, 5, 22), C(b) * giro * C(3, 10, -2), if n % 2 == 0 then OLIVA2 else OLIVA)
		for m = 1, 3 do
			local l = r:NextNumber(24, 58)
			pon(V(if m == 2 then 1.4 else 5, l, 1.4), C(b) * giro * C(m * 9 - 18, 2 - l / 2, (m % 2) * 8 - 2), if m == 2 then CIPRES3 elseif n % 2 == 0 then HENO else HENO2)
		end
	end
end }

P.TroncoSeco = { radio = 20, alto = 104, uso = "SOLO orilla: árbol muerto y quebrado, con heno colgando", dibujar = function(pon, r)
	local lado = if r:NextNumber() < 0.5 then -1 else 1
	local pie, medio, punta = V(0, -7, 0), V(lado * 3, 44, 0), V(lado * 11, r:NextNumber(82, 96), 2)
	viga(pon, pie, medio, 13, 11, CIPRES3, S)
	viga(pon, medio, punta, 9.6, 8.4, CIPRES2, S)
	for n = 0, 4 do -- pie abierto
		local giro = A(0, n * math.pi * 0.4 + 0.3, 0)
		viga(pon, giro * V(0, 20, -4), giro * V(0, -5, -16), 5, 6, if n % 2 == 0 then CIPRES2 else CIPRES3, S)
	end
	for n, d in { { 2.4, 13 }, { -2.2, 8 }, { 0.6, 5 } } do pon(V(3, d[2], 3.4), C(punta) * C(d[1], d[2] / 2, n - 2), CIPRES3) end -- astillas de donde se quebró
	for n, q in { { 62, -1, 25 }, { 50, 1, 18 }, { 74, 1, 15 } } do -- ramas peladas
		local a = V(lado * (3 + (q[1] - 44) * 0.18), q[1], 0)
		local b = a + V(q[2] * lado * q[3], 9, n * 3 - 6)
		viga(pon, a, b, 3.2, 3, CIPRES2)
		viga(pon, b, b + V(q[2] * lado * 6, 9, 2), 2, 2, CIPRES3)
		for m = 1, 2 do
			local p, l = a:Lerp(b, m * 0.42), r:NextNumber(16, 34)
			pon(V(4.4 - m, l, 1.3), C(p) * C(0, 1 - l / 2, 0), if m == 1 then HENO else HENO2)
		end
	end
	for n = 1, 3 do pon(V(10 - n * 1.6, 1.5, 7), C(lado * -3, 18 + n * 7, -7), CREMAHONGO) end
	pon(V(8, 20, 1), C(lado * 1, 20, -7.2), LAMA, N)
end }

P.Lirio = { radio = 11, alto = 1.2, uso = "flota: se camina encima; muesca hacia -Z", dibujar = function(pon, r)
	local paso = hojaAgua(pon, 10.7, { 0, 2, 4, 5, 3, 1 }, 0.2, { 0.45, 1.1 }, { LIRIO, LIRIO3, LIRIO3 })
	for k = 2, 10, 2 do
		pon(V(0.45, 0.4, 8.6), A(0, k * paso, 0) * C(0, 0.6, -5), LIRIO2, N)
	end
end }

P.LirioGigante = { radio = 23, alto = 1.5, uso = "flota en el centro del mapa: plataforma para pelear, con agua alrededor; muesca hacia -Z", dibujar = function(pon, r)
	local radio = 23
	local paso, ancho = hojaAgua(pon, radio, { 0, 2, 4, 6, 7, 5, 3, 1 }, 0.1, { 0.7, 1.4 }, { LIRIO, VINO, VINO2 })
	for k = 2, 14, 2 do
		pon(V(0.9, 0.4, radio - 2.6), A(0, k * paso, 0) * C(0, 0.72, -radio / 2 + 0.1), LIRIO2, N)
	end
	pon(V(4, 0.4, 4), C(0, 0.84, 0), LIRIO3, N)
	-- la orilla se mete por los dos lados de la muesca
	for s, k in { [-1] = 15, [1] = 1 } do
		pon(V(0.8, 2.6 - k * 0.01, radio * 0.45), A(0, k * paso, 0) * C(s * (ancho / 2 - 0.2), -0.65, -radio * 0.72), VINO2, N)
	end
	-- bajo la muesca, apenas hundida: un escalón para que nadie se quede atorado ahí
	pon(V(ancho + 3, 0.8, radio * 0.8), C(0, -1.5, -radio * 0.56), LIRIO:Lerp(Color3.new(), 0.35), S)
end }

P.FlorLirio = { radio = 7, alto = 7, uso = "adorno sobre el agua; se atraviesa", dibujar = function(pon, r)
	local g = r:NextNumber(0, 1)
	-- corona de pétalos: cada uno es una tabla con la punta girada 45 grados
	local function corona(cuantos, giro, sube, abre, ancho, largo, color, punta)
		for n = 1, cuantos do
			local b = A(0, g + giro + n * math.pi * 2 / cuantos, 0) * C(0, sube, -0.4) * A(abre + n % 2 * 0.12, 0, 0)
			pon(V(ancho, 0.5, largo), b * C(0, 0, -largo / 2), color)
			pon(V(ancho * 0.7, 0.28, ancho * 0.7), b * C(0, 0, -largo) * A(0, math.pi / 4, 0), punta, N)
		end
	end
	corona(6, 0, 0.3, 0.2, 3.5, 4.8, hex(0xE3BFC0), hex(0xD29DA4))
	corona(5, 0.4, 0.6, 0.92, 3, 5.6, hex(0xF1EBDD), hex(0xEAD5D0))
	pon(V(2.6, 4.2, 2.6), A(0, g, 0) * C(0, 1.7, 0), hex(0xC9A94E))
	pon(V(1.6, 0.7, 1.6), A(0, g + 0.8, 0) * C(0, 4.1, 0), hex(0xDCC478), N)
end }

P.TroncoMusgo = { radio = 27, alto = 25, uso = "medio túnel de tronco hueco: largo 40, paso de 28 de ancho y 19 de alto, con dos hoyos arriba", dibujar = function(pon, r)
	local eje = 6 -- abajo de aquí las paredes bajan derechas
	-- tablón de cáscara: "g" su ángulo en el arco, de z1 a z2
	local function tabla(g, radio, grueso, z1, z2, color, op, ancho)
		pon(V(ancho or 2 * (radio + grueso / 2) * math.tan(math.pi / 12), grueso, z2 - z1),
			C(-math.cos(g) * radio, eje + math.sin(g) * radio, (z1 + z2) / 2) * A(0, 0, math.pi / 2 - g), color, op)
	end
	for s = -1, 1, 2 do
		pon(V(1.6, 10.3, 39.4), C(s * 14.9, 3, s * 0.4), CREMA2, S)
		pon(V(2.6, 10, 37), C(s * 17, 2.7, s * -0.7), CIPRES2, S)
	end
	for n = 0, 5 do
		local g = (n + 0.5) * math.pi / 6
		local corre = r:NextNumber(0.6, 1.4) * (if n % 2 == 0 then 1 else -1)
		if n == 2 or n == 3 then -- los dos de arriba van en tres pedazos: quedan dos hoyos
			local d = if n == 2 then 1.4 else -1.4
			for _, z in { { -19.6, -14 + d }, { -3 + d, 4 + d }, { 15 + d, 19.6 } } do
				tabla(g, 14.4, 1.6, z[1] - d * 0.15, z[2] - d * 0.15, CREMA2, S)
				tabla(g, 16.4, 2.6, z[1] + 1.2 + d * 0.08, z[2] - 0.6 + d * 0.2, if n == 2 then CIPRES2 else CIPRES3, S)
			end
		else
			tabla(g, 14.4, 1.6, -19.9 + corre * 0.3, 19.9 + corre * 0.3, CREMA2, S)
			tabla(g, 16.4, 2.6, -18.3 - corre * 0.7, 18.3 - corre * 0.7, if n % 2 == 0 then CIPRES3 else CIPRES2, S)
		end
	end
	-- vetas de la cáscara
	for _, q in { { 0.3, -17, 4.7 }, { 0.75, 3, 17 }, { 1.3, -9, 11 }, { 4.7, -6, 15 }, { 5.3, -16, 2 }, { 5.75, 1, 17 } } do
		tabla(q[1] * math.pi / 6, 17.8, 0.9, q[2], q[3], CIPRES, N, 1.5)
	end
	-- musgo: manto a los lados de los hoyos y colgajos que escurren
	for n, q in { { 1.5, -17, -3, 7.5 }, { 1.5, 5, 15, 7 }, { 0.62, -14, -8, 6 }, { 0.7, 8, 12, 5 }, { 2.5, -1, 3.8, 7 }, { 3.5, 15.5, 18.2, 7 }, { 4.5, -15, 1, 7.5 }, { 4.5, 9, 17, 6.5 }, { 5.4, -8, -3, 6 } } do
		tabla(q[1] * math.pi / 6, 18, 1.3 + n % 2 * 0.2, q[2], q[3], if n % 3 == 0 then LAMA2 else LAMA, N, q[4])
	end
	-- astillas en las dos bocas: el tronco se quebró, no lo cortaron
	for n, q in { { 0.5, -21.2, 4.8 }, { 1.62, -22.2, 4 }, { 4.4, -21.4, 5 }, { 1.4, 21.3, 5 }, { 4.6, 22.3, 4.2 }, { 5.5, 21.2, 4.8 } } do
		local z = q[2] - math.sign(q[2]) * 7
		tabla(q[1] * math.pi / 6, 15.4, 1.9, math.min(z, q[2]), math.max(z, q[2]), if n % 3 == 2 then CIPRES3 else CREMA2, nil, q[3])
	end
	-- muñón de rama quebrada
	viga(pon, V(12, 15, 5), V(20, 21, 7), 5, 5, CIPRES2, S)
	pon(V(3.4, 3.4, 0.6), CFrame.lookAt(V(21, 21.8, 7.25), V(29, 27.8, 9.25)), CREMA2, N)
	-- repisas de hongo
	for n, q in { { -1, 6.5, 0, 7 }, { -1, 9.5, 2.5, 5 }, { -1, 4, 4, 5 }, { 1, 7, -9, 7 }, { 1, 9.8, -6, 5 } } do
		pon(V(5.4, 1.2, q[4]), C(q[1] * 18.6, q[2], q[3]), CREMA)
		pon(V(3.6, 0.9, q[4] - 2), C(q[1] * 18.4, q[2] - 0.9, q[3]), CREMA2, N)
	end
end }

P.RocaMusgo = { radio = 9, alto = 7.6, uso = "cobertura baja; se trepa por los escalones", dibujar = function(pon, r)
	local b = A(0, r:NextNumber(-0.25, 0.25), 0)
	-- tres losas cruzadas a 60 grados hacen un piso de seis lados; el de arriba va girado y corrido
	for n = 0, 2 do
		pon(V(15.4, 4.2 + n * 0.25, 8.9), b * C(0, 0.5, 0) * A(0, n * math.pi / 3, 0), ROCA, S)
		pon(V(12.2, 2.8 + n * 0.25, 7), b * C(0.7, 3.6, 0.4) * A(0, 0.5 + n * math.pi / 3, 0), ROCA2, S)
		pon(V(9.8, 1.7 + n * 0.25, 5.6), b * C(1, 5.8, 0.5) * A(0, 0.1 + n * math.pi / 3, 0), LAMA, S)
	end
	pon(V(4.8, 0.9, 4), b * C(1.7, 7.15, 0.9) * A(0, 0.4, 0), LAMA2, N)
	-- el musgo se derrama por dos lados
	pon(V(5, 3.6, 2), b * C(0.7, 3.6, 0.4) * A(0, 0.5, 0) * C(-1, 0.3, -5.2), LAMA, N)
	pon(V(4.2, 3, 2), b * C(0.7, 3.6, 0.4) * A(0, 0.5 + math.pi / 3, 0) * C(0.6, 0.7, -5.1), LAMA2, N)
	pon(V(4.6, 0.5, 3), b * C(-5.3, 2.75, 2.2) * A(0, 0.4, 0), LAMA, N)
	pon(V(4, 2.6, 3.4), b * C(4.6, 0.5, -5.2) * A(0, 0.7, 0), ROCA2, S)
end }

P.RaizLodo = { radio = 20, alto = 4, uso = "borde bajo que guía sin tapar; largo 36", dibujar = function(pon, r)
	local f = r:NextNumber(-0.3, 0.3)
	local antes = V(1.5, 0.4, -18)
	for n, q in { { -2.8, 2.2, -11.5 }, { -2.2, 0.9, -4 }, { 3, 2.2, 1.5 }, { 2.6, 0.8, 8 }, { -1.8, 1.4, 13 }, { -2.2, -0.2, 18 } } do
		local b = V(q[1] + f * n * 0.5, q[2], q[3])
		local g = ({ 2.8, 3.7, 3.9, 3.3, 2.6, 1.8 })[n]
		viga(pon, antes, b, g, g * 0.88, if n % 2 == 0 then LODO2 else LODO3, S)
		antes = b
	end
	viga(pon, V(-1.6, 1.2, -5), V(-7, -0.4, 0.5), 2, 1.9, LODO, S)
	viga(pon, V(2.4, 1.6, 3), V(8, -0.4, -1), 2.1, 2, LODO, S)
	viga(pon, V(1.8, 1, 9), V(6.6, -0.4, 14), 1.7, 1.6, LODO, S)
	viga(pon, V(-2.4, 1.8, -11), V(-7.5, -0.4, -14.5), 1.9, 1.8, LODO, S)
	viga(pon, V(-2.8, 2.6, -11), V(-1.2, 2.2, -4.5), 1.5, 2, LODO, S) -- hebra enredada encima
	viga(pon, V(-1.2, 2.2, -4.5), V(2.2, 2.9, 1), 1.4, 1.6, LODO, S)
end }

P.Cana = { radio = 3, alto = 9, uso = "relleno; se atraviesa y no esconde", dibujar = function(pon, r)
	for n = 1, 5 do
		local alto = r:NextNumber(6.4, 9.2)
		local b = A(0, n * 1.257 + r:NextNumber(-0.3, 0.3), 0) * C(0, 0, -0.7) * A(-r:NextNumber(0.05, 0.3), 0, 0)
		pon(V(0.5, alto, 0.5), b * C(0, alto / 2 - 0.4, 0), if n % 2 == 0 then OLIVA2 else OLIVA3, N)
		if n == 1 then pon(V(1, 2, 1), b * C(0, alto - 1.6, 0), hex(0x6B4A38), N) end
	end
end }

P.HuevosRana = { radio = 5.5, alto = 3.4, uso = "adorno a la orilla del agua; se atraviesa", dibujar = function(pon, r)
	pon(V(8, 1, 7.4), C(0, 0.2, 0), hex(0x8FA07A), N)
	for n = 1, 11 do
		local g = n * (if n < 8 then math.pi * 2 / 7 else math.pi * 2 / 3) + r:NextNumber(-0.15, 0.15)
		local d, y, t = 3.4, 0.6, r:NextNumber(2, 2.5)
		if n > 7 then d, y = 1.5, 1.6 end
		if n == 11 then d, y, t = 0.1, 2, 2.2 end
		-- el eje -Z del huevo mira hacia afuera y arriba: ahí se asoma el centro oscuro
		local b = A(0, g, 0) * C(0, y, -d) * A(if n == 11 then 1.4 else 0.6, 0, r:NextNumber(-0.3, 0.3))
		pon(V(t, t, t), b, if n % 2 == 0 then hex(0xB9C89A) else hex(0xCBD6AE))
		pon(V(t * 0.5, t * 0.5, 0.6), b * C(0, 0, -t / 2), hex(0x2E3324), N)
	end
end }

---------------------------------------------------------------- sabana
local BARRO, BARRO2, BARRO3, BARRO4 = hex(0x9A6248), hex(0xAD7356), hex(0xBF8667), hex(0x7D4C39) -- rojizo apagado: el naranja vivo es del rival
local BOCA, BOCA2 = hex(0x2A1A15), hex(0x4A2D24)
local GRANITO, GRANITO2, GRANITO3 = hex(0x8E8376), hex(0xA2978A), hex(0xB8AE9F)
local PLATA, PLATA2, PLATA3, VETA = hex(0x9C8F7D), hex(0xB1A592), hex(0xC6BCA8), hex(0x73675A)
local ACACIA, ACACIA2, COPA, COPA2, COPA3 = hex(0x6A5140), hex(0x80634D), hex(0x5F7034), hex(0x74853E), hex(0x8C994C)
local PAJA, PAJA2, PAJA3 = hex(0xB99A4E), hex(0xCDB067), hex(0xDDC68A)

-- El termitero gigante. Mira hacia -Z. Las tres bocas quedan a ras del piso y se entra poquito: de ahí salen las termitas (NACEN, en el mapa)
P.Termitero = { radio = 62, alto = 172, uso = "SOLO orilla: termitero enorme; sus tres bocas (x = -20, 0 y 20) quedan en z = -40", dibujar = function(pon, r)
	-- cono chueco: cada piso son dos bloques cruzados a 45 grados (ocho lados), más angosto que el de abajo y corrido un poco
	local tonos = { BARRO, BARRO2, BARRO, BARRO3, BARRO2 }
	local function cono(x, z, ancho, alto, pisos, desde, chueco)
		local y = desde
		for n = 1, pisos do
			local t = (n - 1) / pisos
			local h, w = alto / pisos * (1.2 - t * 0.4), ancho * (1 - t ^ 0.95 * 0.84) * (1 + math.sin(n * 2.4 + x) * 0.05)
			local b = C(x + math.sin(n * 0.9 + x) * chueco, y + h / 2, z + math.cos(n * 1.1 + x) * chueco) * A(0, n * 0.11 + x * 0.1, 0)
			pon(V(w, h + 0.6, w * 0.72), b, tonos[n % 5 + 1])
			pon(V(w * 0.72, h + 0.4, w), b, tonos[n % 5 + 1])
			pon(V(w * 0.86, h + 0.2, w * 0.86), b * A(0, math.pi / 4, 0), tonos[(n + 2) % 5 + 1])
			y += h
		end
		pon(V(ancho * 0.12, alto * 0.07, ancho * 0.11), C(x, y + alto * 0.015, z) * A(0, 0.5, 0.1), BARRO3)
	end
	cono(0, 15, 78, 160, 19, 2, 1.6)
	cono(-32, 3, 46, 100, 13, 2, 1.2)
	cono(31, 6, 50, 118, 14, 2, 1.3)
	cono(-14, -14, 34, 80, 11, 14, 1)
	cono(17, -15, 30, 62, 9, 14, 1)
	cono(-52, 12, 26, 44, 8, -2, 0.8)
	cono(52, 14, 24, 52, 8, -2, 0.8)
	-- el pie: muro macizo atrás, y entre boca y boca, pilares. Aquí sí se choca
	pon(V(112, 24, 40), C(0, 8, -8), BARRO4, S)
	pon(V(92, 13, 44), C(0, 23, -6), BARRO, S)
	for n, x in { -36, -10, 10, 36 } do
		local w = if math.abs(x) > 20 then 22 else 8.4
		pon(V(w, 18, 13), C(x, 5, -33.5), if n % 2 == 0 then BARRO2 else BARRO, S)
		pon(V(w * 0.72, 9, 9), C(x, 17, -31) * A(0.12, 0, 0), BARRO3, S)
		pon(V(w * 0.7, 5, 3.4), C(x, 0.4, -40) * A(-0.2, 0, 0), BARRO2, S) -- la falda, para que no arranque a plomo
	end
	for _, x in { -20, 0, 20 } do -- cada boca: arco de barro y lo negro de adentro
		pon(V(13.6, 7, 13), C(x, 18.4, -33), if x == 0 then BARRO3 else BARRO2, S)
		for s = -1, 1, 2 do
			pon(V(3, 5, 14), C(x + s * 5, 14, -33.6) * A(0, 0, s * 0.75), BARRO4)
			pon(V(1.8, 13, 2), C(x + s * 6.2, 6, -40.2) * A(0, 0, -s * 0.1), BARRO3) -- el reborde
		end
		pon(V(10.6, 2, 2.4), C(x, 15.2, -40.4), BARRO3)
		pon(V(12, 15, 0.6), C(x, 7, -36.6), BOCA, N) -- se atraviesa: las termitas nacen atrás de lo negro y se asoman
		pon(V(11, 0.4, 5), C(x, 0.25, -38.8), BOCA2, N)
	end
	-- costillas y surcos que bajan de las puntas: lo que lo hace ver de barro escurrido
	for n = 0, 10 do
		local x = -46 + n * 9.2
		local alto = 78 - math.abs(x) * 0.7 + r:NextNumber(-9, 12)
		if math.abs(math.abs(x) - 20) < 5 or n == 5 then alto *= 0.6 end
		pon(V(r:NextNumber(3, 5), alto, 7), C(x * 0.86, alto / 2 + 12, -17 + math.abs(x) * 0.2) * A(0.24, 0, x * 0.005), if n % 3 == 0 then BARRO4 elseif n % 3 == 1 then BARRO3 else BARRO2)
	end
	-- respiraderos: hoyitos negros arriba
	for _, q in { { -26, 44, -14 }, { 9, 58, -19 }, { 31, 40, -13 }, { -7, 37, -27.5 }, { 21, 32, -24 } } do
		pon(V(5, 6, 5), C(q[1], q[2], q[3]) * A(0.2, 0, 0), BARRO4)
		pon(V(3, 3.8, 0.6), C(q[1], q[2] + 0.2, q[3] - 2.7) * A(0.2, 0, 0), BOCA, N)
	end
	for n, q in { { -47, -30, 9 }, { 46, -31, 8 }, { -55, -18, 11 }, { 56, -15, 10 } } do -- terrones caídos
		pon(V(q[3], q[3] * 0.8, q[3]), C(q[1], q[3] * 0.25, q[2]) * A(0.1, n, 0.12), if n % 2 == 0 then BARRO3 else BARRO, S)
	end
end }

P.Chimenea = { radio = 8, alto = 8.4, uso = "cobertura baja: termitero chico; se trepa y se ve por encima", dibujar = function(pon, r)
	local b = A(0, r:NextNumber(-0.3, 0.3), 0)
	for n = 0, 2 do
		pon(V(14.6, 3.6 + n * 0.2, 8.6), b * C(0, 0.6, 0) * A(0, n * math.pi / 3, 0), BARRO, S)
		pon(V(10.4, 2.4 + n * 0.2, 6), b * C(-0.6, 3.4, 0.3) * A(0, 0.4 + n * math.pi / 3, 0), BARRO2, S)
	end
	pon(V(6.4, 2.6, 5.4), b * C(-1, 5.5, 0.4) * A(0, 0.7, 0), BARRO3, S)
	pon(V(3.4, 1.6, 3), b * C(-1.2, 7.3, 0.5) * A(0, 0.2, 0.06), BARRO2, S)
	for n, q in { { 0.4, 3.4, -5.6 }, { 2.4, 1.6, -7.6 }, { 4.3, 3.3, -5.6 } } do
		pon(V(2, 1.8, 0.5), b * A(0, q[1], 0) * C(0, q[2], q[3]), BOCA, N)
	end
end }

P.Penasco = { radio = 8, alto = 8.4, uso = "cobertura baja: piedras redondas de sabana; mide lo mismo que la Chimenea", dibujar = function(pon, r)
	local b = A(0, r:NextNumber(-0.3, 0.3), 0)
	for n = 0, 2 do
		pon(V(14.6, 3.6 + n * 0.2, 8.6), b * C(0, 0.6, 0) * A(0, n * math.pi / 3, 0), GRANITO, S)
		pon(V(10.8, 3 + n * 0.2, 6.2), b * C(0.7, 3.5, -0.2) * A(0, 0.5 + n * math.pi / 3, 0), GRANITO2, S)
	end
	pon(V(7, 2.8, 5.4), b * C(1, 6.2, -0.3) * A(0, 0.4, 0), GRANITO3, S)
	pon(V(5.4, 2.8, 7), b * C(1, 6.1, -0.3) * A(0, 0.4, 0), GRANITO3, S)
	pon(V(3.6, 0.4, 2), b * C(-4.6, 2.6, 2.6) * A(0, 0.6, 0), PAJA2, N) -- liquen seco
	pon(V(2, 0.4, 3), b * C(4.2, 5.2, -2.4) * A(0, 1, 0), PAJA, N)
end }

P.Lajas = { radio = 12, alto = 1.4, uso = "piedra plana para cruzar el agua en seco; se camina encima", dibujar = function(pon, r)
	-- apenas sale del agua, y su orilla baja en dos escalones para que cualquiera suba caminando
	for n = 0, 2 do
		pon(V(22.6, 5 + n * 0.02, 13), C(0, -2.1, 0) * A(0, n * math.pi / 3, 0), GRANITO, S)
		pon(V(19, 1 + n * 0.02, 10.9), C(0.3, 0.75, 0) * A(0, n * math.pi / 3, 0), if n == 1 then GRANITO3 else GRANITO2, S)
	end
	pon(V(9, 0.12, 0.6), C(-1.5, 1.32, 2) * A(0, r:NextNumber(0, 3), 0), GRANITO, N) -- grietas
	pon(V(6, 0.12, 0.5), C(3.4, 1.33, -2) * A(0, r:NextNumber(0, 3), 0), GRANITO, N)
end }

P.TroncoPlateado = { radio = 30, alto = 24, uso = "medio túnel de tronco seco: largo 46, paso de 28 de ancho y 19 de alto, rajado por arriba", dibujar = function(pon, r)
	local eje = 6 -- abajo de aquí las paredes bajan derechas
	local function tabla(g, radio, grueso, z1, z2, color, op, ancho)
		pon(V(ancho or 2 * (radio + grueso / 2) * math.tan(math.pi / 12), grueso, z2 - z1),
			C(-math.cos(g) * radio, eje + math.sin(g) * radio, (z1 + z2) / 2) * A(0, 0, math.pi / 2 - g), color, op)
	end
	for s = -1, 1, 2 do -- con ventanas: desde afuera se ve quién va adentro
		for _, z in { { -23, -9 }, { -1.5, 9.5 }, { 17, 23 } } do
			pon(V(2.8, 10.2, z[2] - z[1]), C(s * 16, 2.9, s * (z[1] + z[2]) / 2), if z[1] == -1.5 then PLATA2 else PLATA, S)
		end
		pon(V(2.6, 3, 46), C(s * 16.1, 0, 0), VETA, S)
		pon(V(2.4, 2.6, 46), C(s * 15.9, 7.9, 0), PLATA3, S)
	end
	for n, q in { { 0.5, -23, 23 }, { 1.5, -22, 21 }, { 2.5, -23, -8 }, { 2.5, 9, 22 }, { 3.5, -21, -11 }, { 3.5, 6, 23 }, { 4.5, -21, 22 }, { 5.5, -23, 23 } } do
		tabla(q[1] * math.pi / 6, 15.6, 2.4, q[2], q[3], ({ PLATA, PLATA2, PLATA3 })[n % 3 + 1], S)
	end
	for _, q in { { 0.8, -14, 6 }, { 1.2, 2, 19 }, { 4.8, -18, -4 }, { 5.2, 3, 18 }, { 1.7, -20, -9 } } do -- vetas
		tabla(q[1] * math.pi / 6, 17, 0.5, q[2], q[3], VETA, N, 0.9)
	end
	for n, q in { { 0.5, -26, 4 }, { 1.6, -25.4, 3.4 }, { 4.5, -25, 4.6 }, { 1.4, 25, 4.4 }, { 4.6, 26, 3.6 }, { 5.5, 25.6, 4 } } do -- astillas de las bocas
		local z = q[2] - math.sign(q[2]) * 6
		tabla(q[1] * math.pi / 6, 15.6, 1.6, math.min(z, q[2]), math.max(z, q[2]), if n % 2 == 0 then PLATA3 else PLATA2, nil, q[3])
	end
	-- dos ramas peladas, hacia afuera del mapa: nunca hacia la pelea
	viga(pon, V(11, 16, -14), V(19, 27, -19), 4.4, 4.4, PLATA)
	viga(pon, V(19, 27, -19), V(21, 41, -15), 3, 3, PLATA2)
	viga(pon, V(19, 27, -19), V(30, 32, -25), 2.4, 2.4, PLATA2)
	viga(pon, V(12, 15, 13), V(24, 21, 17), 3.6, 3.6, PLATA)
	viga(pon, V(24, 21, 17), V(29, 32, 22), 2.4, 2.4, PLATA2)
end }

P.Kopje = { radio = 52, alto = 78, uso = "SOLO orilla: cerro de piedras redondas, contrapeso del termitero", dibujar = function(pon, r)
	-- piedra redonda: panza ancha de ocho lados, y arriba y abajo más angosta
	local function bola(x, y, z, t, choca)
		local b, c = C(x, y, z) * A(r:NextNumber(-0.12, 0.12), r:NextNumber(0, 3), r:NextNumber(-0.12, 0.12)), r:NextInteger(1, 3)
		local tonos, op = { GRANITO, GRANITO2, GRANITO3 }, if choca then S else nil
		for n = 0, 1 do
			local g = b * A(0, n * math.pi / 4, 0)
			pon(V(t, t * (0.36 + n * 0.02), t * 0.72), g, tonos[c], op)
			pon(V(t * 0.72, t * (0.37 + n * 0.02), t), g, tonos[c], op)
			pon(V(t * 0.84, t * (0.62 + n * 0.02), t * 0.62), g, tonos[c], op)
			pon(V(t * 0.6, t * (0.8 + n * 0.02), t * 0.56), g, tonos[c % 3 + 1])
		end
	end
	bola(-26, 10, 2, 40, true) bola(8, 13, 4, 50, true) bola(38, 8, 4, 32, true)
	bola(-10, 36, 8, 38) bola(22, 37, 10, 34) bola(-34, 30, 10, 22) bola(6, 60, 12, 30) bola(-16, 5, -20, 18, true) bola(24, 5, -21, 20, true)
	for n = 0, 6 do pon(V(0.9, 14, 0.9), C(-6 + n * 2.2, 47, -8) * A(-0.2, 0, (n - 3) * 0.12), if n % 2 == 0 then PAJA else PAJA2) end -- pasto en la grieta
end }

P.Acacia = { radio = 60, alto = 176, uso = "SOLO orilla: acacia; la copa empieza arriba de 120, lejos de la cámara", dibujar = function(pon, r)
	local alto = r:NextNumber(136, 160)
	local h = alto * 0.52
	local codo = V(r:NextNumber(-7, 7), h, 0)
	viga(pon, V(0, -6, 0), codo, 11, 9, ACACIA, S)
	viga(pon, V(0.5, -6, 0.6), codo * 0.7, 9, 12, ACACIA2, S)
	for n = 0, 3 do viga(pon, A(0, n * 1.57 + 0.4, 0) * V(0, 11, -3), A(0, n * 1.57 + 0.4, 0) * V(0, -2, -14), 5, 5, if n % 2 == 0 then ACACIA else ACACIA2) end
	-- ramas en abanico, y en cada punta una tabla de copa: plana por arriba
	for n = 0, 4 do
		local g = n * 1.257 + r:NextNumber(-0.2, 0.2)
		local d = if n % 2 == 0 then 40 else 27
		local p = V(math.sin(g) * d, alto - 5 + n % 3 * 5, math.cos(g) * d)
		viga(pon, codo - V(0, n % 2 * 6, 0), p, 4.6, 4.6, if n % 2 == 0 then ACACIA2 else ACACIA)
		local w = r:NextNumber(48, 62)
		pon(V(w, 5.5, w * 0.72), C(p) * A(0, g, 0) * C(0, 4, 0), if n % 2 == 0 then COPA else COPA2)
		pon(V(w * 0.66, 4.4, w * 0.5), C(p) * A(0, g + 0.4, 0) * C(0, 8.6, 0), if n % 2 == 0 then COPA2 else COPA3)
	end
	pon(V(62, 6, 54), C(0, alto + 9, 0) * A(0, 0.5, 0), COPA2)
	pon(V(40, 4.6, 36), C(1, alto + 14, 0) * A(0, 0.2, 0), COPA3)
end }

P.PastoSeco = { radio = 9, alto = 34, uso = "orilla: pasto alto y seco con espigas; se atraviesa", dibujar = function(pon, r)
	for n = 1, 9 do
		local giro = A(0, n * 0.7 + r:NextNumber(-0.2, 0.2), 0)
		local e = r:NextNumber(0.72, 1.1)
		local a, b, c = V(0, -0.5, -1.4), V(0, 17, -3.6) * e, V(0, 27, -9) * e
		viga(pon, giro * a, giro * b, 1.5, 0.5, if n % 3 == 0 then PAJA2 else PAJA)
		viga(pon, giro * b, giro * c, 1.1, 0.45, if n % 3 == 0 then PAJA3 else PAJA2, N)
		if n % 3 == 0 then -- espiga
			pon(V(0.6, 31 * e, 0.6), giro * C(0, 15 * e, -1) * A(0.05, 0, 0), PAJA2)
			pon(V(1.9, 6, 1.9), giro * C(0, 31 * e, -1.8) * A(0.2, 0.7, 0), PAJA3)
		end
	end
end }

P.PastoCorto = { radio = 4, alto = 6, uso = "relleno; se atraviesa y no esconde", dibujar = function(pon, r)
	for n = 1, 6 do
		local alto = r:NextNumber(3.4, 6)
		pon(V(0.7, alto, 0.35), A(0, n * 1.05 + r:NextNumber(-0.2, 0.2), 0) * C(0, 0, -0.8) * A(-r:NextNumber(0.15, 0.55), 0, 0) * C(0, alto / 2 - 0.4, 0), if n % 3 == 0 then PAJA3 elseif n % 2 == 0 then PAJA2 else PAJA, N)
	end
end }

---------------------------------------------------------------- río seco
local CANTO, CANTO2, CANTO3, MARCA = hex(0x7F837F), hex(0x969A94), hex(0xB1B2A8), hex(0x5F5B52) -- piedra lavada por el agua; MARCA = lo que quedó mojado
local PALO, PALO2, PALO3, PELADO, PELADO2 = hex(0x6A513D), hex(0x86684E), hex(0xA2805F), hex(0xC9A777), hex(0xDDC193) -- PELADO = donde royó el castor
local HUESO, HUESO2 = hex(0xD8CFB8), hex(0xBEB299)
local AGUA1, AGUA2 = hex(0x5C98A0), hex(0x86B8B8)

P.RocaRio = { radio = 9, alto = 7.6, uso = "cobertura baja: piedra redonda con la marca de hasta dónde llegaba el agua; se trepa y se ve por encima", dibujar = function(pon, r)
	local b = A(0, r:NextNumber(-0.3, 0.3), 0)
	for n = 0, 2 do
		local g = b * A(0, n * math.pi / 3, 0)
		pon(V(16, 3.2 + n * 0.1, 9.4), g * C(0, 0.4, 0), MARCA, S)
		pon(V(13.6, 2.6 + n * 0.1, 8), g * C(0, 3, 0), CANTO, S)
		pon(V(9.4, 2.4 + n * 0.1, 5.6), g * C(0.5, 5.2, 0), CANTO2, S)
	end
	pon(V(6, 1.3, 5), b * C(0.6, 6.9, 0) * A(0, 0.5, 0), CANTO3, S)
end }

P.Cantos = { radio = 8, alto = 2.4, uso = "piedras lisas del fondo del río; se atraviesan", dibujar = function(pon, r)
	for n = 1, 6 do
		local g, d, t = n * 1.05 + r:NextNumber(-0.3, 0.3), r:NextNumber(1.5, 7.5), r:NextNumber(1.8, 4)
		local b = C(math.sin(g) * d, t * 0.12, math.cos(g) * d) * A(0, r:NextNumber(0, 3), 0)
		local c = ({ CANTO, CANTO2, CANTO3 })[n % 3 + 1]
		pon(V(t * 1.3, t * 0.5, t * 0.8), b, c, N)
		pon(V(t * 0.9, t * 0.62, t * 1.05), b, c, N)
	end
end }

-- La presa: por ella se secó el río. Mira hacia -Z; el agua se quedó del otro lado
P.Presa = { radio = 66, alto = 46, uso = "SOLO orilla: presa de castor que tapa el cauce; largo 128", dibujar = function(pon, r)
	local tonos = { PALO, PALO2, PALO3, PALO2, PALO }
	local function alto(x) return 33 - (x / 64) ^ 2 * 13 + math.sin(x * 0.13) * 3 end
	for n = -5, 5 do -- lodo macizo adentro
		local x = n * 11.6
		pon(V(12.4, alto(x), 26), C(x, alto(x) / 2 - 7, 5) * A(0.16, 0, 0), if n % 2 == 0 then hex(0x6A5341) else hex(0x5E4939), S)
	end
	for fila = 0, 5 do -- troncos atravesados, uno encima de otro y cada vez más atrás
		for n = -2, 2 do
			local x = n * 24 + (fila % 2) * 11 - 5 + r:NextNumber(-3, 3)
			local y = fila * 5.1 - 1
			if y > alto(x) + 1 or math.abs(x) > 60 then continue end
			local g, l = r:NextNumber(5, 7.4), r:NextNumber(27, 36)
			local b = C(x, y, -13.5 + fila * 2.6) * A(0, r:NextNumber(-0.14, 0.14), r:NextNumber(-0.13, 0.13))
			pon(V(l, g, g * 0.7), b, tonos[(fila + n) % 5 + 1])
			pon(V(l * 0.99, g * 0.7, g), b, tonos[(fila + n) % 5 + 1])
			for s = -1, 1, 2 do -- puntas roídas: claras y en pico
				pon(V(3.4, g * 0.66, g * 0.66), b * C(s * (l / 2 + 1.2), 0, 0), PELADO)
				pon(V(2.6, g * 0.36, g * 0.36), b * C(s * (l / 2 + 3.6), 0, 0), PELADO2)
			end
		end
	end
	for n = 0, 12 do -- palos recargados en todas direcciones
		local x = -55 + n * 9.2 + r:NextNumber(-1.6, 1.6)
		local h = alto(x)
		local a, b = V(x + (if n % 2 == 0 then 1 else -1) * r:NextNumber(8, 26), -3, -19 + r:NextNumber(-3, 2)), V(x, h * 0.86, -4 + r:NextNumber(-1, 3))
		local punta = b + (b - a).Unit * r:NextNumber(3, 13)
		local g = r:NextNumber(1.8, 3.2)
		viga(pon, a, punta, g, g, tonos[n % 5 + 1])
		viga(pon, punta - (punta - a).Unit * 0.4, punta + (punta - a).Unit * 2, g * 0.6, g * 0.6, PELADO2, N)
	end
	for _, q in { { -31, -13, 24 }, { 12, -14, 27 }, { 38, -12, 19 } } do -- hilitos de agua que todavía se cuelan
		pon(V(2.6, q[3], 0.7), C(q[1], q[3] / 2 - 2, q[2] - 3.4) * A(0.32, 0, 0), AGUA2, N)
		pon(V(1.2, q[3] * 0.8, 0.7), C(q[1] + 1.7, q[3] / 2 - 3, q[2] - 3.9) * A(0.32, 0, 0), AGUA1, N)
	end
	for n, x in { -46, -20, 26, 50 } do -- matas verdes: ahí sí hay agua
		for k = 0, 3 do pon(V(1.3, 9, 0.6), C(x + k * 1.4, alto(x) + 1, 0) * A(0.2, k, (k - 1.5) * 0.24), if (n + k) % 2 == 0 then hex(0x67853B) else hex(0x83A048), N) end
	end
end }

P.PuenteTroncos = { radio = 54, alto = 20, uso = "puente de tres troncos redondos amarrados: largo 104 sobre Z, 17 de ancho. Se camina encima y se pasa por debajo", dibujar = function(pon, r)
	-- "y = 0" es la orilla de arriba
	local CORTEZA, CORTEZA2, SURCO, CUERDA = hex(0x9A6E45), hex(0x87603C), hex(0x64452D), hex(0xD8C08E)
	local CORTE, ANILLO, HOJA, HOJA2 = hex(0xE6CD9C), hex(0xB98F5C), hex(0x7C9440), hex(0x9DB050)
	-- tronco redondo (ocho lados) a lo largo de Z, con sus dos cortes claros y sus anillos
	local function tronco(b, d, largo, color, op)
		for n = 0, 3 do pon(V(d, d * 0.414, largo), b * A(0, 0, n * math.pi / 4), color, op) end
		for s = -1, 1, 2 do
			for k, q in { { 0.86, CORTE }, { 0.56, ANILLO }, { 0.34, CORTE } } do
				for n = 0, 1 do pon(V(d * q[1], d * q[1] * 0.6, 0.3), b * C(0, 0, s * (largo / 2 + k * 0.08)) * A(0, 0, n * math.pi / 2), q[2], N) end
			end
		end
	end
	for n = -1, 1 do -- los tres troncos: ninguno mide lo mismo
		local d, largo, z = ({ 5.9, 6.5, 5.7 })[n + 2], ({ 88, 94, 85 })[n + 2], ({ 1.5, -1, -1.5 })[n + 2]
		local b = C(n * 5.7, 3.9 - d / 2, z)
		tronco(b, d, largo, if n == 0 then CORTEZA2 else CORTEZA, S)
		for k = 0, 8 do -- surcos de la corteza, y pedazos donde ya se peló
			local g = (k % 3 - 1) * 0.62 + r:NextNumber(-0.1, 0.1)
			pon(V(if k % 4 == 3 then 1.5 else 0.45, 0.3, r:NextNumber(6, 13)), b * A(0, 0, g) * C(0, d / 2 - 0.02, -36 + k * 9 + r:NextNumber(-2, 2)), if k % 4 == 3 then PELADO else SURCO, N)
		end
		for s = -1, 1, 2 do -- la subida: un tronco más corto recargado en cada punta
			tronco(C(n * 5.7, 0.2, s * 47) * A(s * 0.33, 0, 0), d * 0.9, 17 + (n + s) % 2 * 2, if n == 0 then CORTEZA else CORTEZA2, S)
		end
	end
	for _, q in { { -45, -33 }, { 25, 45 } } do -- estribos: troncos apilados donde la orilla ya casi toca el puente, para que nadie se meta a ese hueco
		local s, dentro = math.sign(q[1]), if q[1] < 0 then q[2] else q[1]
		pon(V(14.6, 11, q[2] - q[1] - 1), C(0, -4.6, (q[1] + q[2]) / 2 + s * 0.5), SURCO, S)
		for k = 0, 2 do tronco(C(k % 2 * 0.6 - 0.3, -0.8 - k * 3.7, dentro + s * 1.6) * A(0, math.pi / 2, 0), 3.9, 16.6, if k % 2 == 0 then CORTEZA else CORTEZA2, S) end
	end
	for _, q in { { -1, -24 }, { 1, 9 }, { -1, 27 } } do -- muñones de rama a los lados
		local b = C(q[1] * 8.4, 1, q[2]) * A(0, q[1] * math.pi / 2, 0) * A(-0.35, 0, 0)
		tronco(b, 2.4, 3.6, CORTEZA2, N)
	end
	for _, z in { -36, -12, 12, 36 } do -- amarres de fibra, dos vueltas cada uno
		for k = -1, 1, 2 do
			pon(V(17.4, 0.5, 0.9), C(0, 4, z + k * 0.8), CUERDA, N)
			for s = -1, 1, 2 do pon(V(0.5, 4.4, 0.9), C(s * 8.8, 1.8, z + k * 0.8), CUERDA, N) end
		end
	end
	for s = -1, 1, 2 do
		for k = -1, 1, 2 do -- postes en las dos entradas: dicen de lejos "aquí se cruza". Delgados, no tapan
			local b = C(k * 10.6, 0, s * 38) * A(0, 0, -k * 0.08)
			tronco(b * C(0, 5, 0) * A(math.pi / 2, 0, 0), 3, 21, CORTEZA2, S)
			pon(V(3.4, 1.2, 3.4), b * C(0, 12.4, 0), CUERDA, N)
			for m = 0, 2 do pon(V(1.6, 0.4, 5.4), b * C(0, 13.6, 0) * A(0, m * 2.1 + k, 0) * C(0, 0, 3.2) * A(-0.5, 0, 0), if m == 1 then HOJA2 else HOJA, N) end -- retoños
			tronco(C(k * 5.6, -7, s * 17) * A(math.pi / 2, k * 0.1, 0), 2.8, 17, CORTEZA2, S) -- patas
		end
	end
end }

P.PezSeco = { radio = 25, alto = 9, uso = "esqueleto de pescado acostado en el cauce: largo 48 sobre Z; bajito, se ve entre las espinas", dibujar = function(pon, r)
	for n = 0, 8 do -- espinazo
		local z = -11 + n * 3.7
		pon(V(2.5, 2.4, 3), C(0, 1.7 - n * 0.08, z), if n % 2 == 0 then HUESO else HUESO2, S)
		pon(V(0.9, 3 - n * 0.2, 1.2), C(0, 3.8 - n * 0.12, z) * A(0.4, 0, 0), HUESO)
		if n < 7 then
			local l = 9.4 - math.abs(n - 2) * 1.2
			for s = -1, 1, 2 do -- cada espina sale, sube y se cierra
				viga(pon, V(s, 1.8, z), V(s * l * 0.72, l * 0.55, z + 1.6), 1, 1, HUESO)
				viga(pon, V(s * l * 0.72, l * 0.55, z + 1.6), V(s * l * 0.86, l * 0.95, z + 3.4), 0.8, 0.8, HUESO2)
			end
		end
	end
	-- cabeza: abierta hacia -Z
	pon(V(8, 5.6, 7), C(0, 2.6, -15.6), HUESO, S)
	pon(V(6, 6.8, 5.4), C(0, 3, -15), HUESO2, S)
	pon(V(5.6, 2, 6), C(0, 5, -20.4) * A(-0.2, 0, 0), HUESO, S)
	pon(V(5.6, 1.4, 6.4), C(0, 0.7, -20.4) * A(0.14, 0, 0), HUESO2, S)
	for s = -1, 1, 2 do
		pon(V(0.5, 2.6, 2.6), C(s * 4, 4, -16.6), hex(0x3A322B), N)
		for k = 0, 2 do pon(V(0.6, 1.2, 0.6), C(s * 2.2, 3.7, -18.4 - k * 1.7), HUESO, N) end
		viga(pon, V(0, 1.4, 21), V(0, 1.4 + (s + 1) * 4.2, 28), 1.3, 2.4, HUESO)
		viga(pon, V(0, 1.4, 21), V(s * 4.6, 2.2, 27), 1.1, 1.8, HUESO2)
	end
end }

P.PalosRoidos = { radio = 12, alto = 8, uso = "cobertura baja: montón de palos roídos por el castor; se trepa", dibujar = function(pon, r)
	-- se choca con el montón de adentro, en escalones; los palos solo se ven
	for n = 0, 2 do
		local g = A(0, n * math.pi / 3, 0)
		pon(V(15, 3.2 + n * 0.1, 8.8), g * C(0, 0.4, 0), PALO, S)
		pon(V(12, 2.6 + n * 0.1, 7), g * C(0, 3, 0), PALO, S)
		pon(V(8, 2.2 + n * 0.1, 4.8), g * C(0, 5.1, 0), PALO2, S)
	end
	for n = 0, 6 do
		local b = C(r:NextNumber(-2.5, 2.5), 2.2 + n * 0.75, r:NextNumber(-2, 2)) * A(r:NextNumber(-0.1, 0.1), n * 0.93, 0)
		local l, g = 23 - n * 1.5, 2.6 - n * 0.08
		pon(V(g, g, l), b, if n % 2 == 0 then PALO2 else PALO3)
		for s = -1, 1, 2 do pon(V(g * 0.6, g * 0.6, 2.4), b * C(0, 0, s * (l / 2 + 0.9)), if n % 3 == 0 then PELADO2 else PELADO, N) end
	end
end }

P.Alamo = { radio = 26, alto = 200, uso = "SOLO orilla: álamo; la copa empieza arriba de 55 y es angosta", dibujar = function(pon, r)
	local CORTEZA, CORTEZA2 = hex(0xA79F8C), hex(0x8B8272)
	local COPAS = { hex(0x93A348), hex(0xAEB552), hex(0xCBC05C), hex(0xDCC968) }
	local alto = r:NextNumber(150, 195)
	for n = 0, 1 do pon(V(13, 80, 9), C(0, 32, 0) * A(0, n * 1.57, 0), if n == 0 then CORTEZA else CORTEZA2, S) end
	pon(V(17, 12, 17), C(0, 1, 0) * A(0, 0.6, 0), CORTEZA2, S)
	for n = 0, 4 do pon(V(5, 1.6, 13.6), C(r:NextNumber(-3, 3), 14 + n * 10, 0), hex(0x5E574C), N) end
	for s = -1, 1, 2 do viga(pon, V(0, 52, 0), V(s * 13, 74, s * 5), 4, 4, CORTEZA2) end
	local pisos = 6
	for n = 0, pisos - 1 do -- copa en columna: más ancha abajo de la mitad
		local t = n / (pisos - 1)
		local w = 25 + 21 * math.sin((t * 0.86 + 0.14) * math.pi) - t * 7
		local h = (alto - 56) / pisos
		local b = C(r:NextNumber(-4, 4), 60 + (n + 0.5) * h, r:NextNumber(-4, 4)) * A(0, r:NextNumber(0, 1.5), 0)
		pon(V(w, h + 5, w * 0.76), b, COPAS[math.min(4, 1 + n // 2 + r:NextInteger(0, 1))])
		pon(V(w * 0.7, h + 9, w * 0.96), b * A(0, 0.3, 0), COPAS[math.min(4, 1 + n // 2)])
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
