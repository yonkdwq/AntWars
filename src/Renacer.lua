-- LocalScript en StarterPlayerScripts. Pantalla al morir: quién te mató y de qué forma renaces.
-- Solo pide la forma: el servidor guarda la elección, cobra el ADN y decide cuándo sales. Sin elegir no renaces.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local Config = require(RS:WaitForChild("Config"))
local R = RS:WaitForChild("Remotos")
local Murio, Renacer = R:WaitForChild("Murio"), R:WaitForChild("Renacer")
local yo = Players.LocalPlayer

local DORADO = Color3.fromRGB(255, 205, 110)
local function crear(clase, props, padre)
	local o = Instance.new(clase)
	for k, v in props do o[k] = v end
	o.Parent = padre
	return o
end
local function texto(props, padre)
	local base = { BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextColor3 = Color3.new(1, 1, 1), TextSize = 15 }
	for k, v in props do base[k] = v end
	return crear("TextLabel", base, padre)
end

local gui = crear("ScreenGui", { Name = "Renacer", ResetOnSpawn = false, DisplayOrder = 8, Enabled = false }, yo:WaitForChild("PlayerGui"))
local caja = crear("Frame", { Name = "Caja", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.45), Size = UDim2.new(0.94, 0, 0, 232), BackgroundColor3 = Color3.fromRGB(28, 23, 20), BackgroundTransparency = 0.12, BorderSizePixel = 0 }, gui)
crear("UISizeConstraint", { MaxSize = Vector2.new(560, 232) }, caja)
crear("UICorner", { CornerRadius = UDim.new(0, 12) }, caja)
local titulo = texto({ Position = UDim2.fromOffset(0, 10), Size = UDim2.new(1, 0, 0, 32), Font = Enum.Font.GothamBold, TextSize = 23 }, caja)
local cuenta = texto({ Position = UDim2.fromOffset(0, 42), Size = UDim2.new(1, 0, 0, 22), TextColor3 = DORADO }, caja)
local fila = crear("Frame", { Name = "Fila", Position = UDim2.fromOffset(12, 74), Size = UDim2.new(1, -24, 0, 108), BackgroundTransparency = 1 }, caja)
crear("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, fila)
local espera = texto({ Position = UDim2.new(0, 0, 1, -42), Size = UDim2.new(1, 0, 0, 30) }, caja)

local elegida, sale, extra = nil, 0, ""
local botones = {}
local function adn() return yo:GetAttribute("ADN") or 0 end
local function pintar()
	cuenta.Text = ("Tienes %d ADN"):format(math.floor(adn())) .. extra
	for n, b in botones do
		local alcanza = adn() >= Config.precio(n)
		b.boton.BackgroundColor3 = if n == elegida then Color3.fromRGB(150, 95, 210) else Color3.fromRGB(58, 48, 42)
		b.boton.BackgroundTransparency = if alcanza then 0 else 0.6
		b.nombre.TextTransparency = if alcanza then 0 else 0.55
		b.precio.TextTransparency = b.nombre.TextTransparency
		b.borde.Transparency = if n == elegida then 0 else 1
	end
end
local function elegir(n)
	if not gui.Enabled or adn() < Config.precio(n) then return end
	elegida = n
	Renacer:FireServer(n)
	pintar()
end
for n, f in Config.FORMAS do
	local b = crear("TextButton", { Name = "Forma" .. n, Text = "", LayoutOrder = n, Size = UDim2.new(0.25, -6, 1, 0), BorderSizePixel = 0, AutoButtonColor = false }, fila)
	crear("UICorner", { CornerRadius = UDim.new(0, 10) }, b)
	botones[n] = {
		boton = b,
		borde = crear("UIStroke", { Color = DORADO, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, b),
		nombre = texto({ Text = f.nombre, Position = UDim2.fromScale(0.04, 0.24), Size = UDim2.new(0.92, 0, 0, 22), Font = Enum.Font.GothamBold, TextScaled = true }, b),
		precio = texto({ Text = if n == 1 then "Gratis" else Config.precio(n) .. " ADN", Position = UDim2.fromScale(0.05, 0.56), Size = UDim2.new(0.9, 0, 0, 17), TextScaled = true, TextColor3 = DORADO }, b),
	}
	b.Activated:Connect(function() elegir(n) end)
end
local TECLAS = { [Enum.KeyCode.One] = 1, [Enum.KeyCode.Two] = 2, [Enum.KeyCode.Three] = 3, [Enum.KeyCode.Four] = 4 }
UIS.InputBegan:Connect(function(i, procesado)
	if not procesado and TECLAS[i.KeyCode] then elegir(TECLAS[i.KeyCode]) end
end)

yo:GetAttributeChangedSignal("ADN"):Connect(function() if gui.Enabled then pintar() end end)
yo.CharacterAdded:Connect(function() gui.Enabled = false end)
RS:GetAttributeChangedSignal("Fase"):Connect(function() if RS:GetAttribute("Fase") == "fin" then gui.Enabled = false end end)

Murio.OnClientEvent:Connect(function(asesino, regreso, segundos)
	if RS:GetAttribute("Fase") == "fin" then return end
	titulo.Text = if asesino then "Te mató " .. asesino else "Moriste"
	extra = if regreso > 0 then ("  ·  te regresaron %g de lo que gastaste"):format(regreso) else ""
	elegida, sale = nil, os.clock() + segundos
	gui.Enabled = true
	pintar()
	while gui.Enabled do
		local falta = math.ceil(sale - os.clock())
		espera.Text = if not elegida then "Elige una forma para renacer"
			elseif falta > 0 then ("Renaces como %s en %d"):format(Config.FORMAS[elegida].nombre, falta)
			else "Renaciendo…"
		task.wait(0.1)
	end
end)
