-- LABORATORIO (se puede borrar entero). ModuleScript en ServerScriptService.
-- Arma el cuerpo de una especie a partir de su lista de piezas. El formato está en src/lab/LEEME.md
local Cuerpos = require(script.Parent.Cuerpos)
local P = Cuerpos.partes
local Vestidor = {}
local MARCA = true -- placa del color de la colonia sobre el tórax. false la quita de todas las especies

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
			tam = Vector3.new(g, g, (b - a).Magnitude + g * 0.5)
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

-- Los modelos no se pintan del color de su colonia: llevan una placa chica en el lomo, del mismo tono que PuntosAliados.
-- Va en la caja más ancha del tórax que no tenga nada encima (espinas, jorobas, cabeza).
local function ponerMarca(modelo, torax, tapan, s, color)
	local mejor, puntos
	for _, p in torax do
		if p.Shape ~= Enum.PartType.Block or p.CFrame.UpVector.Y < 0.9 then continue end
		local ancho, largo = math.min(p.Size.X * 0.62, 0.7 * s), math.min(p.Size.Z * 0.62, 0.6 * s)
		for _, z in { 0, 0.16, -0.16 } do
			local cf = p.CFrame * CFrame.new(0, p.Size.Y / 2, z * p.Size.Z)
			local libres = 0
			for _, x in { -0.5, 0, 0.5 } do
				for _, l in { -0.5, 0, 0.5 } do
					local tapado = false
					for _, h in { 0.05, 0.15, 0.3, 0.5 } do
						local punto = cf * Vector3.new(x * ancho, h * s, l * largo)
						for _, q in tapan do
							local d, m = q.CFrame:PointToObjectSpace(punto), q.Size / 2
							if q ~= p and math.abs(d.X) < m.X and math.abs(d.Y) < m.Y and math.abs(d.Z) < m.Z then tapado = true break end
						end
						if tapado then break end
					end
					if not tapado then libres += 1 end
				end
			end
			local nota = libres * 10 + ancho * largo / (s * s) - math.abs(z)
			if not puntos or nota > puntos then mejor, puntos = { cf = cf, ancho = ancho, largo = largo }, nota end
		end
	end
	if not mejor then return end
	local h, sat = color:ToHSV()
	local borde = 0.07 * s
	for _, d in {
		{ Vector3.new(mejor.ancho + borde * 2, 0.08 * s, mejor.largo + borde * 2), 0.03, Color3.fromRGB(240, 236, 225) },
		{ Vector3.new(mejor.ancho, 0.08 * s, mejor.largo), 0.06, Color3.fromHSV(h, math.max(sat, 0.75), 1) },
	} do
		local p = P.pieza(modelo, "MarcaColonia", d[1], mejor.cf * CFrame.new(0, d[2] * s, 0), d[3])
		p:SetAttribute("Grupo", "Torax") -- se esconde y se vuelve transparente junto con él
		p:SetAttribute("Alfa", 0)
		P.soldar(torax[1], p)
	end
end

function Vestidor.vestir(modelo, e, forma, s, color)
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
	local puntos, factor, pasos = {}, {}, {}
	for _, d in lista do
		local g = d[1]
		if puntos[g] == nil then
			puntos[g] = articulacion(e, g, lista)
			local c = e.crece and (e.crece[g] or e.crece[familia(g)])
			factor[g] = if c then c[forma] or 1 else 1
		end
	end
	-- cuánto crece y a dónde se mueve cada grupo, contando lo que crece su padre
	local function transformar(g)
		if pasos[g] then return pasos[g] end
		local padre = padreDe(e, g)
		if padre and not puntos[padre] then padre = "Torax" end
		local arriba = if padre and padre ~= g then transformar(padre) else { k = 1, f = function(p) return p end }
		local j, k = puntos[g], factor[g]
		pasos[g] = { k = arriba.k * k, padre = padre, f = function(p) return arriba.f(j + (p - j) * k) end }
		return pasos[g]
	end
	local grupos, orden = {}, {}
	for _, d in lista do
		local t = transformar(d[1])
		local o = d[6]
		local p = P.pieza(modelo, "Lab", d[3] * t.k * s, origen * (CFrame.new(t.f(d[4].Position) * s) * d[4].Rotation), Color3.fromHex(string.format("%06X", d[5])))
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
		for _, p in grupos[n] or {} do table.insert(macizo, p) end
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
		local t = pasos[g]
		if g ~= "Torax" then
			local nombre = if g:match("^Pata") then "Pata" elseif g:match("^Mandibula") then g else "Lab_" .. g
			local donde = raiz.CFrame.Rotation + (origen * (t.f(puntos[g]) * s))
			local m = unir(nombre, grupos[t.padre][1], piezas[1], donde)
			if nombre == "Pata" then
				m:SetAttribute("Lado", if g:match("^PataD") then 1 else -1)
				m:SetAttribute("Indice", tonumber(g:sub(-1)))
			end
		end
		for i = 2, #piezas do P.soldar(piezas[1], piezas[i]) end
	end
	if MARCA and color then
		local tapan = {}
		for g, piezas in grupos do
			if not table.find(e.ocultos or {}, g) and not g:match("^Antena") then table.move(piezas, 1, #piezas, #tapan + 1, tapan) end
		end
		ponerMarca(modelo, grupos.Torax, tapan, s, color)
	end
	-- lo que empieza escondido (hojas, escudos, bultos): se enseña con A.mostrar
	for _, g in e.ocultos or {} do Vestidor.mostrar(modelo, g, false) end
	modelo:SetAttribute("Escala", s)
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
function Vestidor.figura(e, forma, s, cf, padre, color)
	local m = Cuerpos.base(e.id)
	game:GetService("CollectionService"):RemoveTag(m, "Hormiga")
	Vestidor.vestir(m, e, forma, s, color)
	m:PivotTo(cf * CFrame.new(0, 1.5 * s, 0))
	m.Humanoid:Destroy()
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false end
	end
	m.Parent = padre
	return m
end

return Vestidor
