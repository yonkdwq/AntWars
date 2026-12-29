-- LocalScript en StarterPlayerScripts. Botón MAPA, solo para quien creó el juego, y el letrero que ven todos al
-- cambiar. Aquí solo se pide: CambioMapa.lua revisa en el servidor quién lo pidió.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Config = require(RS:WaitForChild("Config"))
local yo = Players.LocalPlayer
local Cambiar = RS:WaitForChild("Remotos"):WaitForChild("CambiarMapa")
local FONDO, BLANCO = Color3.fromRGB(28, 23, 20), Color3.new(1, 1, 1)

local function crear(clase, props, padre)
	local o = Instance.new(clase)
	for k, v in props do o[k] = v end
	o.Parent = padre
	return o
end
local function redondo(o, r) crear("UICorner", { CornerRadius = UDim.new(0, r) }, o) return o end

local gui = crear("ScreenGui", { Name = "SelectorMapa", ResetOnSpawn = false, DisplayOrder = 12 }, yo:WaitForChild("PlayerGui"))
local letrero = redondo(crear("TextLabel", { Name = "Cambiando", Visible = false, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.4), Size = UDim2.new(0.8, 0, 0, 64), BackgroundColor3 = FONDO, BackgroundTransparency = 0.1, Font = Enum.Font.GothamBold, TextSize = 20, TextWrapped = true, TextColor3 = BLANCO, ZIndex = 5 }, gui), 12)
crear("UISizeConstraint", { MaxSize = Vector2.new(420, 64) }, letrero)

local menu, boton
local function cambiando()
	local n = RS:GetAttribute("CambiandoMapa")
	letrero.Visible = n ~= nil
	letrero.Text = "Cambiando a: " .. tostring(n)
	if menu and n then menu.Visible = false end
end
RS:GetAttributeChangedSignal("CambiandoMapa"):Connect(cambiando)
cambiando()

-- a la izquierda del "?" de ayuda (Tutorial), del mismo alto. Mientras se elige colonia va en la esquina, para no tapar esa pantalla
local function acomodar()
	local jugando = yo:GetAttribute("Colonia") ~= nil
	local celular = UIS.PreferredInput == Enum.PreferredInput.Touch and gui.AbsoluteSize.Y < 500
	local libre = GuiService.TopbarInset
	boton.Position = if jugando and celular then UDim2.new(1, libre.Max.X - gui.AbsoluteSize.X - 56, 0, 2 - libre.Height) elseif jugando then UDim2.new(1, -64, 0, 8) elseif gui.AbsoluteSize.Y < 500 then UDim2.new(1, -152, 0, 8) else UDim2.new(1, -218, 0, 30)
	boton.Size = if jugando then UDim2.fromOffset(if celular then 56 else 64, if celular then 40 else 44) else UDim2.fromOffset(56, 32)
end
local function poner()
	if boton or not yo:GetAttribute("EligeMapa") then return end
	boton = redondo(crear("TextButton", { Name = "Mapa", Text = "MAPA", AnchorPoint = Vector2.new(1, 0), BackgroundColor3 = Color3.fromRGB(34, 27, 22), BackgroundTransparency = 0.15, BorderSizePixel = 0, Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = Color3.fromRGB(245, 236, 218) }, gui), 8)
	crear("UIStroke", { Color = Color3.fromRGB(255, 205, 110), Thickness = 1.5, Transparency = 0.45, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, boton)
	acomodar()
	yo:GetAttributeChangedSignal("Colonia"):Connect(acomodar)
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(acomodar)
	GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(acomodar)
	-- se quita donde tapaba: al renacer y en la zona de pruebas
	task.spawn(function()
		while boton.Parent do
			local h = yo.Character and yo.Character:FindFirstChildOfClass("Humanoid")
			boton.Visible = yo:GetAttribute("Colonia") == nil or (not yo:GetAttribute("Pruebas") and h ~= nil and h.Health > 0)
			if menu and not boton.Visible then menu.Visible = false end
			task.wait(0.25)
		end
	end)

	-- en celular los mapas van en dos columnas: en una sola no caben a lo alto
	local columnas = if UIS.PreferredInput == Enum.PreferredInput.Touch and gui.AbsoluteSize.Y < 500 then 2 else 1
	local alto = 64 + math.ceil(#Config.MAPAS / columnas) * 41
	menu = redondo(crear("Frame", { Name = "Menu", Visible = false, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0.9, 0, 0, alto), BackgroundColor3 = FONDO, BackgroundTransparency = 0.05, BorderSizePixel = 0, Active = true, ZIndex = 2 }, gui), 12)
	crear("UISizeConstraint", { MaxSize = Vector2.new(if columnas == 2 then 520 else 340, alto) }, menu)
	crear("TextLabel", { Text = "Cambiar de mapa", Position = UDim2.fromOffset(16, 8), Size = UDim2.new(1, -70, 0, 26), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 18, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = BLANCO, ZIndex = 3 }, menu)
	local nota = crear("TextLabel", { Text = "", Position = UDim2.fromOffset(16, 34), Size = UDim2.new(1, -32, 0, 18), BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Color3.fromRGB(255, 205, 110), ZIndex = 3 }, menu)
	local cerrar = redondo(crear("TextButton", { Name = "Cerrar", Text = "X", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 6), Size = UDim2.fromOffset(40, 32), BackgroundColor3 = Color3.fromRGB(70, 58, 50), BorderSizePixel = 0, Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = BLANCO, ZIndex = 3 }, menu), 8)

	local botones, elegido = {}, nil
	local function pintar(cual)
		elegido = cual
		nota.Text = if cual then "Empieza otra partida para todos. ¿Seguro?" else "Toca uno. Empieza otra partida para todos"
		for id, b in botones do
			local aqui = id == Config.MAPA
			b.boton.Text = b.nombre .. (if aqui then "  (aquí estás)" elseif id == cual then "  ·  toca otra vez" else "")
			b.boton.BackgroundColor3 = if aqui then Color3.fromRGB(52, 44, 38) elseif id == cual then Color3.fromRGB(70, 125, 60) else Color3.fromRGB(92, 74, 58)
			b.boton.AutoButtonColor = not aqui
		end
	end
	for n, m in Config.MAPAS do
		local b = redondo(crear("TextButton", { Name = m[1], Position = UDim2.new(((n - 1) % columnas) / columnas, if n % columnas == 0 and columnas == 2 then 4 else 14, 0, 58 + ((n - 1) // columnas) * 41), Size = UDim2.new(1 / columnas, if columnas == 2 then -18 else -28, 0, 37), BorderSizePixel = 0, Font = Enum.Font.GothamBold, TextSize = if columnas == 2 then 14 else 16, TextColor3 = BLANCO, ZIndex = 3 }, menu), 8)
		botones[m[1]] = { boton = b, nombre = m[2] }
		b.Activated:Connect(function()
			if m[1] == Config.MAPA then return end
			-- dos toques: uno solo, sin querer, cortaría la partida de todos
			if elegido ~= m[1] then pintar(m[1]) return end
			menu.Visible = false
			Cambiar:FireServer(m[1])
		end)
	end
	boton.Activated:Connect(function()
		pintar(nil)
		menu.Visible = not menu.Visible
	end)
	cerrar.Activated:Connect(function() menu.Visible = false end)
end
yo:GetAttributeChangedSignal("EligeMapa"):Connect(poner)
poner()
