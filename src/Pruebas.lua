-- LocalScript en StarterPlayerScripts. Panel de la zona de pruebas. Solo pide: el servidor revisa quién puede.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS:WaitForChild("Config"))
local yo = Players.LocalPlayer
while not yo:GetAttribute("Colonia") do yo:GetAttributeChangedSignal("Colonia"):Wait() end
if not yo:GetAttribute("Pruebas") then return end
local Prueba = RS:WaitForChild("Remotos"):WaitForChild("Prueba")

local function crear(clase, props, padre)
	local o = Instance.new(clase)
	for k, v in props do o[k] = v end
	o.Parent = padre
	return o
end
local gui = crear("ScreenGui", { Name = "Pruebas", ResetOnSpawn = false, DisplayOrder = 5 }, yo:WaitForChild("PlayerGui"))
local caja = crear("Frame", { Name = "Caja", Position = UDim2.fromOffset(14, 50), Size = UDim2.fromOffset(212, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = Color3.fromRGB(28, 23, 20), BackgroundTransparency = 0.15, BorderSizePixel = 0 }, gui)
crear("UICorner", { CornerRadius = UDim.new(0, 10) }, caja)
crear("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 10), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, caja)
crear("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, caja)
local orden = 0
local function sigue() orden += 1 return orden end
local function letrero(t)
	crear("TextLabel", { Text = t, LayoutOrder = sigue(), Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = Color3.fromRGB(255, 205, 110), TextXAlignment = Enum.TextXAlignment.Left }, caja)
end
local function boton(t, nombre, padre, tam, alTocar)
	local b = crear("TextButton", { Name = nombre, Text = t, LayoutOrder = sigue(), Size = tam, BackgroundColor3 = Color3.fromRGB(70, 58, 50), BorderSizePixel = 0, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = Color3.new(1, 1, 1) }, padre)
	crear("UICorner", { CornerRadius = UDim.new(0, 8) }, b)
	b.Activated:Connect(alTocar)
	return b
end
local function formas(accion)
	local fila = crear("Frame", { Name = accion, LayoutOrder = sigue(), Size = UDim2.new(1, 0, 0, 66), BackgroundTransparency = 1 }, caja)
	crear("UIGridLayout", { CellSize = UDim2.new(0.5, -3, 0, 30), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder }, fila)
	for n, f in Config.FORMAS do boton(f.nombre, "Forma" .. n, fila, UDim2.fromOffset(90, 30), function() Prueba:FireServer(accion, n) end) end
end
letrero("Zona de pruebas: tu forma")
formas("forma")
boton("Curarme", "Curar", caja, UDim2.new(1, 0, 0, 30), function() Prueba:FireServer("curar") end)
letrero("Rival del fondo")
formas("formaRival")
local pelea = boton("", "Rival", caja, UDim2.new(1, 0, 0, 30), function() Prueba:FireServer("rival") end)
local function pintar()
	local si = yo:GetAttribute("RivalPelea")
	pelea.Text = if si then "Rival: peleando" else "Rival: quieta"
	pelea.BackgroundColor3 = if si then Color3.fromRGB(160, 60, 45) else Color3.fromRGB(70, 58, 50)
end
yo:GetAttributeChangedSignal("RivalPelea"):Connect(pintar)
pintar()
