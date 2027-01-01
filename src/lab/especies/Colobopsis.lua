-- La hormiga que explota: una bolsa de pegamento con patas. Después de reventar, el abdomen se rehace a mordidas.
local CANELA, CLARO, CAFE, OSCURO = 0x9B4627, 0xBF6734, 0x602E21, 0x2E1B1A
local GOMA, MIEL, TAPA, PLACA = 0xF2C51D, 0xD99A12, 0x803825, 0x843A22
local AMARILLO = { Color3.fromRGB(250, 208, 40), Color3.fromRGB(228, 168, 20), Color3.fromRGB(255, 228, 110) }
-- por forma: Soldado, Major, Supermajor
local INFLA, IMPULSO = 1.5, 0.2 -- segundos inflándose (si la matan antes, no explota) y cuánto más rápido corre mientras
local MORDIDAS = 10 -- mordidas atinadas para volver a explotar
local BROTE, CURVA, CRECE = 0.05, 1.3, 0.3 -- el abdomen sale casi de la nada y crece de menos a más (10 % a la 1ª, 44 % a la 5ª, 76 % a la 8ª); segundos que tarda cada estirón
local RADIO, DANO = { 9, 11.5, 14 }, { 45, 75, 110 } -- el daño es para la que está pegada; mientras más lejos, menos (hasta la mitad)
local QUEDA, LENTA, FRENO = 0.2, 2, 0.45 -- vida que le queda, y cuánto tiempo y qué tan lenta anda después
local CHARCO, CHARCO_RADIO = { 3, 4, 5 }, { 7, 9.5, 12 }
local CHARCO_FRENO, CHARCO_DANO = 0.35, 4 -- fracción de velocidad y vida por segundo; no se suma con otro charco

-- achica o agranda el abdomen desde donde se une al tórax. k = 1 es su tamaño normal
local function escalarAbdomen(u, k)
	local piezas = u.mem.abdomen
	if not piezas then -- medidas originales; al cambiar de forma o renacer, el cuerpo y u.mem son nuevos
		piezas = {}
		for _, p in u.modelo:GetChildren() do
			local g = p:GetAttribute("Grupo")
			local union = (g == "Gaster" or g == "Cola") and p:FindFirstChildWhichIsA("JointInstance")
			if union then table.insert(piezas, { p = p, tam = p.Size, union = union, c0 = union.C0, c1 = union.C1 }) end
		end
		u.mem.abdomen = piezas
	end
	u.mem.tamano = k
	for _, x in piezas do
		x.p.Size = x.tam * k
		local c0 = if x.union.Name == "Lab_Gaster" then x.c0 else x.c0.Rotation + x.c0.Position * k -- el tórax no cambia de tamaño
		local c1 = x.c1.Rotation + x.c1.Position * k
		if x.union.Name == "Lab_Cola" then -- LabCliente guarda el C0 de cada articulación para las poses: solo lo vuelve a leer si llega una nueva
			local nueva = x.union:Clone()
			nueva.C0, nueva.C1 = c0, c1
			x.union:Destroy()
			nueva.Parent = x.p
			x.union = nueva
		else
			x.union.C0, x.union.C1 = c0, c1
		end
	end
end

-- cuántas mordidas lleva de abdomen: 0 = recién reventada, MORDIDAS = entero (u.mem.lleva vuelve a nil)
local function abdomen(A, u, lleva, suave)
	local k = BROTE + (1 - BROTE) * (lleva / MORDIDAS) ^ CURVA
	local mem = u.mem
	mem.lleva = if lleva < MORDIDAS then lleva else nil
	mem.estiron = (mem.estiron or 0) + 1 -- lo que venga después corta este estirón
	if suave then
		local vez, desde, pasos = mem.estiron, mem.tamano or k, 5
		task.spawn(function()
			for n = 1, pasos do
				if u.mem ~= mem or mem.estiron ~= vez or not A.viva(u) then return end
				escalarAbdomen(u, if n == pasos then k else desde + (k - desde) * n / pasos)
				if n < pasos then task.wait(CRECE / pasos) end
			end
		end)
	else
		escalarAbdomen(u, k)
	end
	A.mostrar(u, "Gaster", lleva > 0)
	A.mostrar(u, "Cola", lleva > 0)
	A.mostrar(u, "Jiron", k < 0.7) -- la herida se ve hasta que el abdomen nuevo la tapa
