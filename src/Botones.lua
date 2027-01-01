-- ModuleScript en ReplicatedStorage. Los botones de pelea: círculo oscuro que deja ver el juego, aro claro y nuestro dibujo al centro. En computadora llevan su tecla y su nombre abajo.
-- Los usan Cliente (morder y saltar) y LabCliente (habilidades). Solo es la cara: qué hace cada botón va en su archivo.
local RS = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Dibujitos = require(RS:WaitForChild("Dibujitos"))
local Mando = require(RS:WaitForChild("Mando"))

local CREMA, NOCHE = Color3.fromRGB(245, 236, 218), Color3.fromRGB(28, 23, 20)
-- nombre de la habilidad = { dibujo, qué hace en una palabra (ya no se enseña), tamaño si va más chica }. La que no esté aquí sale con su nombre completo y sin dibujo
local CARAS = {
	["Morder"] = { "pinzas", "MORDER" },
	["Saltar"] = { "flecha", "SALTAR" },
	["Piquete ardiente"] = { "ardor", "PICAR" },
	["Cabeza ariete"] = { "ariete", "EMBESTIR" },
	["¡Kabum!"] = { "bomba", "EXPLOTAR" },
	["Sombrilla"] = { "hojazo", "HOJAZO" },
	["Huerto de hongo"] = { "hongo", "CURAR" },
	["Lazo de seda"] = { "enredada", "SEDA" },
	["Tiro de bala"] = { "proyectil", "CARGAR" },
	["Rueda de púas"] = { "puas", "RODAR" },
	["Muro vivo"] = { "plato", "CUBRIR" },
	["Sacrificio"] = { "escudo", "TAPAR", 0.8 },
	["Quijada resorte"] = { "salto", "BRINCO" },
	["Gota dorada"] = { "miel", "MIEL" },
	["¡Al hombro!"] = { "alzar", "ALZAR" },
	["¡A la caza!"] = { "cazando", "IMPULSAR" },
	["Rayo ácido"] = { "acido", "ÁCIDO" },
	["Escurrirse"] = { "invisible", "ESCONDER" },
	["Pulgón lechero"] = { "pulgon", "PULGÓN" },
	["¡Abajo todas!"] = { "hermanas", "LANZAR" },
	["Aplanadora"] = { "aplastar", "APLASTAR" },
}

local Botones = {}

local function crear(clase, props, padre)
	local o = Instance.new(clase)
	for k, v in props do o[k] = v end
	o.Parent = padre
	return o
end

