-- LABORATORIO (se puede borrar entero). ModuleScript en ServerScriptService.
-- Arma el cuerpo de una especie a partir de su lista de piezas. El formato está en src/lab/LEEME.md
local Cuerpos = require(script.Parent.Cuerpos)
local P = Cuerpos.partes
local Config = require(game:GetService("ReplicatedStorage").Config)
local Vestidor = {}

local PADRES = { Cabeza = "Torax", Gaster = "Torax", Cola = "Gaster" }
local function espejo(nombre) return (nombre:gsub("D(%d*)$", "I%1")) end
local function familia(nombre) return (nombre:gsub("[DI]%d*$", "")) end -- MandibulaD -> Mandibula

local function padreDe(e, g)
	if g == "Torax" then return nil end
	local p = e.padres and (e.padres[g] or e.padres[familia(g)])
	if p then return p end
	if PADRES[g] then return PADRES[g] end
	if g:match("^Mandibula") or g:match("^Antena") then return "Cabeza" end
	return "Torax"
end

-- { grupo, clase, tam, cf, color, opciones } ya con espejos, en espacio del molde (piso en y = 0, frente hacia -Z)
local function despiezar(e, forma)
	local lista = {}
	local piezas = (e.modelosPorForma and e.modelosPorForma[forma]) or e.modelo
	for _, r in piezas do
		local clase, tam, cf, color = r[2], nil, nil, r[9]
		if clase == "linea" then
			local a, b, g = Vector3.new(r[3], r[4], r[5]), Vector3.new(r[6], r[7], r[8]), r[9]
			color = r[10]
			local largo = (b - a).Magnitude + g * 0.5
			if r[1]:match("^Pata") or r[1]:match("^Tibia") then g *= Config.PATAS end -- más gruesas, igual de largas
			tam = Vector3.new(g, g, largo)
			local arriba = if math.abs((b - a).Unit.Y) > 0.99 then Vector3.zAxis else Vector3.yAxis
			cf = CFrame.lookAt((a + b) / 2, b, arriba)
		else
			tam = Vector3.new(r[3], r[4], r[5])
			cf = CFrame.new(r[6], r[7], r[8]) * CFrame.Angles(math.rad(r.rx or 0), math.rad(r.ry or 0), math.rad(r.rz or 0))
		end
		table.insert(lista, { r[1], clase, tam, cf, color, r, clase == "linea" and Vector3.new(r[3], r[4], r[5]) })
		if r.esp then
			local x, y, z = cf:ToEulerAnglesXYZ()
			local p = cf.Position
			local otro = CFrame.new(-p.X, p.Y, p.Z) * CFrame.Angles(x, -y, -z)
			table.insert(lista, { espejo(r[1]), clase, tam, otro, color, r, clase == "linea" and Vector3.new(-r[3], r[4], r[5]) })
		end
	end
	return lista
end

local function articulacion(e, g, lista)
	local a = e.articulaciones and e.articulaciones[g]
	if a then return Vector3.new(a[1], a[2], a[3]) end
	local otra = e.articulaciones and e.articulaciones[(g:gsub("I(%d*)$", "D%1"))]
	if otra then return Vector3.new(-otra[1], otra[2], otra[3]) end
	for _, d in lista do
		if d[1] == g and d[7] then return d[7] end
	end
	for _, d in lista do
		if d[1] == g then return d[4].Position end
	end
	return Vector3.zero
end

-- unión con ejes derechos (los del cuerpo), aunque la pieza esté girada
local function unir(nombre, a, b, donde)
	local m = Instance.new("Motor6D")
	m.Name, m.Part0, m.Part1 = nombre, a, b
	m.C0, m.C1 = a.CFrame:ToObjectSpace(donde), b.CFrame:ToObjectSpace(donde)
	m.Parent = b
	return m
end

