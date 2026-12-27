-- LocalScript en StarterPlayerScripts. Día y noche según el reloj de la partida, y luz pareja en todo el mapa.
-- Los números están en Config.CIELO. Se aplica seguido porque Horizonte también toca la luz al entrar.
local RS = game:GetService("ReplicatedStorage")
local L = game:GetService("Lighting")
local Config = require(RS:WaitForChild("Config"))
local C = Config.CIELO
local D, T, N = C.deDia, C.deTarde, C.deNoche
local rgb = Color3.fromRGB
local climas = {
	Desierto = { rgb(222,190,153), rgb(79,77,105), 1.12 },
	RioSeco = { rgb(193,176,153), rgb(72,83,107), 1.18 },
	Pantano = { rgb(142,146,104), rgb(52,64,54), 1.18 }, -- verde café sucio
	Sabana = { rgb(220,199,156), rgb(76,74,108), 1.2 },
	Picnic = { rgb(199,220,214), rgb(69,87,110), 1.25 },
	Tocon = { rgb(201,203,176), rgb(66,84,104), 1.25 },
}
local clima = climas[Config.MAPA] or { rgb(175,185,186), rgb(65,78,99), 1.14 }
local alcance = Config.ANCHO * Config.BLOQUE * clima[3]
local a = Config.ARANAS[1]
local centro = Config.punto(1, a[1], a[2], a[3])

