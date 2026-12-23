-- La hormiga que explota: una bolsa de pegamento con patas. Puede reventar una vez por vida.
local CANELA, CLARO, CAFE, OSCURO = 0x9B4627, 0xBF6734, 0x602E21, 0x2E1B1A
local GOMA, MIEL, TAPA, PLACA = 0xF2C51D, 0xD99A12, 0x803825, 0x843A22
local AMARILLO = { Color3.fromRGB(250, 208, 40), Color3.fromRGB(228, 168, 20), Color3.fromRGB(255, 228, 110) }
-- por forma: Soldado, Major, Supermajor
local INFLA = 1.5 -- segundos inflándose; si la matan antes, no explota
local RADIO, DANO = { 9, 11.5, 14 }, { 45, 60, 80 } -- el daño es para la que está pegada; mientras más lejos, menos (hasta la mitad)
local QUEDA, LENTA, FRENO = 0.2, 1.33, 0.45 -- vida que le queda, y cuánto tiempo y qué tan lenta anda después
local CHARCO, CHARCO_RADIO = { 3, 4, 5 }, { 7, 9.5, 12 }
local CHARCO_FRENO, CHARCO_DANO = 0.35, 4 -- fracción de velocidad y vida por segundo; no se suma con otro charco

-- con o sin la bolsa de pegamento
local function reventada(A, u, si)
	u.mem.exploto = si
	A.mostrar(u, "Gaster", not si)
	A.mostrar(u, "Cola", not si)
	A.mostrar(u, "Jiron", si)
end

