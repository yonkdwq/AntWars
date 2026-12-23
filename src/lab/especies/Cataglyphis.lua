-- Hormiga plateada: velocista. Lo que corre se vuelve mordida; el nido marcado es su ida y vuelta.
local PLATA, BRILLO, GRIS, NEGRO, PATA, AMBAR = 0xC3CAD2, 0xF1F5F8, 0x8A929B, 0x241F1E, 0x5A3D2C, 0x9A6E48
local PLANO = Vector3.new(1, 0, 1)
local ARENA = Color3.fromRGB(217, 184, 119)
local NIDO_DURA = 8 -- segundos que aguanta abierto el nido
local vezNido = 0
local abiertos = {} -- (cliente) piezas de cada nido, para cerrarlo antes de tiempo

-- mientras corre a toda velocidad se cuela entre las patas de las demás (los muros sí la paran)
local function colar(A, u, segs)
	local m, serie = u.modelo, u.serie
	local hasta = os.clock() + segs
	u.mem.cuela = hasta
	local function poner(grupo, choca)
		for _, n in { "HumanoidRootPart", "UpperTorso" } do
			if m:FindFirstChild(n) then m[n].CollisionGroup = grupo end
		end
		local c = m:FindFirstChild("Casco")
		if c then c.CanCollide = choca end
	end
	poner("Cuerpo0", false)
	task.delay(segs, function()
		if A.viva(u) and u.serie == serie and u.mem.cuela == hasta then poner((if u.forma >= 4 then "Grande" else "Cuerpo") .. u.colonia, true) end
	end)
end

-- llama fn(v) por cada enemiga que quede en el camino recorrido durante "dura" segundos
-- "meta" (opcional): se corta al llegar a ese punto. El servidor ve moverse a la jugadora un poco tarde: por eso conviene dar tiempo de sobra
local function barrer(A, u, dura, ancho, fn, meta)
	local antes = A.pos(u)
	A.durante(u, dura, 0.03, function()
		local p = A.pos(u)
		local d = (p - antes) * PLANO
		for _, v in A.enemigos(u, (p + antes) / 2, d.Magnitude / 2 + ancho) do
			local q = (A.pos(v) - antes) * PLANO
			local k = if d.Magnitude > 0.1 then math.clamp(q:Dot(d) / d:Dot(d), 0, 1) else 0
			if (q - d * k).Magnitude - A.radio(v) * 0.8 < ancho then fn(v) end
		end
		antes = p
		return meta ~= nil and ((meta - p) * PLANO).Magnitude < 4
	end)
end

-- cobra la espera de la F cuando el nido se cierra solo
local function cobrarF(u, segs)
	if u.jugador and u.jugador:GetAttribute("LabSinEsperas") then segs = 0.8 end
	u.esperas[2] = os.clock() + segs
	if u.jugador then u.jugador:SetAttribute("LabEspera2", workspace:GetServerTimeNow() + segs) end
end

local function lejosDelNido(A, u)
	return if u.mem.nido then ((u.mem.nido.pos - A.pos(u)) * PLANO).Magnitude else 0
end

local function salir(A, u)
	local m = u.mem
	vezNido += 1
	local nido = { pos = A.pies(u), t = os.clock(), id = vezNido }
	m.nido, m.presa = nido, nil
	A.fxPropio(u, "nido", { pos = nido.pos, dura = NIDO_DURA, s = A.escala(u), id = nido.id })
	A.fx("polvo", { pos = nido.pos, n = 8, color = ARENA })
	A.sonido("cavar", u, 1.5)
	A.estado(u, "rapida", NIDO_DURA, 0.25, u)
	task.delay(NIDO_DURA, function()
		if u.mem == m and m.nido == nido then
			m.nido = nil
			if A.viva(u) then
				A.texto(u, "Se cerró el nido", Color3.fromRGB(217, 184, 119))
				cobrarF(u, 9)
			end
		end
	end)
end