-- b: el botón, ya redondo y sin letras. borde: su UIStroke, si ya trae. tecla: solo en computadora. control: su botón del control, que sale
-- en lugar de la tecla mientras se usa uno
-- Regresa { pon(nombre, numero, palabra), lista(si), brincar() }. Con numero (la espera) se quita el dibujo; palabra solo sale cuando hay algo que avisar
function Botones.vestir(b, borde, tecla, control)
	local lado, normal = b.Size.X.Offset, if tecla then Mando.escala() else 1
	borde = borde or Instance.new("UIStroke")
	borde.Color, borde.Thickness, borde.Transparency, borde.ApplyStrokeMode, borde.Parent = NOCHE, 3, 0.45, Enum.ApplyStrokeMode.Border, b
	b.BackgroundColor3 = NOCHE
	local escala, base = crear("UIScale", { Scale = normal }, b), normal
	local aro = crear("Frame", { Name = "Aro", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -6, 1, -6) }, b)
	crear("UICorner", { CornerRadius = UDim.new(1, 0) }, aro)
	local raya = crear("UIStroke", { Color = CREMA, Thickness = 2 }, aro)
	local dibujo = crear("Frame", { Name = "Dibujo", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5) }, b)
	local letras = { BackgroundTransparency = 1, Text = "", Font = Enum.Font.GothamBold, TextColor3 = CREMA, TextStrokeTransparency = 0.5, AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 3 }
	local palabra, numero = crear("TextLabel", letras, b), crear("TextLabel", letras, b)
	palabra.Name, palabra.TextScaled, palabra.TextWrapped = "Palabra", true, true
	crear("UITextSizeConstraint", { MaxTextSize = 12 }, palabra)
	numero.Name, numero.TextSize, numero.Position, numero.Size = "Numero", 30, UDim2.fromScale(0.5, 0.5), UDim2.new(1, 0, 0, 36)

	local letrero -- en computadora, el nombre va en su placa abajo del círculo
	if tecla then
		letrero = crear("TextLabel", { Name = "Letrero", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, 9), Size = UDim2.fromOffset(0, 26), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = NOCHE, BackgroundTransparency = 0.15, BorderSizePixel = 0, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = CREMA, Text = "" }, b)
		crear("UICorner", { CornerRadius = UDim.new(0, 7) }, letrero)
		crear("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, letrero)
		local placa = crear("TextLabel", { Name = "Tecla", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.9, 0.14), Size = UDim2.fromOffset(28, 28), BackgroundColor3 = CREMA, BorderSizePixel = 0, Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = NOCHE, Text = tecla, ZIndex = 4 }, b)
		crear("UICorner", { CornerRadius = UDim.new(0, 7) }, placa)
		if control then Mando.alCambiar(placa, function(si) placa.Visible = not si end) end
	end
	if control then Mando.icono(b, control, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.9, 0.14), Size = UDim2.fromOffset(38, 38) }) end

	local r, puesto, lista, hundido = {}, nil, true, false
	local function pintar()
		b.BackgroundTransparency = if hundido then 0.15 elseif lista then 0.4 else 0.65
		raya.Transparency = if hundido then 0 elseif lista then 0.2 else 0.65
		for _, q in dibujo:GetChildren() do q.BackgroundTransparency = if lista then 0 else 0.5 end
	end
	local function a(tam, segs, estilo)
		TweenService:Create(escala, TweenInfo.new(segs, estilo or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = tam * base }):Play()
	end
	local function dedo(i) return i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 end
	b.InputBegan:Connect(function(i) if dedo(i) and i.UserInputState == Enum.UserInputState.Begin then hundido = true pintar() a(0.93, 0.06) end end)
	b.InputEnded:Connect(function(i) if dedo(i) then hundido = false pintar() a(1, 0.18, Enum.EasingStyle.Back) end end)
	pintar()

	function r.pon(nombre, espera, otra)
		local cara = CARAS[nombre]
		if puesto ~= nombre then
			puesto = nombre
			base = if tecla then normal else cara and cara[3] or 1
			escala.Scale = base
			local punto = if lado > 85 then 60 elseif lado < 70 then 36 elseif base < 1 then 45 else 48 -- ya encogido queda en múltiplos de 12
			dibujo.Size = UDim2.fromOffset(punto, punto)
			dibujo:ClearAllChildren()
			if cara then Dibujitos.pintar(cara[1], dibujo) end
			palabra.Position = UDim2.fromScale(0.5, if cara then 0.78 else 0.5)
			palabra.Size = UDim2.fromScale(0.82, if cara then 0.2 else 0.6)
			pintar()
		end
		if letrero then
			letrero.Text = otra or (if nombre == "Morder" then "Atacar" else nombre)
			otra = nil
		end
		local dice = if cara or letrero then otra else otra or (if espera then "" else nombre)
		dibujo.Position = UDim2.fromScale(0.5, if dice and not espera then 0.42 else 0.5) -- con palabra abajo, el dibujo sube
		dibujo.Visible = not espera
		numero.Text = if espera then tostring(espera) else ""
		palabra.Text = dice or ""
	end
	function r.lista(si) -- apagado: todavía no se puede usar
		if si ~= lista then lista = si pintar() end
	end
	function r.brincar() -- ya se puede usar otra vez
		escala.Scale = 1.14 * base
		a(1, 0.3, Enum.EasingStyle.Back)
	end
	return r
end

-- el de saltar es de Roblox y sigue haciendo lo suyo: solo se le cambia la cara y se pone arriba de MORDER, un poco a la derecha
function Botones.saltar(jugador)
	local LADO, SITIO = UDim2.fromOffset(66, 66), UDim2.new(1, -83, 1, -186)
	local function vestir(b)
		if b.Name ~= "JumpButton" or not b:IsA("ImageButton") or b:FindFirstChild("Aro") then return end
		local function poner()
			if b.Size ~= LADO then b.Size = LADO end
			if b.Position ~= SITIO then b.Position = SITIO end
			if b.ImageTransparency ~= 1 then b.ImageTransparency = 1 end
		end
		poner()
		for _, p in { "Size", "Position", "ImageTransparency" } do b:GetPropertyChangedSignal(p):Connect(poner) end -- Roblox lo reacomoda al girar la pantalla
		crear("UICorner", { CornerRadius = UDim.new(1, 0) }, b)
		Botones.vestir(b).pon("Saltar")
	end
	local pantalla = jugador:WaitForChild("PlayerGui")
	pantalla.DescendantAdded:Connect(function(o) if o.Name == "JumpButton" then task.defer(vestir, o) end end)
	local ya = pantalla:FindFirstChild("JumpButton", true)
	if ya then vestir(ya) end
end

return Botones
