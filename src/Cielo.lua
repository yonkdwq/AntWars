-- LocalScript en StarterPlayerScripts. Día y noche según el reloj de la partida, y luz pareja en todo el mapa.
-- Los números están en Config.CIELO. Se aplica seguido porque Horizonte también toca la luz al entrar.
local RS = game:GetService("ReplicatedStorage")
local L = game:GetService("Lighting")
local Config = require(RS:WaitForChild("Config"))
local C = Config.CIELO
local D, T, N = C.deDia, C.deTarde, C.deNoche
local rgb = Color3.fromRGB
local climas = {
	Desierto = { rgb(152,179,201), rgb(47,69,118), 1.12 },
	RioSeco = { rgb(199,180,143), rgb(65,82,101), 1.18 },
	Pantano = { rgb(122,164,146), rgb(48,82,85), 1.18 },
	Sabana = { rgb(159,160,126), rgb(88,63,108), 1.2 },
	Picnic = { rgb(173,216,228), rgb(103,94,146), 1.25 },
	Tocon = { rgb(138,167,147), rgb(60,83,125), 1.25 },
}
local clima = climas[Config.MAPA] or { rgb(175,185,186), rgb(65,78,99), 1.14 }
-- El perfil solo afecta la superficie. Ajustar la cantidad sin tocar el movimiento.
local perfiles = {
	Picnic = {
		dia = rgb(255,255,248), tarde = rgb(254,244,241), noche = rgb(239,229,255),
		bruma = rgb(226,179,171), sombra = rgb(104,120,143), cielo = rgb(140,141,137),
		luz = rgb(255,252,194), polvo = rgb(255,238,159), haz = 12, campo = 3, horizonte = 0.55,
	},
	RioSeco = {
		dia = rgb(255,246,224), tarde = rgb(255,231,210), noche = rgb(207,228,249),
		bruma = rgb(191,140,111), sombra = rgb(108,103,94), cielo = rgb(148,115,96),
		luz = rgb(255,230,170), polvo = rgb(217,173,103), haz = 12, campo = 3, horizonte = 0.48,
	},
	Desierto = {
		dia = rgb(255,250,242), tarde = rgb(255,234,228), noche = rgb(186,216,255),
		bruma = rgb(193,138,136), sombra = rgb(106,99,127), cielo = rgb(149,124,126),
		luz = rgb(255,241,205), polvo = rgb(224,178,118), haz = 10, campo = 3, horizonte = 0.58,
	},
	Sabana = {
		dia = rgb(255,246,224), tarde = rgb(255,228,210), noche = rgb(246,211,249),
		bruma = rgb(202,139,100), sombra = rgb(106,77,91), cielo = rgb(145,95,83),
		luz = rgb(255,215,139), polvo = rgb(202,145,74), haz = 12, campo = 3, horizonte = 0.44,
	},
	Pantano = {
		dia = rgb(233,253,248), tarde = rgb(248,247,225), noche = rgb(211,249,247),
		bruma = rgb(143,158,126), sombra = rgb(105,130,116), cielo = rgb(145,141,118),
		luz = rgb(207,246,207), polvo = rgb(184,214,140), haz = 14, campo = 3,
	},
	Tocon = {
		dia = rgb(248,255,244), tarde = rgb(255,244,229), noche = rgb(201,225,255),
		bruma = rgb(188,166,137), sombra = rgb(99,119,124), cielo = rgb(133,136,130),
		luz = rgb(255,214,135), polvo = rgb(238,193,119), haz = 20, campo = 4,
	},
}
local perfil = perfiles[Config.MAPA]
local cantidadSol = if perfil then perfil.haz else 24
local cantidadCampo = if perfil then perfil.campo else 5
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
local nieblaTarde = if perfil then perfil.bruma else clima[1]:Lerp(T.niebla, T.cuanto)