local function volver(A, u, n)
	local m, nido = u.mem, u.mem.nido
	m.nido = nil
	local de = A.pos(u)
	local d = (nido.pos - de) * PLANO
	local dist = math.min(d.Magnitude, 110)
	local t = math.clamp(dist / 130, 0.12, 0.7)
	local menos, mas = ({ 0, 24, 32 })[n], ({ 0, 42, 58 })[n]
	local dano = menos + (mas - menos) * math.min(1, dist / 50)
	colar(A, u, t + 0.4)
	A.pose(u, "galope")
	A.fxPropio(u, "copias", { modelo = u.modelo, dura = t + 0.1 })
	A.fxPropio(u, "surco", { de = A.suelo(de), a = nido.pos, s = A.escala(u), dura = t })
	A.sonido("alas", u, 1.7)
	A.mover(u, d.Unit * dist / t, t)
	task.delay(t, function() if A.viva(u) then A.mover(u, Vector3.zero, 0.12) end end) -- frena en seco al llegar
	local ya = {}
	barrer(A, u, t + 0.45, 2.6 * A.escala(u), function(v)
		if ya[v] then return end
		ya[v] = true
		A.danar(u, v, dano, "¡DERECHO A CASA!", { empuje = 0 })
		A.empujar(v, A.pos(u), 26, 16)
		A.sonido("golpe", v, 1.5)
	end, nido.pos)
	if not A.viva(u) then return end
	A.fxPropio(u, "cerrar", { id = nido.id })
	A.fx("polvo", { pos = A.pies(u), n = 16, fuerza = 20, color = ARENA })
	A.sonido("caida", u, 1.5)
	if m.presa and ((nido.pos - A.pos(u)) * PLANO).Magnitude < 14 then
		m.presa = nil
		A.curar(u, u, ({ 0, 45, 70 })[n], "PRESA EN CASA")
	end
end