-- cuánto crece y a dónde se mueve cada grupo, contando lo que crece su padre. Regresa transformar(grupo) y dónde se articula cada uno
local function crecer(e, forma, lista)
	local puntos, factor, pasos = {}, {}, {}
	for _, d in lista do
		local g = d[1]
		if puntos[g] == nil then
			puntos[g] = articulacion(e, g, lista)
			local c = e.crece and (e.crece[g] or e.crece[familia(g)])
			factor[g] = if c then c[forma] or 1 else 1
		end
	end
	local function transformar(g)
		if pasos[g] then return pasos[g] end
		local padre = padreDe(e, g)
		if padre and not puntos[padre] then padre = "Torax" end
		local arriba = if padre and padre ~= g then transformar(padre) else { k = 1, f = function(p) return p end }
		local j, k = puntos[g], factor[g]
		pasos[g] = { k = arriba.k * k, padre = padre, f = function(p) return arriba.f(j + (p - j) * k) end }
		return pasos[g]
	end
	return transformar, puntos
end

-- Qué tan grande se ve, a escala 1: promedio del cuerpo (tórax, cabeza y abdomen) y de lo que abarcan las patas, sin lo que carga ni las antenas
local CUERPO = { Torax = true, Cabeza = true, Gaster = true, Cola = true, Reserva = true }
function Vestidor.medir(e, forma)
	local lista = despiezar(e, forma)
	local transformar = crecer(e, forma, lista)
	local function caja(vale)
		local a, b = Vector3.one * math.huge, Vector3.one * -math.huge
		for _, d in lista do
			if vale(d[1]) then
				local t = transformar(d[1])
				local p, r, m = t.f(d[4].Position), d[4].Rotation, d[3] * t.k / 2
				local mitad = (r.RightVector * m.X):Abs() + (r.UpVector * m.Y):Abs() + (r.LookVector * m.Z):Abs()
				a, b = a:Min(p - mitad), b:Max(p + mitad)
			end
		end
		return b - a
	end
	local c = caja(function(g) return CUERPO[g] end)
	local p = caja(function(g) return g:match("^Pata") or g:match("^Tibia") end)
	return math.sqrt((c.X * c.Y * c.Z) ^ (1 / 3) * math.sqrt(p.X * p.Z))
end

-- Por cuánto se dibuja más grande o más chica que su Escala para caer en su grupo de tamaño, y cuál es ese grupo (Config.TALLAS)
local juegan, tallas = {}, {}
for _, x in Config.JUGABLES do juegan[x.id] = true end
local function talla(e, forma)
	if not juegan[e.id] then return 1, 1 end
	local grupo = Config.TALLAS[e.id] or 1
	if type(grupo) == "table" then grupo = grupo[forma] end
	local clave = e.id .. forma
	if not tallas[clave] then
		local suya = e.formas and e.formas[forma] and e.formas[forma].escala or Config.FORMAS[forma].escala * (e.stats and e.stats.escala or 1)
		tallas[clave] = Config.TALLA_MEDIANA[forma] * grupo / (Vestidor.medir(e, forma) * suya)
	end
	return tallas[clave], grupo
end

