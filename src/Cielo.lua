-- LocalScript en StarterPlayerScripts. Día y noche según el reloj de la partida, y luz pareja en todo el mapa.
-- Los números están en Config.CIELO. Se aplica seguido porque Horizonte también toca la luz al entrar.
local RS = game:GetService("ReplicatedStorage")
local L = game:GetService("Lighting")
local Config = require(RS:WaitForChild("Config"))
local C = Config.CIELO
local D, N = C.deDia, C.deNoche

local function pasar(x, a, b)
	local t = math.clamp((x - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end

-- 0 = de día, 1 = de noche
local function oscuridad()
	local s = Config.DURACION_PARTIDA - (RS:GetAttribute("Tiempo") or Config.DURACION_PARTIDA)
	return (1 - math.cos(s / C.ciclo * 2 * math.pi)) / 2
end

local aire = L:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere", L)
local tinte = L:FindFirstChild("Guerra") or Instance.new("ColorCorrectionEffect", L)

-- los focos de hongos y adornos: suaves y casi blancos, para que no hagan manchas naranjas
local function suavizar(l)
	if not l:IsA("PointLight") or l:GetAttribute("Suave") then return end
	l:SetAttribute("Suave", true)
	l.Brightness *= C.focos
	l.Range *= 1.3
	l.Color = l.Color:Lerp(Color3.fromRGB(255, 238, 214), 0.6)
end
local function vigilar(mapa)
	if mapa.Name ~= "Mapa" then return end
	mapa.DescendantAdded:Connect(suavizar)
	for _, l in mapa:GetDescendants() do suavizar(l) end
end
workspace.ChildAdded:Connect(vigilar)
if workspace:FindFirstChild("Mapa") then vigilar(workspace.Mapa) end

-- Afuera la niebla la pone Atmosphere, que también cubriría el nido. Bajo tierra se cambia por la niebla
-- simple, que empieza a cierta distancia: el nido se ve limpio y lo de afuera, por la boca, brumoso.
-- La simple no tapa el cielo, así que frente a cada boca hay un telón lejano de su mismo color
local telones = {}
for c = 1, 2 do
	for _, r in Config.RAMPAS do
		local a, b = Config.punto(c, r.a[1], r.a[2], 0), Config.punto(c, r.b[1], r.b[2], 0)
		local dir = (b - a).Unit
		local p = Instance.new("Part")
		p.Name = "Telon"
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Material, p.Transparency = Enum.Material.SmoothPlastic, 1
		p.Size = Vector3.new(900, 500, 1)
		p.CFrame = CFrame.lookAt(b + dir * 215, b + dir * 216) + Vector3.new(0, 252, 0)
		p.Parent = workspace
		telones[p] = b
	end
end

L.ShadowSoftness = 0.65
local n
local bajoTierra = false
-- Atenuar la luz de relleno, sin apagar las luces de hongos y pasillos.
local penumbra = Color3.fromRGB(116, 104, 96)
local calidez = Color3.fromRGB(255, 244, 232)
local interior
local dt = 0
while true do
	local meta = oscuridad()
	n = if n then n + (meta - n) * 0.03 else meta
	local function entre(k) return D[k] + (N[k] - D[k]) * n end
	local camara = workspace.CurrentCamera
	local y = if camara then camara.CFrame.Position.Y else 0
	bajoTierra = y < (if bajoTierra then -5 else -7)
	L.ClockTime = entre("hora") % 24
	L.Brightness = entre("sol")
	-- El cambio abarca la rampa completa, independiente del umbral de la niebla.
	local profundidad = 1 - pasar(y, -20, -1)
	interior = if interior then interior + (profundidad - interior) * (1 - math.exp(-dt / 0.32)) else profundidad
	L.Ambient = C.adentro:Lerp(penumbra, interior)
	L.OutdoorAmbient = D.afuera:Lerp(N.afuera, n)
	aire.Density, aire.Haze, aire.Offset, aire.Glare = entre("niebla"), entre("bruma"), 0, 0
	aire.Color, aire.Decay = D.aire:Lerp(N.aire, n), D.fondo:Lerp(N.fondo, n)
	aire.Parent = if bajoTierra then nil else L
	-- al ir saliendo la niebla se acerca, para que el cambio no se note
	L.FogColor, L.FogStart, L.FogEnd = D.lejos:Lerp(N.lejos, n), C.limpio * (1 - pasar(y, -13, -6)), C.tapado
	local cerca, menor
	for p, boca in telones do
		p.Color, p.Transparency = L.FogColor, 1
		local d = if camara then (camara.CFrame.Position - boca).Magnitude else 0
		if not menor or d < menor then cerca, menor = p, d end
	end
	if bajoTierra then cerca.Transparency = 0 end
	-- el tinte de noche se quita al bajar al nido
	tinte.Saturation, tinte.Contrast, tinte.TintColor = -0.12, 0.035, D.tinte:Lerp(N.tinte, n):Lerp(calidez, interior)
	dt = task.wait(0.1)
end
