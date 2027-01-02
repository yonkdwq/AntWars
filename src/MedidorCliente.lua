-- LocalScript en StarterPlayerScripts. Mide qué tan fluido va el juego en este equipo y se lo manda a Medidor (servidor).
-- No se ve nada, no guarda quién es y pesa casi nada: por cuadro solo hace unas sumas; lo demás, una vez por segundo.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")
local Stats = game:GetService("Stats")
local remoto = RS:WaitForChild("Medidor", 60)
if not remoto then return end
local yo = Players.LocalPlayer

local MANDA = 30 -- segundos entre un envío y otro. Cada envío trae todo lo de la partida, no solo lo nuevo
local PELEA, CERCA = 5, 35 -- cuenta como pelea si te pegaron hace menos de 5 s o hay una rival a menos de 35 studs
local EVENTO = 60 -- segundos desde que empieza un evento del mapa que cuentan como evento

local function equipo()
	if game:GetService("GuiService"):IsTenFootInterface() then return "consola" end
	if UIS.PreferredInput ~= Enum.PreferredInput.Touch then return "pc" end
	local v = workspace.CurrentCamera.ViewportSize
	return if math.min(v.X, v.Y) < 600 then "celular" else "tablet"
end

local cuenta
local function limpia()
	cuenta = { s = 0, hormigas = 0, bots = 0, mb = 0, ping = 0, cpu = 0, gpu = 0, momentos = {} }
end
limpia()

-- por cuadro: cuántos van en este segundo y cuáles tardaron de más
local cuadros, tiempo, tirones, peor = 0, 0, 0, 0
local enfocado = true
-- solo en PC: ahí el juego sigue corriendo minimizado. En Studio la ventana casi nunca tiene el foco
UIS.WindowFocusReleased:Connect(function() enfocado = game:GetService("RunService"):IsStudio() or equipo() ~= "pc" end)
UIS.WindowFocused:Connect(function() enfocado = true end)
game:GetService("RunService").RenderStepped:Connect(function(dt)
	cuadros += 1
	tiempo += dt
	if dt > 0.1 then tirones += 1 end
	if dt > peor then peor = dt end
end)

local vida, golpe = nil, -99
-- qué estaba pasando en ese segundo, y cuántas hormigas y bots había
local function momento(raiz, hum)
	local ahora, hormigas, bots, rival = os.clock(), 0, 0, false
	local mia = yo:GetAttribute("Colonia")
	for _, m in CollectionService:GetTagged("Hormiga") do
		local r = m:FindFirstChild("HumanoidRootPart")
		if not r or not m:IsDescendantOf(workspace) then continue end
		hormigas += 1
		local c = m:GetAttribute("Colonia")
		if not c or m:GetAttribute("Tipo") == "bicho" then continue end
		if not Players:GetPlayerFromCharacter(m) then bots += 1 end
		if c ~= mia and (r.Position - raiz.Position).Magnitude < CERCA then rival = true end
	end
	if vida and hum.Health < vida - 0.01 then golpe = ahora end
	vida = hum.Health
	local desde = RS:GetAttribute("EventoDesde")
	local que = if desde and workspace:GetServerTimeNow() - desde < EVENTO then "evento"
		elseif rival or ahora - golpe < PELEA then "pelea"
		elseif raiz.Position.Y < -12 then "nido"
		else "camina"
	return que, hormigas, bots
end

local function mandar()
	if cuenta.s == 0 then return end
	local v, s = workspace.CurrentCamera.ViewportSize, cuenta.s
	local _, calidad = pcall(function() return UserSettings():GetService("UserGameSettings").SavedQualityLevel.Value end)
	remoto:FireServer({
		eq = equipo(), px = v.X, py = v.Y, calidad = tonumber(calidad) or 0,
		hormigas = cuenta.hormigas / s, bots = cuenta.bots / s, mb = cuenta.mb, ping = cuenta.ping / s, cpu = cuenta.cpu / s, gpu = cuenta.gpu / s,
		momentos = cuenta.momentos,
	})
end

RS:GetAttributeChangedSignal("Fase"):Connect(function()
	if RS:GetAttribute("Fase") == "jugando" then limpia() elseif RS:GetAttribute("Fase") ~= "espera" then mandar() end -- en el menú ya se mandó
end)

local listo = 0 -- segundos con hormiga: los primeros no cuentan, todavía está cargando
local envio = os.clock()
while true do
	task.wait(1)
	local n, t, lentos, mas = cuadros, tiempo, tirones, peor
	cuadros, tiempo, tirones, peor = 0, 0, 0, 0
	local m = yo.Character
	local raiz, hum = m and m:FindFirstChild("HumanoidRootPart"), m and m:FindFirstChildOfClass("Humanoid")
	if not raiz or not hum or hum.Health <= 0 then vida = nil continue end
	listo += 1
	if RS:GetAttribute("Fase") ~= "jugando" or not enfocado or listo <= 5 or n == 0 or mas > 5 then continue end
	local que, hormigas, bots = momento(raiz, hum)
	local fps = n / t
	local x = cuenta.momentos[que] or { s = 0, n = 0, t = 0, peor = 999, tirones = 0, h = { 0, 0, 0, 0, 0, 0 } }
	cuenta.momentos[que] = x
	x.s += 1
	x.n += n
	x.t += t
	x.peor = math.min(x.peor, fps)
	x.tirones += lentos
	x.h[math.clamp(math.floor(fps / 10) + 1, 1, 6)] += 1 -- segundos que fue a 0-9, 10-19, 20-29, 30-39, 40-49 y 50 o más
	cuenta.s += 1
	cuenta.hormigas += hormigas
	cuenta.bots += bots
	cuenta.mb = math.max(cuenta.mb, Stats:GetTotalMemoryUsageMb())
	cuenta.ping += yo:GetNetworkPing() * 1000
	cuenta.cpu += Stats.RenderCPUFrameTime * 1000
	cuenta.gpu += Stats.RenderGPUFrameTime * 1000
	if os.clock() - envio > MANDA then
		envio = os.clock()
		mandar()
	end
end