end

-- una mordida que sí pegó. Aunque alcance a varias, cuenta una vez
local function rehacer(A, u)
	local vez = u.modelo:GetAttribute("Mordida")
	if not u.mem.lleva or u.mem.vez == vez then return end
	u.mem.vez = vez
	abdomen(A, u, u.mem.lleva + 1, true)
	if not u.mem.lleva then A.recargar(u, 1, 0) end
end

return {
	nombre = "Hormiga explosiva", cientifico = "Colobopsis explodens", rol = "Control",
	lema = "¡PUM! Y a morder para volver a explotar.",
	real = "Vive en las copas de los árboles del sureste de Asia. Ante una intrusa, las obreras chicas aprietan el abdomen hasta que se rompe: mueren, pero la bañan de pegamento amarillo tóxico. Las grandes no explotan: su cabeza chata es el tapón que cierra la entrada del nido.",
	stats = { vida = 0.96, dano = 0.86, velocidad = 1.02, espera = 0.95 },
	formas = { [2] = { vida = 130, dano = 23 }, [3] = { vida = 200, dano = 30 } }, -- a mano: la Soldado todavía no tiene cabeza de tapón, y la Major mordía menos que la Soldado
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
		{ "Cabeza", "caja", 0.15, 0.29, 0.27, 0.545, 1.88, -1.63, 0x0C0807, esp = true },

		-- cara de tapón: solo se nota en Major y Supermajor (en las chicas queda escondida dentro de la cabeza)
		-- Frente truncada, lisa y sin manchas que parezcan ojos.
		{ "Tapon", "caja", 1.34, 0.72, 0.60, 0, 1.77, -2.195, CAFE },
		{ "Tapon", "caja", 1.16, 0.98, 0.72, 0, 1.79, -2.16, TAPA },
		{ "Tapon", "caja", 0.79, 1.115, 0.86, 0, 1.79, -2.07, TAPA },
		{ "Tapon", "caja", 0.82, 0.63, 0.12, 0, 1.79, -2.49, CANELA },
		{ "MandibulaD", "linea", 0.26, 1.36, -2.35, 0.42, 1.18, -2.76, 0.215, OSCURO, esp = true },
		{ "MandibulaD", "linea", 0.42, 1.18, -2.76, 0.145, 1.21, -3.04, 0.175, OSCURO, esp = true },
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
		-- patas compactas: muslo grueso que carga el abdomen, pantorrilla y pie
		{ "PataD1", "linea", 0.38, 1.48, -0.55, 1.28, 2.1, -1.14, 0.29, CANELA, esp = true },
		{ "PataD1", "linea", 1.28, 2.1, -1.14, 1.8, 0.46, -1.66, 0.17, CAFE, esp = true },
		{ "PataD1", "linea", 1.8, 0.46, -1.66, 2.2, 0.09, -2.14, 0.12, OSCURO, esp = true },
		{ "PataD2", "linea", 0.38, 1.48, 0.02, 1.42, 2.14, 0.02, 0.29, CANELA, esp = true },
		{ "PataD2", "linea", 1.42, 2.14, 0.02, 2.08, 0.46, 0.08, 0.17, CAFE, esp = true },
		{ "PataD2", "linea", 2.08, 0.46, 0.08, 2.56, 0.09, 0.14, 0.12, OSCURO, esp = true },
		{ "PataD3", "linea", 0.38, 1.48, 0.55, 1.3, 2.16, 1.22, 0.29, CANELA, esp = true },
		{ "PataD3", "linea", 1.3, 2.16, 1.22, 1.92, 0.46, 2.08, 0.17, CAFE, esp = true },
		{ "PataD3", "linea", 1.92, 0.46, 2.08, 2.36, 0.09, 2.62, 0.12, OSCURO, esp = true },
	},
	pasiva = { nombre = "Cabeza de tapón", texto = "Desde Major, su cabeza chata quita 25 % del daño de frente." },
	alRecibir = function(A, u, atacante, n)
		if u.forma < 3 or atacante == u then return n end
		local d = A.plano(A.pos(atacante) - A.pos(u))
		return if d.Magnitude > 0.1 and d.Unit:Dot(A.mira(u)) > 0.6 then n * 0.75 else n
	end,
	alMorder = rehacer,
	-- en la partida, crecer no le regresa el abdomen
	alEvolucionar = function(A, u, antes) if antes.lleva then abdomen(A, u, antes.lleva) end end,
	alMatar = function(A, u, _, opc) if opc.mordida then rehacer(A, u) end end, -- la mordida que mata también cuenta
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
			-- hasta dónde va a llegar: cubitos sueltos en el piso, discretos, que solo ve quien la controla
			if p.modelo ~= game:GetService("Players").LocalPlayer.Character then return end
			local h = p.modelo:FindFirstChildOfClass("Humanoid")
			local suelo = RaycastParams.new()
			suelo.FilterType = Enum.RaycastFilterType.Include
			suelo.FilterDescendantsInstances = { workspace.Mundo, workspace.Terrain }
			local N, aro = 22, {}
			for i = 1, N do aro[i] = C.pieza({ Size = Vector3.new(0.7, 0.4, 0.7), Color = AMARILLO[1]:Lerp(if i % 2 == 0 then Color3.new() else Color3.new(1, 1, 1), 0.1), Transparency = 0.25, Position = r.Position }) end
			C.cuadros(p.dura, function()
				if not r.Parent or not h or h.Health <= 0 then error("ya no") end
				local o = r.Position
				local bajo = workspace:Raycast(o, Vector3.new(0, -40, 0), suelo)
				local pies = if bajo then bajo.Position.Y else o.Y - 1.6 * s
				for i = 1, N do
					local a = i / N * math.pi * 2
					local x, z = o.X + math.cos(a) * p.radio, o.Z + math.sin(a) * p.radio
					-- sigue rampas y escalones; si ahí hay un muro o un hoyo, se queda a la altura de los pies
					local t = workspace:Raycast(Vector3.new(x, pies + 5, z), Vector3.new(0, -12, 0), suelo)
					aro[i].CFrame = CFrame.new(x, (if t then t.Position.Y else pies) + 0.2, z)
				end
			end, function() for _, q in aro do q:Destroy() end end)
		end,
		-- el reventón: goterones que vuelan en arco, caen y se quedan embarrados
		reventon = function(C, p)
			-- a quien le toca se le mueve fuerte la cámara; a las demás, menos mientras más lejos
			local yo = C.raiz(game:GetService("Players").LocalPlayer.Character)
			if yo and (yo.Position - p.pos).Magnitude < p.radio + 2 * p.s then C.temblar(3) else C.temblar(1.6 * math.min(1.4, p.s), p.pos) end
			C.sonido("romper", p.pos, 0.7)
			C.sonido("muerte", p.pos, 0.6)
			local piso = p.pos.Y - 1.2 * p.s
			-- destello: un solo cubo crema que crece y se borra. Sin neón ni pantalla blanca, para que no lastime
			local luz = C.pieza({ Size = Vector3.one * p.radio * 0.3, Color = Color3.fromRGB(255, 238, 170), Transparency = 0.25, Position = p.pos, Orientation = Vector3.new(0, 45, 0) }, 0.3)
			C.tween(luz, 0.2, { Size = Vector3.one * p.radio * 1.1, Transparency = 1 })
			-- onda en el piso hasta donde pega
			C.efectos.anillo({ pos = Vector3.new(p.pos.X, piso, p.pos.Z), radio = p.radio, color = AMARILLO[3], colonia = p.colonia, tam = math.clamp(p.radio / 9, 1, 1.6), alto = 2.5, dura = 0.45, neon = false, fuerte = true })
			-- goterones que suben derecho: se ven por arriba de las demás aunque esté rodeada
			for i = 1, 6 do
				local a, sube, g = i / 6 * math.pi * 2, (8 + i % 3 * 2.5) * math.sqrt(p.s), 1.1 * math.sqrt(p.s)
				local q = C.pieza({ Size = Vector3.one * g, Color = AMARILLO[i % 3 + 1], Position = p.pos })
				C.cuadros(0.75, function(k)
					q.CFrame = CFrame.new(p.pos + Vector3.new(math.cos(a) * 2.5 * p.s * k, 4 * sube * k * (1 - k), math.sin(a) * 2.5 * p.s * k)) * CFrame.Angles(k * 6, a, 0)
					q.Size = Vector3.one * g * (1 - 0.5 * k)
				end, function() q:Destroy() end)
			end
			C.efectos.estallido({ fuerte = true, pos = p.pos, color = { Color3.fromRGB(84, 50, 30), Color3.fromRGB(42, 26, 18) }, n = 12, fuerza = 30, tam = 0.5 * p.s, dura = 0.8 })
			local gotas = math.max(14, C.pocos(34, p.pos))
			for i = 1, gotas do
				local a, d = i / gotas * math.pi * 2 * 5, p.radio * math.sqrt(C.azar:NextNumber(0.03, 1))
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
		{ nombre = "¡Kabum!", texto = "Se infla 1.5 s (corres 20 % más; si te matan antes, no explota) y truena: 45 / 75 / 110 a la que está pegada y menos a las que están lejos. Deja un charco que frena y quema poquito a las enemigas 3 / 4 / 5 s. Mientras más grande, más radio y más charco. No te mueres: quedas con 20 % de vida, lenta 2 s y sin abdomen. Cada mordida que atinas a una enemiga lo rehace un poco: con 10 vuelves a explotar.",
			espera = 9999, -- no se recarga con tiempo: la regresa rehacer()
			cortada = 2, carga = INFLA, rango = 6,
			puede = function(A, u)
				if u.forma == 1 then return false end
				if not u.mem.lleva then return true end
				if u.jugador and u.jugador:GetAttribute("LabSinEsperas") then -- solo para probar
					abdomen(A, u, MORDIDAS)
					return true
				end
				A.texto(u, "¡ME FALTA ABDOMEN!", AMARILLO[1])
				return false
			end,
			cuando = function(A, u)
				if u.mem.lleva then return false end
				return #A.enemigos(u, A.pos(u), 9) >= 2 or u.hum.Health < u.hum.MaxHealth * 0.5
			end,
			aviso = function(A, u, n)
				A.pose(u, "apretar", 1 / INFLA)
				A.fxPropio(u, "hinchar", { modelo = u.modelo, dura = INFLA, radio = RADIO[n] })
				A.estado(u, "rapida", INFLA, IMPULSO, u)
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
				abdomen(A, u, 0)
				A.fxPropio(u, "reventon", { pos = pies + Vector3.new(0, 1.2 * A.escala(u), 0), radio = r, s = A.escala(u), colonia = u.colonia })
				u.hum.Health = math.min(u.hum.Health, u.hum.MaxHealth * QUEDA)
				A.estado(u, "lenta", LENTA, FRENO, u)
				A.ocupar(u, 0.7)
				for _, v in A.enemigos(u, pos, r) do
					local lejos = math.max(0, A.plano(A.pos(v) - pos).Magnitude - 2 * (A.radio(v) + A.radio(u))) -- de cuerpo a cuerpo, no de centro a centro
					A.danar(u, v, DANO[n] * (1 - 0.5 * math.min(1, lejos / r)), "¡PUM!", { empuje = 0 })
				end
				A.charco(u, { pos = pies, radio = CHARCO_RADIO[n], dura = CHARCO[n], color = AMARILLO[2], alfa = 0.25, enemiga = function(v)
					A.estado(v, "lenta", 0.8, CHARCO_FRENO, u)
					A.estado(v, "veneno", 0.8, CHARCO_DANO, u)
				end })
			end },
	},
}
