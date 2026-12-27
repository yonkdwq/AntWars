-- LocalScript en StarterPlayerScripts. Día y noche según el reloj de la partida, y luz pareja en todo el mapa.
-- Los números están en Config.CIELO. Se aplica seguido porque Horizonte también toca la luz al entrar.
local RS = game:GetService("ReplicatedStorage")
local L = game:GetService("Lighting")
local Config = require(RS:WaitForChild("Config"))
local C = Config.CIELO
local D, N = C.deDia, C.deNoche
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

-- 0 = de día, 1 = de noche
local function oscuridad()
	local s = Config.DURACION_PARTIDA - (RS:GetAttribute("Tiempo") or Config.DURACION_PARTIDA)
	return (1 - math.cos(s / C.ciclo * 2 * math.pi)) / 2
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
	for i = 1, if sol then 24 else 5 do
		local p = Instance.new("Part")
		p.Name, p.Anchored, p.CastShadow = "Mota", true, false
		p.CanTouch, p.CanCollide, p.CanQuery = false, false, false
		p.Material = if sol then Enum.Material.Neon else Enum.Material.SmoothPlastic
		p.Color = if sol then rgb(255,227,160) else rgb(237,207,150)
		p.Size = Vector3.one * azar:NextNumber(0.13, if sol then 0.37 else 0.29)
		p.Transparency, p.Parent = 1, caja
		grupo[i] = {p=p, sol=sol, fase=azar:NextNumber(), ritmo=azar:NextNumber(0.09,0.17),
			x=azar:NextNumber(-0.39,0.39)*caja.Size.X, z=azar:NextNumber(-0.4,0.4)*caja.Size.Z, y=azar:NextNumber(0,4)}
	end
end
local function ver(l)
	if l:IsA('ParticleEmitter') and l.Parent then sembrar(l) end
	suavizar(l)
	if l:IsA("Beam") and l.Parent and l.Parent.Name == "RayoDeSol" then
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
local n
local sale -- 0 = adentro, 1 = afuera
local ultimoPolen = 0
game:GetService("RunService").Heartbeat:Connect(function()
	local t, cam = os.clock(), workspace.CurrentCamera
	if not cam or t - ultimoPolen < 1/20 then return end
	ultimoPolen = t
	for caja, grupo in motas do
		if not caja:IsDescendantOf(workspace) then motas[caja] = nil continue end
		local luz = math.clamp((155 - (cam.CFrame.Position-caja.Position).Magnitude)/36,0,1) * (sale or 0)
		for _, m in grupo do
			local a = luz * (if m.sol then (1-(n or 0))*0.78 else 0.61)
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
	local meta = oscuridad()
	n = if n then n + (meta - n) * (1 - 0.97 ^ (dt * 10)) else meta
	local function entre(k) return D[k] + (N[k] - D[k]) * n end
	local camara = workspace.CurrentCamera
	local y = if camara then camara.CFrame.Position.Y else 0
	local fuera = pasar(y, C.hondo, C.alto)
	sale = if sale then sale + math.clamp(fuera - sale, -dt, dt) else fuera
	-- al renacer la cámara brinca de un lugar a otro: ahí no hay nada que suavizar
	local ojo = if camara then camara.CFrame.Position else Vector3.zero
	if antes and (ojo - antes).Magnitude > 40 then sale = fuera end
	antes = ojo
	L.ClockTime = entre("hora") % 24
	local radio = Vector3.new(ojo.X - centro.X, 0, ojo.Z - centro.Z).Magnitude
	local cueva = 1 - pasar(radio, 44, 84)
	local interior = rgb(112, 105, 102):Lerp(rgb(83, 85, 99), cueva)
	local sombra = D.sombra:Lerp(N.sombra, n):Lerp(rgb(114, 125, 145), 0.45)
	L.Ambient = interior:Lerp(sombra, sale)
	L.OutdoorAmbient = interior:Lerp(D.afuera:Lerp(N.afuera, n), sale)
	L.Brightness = (0.85 - 0.1 * cueva) * (1 - sale) + entre("sol") * 0.91 * sale
	L.FogColor = rgb(99, 82, 75):Lerp(rgb(73, 76, 95), cueva):Lerp(clima[1]:Lerp(clima[2], n), sale)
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
	local bloom = L:FindFirstChildOfClass("BloomEffect")
	if bloom then bloom.Intensity = 0.06 + 0.09 * sale end
	tinte.Saturation = C.color * sale * 0.46 - (1 - sale) * (0.04 + 0.1 * cueva)
	tinte.Contrast = C.contraste * sale * (0.78 - 0.72 * n)
	tinte.Brightness = 0.025 * n * sale - 0.018 * cueva * (1 - sale)
	tinte.TintColor = rgb(247, 248, 255):Lerp(rgb(213, 226, 255), cueva):Lerp(D.tinte:Lerp(N.tinte, n), sale)
	-- cada cuadro solo al cruzar la boca; lo demás cambia tan lento que basta con diez veces por segundo
	dt = task.wait(if velo > 0 or sale ~= fuera or (y > C.hondo - 2 and y < C.alto + 2) then 0 else 0.1)
end
