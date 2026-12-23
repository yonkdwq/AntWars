-- Tierra floja: lo único que se rompe, y se rompe con la misma mordida. ModuleScript de ServerScriptService.
-- "salida1" y "salida2" rellenan la rampa de cada nido al empezar la ronda.
-- "tunel1" y "tunel2" rellenan todo el túnel que va de la cueva a la despensa de ese nido.
-- Se quita capa por capa, empezando por la que tiene enfrente quien muerde: se avanza hasta quitar la última.
-- Las piezas van dentro de workspace.Mundo para que los rayos las vean como pared.
local Config = require(game.ReplicatedStorage:WaitForChild("Config"))
local V = Vector3.new
local CLARA, SECA = Color3.fromHex("C79A66"), Color3.fromHex("A87B4E")

local LOMA, HONDA = Color3.fromHex("9A6E4A"), Color3.fromHex("7E5839") -- relleno de la salida: como la loma, un poco más clara

local Tierra = {}
local grupos = {}
local estrechos = {} -- centros de los pasos donde no cabe una Supermajor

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

local function plano(v) return V(v.X, 0, v.Z) end

-- ¿ese punto queda dentro del túnel o de la zanja? Debe haber tierra a los dos lados: así el relleno no asoma
-- sobre la loma ni invade la sala
local function encerrado(p, derecha)
	return workspace:Raycast(p, derecha * 24, rayo) ~= nil and workspace:Raycast(p, derecha * -24, rayo) ~= nil
end

-- relleno macizo a lo largo de "puntos" (empieza en el primero). Cada capa es una rebanada del túnel
local function rellenar(padre, nombre, nido, puntos, T, vida, claro, oscuro)
	local azar = Random.new(19)
	local carpeta = Instance.new("Folder")
	carpeta.Name = nombre
	local lado, largo = T.lado, 0
	for n = 2, #puntos do largo += (puntos[n] - puntos[n - 1]).Magnitude end
	local function en(s)
		s = math.clamp(s, 0, largo)
		for n = 2, #puntos do
			local d = (puntos[n] - puntos[n - 1]).Magnitude
			if s <= d or n == #puntos then return puntos[n - 1]:Lerp(puntos[n], s / d) end
			s -= d
		end
	end
	local g = { nombre = nombre, nido = nido, carpeta = carpeta, vida = vida, maxima = vida, cubos = {}, capa = {}, centros = {}, lado = lado }
	for z = 1, math.floor(largo / lado + 0.5) + 1 do
		local s = (z - 1) * lado
		local marco = CFrame.lookAt(en(s), en(s) + plano(en(s + lado * 1.5) - en(s - lado * 1.5)))
		local t = workspace:Raycast(marco * V(0, 12, 0), V(0, -45, 0), rayo)
		local suelo = (if t then t.Position.Y else marco.Position.Y) - marco.Position.Y
		g.centros[z] = marco.Position
		for _, q in huecos(marco, lado, 1, T.medio, T.abajo, T.arriba) do
			-- con "loma", las primeras capas bajan hasta el suelo: así por fuera parece parte del cerro
			if T.loma and q.Y > suelo + z * z * 1.6 + 2 + math.abs(q.X / lado) * 1.5 then continue end
			if not encerrado(marco * q, marco.RightVector) then continue end
			-- cubos parejos, sin encimarse. Cada capa va un pelo más alta o baja: dos caras en el mismo plano parpadean
			local p = pieza(carpeta, "Floja", marco * CFrame.new(q + V(0, 0.13 + z % 3 * 0.07, 0)), Vector3.one * lado, claro:Lerp(oscuro, azar:NextNumber()), true)
			table.insert(g.cubos, p)
			g.capa[p] = z
		end
	end
	g.total = #g.cubos
	carpeta.Parent = padre
	grupos[nombre] = g