-- s: su Escala (zona de golpe, paso, altura). natural: se dibuja tal cual a esa escala, sin acomodarla en su grupo de tamaño (las crías)
function Vestidor.vestir(modelo, e, forma, s, color, natural)
	if e.cuerpo == "molde" then
		Cuerpos.vestir(modelo, "hormiga", forma, s, color)
		return
	end
	for _, d in modelo:GetChildren() do
		if d:GetAttribute("Visual") then d:Destroy() end
	end
	P.colisiones(modelo, s)
	local raiz = modelo.HumanoidRootPart
	local origen = raiz.CFrame * CFrame.new(0, -1.5 * s, 0)
	local lista = despiezar(e, forma)
	local transformar, puntos = crecer(e, forma, lista)
	local k, grupo = 1, 1
	if not natural then k, grupo = talla(e, forma) end
	local ve = s * k -- la escala a la que se dibuja: las patas siguen en el piso, porque todo crece desde ahí
	local grupos, orden = {}, {}
	for _, d in lista do
		local t = transformar(d[1])
		local o = d[6]
		local p = P.pieza(modelo, "Lab", d[3] * t.k * ve, origen * (CFrame.new(t.f(d[4].Position) * ve) * d[4].Rotation), Color3.fromHex(string.format("%06X", d[5])))
		if d[2] == "bola" then p.Shape = Enum.PartType.Ball elseif d[2] == "cil" then p.Shape = Enum.PartType.Cylinder end
		if o.neon then p.Material = Enum.Material.Neon elseif o.vidrio then p.Material = Enum.Material.Glass end
		if o.alfa then p.Transparency = o.alfa end
		p:SetAttribute("Grupo", d[1])
		p:SetAttribute("Alfa", o.alfa or 0)
		if not grupos[d[1]] then
			grupos[d[1]] = {}
			table.insert(orden, d[1])
		end
		table.insert(grupos[d[1]], p)
	end
	local macizo = {}
	for _, n in { "Torax", "Gaster", "Cabeza" } do
		for _, p in grupos[n] or {} do
			-- la zona de golpe es la de una mediana, aunque ella se vea chica o grande
			local q = origen:ToObjectSpace(p.CFrame)
			table.insert(macizo, { Size = p.Size / grupo, CFrame = origen * (q.Rotation + q.Position / grupo) })
		end
	end
	P.ponerCasco(modelo, raiz, macizo, s)
	local torax = grupos.Torax[1]
	local nucleo = P.pieza(modelo, "Nucleo", Vector3.one * 0.2, raiz.CFrame.Rotation + torax.Position, Color3.new())
	nucleo.Transparency = 1
	nucleo:SetAttribute("Alfa", 1)
	unir("Cuerpo", raiz, nucleo, nucleo.CFrame) -- esta la mueve Cliente
	unir("Lab_Cuerpo", nucleo, torax, nucleo.CFrame) -- y esta, las poses del laboratorio
	for _, g in orden do
		local piezas = grupos[g]
		local t = transformar(g)
		if g ~= "Torax" then
			local nombre = if g:match("^Pata") then "Pata" elseif g:match("^Mandibula") then g else "Lab_" .. g
			local donde = raiz.CFrame.Rotation + (origen * (t.f(puntos[g]) * ve))
			local m = unir(nombre, grupos[t.padre][1], piezas[1], donde)
			if nombre == "Pata" then
				m:SetAttribute("Lado", if g:match("^PataD") then 1 else -1)
				m:SetAttribute("Indice", tonumber(g:sub(-1)))
			end
		end
		for i = 2, #piezas do P.soldar(piezas[1], piezas[i]) end
	end
	-- lo que empieza escondido (hojas, escudos, bultos): se enseña con A.mostrar
	for _, g in e.ocultos or {} do Vestidor.mostrar(modelo, g, false) end
	modelo:SetAttribute("Escala", s)
	modelo:SetAttribute("Talla", ve) -- lo que va pegado al cuerpo (poses, bola, rayas) usa esta
	modelo:SetAttribute("Forma", forma)
end

function Vestidor.mostrar(modelo, grupo, si)
	for _, p in modelo:GetChildren() do
		local g = p:GetAttribute("Grupo")
		if g and (g == grupo or familia(g) == grupo) then
			p:SetAttribute("Oculta", if si then nil else true)
			p.Transparency = if si then p:GetAttribute("Alfa") or 0 else 1
		end
	end
end

-- todo el cuerpo casi transparente (camuflaje) o normal
function Vestidor.velar(modelo, alfa)
	for _, p in modelo:GetChildren() do
		if p:GetAttribute("Visual") and p.Name ~= "Casco" and p.Name ~= "Nucleo" and not p:GetAttribute("Oculta") then
			p.Transparency = math.max(p:GetAttribute("Alfa") or 0, alfa)
		end
	end
end

-- figura quieta para el museo
local function aquietar(m, cf, padre)
	m:PivotTo(cf)
	m.Humanoid:Destroy()
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false end
	end
	m.Parent = padre
	return m
end
function Vestidor.figura(e, forma, s, cf, padre, color)
	local m = Cuerpos.base(e.id)
	game:GetService("CollectionService"):RemoveTag(m, "Hormiga")
	Vestidor.vestir(m, e, forma, s, color)
	return aquietar(m, cf * CFrame.new(0, 1.5 * s, 0), padre)
end
-- lo mismo con una reina o un bicho: recibe lo que pide Cuerpos.vestir
function Vestidor.quieta(nombre, padre, tipo, forma, s, ...)
	local m = Cuerpos.base(nombre)
	game:GetService("CollectionService"):RemoveTag(m, "Hormiga")
	Cuerpos.vestir(m, tipo, forma, s, ...)
	return aquietar(m, CFrame.new(0, 1.5 * s, 0), padre)
end

return Vestidor
