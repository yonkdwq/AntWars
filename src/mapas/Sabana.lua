-- Mapa "Sabana": pasto seco casi plano. En medio, tierra cuarteada y el camino de las termitas. Formato de LEEME.md.
-- Los dos lados son distintos a la vista: de un lado (v > 0) el termitero enorme, del que salen las termitas; del otro, un tronco seco y rocas.
-- Aquí NO se repite girado lo de los lados: va una sola vez, y reflejado en u. Así cada lado queda a la misma distancia de los dos nidos.
-- u = de un nido al otro (negativo = colonia 1), v = hacia los lados, en bloques desde el centro.
return function(Config, P)
	local ANCHO = 82
	local C, R2 = (ANCHO - 1) / 2, math.sqrt(2)
	local function rgb(n) return Color3.fromRGB(n // 65536, n // 256 % 256, n % 256) end
	-- paja clara donde se pelea, para que las hormigas se distingan; tierra rojiza junto al termitero
	local PAJA, CLARA, VERDE, PISADA = rgb(0xBCA665), rgb(0xCDB97B), rgb(0xA0994F), rgb(0xBE9A6C)
	local BARRO, BARRO2 = rgb(0xA97C60), rgb(0xB58E6C)
	local COSTRA, COSTRA2, GRIETA = rgb(0xCDB187), rgb(0xBE9E74), rgb(0x8C6B4E)
	local function suave(x, a, b)
		local t = math.clamp((x - a) / (b - a), 0, 1)
		return t * t * (3 - 2 * t)
	end
	-- igual para las dos colonias: reflejado en u, no girado
	local function ruido(u, v, f, s) return math.noise(u * f, v * f, s) + math.noise(-u * f, v * f, s) end
	-- por donde marchan las termitas a media partida: del termitero al tronco, casi derecho, primero se abre a un lado y luego al otro
	local function senda(v) return if v < 19 and v > -11 then 2.5 * math.sin((v - 4) / 15 * math.pi) else 0 end
	-- detrás del tronco, el hoyo por donde se van. La pared invisible queda antes: ellas pasan, las demás no
	local HOYO = -27
	-- 1 en medio de lo cuarteado, 0 en su orilla, negativo afuera
	local function seco(u, v) return 1 - math.sqrt((u / 9) ^ 2 + (v / 6.6) ^ 2) - ruido(u, v, 0.3, 7.7) * 0.12 end
	local function altura(i, k)
		local u, v = (i + k - 2 * C) / R2, (i - k) / R2
		local h = math.clamp(0.2 + ruido(u, v, 0.1, 5.3) * 0.8, 0, 0.9)
		h *= suave(math.abs(v), 3.5, 7.5) * suave(math.sqrt(u * u + v * v), 7, 11)
		h *= suave(math.abs(u - senda(v)), 2.4, 5) -- su camino va parejo
		return h * suave(math.sqrt((u / 1.5) ^ 2 + (v - 21) ^ 2), 5, 9) -- parejo frente a las bocas del termitero
	end
	-- la orilla: un bordo bajo y, atrasito, otro un poco más alto, para que se entienda que por ahí no se pasa sin perder la llanura.
	-- Atrás de los nidos sigue siendo loma: abajo están sus cámaras. Junto al termitero no hay bordo, para que se le vean las bocas
	local function orilla(u, v, fuera, h)
		if fuera < -1.5 then return h end
		local nido = suave(math.abs(u), 23, 28) * (1 - suave(math.abs(v), 17, 21))
		local pie = if v > 0 then suave(math.abs(u), 8, 12) else 1
		local bordo = math.clamp(1.4 + ruido(u, v, 0.17, 3.9) * 1.2, 0.7, 2.1) * pie
		local segundo = (3.6 + ruido(u, v, 0.13, 6.1) * 0.9) * pie * suave(fuera, 2.6, 4.6)
		local plano = 0.45 * pie
		local alto = math.max(bordo + (plano - bordo) * suave(fuera, 2.2, 3.4) * 0.5, segundo + (plano - segundo) * suave(fuera, 6.5, 10))
		alto += (5.5 - alto) * nido
		if v < 0 then alto *= suave(math.abs(u), 2, 4.5) + (1 - suave(math.abs(u), 2, 4.5)) * suave(-v, 28, 31) end -- el paso a su hoyo
		return math.max(h * (1 - suave(fuera, -1.5, 1)), alto * suave(fuera, -1.5, 1.2))
	end
	local function tonoSuelo(u, v)
		local n = ruido(u, v, 0.12, 8.4)
		if v < 22 and v > HOYO - 1 and math.abs(u - senda(v)) < 1.5 then return BARRO end -- la tierra roja que han ido regando
		if seco(u, v) > 0 then return GRIETA end
		-- lo que las termitas han sacado y regado
		local t = math.sqrt((u / 1.35) ^ 2 + (v - 24) ^ 2) + n * 2
		if t < 8.4 then return BARRO elseif t < 10.4 then return BARRO2 end
		if math.abs(v + 1.2 * math.sin(math.abs(u) * 0.2)) < 2.4 + n and math.abs(u) < 27 then return PISADA end
		return if n > 0.42 then VERDE elseif n < -0.3 then CLARA else PAJA
	end
	-- "dos" pone lo mismo de los dos lados de u; el lado de v sí se queda
	local BOSQUE = {}
	local function dos(pieza, u, v, giro, tam, semilla)
		table.insert(BOSQUE, { pieza, u, v, giro, tam, semilla, solo = true })
		table.insert(BOSQUE, { pieza, -u, v, -90 - giro, tam, semilla, solo = true })
	end
	local function una(pieza, u, v, giro, tam, semilla, y) table.insert(BOSQUE, { pieza, u, v, giro, tam, semilla, solo = true, y = y }) end
	-- centro: pasto seco alrededor de lo cuarteado. Todo se atraviesa y queda abajo de la vista; en el camino de las termitas, nada
	for _, q in { { -6.8, 4.6 }, { -9.2, -2.6 }, { -5.6, -5.4 }, { -9.6, 1.8 } } do dos("PastoCorto", q[1], q[2], q[1] * 40, 0.9, 5) end
	-- lado del termitero
	una("Termitero", 0, 28.2, 135, 1, 1, 0)
	dos("Chimenea", -9.6, 18.4, 20, 1, 1)
	dos("Chimenea", -18.4, 13.4, 70, 0.85, 2)
	-- lado del tronco seco y las rocas
	una("TroncoPlateado", 0, -14, -135, 1, 1)
	una("Kopje", 0, -30.5, -45, 1, 3)
	una("HoyoTermitas", 0, HOYO, -45, 1, 1, 0)
	dos("Penasco", -9.6, -18.6, 20, 1, 1)
	dos("Penasco", -18.4, -13.4, 70, 0.85, 2)
	-- junto al camino del centro, una cobertura por colonia: mismas medidas, distinta pinta
	una("Chimenea", -8.6, 5, 40, 0.9, 3)
	una("Penasco", 8.6, -5, 220, 0.9, 3)
	-- cubos sueltos: las placas del centro, el camino de tierra apisonada y sus piedritas a los lados. Nada choca
	local function macizos()
		local lista, azar, B, V = {}, Random.new(23), Config.BLOQUE, Vector3.new
		local function pon(tam, u, v, y, giro, color) table.insert(lista, { tam, CFrame.new((u + v) / R2 * B, y, (u - v) / R2 * B) * CFrame.Angles(0, math.pi / 4 + giro, 0), color, false, 0, false }) end
		for f = -6, 6 do
			for c = 0, 8 do
				local v, u = f * 1.12 + azar:NextNumber(-0.1, 0.1), (c + f % 2 * 0.5) * 1.12 + 0.3 + azar:NextNumber(-0.1, 0.1)
				local x, z, g, t = azar:NextNumber(4.4, 6.5), azar:NextNumber(4.4, 6.5), azar:NextNumber(-0.35, 0.35), azar:NextNumber()
				for s = -1, 1, 2 do -- reflejado en u, como todo aquí
					if seco(u * s, v) > 0.04 and math.abs(u * s - senda(v)) > 1.75 then pon(V(x, 0.5, z), u * s, v, 0.06 + t * 0.09, g * s, COSTRA:Lerp(COSTRA2, t)) end
				end
			end
		end
		for v = 20.4, -21, -0.95 do
			local rumbo = math.atan2(senda(v - 0.4) - senda(v + 0.4), 0.8)
			local n = math.floor(v * 10)
			pon(V(13 + n % 3, 0.4, 7.2), senda(v), v, 0.06 + n % 2 * 0.05, -rumbo, if n % 3 == 0 then BARRO2 else BARRO)
			if n % 2 == 0 then pon(V(4.5, 0.4, 6.4), senda(v) + azar:NextNumber(-0.4, 0.4), v, 0.19, -rumbo, rgb(0xC6A080)) end -- lo más pisado
			for s = -1, 1, 2 do
				if v > 17 or (v < -10 and v > -18) or azar:NextNumber() < 0.35 then continue end -- ni en las bocas ni adentro del tronco
				local t = azar:NextNumber(1.2, 2.9)
				pon(V(t * 1.3, t * 0.8, t), senda(v) + s * azar:NextNumber(1.55, 2), v, t * 0.2, azar:NextNumber(0, 3), rgb(if azar:NextNumber() < 0.5 then 0x8E8376 else 0xA2978A))
			end
		end
		return lista
	end
	-- los bichos van en cualquiera de los dos lados: "gemela" es el punto que le toca a la otra colonia, reflejado y no girado
	local function espejo(u, v)
		local p, q = P(u, v, 0), P(u, -v, 0)
		p.gemela = q
		return p
	end
	local function solo(u, v)
		local p = P(u, v, 0)
		p.solo = true
		return p
	end
	-- boca del termitero: ahí nacen, y primero salen derecho hasta "sale" para no toparse con el marco
	local function boca(u)
		local p = P(u, 22.1, 0)
		p.sale = P(u, 19.2, 0)
		return p
	end
	local function entrada(u, v, du, dv, extra)
		local a, b = P(u, v), P(u + du, v + dv)
		extra[1], extra[2], extra[3], extra[4] = a[1], a[2], b[1] - a[1], b[2] - a[2]
		return extra
	end
	local function pastoAlto(u, v)
		local q = P(u, v)
		return { "PastoAlto", q[1], q[2], 0, tam = 0.8 }
	end
	local tipos = table.clone(Config.TIPOS)
	tipos[1] = { nombre = "Paja", dureza = 3, color = PAJA }
	tipos[2] = { nombre = "Tierra", dureza = 4, color = rgb(0xA8875C) }
	tipos[7] = { nombre = "Camino", dureza = 4, color = PISADA }
	-- de día, sol dorado y seco; de noche, morado azulado
	local D, N = Config.CIELO.deDia, Config.CIELO.deNoche
	D.lejos, D.aire, D.fondo, D.tinte = rgb(0xDCC79C), rgb(0xEBDCB4), rgb(0xD0B07C), rgb(0xFFF8E4)
	N.aire, N.fondo = rgb(0x5E5F86), rgb(0x4C4A6C)
	return {
		ANCHO = ANCHO, NIDO = { 0, 0 },
		LOMA = { rgb(0x8A5E44), rgb(0xB5835E) }, -- la tierra de los hormigueros por fuera, de húmeda a seca
		TEMA = { suelo = { CLARA, VERDE }, seco = rgb(0xC2A75C) },
		TIPOS = tipos, tonoSuelo = tonoSuelo, altura = altura, orilla = orilla, macizos = macizos, FONDO = false,
		EVENTO = "termitas",
		-- { u, v }: nacen en la boca de en medio y se van por el hoyo
		MARCHA = (function()
			local r = { P(0, 22.1, 0), P(0, 19.2, 0) }
			for v = 16, -8, -3 do table.insert(r, P(senda(v), v, 0)) end
			for _, v in { -11, -18, -23, HOYO } do table.insert(r, P(0, v, 0)) end
			return r
		end)(),
		CONTORNO = {
			{ -38.2, 0 }, { -37, 5 }, { -33.8, 9.6 }, { -29, 13 }, { -24.5, 17 }, { -18.5, 20.4 }, { -11.5, 21.8 }, { -4, 21.4 },
			{ 4, 21.4 }, { 11.5, 21.8 }, { 18.5, 20.4 }, { 24.5, 17 }, { 29, 13 }, { 33.8, 9.6 }, { 37, 5 },
		},
		CAMINOS = {
			{ puntos = { { -26, 0 }, { -8, 0 } }, medio = 2.4 },
			{ puntos = { { -23, 5 }, { -15, 11 }, { -7, 13.6 }, { 0, 14 } }, medio = 1.6 },
			{ puntos = { { -23, -5 }, { -17, -11.4 }, { -9, -14 }, { 0, -14 } }, medio = 1.6 },
		},
		FRENTE_NIDO = P(-20.5, 0),
		TIERRA_NIDO = { Color3.fromHex("805240"), Color3.fromHex("94684C") }, -- la tierra del hormiguero por dentro: pared y piso
		CUEVA = { -- El corazón del termitero: un domo en medio y un pasillo redondo alrededor. La araña cuida el domo; por el pasillo se rodea
			estilo = "termitas",
			salas = { { 0, 0, 4, 4, alto = 4.6 } },
			galerias = { { { -1, -7.4 }, { -2.2, -5.1 }, { -5, -3.5 }, { -7.6, -3 }, { -9.4, -1.2 }, { -9.4, 2 }, { -7, 6.4 }, { -1.6, 8.4 }, { 1.6, 8.4 }, radio = 2.2, alto = 3.8 }, { { 0, 0 }, { -1.4, -7 }, radio = 2, alto = 3.8 }, { { 0, 0 }, { -9.2, 1.4 }, radio = 1.8, alto = 3.8 } },
			pilares = { { -5.6, -0.7, 0.5, -5.2, -1.5 }, { -5.1, 3, 0.7, -2.6, 5 } },
			pared = Color3.fromRGB(128, 84, 64), piso = Color3.fromRGB(144, 100, 74),
		},
		RAMPA_CUEVA = { a = P(-2, -6.9, 6), b = P(-12.6, -8, 0), medio = 2, alto = 3.8, hondo = 3, loma = 1.6 },
		TUNELES_MAPA = { { P(-5, 5, 4.8), P(-14, 9.5, 4.8), P(-29.7, 10, 4.8), P(-35.2, 8.6, 4.8), radio = 1.5 } },
		TIERRA_TUNEL = { camino = { P(-9.7, 7.4), P(-14, 9.5), P(-29.7, 10), P(-34.1, 8.9) }, estrecho = P(-31.2, 9.9), sale = P(-35.2, 8.6) },
		ENTRADAS = { entrada(-12.3, -8, 10, 1, { cueva = true, tam = 0.55 }) },
		VEREDAS = { { P(-20.5, -4), P(-14.5, -8), cueva = true } },
		DESVIOS = { cueva = Color3.fromRGB(90, 225, 205), montana = Color3.fromRGB(165, 140, 240), tronco = Color3.fromRGB(190, 235, 80) },
		PLANOS = { P(-20.5, 0, 5), P(-14, -8.1, 3) },
		LUCES_NEUTRALES = { P(-7.8, -1.6, 5), P(3, -8.8, 5) },
		PIEZAS = { pastoAlto(-21.6, 13.2), pastoAlto(-21.6, -13.2) }, -- cada colonia tiene uno de cada lado
		-- más del lado del tronco, porque del otro ya están las termitas
		PULGONES = { espejo(-15.5, -17.4), espejo(-5, -18.4), espejo(-13.6, -13), espejo(-23, -10), espejo(-14.4, 16.6) },
		PULGON_TRONCO = P(0, -14, 0), -- adentro del tronco
		-- termitas en lugar de escarabajos: las mismas cuatro, con lo mismo de vida, daño, ADN y espera.
		-- Nacen en una de las bocas del termitero y caminan hasta su lugar: las obreras se alejan hacia cada nido, las soldado se quedan cerca
		ESCARABAJOS = {}, ACORAZADOS = {},
		TERMITAS = { solo(-13.6, 13.4), solo(13.6, 13.4) },
		TERMITAS_SOLDADO = { solo(-4.6, 16.2), solo(4.6, 16.2) },
		NACEN = { boca(-20 / 6), boca(0), boca(20 / 6) },
		PASOS = {
			-- "enEvento": lo que pesa cuando marchan las termitas. "cueva": uno por abajo, sin acercarse a la araña
			{ P(-13, -1), P(-4.7, 0), P(4.7, 0), P(13, 1), peso = 4, enEvento = 0.6 },
			{ P(-17.5, 9.6), P(-9, 14), P(0, 14), P(12.5, 14), P(17.5, 9.6), peso = 2, enEvento = 0.2 },
			{ P(-17.5, -9.6), P(-12.5, -14), P(0, -14), P(9, -14), P(17.5, -9.6), peso = 2, enEvento = 0.4 },
			{ P(-15.5, -8.3), P(-12.6, -8), P(-2, -6.9), P(-2.2, -5.1), P(-5, -3.5), P(-7.6, -3), P(-9.4, -1.2), P(-9.4, 2), P(-7, 6.4), P(-1.6, 8.4), P(2, 6.9), P(12.6, 8), P(15.5, 8.3), peso = 0, enEvento = 7, cueva = true },
		},
		LIBRES = { { 0, 0, 10 }, { 0, 14, 5 } },
		-- hierbas solo cerca de la orilla, y nunca frente al termitero ni al tronco
		libre = function(u, v) return (u / 27) ^ 2 + (v / 16.5) ^ 2 > 1 and math.abs(u) > 9 end,
		MUERTAS = { { 9, 4, "Pheidole", 40 }, { -15, -3, "Solenopsis", 200 }, { 16, -11, "Atta", 110 } }, -- { u, v, especie, giro }
		APARTADOS = { { 0, 28, 13 }, { 0, -30, 11 } }, -- { u, v, radio }: ahí no nace nada, son del termitero y del cerro de piedras
		-- la orilla: lo alto queda afuera de la pared invisible
		BORDE = { { "Acacia", 7, 10, 17, 10 }, { "PastoSeco", 34, 2.3, 7, 1.5 }, { "Penasco", 5, 3, 7, 2 } },
		RELLENO = { PastoCorto = 26 },
		-- { pieza, u, v, giro en grados, tamaño, semilla }
		BOSQUE = BOSQUE,
	}
end