end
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
		local p, eje = a:Lerp(b, T.salida.donde), plano(b - a).Unit * T.salida.largo / 2
		rellenar(floja, "salida" .. c, c, { p + eje, p - eje }, T.salida, T.salida.vida + T.salida.porJugadora * (jugadoras and jugadoras[c] or 0), LOMA, HONDA)

		-- túnel de la cueva a la despensa
		local function en(q) return Config.punto(c, q[1], q[2], 5) + V(0, 3, 0) end
		local ruta = {}
		for n, q in T.tunel.camino do ruta[n] = en(q) end
		local boca, sigue = ruta[1], ruta[2]
		local marco = CFrame.lookAt(boca, boca + plano(sigue - boca))
		-- telaraña sobre la tierra: mientras esté, la araña sigue viva
		-- Seda por escalones en el plano local de la boca. Los radios y las
		-- vueltas tienen profundidades distintas para evitar parpadeos.
		local tela = Instance.new("Model")
		tela.Name = "Telarana"
		local base = marco * CFrame.new(if c == 1 then -0.65 else 0.65, 1, 5.9)
		local function hilo(x, y, u, v, principal)
			local g = if principal then 0.32 else 0.23
			local cf = base * CFrame.new((x+u)/2, (y+v)/2, if principal then 0.08 else 0)
			local tam = V(math.abs(x-u)+g, math.abs(y-v)+g, g)
			local p = pieza(tela, "Seda", cf, tam, if principal then Color3.fromHex("F1EBD9") else Color3.fromHex("D2CDC0"), false)
			p.CastShadow = false
		end
		hilo(-10,0,10,0,true)
		hilo(0,-8,0,8,true)
		for _, sx in {-1,1} do
			for _, sy in {-1,1} do
				-- Cuatro diagonales de bloques, sin barras inclinadas.
				for i=0,4 do
					local x, y = sx*i*2, sy*i*1.6
					if i>0 then hilo(x,y,x+2*sx,y,true) end
					hilo(x+2*sx,y,x+2*sx,y+1.6*sy,true)
				end
				for i=1,3 do
					-- Una vuelta incompleta deja un borde deshilachado.
					if i==3 and sx==sy then continue end
					local x,y = sx*i*2, sy*i*1.6
					hilo(0,y,x,y,false)
					if i>1 then hilo(x,0,x,y-1.6*sy,false) end
				end
			end
		end
		tela.Parent = adorno
		-- hongos del color del nido al que lleva
		local azar, brillo = Random.new(7), Config.COLONIAS[c].brillo
		for n, lado in { -1, 1, -1 } do
			local s = if n < 3 then 1.5 else 0.9
			local q = piso(marco * V(lado * (9 + n), 4, 10 + n * 1.5))
			-- Sombrero en tres pisos, con las esquinas recortadas y la luz bajo el borde.
			local base = CFrame.new(q) * CFrame.Angles(0, lado * (0.18 + n * 0.37), 0)
			local function bloque(nombre, x, y, z, w, h, d, color)
				local p = pieza(adorno, nombre, base * CFrame.new(V(x,y,z)*s), V(w,h,d)*s, color, false)
				p.CastShadow = false
				return p
			end
			local tapa = brillo:Lerp(Color3.fromHex("783B29"), 0.53)
			local miel = tapa:Lerp(Color3.fromHex("FFCE84"), 0.24)
			bloque("Base", 0,0.21,0, 0.92,0.68,0.84, Color3.fromHex("B9936A"))
			bloque("Pie", 0.04,0.87,0, 0.68,0.92,0.64, Color3.fromHex("D8BB8C"))
			bloque("Pie", 0.13,1.55,0, 0.52,0.62,0.54, Color3.fromHex("F0DBB4"))
			local copa = bloque("Copa", 0.13,1.85,0, 1.82,0.22,1.72, brillo)
			copa.Material = Enum.Material.Neon
			bloque("Sombrero", 0.13,2.09,0, 2.46,0.34,1.62, tapa)
			bloque("Sombrero", 0.13,2.08,0, 1.66,0.31,2.32, tapa)
			bloque("Sombrero", 0.13,2.39,0, 1.89,0.35,1.83, tapa:Lerp(miel,0.52))
			bloque("Sombrero", 0.19,2.69,0.04, 1.17,0.32,1.09, miel)
			if n < 3 then
				local crema = Color3.fromHex("FFE1AC")
				bloque("Mota", -0.15,2.86,0.14, 0.32,0.06,0.31, crema)
				bloque("Mota", 0.84,2.58,-0.55, 0.23,0.06,0.26, crema)
				local l = Instance.new("PointLight")
				l.Color, l.Range, l.Brightness = brillo:Lerp(Color3.new(1, 0.9, 0.8), 0.4), 24, 1.2
				l.Parent = copa
			end
		end

		-- señal discreta: una astilla clavada, con unas pinzas mordiendo un terrón
		do
			local q = piso(marco * V(8, 4, 13))
			local palo = CFrame.lookAt(q, q + marco:VectorToWorldSpace(V(-0.35, 0, 1))) * CFrame.Angles(-0.12, 0, 0.09)
			pieza(adorno, "Palito", palo * CFrame.new(0, 1.3, 0.2), V(0.4, 3.2, 0.35), Color3.fromRGB(92, 66, 46), false)
			local tabla = palo * CFrame.new(0, 3, 0)
			pieza(adorno, "Astilla", tabla, V(3.1, 2.1, 0.35), Color3.fromRGB(126, 92, 62), false)
			local tinta = Color3.fromRGB(58, 40, 30)
			for _, l in { -1, 1 } do
				pieza(adorno, "Pinza", tabla * CFrame.new(l * 0.88, 0.28, -0.2) * CFrame.Angles(0, 0, l * 0.5), V(0.24, 0.95, 0.12), tinta, false)
				pieza(adorno, "Pinza", tabla * CFrame.new(l * 0.8, -0.4, -0.2) * CFrame.Angles(0, 0, l * -0.75), V(0.24, 0.8, 0.12), tinta, false)
			end
			pieza(adorno, "Terron", tabla * CFrame.new(0, -0.05, -0.22), V(0.62, 0.62, 0.16), CLARA, false)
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
		rellenar(floja, "tunel" .. c, c, ruta, T.tunel, T.tunel.vida, CLARA, SECA)
	end
	floja.Parent = mundo
