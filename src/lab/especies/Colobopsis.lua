-- La hormiga que explota: una bolsa de pegamento con patas. Todo lo que hace le cuesta vida.
local CANELA, CLARO, CAFE, OSCURO = 0xA8683A, 0xC48A54, 0x6E3F24, 0x2A1A12
local GOMA, MIEL, TAPA, BORDE, PLACA = 0xF2C51D, 0xD99A12, 0x8A5C3A, 0x33201A, 0x82502F
local AMARILLO = { Color3.fromRGB(250, 208, 40), Color3.fromRGB(228, 168, 20), Color3.fromRGB(255, 228, 110) }
local SIN_ABDOMEN = 7 -- segundos sin abdomen después de reventar

local function gastar(u, fraccion, minimo)
	local vida, tope = u.hum.Health, u.hum.MaxHealth
	u.hum.Health = math.max(math.min(vida, tope * minimo), vida - tope * fraccion)
end
-- hebra de goma: puede moverse, pero al estirarla la regresa al punto donde quedó pegada
local function pegar(A, u, v, n, ancla, segs)
	local pegadas = u.mem.pegadas or {}
	u.mem.pegadas = pegadas
	local hasta = os.clock() + segs
	pegadas[v] = hasta
	A.estado(v, "lenta", segs, 0.25, u)
	A.fxPropio(u, "hebras", { modelo = v.modelo, punto = ancla + Vector3.new(0, 0.3, 0), dura = segs })
	task.spawn(function()
		while os.clock() < hasta and A.viva(v) and pegadas[v] == hasta do
			local lejos = A.plano(A.pos(v) - ancla).Magnitude - A.radio(v)
			if lejos > 5.5 then
				A.jalar(v, ancla, 0.25, A.radio(v) + 3)
				A.estado(v, "acido", 1, 3 + n, u)
				A.sonido("aviso", v, 0.6)
				task.wait(0.35)
			end
			task.wait(0.1)
		end
	end)
end
local function estaPegada(u, v)
	local t = u.mem.pegadas and u.mem.pegadas[v]
	return t ~= nil and os.clock() < t
end

