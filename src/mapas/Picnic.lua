-- Mapa "Picnic": un mantel de cuadros tendido en el pasto de un parque, casi plano y abierto. Formato de LEEME.md.
-- El mantel va en rombo: una punta hacia cada nido y las otras dos debajo de lo grande. Así sus cuadros siguen la cuadrícula del piso y salen parejos.
-- Los dos lados son distintos a la vista (v > 0 la canasta, v < 0 la sandía) pero miden lo mismo; lo demás se repite girado.
-- El centro queda libre y bajo a propósito: un plato y nada más.
-- u = de un nido al otro (negativo = colonia 1), v = hacia los lados, en bloques desde el centro.
return function(Config, P)
	local ANCHO = 82
	local C, R2 = (ANCHO - 1) / 2, math.sqrt(2)
	local function rgb(n) return Color3.fromRGB(n // 65536, n // 256 % 256, n % 256) end
	-- cuadros claros: las dos colonias y sus marcas se distinguen encima
	local CREMA, ROSA, ROJO, FILO = rgb(0xF8F0DE), rgb(0xEBB3A6), rgb(0xD67C70), rgb(0xFFF8EA)
	local PASTO, CLARO, TIERRA, TIERRA2 = rgb(0x83B552), rgb(0x95C25E), rgb(0xA57E5C), rgb(0x997352)
	local function suave(x, a, b)
		local t = math.clamp((x - a) / (b - a), 0, 1)
		return t * t * (3 - 2 * t)
	end
	local function ruido(u, v, f, s) return math.noise(u * f, v * f, s) + math.noise(-u * f, -v * f, s) end
	local MEDIO = 21 -- medio lado del mantel: diez cuadros de cuatro bloques y uno de orilla
	-- distancia a la tierra regada frente a cada nido: negativa encima de ella
	local function monton(u, v) return math.sqrt((math.abs(u) - 30.5) ^ 2 + v * v) - 10.4 - ruido(u, v, 0.35, 4.4) * 1.3 end
	-- cuánto falta para salirse del mantel, en bloques. Junto a los nidos lo tapa la tierra que han sacado
	local function mantel(u, v)
		local tela = MEDIO - math.max(math.abs(u + v), math.abs(u - v)) / R2
		return math.min(tela, monton(u, v))
	end
	local function altura(i, k)
		local u, v = (i + k - 2 * C) / R2, (i - k) / R2
		if mantel(u, v) > 0 then return 0 end
		return math.clamp(ruido(u, v, 0.12, 6.3) * 0.7, 0, 0.6) * suave(-mantel(u, v), 0.8, 3)
	end
	-- la orilla: en la tela, un pliegue; en el pasto, un bordo y otro más alto atrás. Frente a lo grande baja para que se vea.
	-- Atrás de los nidos sigue siendo loma: abajo están sus cámaras
	local function orilla(u, v, fuera, h)
		if fuera < -1.5 then return h end
		local nido = suave(math.abs(u), 23, 28) * (1 - suave(math.abs(v), 17, 21))
		local pie = 0.35 + 0.65 * suave(math.abs(u), 8, 12)
		local bordo = math.clamp(1.4 + ruido(u, v, 0.17, 3.9), 0.8, 2) * pie
		local segundo = (3.2 + ruido(u, v, 0.13, 6.1) * 0.9) * suave(math.abs(u), 10, 14) * suave(fuera, 2.6, 4.6)
		local plano = 0.4
		local alto = math.max(bordo + (plano - bordo) * suave(fuera, 2, 3.2) * 0.7, segundo + (plano - segundo) * suave(fuera, 6.5, 10))
		alto += (5.5 - alto) * nido
		return math.max(h * (1 - suave(fuera, -1.5, 1)), alto * suave(fuera, -1.5, 1.2))
	end
	local function tonoSuelo(u, v)
		local m = mantel(u, v)
		if m > 0 then
			-- los cuadros van con la cuadrícula del piso: así se arma con menos piezas
			local x, z = (u + v) / R2, (u - v) / R2
			if math.max(math.abs(x), math.abs(z)) > MEDIO - 1 then return FILO end
			local a, b = (x + 20) // 4 % 2, (z + 20) // 4 % 2
			return if a + b == 2 then ROJO elseif a + b == 1 then ROSA else CREMA
		end
		-- la tierra sacada solo se riega hacia el mapa; la loma del nido conserva sus propios tonos
		if math.abs(u) < 26 and monton(u, v) < 0 then return if ruido(u, v, 0.4, 2.7) > 0.05 then TIERRA else TIERRA2 end
		return if ruido(u, v, 0.13, 8.4) > 0.1 then CLARO else PASTO
	end
	local function entrada(u, v, du, dv, extra)
		local a, b = P(u, v), P(u + du, v + dv)
		extra[1], extra[2], extra[3], extra[4] = a[1], a[2], b[1] - a[1], b[2] - a[2]
		return extra
	end
	-- de día, sol limpio de parque
	local D, N = Config.CIELO.deDia, Config.CIELO.deNoche
	D.lejos, D.aire, D.fondo, D.tinte = rgb(0xB4D2D6), rgb(0xDDEBDC), rgb(0xBCD6B4), rgb(0xFFFBEE)
	N.aire, N.fondo = rgb(0x5E7690), rgb(0x46607A)
	return {
		ANCHO = ANCHO, NIDO = { 0, 0 },
		tonoSuelo = tonoSuelo, altura = altura, orilla = orilla, FONDO = false,
		-- ni en la tela ni encima del sándwich
		limpio = function(u, v)
			local s = if u < 0 then 1 else -1
			return mantel(u, v) > -0.6 or math.sqrt((u * s + 15.5) ^ 2 + (v * s + 16.4) ^ 2) < 4.2
		end,
		libre = function(u, v) return mantel(u, v) < -1.2 end,
		CONTORNO = {
			{ -38.2, 0 }, { -37, 5 }, { -33.8, 9.6 }, { -29, 13 }, { -24.5, 17 }, { -18.5, 20.4 }, { -11.5, 21.8 }, { -4, 21.4 },
			{ 4, 21.4 }, { 11.5, 21.8 }, { 18.5, 20.4 }, { 24.5, 17 }, { 29, 13 }, { 33.8, 9.6 }, { 37, 5 },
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
		PULGONES = { P(-22, 13.5, 0), P(-10.8, 20, 0), P(10.8, 20, 0), P(-22.5, -9.5, 0), P(-22, -14.6, 0) },
		PULGON_TRONCO = P(0, 0, 0),
		ESCARABAJOS = { P(-14.5, 14.5, 0) },
		ACORAZADOS = { P(-6.6, 18, 0) },
		PASOS = {
			{ P(-13, -2), P(-4, 0), P(4, 0), P(13, 2), peso = 4 },
			{ P(-17.5, 9), P(-10, 13), P(-3.6, 13.2), P(3.4, 13.2), P(6, 12.8), P(18, 9), peso = 2 },
			{ P(-18, -9), P(-6, -12.8), P(-3.4, -13.2), P(3.6, -13.2), P(10, -13), P(17.5, -9), peso = 2 },
		},
		LIBRES = { { 0, 0, 10 }, { -15.5, -16.4, 4.5 } },
		MUERTAS = { { 8, 4, "Oecophylla", 40 }, { -7, -2.5, "Solenopsis", 200 }, { 15, -13, "Pheidole", 110 } }, -- { u, v, especie, giro }
		APARTADOS = { { 0, 29, 12 }, { 0, -29, 12 }, { -18.5, 25.5, 4 } }, -- { u, v, radio }: ahí no nace nada, son de lo grande
		-- la orilla: pasto alto y margaritas, todo afuera de la pared invisible
		BORDE = { { "Margarita", 11, 4.5, 9, 3.4 }, { "Briznas", 46, 2.4, 10, 1.7 } },
		RELLENO = { FlorChica = 16, Hierba = 16 },
		-- los flecos del mantel, tirados en el pasto
		macizos = function(dentro)
			local lista, B = {}, Config.BLOQUE
			for n = -MEDIO, MEDIO - 1 do
				for lado = 0, 3 do
					local g = CFrame.Angles(0, lado * math.pi / 2, 0)
					local p = g * CFrame.new((n + 0.5) * B, 0.15, -MEDIO * B - 1.9)
					local u, v = (p.X + p.Z) / R2 / B, (p.X - p.Z) / R2 / B
					if dentro(u, v) > 1.6 and monton(u, v) > 0.4 then
						table.insert(lista, { Vector3.new(1.5, 0.4, 4), p * CFrame.Angles(0, n % 3 * 0.12 - 0.12, 0), if n % 2 == 0 then FILO else ROSA, false, 0, false })
					end
				end
			end
			-- la entrada a la cueva: el mantel se levanta sobre la bajada, como carpita, con la orilla doblada hacia atrás.
			-- s = studs desde el fondo de la bajada hacia afuera; l = hacia los lados
			local function mundo(u, v) return Vector3.new((u + v) / R2 * B, 0, (u - v) / R2 * B) end
			local a, b = mundo(-2, -6.9), mundo(-12.6, -8)
			local frente = (b - a).Unit
			local lado = Vector3.new(-frente.Z, 0, frente.X)
			local INICIO, BOCA, MITAD = 20, 56, 17
			local function punto(s, l)
				local t = suave(s, INICIO, BOCA)
				local pie = 6.1 - 3 * suave(s, 46, BOCA) -- donde toca el suelo
				local y = pie + (6.4 + 3 * t - pie) * (1 - (math.abs(l) / MITAD) ^ 3)
				return a + frente * s + lado * l + Vector3.new(0, y, 0)
			end
			local function poner(tam, marco, color, choca)
				for n = 0, 1 do table.insert(lista, { tam, CFrame.Angles(0, n * math.pi, 0) * marco, color, choca, 0, choca }) end
			end
			-- el mismo color que la tela del piso (Mundo la aclara igual)
			local function tela(c) return Color3.new(c.R, c.G * 0.88 + c.G ^ 4 * 0.12, c.B * 0.94) end
			local function cuadro(p)
				local x, z = (p.X / B + 20) // 4 % 2, (p.Z / B + 20) // 4 % 2
				return tela(if x + z == 2 then ROJO elseif x + z == 1 then ROSA else CREMA)
			end
			local function pano(s0, s1, l0, l1, sube, color)
				local arriba = Vector3.new(0, sube, 0)
				local p00, p10, p01, p11 = punto(s0, l0) + arriba, punto(s1, l0) + arriba, punto(s0, l1) + arriba, punto(s1, l1) + arriba
				local centro = (p00 + p10 + p01 + p11) / 4
				local largo, ancho = (p10 + p11 - p00 - p01) / 2, (p01 + p11 - p00 - p10) / 2
				local marco = CFrame.lookAt(centro, centro + largo)
				local giro = math.asin(math.clamp(ancho.Unit.Y, -1, 1))
				if marco.RightVector:Dot(ancho) < 0 then giro = -giro end
				poner(Vector3.new(ancho.Magnitude + 0.5, 0.7, largo.Magnitude + 0.5), marco * CFrame.Angles(0, 0, giro), color or cuadro(centro), true)
			end
			local largos, anchos = 9, 10
			for i = 0, largos - 1 do
				local s0, s1 = INICIO + (BOCA - INICIO) * i / largos, INICIO + (BOCA - INICIO) * (i + 1) / largos
				for j = 0, anchos - 1 do
					pano(s0, s1, -MITAD + 2 * MITAD * j / anchos, -MITAD + 2 * MITAD * (j + 1) / anchos, 0)
				end
			end
			-- la orilla doblada (se ve el revés, liso) y sus flecos colgando
			for j = 0, anchos - 1 do
				local l0, l1 = -MITAD + 2 * MITAD * j / anchos, -MITAD + 2 * MITAD * (j + 1) / anchos
				pano(BOCA - 6, BOCA + 0.5, l0, l1, 0.9, tela(FILO))
				for n = 0, 1 do
					local q = punto(BOCA + 0.7, l0 + (l1 - l0) * (n + 0.5) / 2)
					local alto = 2 + (j + n) % 3 * 0.5
					poner(Vector3.new(0.7, alto, 0.5), CFrame.lookAt(q, q + frente) * CFrame.new(0, 0.3 - alto / 2, 0), if (j + n) % 2 == 0 then FILO else ROSA, false)
				end
			end
			-- telaraña en las dos esquinas de la boca
			for signo = -1, 1, 2 do
				local q = punto(BOCA - 1, signo * 10.5) - Vector3.new(0, 0.5, 0)
				for n, fin in { { 15.5, 4, 1 }, { 15, -1, -2 }, { 12.5, -4, 0 } } do
					local r = a + frente * (BOCA - 2 + fin[3]) + lado * signo * fin[1] + Vector3.new(0, fin[2], 0)
					poner(Vector3.new(0.18, 0.18, (r - q).Magnitude), CFrame.lookAt((q + r) / 2, r), Color3.fromRGB(235, 236, 232), false)
				end
				for n = 1, 2 do
					local y = Vector3.new(0, -2.6 * n, 0)
					local m, r = q:Lerp(a + frente * (BOCA - 2) + lado * signo * 15 + Vector3.new(0, -1, 0), 0.35 * n), q:Lerp(a + frente * (BOCA - 2) + lado * signo * 12.5 + Vector3.new(0, -4, 0), 0.35 * n)
					poner(Vector3.new(0.15, 0.15, (r - m).Magnitude), CFrame.lookAt((m + r) / 2, r), Color3.fromRGB(235, 236, 232), false)
				end
			end
			return lista
		end,
		-- { pieza, u, v, giro en grados, tamaño, semilla }
		BOSQUE = {
			{ "Plato", 0, 0, 0, 1, 1, solo = true },
			-- los dos medios túneles: mismo largo, mismo ancho y a la misma distancia de los dos nidos
			{ "Sandia", 0, 13.4, 45, 1, 1, solo = true }, { "QuesoTunel", 0, -13.4, 45, 1, 1, solo = true },
			-- lo grande de cada lado, afuera de la pared
			{ "Canasta", 0, 29, 135, 1, 1, solo = true }, { "SandiaGrande", 0, -27.6, -45, 1, 1, solo = true },
			{ "Manzana", -18.5, 25.5, 160, 1.1, 1 },
			{ "Sandwich", -15.5, -16.4, 135, 0.9, 1 },
			{ "Queso", -9, 5.4, 20, 1, 1 }, { "Uvas", -16.8, 5.2, 0, 1, 2 },
		},
	}
end
