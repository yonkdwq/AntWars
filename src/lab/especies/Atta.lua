-- Cortadora de hojas: trae hojas en la espalda y las gasta en su sombrilla o en su jardín de hongo.
local OXIDO, CLARO, OSCURO, ESPINA, NEGRO = 0x8C4420, 0xA9592A, 0x66301A, 0x47200F, 0x1A0F0A
local VERDE, VERDE2, NERVIO = 0x4E9A34, 0x3F852B, 0xA9CF6B
local HOJAS = { Color3.fromRGB(78, 154, 52), Color3.fromRGB(63, 133, 43), Color3.fromRGB(150, 195, 90) }
local MAXIMO, NACE = 3, 1 -- hojas que le caben en la espalda, y con cuántas nace
local RETONO = 12 -- segundos en salirle una hoja nueva
local CUESTA = { sombrilla = 1, jardin = 2 } -- hojas que gasta cada habilidad
local TAPA, DESTAPADA = 3.5, 6.5 -- una aliada solo puede estar cubierta esto, y luego espera esto, aunque haya otra Atta
local ENTRE = 4 -- segundos entre que acaba una sombrilla y puede alzar otra

-- hojas de la espalda. La que va alzando ya no se le ve atrás. La obrera no trae: no tiene en qué gastarlas
local function pintar(A, u)
	local m = u.mem
	local atras = if u.forma > 1 then m.hojas - (if m.cargando then CUESTA.sombrilla else 0) else 0
	for i = 1, MAXIMO do A.mostrar(u, "Lomo" .. i, i <= atras) end
end
local function ponerHojas(A, u, n)
	local m = u.mem
	if m.hojas == MAXIMO and n < MAXIMO then m.retono = os.clock() + RETONO end -- con la espalda llena no crece nada: cuenta desde que gasta
	m.hojas = math.clamp(n, 0, MAXIMO)
	if u.forma > 1 then A.recurso(u, "Hojas", m.hojas, MAXIMO, Color3.fromRGB(110, 190, 70)) else A.recurso(u, nil) end
	pintar(A, u)
end
local function guardarHoja(A, u)
	u.mem.cargando, u.mem.hoja, u.mem.hasta = nil, nil, nil
	A.mostrar(u, "Hoja", false)
	pintar(A, u)
end
local function aliadaHerida(A, u)
	for _, v in A.aliadas(u, A.pos(u), 15, true) do
		if v.hum.Health < v.hum.MaxHealth * 0.75 then return true end
	end
	return false
end

