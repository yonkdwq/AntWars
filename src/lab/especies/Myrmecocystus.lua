-- Mielera mexicana: su barriga es la despensa. Saca una gota en la boca y otra aliada la pica para curarse.
local PALIDO, CLARO, CAFE, OSCURO, NEGRO = 0xBE7838, 0xE2A85C, 0x854222, 0x45251B, 0x120C08
local MIEL, MIEL2, PLACA = 0xC79A2B, 0xF0D26A, 0x59301D
local AMBAR = Color3.fromRGB(230, 190, 70)
local DORADO, DORADO2 = Color3.fromHex(string.format("%06X", MIEL)), Color3.fromHex(string.format("%06X", MIEL2)) -- igual que Vestidor, para reconocer la miel
local TONOS = { DORADO, DORADO2, Color3.fromRGB(148, 112, 28) }
-- por forma: Obrera (sin habilidad), Soldado, Major, Supermajor
local GUARDA = { 0, 1, 2, 3 } -- gotas que caben en la barriga
local CURA = { 0, 38, 46, 58 } -- vida que da cada gota
local RELLENA = 9 -- segundos en volver a hacer una gota
local OFRECE = 6 -- segundos que sostiene la gota en la boca; si nadie la pica, se la vuelve a tragar

-- Cada placa conserva su largo. El tejido entre placas se distiende.
local tweens = game:GetService("TweenService")
local cambio = TweenInfo.new(0.19, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local function volumen(forma, gotas)
	local f = if forma == 1 then 0 else math.clamp(gotas / GUARDA[forma], 0, 1)
	local k = ({0, 0.92, 1.18, 1.47})[forma] * f
	return 1 + k, 1 + 0.64*k, 0.19*k
end

local function ajustar(u, nivel)
	local m = u.mem
	if m.nivel == nivel then return end
	local inicio = m.nivel == nil
	m.nivel = nivel
	if not m.bandas then
		m.bandas = {}
		for _, p in u.modelo:GetChildren() do
			if p:GetAttribute("Grupo") ~= "Reserva" then continue end
			local w = p:FindFirstChildOfClass("Weld")
			if w then
				local miel = p.Color == DORADO or p.Color == DORADO2
				table.insert(m.bandas, {p=p, w=w, pos=w.C0.Position, tam=p.Size, color=p.Color, miel=miel})
			end
		end
	end
	local ancho, largo, subida = volumen(u.forma, nivel)
	local s = u.modelo:GetAttribute("Escala") or 1
	local function mover(obj, props)
		if inicio then
			for k, v in props do obj[k] = v end
		else
			tweens:Create(obj, cambio, props):Play()
		end
	end
	for _, b in m.bandas do
		local pos = b.pos * Vector3.new(ancho, ancho, largo) + Vector3.new(0, subida*s, 0)
		local tam = b.tam * Vector3.new(ancho, ancho, if b.miel then largo else 1)
		local tono = if b.miel and nivel == 0 then Color3.fromHex("744026") else b.color
		mover(b.w, {C0=CFrame.new(pos)})
		mover(b.p, {Size=tam, Color=tono})
	end
end

local function ponerMiel(A, u, n)
	local m, tope = u.mem, GUARDA[u.forma]
	m.miel = math.clamp(n, 0, tope)
	if u.forma > 1 then A.recurso(u, "Miel", m.miel, tope, AMBAR) end
	ajustar(u, m.miel)
end
local function guardarBolita(A, u, regresa)
	u.mem.bolita = nil
	A.mostrar(u, "Bolita", false)
	A.pose(u, nil)
	if regresa then ponerMiel(A, u, u.mem.miel + 1) end
end

local molde = {
	-- cuerpo delgado, claro
	{ "Torax", "caja", 0.7, 0.62, 1.6, 0, 1.7, 0, PALIDO },
	{ "Torax", "caja", 0.8, 0.62, 0.74, 0, 1.92, -0.5, CLARO, rx = -6 },
	{ "Torax", "caja", 0.54, 0.34, 0.6, 0, 1.98, 0.12, PALIDO },
	{ "Torax", "caja", 0.62, 0.66, 0.6, 0, 1.88, 0.6, CLARO, rx = 16 },
	{ "Torax", "caja", 0.32, 0.32, 0.5, 0, 1.72, -1.05, CAFE },
	{ "Torax", "caja", 0.4, 0.7, 0.2, 0, 1.82, 1.08, CLARO },
	{ "Torax", "caja", 0.24, 0.24, 0.5, 0, 1.56, 1.2, CAFE },
	-- cabeza ovalada, ojos grandes y negros (es nocturna)
	{ "Cabeza", "caja", 0.98, 0.78, 1.1, 0, 1.78, -1.72, CLARO },
	{ "Cabeza", "caja", 0.76, 0.92, 0.8, 0, 1.82, -1.6, PALIDO },
	{ "Cabeza", "caja", 0.7, 0.44, 0.3, 0, 1.62, -2.34, CAFE },
	{ "Cabeza", "caja", 0.2, 0.36, 0.42, 0.46, 1.96, -1.8, NEGRO, esp = true },
	{ "Cabeza", "caja", 0.06, 0.1, 0.12, 0.57, 2.05, -1.88, 0xF4EBDD, esp = true },
	{ "MandibulaD", "linea", 0.24, 1.55, -2.2, 0.4, 1.5, -2.66, 0.18, CAFE, esp = true },
	{ "MandibulaD", "linea", 0.4, 1.5, -2.66, 0.1, 1.48, -2.88, 0.14, OSCURO, esp = true },
	{ "AntenaD", "linea", 0.24, 2.0, -2.05, 0.85, 2.85, -2.45, 0.11, PALIDO, esp = true },
	{ "AntenaD", "linea", 0.85, 2.85, -2.45, 1.05, 2.45, -3.45, 0.1, CAFE, esp = true },
	-- El pecíolo y la primera pieza quedan fijos. La reserva crece hacia atrás.
	{ "Gaster", "caja", 0.55, 0.51, 0.4, 0, 1.7, 1.51, OSCURO },
	{ "Reserva", "caja", 0.46, 0.42, 0.27, 0, 1.75, 1.54, PLACA },
	{ "Reserva", "caja", 0.54, 0.52, 0.28, 0, 1.75, 1.71, MIEL },
	{ "Reserva", "caja", 0.8, 0.76, 0.29, 0, 1.75, 1.97, MIEL },
	{ "Reserva", "caja", 1.01, 0.98, 0.77, 0, 1.75, 2.35, MIEL },
	{ "Reserva", "caja", 0.81, 1.12, 0.53, 0, 1.75, 2.35, MIEL2 },
	{ "Reserva", "caja", 1.14, 0.72, 0.51, 0, 1.75, 2.33, MIEL2 },
	{ "Reserva", "caja", 1.19, 0.4, 0.32, 0, 1.81, 2.3, MIEL2 },
	{ "Reserva", "caja", 0.78, 0.75, 0.29, 0, 1.75, 2.84, MIEL },
	{ "Reserva", "caja", 0.51, 0.48, 0.24, 0, 1.75, 3.07, MIEL },
	{ "Reserva", "caja", 0.69, 0.15, 0.25, 0, 2.1, 1.89, CAFE },
	{ "Reserva", "caja", 0.78, 0.13, 0.31, 0, 2.29, 2.17, PLACA },
	{ "Reserva", "caja", 0.76, 0.14, 0.31, 0, 2.28, 2.5, PLACA },
	{ "Reserva", "caja", 0.67, 0.17, 0.27, 0, 2.08, 2.84, PLACA },
	{ "Reserva", "caja", 0.35, 0.35, 0.21, 0, 1.78, 3.18, OSCURO },
	-- patas larguísimas y delgadas
	{ "PataD1", "linea", 0.34, 1.6, -0.5, 1.35, 2.7, -1.25, 0.18, PALIDO, esp = true },
	{ "PataD1", "linea", 1.35, 2.7, -1.25, 2.3, 0.1, -2.35, 0.12, CAFE, esp = true },
	{ "PataD2", "linea", 0.34, 1.6, 0.05, 1.6, 2.8, 0.05, 0.18, PALIDO, esp = true },
	{ "PataD2", "linea", 1.6, 2.8, 0.05, 2.8, 0.1, 0.1, 0.12, CAFE, esp = true },
	{ "PataD3", "linea", 0.34, 1.6, 0.6, 1.55, 2.85, 1.35, 0.18, PALIDO, esp = true },
	{ "PataD3", "linea", 1.55, 2.85, 1.35, 2.75, 0.1, 2.9, 0.12, CAFE, esp = true },
	{ "Bolita", "caja", 0.5, 0.365, 0.5, 0, 1.36, -2.81, MIEL },
	{ "Bolita", "caja", 0.39, 0.506, 0.39, 0, 1.37, -2.81, MIEL2 },
	{ "Bolita", "caja", 0.288, 0.154, 0.288, 0, 1.15, -2.81, 0x94701C },
	{ "Bolita", "caja", 0.518, 0.096, 0.134, 0, 1.48, -2.81, 0xFFE99F },
}

local modelos = {}
for i = 1, 4 do
	local lista = {}
	local radio = ({0.72,0.84,0.91,0.96})[i]
	local largo = ({0.79,0.90,0.98,1.03})[i]
	local cuerpo = ({0.84,0.97,1.08,1.14})[i]
	for _, pieza in molde do
		local p = table.clone(pieza)
		local g = p[1]
		if g=="Reserva" then
			-- El primer anillo conserva su anclaje. El llenado sigue a cargo de ajustar.
			p[3] *= radio
			p[4] *= radio
			p[7] = 1.75+(p[7]-1.75)*radio
			p[5] *= largo
			p[8] = 1.54+(p[8]-1.54)*largo
		elseif g=="Torax" or g=="Cabeza" then
			p[3] *= cuerpo
			p[6] *= cuerpo
			p[4] *= cuerpo
			p[7] = 1.7+(p[7]-1.7)*cuerpo
		elseif g:match("^Pata") or g=="MandibulaD" then
			p[9] *= cuerpo
		end
		table.insert(lista, p)
	end
	modelos[i] = lista
end

return {
	nombre = "Hormiga mielera", cientifico = "Myrmecocystus mexicanus", rol = "Apoyo",
	lema = "Tiene miel en la boca. Pícale.",
	real = "Vive en zonas secas de México y Estados Unidos. Algunas obreras, las repletas, cuelgan del techo del nido con el abdomen hinchado de líquido dulce y lo devuelven boca a boca cuando falta comida. En México se comen desde hace siglos.",
	stats = { vida = 1.04, dano = 0.84, velocidad = 1.05, espera = 0.95, escala = 0.95 },
	crece = { Cabeza = { 0.95, 1, 1.05, 1.08 } },
	padres = { Reserva = "Gaster", Bolita = "Cabeza" },
	ocultos = { "Bolita" },
	articulaciones = {
		Cabeza = { 0, 1.75, -1.1 }, Gaster = { 0, 1.75, 1.4 }, Cola = { 0, 1.8, 2.7 },
		MandibulaD = { 0.24, 1.55, -2.2 }, AntenaD = { 0.24, 2.0, -2.05 },
		Reserva = { 0, 1.75, 1.44 },
	},
	modelo = modelos[2],
	modelosPorForma = modelos,
	alNacer = function(A, u)
		u.mem.lista = os.clock() + RELLENA
		ponerMiel(A, u, GUARDA[u.forma])
	end,
	alPulso = function(A, u)
		local m = u.mem
		local caben = GUARDA[u.forma] - (if m.bolita then 1 else 0)
		if m.miel >= caben then m.lista = os.clock() + RELLENA
		elseif os.clock() >= m.lista then
			m.lista = os.clock() + RELLENA
			ponerMiel(A, u, m.miel + 1)
		end
		if m.bolita and os.clock() > m.bolita then guardarBolita(A, u, true) end
	end,
	-- una aliada picó la gota
	alProbar = function(A, u, v)
		if not u.mem.bolita then return end
		guardarBolita(A, u, false)
		A.fxPropio(u, "gota", { a = u.modelo, b = v.modelo, n = 3 })
		A.fx("aura", { modelo = v.modelo, color = AMBAR, n = 8, dura = 0.5 })
		A.sonido("poner", v, 1.7)
		A.curar(u, v, CURA[u.forma], "MIEL")
	end,
	poses = {
		buche = { { 0 }, { 0.14, Cuerpo = { 0, 0.1, 0.3, 8, 0, 0 }, Gaster = { -18, 0, 0 }, Cabeza = { 16, 0, 0 } }, { 0.26, Cuerpo = { 0, 0, -0.3, -6, 0, 0 }, Gaster = { 14, 0, 0 }, Cabeza = { 8, 0, 0 }, Mandibulas = 30 }, { 0.5 } },
		-- cabeza en alto con la gota entre las mandíbulas
		ofrece = { mantiene = true, { 0 }, { 0.1, Gaster = { 9, 0, 0 }, Mandibulas = 24 }, { 0.25, Cuerpo = { 0, 0.3, -0.2, 10, 0, 0 }, Cabeza = { 8, 0, 0 }, Mandibulas = 34, Antenas = { 20, 0, 0 } } },
	},
	fx = {
		-- La gota nace en las pinzas y se afina al pasar a la otra boca.
		gota = function(C, p)
			local a, b = C.raiz(p.a), C.raiz(p.b)
			if not a or not b then return end
			local function boca(modelo, raiz)
				local motor = modelo:FindFirstChild("Lab_Cabeza", true)
				local cabeza = motor and motor.Part1
				local s = modelo:GetAttribute("Escala") or 1
				return function()
					if cabeza and cabeza.Parent then
						local d = cabeza.Size.Z
						return cabeza.CFrame:PointToWorldSpace(Vector3.new(0,-0.24*d,-0.99*d))
					end
					return raiz.Position + raiz.CFrame.LookVector * (2.3*s)
				end
			end
			local desde, hasta = boca(p.a, a), boca(p.b, b)
			local s = (p.a:GetAttribute("Escala") or 1) * (0.64)
			local perfil = {
				{0,0,0,0.78,0.57,0.78,1},
				{0,0.01,0,0.61,0.79,0.61,2},
				{0,-0.33,0,0.45,0.24,0.45,3},
				{0,0.19,0,0.81,0.15,0.21,4},
			}
			local piezas = {}
			for i, l in perfil do
				piezas[i] = C.pieza({Size=Vector3.one*0.05, Color=TONOS[l[7]] or Color3.fromRGB(255,233,159), Position=desde()}, 0.65)
			end
			C.cuadros(0.24, function(k)
				if not a.Parent or not b.Parent then error("fin") end
				local f = math.clamp((k-0.34)/0.66,0,1)
				local t = f*f*(3-2*f)
				local g = s * math.max(0.06, math.min(1, (1-k)*5))
				local origen, destino = desde(), hasta()
				if a == b then destino = a.Position end
				local centro = origen:Lerp(destino,t) + Vector3.new(0, -0.24*g + math.sin(t*math.pi)*0.38*s, 0)
				for i, l in perfil do
					local q = piezas[i]
					q.Size = Vector3.new(l[4],l[5],l[6])*g
					q.CFrame = CFrame.new(centro) * a.CFrame.Rotation * CFrame.new(l[1]*g,l[2]*g,l[3]*g)
				end
			end, function() for _, q in piezas do q:Destroy() end end)
		end,
	},
	habilidades = {
		{ nombre = "Gota dorada", texto = "Se le encoge la barriga y saca una gota de miel en la boca. Otra aliada tiene que picarla (morder junto a ella) para curarse 38 / 46 / 58. Guarda 1 / 2 / 3 gotas y hace una cada 9 s. Si nadie la pica en 6 s, o si vuelves a usarla, se la traga y no la pierde.",
			espera = 1, carga = 0.3, pose = "buche", rango = 30,
			puede = function(A, u)
				if u.mem.miel >= 1 or u.mem.bolita then return true end
				A.texto(u, "SIN MIEL", AMBAR)
				return false
			end,
			cuando = function(A, u)
				if u.mem.miel < 1 or u.mem.bolita then return false end
				for _, v in A.aliadas(u, A.pos(u), 16) do
					if not v.fija and v.hum.Health < v.hum.MaxHealth * 0.8 then return true end
				end
				return false
			end,
			usar = function(A, u)
				local m = u.mem
				if m.bolita then
					guardarBolita(A, u, true)
					return
				end
				if m.miel < 1 then return false end
				ponerMiel(A, u, m.miel - 1)
				m.bolita = os.clock() + OFRECE
				A.mostrar(u, "Bolita", true)
				A.pose(u, "ofrece")
				A.sonido("poner", u, 1.4)
			end },
	},
}
