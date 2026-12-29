-- LocalScript en StarterPlayerScripts. Pantalla al morir: quién te mató y las castas de tu misma hormiga: con tocar una renaces. "Especies" es para cambiar de hormiga.
-- Solo pide: el servidor guarda la elección, cobra el ADN y decide cuándo sales. Sin elegir no renaces.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local Config = require(RS:WaitForChild("Config"))
local ElegirHormiga = require(RS:WaitForChild("ElegirHormiga"))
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
local caja = crear("Frame", { Name = "Caja", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0.96, 0, 0.94, 0), BackgroundColor3 = Color3.fromRGB(28, 23, 20), BackgroundTransparency = 0.12, BorderSizePixel = 0 }, gui)
crear("UISizeConstraint", { MaxSize = Vector2.new(700, 336) }, caja)
crear("UICorner", { CornerRadius = UDim.new(0, 12) }, caja)
local titulo = texto({ Position = UDim2.fromOffset(0, 8), Size = UDim2.new(1, 0, 0, 26), Font = Enum.Font.GothamBold, TextSize = 21, TextScaled = true }, caja)
crear("UITextSizeConstraint", { MaxTextSize = 21 }, titulo)
local cuenta = texto({ Position = UDim2.fromOffset(0, 33), Size = UDim2.new(1, 0, 0, 18), TextSize = 14, TextColor3 = DORADO }, caja)
local hace = texto({ Position = UDim2.new(0, 14, 1, -82), Size = UDim2.new(1, -28, 0, 30), TextSize = 13, TextWrapped = true, TextColor3 = Color3.fromRGB(235, 225, 210) }, caja)
local espera = texto({ Position = UDim2.new(0, 150, 1, -46), Size = UDim2.new(1, -310, 0, 36), TextScaled = true }, caja)
crear("UITextSizeConstraint", { MaxTextSize = 15 }, espera)
local function boton(props)
	local b = crear("TextButton", { AnchorPoint = Vector2.new(props.x, 1), Position = UDim2.new(props.x, if props.x == 0 then 12 else -12, 1, -8), Size = UDim2.fromOffset(props.ancho, 40), Text = props.texto, BackgroundColor3 = props.color, BorderSizePixel = 0, Font = Enum.Font.GothamBold, TextSize = 17, TextColor3 = Color3.new(1, 1, 1) }, caja)
	crear("UICorner", { CornerRadius = UDim.new(0, 8) }, b)
	return b
end
local volver = boton({ x = 0, ancho = 130, texto = "‹ Especies", color = Color3.fromRGB(58, 48, 42) })
local seguir = boton({ x = 1, ancho = 140, texto = "SIGUIENTE", color = Color3.fromRGB(92, 158, 66) })

local elegida, sale, extra, repinta = nil, 0, "", 0
local paso = 2 -- 1: especie. 2: casta
local hormigas, castas
local function adn() return yo:GetAttribute("ADN") or 0 end
local function pintar()
	cuenta.Text = ("Tienes %s ADN"):format(Config.adnTexto(adn())) .. extra
	hormigas.pintar(yo:GetAttribute("Colonia"))
	local x = ElegirHormiga.datos(hormigas.elegida)
	hace.Text = if x then x.corto:upper() .. ":  " .. x.hace else ""
	castas.elegida = elegida
	castas.pintar(adn())
end
local function irA(n)
	paso = n
	hormigas.marco.Visible, seguir.Visible = n == 1, n == 1
	castas.marco.Visible, volver.Visible = n == 2, n == 2
	if n == 1 and elegida then -- se arrepintió: el servidor deja de contar con esa casta
		elegida = nil
		Renacer:FireServer(0)
	end
	if n == 2 and hormigas.elegida then castas.poner(hormigas.elegida) end
	pintar()
end
local function elegir(n)
	if not gui.Enabled or paso ~= 2 or adn() < Config.precio(n) then return end
	elegida = n
	Renacer:FireServer(n, hormigas.elegida)
	pintar()
