-- Construye los cuerpos de hormigas y bichos con piezas simples.
local PhysicsService = game:GetService("PhysicsService")
local CollectionService = game:GetService("CollectionService")

local Config = require(game.ReplicatedStorage.Config)
local Moldes = require(script.Parent.Moldes)
local AnimacionesReina = require(game.ReplicatedStorage.AnimacionesReina)

local Cuerpos = {}
local GRUPO = "Hormigas"
PhysicsService:RegisterCollisionGroup(GRUPO)
PhysicsService:CollisionGroupSetCollidable(GRUPO, GRUPO, false)
PhysicsService:RegisterCollisionGroup("Muerta") -- ver Cuerpos.soltar
for _, g in { "Muerta", "Default", GRUPO } do PhysicsService:CollisionGroupSetCollidable("Muerta", g, false) end
-- pasos estrechos: solo detienen a Supermajors (grupos "Grande")
PhysicsService:RegisterCollisionGroup("Estrecho")
PhysicsService:CollisionGroupSetCollidable("Estrecho", GRUPO, false)
PhysicsService:CollisionGroupSetCollidable("Estrecho", "Default", false)
PhysicsService:CollisionGroupSetCollidable("Estrecho", "Muerta", false)
PhysicsService:RegisterCollisionGroup("Orilla") -- la pared invisible en los mapas con marcha de termitas: solo ellas la cruzan, hacia su hoyo
PhysicsService:CollisionGroupSetCollidable("Orilla", "Muerta", false)
-- Insectos sólidos: cada quien choca con el casco de los demás, menos con el de su propia colonia (se taparían los túneles).
-- Cuerpo = lo que camina y toca el mapa; Casco = caja invisible del tamaño del modelo, que no toca el mapa.
-- El número es la colonia; 0 son los bichos.
local PROPIOS = { "Cuerpo0", "Cuerpo1", "Cuerpo2", "Grande1", "Grande2", "Casco0", "Casco1", "Casco2" }
for _, n in PROPIOS do PhysicsService:RegisterCollisionGroup(n) end
for i, a in PROPIOS do
	for j = i, #PROPIOS do
		local b = PROPIOS[j]
		local choca = a:sub(1, 5) ~= "Casco" and b:sub(1, 5) == "Casco" and a:sub(-1) ~= b:sub(-1) and a ~= "Cuerpo0" -- los bichos no se trepan en las hormigas
		PhysicsService:CollisionGroupSetCollidable(a, b, choca)
	end
	PhysicsService:CollisionGroupSetCollidable(a, GRUPO, false)
	PhysicsService:CollisionGroupSetCollidable(a, "Muerta", false)
	PhysicsService:CollisionGroupSetCollidable(a, "Estrecho", a:sub(1, 6) == "Grande")
	if a:sub(1, 5) == "Casco" then PhysicsService:CollisionGroupSetCollidable(a, "Default", false) end
	PhysicsService:CollisionGroupSetCollidable(a, "Orilla", a:sub(1, 5) ~= "Casco" and a ~= "Cuerpo0")
end

local function pieza(modelo, nombre, tam, cf, color, esfera)
	local p = Instance.new("Part")
	p.Name = nombre
	p.Size = tam
	p.CFrame = cf
	p.Color = color
	p.Material, p.Reflectance = Enum.Material.SmoothPlastic, Config.CIELO.brillo
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Massless = true
	p.CollisionGroup = GRUPO
	p:SetAttribute("Visual", true)
	if esfera then
		local m = Instance.new("SpecialMesh")
		m.MeshType = Enum.MeshType.Sphere
		m.Parent = p
	end
	p.Parent = modelo
	return p
end

local function soldar(a, b)
	local w = Instance.new("Weld")
	w.Part0, w.Part1 = a, b
	w.C0 = a.CFrame:ToObjectSpace(b.CFrame)
	w.Parent = b
end

-- articulación que gira en "punto" (espacio de la pieza a)
local function motor(nombre, a, b, punto)
	local m = Instance.new("Motor6D")
	m.Name = nombre
	m.Part0, m.Part1 = a, b
	m.C0 = CFrame.new(punto)
	m.C1 = b.CFrame:ToObjectSpace(a.CFrame * CFrame.new(punto))
	m.Parent = b
	return m
