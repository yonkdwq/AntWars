-- Tierra floja: lo único que se rompe, y se rompe con la misma mordida. ModuleScript de ServerScriptService.
-- "salida1" y "salida2" rellenan la rampa de cada nido al empezar la ronda. Se desprende parejo, capa por
-- capa, y al final se cae lo que falte.
-- "tunel1" y "tunel2" tapan, en la cueva, el túnel que llega a la despensa de ese nido.
-- Las piezas van dentro de workspace.Mundo para que los rayos las vean como pared.
local Config = require(game.ReplicatedStorage:WaitForChild("Config"))
local V = Vector3.new
local LADO = 4 -- studs de cada terrón
local CLARA, SECA = Color3.fromHex("C79A66"), Color3.fromHex("A87B4E")

local LOMA, HONDA = Color3.fromHex("9A6E4A"), Color3.fromHex("7E5839") -- relleno de la salida: como la loma, un poco más clara

local Tierra = {}
local grupos = {}
local estrechos = {} -- centros de los pasos donde no cabe una Major

local op = OverlapParams.new()
op.FilterType = Enum.RaycastFilterType.Include
local rayo = RaycastParams.new()
rayo.FilterType = Enum.RaycastFilterType.Include

local function pieza(padre, nombre, cf, tam, color, solida)
	local p = Instance.new("Part")
	p.Name = nombre
	p.Anchored, p.CanTouch = true, false
	p.CanCollide, p.CanQuery = solida, solida
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Material = Enum.Material.SmoothPlastic
	p.Size, p.CFrame, p.Color = tam, cf, color
	p.Parent = padre
	return p
end

local function hayAire(p)
	return #workspace:GetPartBoundsInBox(CFrame.new(p), Vector3.one * 0.4, op) == 0
end

-- lugares de una rebanada del túnel donde todavía hay aire. "marco" mira a lo largo del túnel
local function huecos(marco, lado, capas, medio, abajo, arriba)
	local lista = {}
	local n = math.ceil(medio / lado)
	for x = -n, n do
		for y = -math.ceil(abajo / lado), math.ceil(arriba / lado) do
			for z = 1, capas do
				local q = V(x * lado, y * lado, (z - (capas + 1) / 2) * lado)
				for _, d in { V(0, 0, 0), V(0.4, 0, 0), V(-0.4, 0, 0), V(0, 0.4, 0), V(0, -0.4, 0) } do
					if hayAire(marco * (q + d * lado)) then
						table.insert(lista, q)
						break
					end
				end
			end
		end
	end
	return lista
end

-- ¿ese punto queda dentro del túnel o de la zanja? Debe haber tierra a los dos lados: así el relleno no asoma
-- sobre la loma ni invade la sala
local function encerrado(p, derecha)
	return workspace:Raycast(p, derecha * 24, rayo) ~= nil and workspace:Raycast(p, derecha * -24, rayo) ~= nil
end

-- relleno macizo a lo largo de la salida
local function rellenar(padre, nombre, nido, marco, T, vida)
	local azar = Random.new(19)
	local carpeta = Instance.new("Folder")
	carpeta.Name = nombre
	local lado = T.lado
	local g = { nombre = nombre, nido = nido, carpeta = carpeta, centro = marco.Position, eje = marco.LookVector, vida = vida, maxima = vida, cubos = {}, lado = lado, derrumbe = T.derrumbe }
	local suelos = {}
	for z = 1, T.capas do
		local q = marco * V(0, 0, (z - (T.capas + 1) / 2) * lado)
		local t = workspace:Raycast(q + V(0, 12, 0), V(0, -45, 0), rayo)
		suelos[z] = (if t then t.Position.Y else q.Y) - marco.Position.Y
	end
	for _, q in huecos(marco, lado, T.capas, 20, 24, 36) do
		local x, z = math.round(q.X / lado), math.round(q.Z / lado + (T.capas + 1) / 2)
		-- afuera baja como loma hasta el suelo: la capa 1 es la de más afuera
		if q.Y > suelos[z] + z * z * 1.6 + 2 + math.abs(x) * 1.5 or not encerrado(marco * q, marco.RightVector) then
			continue
		end
		local giro = CFrame.Angles(azar:NextNumber(-0.07, 0.07), azar:NextNumber(-0.07, 0.07), azar:NextNumber(-0.07, 0.07))
		local p = pieza(carpeta, "Floja", marco * CFrame.new(q) * giro, Vector3.one * (lado + azar:NextNumber(0.4, 1.1)), LOMA:Lerp(HONDA, azar:NextNumber()), true)
		table.insert(g.cubos, p)
	end
	azar:Shuffle(g.cubos) -- para que cada capa se caiga pareja
	g.orden = {}
	for i, p in g.cubos do g.orden[p] = i end
	g.total = #g.cubos
	carpeta.Parent = padre
	grupos[nombre] = g
