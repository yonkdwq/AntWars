-- Eciton burchellii: junta obreras, hace cadenas con sus cuerpos y se envuelve en un vivaque.
local MARFIL, CREMA, SOMBRA, CAFE, OSCURO, NARANJA, GARFIO = 0xEBD3A2, 0xF6E7C4, 0xC79A62, 0x4B2617, 0x2E1710, 0x9A4F22, 0x4A1D0E
local COL_CUERPO, COL_CABEZA, COL_PANZA = Color3.fromRGB(75, 38, 23), Color3.fromRGB(226, 190, 130), Color3.fromRGB(154, 79, 34)
local CRIA = { escala = 0.65, vida = 32, dano = 6, dura = 10, max = 6 }

local function obreras(A, u, pos)
	local o = table.clone(CRIA)
	o.pos = pos
	return A.invocar(u, o)
end
local function vivas(A, u)
	local r = {}
	for _, x in u.crias or {} do if A.viva(x) then table.insert(r, x) end end
	return r
end
-- cliente: una obrera de adorno (cuerpo, panza, cabeza y patas). Regresa la función que la acomoda
local function hormiguita(C, s, dura)
	local ps = {
		{ C.pieza({ Size = Vector3.new(0.5, 0.45, 1) * s, Color = COL_CUERPO }, dura), CFrame.identity },
		{ C.pieza({ Size = Vector3.new(0.72, 0.62, 0.95) * s, Color = COL_PANZA }, dura), CFrame.new(0, 0.05 * s, 0.95 * s) },
		{ C.pieza({ Size = Vector3.new(0.68, 0.52, 0.62) * s, Color = COL_CABEZA }, dura), CFrame.new(0, 0.08 * s, -0.8 * s) },
		{ C.pieza({ Size = Vector3.new(2.2, 0.12, 0.16) * s, Color = COL_CUERPO }, dura), CFrame.new(0, -0.15 * s, -0.3 * s) * CFrame.Angles(0, 0.4, 0) },
		{ C.pieza({ Size = Vector3.new(2.2, 0.12, 0.16) * s, Color = COL_CUERPO }, dura), CFrame.new(0, -0.15 * s, 0.3 * s) * CFrame.Angles(0, -0.4, 0) },
	}
	return function(cf, alfa)
		for _, x in ps do
			x[1].CFrame = cf * x[2]
			x[1].Transparency = alfa or 0
		end
	end, function() for _, x in ps do x[1]:Destroy() end end
end
local cadenas = {} -- cliente: la cadena que cada hormiga tiene tendida