return {
	nombre = "Hormiga explosiva", cientifico = "Colobopsis explodens", rol = "Control",
	lema = "Si la acorralas, te revienta encima.",
	real = "Vive en las copas de los árboles del sureste de Asia. Ante una intrusa, las obreras chicas aprietan el abdomen hasta que se rompe: mueren, pero la bañan de pegamento amarillo tóxico. Las grandes no explotan: su cabeza chata es el tapón que cierra la entrada del nido.",
	stats = { vida = 1.05, dano = 0.8, velocidad = 1.02, espera = 0.95 },
	crece = { Cabeza = { 0.9, 0.96, 1.2, 1.34 }, Tapon = { 0.02, 0.02, 1, 1.06 }, Gaster = { 1.16, 1.12, 1.05, 1.05 } },
	articulaciones = {
		Cabeza = { 0, 1.7, -1.15 }, Tapon = { 0, 1.72, -1.95 }, Gaster = { 0, 1.55, 1.35 }, Cola = { 0, 1.68, 2.85 },
		MandibulaD = { 0.26, 1.36, -2.35 }, AntenaD = { 0.42, 2.05, -1.95 }, Jiron = { 0, 1.55, 1.35 },
	},
	padres = { Tapon = "Cabeza" },
	ocultos = { "Jiron" },
	modelo = {
		-- tórax delgado y liso; la glándula de pegamento se le nota por los costados
		{ "Torax", "caja", 0.82, 0.7, 1.7, 0, 1.6, 0, CANELA },
		{ "Torax", "caja", 0.94, 0.6, 0.74, 0, 1.74, -0.58, CLARO, rx = -6 },
		{ "Torax", "caja", 0.66, 0.3, 1.3, 0, 1.98, 0.02, CLARO },
		{ "Torax", "caja", 0.7, 0.56, 0.5, 0, 1.62, 0.72, CAFE, rx = 16 },
		{ "Torax", "caja", 0.86, 0.14, 1.1, 0, 1.58, 0.1, GOMA },
		{ "Torax", "caja", 0.36, 0.38, 0.44, 0, 1.66, -1.06, CAFE },
		{ "Torax", "caja", 0.42, 0.58, 0.2, 0, 1.64, 1.08, CAFE },
		{ "Torax", "caja", 0.26, 0.26, 0.44, 0, 1.5, 1.22, OSCURO },
		-- cabeza
		{ "Cabeza", "caja", 1.06, 0.86, 1.14, 0, 1.72, -1.72, CANELA },
		{ "Cabeza", "caja", 0.86, 0.22, 0.9, 0, 2.2, -1.66, CLARO },
		{ "Cabeza", "caja", 0.7, 0.44, 0.24, 0, 1.56, -2.3, CAFE },
		{ "Cabeza", "caja", 0.12, 0.26, 0.32, 0.54, 1.9, -1.62, 0x0C0807, esp = true },
		{ "Cabeza", "caja", 0.1, 0.16, 0.5, 0.52, 1.5, -1.72, GOMA, esp = true },
		-- cara de tapón: solo se nota en Major y Supermajor (en las chicas queda escondida dentro de la cabeza)
		{ "Tapon", "caja", 1.5, 1.02, 0.7, 0, 1.76, -2.06, CAFE },
		{ "Tapon", "caja", 1.06, 1.42, 0.7, 0, 1.76, -2.07, CAFE },
		{ "Tapon", "caja", 1.3, 1.24, 0.72, 0, 1.76, -2.08, BORDE },
		{ "Tapon", "caja", 1.16, 0.78, 0.1, 0, 1.76, -2.45, TAPA },
		{ "Tapon", "caja", 0.8, 1.1, 0.1, 0, 1.76, -2.46, TAPA },
		{ "Tapon", "caja", 0.34, 0.3, 0.1, 0, 1.96, -2.5, 0xA5734B },
		{ "Tapon", "caja", 0.2, 0.18, 0.1, 0.38, 1.58, -2.49, BORDE, esp = true },
		{ "MandibulaD", "linea", 0.26, 1.36, -2.4, 0.36, 1.3, -2.74, 0.2, OSCURO, esp = true },
		{ "MandibulaD", "linea", 0.36, 1.3, -2.74, 0.08, 1.28, -2.94, 0.15, OSCURO, esp = true },
		{ "AntenaD", "linea", 0.42, 2.05, -1.95, 1.0, 2.6, -2.35, 0.12, CAFE, esp = true },
		{ "AntenaD", "linea", 1.0, 2.6, -2.35, 1.08, 2.2, -3.2, 0.11, CANELA, esp = true },
		-- abdomen: placas café estiradas y, entre ellas, la bolsa amarilla a punto de reventar
		{ "Gaster", "caja", 0.96, 0.86, 0.36, 0, 1.64, 1.5, CAFE },
		{ "Gaster", "caja", 1.34, 1.24, 1.5, 0, 1.56, 2.3, GOMA },
		{ "Gaster", "caja", 0.94, 1.5, 1.2, 0, 1.6, 2.34, MIEL },
		{ "Gaster", "caja", 1.44, 0.98, 0.5, 0, 1.84, 1.88, CAFE },
		{ "Gaster", "caja", 1.06, 0.2, 0.5, 0, 2.4, 1.89, PLACA },
		{ "Gaster", "caja", 1.6, 1.06, 0.62, 0, 1.88, 2.54, CAFE },
		{ "Gaster", "caja", 1.18, 0.22, 0.62, 0, 2.5, 2.55, PLACA },
		{ "Gaster", "caja", 0.06, 0.5, 0.1, 0.8, 1.62, 2.48, GOMA, rx = 24, esp = true },
		{ "Gaster", "caja", 0.06, 0.34, 0.08, 0.72, 1.62, 1.86, GOMA, rx = -20, esp = true },
		{ "Gaster", "caja", 0.09, 0.05, 0.5, 0.16, 2.61, 2.5, GOMA, ry = 20 },
		{ "Cola", "caja", 1.2, 1.14, 0.6, 0, 1.6, 3.2, GOMA },
		{ "Cola", "caja", 1.42, 0.94, 0.5, 0, 1.84, 3.22, CAFE },
		{ "Cola", "caja", 1.0, 0.18, 0.5, 0, 2.38, 3.21, PLACA },
		{ "Cola", "caja", 1.0, 0.8, 0.34, 0, 1.74, 3.66, OSCURO },
		{ "Cola", "caja", 0.6, 0.5, 0.26, 0, 1.68, 3.92, CAFE },
		{ "Cola", "caja", 0.28, 0.26, 0.2, 0, 1.64, 4.1, GOMA },
		-- lo que queda cuando revienta: pellejos y goma escurriendo
		{ "Jiron", "caja", 0.6, 0.5, 0.4, 0, 1.55, 1.5, MIEL },
		{ "Jiron", "caja", 0.5, 0.1, 0.8, 0, 1.86, 1.86, CAFE, rx = -24 },
		{ "Jiron", "caja", 0.12, 0.44, 0.76, 0.36, 1.5, 1.86, CAFE, ry = 26, esp = true },
		{ "Jiron", "caja", 0.3, 0.7, 0.24, 0.1, 1.1, 1.72, GOMA, rz = 6 },
		-- patas
		{ "PataD1", "linea", 0.38, 1.48, -0.55, 1.35, 2.2, -1.2, 0.23, CLARO, esp = true },
		{ "PataD1", "linea", 1.35, 2.2, -1.2, 2.1, 0.1, -2.05, 0.15, CAFE, esp = true },
		{ "PataD2", "linea", 0.38, 1.48, 0.02, 1.5, 2.25, 0.02, 0.23, CLARO, esp = true },
		{ "PataD2", "linea", 1.5, 2.25, 0.02, 2.45, 0.1, 0.12, 0.15, CAFE, esp = true },
		{ "PataD3", "linea", 0.38, 1.48, 0.55, 1.4, 2.25, 1.3, 0.23, CLARO, esp = true },
		{ "PataD3", "linea", 1.4, 2.25, 1.3, 2.25, 0.1, 2.5, 0.15, CAFE, esp = true },
	},
	pasiva = { nombre = "Última voluntad", texto = "Al morir también revienta (12 / 18 / 26 / 34), si todavía tiene abdomen. Desde Major, su cabeza de tapón quita 25 % del daño de frente." },
	alRecibir = function(A, u, atacante, n)
		if u.forma < 3 or atacante == u then return n end
		local d = A.plano(A.pos(atacante) - A.pos(u))
		return if d.Magnitude > 0.1 and d.Unit:Dot(A.mira(u)) > 0.6 then n * 0.75 else n
	end,
	alMorir = function(A, u)
		if u.mem.sinAbdomen then return end
		local pos, n, s = A.pos(u), u.forma, A.escala(u)
		local r = 6 + n * 1.2
		local piso = A.suelo(pos)
		A.fx("aviso", { pos = piso, radio = r, color = AMARILLO[1], dura = 0.45 })
		A.sonido("siseo", pos, 0.8)
		task.delay(0.45, function()
			A.mostrar(u, "Gaster", false)
			A.mostrar(u, "Cola", false)
			A.mostrar(u, "Jiron", true)
			A.fxPropio(u, "reventon", { pos = piso + Vector3.new(0, 1.2 * s, 0), radio = r, s = s })
			for _, v in A.enemigos(u, pos, r) do
				A.danar(u, v, ({ 12, 18, 26, 34 })[n], "REVENTÓN", { empuje = 0 })
				A.estado(v, "lenta", 3, 0.4, u)
				A.estado(v, "veneno", 3, 3 + n, u)
			end
		end)
	end,
	poses = {
		-- le da la espalda a la enemiga, junta las patas y exprime el abdomen
		exprimir = {
			{ 0 },
			{ 0.22, Cuerpo = { 0, -0.2, 0.3, 6, 150, 0 }, Gaster = { 18, 0, 0 }, Cola = { 20, 0, 0 } },
			{ 0.32, Cuerpo = { 0, -0.5, 0.4, 12, 180, 0 }, Gaster = { 30, 0, 0 }, Cola = { 42, 0, 0 }, Patas3 = { 0, -18, 0 } },
			{ 0.42, Cuerpo = { 0, 0.3, -0.9, -14, 180, 0 }, Gaster = { -14, 0, 0 }, Cola = { -12, 0, 0 }, Cabeza = { 14, 0, 0 } },
			{ 0.6, Cuerpo = { 0, 0.2, -0.7, -10, 180, 0 }, Gaster = { -10, 0, 0 }, Cola = { 6, 0, 0 } },
			{ 0.95 },
		},
		-- se encoge y tiembla cada vez más rápido hasta que truena
		apretar = {
			{ 0 },
			{ 0.2, Cuerpo = { 0, 0.3, 0, 10, 0, 0 }, Gaster = { 30, 0, 0 }, Cola = { 30, 0, 0 }, Mandibulas = 30 },
			{ 0.32, Cuerpo = { 0.18, 0.4, 0, 14, 0, 4 }, Gaster = { 40, 10, 0 }, Cola = { 40, 0, 0 }, Mandibulas = 35 },
			{ 0.44, Cuerpo = { -0.18, 0.5, 0, 16, 0, -4 }, Gaster = { 46, -10, 0 }, Cola = { 46, 0, 0 }, Mandibulas = 40 },
			{ 0.54, Cuerpo = { 0.2, 0.6, 0, 18, 0, 5 }, Gaster = { 52, 12, 0 }, Cola = { 50, 0, 0 }, Mandibulas = 45 },
			{ 0.63, Cuerpo = { -0.2, 0.7, 0, 20, 0, -5 }, Gaster = { 58, -12, 0 }, Cola = { 54, 0, 0 }, Mandibulas = 50 },
			{ 0.71, Cuerpo = { 0.22, 0.75, 0, 22, 0, 6 }, Gaster = { 62, 14, 0 }, Cola = { 58, 0, 0 }, Mandibulas = 50 },
			{ 0.79, Cuerpo = { -0.22, 0.8, 0, 24, 0, -6 }, Gaster = { 66, -14, 0 }, Cola = { 60, 0, 0 }, Mandibulas = 55 },
			{ 0.9, Cuerpo = { 0, 0.9, 0, 28, 0, 0 }, Gaster = { 70, 0, 0 }, Cola = { 62, 0, 0 }, Mandibulas = 60 },
			{ 1.0, Cuerpo = { 0, -0.6, -0.8, -20, 0, 0 }, Cabeza = { -14, 0, 0 }, Antenas = { 40, 0, 0 } },
			{ 1.5, Cuerpo = { 0, -0.5, -0.5, -10, 0, 0 }, Cabeza = { -10, 0, 0 } },
			{ 1.9 },
		},
	},
	fx = {
		-- hebras de goma entre el piso y la pegada; se adelgazan al estirarse
		hebras = function(C, p)
			local r = C.raiz(p.modelo)
			if not r then return end
			local s = p.modelo:GetAttribute("Escala") or 1
			local hilos = {}
			for i = 1, 5 do
				hilos[i] = {
					q = C.pieza({ Size = Vector3.one * 0.1, Color = AMARILLO[i % 3 + 1], Transparency = 0.08 }),
					a = Vector3.new(C.azar:NextNumber(-1.6, 1.6), -0.2, C.azar:NextNumber(-1.6, 1.6)),
					b = CFrame.new(C.azar:NextNumber(-0.9, 0.9) * s, C.azar:NextNumber(-0.9, 0.3) * s, C.azar:NextNumber(-1.8, 1.8) * s),
					g = C.azar:NextNumber(0.3, 0.55),
				}
			end
			local plasta = C.pieza({ Size = Vector3.new(4, 0.24, 4), Color = AMARILLO[2], Position = p.punto - Vector3.new(0, 0.2, 0), Transparency = 0.15 })
			C.cuadros(p.dura, function(k)
				if not r.Parent then error("ya no") end
				for _, h in hilos do
					local de, a = p.punto + h.a, (r.CFrame * h.b).Position
					local d = (a - de).Magnitude
					local g = math.clamp(h.g * 5 / math.max(d, 2), 0.1, 0.8) * (if k > 0.85 then (1 - k) / 0.15 else 1)
					h.q.Size = Vector3.new(math.max(g, 0.05), math.max(g, 0.05), d)
					h.q.CFrame = CFrame.lookAt((de + a) / 2, a + Vector3.new(0, 0.01, 0.01))
				end
				plasta.Transparency = 0.15 + 0.85 * math.max(0, k - 0.8) / 0.2
			end, function()
				plasta:Destroy()
				for _, h in hilos do h.q:Destroy() end
			end)
		end,
		-- la bolsa se hincha entre las placas antes de tronar
		hinchar = function(C, p)
			local r = C.raiz(p.modelo)
			if not r then return end
			local s = p.modelo:GetAttribute("Escala") or 1
			local bolsas = {}
			for i, l in { { 0, -0.1, 2.1, 1.7 }, { 0.8, -0.2, 1.9, 1.1 }, { -0.8, -0.2, 1.9, 1.1 }, { 0, 0.5, 1.7, 1.0 } } do
				bolsas[i] = { q = C.pieza({ Size = Vector3.one * 0.1, Color = AMARILLO[i % 3 + 1], Transparency = 0.12, Position = r.Position }), l = l }
			end
			C.cuadros(p.dura, function(k)
				if not r.Parent then error("ya no") end
				local late = 1 + math.sin(k * k * 60) * 0.1
				for _, b in bolsas do
					b.q.Size = Vector3.one * (0.2 + b.l[4] * k * 1.25) * late * s
					b.q.CFrame = r.CFrame * CFrame.new(b.l[1] * s * (0.5 + k * 0.6), b.l[2] * s, b.l[3] * s) * CFrame.Angles(0.3, 0.6, 0)
				end
			end, function() for _, b in bolsas do b.q:Destroy() end end)
		end,
		-- el reventón: goterones que vuelan en arco, caen y se quedan embarrados
		reventon = function(C, p)
			C.temblar(1.6 * math.min(1.4, p.s), p.pos)
			C.sonido("romper", p.pos, 0.7)
			C.sonido("muerte", p.pos, 0.6)
			local piso = p.pos.Y - 1.2 * p.s
			C.efectos.estallido({ pos = p.pos, color = { Color3.fromRGB(84, 50, 30), Color3.fromRGB(42, 26, 18) }, n = 12, fuerza = 30, tam = 0.5 * p.s, dura = 0.8 })
			for i = 1, 34 do
				local a, d = i / 34 * math.pi * 2 * 5, p.radio * math.sqrt(C.azar:NextNumber(0.03, 1))
				local meta = Vector3.new(p.pos.X + math.cos(a) * d, piso + 0.12 + i * 0.004, p.pos.Z + math.sin(a) * d)
				local g = C.azar:NextNumber(0.5, 1.15) * math.sqrt(p.s)
				local q = C.pieza({ Size = Vector3.one * g, Color = AMARILLO[i % 3 + 1], Position = p.pos })
				local alto = C.azar:NextNumber(2, 6)
				C.cuadros(C.azar:NextNumber(0.25, 0.5), function(k)
					q.CFrame = CFrame.new(p.pos:Lerp(meta, k) + Vector3.new(0, 4 * alto * k * (1 - k), 0)) * CFrame.Angles(k * 5, a, 0)
				end, function()
					q.CFrame = CFrame.new(meta) * CFrame.Angles(0, a, 0)
					q.Size = Vector3.new(g * 2.1, 0.2, g * 1.7)
					C.tween(q, 2.6, { Transparency = 1 }, "Quad", "In")
					game.Debris:AddItem(q, 2.7)
				end)
			end
		end,
	},
	habilidades = {
		{ nombre = "Pegamento amarillo", texto = "Se voltea y exprime el abdomen: 20 / 27 / 36 al frente. Quedan atadas con goma 2.8 s: si se alejan, las regresa de un jalón y les quema. Le cuesta 6 % de su vida.",
			espera = 7, carga = 0.42, rango = 9,
			cuando = function(A, u) return not u.mem.sinAbdomen and u.hum.Health > u.hum.MaxHealth * 0.2 end,
			aviso = function(A, u)
				if u.mem.sinAbdomen then return end
				A.pose(u, "exprimir")
				A.sonido("poner", u, 0.6)
			end,
			usar = function(A, u, n)
				if u.mem.sinAbdomen then
					A.texto(u, "¡Sin abdomen!", AMARILLO[1])
					return false
				end
				local largo, m = 11 + n * 2, A.mira(u)
				gastar(u, 0.06, 0.04)
				A.ocupar(u, 0.35)
				A.fx("cono", { pos = A.pos(u) + m * A.escala(u), dir = m, largo = largo, grados = 60, color = AMARILLO, n = 18 + n * 4, tam = 0.65 * A.escala(u), alto = 1.4 })
				A.sonido("siseo", u, 0.6)
				A.sonido("romper", u, 1.6)
				for _, v in A.enCono(u, largo, 60) do
					A.danar(u, v, ({ 20, 27, 36 })[n], "PEGAMENTO", { empuje = 0 })
					if A.viva(v) then pegar(A, u, v, n, A.suelo(A.pos(v)), 2.8) end
				end
			end },
		{ nombre = "¡Reventar!", texto = "Se hincha 0.9 s (puede correr hacia ti) y truena: 46 / 62 en el centro, la mitad en la orilla, y pega al piso a las de junto. 30 % más a las que ya tenían goma. Pierde 60 % de su vida y 7 s de abdomen.",
			espera = 22, carga = 0.9, rango = 6,
			cuando = function(A, u)
				if u.mem.sinAbdomen then return false end
				local cerca = A.enemigos(u, A.pos(u), 8)
				return #cerca >= 2 or u.hum.Health < u.hum.MaxHealth * 0.5 or (cerca[1] ~= nil and estaPegada(u, cerca[1]) and cerca[1].hum.Health < 80)
			end,
			aviso = function(A, u, n)
				if u.mem.sinAbdomen then return end
				A.pose(u, "apretar")
				A.estado(u, "rapida", 0.9, 0.3, u)
				A.fxPropio(u, "hinchar", { modelo = u.modelo, dura = 0.9 })
				A.charco(u, { pos = A.pies(u), radio = 9 + n * 1.5, dura = 0.9, sigue = u, tipo = "anillo", color = AMARILLO[1], alfa = 0.1 })
				local serie = u.serie
				task.spawn(function()
					for i = 1, 6 do
						if not A.viva(u) or u.serie ~= serie then return end
						A.sonido("aviso", u, 0.8 + i * 0.2)
						task.wait(0.24 - i * 0.025)
					end
				end)
			end,
			usar = function(A, u, n)
				if u.mem.sinAbdomen then
					A.texto(u, "¡Sin abdomen!", AMARILLO[1])
					return false
				end
				local serie, r, pos, pies = u.serie, 9 + n * 1.5, A.pos(u), A.pies(u)
				u.mem.sinAbdomen = true
				A.mostrar(u, "Gaster", false)
				A.mostrar(u, "Cola", false)
				A.mostrar(u, "Jiron", true)
				A.fxPropio(u, "reventon", { pos = pies + Vector3.new(0, 1.2 * A.escala(u), 0), radio = r, s = A.escala(u) })
				gastar(u, 0.6, 0.05)
				A.ocupar(u, 0.7)
				for _, v in A.enemigos(u, pos, r) do
					local lejos = math.max(0, A.plano(A.pos(v) - pos).Magnitude - A.radio(v))
					local dano = ({ 0, 46, 62 })[n] * (1 - 0.5 * math.min(1, lejos / r))
					if estaPegada(u, v) then dano *= 1.3 end
					A.danar(u, v, dano, "¡PUM!", { empuje = 0 })
					if A.viva(v) then
						A.estado(v, "veneno", 4, 3 + n, u)
						if lejos < 5 then A.estado(v, "enredada", 1.1, nil, u) end
						pegar(A, u, v, n, A.suelo(A.pos(v)), 2.8)
					end
				end
				A.charco(u, { pos = pies, radio = r * 0.7, dura = 5, color = AMARILLO[2], alfa = 0.25, enemiga = function(v) A.estado(v, "lenta", 0.8, 0.45, u) end })
				-- más ligera mientras le vuelve a crecer
				A.estado(u, "rapida", SIN_ABDOMEN, 0.25, u)
				task.delay(SIN_ABDOMEN, function()
					if not A.viva(u) or u.serie ~= serie then return end
					u.mem.sinAbdomen = nil
					A.mostrar(u, "Jiron", false)
					A.mostrar(u, "Gaster", true)
					A.mostrar(u, "Cola", true)
					A.sonido("evolucionar", u, 1.3)
					A.fx("aura", { modelo = u.modelo, color = AMARILLO[1], n = 8 })
				end)
			end },
	},
}