end

local function tapar(padre, nombre, nido, marco, medidas, vida)
	local azar = Random.new(19)
	local carpeta = Instance.new("Folder")
	carpeta.Name = nombre
	local g = { nombre = nombre, nido = nido, carpeta = carpeta, centro = marco.Position, eje = marco.LookVector, vida = vida, maxima = vida, cubos = {} }
	for _, q in huecos(marco, LADO, 2, medidas.medio, medidas.abajo, medidas.arriba) do
		local giro = CFrame.Angles(azar:NextNumber(-0.09, 0.09), azar:NextNumber(-0.09, 0.09), azar:NextNumber(-0.09, 0.09))
		table.insert(g.cubos, pieza(carpeta, "Floja", marco * CFrame.new(q) * giro, Vector3.one * (LADO + azar:NextNumber(0.4, 1.1)), CLARA:Lerp(SECA, azar:NextNumber()), true))
	end
	g.total = #g.cubos
	carpeta.Parent = padre
	grupos[nombre] = g
end

local function plano(v) return V(v.X, 0, v.Z) end

local function piso(p)
	local t = workspace:Raycast(p, V(0, -30, 0), rayo)
	return if t then t.Position else p - V(0, 6, 0)
end

function Tierra.armar(jugadoras)
	local mundo = workspace.Mundo
	for _, n in { "TierraFloja", "Estrechos" } do
		for _, donde in { mundo, workspace.Mapa } do
			local v = donde:FindFirstChild(n)
			if v then v:Destroy() end
		end
	end
	op.FilterDescendantsInstances = { mundo }
	rayo.FilterDescendantsInstances = { mundo }
	table.clear(grupos)
	table.clear(estrechos)
	local floja, rocas, adorno = Instance.new("Folder"), Instance.new("Folder"), Instance.new("Folder")
	floja.Name, rocas.Name, adorno.Name = "TierraFloja", "Estrechos", "Estrechos"
	rocas.Parent, adorno.Parent = mundo, workspace.Mapa
	local T = Config.TIERRA_FLOJA
	for c = 1, 2 do
		-- salida del nido
		local r = Config.RAMPAS[1]
		local a = Config.punto(c, r.a[1], r.a[2], 0) - V(0, r.a[3] * Config.BLOQUE, 0)
		local b = Config.punto(c, r.b[1], r.b[2], 0) - V(0, r.b[3] * Config.BLOQUE, 0)
		local p = a:Lerp(b, T.salida.donde)
		rellenar(floja, "salida" .. c, c, CFrame.lookAt(p, p + plano(b - a)), T.salida, T.salida.vida + T.salida.porJugadora * (jugadoras and jugadoras[c] or 0))

		-- túnel de la cueva a la despensa
		local function en(q) return Config.punto(c, q[1], q[2], 5) + V(0, 3, 0) end
		local boca, sigue = en(T.tunel.boca), en(T.tunel.hacia)
		local marco = CFrame.lookAt(boca, boca + plano(sigue - boca))
		tapar(floja, "tunel" .. c, c, marco, { medio = 16, abajo = 14, arriba = 14 }, T.tunel.vida)
		-- telaraña sobre la tierra: mientras esté, la araña sigue viva
		local tela = Instance.new("Folder")
		tela.Name = "Telarana"
		tela.Parent = adorno
		local puntas = {}
		for n = 1, 9 do
			local ang = n / 9 * 2 * math.pi + 0.3
			puntas[n] = marco * V(math.cos(ang) * 9.5, math.sin(ang) * 8 + 1, 5.6)
		end
		local medio = marco * V(0, 1, 6.2)
		local function hilo(x, y)
			local p = pieza(tela, "Hilo", CFrame.lookAt((x + y) / 2, y), V(0.16, 0.16, (x - y).Magnitude), Color3.fromRGB(232, 232, 224), false)
			p.CastShadow = false
		end
		for n = 1, 9 do
			hilo(medio, puntas[n])
			for _, k in { 0.4, 0.75 } do hilo(medio:Lerp(puntas[n], k), medio:Lerp(puntas[n % 9 + 1], k)) end
		end
		-- hongos del color del nido al que lleva
		local azar, brillo = Random.new(7), Config.COLONIAS[c].brillo
		for n, lado in { -1, 1, -1 } do
			local s = if n < 3 then 1.5 else 0.9
			local q = piso(marco * V(lado * (9 + n), 4, 10 + n * 1.5))
			pieza(adorno, "Pie", CFrame.new(q + V(0, s, 0)), V(0.6, 2.2, 0.6) * s, Color3.fromHex("DCCBA6"), false)
			local copa = pieza(adorno, "Copa", CFrame.new(q + V(0, 2.2 * s, 0)), V(2, 0.35, 2) * s, brillo, false)
			copa.Material = Enum.Material.Neon
			pieza(adorno, "Sombrero", CFrame.new(q + V(0, 2.6 * s, 0)), V(2.3, 0.6, 2.3) * s, brillo:Lerp(Color3.fromRGB(96, 58, 40), 0.55), false)
			if n < 3 then
				local l = Instance.new("PointLight")
				l.Color, l.Range, l.Brightness = brillo:Lerp(Color3.new(1, 0.9, 0.8), 0.4), 24, 1.2
				l.Parent = copa
			end
		end

		-- paso estrecho: rocas a los lados y arriba. Una pared invisible solo detiene a las grandes
		local e, luego = en(T.tunel.estrecho), en(T.tunel.sale)
		local suelo = piso(e)
		local m = CFrame.lookAt(suelo, suelo + plano(luego - e))
		for _, q in huecos(m, 3, 2, 18, 3, 24) do
			if math.abs(q.X) > 5 or q.Y > 7.5 then
				local tono = Color3.fromRGB(104, 92, 82):Lerp(Color3.fromRGB(70, 58, 50), azar:NextNumber())
				pieza(rocas, "Roca", m * CFrame.new(q) * CFrame.Angles(0, azar:NextNumber(-0.12, 0.12), azar:NextNumber(-0.12, 0.12)), Vector3.one * azar:NextNumber(3.3, 4.2), tono, true)
			end
		end
		local filtro = pieza(adorno, "Filtro", m * CFrame.new(0, 8, 0), V(30, 40, 2), Color3.new(), true)
		filtro.Transparency, filtro.CanQuery, filtro.CastShadow = 1, false, false
		filtro.CollisionGroup = "Estrecho"
		table.insert(estrechos, suelo)
	end
	floja.Parent = mundo