return {
	nombre = "Hormiga legionaria", cientifico = "Eciton burchellii", rol = "Invocadora",
	lema = "Sus hermanas son su cuerda, su puente y su casa.",
	real = "No construye nido: miles de obreras se enganchan de las patas y forman un vivaque vivo que protege a la reina. También hacen puentes con sus cuerpos para que las demás pasen. Cazan en un frente enorme con forma de abanico, y las soldado tienen mandíbulas como garfios.",
	stats = { vida = 0.85, dano = 0.84, velocidad = 1.1, alcance = 1.15 },
	crece = { Cabeza = { 0.68, 1.05, 1.2, 1.36 }, Mandibula = { 0.42, 1, 1.05, 1.1 } },
	articulaciones = {
		Cabeza = { 0, 1.8, -1.2 }, Gaster = { 0, 1.55, 1.75 }, Cola = { 0, 1.65, 3.05 },
		MandibulaD = { 0.5, 1.55, -2.5 }, AntenaD = { 0.3, 2.15, -2.35 }, Vivaque = { 0, 1.6, 0 },
	},
	ocultos = { "Vivaque" },
	modelo = {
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
		{ "Cabeza", "caja", 0.1, 0.13, 0.13, 0.76, 2.1, -2.02, 0x120A08, esp = true }, -- el ojo es apenas un punto
		-- garfios larguísimos: salen, bajan y regresan
		{ "MandibulaD", "linea", 0.5, 1.55, -2.5, 1.06, 1.6, -3.1, 0.3, GARFIO, esp = true },
		{ "MandibulaD", "linea", 1.06, 1.6, -3.1, 1.2, 1.5, -3.95, 0.26, GARFIO, esp = true },
		{ "MandibulaD", "linea", 1.2, 1.5, -3.95, 0.86, 1.32, -4.7, 0.22, 0x35130A, esp = true },
		{ "MandibulaD", "linea", 0.86, 1.32, -4.7, 0.3, 1.28, -4.98, 0.18, 0x35130A, esp = true },
		{ "MandibulaD", "linea", 0.3, 1.28, -4.98, 0.08, 1.36, -4.66, 0.13, 0x1E0A06, esp = true },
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
		-- vivaque: capa de obreras enganchadas que la tapa (escondida hasta usar F)
		{ "Vivaque", "caja", 3.1, 2.5, 4.4, 0, 1.5, 0, 0x3A1D12 },
		{ "Vivaque", "caja", 2.2, 3.5, 3.0, 0, 1.75, 0.1, 0x43230F },
		{ "Vivaque", "caja", 2.4, 1.9, 5.5, 0, 1.4, 0, 0x43230F },
		{ "Vivaque", "linea", 0.23, 1.34, -3.58, 0.43, 1.44, -3.38, 0.5, MARFIL, esp = true },
		{ "Vivaque", "linea", 0.53, 1.50, -3.28, 1.13, 1.80, -2.69, 0.34, CAFE, esp = true },
		{ "Vivaque", "linea", 1.21, 1.84, -2.61, 1.56, 2.02, -2.25, 0.56, NARANJA, esp = true },
		{ "Vivaque", "linea", 1.52, 2.74, -1.72, 1.61, 2.52, -1.54, 0.5, MARFIL, esp = true },
		{ "Vivaque", "linea", 1.65, 2.40, -1.45, 1.91, 1.73, -0.92, 0.34, CAFE, esp = true },
		{ "Vivaque", "linea", 1.95, 1.64, -0.85, 2.10, 1.24, -0.53, 0.56, NARANJA, esp = true },
		{ "Vivaque", "linea", 2.10, 1.00, 0.36, 2.03, 1.15, 0.61, 0.5, MARFIL, esp = true },
		{ "Vivaque", "linea", 1.99, 1.22, 0.73, 1.78, 1.67, 1.48, 0.34, CAFE, esp = true },
		{ "Vivaque", "linea", 1.75, 1.73, 1.58, 1.62, 2.00, 2.02, 0.56, NARANJA, esp = true },
		{ "Vivaque", "linea", 1.57, 2.30, 2.15, 1.38, 2.18, 2.35, 0.5, MARFIL, esp = true },
		{ "Vivaque", "linea", 1.29, 2.12, 2.45, 0.73, 1.75, 3.05, 0.34, CAFE, esp = true },
		{ "Vivaque", "linea", 0.66, 1.70, 3.13, 0.33, 1.48, 3.49, 0.56, NARANJA, esp = true },
		{ "Vivaque", "linea", 1.31, 2.25, -2.53, 1.24, 2.45, -2.32, 0.5, MARFIL, esp = true },
		{ "Vivaque", "linea", 1.21, 2.55, -2.21, 1.02, 3.16, -1.57, 0.34, CAFE, esp = true },
		{ "Vivaque", "linea", 0.99, 3.24, -1.49, 0.88, 3.59, -1.11, 0.56, NARANJA, esp = true },
		{ "Vivaque", "linea", 1.35, 3.24, -0.93, 1.39, 3.18, -0.64, 0.5, MARFIL, esp = true },
		{ "Vivaque", "linea", 1.41, 3.15, -0.50, 1.52, 2.96, 0.38, 0.34, CAFE, esp = true },
		{ "Vivaque", "linea", 1.54, 2.93, 0.49, 1.61, 2.82, 1.01, 0.56, NARANJA, esp = true },
		{ "Vivaque", "linea", 1.72, 2.18, 2.02, 1.52, 2.40, 1.98, 0.5, MARFIL, esp = true },
		{ "Vivaque", "linea", 1.42, 2.51, 1.96, 0.83, 3.18, 1.84, 0.34, CAFE, esp = true },
		{ "Vivaque", "linea", 0.75, 3.27, 1.82, 0.40, 3.66, 1.75, 0.56, NARANJA, esp = true },
		{ "Vivaque", "linea", 1.06, 3.55, -0.87, 0.95, 3.59, -0.59, 0.5, MARFIL, esp = true },
		{ "Vivaque", "linea", 0.90, 3.62, -0.45, 0.57, 3.74, 0.37, 0.34, CAFE, esp = true },
		{ "Vivaque", "linea", 0.53, 3.76, 0.49, 0.34, 3.83, 0.97, 0.56, NARANJA, esp = true },
		{ "Vivaque", "linea", 1.92, 0.74, -1.16, 1.93, 0.77, -0.86, 0.5, MARFIL, esp = true },
		{ "Vivaque", "linea", 1.94, 0.78, -0.71, 1.96, 0.86, 0.19, 0.34, CAFE, esp = true },
		{ "Vivaque", "linea", 1.97, 0.87, 0.31, 1.99, 0.91, 0.83, 0.56, NARANJA, esp = true },
	},
	pasiva = { nombre = "Rastro de caza", texto = "Cada 3 mordidas que pegas llega una obrera siguiendo tu olor y pelea 10 s. Con sus otras habilidades puedes juntar hasta 6." },
	alNacer = function(A, u)
		u.mem.rastro = 0
		if not u.cria then A.recurso(u, "Rastro", 0, 3, COL_CABEZA) return end
		-- las obreras nunca usan el vivaque: sin esas piezas el juego va más ligero
		for _, p in u.modelo:GetChildren() do
			if p:GetAttribute("Grupo") == "Vivaque" then p:Destroy() end
		end
	end,
	alMorder = function(A, u)
		if u.cria then return end
		local k = (u.mem.rastro or 0) + 1
		if k >= 3 then
			k = 0
			A.sonido("alerta", u, 2)
			obreras(A, u, A.frente(u, -4 * A.escala(u), A.azar:NextNumber(-3, 3)))
		end
		u.mem.rastro = k
		A.recurso(u, "Rastro", k, 3, COL_CABEZA)
	end,
	alRecibir = function(A, u, atacante, n, opc)
		if u.mem.vivaque and opc.mordida and atacante ~= u then A.estado(atacante, "sangrado", 3, 5, u) end
		return n
	end,
	poses = {
		lanzar = { { 0 }, { 0.3, Cuerpo = { 0, 0.5, 0.9, 24, 0, 0 }, Cabeza = { 16, 0, 0 }, Mandibulas = 42, Patas1 = { 30, 0, 0 }, Gaster = { 18, 0, 0 } }, { 0.42, Cuerpo = { 0, -0.2, -1.1, -10, 0, 0 }, Cabeza = { -8, 0, 0 }, Mandibulas = 55 }, { 0.75, Cuerpo = { 0, -0.1, -0.7, -6, 0, 0 }, Mandibulas = 40 }, { 1 } },
		tiron = { { 0 }, { 0.16, Cuerpo = { 0, 0.3, 1.2, 18, 0, 0 }, Cabeza = { 24, 0, 0 }, Mandibulas = -8, Patas1 = { 20, 0, 0 } }, { 0.4, Cuerpo = { 0, 0.1, 0.8, 8, 12, 0 }, Cabeza = { 8, 0, 0 } }, { 0.65 } },
		vivaque = { mantiene = true, { 0 }, { 0.18, Cuerpo = { 0, 0.4, 0, 10, 0, 0 }, Antenas = { 30, 0, 0 } }, { 0.48, Cuerpo = { 0, -0.7, 0, 0, 0, 0 }, Cabeza = { -28, 0, 0 }, Gaster = { 34, 0, 0 }, Patas = { 0, 0, 26 }, Antenas = { -50, 0, 0 } } },
		brotar = { { 0, Cuerpo = { 0, -0.7, 0, 0, 0, 0 }, Cabeza = { -28, 0, 0 } }, { 0.14, Cuerpo = { 0, 1, 0.4, 32, 0, 0 }, Cabeza = { 20, 0, 0 }, Mandibulas = 58, Patas1 = { 35, 0, 0 } }, { 0.32, Cuerpo = { 0, -0.2, -1, -9, 0, 0 }, Mandibulas = 8 }, { 0.75 } },
	},
	habilidades = {
		{ nombre = "Cadena viva", texto = "Tus obreras se enganchan de las patas y salen disparadas en fila: 18 / 26 / 36 y te traen a la enemiga. 1 / 2 / 2 se quedan mordiéndola. Si no agarra a nadie, la fila queda 4 s como puente: encima se corre 45 % más.",
			espera = 9, carga = 0.38, pose = "lanzar", rango = 20,
			cuando = function(A, u) return u.blanco ~= nil and (A.pos(u.blanco) - A.pos(u)).Magnitude > 6 * A.escala(u) end, -- pegada no hace falta
			aviso = function(A, u) A.sonido("cavar", u, 1.9) end,
			usar = function(A, u, n)
				local largo, dano, IDA = ({ 20, 24, 29 })[n], ({ 18, 26, 36 })[n], 0.3
				local o, m = A.pos(u), A.mira(u)
				local b = A.objetivo(u, largo, 50)
				if b then
					local d = A.plano(A.pos(b) - o)
					if d.Magnitude > 0.5 then m = d.Unit end
				end
				A.fxPropio(u, "cadena", { modelo = u.modelo, de = o, a = o + m * largo, ida = IDA })
				A.sonido("morder", u, 1.5)
				local v
				local t0, va = os.clock(), 0
				while true do
					local k = math.min(1, (os.clock() - t0) / IDA)
					while va <= largo * k and not v do -- revisa todo el tramo, aunque el servidor se salte un cuadro
						v = A.enemigos(u, o + m * va, 2.4)[1]
						va += 2
					end
					if v or k >= 1 then break end
					if not A.esperar(u, 0.03) then return end
				end
				if v then
					A.danar(u, v, dano, "CADENA", { empuje = 0 })
					local p = A.pos(v)
					if A.viva(v) then
						local t = math.clamp((p - o).Magnitude / 48, 0.2, 0.55)
						A.fxPropio(u, "agarre", { modelo = u.modelo, victima = v.modelo, dura = t + 0.2 })
						A.pose(u, "tiron")
						A.sonido("golpe", v, 1.2)
						A.estado(v, "enredada", t + 0.45, nil, u)
						A.jalar(v, A.pos(u), t, math.max(({ 3.8, 4.2, 4.6 })[n] * A.escala(u), A.radio(u) + A.radio(v) + 2)) -- queda en medio de los garfios
						if not A.esperar(u, t) then return end
						if A.viva(v) then p = A.pos(v) end
					end
					for i = 1, ({ 1, 2, 2 })[n] do obreras(A, u, p + Vector3.new(if i == 1 then 3.5 else -3.5, 0, 2)) end
				else
					-- puente: se corre más rápido encima
					local a, z = A.suelo(o - Vector3.new(0, 20, 0)), A.suelo(o + m * largo - Vector3.new(0, 20, 0))
					A.fxPropio(u, "puente", { modelo = u.modelo, a = a, z = z, dura = 4 })
					A.texto(u, "¡PUENTE!", Color3.fromRGB(240, 215, 165))
					local t1 = os.clock()
					while os.clock() - t1 < 4 and u.raiz.Parent do
						for _, x in A.aliadas(u, (a + z) / 2, largo / 2 + 4, true) do
							local d = A.plano(A.pos(x) - a)
							local av = d:Dot(m)
							if av > -4 and av < largo + 4 and (d - m * av).Magnitude < 5 then A.estado(x, "rapida", 0.7, 0.45, u) end
						end
						task.wait(0.2)
					end
				end
			end },
		{ nombre = "Vivaque", texto = "Las obreras te cubren con sus cuerpos: escudo de 60 / 95, más 18 por cada una que tenías cerca, y quien te muerde sangra. A los 2.4 s revientan en abanico: 24 / 36 y salen 3 / 4 obreras más las que se subieron. Si rompen el escudo antes, no hay asalto.",
			espera = 18, carga = 0.5, pose = "vivaque", rango = 10,
			aviso = function(A, u)
				A.sonido("alerta", u, 1.5)
				local de = {}
				for _, x in vivas(A, u) do table.insert(de, A.pos(x)) end
				A.fxPropio(u, "trepan", { modelo = u.modelo, de = de, dura = 0.5 })
			end,
			usar = function(A, u, n)
				local s, subidas = u.serie, 0
				for _, x in vivas(A, u) do
					if (A.pos(x) - A.pos(u)).Magnitude < 34 then
						subidas += 1
						x.retirado, x.muerta = true, true
						x.modelo:Destroy()
					end
				end
				local DURA = 2.4
				A.mostrar(u, "Vivaque", true)
				u.mem.vivaque = true
				A.estado(u, "escudo", DURA + 0.2, ({ 0, 60, 95 })[n] + 18 * subidas, u)
				A.estado(u, "plantada", DURA, nil, u)
				A.estado(u, "firme", DURA, nil, u)
				A.ocupar(u, DURA + 0.2)
				A.sonido("romper", u, 0.8)
				A.fx("polvo", { pos = A.pies(u), n = 10 })
				local roto = false
				A.durante(u, DURA, 0.15, function()
					roto = not A.tiene(u, "escudo")
					return roto
				end)
				if not A.viva(u) or u.serie ~= s then return end
				u.mem.vivaque = nil
				A.mostrar(u, "Vivaque", false)
				for _, e in { "plantada", "firme", "escudo" } do A.quitar(u, e) end
				A.pose(u, "brotar")
				A.fx("estallido", { pos = A.pos(u), color = { COL_CUERPO, COL_PANZA, COL_CABEZA }, n = 18, fuerza = 24, tam = 0.8 })
				if roto then
					A.texto(u, "¡SE ROMPIÓ!", Color3.fromRGB(255, 120, 90))
					return
				end
				if not A.esperar(u, 0.12) then return end
				local largo = ({ 0, 17, 21 })[n]
				local m = A.mira(u)
				A.fxPropio(u, "abanico", { pos = A.pies(u), dir = m, largo = largo + 3 })
				A.fx("temblor", { fuerza = 1, pos = A.pos(u) })
				A.sonido("desplome", u, 1.7)
				A.sonido("alerta", u, 1.1)
				for _, v in A.enCono(u, largo, 120) do
					A.danar(u, v, ({ 0, 24, 36 })[n], "ASALTO", { empuje = 0 })
					A.empujar(v, A.pos(u), 32, 12)
				end
				local cuantas = math.min(6, n + 1 + subidas)
				for i = 1, cuantas do
					local a = math.rad(if cuantas > 1 then -50 + 100 * (i - 1) / (cuantas - 1) else 0)
					obreras(A, u, A.pos(u) + CFrame.Angles(0, a, 0):VectorToWorldSpace(m) * (4 + 3 * A.escala(u)))
				end
			end },
	},
	fx = {
		-- fila de obreras enganchadas que se estira. Luego "agarre" o "puente" le dicen qué hacer
		cadena = function(C, p)
			local r = C.raiz(p.modelo)
			if not r then return end
			local yo = { corte = os.clock() + p.ida + 0.35 }
			cadenas[p.modelo] = yo
			local largo = (p.a - p.de).Magnitude
			local n = math.clamp(math.floor(largo / 2.1), 6, 13)
			local filas = {}
			for i = 1, n do
				local poner, borrar = hormiguita(C, 1.05, 6)
				filas[i] = { poner = poner, borrar = borrar, f = C.azar:NextNumber(0, 6) }
			end
			local t0 = os.clock()
			C.cuadros(5.5, function()
				local t = os.clock()
				if t > yo.corte or cadenas[p.modelo] ~= yo or not r.Parent then error("fin") end
				local base, punta = r.Position + r.CFrame.LookVector * 2, p.a
				local k = math.min(1, (t - t0) / p.ida)
				if yo.victima then
					local rv = C.raiz(yo.victima)
					if not rv then error("fin") end
					punta = rv.Position
				elseif yo.a then
					base, punta = yo.a + Vector3.new(0, 0.45, 0), yo.z + Vector3.new(0, 0.45, 0)
				else
					punta = base:Lerp(p.a, k)
				end
				local d = punta - base
				if d.Magnitude < 0.5 then d = r.CFrame.LookVector end
				local cf = CFrame.lookAt(base, base + d)
				for i, x in filas do
					-- la fila sale empujada desde la cabeza: las últimas aparecen al final
					local lugar = if k < 1 and not yo.victima then d.Magnitude - (n - i) * largo / n else d.Magnitude * i / n
					local onda = math.sin(t * 16 + i * 1.3)
					local vibra = if yo.a then 0.05 else 0.3
					x.poner(cf * CFrame.new(onda * vibra, math.cos(t * 13 + i) * vibra, -lugar) * CFrame.Angles(0, onda * 0.15, if yo.a then 0 else i % 2 * math.pi + onda * 0.2), if lugar < 0 then 1 else 0)
				end
			end, function()
				if cadenas[p.modelo] == yo then cadenas[p.modelo] = nil end
				for _, x in filas do x.borrar() end
			end)
		end,
		agarre = function(C, p)
			local c = cadenas[p.modelo]
			if c then c.victima, c.corte = p.victima, os.clock() + p.dura end
		end,
		puente = function(C, p)
			local c = cadenas[p.modelo]
			if c then c.a, c.z, c.corte = p.a, p.z, os.clock() + p.dura end
		end,
		-- obreras que corren desde el piso y se le suben
		trepan = function(C, p)
			local r = C.raiz(p.modelo)
			if not r then return end
			local s = p.modelo:GetAttribute("Escala") or 1
			for i = 1, 12 do
				local a = i / 12 * math.pi * 2
				local de = p.de[i] or r.Position + Vector3.new(math.cos(a) * 11, -1.3 * s, math.sin(a) * 11)
				local poner, borrar = hormiguita(C, 0.75, p.dura + 0.6)
				local tarde = C.azar:NextNumber(0, 0.25)
				C.cuadros(p.dura + 0.15, function(k)
					local q = math.clamp((k - tarde) / (1 - tarde), 0, 1)
					local meta = r.Position + Vector3.new(math.cos(a) * 1.5 * s, 0.5 * s, math.sin(a) * 1.5 * s)
					local pos = de:Lerp(meta, q) + Vector3.new(0, math.sin(q * math.pi) * 1.5, 0)
					poner(CFrame.lookAt(pos, meta + Vector3.new(0, 0.1, 0.1)))
				end, borrar)
			end
		end,
		-- frente de asalto: abanico de obreras corriendo por el piso
		abanico = function(C, p)
			local base = CFrame.lookAt(p.pos, p.pos + p.dir)
			for i = 1, 20 do
				local a = math.rad(-58 + 116 * (i - 1) / 19)
				local poner, borrar = hormiguita(C, C.azar:NextNumber(0.75, 1.05), 1.4)
				local lejos, tarde = p.largo * C.azar:NextNumber(0.75, 1.05), C.azar:NextNumber(0, 0.18)
				C.cuadros(0.75, function(k)
					local q = math.clamp((k - tarde) / (1 - tarde), 0, 1)
					poner(base * CFrame.Angles(0, a, 0) * CFrame.new(math.sin(k * 25 + i) * 0.2, 0.5 + math.abs(math.sin(k * 20 + i)) * 0.35, -2 - lejos * (1 - (1 - q) ^ 1.6)), if q > 0.8 then (q - 0.8) * 5 else 0)
				end, borrar)
			end
		end,
	},
}
