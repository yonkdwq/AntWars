-- Eciton burchellii: caza en manada. Marca a una presa con su olor y todo el equipo la alcanza.
local MARFIL, CREMA, SOMBRA, CAFE, OSCURO, NARANJA, GARFIO = 0xD6AE72, 0xF0D7A0, 0xA46B38, 0x4B2617, 0x2E1710, 0x9A4F22, 0x4A1D0E
local OLOR = Color3.fromRGB(206, 122, 232) -- lila: ni el naranja de las rivales ni el azul de las aliadas
-- por forma: Soldado, Major, Supermajor
local MARCA = { 3, 4, 5 } -- segundos que dura el olor en la presa
local RAPIDEZ = 0.2 -- lo que corren de más ella y sus aliadas, solo hacia la presa. No se acumula
local RASTRO = 6 -- segundos que se queda en el piso cada pedacito de olor
local GARFIOS = { 1.25, 1.25, 1.25 } -- daño de la mordida que marca, en mordidas normales (25 / 37 / 56). Tentativo
local ATINA, FALLA = 10, 5 -- segundos de recarga

-- sigue el rastro: cabeza al ras del piso y las antenas tanteando a un lado y al otro mientras dure la marca
local function rastreo()
	local p = { mantiene = true, suave = true, entra = 0.2 }
	for i = 0, 18 do
		local l = if i % 2 == 0 then 1 else -1
		table.insert(p, { i * 0.3, Cuerpo = { 0, -0.1, 0, -2, 0, 0 }, Cabeza = { -6, 6 * l, 0 }, AntenaD = { -58 - 8 * l, 10 + 12 * l, 0 }, AntenaI = { -58 + 8 * l, -10 + 12 * l, 0 } })
	end
	return p
end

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
	{ "MandibulaD", "linea", 0.5, 1.55, -2.5, 0.91, 1.6, -3.1, 0.3, GARFIO, esp = true },
	{ "MandibulaD", "linea", 0.91, 1.6, -3.1, 1.06, 1.5, -3.95, 0.26, GARFIO, esp = true },
	{ "MandibulaD", "linea", 1.06, 1.5, -3.95, 0.78, 1.47, -4.52, 0.22, 0x35130A, esp = true },
	{ "MandibulaD", "linea", 0.78, 1.47, -4.52, 0.36, 1.37, -4.87, 0.18, 0x35130A, esp = true },
	{ "MandibulaD", "linea", 0.36, 1.37, -4.87, 0.22, 1.60, -4.52, 0.13, 0x1E0A06, esp = true },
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
	{ "PataD1", "linea", 0.36, 1.6, -0.6, 1.6, 2.65, -1.5, 0.22, CAFE, esp = true },
	{ "PataD1", "linea", 1.6, 2.65, -1.5, 2.6, 0.1, -2.7, 0.14, NARANJA, esp = true },
	{ "PataD2", "linea", 0.36, 1.6, 0.05, 1.8, 2.7, 0.0, 0.22, CAFE, esp = true },
	{ "PataD2", "linea", 1.8, 2.7, 0.0, 3.0, 0.1, 0.1, 0.14, NARANJA, esp = true },
	{ "PataD3", "linea", 0.36, 1.55, 0.7, 1.6, 2.75, 1.7, 0.22, CAFE, esp = true },
	{ "PataD3", "linea", 1.6, 2.75, 1.7, 2.7, 0.1, 3.2, 0.14, NARANJA, esp = true },
}

