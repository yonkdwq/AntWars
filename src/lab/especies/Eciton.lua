-- Eciton burchellii: caza en manada. Huele a las rivales heridas (solo ella las ve) y con un grito empuja a su equipo.
local MARFIL, CREMA, SOMBRA, CAFE, OSCURO, NARANJA, GARFIO = 0xD6AE72, 0xF0D7A0, 0xA46B38, 0x4B2617, 0x2E1710, 0x9A4F22, 0x4A1D0E
local OLOR = Color3.fromRGB(206, 122, 232) -- lila: ni el naranja de las rivales ni el azul de las aliadas
local CAMINO = Color3.fromRGB(150, 60, 205) -- más oscuro: brilla, y con el lila se veía casi blanco
-- olfato: las rivales con poca vida se le marcan solas. Nadie más las ve marcadas
local POCA, SUELTA = 0.25, 0.3 -- parte de su vida a la que se marca, y a la que se cura lo bastante para dejar de estarlo
local OLFATO, PIERDE = 60, 75 -- studs a los que la huele, y a los que le pierde el rastro
local RAPIDEZ = 0.2 -- lo que corre de más hacia una marcada. No se acumula
local PASO, RASTRO = 2.4, 8 -- studs entre cada raya del camino que deja la marcada, y segundos que se queda en el piso
-- el grito, por forma: Soldado, Major, Supermajor
local RADIO, DURA = { 28, 32, 36 }, { 4, 5, 6 } -- a quiénes alcanza y segundos que les dura
local CORREN, MUERDEN = 0.25, 0.2 -- lo que corren y muerden de más ella y sus aliadas
local ESPERA = 14

local function huele(u, v) return v.forma and not v.fija and not v.reina and not v.escondida end

