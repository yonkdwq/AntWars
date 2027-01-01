-- Tierra floja: lo único que se rompe, y se rompe con la misma mordida. ModuleScript de ServerScriptService.
-- "salida1" y "salida2" rellenan la rampa de cada nido al empezar la ronda.
-- "tunel1" y "tunel2" rellenan todo el túnel que va de la cueva a la despensa de ese nido.
-- Se quita capa por capa, empezando por la que tiene enfrente quien muerde: se avanza hasta quitar la última.
-- La salida siempre se cava desde el nido, pareja y de arriba hacia abajo, y unas paredes invisibles no dejan
-- treparse a la tierra que falta para salir antes (yona, 1 ene). Ver "encerrar".
-- Las piezas van dentro de workspace.Mundo para que los rayos las vean como pared.
local Config = require(game.ReplicatedStorage:WaitForChild("Config"))
local Hongos = require(game.ServerScriptService:WaitForChild("Hongos"))
local V = Vector3.new
local CLARA, SECA = Color3.fromHex("C79A66"), Color3.fromHex("A87B4E")

local LOMA, HONDA = Color3.fromHex("9A6E4A"), Color3.fromHex("7E5839") -- relleno de la salida: como la loma, un poco más clara

local Tierra = {}
local grupos = {}
local pasos = {} -- [colonia] = marco del paso estrecho: en el piso, viendo hacia la despensa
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

-- letrero de madera de la despensa. El de cavar ya no existe: lo reemplaza «CAVA», que dibuja Cliente (yona, 31 dic)
function Tierra.letrero(padre, cf, c)
	local largo, alto = 6.2, 3.2
	local tabla = pieza(padre, "Despensa" .. c, cf, V(largo, alto, 0.48), Color3.fromHex("523426"), false)
	local poste = pieza(padre,"Poste",cf * CFrame.new(0,-2.25,0.34),V(0.68,5.2,0.62),Color3.fromHex("74472B"),false)
	poste.CastShadow = false
	local function liston(x, y, ancho, h, color)
		pieza(padre, "Corteza", cf * CFrame.new(x, y, 0), V(ancho,h,0.55), Color3.fromHex(color), false).CastShadow = false
	end
	liston(-0.35, alto/2, largo-0.5, 0.44, "B1804B")
	liston(0.28, -alto/2, largo-0.4, 0.42, "89552F")
	liston(largo/2, 0.16, 0.48, alto-0.48, "A77547")
	-- El mismo racimo en las dos despensas.
	for i = -1, 1 do
		local grano = cf * CFrame.new(i*1.48, if i == 0 then 0.37 else -0.34, -0.34) * CFrame.Angles(0,0,-i*0.42)
		pieza(padre,"Semilla",grano,V(1.26,1.38,0.32),Color3.fromHex("E6A33F"),false).CastShadow = false
		pieza(padre,"Punta",grano * CFrame.new(0,0.74,0),V(0.7,0.46,0.28),Color3.fromHex("FFE095"),false).CastShadow = false
		pieza(padre,"Surco",grano * CFrame.new(0.17,0.12,-0.18),V(0.32,0.88,0.12),Color3.fromHex("FFD073"),false).CastShadow = false
	end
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

-- dónde flota «CAVA» en cada túnel: enfrente de la primera capa que queda. Sin atributo no sale. Lo lee Cliente
local RS = game:GetService("ReplicatedStorage")
local function avisoCava(g, sale)
	if not g.fuera then return end -- las salidas de los nidos no llevan
	local capa = math.huge
	for _, p in g.cubos do capa = math.min(capa, g.capa[p]) end
	RS:SetAttribute("Cava" .. g.nido, if sale and capa < math.huge then g.centros[capa] + g.fuera * 5 + V(0, 3.5, 0) else nil)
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
	return g
end

