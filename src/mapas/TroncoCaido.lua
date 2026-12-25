-- Mapa "Tronco caído": un ocho alrededor de un tronco que se partió en dos. El quiebre es la plaza del centro.
-- Formato: LEEME.md. u = de un nido al otro, v = hacia los lados, en bloques desde el centro.
-- Todo se escribe para la colonia 1 y se repite girado 180 grados.
-- Aparte del formato común trae "macizos()": los cubos del tronco, las raíces y la hoja, en studs desde el centro
-- del mapa y ya con sus dos mitades. Cada renglón es { tamaño, CFrame, Color3, choca }.
return function(Config, P)
	local B, R2 = Config.BLOQUE, math.sqrt(2)
	local ANCHO = 82
	local C = (ANCHO - 1) / 2

	local TRONCO = { a = { -15.2, 0.9 }, b = { -4.9, -1.3 }, medio = 4.3, alto = 2.6 } -- puntas, mitad del ancho y altura libre
	local BANDAS = { { 0.03, 0.17 }, { 0.41, 0.58 }, { 0.82, 0.95 } } -- tramos con techo; lo demás va abierto al cielo
	local PUERTAS = { { 0.21, 0.37, -1 }, { 0.21, 0.37, 1 }, { 0.62, 0.78, 1 } } -- { de, a, lado }
	local RAICES = { { -24, -3.5 }, { -20, -9.3 }, { -14.5, -13 }, { -7, -12 }, { 0, -7.6 } }
	local HOJA = { { -24, 4 }, { -20, 9.5 }, { -14.5, 12.9 }, { -7, 11.9 }, { 0, 7.6 } }
	local VEREDA = { { -22, 1.6 }, { -15.5, 6.6 }, { -5, 4.6 }, { 0, 0 } }
	local HOJA_A, HOJA_B = { -17.6, 12.5 }, { -8.4, 12.7 } -- extremos de la hoja enrollada
	-- { u, v, radio, alto }
	local LOMAS = { { -20, -19.5, 3.4, 1.1 }, { -27.5, 13, 3.2, 1.1 }, { -5, -18, 2.2, 0.8 }, { -20, 20.5, 3, 1.1 }, { -28, -13, 3.2, 1.1 }, { -11, -23, 2.8, 1.1 }, { -6, 19.5, 2.4, 0.9 } }

	local function suave(x, a, b)
		local t = math.clamp((x - a) / (b - a), 0, 1)
		return t * t * (3 - 2 * t)
	end
	local function alTramo(u, v, a, b)
		local x, z = b[1] - a[1], b[2] - a[2]
		local t = math.clamp(((u - a[1]) * x + (v - a[2]) * z) / (x * x + z * z), 0, 1)
		return math.sqrt((u - a[1] - x * t) ^ 2 + (v - a[2] - z * t) ^ 2)
	end
	local function alCamino(u, v, puntos)
		local d = math.huge
		for n = 1, #puntos - 1 do d = math.min(d, alTramo(u, v, puntos[n], puntos[n + 1])) end
		return d
	end
	-- qué tan lejos está del camino más cercano, para emparejar el piso
	local function lejos(u, v)
		local d = math.sqrt(u * u + v * v) - 5
		for s = 1, -1, -2 do
			local a, b = u * s, v * s
			d = math.min(d, alCamino(a, b, RAICES), alCamino(a, b, HOJA), alCamino(a, b, VEREDA), alTramo(a, b, TRONCO.a, TRONCO.b) - 3)
		end
		return d
	end
	local function altura(i, k)
		local u, v = (i + k - 2 * C) / R2, (i - k) / R2
		local h = math.max(0, 0.25 + (math.noise(u * 0.13, v * 0.13, 7) + math.noise(-u * 0.13, -v * 0.13, 7)) * 0.4)
		for _, l in LOMAS do
			for s = 1, -1, -2 do
				h = math.max(h, l[4] * 1.15 * math.exp(-((u * s - l[1]) ^ 2 + (v * s - l[2]) ^ 2) / l[3] ^ 2))
			end
		end
		return h * suave(lejos(u, v), 1.5, 4)
	end

	---------------------------------------------------------------- tronco, raíces y hoja
	local function macizos()
		local lista, azar = {}, Random.new(19)
		local function hex(n) return Color3.fromRGB(n // 65536, n // 256 % 256, n % 256) end
		local CORTEZA = { hex(0x6E5138), hex(0x5F452F), hex(0x7A5C41) }
		local MADERA = { hex(0xB79268), hex(0xA98459), hex(0xC4A076) }
		local RAIZ, RAIZ2, MUSGO = hex(0x6A4C33), hex(0x5B412C), hex(0x587C3A)
		local SECA = { hex(0xB09A55), hex(0xA38C4A), hex(0xBAA562) }
		local vuelta = CFrame.Angles(0, math.pi, 0)
		local function pon(tam, marco, color, choca)
			table.insert(lista, { tam, marco, color, choca })
			table.insert(lista, { tam, vuelta * marco, color, choca })
		end
		local function en(u, v, y) return Vector3.new((u + v) / R2 * B, y, (u - v) / R2 * B) end
		local function piso(u, v) return altura(C + (u + v) / R2, C + (u - v) / R2) * B end
		local function viga(a, b, grueso, color, choca)
			local l = (b - a).Magnitude
			pon(Vector3.new(grueso, grueso, l + grueso * 0.4), CFrame.lookAt(a, b) * CFrame.new(0, 0, -l / 2), color, choca)
		end

		-- TRONCO: dos paredes bajas y tres arcos. "ang" va de un lado (-) al otro (+); 0 es arriba
		local a, b = en(TRONCO.a[1], TRONCO.a[2], 0), en(TRONCO.b[1], TRONCO.b[2], 0)
		local largo = (b - a).Magnitude
		local eje = CFrame.lookAt(a, b)
		local W, H = TRONCO.medio * B - 1.6, (TRONCO.alto * B + 1.6) * 0.86
		local cortes = { 0, 1 }
		for _, t in BANDAS do table.insert(cortes, t[1]) table.insert(cortes, t[2]) end
		for _, t in PUERTAS do table.insert(cortes, t[1]) table.insert(cortes, t[2]) end
		table.sort(cortes)
		local PARTES = 14
		for q = 0, PARTES - 1 do
			local ang = -math.pi / 2 - 0.25 + (math.pi + 0.5) * (q + 0.5) / PARTES
			local techo, lado = math.abs(ang) < 0.8, if ang < 0 then -1 else 1
			-- junta los tramos seguidos en una sola tabla larga: menos piezas
			local inicio
			for n = 1, #cortes do
				local p = cortes[n]
				local m = if n < #cortes then (p + cortes[n + 1]) / 2 else 2
				local lleno = m < 1
				if techo then
					lleno = false
					for _, t in BANDAS do if m > t[1] and m < t[2] then lleno = true end end
				else
					for _, t in PUERTAS do if m > t[1] and m < t[2] and t[3] == lado then lleno = false end end
				end
				if lleno and not inicio then inicio = p end
				if not lleno and inicio then
					-- las puntas del tronco quedan astilladas
					local s0, s1 = inicio * largo, p * largo
					if inicio == 0 then s0 -= azar:NextNumber(0, 3) end
					if p == 1 then s1 += azar:NextNumber(0, 5) end
					if s1 - s0 > 0.5 then
						local giro = math.atan2(math.sin(ang) * H, math.cos(ang) * W)
						-- "lado" 1 mira hacia +v, que visto a lo largo del tronco es la izquierda
						local marco = eje * CFrame.new(-math.sin(ang) * W, math.cos(ang) * H + 2.2, -(s0 + s1) / 2) * CFrame.Angles(0, 0, giro)
						local musgo = math.cos(ang) > 0.5 and azar:NextNumber() < 0.65
						-- un poco disparejas, para que dos caras no queden en el mismo plano
						local grueso = 2.7 + azar:NextNumber(0, 0.6)
						pon(Vector3.new(6.7, grueso, s1 - s0 - q % 3 * 0.24), marco, if musgo then MUSGO else CORTEZA[q % 3 + 1], true)
						pon(Vector3.new(6.3, 1.1, s1 - s0 - 0.9 - q % 3 * 0.24), marco * CFrame.new(0, -1.8, 0), MADERA[q % 3 + 1], false)
					end
					inicio = nil
				end
			end
		end
		-- rama caída: por ahí se sube al lomo, del lado de las raíces
		local arriba = eje * Vector3.new(12, H + 1.6, -0.5 * largo) -- alcanza a pasar por encima de la curva del tronco
		local abajo = eje * Vector3.new(TRONCO.medio * B + 22, -1.2, -0.5 * largo + 20) -- el pie queda libre de las patas de las raíces
		do
			local marco, l = CFrame.lookAt(abajo, arriba), (arriba - abajo).Magnitude
			pon(Vector3.new(10, 3, l + 2), marco * CFrame.new(0, -0.6, -l / 2), CORTEZA[1], true)
			for n = 1, 7 do pon(Vector3.new(9.4, 0.8, 1), marco * CFrame.new(0, 1.1, -l * n / 8), MUSGO, false) end
		end

		-- RAÍCES: arcos por encima del paso. Chocan completos
		local tramos, total = {}, 0
		for n = 1, #RAICES - 1 do
			local p, q = RAICES[n], RAICES[n + 1]
			local l = math.sqrt((q[1] - p[1]) ^ 2 + (q[2] - p[2]) ^ 2)
			tramos[n] = l
			total += l
		end
		local antes = {}
		for j = 0, 5 do
			local d, n = (0.3 + 0.08 * j) * total, 1
			while d > tramos[n] do d -= tramos[n] n += 1 end
			local p, q = RAICES[n], RAICES[n + 1]
			local du, dv = (q[1] - p[1]) / tramos[n], (q[2] - p[2]) / tramos[n]
			local u, v = p[1] + du * d, p[2] + dv * d
			local nu, nv = dv, -du -- hacia la orilla
			if nv > 0 then nu, nv = -nu, -nv end
			local alto, ant = 15.5 + j % 2 * 2, nil
			for m = 0, 8 do
				local t = math.pi * m / 8
				local pu, pv = u + nu * math.cos(t) * 4.3, v + nv * math.cos(t) * 4.3
				local punto = en(pu, pv, math.sin(t) * alto - 1.5 + (if m % 8 == 0 then piso(pu, pv) else 0))
				if ant then viga(ant, punto, 3.8 - m * 0.15, if j % 2 == 0 then RAIZ else RAIZ2, true) end
				ant = punto
			end
			-- y sigue pegada al piso hasta la orilla, hacia su árbol
			local u0, v0 = u + nu * 4.3, v + nv * 4.3
			local p0 = en(u0, v0, piso(u0, v0))
			for m = 1, 4 do
				local pu, pv = u0 + (-15.5 - u0) * m / 4 * 0.55, v0 + (-30 - v0) * m / 4 * 0.9
				local p1 = en(pu, pv, piso(pu, pv) + 1 + m * 0.9)
				viga(p0, p1, 3.6 + m, RAIZ, true)
				p0 = p1
			end
			for x, off in { -1.6, 1.4 } do -- raicitas que unen un arco con otro
				local c = en(u + dv * off, v - du * off, 14.5 + j % 2 * 1.5)
				if antes[x] then viga(antes[x], c, 1.5, RAIZ2, true) end
				antes[x] = c
			end
		end

		-- HOJA ENROLLADA: cubre el lado de la orilla y el techo; hacia el tronco queda abierta
		local h0, h1 = en(HOJA_A[1], HOJA_A[2], 0), en(HOJA_B[1], HOJA_B[2], 0)
		local hoja, l = CFrame.lookAt(h0, h1), (h1 - h0).Magnitude
		for q = 0, 11 do
			local ang = 1.75 - q * 0.26 -- + = hacia la orilla (+v)
			local corto = math.abs(q - 5) * 1.1
			local giro = math.atan2(math.sin(ang) * 15, math.cos(ang) * 24.6)
			local y = math.cos(ang) * 15 + 1.2
			for t = 0, 1 do
				local s = (l - corto * 2) / 2
				pon(Vector3.new(6.9, (if q == 6 then 1.5 else 0.9) + q % 2 * 0.12, s), hoja * CFrame.new(-math.sin(ang) * 24.6, y, -(corto + s * (t + 0.5))) * CFrame.Angles(0, 0, giro), SECA[(q + t) % 3 + 1], true)
			end
		end
		return lista
	end

	local function solo(p)
		p.solo = true
		return p
	end
	-- lista de { u, v } a puntos del mapa
	local function puntos(l, capa)
		local r = {}
		for n, p in l do r[n] = P(p[1], p[2], capa) end
		return r
	end
	-- ruta que cruza de colonia 1 a colonia 2: "ida" y luego "regreso" girada y al revés
	local function cruce(ida, regreso, peso)
		local r = { peso = peso }
		for _, p in ida do table.insert(r, P(p[1], p[2])) end
		for n = #regreso, 1, -1 do
			local p = regreso[n]
			if p[1] ~= 0 or p[2] ~= ida[#ida][2] * -1 then table.insert(r, P(-p[1], -p[2])) end
		end
		return r
	end
	local EN_TRONCO = { { -17, 1.1 }, TRONCO.a, TRONCO.b }
	local POR_RAICES = { RAICES[2], RAICES[3], RAICES[4], RAICES[5] } -- sin el primero, que cae en la loma del nido
	local pasto = {}
	for _, p in { { -24.5, -14.5 }, { -4.4, 17 } } do
		local q = P(p[1], p[2])
		table.insert(pasto, { "PastoAlto", q[1], q[2], 0 })
	end

	return {
		ANCHO = ANCHO,
		NIDO = { 0, 0 },
		-- la orilla: primero el lado +v y luego sigue girada
		CONTORNO = { { -40, 0 }, { -37, 11 }, { -32, 19 }, { -26, 25 }, { -20, 28.5 }, { -15, 29 }, { -10, 26.5 }, { -5, 22 }, { 0, 19.5 }, { 5, 22 }, { 10, 26.5 }, { 15, 29 }, { 20, 28.5 }, { 26, 25 }, { 32, 19 }, { 37, 11 } },
		altura = altura,
		macizos = macizos,
		CAMINOS = {
			{ puntos = RAICES, medio = 1.7 }, { puntos = HOJA, medio = 1.7 }, { puntos = VEREDA, medio = 1.9 },
			{ puntos = { { -26, 0.35 }, TRONCO.a, TRONCO.b, { 0, 0 } }, medio = 3.2 },
			{ puntos = { { -7, -12 }, { 0, 0 } }, medio = 1.4 }, { puntos = { { -7, 11.9 }, { 0, 0 } }, medio = 1.4 },
		},
		TIERRA_NIDO = { Color3.fromHex("744A32"), Color3.fromHex("86603E") }, -- la tierra del hormiguero por dentro: pared y piso
		CUEVA = { -- Por dentro de un tronco enterrado: un tubo derecho. Por fuera corren galerías de escarabajo que le dan la vuelta
			estilo = "madera",
			galerias = { { { -11.4, -3.27 }, { 0, 0 }, radio = 4, alto = 4.4 }, { { -2.4, -6.4 }, { -1.2, -2.6 }, radio = 2.6 }, { { -1, -7 }, { 5.4, -6.6 }, { 10.4, -3.4 }, { 11, 1.6 }, radio = 2.3, alto = 3.2 } },
			pared = Color3.fromRGB(106, 74, 49), piso = Color3.fromRGB(123, 90, 60),
		},
		RAMPA_CUEVA = { a = P(-3, -5.8, 6), b = P(-12.8, -7.6, 0), medio = 2, alto = 3.8, hondo = 3, loma = 1.9 }, -- loma baja: no tapa el centro
		TUNELES_MAPA = { { P(-5, 5, 4.8), P(-14, 9.5, 4.8), P(-29.7, 10, 4.8), P(-35.2, 8.6, 4.8), radio = 1.5 } }, -- el secreto de la araña a la despensa
		TIERRA_TUNEL = { camino = { P(-9.7, 7.3), P(-14, 9.5), P(-29.7, 10), P(-34.1, 8.9) }, estrecho = P(-31.2, 9.9), sale = P(-35.2, 8.6) },
		VEREDAS = { { P(-19, -9.8), P(-13.8, -7.8), cueva = true } },
		ENTRADAS = { (function()
			local q, w = P(-12.5, -7.6), P(-2.7, -5.8)
			return { q[1], q[2], w[1] - q[1], w[2] - q[2], cueva = true, ancho = 15, tam = 0.55 } -- más juntos: a 25 chocan con el tronco
		end)() },
		PLANOS = { P(-21, 0.6, 4), P(-14, -7.8, 3) },
		MUERTAS = { { 0, 3.5, "Paraponera", 40 }, { -20, -3, "Solenopsis", 200 }, { 20, 3, "Atta", 110 }, { -15, 6, "Pheidole", 300 }, { 4, -13, "Oecophylla", 15 } }, -- { u, v, especie, giro }
		PIEZAS = pasto,
		PULGONES = { P(-20, -14.2, 0), P(-23, 14.5, 0), P(-11, 18.4, 0), P(-31.5, -8, 0), P(-9, -17, 0), P(-31, 10, 0) },
		PULGON_TRONCO = P(-10, 0, 0),
		ESCARABAJOS = { P(-12.8, 12.7, 0) }, -- uno bajo cada hoja
		ACORAZADOS = { P(-14.5, -13.5, 0) }, -- a un lado, lejos del tronco
		LUCES_NEUTRALES = { P(-9.6, -1, 5), P(3.6, -7.9, 5) },
		FRENTE_NIDO = P(-21, 0.6),
		-- las bots se reparten para que nadie tape el centro
		PASOS = {
			cruce(EN_TRONCO, EN_TRONCO, 2),
			cruce({ VEREDA[1], VEREDA[2], VEREDA[3], { 0, 0 } }, { VEREDA[1], VEREDA[2], VEREDA[3] }, 3),
			cruce(POR_RAICES, HOJA, 1),
			cruce(HOJA, POR_RAICES, 1),
		},
		-- sin plantas: tronco, vereda, raíces, hoja y plaza
		LIBRES = { { 0, 0, 10 }, { -10, 0, 9 }, { -14, 6, 5 }, { -22, 0, 7 }, { -13, -12, 6 }, { -13, 12.6, 6 }, { -20, 9.5, 4 }, { -20, -9.3, 4 } },
	}
end