local molde = {
	-- tórax largo y delgado, de corredora
	{ "Torax", "caja", 0.78, 0.7, 1.9, 0, 1.68, 0, CAFE },
	{ "Torax", "caja", 0.92, 0.62, 0.8, 0, 1.86, -0.62, CAFE, rx = -6 },
	{ "Torax", "caja", 0.62, 0.2, 1.3, 0, 2.08, -0.25, 0x63351F },
	{ "Torax", "caja", 0.66, 0.6, 0.6, 0, 1.6, 0.85, OSCURO, rx = 14 },
	{ "Torax", "caja", 0.42, 0.4, 0.5, 0, 1.78, -1.15, OSCURO },
	-- cintura de dos nudos
	{ "Torax", "caja", 0.44, 0.56, 0.32, 0, 1.6, 1.32, CAFE },
	{ "Torax", "caja", 0.5, 0.5, 0.3, 0, 1.6, 1.68, OSCURO },
	-- cabeza clara, enorme y lisa
	{ "Cabeza", "caja", 1.36, 1.0, 1.24, 0, 1.86, -1.92, MARFIL },
	{ "Cabeza", "caja", 1.56, 0.76, 0.76, 0, 1.92, -1.76, MARFIL },
	{ "Cabeza", "caja", 0.98, 0.24, 0.96, 0, 2.36, -1.88, CREMA },
	{ "Cabeza", "caja", 0.5, 0.62, 0.34, 0.42, 1.96, -1.3, MARFIL, esp = true },
	{ "Cabeza", "caja", 1.0, 0.42, 0.24, 0, 1.6, -2.58, SOMBRA },
	{ "Cabeza", "caja", 0.44, 0.46, 0.32, 0.5, 1.56, -2.52, 0x7A3A1C, esp = true },
	{ "Cabeza", "caja", 0.115, 0.17, 0.17, 0.76, 2.1, -2.02, 0x120A08, esp = true }, -- el ojo es apenas un punto
	-- garfios larguísimos: salen, bajan y regresan
	{ "MandibulaD", "linea", 0.5, 1.55, -2.5, 1.06, 1.6, -3.1, 0.3, GARFIO, esp = true },
	{ "MandibulaD", "linea", 1.06, 1.6, -3.1, 1.13, 1.51, -3.94, 0.26, GARFIO, esp = true },
	{ "MandibulaD", "linea", 1.13, 1.51, -3.94, 0.96, 1.32, -4.58, 0.22, 0x35130A, esp = true },
	{ "MandibulaD", "linea", 0.96, 1.32, -4.58, 0.56, 1.23, -4.86, 0.18, 0x35130A, esp = true },
	{ "MandibulaD", "linea", 0.56, 1.23, -4.86, 0.30, 1.31, -4.62, 0.13, 0x1E0A06, esp = true },
	{ "AntenaD", "linea", 0.3, 2.15, -2.35, 1.0, 2.75, -2.55, 0.15, NARANJA, esp = true },
	{ "AntenaD", "linea", 1.0, 2.75, -2.55, 1.35, 2.35, -3.55, 0.12, NARANJA, esp = true },
	-- abdomen angosto, naranja oscuro
	{ "Gaster", "caja", 0.9, 0.8, 0.5, 0, 1.6, 2.0, NARANJA },
	{ "Gaster", "caja", 1.22, 1.08, 0.95, 0, 1.68, 2.6, NARANJA },
	{ "Gaster", "caja", 1.26, 1.12, 0.12, 0, 1.68, 2.32, CAFE },
	{ "Gaster", "caja", 0.84, 0.16, 0.8, 0, 2.24, 2.62, 0xB9672F },
	{ "Cola", "caja", 1.08, 0.94, 0.62, 0, 1.68, 3.3, NARANJA },
	{ "Cola", "caja", 1.12, 0.98, 0.1, 0, 1.68, 3.08, CAFE },
	{ "Cola", "caja", 0.7, 0.6, 0.4, 0, 1.64, 3.74, CAFE },
	{ "Cola", "linea", 0, 1.6, 3.9, 0, 1.5, 4.25, 0.12, 0x1E0A06 },
	-- patas larguísimas
	-- patas largas y finas de caminadora: rodilla alta y pie largo
	{ "PataD1", "linea", 0.36, 1.58, -0.6, 1.55, 2.85, -1.48, 0.21, CAFE, esp = true },
	{ "PataD1", "linea", 1.55, 2.85, -1.48, 2.2, 0.9, -2.2, 0.13, NARANJA, esp = true },
	{ "PataD1", "linea", 2.2, 0.9, -2.2, 2.72, 0.09, -2.86, 0.09, SOMBRA, esp = true },
	{ "PataD2", "linea", 0.36, 1.58, 0.05, 1.75, 2.9, 0, 0.21, CAFE, esp = true },
	{ "PataD2", "linea", 1.75, 2.9, 0, 2.52, 0.9, 0.05, 0.13, NARANJA, esp = true },
	{ "PataD2", "linea", 2.52, 0.9, 0.05, 3.12, 0.09, 0.12, 0.09, SOMBRA, esp = true },
	{ "PataD3", "linea", 0.36, 1.58, 0.7, 1.55, 2.95, 1.65, 0.21, CAFE, esp = true },
	{ "PataD3", "linea", 1.55, 2.95, 1.65, 2.28, 0.9, 2.65, 0.13, NARANJA, esp = true },
	{ "PataD3", "linea", 2.28, 0.9, 2.65, 2.8, 0.09, 3.36, 0.09, SOMBRA, esp = true },
}

-- cuerpo de Chat por casta; las mandíbulas son las de antes, largas y curvas (así las quiere yona)
local modelos = {}
for i = 1, 4 do
	local lista = {}
	local apertura = ({0.92,0.96,1.02,1.06})[i]
	local alto = ({0.88,0.97,1.03,1.09})[i]
	local fuerza = ({0.80,0.94,1.06,1.16})[i]
	for _, pieza in molde do
		local p = table.clone(pieza)
		local g = p[1]
		if g:match("^Pata") then
			p[9] *= fuerza
		elseif g=="Cabeza" and p[2]=="caja" then
			p[3] *= apertura
			p[6] *= apertura
			p[4] *= alto
			p[7] = 1.8+(p[7]-1.8)*alto
		elseif g=="Torax" and p[2]=="caja" then
			p[3] *= fuerza
			p[4] *= alto
		end
		table.insert(lista, p)
	end
	if i>=3 then
		table.insert(lista, {"Cabeza","caja",0.48*apertura,0.21*alto,0.74,0.39*apertura,1.84+0.52*alto,-1.69,MARFIL,esp=true})
	end
	modelos[i] = lista