local vistas = {} -- en cada cliente: bolitas del jardín por número
local vezBola = 0
return {
	nombre = "Cortadora de hojas", cientifico = "Atta cephalotes", rol = "Apoyo",
	lema = "Corta hojas, se cubre con ellas y cultiva la comida de todas.",
	real = "No se come las hojas: las corta, las carga sobre la cabeza y con ellas alimenta un hongo que cultiva bajo tierra. Ese hongo es la comida de la colonia. Las hermanas más chiquitas viajan montadas en la hoja y espantan a las moscas que atacan a la que carga.",
	stats = { vida = 1.1, dano = 0.94, velocidad = 1, alcance = 1.05 },
	crece = { Cabeza = { 0.85, 1.05, 1.25, 1.42 }, Hoja = { 1.4, 1.25, 1.12, 1.05 } },
	padres = { Hoja = "Cabeza" },
	ocultos = { "Hoja" },
	articulaciones = {
		Cabeza = { 0, 1.95, -1.05 }, Gaster = { 0, 1.75, 1.75 }, Cola = { 0, 1.75, 2.75 },
		MandibulaD = { 0.36, 1.55, -2.4 }, AntenaD = { 0.28, 2.1, -2.35 }, Hoja = { 0, 1.55, -2.9 },
	},
	modelo = {
		-- tórax angosto y alto, con tres pares de espinas (el rasgo de Atta)
		{ "Torax", "caja", 0.72, 0.7, 1.7, 0, 1.8, 0, OXIDO },
		{ "Torax", "caja", 0.9, 0.66, 0.72, 0, 2.04, -0.5, CLARO },
		{ "Torax", "caja", 0.62, 0.4, 0.7, 0, 2.14, 0.12, OXIDO },
		{ "Torax", "caja", 0.66, 0.6, 0.6, 0, 1.92, 0.62, CLARO, rx = 14 },
		{ "Torax", "caja", 0.36, 0.36, 0.5, 0, 1.88, -1.05, OSCURO },
		{ "Torax", "linea", 0.34, 2.25, -0.55, 0.92, 3.25, -0.72, 0.17, ESPINA, esp = true },
		{ "Torax", "linea", 0.24, 2.25, 0.1, 0.5, 3.15, 0.12, 0.16, ESPINA, esp = true },
		{ "Torax", "linea", 0.24, 2.1, 0.75, 0.6, 3.0, 1.5, 0.17, ESPINA, esp = true },
		-- cintura de dos nudos
		{ "Torax", "caja", 0.36, 0.5, 0.3, 0, 1.76, 1.1, OXIDO },
		{ "Torax", "caja", 0.54, 0.5, 0.34, 0, 1.78, 1.48, CLARO },
		{ "Torax", "caja", 0.24, 0.24, 0.9, 0, 1.64, 1.3, OSCURO },
		-- cabeza en corazón: dos lóbulos altos atrás, hundida en medio
		{ "Cabeza", "caja", 1.24, 0.8, 0.84, 0, 1.85, -2.0, OXIDO },
		{ "Cabeza", "caja", 0.72, 0.96, 1.15, 0.45, 2.0, -1.62, CLARO, ry = 14, esp = true },
		{ "Cabeza", "caja", 0.52, 0.3, 0.62, 0.54, 2.5, -1.42, OXIDO, ry = 14, esp = true },
		{ "Cabeza", "linea", 0.62, 2.45, -1.2, 0.86, 3.05, -0.85, 0.14, ESPINA, esp = true },
		{ "Cabeza", "caja", 0.9, 0.52, 0.4, 0, 1.66, -2.48, OSCURO },
		{ "Cabeza", "caja", 0.12, 0.24, 0.24, 0.72, 1.92, -2.2, NEGRO, esp = true },
		-- mandíbulas de tijera, con dientes
		{ "MandibulaD", "linea", 0.36, 1.55, -2.4, 0.66, 1.5, -2.95, 0.26, OSCURO, esp = true },
		{ "MandibulaD", "linea", 0.66, 1.5, -2.95, 0.12, 1.48, -3.3, 0.2, ESPINA, esp = true },
		{ "MandibulaD", "caja", 0.12, 0.14, 0.2, 0.34, 1.49, -2.98, NEGRO, ry = 30, esp = true },
		{ "AntenaD", "linea", 0.28, 2.1, -2.35, 0.95, 2.8, -2.7, 0.12, OSCURO, esp = true },
		{ "AntenaD", "linea", 0.95, 2.8, -2.7, 1.15, 2.35, -3.6, 0.1, CLARO, esp = true },
		-- abdomen chico y redondo
		{ "Gaster", "caja", 0.9, 0.8, 0.4, 0, 1.76, 1.85, OXIDO },
		{ "Gaster", "caja", 1.3, 1.1, 0.9, 0, 1.8, 2.3, OSCURO },
		{ "Gaster", "caja", 0.96, 0.2, 0.8, 0, 2.38, 2.28, OXIDO },
		{ "Cola", "caja", 1.08, 0.92, 0.5, 0, 1.78, 2.92, OXIDO },
		{ "Cola", "caja", 0.6, 0.52, 0.34, 0, 1.74, 3.26, OSCURO },
		-- patas larguísimas
		{ "PataD1", "linea", 0.36, 1.7, -0.5, 1.6, 3.0, -1.35, 0.2, CLARO, esp = true },
		{ "PataD1", "linea", 1.6, 3.0, -1.35, 2.7, 0.1, -2.5, 0.14, OSCURO, esp = true },
		{ "PataD2", "linea", 0.36, 1.7, 0.05, 1.8, 3.05, 0.1, 0.2, CLARO, esp = true },
		{ "PataD2", "linea", 1.8, 3.05, 0.1, 3.15, 0.1, 0.2, 0.14, OSCURO, esp = true },
		{ "PataD3", "linea", 0.36, 1.7, 0.6, 1.65, 3.1, 1.6, 0.2, CLARO, esp = true },
		{ "PataD3", "linea", 1.65, 3.1, 1.6, 2.75, 0.1, 3.1, 0.14, OSCURO, esp = true },
		-- las tres hojas de la espalda, en abanico. Cada una es un grupo: se esconde al gastarla
		{ "Lomo1", "caja", 0.13, 0.8, 0.13, 0, 2.56, 0.56, NERVIO, rx = 28 },
		{ "Lomo1", "caja", 1.15, 1.5, 0.12, 0, 3.49, 1.05, VERDE, rx = 28 },
		{ "Lomo1", "caja", 1.6, 0.85, 0.08, 0, 3.36, 0.98, VERDE2, rx = 28 },
		{ "Lomo1", "caja", 0.6, 0.5, 0.09, 0, 4.29, 1.48, VERDE2, rx = 28 },
		{ "Lomo1", "caja", 0.1, 1.75, 0.18, 0, 3.54, 1.08, NERVIO, rx = 28 },
		{ "Lomo2", "caja", 0.13, 0.8, 0.13, 0.23, 2.48, 0.29, NERVIO, rx = 20, rz = -50 },
		{ "Lomo2", "caja", 1.15, 1.5, 0.12, 1.03, 3.12, 0.52, VERDE, rx = 20, rz = -50 },
		{ "Lomo2", "caja", 1.6, 0.85, 0.08, 0.92, 3.02, 0.48, VERDE2, rx = 20, rz = -50 },
		{ "Lomo2", "caja", 0.6, 0.5, 0.09, 1.72, 3.66, 0.71, VERDE2, rx = 20, rz = -50 },
		{ "Lomo2", "caja", 0.1, 1.75, 0.18, 1.07, 3.15, 0.53, NERVIO, rx = 20, rz = -50 },
		{ "Lomo3", "caja", 0.13, 0.8, 0.13, -0.23, 2.48, 0.29, NERVIO, rx = 20, rz = 50 },
		{ "Lomo3", "caja", 1.15, 1.5, 0.12, -1.03, 3.12, 0.52, VERDE, rx = 20, rz = 50 },
		{ "Lomo3", "caja", 1.6, 0.85, 0.08, -0.92, 3.02, 0.48, VERDE2, rx = 20, rz = 50 },
		{ "Lomo3", "caja", 0.6, 0.5, 0.09, -1.72, 3.66, 0.71, VERDE2, rx = 20, rz = 50 },
		{ "Lomo3", "caja", 0.1, 1.75, 0.18, -1.07, 3.15, 0.53, NERVIO, rx = 20, rz = 50 },
		-- la hoja grande
		{ "Hoja", "caja", 0.24, 1.0, 0.24, 0, 1.92, -2.85, NERVIO, rx = 25 },
		{ "Hoja", "caja", 2.3, 2.9, 0.16, 0, 3.32, -2.2, VERDE, rx = 25 },
		{ "Hoja", "caja", 3.5, 1.7, 0.12, 0, 3.23, -2.24, VERDE2, rx = 25 },
		{ "Hoja", "caja", 0.8, 0.8, 0.14, -1.35, 4.27, -1.75, VERDE, rx = 25 },
		{ "Hoja", "caja", 1.3, 0.7, 0.14, 0.2, 4.86, -1.48, VERDE2, rx = 25 },
		{ "Hoja", "caja", 0.16, 3.2, 0.24, 0, 3.4, -2.16, NERVIO, rx = 25 },
		{ "Hoja", "caja", 0.1, 1.5, 0.21, 0.68, 3.5, -2.11, NERVIO, rx = 25, rz = -48, esp = true },
		{ "Hoja", "caja", 0.1, 1.2, 0.21, 0.6, 2.78, -2.45, NERVIO, rx = 25, rz = -52, esp = true },
		-- la hermana chiquita que viaja encima
		{ "Hoja", "caja", 0.26, 0.24, 0.4, 0.2, 5.42, -1.25, CLARO },
		{ "Hoja", "caja", 0.36, 0.3, 0.3, 0.2, 5.46, -1.58, OXIDO },
		{ "Hoja", "caja", 0.34, 0.3, 0.4, 0.2, 5.44, -0.85, OSCURO },
	},
	pasiva = { nombre = "Hojas en la espalda", texto = "Desde Soldado nace con 1 hoja y junta hasta 3 en la espalda y todas las ven. Le sale una nueva cada 12 s. La sombrilla gasta 1 y el jardín 2." },
	alNacer = function(A, u)
		u.mem.retono = os.clock() + RETONO
		ponerHojas(A, u, NACE)
	end,
	alPulso = function(A, u)
		local m = u.mem
		if m.cargando and os.clock() > (m.hasta or 0) then -- la interrumpieron al levantarla
			guardarHoja(A, u)
			A.pose(u, nil)
		end
		local rapido = u.jugador and u.jugador:GetAttribute("LabSinEsperas") -- solo para probar
		if m.hojas < MAXIMO and (rapido or os.clock() >= m.retono) then
			m.retono = os.clock() + RETONO
			ponerHojas(A, u, m.hojas + 1)
		end
	end,
	antesDeMorder = function(A, u, v, n)
		if u.mem.hoja then u.mem.soltar = true end
		return n
	end,
	alRecibir = function(A, u, atacante, n)
		local m = u.mem
		if not m.hoja or m.hoja <= 0 then return n end
		local d = A.plano(A.pos(atacante) - A.pos(u))
		if d.Magnitude > 0.1 and d.Unit:Dot(A.mira(u)) < -0.15 then return n end -- por atrás no tapa
		local tapa = math.min(m.hoja, n)
		m.hoja -= tapa
		A.fx("estallido", { pos = A.pos(u) + A.mira(u) * 2.5 * A.escala(u) + Vector3.new(0, 1.5 * A.escala(u), 0), color = HOJAS, n = 6, tam = 0.5, fuerza = 14 })
		A.sonido("romper", u, 1.9)
		return n - tapa
	end,
	poses = {
		sombrilla = { mantiene = true, { 0 }, { 0.12, Cabeza = { -22, 0, 0 }, Cuerpo = { 0, -0.3, 0, -6, 0, 0 }, Mandibulas = 30 },
			{ 0.3, Cabeza = { 8, 0, 0 }, Cuerpo = { 0, 0.15, 0.1, 7, 0, 0 }, Antenas = { -35, 25, 0 }, Gaster = { 14, 0, 0 } } },
		hojazo = { { 0, Cabeza = { 8, 0, 0 }, Cuerpo = { 0, 0.15, 0.1, 7, 0, 0 } }, { 0.13, Cabeza = { 34, 0, 0 }, Cuerpo = { 0, 0.7, 0.6, 20, 0, 0 }, Patas1 = { 25, 0, 0 }, Mandibulas = 25 },
			{ 0.24, Cabeza = { -48, 0, 0 }, Cuerpo = { 0, -0.3, -0.9, -13, 0, 0 }, Gaster = { -20, 0, 0 } }, { 0.65 } },
		masticar = { { 0 }, { 0.15, Cuerpo = { 0, 0.1, 0.2, 8, 0, 0 }, Cabeza = { 12, 0, 0 }, Mandibulas = 35 }, { 0.28, Cuerpo = { 0, -0.2, -0.2, -10, 0, 0 }, Cabeza = { -18, 12, 0 }, Mandibulas = -8 },
			{ 0.42, Cuerpo = { 0, -0.1, -0.2, -8, 0, 0 }, Cabeza = { -4, -12, 0 }, Mandibulas = 32 }, { 0.55, Cuerpo = { 0, -0.3, -0.3, -13, 0, 0 }, Cabeza = { -22, -8, 0 }, Mandibulas = -8 },
			{ 0.7, Cuerpo = { 0, -0.4, -0.4, -16, 0, 0 }, Cabeza = { -30, 0, 0 }, Mandibulas = 25, Gaster = { -25, 0, 0 } }, { 1.1 } },
	},
	fx = {
		-- la hoja aplasta el piso y se queda un momento encima
		aplasta = function(C, p)
			local cf, s = p.cf, p.s
			for _, h in { { 3.6, 5.4, 0, 0.14, VERDE }, { 5.6, 3.1, 0, 0.1, VERDE2 }, { 0.3, 5.8, 0, 0.2, NERVIO } } do
				local q = C.pieza({ Size = Vector3.new(h[1], 0.18, h[2]) * s, Color = Color3.fromHex(string.format("%06X", h[5])), CFrame = cf * CFrame.new(h[3] * s, 0.3 + h[4] * s, 0) }, 1.5)
				C.tween(q, 1.4, { Transparency = 1 }, "Quint", "In")
			end
			C.efectos.estallido({ pos = cf.Position + Vector3.new(0, 1, 0), color = HOJAS, n = 14, fuerza = 20, tam = 0.5 * s })
			C.efectos.polvo({ pos = cf.Position, n = 10, fuerza = 18 })
			C.temblar(0.7, cf.Position)
		end,
		-- el hongo: una esponja gris de cubitos que brota capa por capa
		jardin = function(C, p)
			local tonos = { Color3.fromRGB(216, 209, 190), Color3.fromRGB(190, 182, 158), Color3.fromRGB(236, 231, 216), Color3.fromRGB(168, 164, 138) }
			for i = 1, 34 do
				local a, k = i * 2.4, math.sqrt(i / 34)
				local alto = (1 - k * k) * p.radio * 0.34 + 0.5
				local t = p.radio * C.azar:NextNumber(0.13, 0.21)
				local pos = p.pos + Vector3.new(math.cos(a) * k * p.radio * 0.42, alto / 2, math.sin(a) * k * p.radio * 0.42)
				local q = C.pieza({ Size = Vector3.one * 0.1, Color = if i % 9 == 0 then HOJAS[1] else tonos[i % 4 + 1], CFrame = CFrame.new(pos.X, p.pos.Y, pos.Z) * CFrame.Angles(0, a, 0) }, p.dura + 0.6)
				task.delay((1 - k) * 0.35, function() C.tween(q, 0.45, { Size = Vector3.new(t, alto, t), CFrame = CFrame.new(pos) * CFrame.Angles(0, a, 0) }, "Back") end)
				task.delay(p.dura, function() C.tween(q, 0.5, { Size = Vector3.one * 0.1, Position = Vector3.new(pos.X, p.pos.Y, pos.Z) }) end)
			end
		end,
		-- bolita de comida (los racimos blancos que el hongo hace para ellas)
		brota = function(C, p)
			local lista = {}
			for i = 1, 4 do
				local d = if i == 4 then Vector3.new(0, 0.95, 0) else Vector3.new(math.cos(i * 2.1) * 0.4, 0.45, math.sin(i * 2.1) * 0.4)
				local q = C.pieza({ Size = Vector3.one * 0.05, Position = p.pos + d, Color = if i == 4 then Color3.fromRGB(255, 252, 240) else Color3.fromRGB(240, 234, 205) }, p.dura)
				C.tween(q, 0.35, { Size = Vector3.one * 0.62 }, "Back")
				table.insert(lista, q)
			end
			vistas[p.id] = lista
			task.delay(p.dura, function() vistas[p.id] = nil end)
		end,
		-- alguien se la come (vuela a su boca) o una enemiga la aplasta
		quita = function(C, p)
			local lista = vistas[p.id]
			vistas[p.id] = nil
			for i, q in lista or {} do
				local de = q.Position
				C.cuadros(if p.a then 0.3 + i * 0.03 else 0.2, function(k)
					local r = C.raiz(p.a)
					if r then
						q.Position = de:Lerp(r.Position, k) + Vector3.new(0, math.sin(k * math.pi) * 2.5, 0)
					else
						q.Size = Vector3.new(0.62 + k * 0.7, 0.62 * (1 - k * 0.85), 0.62 + k * 0.7)
					end
				end, function() q:Destroy() end)
			end
		end,
		-- hoja que sale de su espalda y cae en el hongo
		abona = function(C, p)
			local r = C.raiz(p.a)
			if not r then return end
			local de = r.Position + Vector3.new(0, 1.5, 0)
			local q = C.pieza({ Size = Vector3.new(1.1, 0.14, 0.9), Color = HOJAS[1], Position = de }, 0.7)
			C.cuadros(0.4, function(k) q.CFrame = CFrame.new(de:Lerp(p.pos, k) + Vector3.new(0, math.sin(k * math.pi) * 3, 0)) * CFrame.Angles(k * 7, k * 4, 0) end, function() q:Destroy() end)
		end,
	},
	habilidades = {
		{ nombre = "Sombrilla de hoja", texto = "Gasta 1 hoja de su espalda y la alza 3.5 s: aguanta 55 / 85 / 130 de daño por el frente y las aliadas de atrás reciben la mitad. Al acabar (o si muerdes) la azota: 18 / 26 / 38, tapa a las enemigas, que quedan lentas y sin habilidades un momento.",
			gasta = CUESTA.sombrilla, espera = ENTRE + 1, cortada = ENTRE, carga = 0.3, pose = "sombrilla", rango = 11, -- la espera de verdad (ENTRE) empieza cuando termina
			puede = function(_, u) return u.mem.hojas >= CUESTA.sombrilla and not u.mem.hoja end,
			-- la bot con alguna herida cerca las alterna; si no, nunca juntaría 2 hojas para el jardín
			cuando = function(A, u) return u.forma < 3 or u.mem.ultima ~= "sombrilla" or not aliadaHerida(A, u) end,
			aviso = function(A, u)
				u.mem.cargando, u.mem.hasta, u.mem.soltar = true, os.clock() + 0.8, nil
				A.mostrar(u, "Hoja", true)
				pintar(A, u)
				A.sonido("morder", u, 1.5)
			end,
			usar = function(A, u, n)
				local m = u.mem
				m.cargando, m.ultima = nil, "sombrilla"
				ponerHojas(A, u, m.hojas - CUESTA.sombrilla)
				m.hoja, m.tragar = ({ 55, 85, 130 })[n], nil
				A.durante(u, 3.5, 0.15, function()
					if not m.hoja or m.hoja <= 0 or m.soltar or m.tragar then return true end
					A.estado(u, "lenta", 0.3, 0.2, u)
					local mira = A.mira(u)
					for _, v in A.aliadas(u, A.pos(u) - mira * 4 * A.escala(u), 5 * A.escala(u)) do
						if A.plano(A.pos(v) - A.pos(u)):Dot(mira) < 1 then
							local t = os.clock()
							if t >= (v.mem.tapadaHasta or 0) + DESTAPADA then v.mem.tapadaHasta = t + TAPA end
							if t < v.mem.tapadaHasta then A.estado(v, "armadura", math.min(0.4, v.mem.tapadaHasta - t), 0.5, u) end
						end
					end
				end)
				if u.mem ~= m or not A.viva(u) then return end
				local rota = (m.hoja or 0) <= 0
				m.hoja = nil
				if rota or m.tragar or A.tiene(u, "aturdida") then
					if rota then
						A.fx("estallido", { pos = A.pos(u) + Vector3.new(0, 2 * A.escala(u), 0), color = HOJAS, n = 22, tam = 0.8, fuerza = 24 })
						A.sonido("romper", u, 1.2)
						A.texto(u, "¡SE ROMPIÓ!", HOJAS[3])
					end
					guardarHoja(A, u)
					if not m.tragar then A.pose(u, nil) end
					return ENTRE
				end
				A.pose(u, "hojazo")
				A.ocupar(u, 0.45)
				local sigue = A.esperar(u, 0.22)
				if u.mem ~= m or not A.viva(u) then return end
				guardarHoja(A, u)
				if not sigue then return ENTRE end
				local s, largo = A.escala(u), 7 + 3 * A.escala(u)
				local pos = A.frente(u, 4.6 * s)
				A.fxPropio(u, "aplasta", { cf = CFrame.lookAt(pos, pos + A.mira(u)), s = s })
				A.sonido("caida", u, 0.9)
				for _, v in A.enCono(u, largo, 95) do
					A.danar(u, v, ({ 18, 26, 38 })[n], "HOJAZO")
					A.estado(v, "lenta", 2, 0.4, u)
					A.estado(v, "silenciada", 1.2, true, u)
				end
				return ENTRE
			end },
		{ nombre = "Jardín de hongo", texto = "Gasta 2 hojas de su espalda y siembra un hongo 14 s. Da bolitas de comida: adentro, cada aliada herida come una y se cura 11 / 14. Las enemigas se atoran y las aplastan. Si te quedas adentro, salen más. Si traes la sombrilla alzada, la sueltas.",
			gasta = CUESTA.jardin, espera = 1, carga = 0.7, pose = "masticar", rango = 22, -- lo que la frena son las hojas
			puede = function(_, u) return u.mem.hojas >= CUESTA.jardin end,
			cuando = aliadaHerida,
			aviso = function(A, u, n)
				A.sonido("morder", u, 1.6)
				A.fx("aviso", { pos = A.frente(u, 3 * A.escala(u)), radio = ({ 0, 9, 11 })[n], dura = 0.7, color = Color3.fromRGB(150, 205, 110) })
				A.fx("estallido", { pos = A.pos(u) + A.mira(u) * 3 * A.escala(u), color = HOJAS, n = 8, tam = 0.4, fuerza = 9 })
			end,
			usar = function(A, u, n)
				local m, radio, dura = u.mem, ({ 0, 9, 11 })[n], 14
				m.tragar, m.ultima = m.hoja ~= nil, "jardin"
				ponerHojas(A, u, m.hojas - CUESTA.jardin)
				local pos, t0 = A.frente(u, 3 * A.escala(u)), os.clock()
				local bolas, turno, comio = {}, 0, {}
				local function brotar()
					if #bolas >= 14 then return end
					vezBola += 1
					local a, d = A.azar:NextNumber(0, 6.28), radio * A.azar:NextNumber(0.5, 0.85)
					local b = { id = vezBola, pos = A.suelo(pos + Vector3.new(math.cos(a) * d, 0, math.sin(a) * d)) }
					table.insert(bolas, b)
					A.fxPropio(u, "brota", { id = b.id, pos = b.pos, dura = math.max(0.5, dura - (os.clock() - t0)) })
				end
				A.fxPropio(u, "jardin", { pos = pos, radio = radio, dura = dura })
				for i = 1, CUESTA.jardin do A.fxPropio(u, "abona", { a = u.modelo, pos = pos + Vector3.new(i - 1.5, 2, 0) }) end
				A.sonido("cavar", u, 0.8)
				for _ = 1, ({ 0, 5, 7 })[n] do brotar() end
				A.charco(u, { pos = pos, radio = radio, dura = dura, cada = 0.5, color = Color3.fromRGB(205, 198, 172), alfa = 0.45,
					enemiga = function(v)
						A.estado(v, "lenta", 0.7, 0.3, u)
						for i, b in bolas do
							if A.plano(b.pos - A.pos(v)).Magnitude < A.radio(v) + 1.2 then
								table.remove(bolas, i)
								A.fxPropio(u, "quita", { id = b.id })
								break
							end
						end
					end,
					aliada = function(v)
						if v == u then
							turno += 1
							if turno % 4 == 0 then brotar() end -- cuidado por ella, el hongo sigue dando
						end
						if v.hum.Health > v.hum.MaxHealth * 0.97 or os.clock() - (comio[v] or 0) < 0.4 then return end
						local cual, menor
						for i, b in bolas do
							local d = (b.pos - A.pos(v)).Magnitude
							if not menor or d < menor then cual, menor = i, d end
						end
						if not cual then return end
						comio[v] = os.clock()
						local b = table.remove(bolas, cual)
						A.fxPropio(u, "quita", { id = b.id, a = v.modelo })
						A.curar(u, v, ({ 0, 11, 14 })[n], "HONGO")
					end })
			end },
	},
}