return {
	nombre = "Hormiga plateada del Sahara", cientifico = "Cataglyphis bombycina", rol = "Asesina",
	lema = "Entre más corre, más corta. Y siempre sabe volver a casa.",
	real = "Es la hormiga más rápida que se ha medido: a toda velocidad galopa y por momentos ninguna pata toca el suelo. Sus pelos plateados reflejan el sol y por eso sale al mediodía, cuando los lagartos se esconden. Vaga en zigzag buscando insectos muertos por el calor y regresa al nido en línea recta, guiándose por el sol y contando sus pasos. Sus soldados tienen mandíbulas de sable.",
	stats = { vida = 0.74, dano = 0.95, velocidad = 1.32, espera = 0.9, escala = 0.95 },
	salto = 1.15,
	crece = { Mandibula = { 0.62, 0.8, 1.2, 1.45 }, Cabeza = { 0.94, 1, 1.08, 1.16 } },
	articulaciones = {
		Cabeza = { 0, 2.1, -1.2 }, Gaster = { 0, 1.95, 1.4 }, Cola = { 0, 2.25, 2.95 },
		MandibulaD = { 0.3, 1.86, -2.45 }, AntenaD = { 0.26, 2.5, -2.2 },
	},
	modelo = {
		-- tórax angosto y alto, forrado de pelo plateado
		{ "Torax", "caja", 0.74, 0.7, 1.9, 0, 1.95, 0, GRIS },
		{ "Torax", "caja", 0.96, 0.62, 0.86, 0, 2.2, -0.6, PLATA, rx = -8 },
		{ "Torax", "caja", 0.62, 0.2, 0.7, 0, 2.55, -0.56, BRILLO, rx = -8 },
		{ "Torax", "caja", 0.7, 0.4, 0.62, 0, 2.2, 0.12, PLATA },
		{ "Torax", "caja", 0.82, 0.62, 0.66, 0, 2.2, 0.7, PLATA, rx = 14 },
		{ "Torax", "caja", 0.5, 0.16, 0.56, 0, 2.54, 0.66, BRILLO, rx = 14 },
		{ "Torax", "caja", 0.58, 0.3, 1.5, 0, 1.56, 0, NEGRO },
		{ "Torax", "caja", 0.36, 0.38, 0.46, 0, 2.05, -1.14, NEGRO },
		{ "Torax", "caja", 0.44, 0.7, 0.24, 0, 2.08, 1.2, PLATA },
		{ "Torax", "caja", 0.26, 0.26, 0.5, 0, 1.86, 1.32, NEGRO },
		{ "Torax", "linea", 0.34, 2.46, 0.55, 0.42, 2.72, 1.0, 0.08, BRILLO, esp = true },
		-- cabeza plateada con ojos enormes
		{ "Cabeza", "caja", 1.06, 0.84, 1.16, 0, 2.12, -1.85, PLATA },
		{ "Cabeza", "caja", 0.92, 0.7, 0.4, 0, 2.08, -1.2, GRIS },
		{ "Cabeza", "caja", 0.76, 0.18, 0.86, 0, 2.6, -1.82, BRILLO },
		{ "Cabeza", "caja", 0.74, 0.5, 0.4, 0, 1.98, -2.5, GRIS },
		{ "Cabeza", "caja", 0.5, 0.3, 0.1, 0, 2.06, -2.72, BRILLO },
		{ "Cabeza", "caja", 0.22, 0.48, 0.5, 0.5, 2.36, -1.95, 0x0B0A0C, esp = true },
		{ "Cabeza", "caja", 0.06, 0.14, 0.14, 0.61, 2.48, -2.06, 0xFFFFFF, esp = true },
		{ "Cabeza", "linea", 0.2, 1.74, -2.4, 0.26, 1.3, -2.75, 0.07, AMBAR, esp = true },
		{ "MandibulaD", "linea", 0.3, 1.86, -2.45, 0.56, 1.8, -2.95, 0.2, AMBAR, esp = true },
		{ "MandibulaD", "linea", 0.56, 1.8, -2.95, 0.48, 1.76, -3.4, 0.15, PATA, esp = true },
		{ "MandibulaD", "linea", 0.48, 1.76, -3.4, 0.14, 1.74, -3.72, 0.1, NEGRO, esp = true },
		{ "AntenaD", "linea", 0.26, 2.5, -2.2, 0.95, 3.3, -2.6, 0.12, PATA, esp = true },
		{ "AntenaD", "linea", 0.95, 3.3, -2.6, 1.15, 2.85, -3.8, 0.1, AMBAR, esp = true },
		-- abdomen ovalado, un poco alzado, con las hileras de pelo como espejo
		{ "Gaster", "caja", 0.98, 0.86, 0.56, 0, 2.05, 1.82, PLATA },
		{ "Gaster", "caja", 1.36, 1.14, 0.96, 0, 2.2, 2.46, PLATA },
		{ "Gaster", "caja", 1.4, 1.18, 0.08, 0, 2.2, 2.12, 0x55504F },
		{ "Gaster", "caja", 1.4, 1.18, 0.08, 0, 2.2, 2.78, 0x55504F },
		{ "Gaster", "caja", 1.0, 0.16, 0.5, 0, 2.8, 2.45, BRILLO },
		{ "Gaster", "caja", 0.9, 0.2, 1.3, 0, 1.6, 2.4, NEGRO },
		{ "Cola", "caja", 1.22, 1.0, 0.56, 0, 2.26, 3.16, PLATA },
		{ "Cola", "caja", 0.86, 0.16, 0.4, 0, 2.8, 3.14, BRILLO },
		{ "Cola", "caja", 0.94, 0.78, 0.08, 0, 2.28, 3.48, 0x55504F },
		{ "Cola", "caja", 0.84, 0.7, 0.36, 0, 2.3, 3.66, PLATA },
		{ "Cola", "caja", 0.4, 0.36, 0.26, 0, 2.3, 3.94, GRIS },
		-- zancos: rodilla más alta que el lomo
		{ "PataD1", "linea", 0.38, 1.8, -0.55, 1.6, 3.1, -1.5, 0.22, GRIS, esp = true },
		{ "PataD1", "linea", 1.6, 3.1, -1.5, 2.8, 0.35, -2.7, 0.14, PATA, esp = true },
		{ "PataD1", "linea", 2.8, 0.35, -2.7, 3.3, 0.1, -3.2, 0.1, AMBAR, esp = true },
		{ "PataD2", "linea", 0.4, 1.8, 0.05, 1.9, 3.3, 0.1, 0.22, GRIS, esp = true },
		{ "PataD2", "linea", 1.9, 3.3, 0.1, 3.2, 0.35, 0.2, 0.14, PATA, esp = true },
		{ "PataD2", "linea", 3.2, 0.35, 0.2, 3.85, 0.1, 0.3, 0.1, AMBAR, esp = true },
		{ "PataD3", "linea", 0.38, 1.8, 0.6, 1.75, 3.55, 1.9, 0.22, GRIS, esp = true },
		{ "PataD3", "linea", 1.75, 3.55, 1.9, 2.95, 0.35, 3.7, 0.14, PATA, esp = true },
		{ "PataD3", "linea", 2.95, 0.35, 3.7, 3.4, 0.1, 4.3, 0.1, AMBAR, esp = true },
	},
	pasiva = { nombre = "Galope contado", texto = "Correr sin parar llena el galope (3 segundos). La siguiente mordida lo gasta y pega hasta 50 % más. Si te detienes, se vacía." },
	alPulso = function(A, u)
		local m = u.mem
		local p = A.pos(u)
		local d = ((p - (m.antes or p)) * PLANO).Magnitude
		local s = A.escala(u)
		m.galope = math.clamp((m.galope or 0) + (if d > 4 then math.min(d, 20) / 75 else -0.34), 0, 1)
		if m.nido then
			if d > 1.5 and m.antes then A.fxPropio(u, "huellas", { de = A.suelo(m.antes), a = A.pies(u), dura = NIDO_DURA - (os.clock() - m.nido.t), s = s }) end
			A.recurso(u, "Pasos al nido", math.min(50, math.floor(lejosDelNido(A, u))), 50, ARENA)
		else
			A.recurso(u, "Galope", math.floor(m.galope * 100), 100, Color3.fromRGB(200, 212, 224))
		end
		m.antes = p
	end,
	antesDeMorder = function(A, u, v, n) return n * (1 + 0.5 * (u.mem.galope or 0)) end,
	alMorder = function(A, u, v)
		if (u.mem.galope or 0) > 0.6 then
			A.fx("tajo", { modelo = u.modelo, color = Color3.fromRGB(225, 232, 240), tam = 0.8 })
			A.sonido("golpe", u, 1.7)
		end
		u.mem.galope = 0
	end,
	alMatar = function(A, u)
		if u.mem.nido and not u.mem.presa then
			u.mem.presa = true
			A.texto(u, "¡PRESA! Llévala al nido", ARENA)
		end
	end,
	poses = {
		-- se agazapa y sale en tres quiebres: derecha, izquierda, derecha
		zigzag = {
			{ 0 },
			{ 0.22, Cuerpo = { 0, -0.75, 0.6, 7, 0, 0 }, Cabeza = { -8, 0, 0 }, Gaster = { -25, 0, 0 }, Antenas = { 35, 0, 0 }, Patas3 = { -12, 0, 0 }, Mandibulas = 25 },
			{ 0.32, Cuerpo = { 0, 0.3, -0.5, -4, -40, -12 }, Cabeza = { 4, 0, 0 }, Gaster = { -38, 0, 0 }, Antenas = { 40, 0, 0 }, Mandibulas = 35 },
			{ 0.44, Cuerpo = { 0, -0.3, -0.3, 5, -40, -12 }, Gaster = { -30, 0, 0 }, Antenas = { 40, 0, 0 }, Mandibulas = -8 },
			{ 0.5, Cuerpo = { 0, 0.35, -0.5, -4, 40, 12 }, Gaster = { -38, 0, 0 }, Antenas = { 40, 0, 0 }, Mandibulas = 35 },
			{ 0.6, Cuerpo = { 0, -0.3, -0.3, 5, 40, 12 }, Gaster = { -30, 0, 0 }, Antenas = { 40, 0, 0 }, Mandibulas = -8 },
			{ 0.66, Cuerpo = { 0, 0.35, -0.5, -4, -40, -12 }, Gaster = { -38, 0, 0 }, Antenas = { 40, 0, 0 }, Mandibulas = 35 },
			{ 0.76, Cuerpo = { 0, -0.4, 0, 6, -15, 0 }, Gaster = { -20, 0, 0 }, Mandibulas = -8 },
			{ 1.0 },
		},
		-- se para en puntas y mira al sol para orientarse
		mediodia = {
			{ 0 },
			{ 0.2, Cuerpo = { 0, 0.9, 0.2, 16, 0, 0 }, Cabeza = { 28, 14, 0 }, Gaster = { -45, 0, 0 }, Antenas = { 30, 0, 0 } },
			{ 0.42, Cuerpo = { 0, 0.9, 0.2, 16, 0, 0 }, Cabeza = { 28, -14, 0 }, Gaster = { -50, 0, 0 }, Antenas = { 30, 0, 0 } },
			{ 0.7 },
		},
		-- giro de brújula: da la vuelta sobre sí misma y se encoge para salir disparada
		brujula = {
			{ 0 },
			{ 0.2, Cuerpo = { 0, 0.5, 0, 8, 180, 0 }, Cabeza = { 20, 0, 0 }, Gaster = { -40, 0, 0 } },
			{ 0.34, Cuerpo = { 0, -0.6, 0.4, 6, 360, 0 }, Gaster = { -30, 0, 0 }, Antenas = { 40, 0, 0 }, Patas3 = { -12, 0, 0 } },
			{ 0.345 },
		},
		galope = {
			{ 0, Cuerpo = { 0, 0.3, 0, -6, 0, 0 }, Gaster = { -35, 0, 0 }, Antenas = { 45, 0, 0 } },
			{ 0.1, Cuerpo = { 0, 0.7, -0.4, 6, 0, 0 }, Gaster = { -45, 0, 0 }, Antenas = { 45, 0, 0 }, Mandibulas = 30, Patas1 = { 25, 0, 0 }, Patas3 = { 25, 0, 0 } },
			{ 0.2, Cuerpo = { 0, 0.1, 0, -6, 0, 0 }, Gaster = { -30, 0, 0 }, Antenas = { 45, 0, 0 }, Patas1 = { -20, 0, 0 }, Patas3 = { -15, 0, 0 } },
			{ 0.32, Cuerpo = { 0, 0.7, -0.4, 6, 0, 0 }, Gaster = { -45, 0, 0 }, Antenas = { 45, 0, 0 }, Mandibulas = 30, Patas1 = { 25, 0, 0 }, Patas3 = { 25, 0, 0 } },
			{ 0.5, Cuerpo = { 0, -0.3, 0.3, 10, 0, 0 }, Gaster = { -15, 0, 0 } },
			{ 0.75 },
		},
	},
	fx = {
		-- figuras de su propio color que se quedan atrás
		copias = function(C, p)
			local sig = 0
			C.cuadros(p.dura, function()
				if os.clock() < sig then return end
				sig = os.clock() + 0.055
				if not p.modelo or not p.modelo.Parent or #C.carpeta:GetChildren() > 380 then return end
				local s = p.modelo:GetAttribute("Escala") or 1
				for _, q in p.modelo:GetChildren() do
					if q:GetAttribute("Visual") and q.Transparency < 0.5 and q.Size.Magnitude > 1.25 * s then
						local f = C.pieza({ Size = q.Size, CFrame = q.CFrame, Color = q.Color, Transparency = 0.55 }, 0.28)
						C.tween(f, 0.27, { Transparency = 1 })
					end
				end
			end)
		end,
		-- montículo de arena con su hoyo
		nido = function(C, p)
			local lista = {}
			local function pon(props)
				props.Size *= p.s
				local final = props.Size
				props.Size = final * 0.1
				local q = C.pieza(props, p.dura + 0.4)
				C.tween(q, 0.25, { Size = final }, "Back")
				table.insert(lista, q)
			end
			for i = 1, 12 do
				local a = i / 12 * math.pi * 2
				pon({ Size = Vector3.new(0.9, C.azar:NextNumber(0.5, 0.95), 0.9), Color = Color3.fromRGB(217, 184, 119):Lerp(Color3.fromRGB(170, 132, 78), C.azar:NextNumber()), CFrame = CFrame.new(p.pos + Vector3.new(math.cos(a), 0, math.sin(a)) * 1.75 * p.s + Vector3.new(0, 0.2, 0)) * CFrame.Angles(0, -a, 0.3) })
			end
			for i = 0, 2 do pon({ Size = Vector3.new(2.5, 0.14 + i * 0.02, 1.9), Color = Color3.fromRGB(14, 9, 6), Material = Enum.Material.Ground, CFrame = CFrame.new(p.pos + Vector3.new(0, 0.08, 0)) * CFrame.Angles(0, i * math.pi / 3, 0) }) end
			abiertos[p.id] = lista
			task.delay(p.dura, function() abiertos[p.id] = nil end)
		end,
		cerrar = function(C, p)
			for _, q in abiertos[p.id] or {} do C.tween(q, 0.3, { Size = Vector3.one * 0.05, Transparency = 1 }) end
			abiertos[p.id] = nil
		end,
		-- pasitos en la arena: el camino de ida
		huellas = function(C, p)
			local d = p.a - p.de
			if d.Magnitude < 0.5 or p.dura <= 0.2 then return end
			local lado = Vector3.new(-d.Z, 0, d.X).Unit
			for i = 1, 3 do
				local q = C.pieza({ Size = Vector3.new(0.3, 0.08, 0.5) * p.s, Color = Color3.fromRGB(196, 158, 96), Transparency = 0.25, CFrame = CFrame.lookAt(Vector3.zero, d * Vector3.new(1, 0, 1)) + p.de:Lerp(p.a, i / 3) + lado * (if i % 2 == 0 then 0.7 else -0.7) * p.s + Vector3.new(0, 0.06, 0) }, p.dura)
				C.tween(q, p.dura, { Transparency = 0.9 }, "Quad", "In")
			end
		end,
		-- la arena que levanta al volver en línea recta
		surco = function(C, p)
			local d = p.a - p.de
			local n = math.clamp(math.floor(d.Magnitude / 3), 3, 26)
			for i = 0, n do
				task.delay(i / n * p.dura, function()
					for _ = 1, 2 do
						local lado = Vector3.new(C.azar:NextNumber(-1, 1), 0, C.azar:NextNumber(-1, 1)) * p.s
						local q = C.pieza({ Size = Vector3.one * C.azar:NextNumber(0.5, 0.9) * p.s, Color = Color3.fromRGB(217, 184, 119), Transparency = 0.15, Position = p.de:Lerp(p.a, i / n) + lado + Vector3.new(0, 0.3, 0) }, 0.6)
						C.tween(q, 0.58, { Position = q.Position + lado * 1.5 + Vector3.new(0, 2 * p.s, 0), Size = Vector3.one * 0.1, Transparency = 0.8 })
					end
				end)
			end
		end,
		-- el sol brincando en los pelos plateados
		destello = function(C, p)
			for i = 1, 9 do
				task.delay(i * 0.03, function()
					local r = C.raiz(p.modelo)
					if not r then return end
					local s = p.modelo:GetAttribute("Escala") or 1
					local q = C.pieza({ Size = Vector3.new(0.08, 0.08, 0.08), Color = Color3.fromRGB(255, 252, 238), Material = Enum.Material.Neon, CFrame = r.CFrame * CFrame.new(C.azar:NextNumber(-0.5, 0.5) * s, 1.3 * s, C.azar:NextNumber(-2.2, 3) * s) * CFrame.Angles(0, 0, math.pi / 4) }, 0.32)
					C.tween(q, 0.12, { Size = Vector3.new(1.1, 0.07, 0.07) * s })
					task.delay(0.12, function() C.tween(q, 0.18, { Size = Vector3.new(0.05, 0.05, 0.05), Transparency = 1 }) end)
				end)
			end
		end,
	},
	habilidades = {
		{ nombre = "Zigzag del mediodía", texto = "Tres quiebres a galope entre las patas enemigas: 12 / 16 / 22 por cada quiebre que las corta. Al salir tienes medio galope listo para morder.",
			espera = 8, carga = 0.3, pose = "zigzag", rango = 17,
			aviso = function(A, u)
				A.sonido("cavar", u, 1.9)
				A.fx("polvo", { pos = A.frente(u, -3 * A.escala(u)), n = 7, color = ARENA })
			end,
			usar = function(A, u, n)
				local m = A.mira(u)
				local lado = Vector3.new(-m.Z, 0, m.X)
				local tramo, dano = ({ 9, 10.5, 12 })[n], ({ 12, 16, 22 })[n]
				colar(A, u, 0.8)
				A.fxPropio(u, "copias", { modelo = u.modelo, dura = 0.5 })
				A.sonido("alas", u, 1.9)
				for i = 1, 3 do
					local dir = (m + lado * (if i == 2 then -0.85 else 0.64)).Unit
					A.mover(u, dir * tramo / 0.15, if i == 3 then 0.17 else 0.2)
					local ya = {}
					barrer(A, u, if i == 3 then (if u.jugador then 0.38 else 0.2) else 0.13, 2.5 * A.escala(u), function(v)
						if ya[v] then return end
						ya[v] = true
						A.danar(u, v, dano, "CORTE", { empuje = 0 })
						A.fx("estallido", { pos = A.pos(v), color = Color3.fromRGB(225, 232, 240), n = 4, tam = 0.4, fuerza = 16, dura = 0.35 })
					end)
					if not A.viva(u) or A.tiene(u, "aturdida") then return end
					A.sonido("cavar", u, 1.6 + i * 0.2)
				end
				u.mem.galope = math.max(u.mem.galope or 0, 0.5)
			end },
		{ nombre = "Derecho a casa", texto = "Abre un nido y sal a cazar más rápido durante 8 s. Vuelve a usarla y regresas como rayo en línea recta: cortas todo lo que estorbe, de 24 a 42 / 32 a 58 según los pasos que te alejaste. Si venciste a alguien, llegas con presa y te curas 45 / 70.",
			espera = 16, carga = 0.32, rango = 34,
			cuando = function(A, u)
				local nido = u.mem.nido
				if not nido then return true end
				return lejosDelNido(A, u) > 13 and (u.hum.Health < u.hum.MaxHealth * 0.5 or os.clock() - nido.t > 4)
			end,
			aviso = function(A, u)
				if u.mem.nido then
					A.pose(u, "brujula")
					A.sonido("aviso", u, 1.8)
					A.fx("linea", { de = A.pies(u) + Vector3.new(0, 0.3, 0), a = u.mem.nido.pos + Vector3.new(0, 0.3, 0), color = Color3.fromRGB(240, 226, 180), grosor = 0.9, dura = 0.4, neon = false })
				else
					A.pose(u, "mediodia")
					A.sonido("adn", u, 1.8)
					A.fxPropio(u, "destello", { modelo = u.modelo })
				end
			end,
			usar = function(A, u, n)
				if not u.mem.nido then
					salir(A, u)
					return false -- la espera completa se cobra al volver
				end
				if lejosDelNido(A, u) < 6 then
					A.texto(u, "Aléjate del nido", ARENA)
					return false
				end
				volver(A, u, n)
			end },
	},
}