end

return {
	nombre = "Hormiga legionaria", cientifico = "Eciton burchellii", rol = "Apoyo",
	lema = "Huele a las heridas y lanza a todas.",
	real = "No construye nido: miles de obreras se enganchan de las patas y forman un vivaque vivo que protege a la reina. También hacen puentes con sus cuerpos para que las demás pasen. Cazan en un frente enorme con forma de abanico, y las soldado tienen mandíbulas como garfios.",
	stats = { vida = 1.03, dano = 0.98, velocidad = 1.1, alcance = 1.15 },
	formas = { [4] = { area = true, dano = 39 } }, -- los garfios de la Supermajor agarran a varias: completo a la primera y Config.DANO_AREA a las demás
	crece = { Cabeza = { 0.68, 1.05, 1.2, 1.36 }, Mandibula = { 0.42, 1, 1.05, 1.1 } },
	articulaciones = {
		Cabeza = { 0, 1.8, -1.2 }, Gaster = { 0, 1.55, 1.75 }, Cola = { 0, 1.65, 3.05 },
		MandibulaD = { 0.5, 1.55, -2.5 }, AntenaD = { 0.3, 2.15, -2.35 },
	},
	modelo = modelos[2],
	modelosPorForma = modelos,
	poses = {
		-- se agacha, se alza abriendo los garfios, tiembla y azota
		gritar = { suave = true, entra = 0.05, { 0 },
			{ 0.13, Cuerpo = { 0, -0.3, 0.4, -7, 0, 0 }, Cabeza = { -12, 0, 0 }, Mandibulas = -4, Antenas = { -20, 0, 0 } },
			{ 0.28, Cuerpo = { 0, 0.95, 0.3, 26, 0, 0 }, Cabeza = { 16, 0, 0 }, Mandibulas = 44, Antenas = { 26, 12, 0 }, Patas1 = { 32, 0, 0 } },
			{ 0.38, Cuerpo = { 0, 1, 0.3, 27, 7, 0 }, Cabeza = { 18, 8, 5 }, Mandibulas = 48, Antenas = { 30, 14, 0 }, Patas1 = { 40, 0, 0 } },
			{ 0.48, Cuerpo = { 0, 1, 0.3, 27, -7, 0 }, Cabeza = { 18, -8, -5 }, Mandibulas = 44, Antenas = { 22, 10, 0 }, Patas1 = { 30, 0, 0 } },
			{ 0.58, Cuerpo = { 0, 1, 0.3, 26, 5, 0 }, Cabeza = { 18, 6, 4 }, Mandibulas = 48, Antenas = { 30, 14, 0 }, Patas1 = { 38, 0, 0 } },
			{ 0.7, Cuerpo = { 0, -0.25, -0.5, -7, 0, 0 }, Cabeza = { -8, 0, 0 }, Mandibulas = -4, Antenas = { -14, 0, 0 } },
			{ 0.9 } },
	},
	fx = {
		-- solo le llega a quien la juega: silueta morada (se ve tras los muros) y el camino que va dejando la marcada
		presa = function(C, p)
			local yo, m = game:GetService("Players").LocalPlayer, p.modelo
			if not m or m:FindFirstChild("Presa") then return end
			local h = m:FindFirstChildOfClass("Humanoid")
			if not h then return end
			local silueta = Instance.new("Highlight")
			silueta.Name, silueta.DepthMode = "Presa", Enum.HighlightDepthMode.AlwaysOnTop
			silueta.FillColor, silueta.OutlineColor, silueta.FillTransparency, silueta.OutlineTransparency = OLOR, OLOR, 0.55, 0
			silueta.Parent = m
			local suelo = RaycastParams.new()
			suelo.FilterType = Enum.RaycastFilterType.Include
			suelo.FilterDescendantsInstances = { workspace.Mundo, workspace.Terrain }
			local antes
			C.cuadros(120, function()
				local r, mia = C.raiz(m), C.raiz(p.de)
				if not r or not mia or yo.Character ~= p.de or p.de.Humanoid.Health <= 0 or h.Health <= 0 or h.Health > h.MaxHealth * SUELTA or m:GetAttribute("Escondida")
					or (r.Position - mia.Position).Magnitude > PIERDE + 5 then error("ya no") end
				antes = antes or r.Position
				local d = (r.Position - antes) * Vector3.new(1, 0, 1)
				if d.Magnitude < PASO then return end
				local medio = antes:Lerp(r.Position, 0.5)
				antes = r.Position
				local t = d.Magnitude < PASO * 4 and workspace:Raycast(medio, Vector3.new(0, -14, 0), suelo)
				if not t then return end -- va en el aire, o apareció en otro lado
				local ancho = 0.8 * math.sqrt(m:GetAttribute("Escala") or 1)
				local pos = t.Position + Vector3.new(0, 0.15, 0)
				local q = C.pieza({ Size = Vector3.new(ancho, 0.25, PASO * 0.7), Color = CAMINO, Material = Enum.Material.Neon, Transparency = 0.1, CFrame = CFrame.lookAt(pos, pos + d) }, RASTRO)
				C.tween(q, RASTRO, { Size = Vector3.new(ancho * 0.4, 0.1, PASO * 0.7), Transparency = 1 }, "Quint", "In")
			end, function() silueta:Destroy() end)
		end,
	},
	-- mem.presas[v] = cuánto corre de más hacia ella (lo usa rastrear, en Laboratorio)
	alPulso = function(A, u)
		local antes, ahora = u.mem.presas or {}, {}
		for _, v in A.enemigos(u, A.pos(u), PIERDE) do
			if not huele(u, v) then continue end
			local vida, lejos = v.hum.Health / v.hum.MaxHealth, A.plano(A.pos(v) - A.pos(u)).Magnitude
			if vida <= (if antes[v] then SUELTA else POCA) and (antes[v] or lejos <= OLFATO) then
				ahora[v] = RAPIDEZ
				if not antes[v] then A.fxSolo(u, "presa", { modelo = v.modelo, de = u.modelo }) end
			end
		end
		u.mem.presas = ahora
	end,
	pasiva = { nombre = "Olfato", texto = "Las rivales a las que les queda 25 % de vida o menos se te marcan solas en morado, solo a ti y hasta 60 pasos. Ves el camino que dejan y corres 20 % más hacia ellas." },
	habilidades = {
		{ nombre = "¡A la caza!", texto = "Te alzas y llamas a tu equipo: tú y las aliadas que estén cerca (28 / 32 / 36 pasos) corren 25 % más y muerden 20 % más fuerte por 4 / 5 / 6 s.",
			espera = ESPERA, carga = 0.28, pose = "gritar", rango = 16,
			cuando = function(A, u) return u.blanco ~= nil and u.blanco.forma ~= nil and (A.pos(u.blanco) - A.pos(u)).Magnitude < 18 end,
			aviso = function(A, u) A.sonido("alerta", u, 1.3) end,
			usar = function(A, u, n)
				A.sonido("alerta", u, 0.8)
				A.fx("anillo", { pos = A.pies(u), radio = RADIO[n], color = OLOR, tam = 1.3, alto = 2, dura = 0.55, neon = true, fuerte = true })
				local cuantas = 0 -- aliadas que reciben el grito, sin contarse ella
				for _, v in A.aliadas(u, A.pos(u), RADIO[n], true) do
					if not v.forma or v.fija or v.reina then continue end
					if v ~= u then cuantas += 1 end
					A.fx("grito", { modelo = v.modelo, color = OLOR, dura = DURA[n] })
					A.estado(v, "rapida", DURA[n], CORREN, u)
					A.estado(v, "furia", DURA[n], MUERDEN, u)
					A.fx("aura", { modelo = v.modelo, color = OLOR, n = 12, dura = 0.7, tam = 1 })
				end
				if cuantas > 0 then A.textoSolo(u, cuantas .. " con grito", OLOR) end
				return ESPERA
			end },
	},
}
