-- ModuleScript en ReplicatedStorage. Los botones redondos de celular: un dibujo claro, una palabra corta, aro dorado, y se hunden al tocarlos.
-- Los usan Cliente (MORDER) y LabCliente (habilidades). Solo es la cara: qué hace cada botón va en su archivo.
local RS = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Dibujitos = require(RS:WaitForChild("Dibujitos"))

local CREMA, DORADO = Color3.fromRGB(245, 236, 218), Color3.fromRGB(255, 205, 110)
-- nombre de la habilidad = { dibujo, qué hace en una palabra, tamaño si va más chica }. La que no esté aquí sale con su nombre completo y sin dibujo
local CARAS = {
	["Morder"] = { "pinzas", "MORDER" },
	["Piquete ardiente"] = { "ardor", "PICAR" },
	["Cabeza ariete"] = { "ariete", "EMBESTIR" },
	["¡Kabum!"] = { "bomba", "EXPLOTAR" },
	["Sombrilla"] = { "hojazo", "HOJAZO" },
	["Huerto de hongo"] = { "hongo", "CURAR" },
	["Lazo de seda"] = { "enredada", "SEDA" },
	["Tiro de bala"] = { "proyectil", "CARGAR" },
	["Rueda de púas"] = { "puas", "RODAR" },
	["Muro vivo"] = { "plato", "TAPAR" },
	["Sacrificio"] = { "escudo", "SACRIFICIO", 0.8 },
	["Quijada resorte"] = { "pinzas", "BRINCO" },
	["Gota dorada"] = { "miel", "MIEL" },
	["¡Al hombro!"] = { "alzar", "ALZAR" },
	["¡A la caza!"] = { "marcada", "MARCAR" },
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

-- b: el botón, ya redondo y sin letras. borde: su UIStroke, si ya trae.
-- Regresa { borde, pon(nombre, numero, palabra), brincar() }. Con numero (la espera) se quita el dibujo; palabra cambia la de siempre
function Botones.vestir(b, borde)
	local lado = b.Size.X.Offset
	borde = borde or Instance.new("UIStroke")
	borde.Color, borde.Thickness, borde.ApplyStrokeMode, borde.Parent = DORADO, 3, Enum.ApplyStrokeMode.Border, b
	local escala, base = crear("UIScale", {}, b), 1
	local dibujo = crear("Frame", { Name = "Dibujo", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.11) }, b)
	local letras = { BackgroundTransparency = 1, Text = "", Font = Enum.Font.GothamBold, TextColor3 = CREMA, TextStrokeTransparency = 0.5, AnchorPoint = Vector2.new(0.5, 0), ZIndex = 3 }
	local palabra, numero = crear("TextLabel", letras, b), crear("TextLabel", letras, b)
	palabra.Name, palabra.TextScaled, palabra.TextWrapped = "Palabra", true, true
	local tope = crear("UITextSizeConstraint", {}, palabra)
	numero.Name, numero.TextSize, numero.Position, numero.Size = "Numero", 30, UDim2.fromScale(0.5, 0.12), UDim2.new(1, 0, 0, 36)

	local function a(tam, segs, estilo)
		TweenService:Create(escala, TweenInfo.new(segs, estilo or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = tam * base }):Play()
	end
	local function dedo(i) return i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 end
	b.InputBegan:Connect(function(i) if dedo(i) and i.UserInputState == Enum.UserInputState.Begin then a(0.9, 0.06) end end)
	b.InputEnded:Connect(function(i) if dedo(i) then a(1, 0.18, Enum.EasingStyle.Back) end end)

	local r, puesto = { borde = borde }, nil
	function r.pon(nombre, espera, otra)
		local cara = CARAS[nombre]
		if puesto ~= nombre then
			puesto = nombre
			base = cara and cara[3] or 1
			escala.Scale = base
			local punto = if lado > 85 then 48 elseif base < 1 then 30 else 36 -- ya encogido queda en múltiplos de 12
			dibujo.Size = UDim2.fromOffset(punto, punto)
			dibujo:ClearAllChildren()
			if cara then Dibujitos.pintar(cara[1], dibujo) end
			palabra.Position = UDim2.fromScale(0.5, if cara then 0.64 else 0.2)
			palabra.Size = UDim2.new(if base < 1 then 1.1 else 0.82, 0, if cara then 0.2 else 0.6, 0)
			tope.MaxTextSize = if not cara then 12 elseif lado > 85 then 16 else 13
		end
		dibujo.Visible = not espera
		numero.Text = if espera then tostring(espera) else ""
		palabra.Text = if espera and not cara then "" else otra or (if cara then cara[2] else nombre)
	end
	function r.brincar() -- ya se puede usar otra vez
		escala.Scale = 1.14 * base
		a(1, 0.3, Enum.EasingStyle.Back)
	end
	return r
end

return Botones