local modelos = {}
for i = 1, 4 do
	local lista = {}
	-- La curva se cierra hacia arriba en la raíz y cae como una hoz en la punta.
	local largo = ({0.80,0.45,0.53,0.59})[i]
	local apertura = ({0.92,0.96,1.02,1.06})[i]
	local alto = ({0.88,0.97,1.03,1.09})[i]
	local fuerza = ({0.80,0.94,1.06,1.16})[i]
	local curvatura = ({0,0.04,0.08,0.13})[i]
	for _, pieza in molde do
		local p = table.clone(pieza)
		local g = p[1]
		if g == "MandibulaD" then
			local function arco(j)
				local t = math.clamp((-p[j+2]-2.5)/2.48,0,1)
				p[j] = 0.5+(p[j]-0.5)*(if p[j]>0.5 then 0.72 else 1.12)
				p[j+1] += curvatura * math.sin(t*math.pi*1.45)
				p[j+2] = -2.5 + (p[j+2]+2.5)*largo
			end
			arco(3)
			arco(6)
			p[9] *= fuerza*0.80
		elseif g:match("^Pata") then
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
	lema = "Una la encuentra y todas llegan.",
	real = "No construye nido: miles de obreras se enganchan de las patas y forman un vivaque vivo que protege a la reina. También hacen puentes con sus cuerpos para que las demás pasen. Cazan en un frente enorme con forma de abanico, y las soldado tienen mandíbulas como garfios.",
	stats = { vida = 0.98, dano = 0.98, velocidad = 1.1, alcance = 1.15 },
	crece = { Cabeza = { 0.68, 1.05, 1.2, 1.36 }, Mandibula = { 0.42, 1, 1.05, 1.1 } },
	articulaciones = {
		Cabeza = { 0, 1.8, -1.2 }, Gaster = { 0, 1.55, 1.75 }, Cola = { 0, 1.65, 3.05 },
		MandibulaD = { 0.5, 1.55, -2.5 }, AntenaD = { 0.3, 2.15, -2.35 },
	},
	modelo = modelos[2],
	modelosPorForma = modelos,
	poses = {
		-- se alza abriendo los garfios (el aviso) y a los 0.4 s ya los cerró al frente
		garfios = { { 0 }, { 0.2, Cuerpo = { 0, 0.7, 0.5, 24, 0, 0 }, Cabeza = { 16, 0, 0 }, Mandibulas = 50, Patas1 = { 32, 0, 0 }, Patas2 = { -20, 0, 0 }, Patas3 = { -24, 0, 0 }, Gaster = { -22, 0, 0 }, Antenas = { 30, 0, 0 } }, { 0.3, Cuerpo = { 0, 0.8, 0.6, 27, 0, 0 }, Cabeza = { 18, 0, 0 }, Mandibulas = 55, Patas1 = { 35, 0, 0 }, Patas2 = { -23, 0, 0 }, Patas3 = { -27, 0, 0 }, Gaster = { -26, 0, 0 }, Antenas = { 34, 0, 0 } }, { 0.4, Cuerpo = { 0, -0.1, -1, -5, 0, 0 }, Cabeza = { -5, 0, 0 }, Mandibulas = 0, Antenas = { 20, 0, 0 } }, { 0.6, Cuerpo = { 0, -0.1, -0.9, -5, 0, 0 }, Cabeza = { -5, 0, 0 } }, { 0.85 } },
		-- atinó: dos sacudidas para untarle el olor
		untar = { suave = true, entra = 0.06, { 0, Cuerpo = { 0, -0.1, -1, -5, 0, 0 }, Cabeza = { -5, 0, 0 } }, { 0.09, Cuerpo = { 0, -0.1, -1, -5, 6, 0 }, Cabeza = { -2, 24, 6 } }, { 0.2, Cuerpo = { 0, -0.1, -1, -5, -6, 0 }, Cabeza = { -2, -24, -6 } }, { 0.31, Cuerpo = { 0, -0.1, -0.9, -5, 5, 0 }, Cabeza = { -2, 20, 5 } }, { 0.42, Cuerpo = { 0, -0.1, -0.7, -4, -4, 0 }, Cabeza = { -2, -16, -4 } }, { 0.52, Cuerpo = { 0, -0.1, -0.4, -3, 0, 0 }, Cabeza = { -6, 0, 0 } } },
		-- falló: los garfios chocan en el aire y se endereza
		falla = { entra = 0.06, { 0, Cuerpo = { 0, -0.1, -1, -5, 0, 0 }, Cabeza = { -5, 0, 0 } }, { 0.12, Cuerpo = { 0, 0, -0.9, -4, 0, 0 }, Cabeza = { -4, 0, 0 }, Mandibulas = 14 }, { 0.28, Cuerpo = { 0, 0.15, 0.1, 5, 0, 0 }, Cabeza = { 8, 0, 0 } }, { 0.5 } },
		rastrear = rastreo(),
		dejar = { entra = 0.25, { 0 }, { 0.25 } }, -- se borró el olor: levanta la cabeza
	},
	fx = {
		-- el olor que va soltando la presa: un rastro de cubitos que se queda en el piso y dice por dónde se fue
		olor = function(C, p)
			local ultimo = 0
			local suelo = RaycastParams.new()
			suelo.FilterType = Enum.RaycastFilterType.Include
			suelo.FilterDescendantsInstances = { workspace.Mundo, workspace.Terrain }
			C.cuadros(p.dura, function(k)
				local r = C.raiz(p.modelo)
				if not r or (k > 0.1 and not (p.modelo:GetAttribute("Estados") or ""):find("rastreada")) then error("ya no") end
				if os.clock() - ultimo < 0.12 then return end
				ultimo = os.clock()
				local s = p.modelo:GetAttribute("Escala") or 1
				local t = workspace:Raycast(r.Position + Vector3.new(C.azar:NextNumber(-1, 1) * s, 0, C.azar:NextNumber(-1, 1) * s), Vector3.new(0, -14, 0), suelo)
				if not t then return end -- va en el aire
				local lado = 0.6 * math.sqrt(s) * C.azar:NextNumber(0.7, 1.2)
				local q = C.pieza({ Size = Vector3.new(lado, 0.22, lado), Color = OLOR, Transparency = 0.15, CFrame = CFrame.new(t.Position + Vector3.new(0, 0.1, 0)) * CFrame.Angles(0, C.azar:NextNumber(0, 6), 0) }, RASTRO)
				C.tween(q, RASTRO, { Size = Vector3.new(lado * 0.5, 0.1, lado * 0.5), Transparency = 1 }, "Quint", "In")
			end)
		end,
	},
	habilidades = {
		{ nombre = "¡A la caza!", texto = "Muerde con los garfios (25 / 37 / 56) y deja a la enemiga marcada con su olor 3 / 4 / 5 s. Mientras dura, tú y tus aliadas corren 20 % más rápido, pero solo hacia ella. No se acumula con otra legionaria ni hace que las demás mordidas le duelan más. Si fallas, recarga en la mitad del tiempo.",
			espera = ATINA, carga = 0.4, pose = "garfios",
			cuando = function(A, u) return u.blanco ~= nil and not A.tiene(u.blanco, "rastreada") end,
			aviso = function(A, u) A.sonido("alerta", u, 1.7) end,
			usar = function(A, u, n)
				A.sonido("morder", u, 0.7)
				local v = A.objetivo(u, u.f.alcance + 1, 90)
				if v then A.danar(u, v, u.f.dano * GARFIOS[n], nil, { mordida = true }) end
				A.ocupar(u, 0.5)
				local entro = false
				if v and A.viva(v) and not v.fija then
					if A.tiene(v, "rastreada") then A.texto(u, "Ya estaba marcada", OLOR)
					else entro = A.estado(v, "rastreada", MARCA[n], RAPIDEZ, u) end
				end
				if not entro then
					A.pose(u, "falla")
					return if v and not A.viva(v) then ATINA else FALLA
				end
				-- una presa a la vez
				local otra = u.mem.presa
				if otra and otra ~= v and A.viva(otra) and otra.estados.rastreada and otra.estados.rastreada.de == u then A.quitar(otra, "rastreada") end
				u.mem.presa = v
				local marca = v.estados.rastreada
				u.mem.marca = marca
				A.pose(u, "untar")
				A.texto(v, "¡MARCADA!", OLOR)
				A.fx("estallido", { pos = A.pos(v), color = OLOR, n = 12, fuerza = 16, neon = true })
				A.fxPropio(u, "olor", { modelo = v.modelo, dura = MARCA[n] })
				task.spawn(function()
					local serie = u.serie
					local function sigue() return A.viva(u) and u.serie == serie and A.viva(v) and v.estados.rastreada == marca and A.tiene(v, "rastreada") end
					task.wait(0.52)
					if sigue() then A.pose(u, "rastrear") end
					while sigue() do task.wait(0.1) end
					if A.viva(u) and u.serie == serie and u.mem.marca == marca then A.pose(u, "dejar") end
				end)
				return ATINA
			end },
	},
}