return {
	nombre = "Hormiga explosiva", cientifico = "Colobopsis explodens", rol = "Control",
	lema = "Una vez por vida: ¡PUM!",
	real = "Vive en las copas de los árboles del sureste de Asia. Ante una intrusa, las obreras chicas aprietan el abdomen hasta que se rompe: mueren, pero la bañan de pegamento amarillo tóxico. Las grandes no explotan: su cabeza chata es el tapón que cierra la entrada del nido.",
	stats = { vida = 1.22, dano = 1, velocidad = 1.02, espera = 0.95 },
	crece = { Cabeza = { 0.9, 0.96, 1.2, 1.34 }, Tapon = { 0.02, 0.02, 0.89, 0.99 }, Gaster = { 0.84, 1, 1.1, 1.21 } },
	articulaciones = {
		Cabeza = { 0, 1.7, -1.15 }, Tapon = { 0, 1.72, -1.95 }, Gaster = { 0, 1.55, 1.35 }, Cola = { 0, 1.68, 2.85 },
		MandibulaD = { 0.26, 1.36, -2.35 }, AntenaD = { 0.42, 2.05, -1.95 }, Jiron = { 0, 1.55, 1.35 },
	},
	padres = { Tapon = "Cabeza" },
	ocultos = { "Jiron" },
	modelo = {
		-- Tórax delgado, sin marcas de resina.
		{ "Torax", "caja", 0.82, 0.7, 1.7, 0, 1.6, 0, CANELA },
		{ "Torax", "caja", 0.94, 0.6, 0.74, 0, 1.74, -0.58, CLARO, rx = -6 },
		{ "Torax", "caja", 0.66, 0.3, 1.3, 0, 1.98, 0.02, CLARO },
		{ "Torax", "caja", 0.7, 0.56, 0.5, 0, 1.62, 0.72, CAFE, rx = 16 },

		{ "Torax", "caja", 0.36, 0.38, 0.44, 0, 1.66, -1.06, CAFE },
		{ "Torax", "caja", 0.42, 0.58, 0.2, 0, 1.64, 1.08, CAFE },
		{ "Torax", "caja", 0.26, 0.26, 0.44, 0, 1.5, 1.22, OSCURO },
		-- cabeza
		{ "Cabeza", "caja", 1.06, 0.86, 1.14, 0, 1.72, -1.72, CANELA },
		{ "Cabeza", "caja", 0.87, 0.19, 0.85, 0, 2.18, -1.69, TAPA },
		{ "Cabeza", "caja", 0.7, 0.44, 0.24, 0, 1.56, -2.3, CAFE },
		{ "Cabeza", "caja", 0.2, 0.29, 0.3, 0.6, 2.04, -1.52, 0x0C0807, esp = true },

		-- cara de tapón: solo se nota en Major y Supermajor (en las chicas queda escondida dentro de la cabeza)
		-- Frente truncada, lisa y sin manchas que parezcan ojos.
		{ "Tapon", "caja", 1.36, 0.6, 0.81, 0, 1.67, -2.09, CAFE },
		{ "Tapon", "caja", 1.19, 1.06, 0.84, 0, 1.79, -2.1, TAPA },
		{ "Tapon", "caja", 0.9, 1.21, 0.75, 0, 1.79, -2.13, TAPA },
		{ "Tapon", "caja", 0.62, 0.73, 0.16, 0, 1.73, -2.48, CANELA },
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
		{ "Gaster", "caja", 0.09, 0.44, 0.14, 0.79, 1.51, 2.48, GOMA, rx = 24, esp = true },
		{ "Gaster", "caja", 1.32, 0.85, 0.16, 0, 1.95, 2.18, GOMA },
		{ "Gaster", "caja", 0.88, 0.13, 0.12, 0, 2.36, 2.19, MIEL },
		{ "Cola", "caja", 1.2, 1.14, 0.6, 0, 1.6, 3.2, GOMA },
		{ "Cola", "caja", 1.42, 0.94, 0.5, 0, 1.84, 3.22, CAFE },
		{ "Cola", "caja", 1.0, 0.18, 0.5, 0, 2.38, 3.21, PLACA },
		{ "Cola", "caja", 1.0, 0.8, 0.34, 0, 1.74, 3.66, OSCURO },
		{ "Cola", "caja", 0.6, 0.5, 0.26, 0, 1.68, 3.92, CAFE },
		{ "Cola", "caja", 0.28, 0.26, 0.2, 0, 1.64, 4.1, GOMA },
		-- El primer anillo queda abierto alrededor de un sello de resina.
		{ "Jiron", "caja", 0.86, 0.72, 0.45, 0, 1.58, 1.53, OSCURO },
		{ "Jiron", "caja", 0.7, 0.54, 0.2, 0, 1.56, 1.81, MIEL },
		{ "Jiron", "caja", 0.76, 0.16, 0.58, 0, 1.95, 1.65, PLACA, rx = -14 },
		{ "Jiron", "caja", 0.16, 0.52, 0.61, 0.44, 1.57, 1.72, CAFE, ry = 19, esp = true },
		{ "Jiron", "caja", 0.43, 0.22, 0.12, -0.1, 1.58, 1.93, GOMA },
		{ "Jiron", "caja", 0.17, 0.46, 0.17, 0.19, 1.28, 1.87, GOMA },
		{ "Jiron", "caja", 0.24, 0.21, 0.22, 0.19, 1.05, 1.87, MIEL },
		-- patas
		{ "PataD1", "linea", 0.38, 1.48, -0.55, 1.35, 2.2, -1.2, 0.21, CANELA, esp = true },
		{ "PataD1", "linea", 1.35, 2.2, -1.2, 2.1, 0.1, -2.05, 0.15, CAFE, esp = true },
		{ "PataD2", "linea", 0.38, 1.48, 0.02, 1.5, 2.25, 0.02, 0.21, CANELA, esp = true },
		{ "PataD2", "linea", 1.5, 2.25, 0.02, 2.45, 0.1, 0.12, 0.15, CAFE, esp = true },
		{ "PataD3", "linea", 0.38, 1.48, 0.55, 1.4, 2.25, 1.3, 0.21, CANELA, esp = true },
		{ "PataD3", "linea", 1.4, 2.25, 1.3, 2.25, 0.1, 2.5, 0.15, CAFE, esp = true },
	},
	pasiva = { nombre = "Cabeza de tapón", texto = "Desde Major, su cabeza chata quita 25 % del daño de frente." },
	alRecibir = function(A, u, atacante, n)
		if u.forma < 3 or atacante == u then return n end
		local d = A.plano(A.pos(atacante) - A.pos(u))
		return if d.Magnitude > 0.1 and d.Unit:Dot(A.mira(u)) > 0.6 then n * 0.75 else n
	end,
	poses = {
		-- se encoge y tiembla cada vez más rápido hasta que truena
		apretar = {
			{ 0 },
			{ 0.2, Cuerpo = { 0, 0.3, 0, 10, 0, 0 }, Gaster = { 30, 0, 0 }, Cola = { 30, 0, 0 }, Mandibulas = 30 },
			{ 0.32, Cuerpo = { 0.18, 0.4, 0, 14, 0, 4 }, Gaster = { 40, 10, 0 }, Cola = { 40, 0, 0 }, Mandibulas = 35 },
			{ 0.44, Cuerpo = { -0.18, 0.5, 0, 16, 0, -4 }, Gaster = { 46, -10, 0 }, Cola = { 46, 0, 0 }, Mandibulas = 40 },
			{ 0.54, Cuerpo = { 0.2, 0.6, 0, 18, 0, 5 }, Gaster = { 52, 12, 0 }, Cola = { 50, 0, 0 }, Mandibulas = 45 },
			{ 0.63, Cuerpo = { -0.2, 0.7, 0, 20, 0, -5 }, Gaster = { 58, -12, 0 }, Cola = { 54, 0, 0 }, Mandibulas = 50 },
			{ 0.71, Cuerpo = { 0.22, 0.75, 0, 22, 0, 6 }, Gaster = { 62, 14, 0 }, Cola = { 58, 0, 0 }, Mandibulas = 50 },
			{ 0.79, Patas3 = { 0, -12, 0 }, Cuerpo = { -0.22, 0.8, 0, 24, 0, -6 }, Gaster = { 66, -14, 0 }, Cola = { 60, 0, 0 }, Mandibulas = 55 },
			{ 0.9, Antenas = { 22, 0, 0 }, Patas3 = { 0, -20, 0 }, Cuerpo = { 0, 0.9, 0, 28, 0, 0 }, Gaster = { 70, 0, 0 }, Cola = { 62, 0, 0 }, Mandibulas = 60 },
			{ 0.96, Cuerpo = { 0, -0.6, -0.8, -20, 0, 0 }, Cabeza = { -14, 0, 0 }, Antenas = { 40, 0, 0 } },
			{ 1.17, Cuerpo = { 0, -0.1, -0.3, -10, 0, 0 }, Cabeza = { -10, 0, 0 } },
			{ 1.52 },
		},
	},
	fx = {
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
				local late = 1 + math.sin(k * k * 60) * 0.085 + 0.14 * k^6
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
			-- un solo charco redondeado: manchas encimadas, con la orilla más oscura, brillos y burbujas
			local r, centro = p.resina, Vector3.new(p.pos.X, piso, p.pos.Z)
			local manchas = {} -- { pieza, a dónde llega, radio, alto }
			local function mancha(x, z, radio, alto, color, brillo)
				local q = C.pieza({ Shape = Enum.PartType.Cylinder, Size = Vector3.one * 0.05, Position = p.pos, Color = color, Reflectance = brillo or 0 })
				table.insert(manchas, { q, Vector3.new(x, 0, z), radio, alto })
			end
			local ORILLA, RESINA, LUZ = Color3.fromRGB(128, 80, 24), Color3.fromRGB(190, 128, 32), Color3.fromRGB(236, 182, 66)
			mancha(0, 0, 0.78 * r, 0.2, ORILLA)
			mancha(0, 0, 0.72 * r, 0.32, RESINA, 0.04)
			for i = 1, 11 do
				local a, gordo = (i + C.azar:NextNumber(-0.25, 0.25)) / 11 * math.pi * 2, C.azar:NextNumber(0.2, 0.32) * r
				local d = C.azar:NextNumber(0.92, 1) * r - gordo
				-- cada una a su altura, para que no parpadeen al encimarse
				mancha(math.cos(a) * d, math.sin(a) * d, gordo, 0.2 + i * 0.006, ORILLA)
				mancha(math.cos(a) * (d - 0.03 * r), math.sin(a) * (d - 0.03 * r), gordo * 0.8, 0.32 + i * 0.006, RESINA, 0.04)
			end
			for i = 1, 5 do
				local a, d = i * 2.4 + C.azar:NextNumber(-0.4, 0.4), C.azar:NextNumber(0.15, 0.62) * r
				mancha(math.cos(a) * d, math.sin(a) * d, C.azar:NextNumber(0.07, 0.16) * r, 0.4 + i * 0.006, LUZ, 0.12)
			end
			local burbujas = {}
			for i = 1, 7 do
				local a, d, g = C.azar:NextNumber(0, 6.28), C.azar:NextNumber(0.1, 0.8) * r, C.azar:NextNumber(0.05, 0.09) * r
				local q = C.pieza({ Shape = Enum.PartType.Ball, Size = Vector3.one * 0.05, Color = LUZ, Reflectance = 0.1, Position = centro + Vector3.new(math.cos(a) * d, 0.34, math.sin(a) * d) })
				burbujas[i] = { q, g, i * 0.9 }
			end
			local ACOSTADA, dura = CFrame.Angles(0, 0, math.pi / 2), p.dura
			C.cuadros(dura, function(k)
				local t = k * dura
				local f = 0.06 + 0.94 * (1 - (1 - math.min(1, t / 0.5)) ^ 3)
				local seca = math.clamp((dura - t) / 0.55, 0, 1) -- al final se encoge y se hunde
				if t < 0.6 or seca < 1 then
					f *= 0.75 + 0.25 * seca
					for _, b in manchas do
						local alto = math.max(0.05, b[4] * math.min(1, f) * seca)
						b[1].Size = Vector3.new(alto, b[3] * 2 * f, b[3] * 2 * f)
						b[1].CFrame = CFrame.new(centro + b[2] * f + Vector3.new(0, alto / 2, 0)) * ACOSTADA
						b[1].Transparency = (1 - seca) ^ 2
					end
				end
				for _, b in burbujas do
					local crece = ((t + b[3]) % 1.3) / 1.3 -- sale, se infla y truena
					b[1].Size = Vector3.one * math.max(0.05, b[2] * 2 * crece * seca)
					b[1].Transparency = if t < 0.45 or crece > 0.94 then 1 else 0.1
				end
			end, function()
				for _, b in manchas do b[1]:Destroy() end
				for _, b in burbujas do b[1]:Destroy() end
			end)
			for i = 1, 24 do
				local a, d = i * 2.4, p.resina * 0.92 * math.sqrt(C.azar:NextNumber(0.03, 1))
				local meta = Vector3.new(p.pos.X + math.cos(a) * d, piso + 0.44 + i * 0.002, p.pos.Z + math.sin(a) * d)
				local g = C.azar:NextNumber(0.5, 1.15) * math.sqrt(p.s)
				local q = C.pieza({ Size = Vector3.one * g, Color = AMARILLO[i % 3 + 1], Position = p.pos })
				local alto = C.azar:NextNumber(2, 6)
				C.cuadros(C.azar:NextNumber(0.25, 0.5), function(k)
					q.Size = Vector3.new(g, g, g * (1 + 1.2 * math.sin(k * math.pi)))
					q.CFrame = CFrame.new(p.pos:Lerp(meta, k) + Vector3.new(0, 4 * alto * k * (1 - k), 0)) * CFrame.Angles(k * 5, a, 0)
				end, function()
					q.CFrame = CFrame.new(meta) * CFrame.Angles(0, a, 0)
					q.Size = Vector3.new(g * 1.25, 0.12, g * 1.65)
					C.tween(q, 0.42, { Transparency = 1 }, "Quad", "In")
					game.Debris:AddItem(q, 0.55)
				end)
			end
		end,
	},
	habilidades = {
		{ nombre = "¡Reventar!", texto = "Una vez por vida. Se infla 1.5 s (puedes caminar; si te matan antes, no explota) y truena: 45 / 60 / 80 a la que está pegada y menos a las que están lejos. Deja un charco que frena y quema poquito a las enemigas 3 / 4 / 5 s. Mientras más grande, más radio y más charco. No te mueres: quedas con 20 % de vida, lenta 1.3 s y sin abdomen.",
			espera = 9999, cortada = 2, carga = INFLA, rango = 6,
			puede = function(A, u)
				if u.forma == 1 then return false end
				if not u.mem.exploto then return true end
				if u.jugador and u.jugador:GetAttribute("LabSinEsperas") then -- solo para probar
					reventada(A, u, false)
					return true
				end
				A.texto(u, "¡YA NO TENGO ABDOMEN!", AMARILLO[1])
				return false
			end,
			cuando = function(A, u)
				if u.mem.exploto then return false end
				return #A.enemigos(u, A.pos(u), 9) >= 2 or u.hum.Health < u.hum.MaxHealth * 0.5
			end,
			aviso = function(A, u, n)
				A.pose(u, "apretar", 1 / INFLA)
				A.fxPropio(u, "hinchar", { modelo = u.modelo, dura = INFLA })
				A.charco(u, { pos = A.pies(u), radio = RADIO[n], dura = INFLA, sigue = u, tipo = "anillo", color = AMARILLO[1], alfa = 0.1 })
				local serie = u.serie
				task.spawn(function()
					for i = 1, 8 do
						if not A.viva(u) or u.serie ~= serie then return end
						A.sonido("aviso", u, 0.8 + i * 0.16)
						task.wait(0.28 - i * 0.022)
					end
				end)
			end,
			usar = function(A, u, n)
				local r, pos, pies = RADIO[n], A.pos(u), A.pies(u)
				reventada(A, u, true)
				A.fxPropio(u, "reventon", { pos = pies + Vector3.new(0, 1.2 * A.escala(u), 0), radio = r, resina = CHARCO_RADIO[n], dura = CHARCO[n], s = A.escala(u) })
				u.hum.Health = math.min(u.hum.Health, u.hum.MaxHealth * QUEDA)
				A.estado(u, "lenta", LENTA, FRENO, u)
				A.ocupar(u, 0.7)
				for _, v in A.enemigos(u, pos, r) do
					local lejos = math.max(0, A.plano(A.pos(v) - pos).Magnitude - 2 * (A.radio(v) + A.radio(u))) -- de cuerpo a cuerpo, no de centro a centro
					A.danar(u, v, DANO[n] * (1 - 0.5 * math.min(1, lejos / r)), "¡PUM!", { empuje = 0 })
				end
				-- este solo pega (alfa = 1): el que se ve lo pinta "reventon"
				A.charco(u, { pos = pies, radio = CHARCO_RADIO[n], dura = CHARCO[n], alfa = 1, enemiga = function(v)
					A.estado(v, "lenta", 0.8, CHARCO_FRENO, u)
					A.estado(v, "veneno", 0.8, CHARCO_DANO, u)
				end })
			end },
	},
}