end

local function segmento(modelo, origen, a, b, grosor, color)
	local pa, pb = origen * a, origen * b
	return pieza(modelo, "Segmento", Vector3.new(grosor, grosor, (pb - pa).Magnitude + grosor * 0.5),
		CFrame.lookAt((pa + pb) / 2, pb), color)
end

local function colisiones(modelo, s)
	local raiz = modelo.HumanoidRootPart
	raiz.Size = Vector3.new(2, 1, 2.2) * s -- delgado, para que la panza no roce en las subidas
	local torso = modelo.UpperTorso
	torso.Size = raiz.Size
	-- sin fricción: la panza roza las subidas y, si no, la frena
	-- las más chicas que una Obrera normal pesan lo mismo que ella: tan ligeras, Humanoid tardaba en frenarlas y patinaban
	raiz.CustomPhysicalProperties = PhysicalProperties.new(0.7 / math.min(1, s) ^ 3, 0, 0, 100, 1)
	torso.CustomPhysicalProperties = raiz.CustomPhysicalProperties
	modelo.Humanoid.HipHeight = s
end

-- Moldes hechos a mano (modelos/*.rbxmx)
local MOLDE_POR_FORMA = { "Obrera", "Soldado", "Major", "Supermajor" }
local ESCALA_MOLDE = { Obrera = 1, Soldado = 1.4, Major = 2, Supermajor = 2.8, ReinaRoja = 3, ReinaAzul = 3, Pulgon = 0.9, Escarabajo = 1.7, Arana = 3.2, Termita = 1.7, TermitaSoldado = 2.1, Pinacate = 1.7, Cochinilla = 0.9, Mosca = 1.7, LarvaMosca = 0.9, Zancudo = 1.7, LarvaZancudo = 0.9, Garrapata = 0.9, Mayate = 1.7, GallinaCiega = 0.9, GrilloTopo = 1.7, CriaTopo = 0.9 } -- con la que vienen hechos
local ALTO_MOLDE = { Cochinilla = 2.313, LarvaMosca = 2.313, LarvaZancudo = 2.313, Garrapata = 2.313, GallinaCiega = 2.313, Mosca = 4.66, Mayate = 4.66, GrilloTopo = 4.66, CriaTopo = 2.313 } -- son más bajos que el pulgón y el escarabajo, pero chocan igual de alto

local function pintar(original, color)
	if not color or color == Config.COLONIAS[1].color then return original end -- los moldes ya son de la colonia roja
	local _, sat, brillo = original:ToHSV()
	if sat < 0.35 or brillo < 0.15 then return original end -- ojos, reflejos y mandíbulas oscuras
	local h, s2, v2 = color:ToHSV()
	return Color3.fromHSV(h, s2, math.clamp(v2 * brillo / 0.7, 0, 1))
end

-- La reina azul salía casi negra con la luz del nido: el abdomen no se distinguía. 1 = tal como la hizo Chat
local ACLARA = { ReinaAzul = 1.6 }
local function aclarar(original, k)
	local h, sat, brillo = original:ToHSV()
	return if sat < 0.2 then original else Color3.fromHSV(h, sat, math.min(1, brillo * k)) -- los ojos se quedan negros
end

-- extremo de una pieza alargada que queda más cerca de "punto"
local function extremo(p, punto)
	local t = p.Size
	local eje = if t.X >= t.Y and t.X >= t.Z then Vector3.new(t.X / 2, 0, 0) elseif t.Y >= t.Z then Vector3.new(0, t.Y / 2, 0) else Vector3.new(0, 0, t.Z / 2)
	local a, b = p.CFrame * eje, p.CFrame * -eje
	return if (a - punto).Magnitude < (b - punto).Magnitude then a else b
end

-- caja invisible alrededor de tórax, cabeza y abdomen: en ella chocan y se paran los demás
local function ponerCasco(modelo, raiz, piezas, s, alto)
	local a, b = Vector3.one * math.huge, Vector3.one * -math.huge
	for _, p in piezas do
		local q = raiz.CFrame:ToObjectSpace(p.CFrame)
		local r, t = q.Rotation, p.Size / 2
		local mitad = (r.RightVector * t.X):Abs() + (r.UpVector * t.Y):Abs() + (r.LookVector * t.Z):Abs()
		a, b = a:Min(q.Position - mitad), b:Max(q.Position + mitad)
	end
	a = Vector3.new(a.X, math.min(a.Y, -1.45 * s), a.Z) -- hasta el piso: que nadie camine por debajo de la panza
	if alto then b = Vector3.new(b.X, math.max(b.Y, alto), b.Z) end
	local tam, medio = (b - a) * Vector3.new(0.85, 1, 0.8), (a + b) / 2
	local c = pieza(modelo, "Casco", tam, raiz.CFrame * CFrame.new(medio), Color3.new())
	c.Transparency, c.CastShadow = 1, false
	c.CanCollide, c.CanQuery = true, true
	c.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0.3, 0, 1, 1)
	soldar(raiz, c)
end

-- a quién le choca este cuerpo. colonia 0 = bicho. Hay que llamarla cada vez que se viste
-- una muerta no estorba a nadie: su grupo no choca con nada, ni con el piso (el servidor la deja anclada).
-- Quitarle CanCollide no basta: Humanoid lo vuelve a prender al morir
function Cuerpos.soltar(modelo)
	modelo:SetAttribute("SinChoque", true)
	for _, p in modelo:GetDescendants() do
		if p:IsA("BasePart") then p.CollisionGroup, p.CanCollide, p.CanQuery, p.CanTouch = "Muerta", false, false, false end
	end
end

function Cuerpos.agrupar(modelo, colonia, forma)
	if modelo:GetAttribute("SinChoque") then return end
	local cuerpo = (if colonia > 0 and (forma or 1) >= 4 then "Grande" else "Cuerpo") .. colonia
	for _, n in { "HumanoidRootPart", "UpperTorso" } do modelo[n].CollisionGroup = cuerpo end
	local c = modelo:FindFirstChild("Casco")
	if c then c.CollisionGroup = "Casco" .. colonia end
end

-- La gallina ciega se dobla para arrastrarse: sus anillos llevan motor, en orden de la cabeza a la cola (los mueve Bichos).
-- El primero se queda pegado a la cabeza. El tórax es una tapa escondida entre los anillos: estirada se vería suelta
local ORDEN_ANILLOS = { 2, 3, 9, 0, 4, 5, 6, 7, 8 } -- lugar en el grupo Adorno; 0 es el anillo del grupo Gaster
local function enroscable(torax, grupos)
	torax.Transparency = 1
	torax:SetAttribute("Cuello", torax.CFrame:PointToObjectSpace(grupos.Adorno[1].Position))
	local quedan = {}
	for i, p in grupos.Adorno do
		if not table.find(ORDEN_ANILLOS, i) then table.insert(quedan, p) end
	end
	for orden, i in ORDEN_ANILLOS do
		local p = if i == 0 then grupos.Gaster[1] else grupos.Adorno[i]
		motor("Anillo", torax, p, torax.CFrame:PointToObjectSpace(p.Position)):SetAttribute("Orden", orden)
	end
	grupos.Adorno, grupos.Gaster = quedan, nil
end

local function vestirMolde(modelo, molde, s, color)
	local raiz = modelo.HumanoidRootPart
	local origen = raiz.CFrame * CFrame.new(0, -1.5 * s, 0) -- los moldes tienen el piso en y = 0
	local k = s / ESCALA_MOLDE[molde]
	local grupos = {}
	for _, d in Moldes[molde] do
		local p = pieza(modelo, d[2], d[3] * k, origen * (d[4].Rotation + d[4].Position * k), pintar(Color3.fromHex(string.format("%06X", d[5])), color))
		if ACLARA[molde] then p.Color = aclarar(p.Color, ACLARA[molde]) end
		p.Shape = if d[6] == 0 then Enum.PartType.Ball elseif d[6] == 2 then Enum.PartType.Cylinder else Enum.PartType.Block
		grupos[d[1]] = grupos[d[1]] or {}
		table.insert(grupos[d[1]], p)
	end
	local macizo = {}
	for _, n in { "Torax", "Gaster", "Cabeza", "Caparazon" } do
		for _, p in grupos[n] or {} do table.insert(macizo, p) end
	end
	ponerCasco(modelo, raiz, macizo, s, ALTO_MOLDE[molde] and ALTO_MOLDE[molde] * k - 1.5 * s)
	if molde:match("^Reina") then
		AnimacionesReina.montar(raiz, grupos, s, motor, soldar)
		return
	end
	local torax = grupos.Torax[1]
	motor("Cuerpo", raiz, torax, raiz.CFrame:PointToObjectSpace(torax.Position))
	modelo:SetAttribute("Molde", molde) -- con esto Bichos sabe cómo muere cada quien
	if molde == "GallinaCiega" then enroscable(torax, grupos) end
	for nombre, piezas in grupos do
		local base = piezas[1]
		local movil = nombre:match("^Pata") or nombre:match("^Mandibula")
		if movil then
			local punto = torax.CFrame:PointToObjectSpace(extremo(base, torax.Position))
			local lado = if nombre:match("^%a+D") then 1 else -1
			local m = motor(if nombre:match("^Pata") then "Pata" else nombre, torax, base, punto)
			if nombre:match("^Pata") then
				m:SetAttribute("Lado", lado)
				m:SetAttribute("Indice", tonumber(nombre:sub(-1)))
			end
		elseif nombre == "Gaster" and table.find(MOLDE_POR_FORMA, molde) then
			-- el abdomen se dobla en dos partes para el aguijón: donde se une al tórax y cerca de la punta
			local function frente(p) return torax.CFrame:PointToObjectSpace((p.CFrame * CFrame.new(0, 0, -p.Size.Z / 2)).Position) end
			local union, cola = base, nil
			for _, p in piezas do
				if p.Name == "Union" then union = p elseif p.Name == "Declive" then cola = p end
			end
			motor("Gaster", torax, base, frente(union))
			if cola then
				motor("Cola", base, cola, base.CFrame:PointToObjectSpace((cola.CFrame * CFrame.new(0, 0, -cola.Size.Z / 2)).Position))
				for i = 2, #piezas do
					if piezas[i] ~= cola then soldar(if piezas[i].Name == "Punta" then cola else base, piezas[i]) end
				end
				continue
			end
		elseif base ~= torax then
			soldar(torax, base)
		end
		for i = 2, #piezas do soldar(base, piezas[i]) end
	end
end

-- Pone (o reemplaza) la parte visible. tipo: "hormiga" | "reina" | "bicho"
function Cuerpos.vestir(modelo, tipo, forma, s, color, moldeBicho, tinte)
	for _, d in modelo:GetChildren() do
		if d:GetAttribute("Visual") then d:Destroy() end
	end
	colisiones(modelo, s)
	local molde = if moldeBicho then moldeBicho elseif tipo == "reina" then (if color == Config.COLONIAS[2].color then "ReinaAzul" else "ReinaRoja") elseif tipo == "hormiga" then MOLDE_POR_FORMA[forma] elseif s > 1 then "Escarabajo" else "Pulgon"
	if Config.MODELOS_NUEVOS and molde then
		vestirMolde(modelo, molde, s, if tipo == "bicho" then tinte elseif tipo == "reina" then nil else color) -- los bichos y las reinas traen su propio color
		modelo:SetAttribute("Escala", s)
		modelo:SetAttribute("Forma", forma)
		return
	end
	local raiz = modelo.HumanoidRootPart
	local o = raiz.CFrame
	local oscuro = color:Lerp(Color3.new(0, 0, 0), 0.35)
	local v = function(x, y, z) return Vector3.new(x, y, z) * s end

	local torax = pieza(modelo, "Torax", v(1.1, 1, 1.9), o, color, true)
	motor("Cuerpo", raiz, torax, Vector3.zero)

	if tipo == "bicho" then
		local caparazon = pieza(modelo, "Caparazon", v(2.4, 1.7, 3), o * CFrame.new(v(0, 0.2, 0.2)), color, true)
		soldar(torax, caparazon)
		soldar(torax, pieza(modelo, "Cabeza", v(1.1, 0.9, 1), o * CFrame.new(v(0, 0, -1.6)), oscuro, true))
	else
		local gaster = if tipo == "reina" then v(3.2, 3, 6) else v(1.7, 1.5, 2.5)
		local cabezaK = 1 + (forma - 1) * 0.14 -- las castas grandes son más cabezonas
		soldar(torax, pieza(modelo, "Peciolo", v(0.45, 0.6, 0.5), o * CFrame.new(v(0, -0.05, 1.05)), oscuro, true))
		soldar(torax, pieza(modelo, "Gaster", gaster, o * CFrame.new(0, 0.1 * s, 1.1 * s + gaster.Z / 2), color, true))
		local cabeza = pieza(modelo, "Cabeza", v(1.35, 1.05, 1.35) * cabezaK, o * CFrame.new(v(0, 0.1, -1.5)), color, true)
		soldar(torax, cabeza)
		for lado = -1, 1, 2 do
			soldar(torax, pieza(modelo, "Ojo", v(0.24, 0.3, 0.34), o * CFrame.new(v(0.56 * cabezaK * lado, 0.28, -1.7)), Color3.fromRGB(15, 12, 12), true))
			local codo = v(0.9 * lado, 0.95, -2.5)
			soldar(torax, segmento(modelo, o, v(0.3 * lado, 0.45, -1.9), codo, 0.12 * s, oscuro))
			soldar(torax, segmento(modelo, o, codo, v(1.15 * lado, 0.35, -3.6), 0.1 * s, oscuro))
			-- mandíbulas: crecen con la forma
			local k = (0.7 + forma * 0.22)
			local base = v(0.42 * cabezaK * lado, -0.12, -1.5 - 0.55 * cabezaK)
			local medio = base + v(0.28 * lado, 0, -0.6) * k
			local m1 = segmento(modelo, o, base, medio, 0.2 * s * k, Color3.fromRGB(70, 40, 25))
			motor(if lado == 1 then "MandibulaD" else "MandibulaI", torax, m1, base)
			local m2 = segmento(modelo, o, medio, base + v(-0.3 * lado, 0, -1.15) * k, 0.15 * s * k, Color3.fromRGB(70, 40, 25))
			soldar(m1, m2)
		end
	end

	-- seis patas, cada una con cadera móvil
	for lado = -1, 1, 2 do
		for i = 1, 3 do
			local z = (i - 2) * 0.55
			local cadera = v(0.4 * lado, -0.1, z)
			local rodilla = v(1.5 * lado, 0.65, z * 2)
			local pie = v(2.4 * lado, -1.5, z * 3.6)
			local femur = segmento(modelo, o, cadera, rodilla, 0.24 * s, oscuro)
			local m = motor("Pata", torax, femur, cadera)
			m:SetAttribute("Lado", lado)
			m:SetAttribute("Indice", i)
			soldar(femur, segmento(modelo, o, rodilla, pie, 0.16 * s, oscuro))
		end
	end
	modelo:SetAttribute("Escala", s)
	modelo:SetAttribute("Forma", forma)
end

function Cuerpos.base(nombre)
	local modelo = Instance.new("Model")
	modelo.Name = nombre
	for _, n in { "HumanoidRootPart", "UpperTorso" } do
		local p = Instance.new("Part")
		p.Name = n
		p.Transparency = 1
		p.CollisionGroup = GRUPO
		p.Size = Vector3.new(2, 1.4, 3)
		p.Parent = modelo
	end
	modelo.UpperTorso.Massless = true
	local w = Instance.new("Weld")
	w.Part0, w.Part1 = modelo.HumanoidRootPart, modelo.UpperTorso
	w.Parent = modelo.HumanoidRootPart
	modelo.PrimaryPart = modelo.HumanoidRootPart

	local h = Instance.new("Humanoid")
	h.RigType = Enum.HumanoidRigType.R15
	h.AutomaticScalingEnabled = false
	h.RequiresNeck = false
	h.BreakJointsOnDeath = false
	h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	h.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	h.UseJumpPower = false
	h.JumpHeight = 9
	h.HipHeight = 0.8
	h.Parent = modelo
	CollectionService:AddTag(modelo, "Hormiga")
	return modelo
end

-- LAB: lo usa el laboratorio (src/lab) para armar especies nuevas
Cuerpos.partes = { pieza = pieza, soldar = soldar, colisiones = colisiones, ponerCasco = ponerCasco }

return Cuerpos
