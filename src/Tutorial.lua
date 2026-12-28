-- Ayuda opcional durante la partida. La introducción de primera visita está en Laminas.
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local Config = require(RS.Config)

local Tutorial = {}
local FONDO = Color3.fromRGB(28, 23, 20)

local function crear(clase, props, padre)
	local o = Instance.new(clase)
	for k, v in props do o[k] = v end
	o.Parent = padre
	return o
end
local function texto(props, padre)
	local base = { BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextColor3 = Color3.new(1, 1, 1), TextSize = 15,
		TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left }
	for k, v in props do base[k] = v end
	return crear("TextLabel", base, padre)
end
local function panel(props, padre)
	local base = { BackgroundColor3 = FONDO, BackgroundTransparency = 0.2, BorderSizePixel = 0, AutomaticSize = Enum.AutomaticSize.Y }
	for k, v in props do base[k] = v end
	local p = crear("Frame", base, padre)
	crear("UICorner", { CornerRadius = UDim.new(0, 10) }, p)
	crear("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), PaddingTop = UDim.new(0, 9), PaddingBottom = UDim.new(0, 9) }, p)
	crear("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, p)
	return p
end

local function ayuda(gui, tactil)
	local celular = tactil and gui.AbsoluteSize.Y < 500
	local marco = gui
	if celular then -- no cabía a lo alto: ocupa casi toda la pantalla, se recorre con el dedo y va encima de las habilidades
		local suya = crear("ScreenGui", { Name = "AyudaCelular", ResetOnSpawn = false, DisplayOrder = 7 }, gui.Parent)
		marco = crear("ScrollingFrame", { Name = "Recorre", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 4), Size = UDim2.new(1, -124, 1, -8), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 6, BackgroundColor3 = FONDO, BackgroundTransparency = 0.05, BorderSizePixel = 0, Active = true, Visible = false }, suya)
		crear("UICorner", { CornerRadius = UDim.new(0, 10) }, marco)
	end
	local tarjeta = panel({ Name = "Ayuda", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.48), Size = UDim2.new(0.9, 0, 0, 0), BackgroundTransparency = 0.05, Visible = false, ZIndex = 20 }, marco)
	if celular then
		tarjeta.AnchorPoint, tarjeta.Position, tarjeta.Size, tarjeta.BackgroundTransparency, tarjeta.Visible = Vector2.zero, UDim2.new(), UDim2.new(1, -8, 0, 0), 1, true
	else crear("UISizeConstraint", { MaxSize = Vector2.new(430, math.huge) }, tarjeta) end
	local orden = 0
	local function linea(t, titulo)
		orden += 1
		texto({ Text = t, Size = UDim2.fromScale(1, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = orden, ZIndex = 21, TextSize = if titulo then 17 else 14,
			Font = if titulo then Enum.Font.GothamBold else Enum.Font.GothamMedium, TextColor3 = if titulo then Color3.fromRGB(255, 205, 110) else Color3.new(1, 1, 1) }, tarjeta)
	end
	linea("Ganas al matar a la reina enemiga", true)
	linea("Formas de juntar ADN", true)
	linea("•  Muerde " .. (Config.PRESAS or "pulgones y " .. (if Config.TERMITAS then "termitas" else "escarabajos")) .. "\n•  Pelea: cada golpe suma, aunque otro remate\n•  Defiende: matar cerca de tu reina da extra\n•  Daña a la reina enemiga")
	linea("Tu hormiga", true)
	linea("•  Al evolucionar ganas la habilidad de tu especie\n•  Al morir puedes cambiar de especie\n•  Caben 3 iguales por colonia")
	linea("Trucos", true)
	linea("•  Muerde por la espalda: haces más daño\n•  Siendo chica le pegas más fuerte a las grandes\n•  El pasto alto te esconde hasta que muerdas\n•  Sigue " .. (if Config.MAPA == "clasico" then "los hongos que brillan: dorado, montaña con escarabajos; verde, tronco con acorazados; azul, cueva de la araña" else "los adornos que brillan: llevan a la cueva de la araña") .. "\n•  Mata a la araña y muerde la tierra clara de la cueva: abre un túnel al nido enemigo. La Supermajor no cabe\n•  En tu nido te curas, si llevas " .. Config.CURA_ESPERA .. " segundos sin que te peguen\n•  Si mueres pierdes tu forma, pero no tu ADN, y solo te regresan la cuarta parte de lo gastado")
	if not celular then linea(if tactil then "Toca ? para cerrar" else "H o ? para cerrar") end
	local boton = crear("TextButton", { Name = "BotonAyuda", Text = "?", Position = UDim2.new(1, -14, 0, 42), AnchorPoint = Vector2.new(1, 0), Size = UDim2.fromOffset(40, 40),
		BackgroundColor3 = FONDO, BackgroundTransparency = 0.25, TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = 20, ZIndex = 22 }, gui)
	crear("UICorner", { CornerRadius = UDim.new(1, 0) }, boton)
	local abre = if celular then marco else tarjeta
	local cerrar
	local function alternar()
		abre.Visible = not abre.Visible
		if cerrar then cerrar.Visible = abre.Visible end
	end
	boton.Activated:Connect(alternar)
	if celular then
		boton.Position, boton.Size = UDim2.new(1, -10, 0, 2), UDim2.fromOffset(44, 44) -- en la esquina: MAPA va debajo
		cerrar = boton:Clone() -- la X queda justo donde estaba el "?"
		cerrar.Name, cerrar.Text, cerrar.BackgroundTransparency, cerrar.Visible = "Cerrar", "X", 0, false
		cerrar.Parent = marco.Parent
		cerrar.Activated:Connect(alternar)
	end
	UIS.InputBegan:Connect(function(i, procesado)
		if not procesado and i.KeyCode == Enum.KeyCode.H then alternar() end
	end)
end

function Tutorial.iniciar(_jugador, gui)
	ayuda(gui, UIS.PreferredInput == Enum.PreferredInput.Touch)
end

return Tutorial