local function pasar(x, a, b)
	local t = math.clamp((x - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end

-- cuánto lleva de atardecer y cuánto de noche, de 0 a 1 cada uno
local function momento()
	local s = Config.DURACION_PARTIDA - (RS:GetAttribute("Tiempo") or Config.DURACION_PARTIDA)
	-- El azul se vuelve negro entre las 17.8 y las 18.2: si el reloj corriera parejo hasta medianoche, eso pasaría en 6 segundos
	local tarde, mete = pasar(s, C.atardece[1], C.atardece[2]), C.anochece[2] - 10
	local hora = D.hora + (T.hora - D.hora) * tarde + (C.ocaso - T.hora) * math.clamp((s - C.anochece[1]) / (mete - C.anochece[1]), 0, 1)
	return tarde, pasar(s, C.anochece[1], C.anochece[2]), hora + (N.hora - C.ocaso) * pasar(s, mete, mete + C.luna)
end
local nieblaTarde = clima[1]:Lerp(T.niebla, T.cuanto)

-- El cielo del atardecer: una carpa de gajos transparentes, lejísimos, que sigue a la cámara. Solo existe en este cliente
local GAJOS, RADIO = 20, 2400
local carpa = Instance.new("Part")
carpa.Name = "Atardecer"
carpa.Anchored, carpa.CanCollide, carpa.CanTouch, carpa.CanQuery, carpa.CastShadow = true, false, false, false, false
carpa.Transparency, carpa.Size = 1, Vector3.one
local gajos = {}
do
	local punta = Instance.new("Attachment", carpa)
	punta.Position = Vector3.new(0, RADIO, 0)
	for i = 1, GAJOS do
		local g = i / GAJOS * 2 * math.pi
		local pie = Instance.new("Attachment", carpa)
		pie.Position = Vector3.new(math.cos(g) * RADIO, -RADIO * 0.04, math.sin(g) * RADIO)
		local b = Instance.new("Beam", carpa)
		b.Attachment0, b.Attachment1, b.FaceCamera = pie, punta, true
		b.Width0, b.Width1 = 2 * RADIO * math.tan(math.pi / GAJOS), 0
		b.Segments, b.LightInfluence, b.LightEmission, b.Enabled = 1, 0, 0, false
		gajos[i] = b
	end
end
carpa.Parent = workspace
local pintado -- con qué se pintó la última vez, para no repetirlo
local function pintar(cuanto, noche, ojo)
	local ve = cuanto > 0.005
	if ve then carpa.CFrame = CFrame.new(ojo) end
	local clave = if ve then ("%.3f %.3f %s"):format(cuanto, noche, L.FogColor:ToHex()) else "no"
	if clave == pintado then return end
	pintado = clave
	local colores, tapas = {}, {}
	for i, k in C.cielo do
		colores[i] = ColorSequenceKeypoint.new(k[1], if k[2] then k[2]:Lerp(clima[2], noche) else L.FogColor)
		tapas[i] = NumberSequenceKeypoint.new(k[1], 1 - k[3] * cuanto)
	end
	local color, tapa = ColorSequence.new(colores), NumberSequence.new(tapas)
	for _, b in gajos do
		b.Enabled = ve
		if ve then b.Color, b.Transparency = color, tapa end
	end
end

-- Atmosphere anula FogStart y FogEnd. Horizonte puede crearla después de iniciar este script.
local function retirarAire(obj)
	if obj:IsA("Atmosphere") then obj.Parent = nil end
end
L.ChildAdded:Connect(retirarAire)
for _, obj in L:GetChildren() do retirarAire(obj) end
local tinte = L:FindFirstChild("Guerra") or Instance.new("ColorCorrectionEffect", L)

-- los focos de hongos y adornos: suaves y casi blancos, para que no hagan manchas naranjas
tinte.Name = "Guerra"
local function suavizar(l)
	if not l:IsA("PointLight") or l:GetAttribute("Suave") then return end
	l:SetAttribute("Suave", true)
	l.Brightness *= C.focos * 0.68
	l.Range *= 1.3
	l.Color = l.Color:Lerp(Color3.fromRGB(248, 241, 230), 0.72)
end
local rayos = {} -- con llaves débiles Roblox los olvidaba y de noche el rayo se quedaba prendido
-- Cada desvío conserva el color de sus hongos. Los cubitos solo existen en este cliente.
local entradas = {}
local function luciernagas(emisor)
	if entradas[emisor] then return end
	emisor.Enabled = false
	emisor:Clear()
	local grupo = { aire = emisor.Parent, luces = {} }
	entradas[emisor] = grupo
	local tono = emisor.Color.Keypoints[1].Value
	for i = 1, 9 do
		local p = Instance.new("Part")
		p.Name = "Luciernaga"
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
		p.Material = Enum.Material.Neon
		p.Color = tono:Lerp(rgb(255, 246, 201), (i % 3) * 0.13)
		p.Size = Vector3.one * (0.31 + (i % 3) * 0.09)
		p.Transparency = 1
		p.Parent = grupo.aire
		grupo.luces[i] = p
	end
end
local espera = 0
game:GetService("RunService").Heartbeat:Connect(function(dt)
	espera += dt
	if espera < 1 / 24 or not workspace.CurrentCamera then return end
	espera = 0
	local ojo, t = workspace.CurrentCamera.CFrame.Position, os.clock()
	for emisor, grupo in entradas do
		local aire = grupo.aire
		if emisor.Parent ~= aire or not aire:IsDescendantOf(workspace) then
			for _, p in grupo.luces do p:Destroy() end
			entradas[emisor] = nil
			continue
		end
		local centro = aire.Position
		local cerca = math.clamp((155 - (centro - ojo).Magnitude) / 35, 0, 1)
		if cerca == 0 and not grupo.visible then continue end
		grupo.visible = cerca > 0
		for i, p in grupo.luces do
			local fase = i * 2.4
			local altura = (t * (0.09 + i * 0.003) + i * 0.618) % 1
			local pulso = math.sin(altura * math.pi) * (0.68 + 0.2 * math.sin(t * 2 + fase))
			p.Transparency = 1 - pulso * cerca
			p.Position = centro + Vector3.new(math.cos(fase) * 9 + math.sin(t + fase) * 1.6,
				altura * 15 - 8, math.sin(fase) * 9 + math.cos(t * 0.8 + fase) * 1.4)
		end
	end
end)
local function ver(l)
	if l:IsA("ParticleEmitter") and l.Parent and l.Parent.Name == "Luciernagas" then
		luciernagas(l)
		return
	end
	suavizar(l)
	if l:IsA("Beam") and l.Parent and l.Parent.Name == "RayoDeSol" then
		local puntos = {}
		for i, p in l.Transparency.Keypoints do
			puntos[i] = NumberSequenceKeypoint.new(p.Time, 1 - (1 - p.Value) * 0.55)
		end
		l.Transparency = NumberSequence.new(puntos)
		rayos[l] = true
	end
end
local function vigilar(mapa)
	if mapa.Name ~= "Mapa" then return end
	mapa.DescendantAdded:Connect(ver)
	for _, l in mapa:GetDescendants() do ver(l) end
end
workspace.ChildAdded:Connect(vigilar)
if workspace:FindFirstChild("Mapa") then vigilar(workspace.Mapa) end

-- La bruma comienza más allá de las peleas cercanas.
L.ShadowSoftness = 0.65
local tarde, noche, hora
local sale -- 0 = adentro, 1 = afuera
local dt = 0
local antes -- dónde estaba la cámara
local velo = 0 -- cuánto tapa la tormenta de arena a esta cámara
while true do
	local metaT, metaN, metaH = momento()
	local paso = 1 - 0.97 ^ (dt * 10) -- así tampoco brinca al empezar otra partida
	tarde = if tarde then tarde + (metaT - tarde) * paso else metaT
	noche = if noche then noche + (metaN - noche) * paso else metaN
	hora = if hora then hora + (metaH - hora) * paso else metaH
	local n = noche + (1 - noche) * tarde * T.sombrea -- qué tan oscuro está: 0 de día, 1 de noche
	local function entre(k)
		local v = D[k] + (T[k] - D[k]) * tarde
		return v + (N[k] - v) * noche
	end
	local function tono(d, t, m) return d:Lerp(t, tarde):Lerp(m, noche) end
	local camara = workspace.CurrentCamera
	local y = if camara then camara.CFrame.Position.Y else 0
	local fuera = pasar(y, C.hondo, C.alto)
	sale = if sale then sale + math.clamp(fuera - sale, -dt, dt) else fuera
	-- al renacer la cámara brinca de un lugar a otro: ahí no hay nada que suavizar
	local ojo = if camara then camara.CFrame.Position else Vector3.zero
	if antes and (ojo - antes).Magnitude > 40 then sale = fuera end
	antes = ojo
	L.ClockTime = hora % 24
	local radio = Vector3.new(ojo.X - centro.X, 0, ojo.Z - centro.Z).Magnitude
	local cueva = 1 - pasar(radio, 44, 84)
	local interior = rgb(112, 105, 102):Lerp(rgb(83, 85, 99), cueva)
	local sombra = tono(D.sombra, T.sombra, N.sombra):Lerp(rgb(114, 125, 145), 0.45)
	L.Ambient = interior:Lerp(sombra, sale)
	L.OutdoorAmbient = interior:Lerp(tono(D.afuera, T.afuera, N.afuera), sale)
	L.Brightness = (0.85 - 0.1 * cueva) * (1 - sale) + entre("sol") * 0.91 * sale
	L.FogColor = rgb(99, 82, 75):Lerp(rgb(73, 76, 95), cueva):Lerp(tono(clima[1], nieblaTarde, clima[2]), sale)
	L.FogStart = 98 - 38 * sale
	L.FogEnd = alcance * (1.65 - 0.65 * sale)
	-- tormenta de arena: la niebla empieza justo detrás de tu hormiga, que siempre se ve entera, y lo demás se pierde a unos 22 studs (Config.EVENTOS.arena.ve). El polvo lo pone EventoCliente. Bajo tierra no entra
	if Config.EVENTO == "arena" then
		local desde = RS:GetAttribute("EventoDesde")
		velo = if desde and RS:GetAttribute("Fase") == "jugando" then Config.tormenta(workspace:GetServerTimeNow() - desde) * sale else 0
		if velo ~= (L:GetAttribute("Velo") or 0) then L:SetAttribute("Velo", velo) end
		if sale ~= L:GetAttribute("Afuera") then L:SetAttribute("Afuera", sale) end
		if velo > 0 then
			local yoM = game.Players.LocalPlayer.Character
			local cerca = (camara.Focus.Position - ojo).Magnitude + 3 * (yoM and yoM:GetAttribute("Escala") or 1)
			L.FogColor = L.FogColor:Lerp(rgb(166, 120, 74):Lerp(rgb(106, 80, 58), n), math.min(1, velo * 1.6))
			L.FogEnd = 1 / ((1 - velo) / L.FogEnd + velo / (cerca + Config.EVENTOS.arena.ve * (1 + 0.12 * math.sin(os.clock() * 2.1))))
			L.FogStart = math.min(L.FogStart * (1 - velo) + cerca * velo, L.FogEnd - 10)
			L.Brightness *= 1 - 0.2 * velo
		end
	end
	for b in rayos do
		b.Brightness = 0.88 * (1 - n)
		b.Enabled = n < 0.96
	end
	pintar(if sale > 0 then tarde * (1 - pasar(noche, 0.5, 1)) else 0, noche, ojo)
	local bloom = L:FindFirstChildOfClass("BloomEffect")
	if bloom then bloom.Intensity = 0.06 + 0.09 * sale end
	tinte.Saturation = C.color * sale * 0.46 - (1 - sale) * (0.04 + 0.1 * cueva)
	tinte.Contrast = C.contraste * sale * (0.78 - 0.72 * n)
	tinte.Brightness = 0.025 * n * sale - 0.018 * cueva * (1 - sale)
	tinte.TintColor = rgb(247, 248, 255):Lerp(rgb(213, 226, 255), cueva):Lerp(tono(D.tinte, T.tinte, N.tinte), sale)
	-- cada cuadro solo al cruzar la boca; lo demás cambia tan lento que basta con diez veces por segundo
	dt = task.wait(if velo > 0 or sale ~= fuera or (y > C.hondo - 2 and y < C.alto + 2) then 0 else 0.1)
end