end
-- tocar una hormiga aparta su lugar; la casta se escoge en el paso 2 y con esa renaces
hormigas = ElegirHormiga.crear(caja, { Position = UDim2.fromOffset(12, 56), Size = UDim2.new(1, -18, 1, -142) }, { columnas = 8, alTocar = function(id)
	Renacer:FireServer(nil, id)
	pintar()
end, alPerder = function() if gui.Enabled then irA(1) end end })
castas = ElegirHormiga.castas(caja, { Visible = false, Position = hormigas.marco.Position, Size = hormigas.marco.Size }, { alTocar = elegir })
seguir.Activated:Connect(function() irA(2) end)
-- celular acostado: la caja usa toda la pantalla y lo que sobra es para las tarjetas
local function acomodarCelular()
	if UIS.PreferredInput ~= Enum.PreferredInput.Touch or workspace.CurrentCamera.ViewportSize.Y >= 560 then return end
	caja.Size = UDim2.new(1, -8, 1, -4)
	titulo.Position, titulo.Size = UDim2.fromOffset(12, 4), UDim2.new(1, -24, 0, 22)
	cuenta.Position = UDim2.fromOffset(0, 26)
	hace.Position, hace.TextScaled = UDim2.new(0, 14, 1, -84), true
	if not hace:FindFirstChildOfClass("UITextSizeConstraint") then crear("UITextSizeConstraint", { MaxTextSize = 14 }, hace) end
	for _, m in { hormigas.marco, castas.marco } do m.Position, m.Size = UDim2.fromOffset(12, 48), UDim2.new(1, -18, 1, -134) end
	volver.Size, seguir.Size = UDim2.fromOffset(130, 44), UDim2.fromOffset(140, 44)
end
volver.Activated:Connect(function() irA(1) end)
local TECLAS = { [Enum.KeyCode.One] = 1, [Enum.KeyCode.Two] = 2, [Enum.KeyCode.Three] = 3, [Enum.KeyCode.Four] = 4 }
UIS.InputBegan:Connect(function(i, procesado)
	if not procesado and TECLAS[i.KeyCode] then elegir(TECLAS[i.KeyCode]) end
end)

yo:GetAttributeChangedSignal("ADN"):Connect(function() if gui.Enabled then pintar() end end)
yo.CharacterAdded:Connect(function() gui.Enabled = false end)
RS:GetAttributeChangedSignal("Fase"):Connect(function() if RS:GetAttribute("Fase") == "fin" then gui.Enabled = false end end)

-- "Te mató yona (Fuego, Soldado) con Piquete ardiente"
local function quien(asesino, x)
	local t = "Te mató " .. asesino
	if not x then return t end
	local e = x.especie and ElegirHormiga.datos(x.especie)
	if e then t ..= (" (%s, %s)"):format(e.corto, Config.FORMAS[x.forma].nombre) end
	return if x.con then t .. " con " .. x.con else t
end
Murio.OnClientEvent:Connect(function(asesino, regreso, segundos, sacrificio, arma)
	if RS:GetAttribute("Fase") == "fin" then return end
	titulo.Text = if sacrificio then "Te sacrificaste por tu colonia" elseif asesino then quien(asesino, arma) else "Moriste"
	extra = if regreso > 0 then ("  ·  te regresaron %g de lo que gastaste"):format(regreso) else ""
	elegida, sale = nil, os.clock() + segundos
	hormigas.elegida = yo:GetAttribute("Especie")
	acomodarCelular()
	gui.Enabled = true
	irA(2) -- con la misma hormiga: un clic y renaces
	while gui.Enabled do
		local falta = math.ceil(sale - os.clock())
		espera.Text = if paso == 1 then "Escoge tu hormiga"
			elseif not elegida then "Toca una casta para renacer"
			elseif falta > 0 then ("Renaces como %s en %d"):format(Config.FORMAS[elegida].nombre, falta)
			else "Renaciendo…"
		if os.clock() > repinta then repinta = os.clock() + 1 pintar() end -- por si alguien más ocupó una
		task.wait(0.1)
	end
end)