-- paredes invisibles de la salida: una por capa, que se va con ella, y una tapa fija sobre la zanja que no tiene techo.
-- Sin la tapa, desde una capa ya cavada se trepaba el costado de la zanja y se salía por arriba
local ALTO = 50 -- studs arriba del final de la rampa hasta donde llegan
local function encerrar(g, T, suelo) -- "suelo": altura a la que termina la rampa. La capa 1 es la de afuera
	g.pareja, g.muros = true, {}
	local function muro(p, tam, giro)
		local m = pieza(g.carpeta, "Muro", giro + p, tam, Color3.new(), true)
		m.Transparency, m.CanQuery, m.CastShadow = 1, false, false
		return m
	end
	local afuera, adentro = g.centros[1], g.centros[#g.centros]
	local giro = CFrame.lookAt(V(0, 0, 0), plano(afuera - adentro))
	local frente, ancho = giro.LookVector, T.medio * 2 + T.lado
	local fondo, techo = adentro.Y - T.abajo, suelo + ALTO
	local cielo
	for z = #g.centros, 1, -1 do
		local c = g.centros[z]
		-- metida tantito, para topar con la tierra y no con el aire
		g.muros[z] = muro(V(c.X, (fondo + techo) / 2, c.Z) + frente * 0.2, V(ancho, techo - fondo, T.lado - 0.4), giro)
		if not cielo and not workspace:Raycast(V(c.X, suelo + T.tapa, c.Z), V(0, 90, 0), rayo) then cielo = c end
	end
	if not cielo then return end
	local boca, fin = cielo - frente * T.lado / 2, afuera + frente * T.lado / 2
	local medio, tapa = (boca + fin) / 2, suelo + T.tapa
	muro(V(medio.X, tapa + 1, medio.Z), V(ancho, 2, plano(fin - boca).Magnitude), giro)
	muro(V(boca.X, (tapa + techo) / 2, boca.Z), V(ancho, techo - tapa, 2), giro)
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
	local duros = {} -- hongos: se vuelven sólidos al final, para que ningún rayo caiga en un sombrero
	local T = Config.TIERRA_FLOJA
	for c = 1, 2 do
		-- salida del nido
		local r = Config.RAMPAS[1]
		local a = Config.punto(c, r.a[1], r.a[2], 0) - V(0, r.a[3] * Config.BLOQUE, 0)
		local b = Config.punto(c, r.b[1], r.b[2], 0) - V(0, r.b[3] * Config.BLOQUE, 0)
		local p, eje = a:Lerp(b, T.salida.donde), plano(b - a).Unit * T.salida.largo / 2
		local g = rellenar(floja, "salida" .. c, c, { p + eje, p - eje }, T.salida, T.salida.vida + T.salida.porJugadora * (jugadoras and jugadoras[c] or 0), LOMA, HONDA)
		encerrar(g, T.salida, b.Y)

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
			local q = piso(marco * V(lado * (12 + n), 4, 8 + n * 0.8))
			local copa, solidas = Hongos.grande(adorno, CFrame.new(q) * CFrame.Angles(0, lado * (0.18 + n * 0.37), 0), s, brillo)
			if n < 3 then
				table.move(solidas, 1, #solidas, #duros + 1, duros)
				local l = Instance.new("PointLight")
				l.Color, l.Range, l.Brightness = brillo:Lerp(Color3.new(1, 0.9, 0.8), 0.4), 24, 1.2
				l.Parent = copa
			end
		end

		-- paso estrecho: rocas a los lados y arriba. Sin "cabenTodas", una pared invisible detiene a las grandes
		local e, luego = en(T.tunel.estrecho), en(T.tunel.sale)
		local suelo = piso(e)
		local m = CFrame.lookAt(suelo, suelo + plano(luego - e))
		pasos[c] = m
		for _, q in huecos(m, 3, 2, 18, 3, 24) do
			if math.abs(q.X) > 5 or q.Y > 7.5 then
				local tono = Color3.fromRGB(104, 92, 82):Lerp(Color3.fromRGB(70, 58, 50), azar:NextNumber())
				pieza(rocas, "Roca", m * CFrame.new(q) * CFrame.Angles(0, azar:NextNumber(-0.12, 0.12), azar:NextNumber(-0.12, 0.12)), Vector3.one * azar:NextNumber(3.3, 4.2), tono, true)
			end
		end
		if not T.tunel.cabenTodas then
			local filtro = pieza(adorno, "Filtro", m * CFrame.new(0, 8, 0), V(30, 40, 2), Color3.new(), true)
			filtro.Transparency, filtro.CanQuery, filtro.CastShadow = 1, false, false
			filtro.CollisionGroup = "Estrecho"
			table.insert(estrechos, suelo)
		end
		-- el relleno termina a ras de las rocas: desde el nido se ve la tapa de piedra y, en su hueco, la tierra
		local hacia = plano(luego - e).Unit
		ruta[#ruta] = e + hacia * 0.5
		local g = rellenar(floja, "tunel" .. c, c, ruta, T.tunel, T.tunel.vida, CLARA, SECA)
		g.fuera = plano(boca - sigue).Unit -- hacia la cueva
		avisoCava(g, false)
		for n = 1, 9 do -- terrones que se colaron por el hueco. Se van cuando el túnel se abre
			local t = azar:NextNumber(0.9, 2.2)
			local q = piso(m * V(azar:NextNumber(-5.5, 5.5), 4, -4 - n % 3 * 1.3))
			pieza(g.carpeta, "Terron", CFrame.new(q + V(0, t * 0.25, 0)) * CFrame.Angles(0, n, 0), V(t, t * 0.7, t), CLARA:Lerp(SECA, azar:NextNumber()), false)
		end
	end
	for _, p in duros do p.CanCollide, p.CanQuery, p.Parent = true, true, rocas end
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
	for _, p in g.cubos do lejos[p] = if g.pareja then -g.capa[p] * 1000 - p.Position.Y else math.abs(g.capa[p] - aqui) * 1000 + (p.Position - desde).Magnitude end
	table.sort(g.cubos, function(a, b) return lejos[a] > lejos[b] end)
	local rotos = {}
	for _ = 1, math.min(cuantos, #g.cubos) do
		local p = table.remove(g.cubos)
		table.insert(rotos, { p.Position, p.Color })
		g.capa[p] = nil
		p:Destroy()
	end
	-- capas que ya no tienen tierra: se va su pared y regresa dónde cayó la última
	local cayo
	if g.muros then
		local queda = {}
		for _, z in g.capa do queda[z] = true end
		for z, c in g.centros do
			if g.muros[z] and not queda[z] then
				g.muros[z]:Destroy()
				g.muros[z], cayo = nil, c
			end
		end
	end
	return rotos, cayo
end
-- derrumba todo lo que quede
function Tierra.abrir(nombre)
	local g = grupos[nombre]
	if not g or not Tierra.viva(nombre) then return {} end
	g.vida = 0
	avisoCava(g, false)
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

-- devuelve los terrones rotos, si ya se abrió y, en la salida, el centro de la capa que se acaba de terminar
function Tierra.golpear(g, fuerza, desde)
	g.vida -= fuerza
	-- los últimos terrones caen juntos: si quedaba uno suelto en una esquina, nadie lo mordía y nunca se abría
	local quedan = math.ceil(g.total * g.vida / g.maxima)
	if quedan <= g.total * 0.05 then
		g.vida = 1
		return Tierra.abrir(g.nombre), true
	end
	local rotos, cayo = quitar(g, #g.cubos - quedan, desde)
	avisoCava(g, true)
	return rotos, false, cayo
end

function Tierra.limpiarTelarana()
	for _, g in grupos do
		if g.vida > 0 then avisoCava(g, true) end
	end
	for _, a in workspace.Mapa.Estrechos:GetChildren() do
		if a.Name == "Telarana" then a:Destroy() end
	end
end

function Tierra.paso(c) return pasos[c] end
function Tierra.enEstrecho(pos)
	for _, e in estrechos do
		if (e - pos).Magnitude < 12 then return true end
	end
	return false
end

return Tierra
