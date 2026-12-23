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
	local s = (Config.DURACION_PARTIDA - (RS:GetAttribute("Tiempo") or Config.DURACION_PARTIDA)) % (C.dia + C.noche)
	return pasar(s, C.dia - C.cambio, C.dia) * (1 - pasar(s, C.dia + C.noche - C.cambio, C.dia + C.noche))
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

-- la niebla es solo del exterior: se va al bajar de la superficie y regresa al salir
local function exterior()
	local camara = workspace.CurrentCamera
	return if camara then pasar(camara.CFrame.Position.Y, -14, 0) else 1
end

L.ShadowSoftness = 0.65
local n, f
while true do
	local meta = oscuridad()
	n = if n then n + (meta - n) * 0.15 else meta
	local fuera = exterior()
	f = if f then f + (fuera - f) * 0.3 else fuera
	local function entre(k) return D[k] + (N[k] - D[k]) * n end
	L.ClockTime = entre("hora") % 24
	L.Brightness = entre("sol")
	L.Ambient, L.OutdoorAmbient = C.adentro, D.afuera:Lerp(N.afuera, n)
	aire.Density, aire.Haze, aire.Offset, aire.Glare = entre("niebla") * f, entre("bruma") * f, 0, 0
	aire.Color, aire.Decay = D.aire:Lerp(N.aire, n), D.fondo:Lerp(N.fondo, n)
	tinte.Saturation, tinte.Contrast, tinte.TintColor = -0.12, 0.035, D.tinte:Lerp(N.tinte, n * f)
	task.wait(0.1)
end