end

function Tierra.viva(nombre)
	local g = grupos[nombre]
	return g ~= nil and g.vida > 0 and g.carpeta:IsDescendantOf(workspace)
end

local function quitar(g, cuantos, desde)
	-- primero la capa que da hacia quien muerde: así nadie se cuela por un hoyo antes de que caiga todo
	local lado = math.sign(g.eje:Dot(desde - g.centro))
	local function lejos(p)
		if g.orden then -- relleno: la capa más cercana completa antes de seguir con la otra
			return math.round(math.abs(g.eje:Dot(p.Position - desde)) / g.lado) * 1000 + g.orden[p]
		end
		return (p.Position - desde).Magnitude + (if g.eje:Dot(p.Position - g.centro) * lado > 0 then 0 else 1000)
	end
	table.sort(g.cubos, function(a, b) return lejos(a) > lejos(b) end)
	local rotos = {}
	for _ = 1, math.min(cuantos, #g.cubos) do
		local p = table.remove(g.cubos)
		table.insert(rotos, { p.Position, p.Color })
		p:Destroy()
	end
	return rotos
end

-- derrumba todo lo que quede
function Tierra.abrir(nombre)
	local g = grupos[nombre]
	if not g or not Tierra.viva(nombre) then return {} end
	g.vida = 0
	local rotos = quitar(g, #g.cubos, g.centro)
	g.carpeta:Destroy()
	return rotos
end

-- el terrón más cercano que alcanza la mordida: grupo y distancia. "deFrente" pide además mirarlo
function Tierra.cerca(raiz, alcance, escala, deFrente)
	for nombre, g in grupos do
		if (g.centro - raiz.Position).Magnitude > 55 or not Tierra.viva(nombre) then continue end
		for _, p in g.cubos do
			local d = p.Position - raiz.Position
			local radio = (g.lado or LADO) / 2
			if d.Magnitude - radio < alcance and (not deFrente or Config.deFrente(raiz, d, escala, radio, false)) then return g end
		end
	end
	return nil
end

-- devuelve los terrones rotos y si ya se abrió
function Tierra.golpear(g, fuerza, desde)
	g.vida -= fuerza
	if g.vida <= g.maxima * (g.derrumbe or Config.TIERRA_FLOJA.derrumbe) then
		g.vida = 1
		return Tierra.abrir(g.nombre), true
	end
	return quitar(g, #g.cubos - math.ceil(g.total * g.vida / g.maxima), desde), false
end

function Tierra.limpiarTelarana()
	for _, a in workspace.Mapa.Estrechos:GetChildren() do
		if a.Name == "Telarana" then a:Destroy() end
	end
end

function Tierra.enEstrecho(pos)
	for _, e in estrechos do
		if (e - pos).Magnitude < 12 then return true end
	end
	return false
end

return Tierra
