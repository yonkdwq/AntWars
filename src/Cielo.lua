-- LocalScript en StarterPlayerScripts. Día y noche según el reloj de la partida, y luz pareja en todo el mapa.
-- Los números están en Config.CIELO. Se aplica seguido porque Horizonte también toca la luz al entrar.
local RS = game:GetService("ReplicatedStorage")
local L = game:GetService("Lighting")
local Config = require(RS:WaitForChild("Config"))
local C = Config.CIELO
local D, N = C.deDia, C.deNoche
local ralo = if Config.CONTORNO then C.bosque else 1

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
local rayos = {}
local function ver(l)
	suavizar(l)
	if l.Name == "RayoDeSol" then table.insert(rayos, l) end
end
local function vigilar(mapa)
	if mapa.Name ~= "Mapa" then return end
	mapa.DescendantAdded:Connect(ver)
	for _, l in mapa:GetDescendants() do ver(l) end
end
workspace.ChildAdded:Connect(vigilar)
if workspace:FindFirstChild("Mapa") then vigilar(workspace.Mapa) end

-- La misma niebla (Atmosphere) vale afuera y bajo tierra. Abajo se deja en Config.CIELO.abajo: a la distancia de una sala
-- no se nota, y por la boca se ve el cielo y el paisaje lejano. Cambia con la altura de la cámara, así que al subir
-- la rampa va llegando sola, sin brincos
L.ShadowSoftness = 0.65
local n
local sale -- 0 = adentro, 1 = afuera
local dt = 0
local antes -- dónde estaba la cámara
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
	L.Brightness = entre("sol")
	-- Roblox nunca deja la luz de afuera más baja que Ambient: al salir del nido hay que bajarlo también
	L.Ambient, L.OutdoorAmbient = C.adentro:Lerp(D.sombra:Lerp(N.sombra, n), sale), D.afuera:Lerp(N.afuera, n)
	local parte = ralo * (C.abajo + (1 - C.abajo) * sale)
	aire.Density, aire.Haze, aire.Offset, aire.Glare = entre("niebla") * parte, entre("bruma") * parte, 0, 0
	aire.Color, aire.Decay = D.aire:Lerp(N.aire, n), D.fondo:Lerp(N.fondo, n)
	if aire.Parent ~= L then aire.Parent = L end
	for _, r in rayos do for _, b in r:GetChildren() do if b:IsA("Beam") then b.Brightness = 1 - n end end end -- de noche no hay rayo de sol
	-- el tinte de noche se quita al bajar al nido
	tinte.Saturation, tinte.Contrast, tinte.TintColor = C.color, C.contraste * (1 - 0.8 * n), D.tinte:Lerp(N.tinte, n * pasar(y, -14, 0))
	-- cada cuadro solo al cruzar la boca; lo demás cambia tan lento que basta con diez veces por segundo
	dt = task.wait(if sale ~= fuera or (y > C.hondo - 2 and y < C.alto + 2) then 0 else 0.1)
end