-- El cielo del atardecer: doce tableros en rueda, lejos, que siguen a la cámara. Solo existen en este cliente.
-- Son SurfaceGui porque la niebla borra los Beam y las piezas a esa distancia. RADIO 640: más lejos no se dibujan con gráficos bajos
local LADOS, RADIO = 12, 640
local ALTO = RADIO * 1.36
local carpa = Instance.new("Folder")
carpa.Name = "Atardecer"
local lados = {}
for i = 1, LADOS do
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
	p.Transparency, p.Size = 1, Vector3.new(2 * RADIO * math.tan(math.pi / LADOS), ALTO, 1)
	local g = Instance.new("SurfaceGui")
	g.Face, g.LightInfluence, g.MaxDistance, g.CanvasSize, g.Enabled = Enum.NormalId.Front, 0, 0, Vector2.new(64, 512), false
	local f = Instance.new("Frame")
	f.Size, f.BorderSizePixel, f.BackgroundColor3 = UDim2.fromScale(1, 1), 0, Color3.new(1, 1, 1)
	local u = Instance.new("UIGradient")
	u.Rotation = -90 -- de abajo hacia arriba
	u.Parent, f.Parent, g.Parent, p.Parent = f, g, p, carpa
	lados[i] = { pieza = p, gui = g, color = u, va = CFrame.Angles(0, i / LADOS * 2 * math.pi, 0) * CFrame.new(0, ALTO / 2 - RADIO * 0.04, RADIO) }
end
carpa.Parent = workspace
local pintado = "no" -- con qué se pintó la última vez, para no repetirlo
game:GetService("RunService"):BindToRenderStep("Atardecer", Enum.RenderPriority.Camera.Value + 1, function()
	if pintado == "no" then return end
	local ojo = CFrame.new(workspace.CurrentCamera.CFrame.Position)
	for _, l in lados do l.pieza.CFrame = ojo * l.va end
end)
local function pintar(cuanto)
	local ve = cuanto > 0.005
	local clave = if ve then ("%.3f %s"):format(cuanto, L.FogColor:ToHex()) else "no"
	if clave == pintado then return end
	pintado = clave
	local color, tapas = ColorSequence.new(L.FogColor), {}
	for i, k in C.cielo do tapas[i] = NumberSequenceKeypoint.new(k[1], 1 - k[2] * cuanto) end
	local tapa = NumberSequence.new(tapas)
	for _, l in lados do
		l.gui.Enabled = ve
		if ve then l.color.Color, l.color.Transparency = color, tapa end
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
-- Motas locales reutilizables. El emisor original solo indica el volumen.
local motas = {}
local function sembrar(e)
	local caja = e.Parent
	local sol = caja.Name == "RayoDeSol"
	if not sol and caja.Name ~= "Polvo" then return end
	e.Enabled = false
	e:Clear()
	if motas[caja] then return end
	local grupo = {}
	motas[caja] = grupo
	local azar = Random.new(math.floor(caja.Position.X*123 + caja.Position.Z))
	for i = 1, if sol then cantidadSol else cantidadCampo do
		local p = Instance.new("Part")
		p.Name, p.Anchored, p.CastShadow = "Mota", true, false
		p.CanTouch, p.CanCollide, p.CanQuery = false, false, false
		p.Material = if sol then Enum.Material.Neon else Enum.Material.SmoothPlastic
		p.Color = if sol then rgb(255,227,160) else rgb(237,207,150)
		if perfil then p.Color = if sol then perfil.luz else perfil.polvo end
		p.Size = Vector3.one * azar:NextNumber(0.13, if sol then 0.37 else 0.29)
		p.Transparency, p.Parent = 1, caja
		grupo[i] = {p=p, sol=sol, fase=azar:NextNumber(), ritmo=azar:NextNumber(0.09,0.17),
			x=azar:NextNumber(-0.39,0.39)*caja.Size.X, z=azar:NextNumber(-0.4,0.4)*caja.Size.Z, y=azar:NextNumber(0,4)}
	end
