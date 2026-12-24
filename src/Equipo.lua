-- LocalScript en StarterPlayerScripts. Pantalla para elegir colonia al entrar.
-- Solo pide: el servidor revisa que haya lugar y pone el atributo Colonia, y con eso arranca Cliente.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS:WaitForChild("Config"))
local yo = Players.LocalPlayer
if yo:GetAttribute("Colonia") then return end
local Elegir = RS:WaitForChild("Remotos"):WaitForChild("Elegir")
if yo:GetAttribute("Colonia") then return end

local function crear(clase, props, padre)
	local o = Instance.new(clase)
	for k, v in props do o[k] = v end
	o.Parent = padre
	return o
end

local gui = crear("ScreenGui", { Name = "Equipo", ResetOnSpawn = false, DisplayOrder = 10 }, yo:WaitForChild("PlayerGui"))
local caja = crear("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0.92, 0, 0, 210), BackgroundColor3 = Color3.fromRGB(28, 23, 20), BackgroundTransparency = 0.12, BorderSizePixel = 0 }, gui)
local tope = crear("UISizeConstraint", { MaxSize = Vector2.new(520, 210) }, caja)
crear("UICorner", { CornerRadius = UDim.new(0, 12) }, caja)
local titulo = crear("TextLabel", { Text = "Elige tu colonia", Size = UDim2.new(1, 0, 0, 54), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 26, TextColor3 = Color3.new(1, 1, 1) }, caja)

local cuentas, esperando = {}, false
for c, col in Config.COLONIAS do
	local b = crear("TextButton", { Name = "Colonia" .. c, Text = "", Position = UDim2.new(if c == 1 then 0 else 0.5, if c == 1 then 16 else 8, 0, 60), Size = UDim2.new(0.5, -24, 0, 134), BackgroundColor3 = col.color, BorderSizePixel = 0 }, caja)
	crear("UICorner", { CornerRadius = UDim.new(0, 10) }, b)
	crear("UIStroke", { Color = col.brillo, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, b)
	crear("TextLabel", { Text = col.nombre, Position = UDim2.fromScale(0, 0.2), Size = UDim2.fromScale(1, 0.3), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 21, TextColor3 = Color3.new(1, 1, 1) }, b)
	cuentas[c] = crear("TextLabel", { Position = UDim2.fromScale(0, 0.52), Size = UDim2.fromScale(1, 0.25), BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextSize = 15, TextColor3 = Color3.fromRGB(240, 230, 215) }, b)
	b.Activated:Connect(function()
		if esperando then return end
		esperando = true
		titulo.Text = "Entrando…"
		Elegir:FireServer(c)
		task.wait(3)
		esperando = false
		titulo.Text = "Elige tu colonia"
	end)
end

-- zona de pruebas: el servidor decide a quién deja entrar (Config.PRUEBAS.paraTodos).
-- En Roblox el permiso llega después que esta pantalla, así que hay que esperarlo
local puesto = false
local function ponerPruebas()
	if puesto or not yo:GetAttribute("PuedeProbar") or not gui.Parent then return end
	puesto = true
	caja.Size, tope.MaxSize = UDim2.new(0.92, 0, 0, 264), Vector2.new(520, 264) -- va dentro de la caja: en un celular acostado, abajo no cabe
	local b = crear("TextButton", { Name = "Pruebas", Text = "Zona de pruebas", Position = UDim2.fromOffset(16, 208), Size = UDim2.new(1, -32, 0, 44), BackgroundColor3 = Color3.fromRGB(110, 75, 150), BorderSizePixel = 0, Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = Color3.new(1, 1, 1) }, caja)
	crear("UICorner", { CornerRadius = UDim.new(0, 10) }, b)
	b.Activated:Connect(function() Elegir:FireServer(1, true) end)
end
yo:GetAttributeChangedSignal("PuedeProbar"):Connect(ponerPruebas)
ponerPruebas()

-- mientras elige se ve el campo de batalla desde un lado
local desde = Config.punto(1, (Config.ANCHO - 1) / 2 - 9.9, (Config.ANCHO - 1) / 2 - 11.3, 0) + Vector3.new(0, 22, 0)
local hacia = Config.punto(1, (Config.ANCHO - 1) / 2 + 6.4, (Config.ANCHO - 1) / 2 + 7.8, 0) + Vector3.new(0, 6, 0)
local quitarMusica = require(RS:WaitForChild("Sonidos")).menu()
while not yo:GetAttribute("Colonia") do
	local n = { 0, 0 }
	for _, j in Players:GetPlayers() do
		local c = j:GetAttribute("Colonia")
		if c and not j:GetAttribute("Pruebas") then n[c] += 1 end
	end
	for c = 1, 2 do
		cuentas[c].Text = if n[c] >= Config.HORMIGAS_POR_COLONIA then "Llena"
			else ("%d %s · %d bots"):format(n[c], if n[c] == 1 then "persona" else "personas", Config.HORMIGAS_POR_COLONIA - n[c])
	end
	local camara = workspace.CurrentCamera
	camara.CameraType = Enum.CameraType.Scriptable
	camara.CFrame = CFrame.lookAt(desde, hacia)
	task.wait(0.1)
end
quitarMusica()
workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
gui:Destroy()