end

function Tierra.viva(nombre)
	local g = grupos[nombre]
	return g ~= nil and g.vida > 0 and g.carpeta:IsDescendantOf(workspace)
end

local function quitar(g, cuantos, desde)
	-- la capa más cercana completa antes de seguir con la otra, y en ella primero lo que queda junto a la boca
	local aqui, menor = 1, math.huge
	for z, c in g.centros do
		local d = (c - desde).Magnitude
		if d < menor then aqui, menor = z, d end
	end
	local lejos = {}
	for _, p in g.cubos do lejos[p] = math.abs(g.capa[p] - aqui) * 1000 + (p.Position - desde).Magnitude end
	table.sort(g.cubos, function(a, b) return lejos[a] > lejos[b] end)
	local rotos = {}
	for _ = 1, math.min(cuantos, #g.cubos) do
		local p = table.remove(g.cubos)
		table.insert(rotos, { p.Position, p.Color })
		g.capa[p] = nil
		p:Destroy()
	end
	return rotos
end
-- derrumba todo lo que quede
function Tierra.abrir(nombre)
	local g = grupos[nombre]
	if not g or not Tierra.viva(nombre) then return {} end
	g.vida = 0
	local rotos = quitar(g, #g.cubos, g.centros[1])
	g.carpeta:Destroy()
	return rotos
end

-- el terrón más cercano que alcanza la mordida: grupo y distancia. "deFrente" pide además mirarlo
function Tierra.cerca(raiz, alcance, escala, deFrente)
	for nombre, g in grupos do
		if not Tierra.viva(nombre) then continue end
		for _, p in g.cubos do
			local d = p.Position - raiz.Position
			local radio = g.lado / 2
			if d.Magnitude - radio < alcance and (not deFrente or Config.deFrente(raiz, d, escala, radio, false)) then return g end
		end
	end
	return nil
end

-- devuelve los terrones rotos y si ya se abrió
function Tierra.golpear(g, fuerza, desde)
	g.vida -= fuerza
	-- los últimos terrones caen juntos: si quedaba uno suelto en una esquina, nadie lo mordía y nunca se abría
	local quedan = math.ceil(g.total * g.vida / g.maxima)
	if quedan <= g.total * 0.05 then
		g.vida = 1
		return Tierra.abrir(g.nombre), true
	end
	return quitar(g, #g.cubos - quedan, desde), false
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