end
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
    if l:IsA('ParticleEmitter') and l.Parent then sembrar(l) end
	suavizar(l)
	if l:IsA("Beam") and l.Parent and l.Parent.Name == "RayoDeSol" then
		if perfil then l.Color = ColorSequence.new(perfil.luz) end
		local ancho = l.Width1
		-- Franjas de luz separadas por huecos de la copa.
		local lado = if ancho > 24 then -1 else 1
		l.Width0, l.Width1 = ancho * 0.32, ancho * 0.52
		for _, a in {l.Attachment0, l.Attachment1} do
			a.Position += Vector3.new(lado * ancho * 0.32, 0, -lado * ancho * 0.14)
		end
		local puntos = {}
		for i, p in l.Transparency.Keypoints do
			puntos[i] = NumberSequenceKeypoint.new(p.Time, 1 - (1 - p.Value) * 0.69)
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
local crecida = 0
local ultimoPolen = 0
game:GetService("RunService").Heartbeat:Connect(function()
	local t, cam = os.clock(), workspace.CurrentCamera
	if not cam or t - ultimoPolen < 1/20 then return end
	ultimoPolen = t
	for caja, grupo in motas do
		if not caja:IsDescendantOf(workspace) then motas[caja] = nil continue end
		local luz = math.clamp((155 - (cam.CFrame.Position-caja.Position).Magnitude)/36,0,1) * (sale or 0)
		for _, m in grupo do
			local a = luz * (if m.sol then (1-(noche or 0))*0.78 else 0.61*(1 - 0.8*crecida))
			if a < 0.01 then
				if m.p.Transparency < 1 then m.p.Transparency = 1 end
				continue
			end
			local f = (m.fase + t*m.ritmo)%1
			local y = if m.sol then (f-0.5)*caja.Size.Y else m.y + math.sin(f*6.28)
			local x = if m.sol then (y+caja.Size.Y/2)*0.32 else 14*(f-0.5)
			local pos = caja.Position + Vector3.new(m.x+x, y, m.z+x*0.5+math.sin(t+m.x))
			m.p.Transparency = 1-a*math.min(1,5*f,5*(1-f),(cam.CFrame.Position-pos).Magnitude/9)
			m.p.CFrame = CFrame.new(pos)*CFrame.Angles(f*3,m.z,f*2)
		end
	end
end)
local dt = 0
local antes -- dónde estaba la cámara
local velo = 0 -- cuánto tapa la tormenta de arena a esta cámara
while true do
	local metaT, metaN, metaH = momento()
	local paso = 1 - 0.97 ^ (dt * 10)
	if tarde and metaT < tarde - 0.5 then tarde, noche, hora = nil, nil, nil end -- otra partida: de día de una vez, sin atardecer al revés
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
	local sombra = tono(D.sombra, if perfil then perfil.sombra else T.sombra, N.sombra):Lerp(rgb(114, 125, 145), 0.45)
	L.Ambient = interior:Lerp(sombra, sale)
	L.OutdoorAmbient = interior:Lerp(tono(D.afuera, if perfil then perfil.cielo else T.afuera, N.afuera), sale)
	L.Brightness = (0.85 - 0.1 * cueva) * (1 - sale) + entre("sol") * 0.91 * sale
	local niebla = tono(clima[1], nieblaTarde, clima[2])
	-- La corriente enfría el horizonte mientras sube el agua, sin modificar el alcance.
	if Config.EVENTO == "rio" then
		local desde = RS:GetAttribute("EventoDesde")
		crecida = if desde and RS:GetAttribute("Fase") == "jugando"
			then pasar(workspace:GetServerTimeNow() - desde, 0, Config.EVENTOS.rio.sube) else 0
		niebla = niebla:Lerp(tono(rgb(148,184,181), rgb(174,151,131), rgb(53,84,106)), crecida)
	end
	L.FogColor = rgb(99, 82, 75):Lerp(rgb(73, 76, 95), cueva):Lerp(niebla, sale)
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
	-- En paisajes abiertos queda una franja tenue del degradado al anochecer.
	local horizonte = if perfil then perfil.horizonte or 0 else 0
	pintar(sale * tarde * (1 - (1 - horizonte) * pasar(noche, 0.5, 1)))
	local bloom = L:FindFirstChildOfClass("BloomEffect")
	if bloom then bloom.Intensity = 0.06 + 0.09 * sale end
	tinte.Saturation = C.color * sale * 0.46 - (1 - sale) * (0.04 + 0.1 * cueva)
	tinte.Contrast = C.contraste * sale * (0.78 - 0.72 * n)
	tinte.Brightness = 0.025 * n * sale - 0.018 * cueva * (1 - sale)
	local exterior = if perfil then tono(perfil.dia, perfil.tarde, perfil.noche) else tono(D.tinte, T.tinte, N.tinte)
	if crecida > 0 then exterior = exterior:Lerp(tono(rgb(232,251,251), rgb(250,237,222), rgb(196,230,255)), crecida) end
	tinte.TintColor = rgb(247, 248, 255):Lerp(rgb(213, 226, 255), cueva):Lerp(exterior, sale)
	-- cada cuadro solo al cruzar la boca; lo demás cambia tan lento que basta con diez veces por segundo
	dt = task.wait(if velo > 0 or sale ~= fuera or (y > C.hondo - 2 and y < C.alto + 2) then 0 else 0.1)
end
