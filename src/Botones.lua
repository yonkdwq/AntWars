-- ModuleScript en ReplicatedStorage. Cómo se ven y se sienten los botones redondos de celular: sombra de arriba abajo, aro grueso
-- y se hunden al tocarlos. Los usan Cliente (MORDER) y LabCliente (habilidades). Solo es adorno: qué hace cada botón va en su archivo.
local TweenService = game:GetService("TweenService")

local Botones = { CREMA = Color3.fromRGB(245, 236, 218), DORADO = Color3.fromRGB(255, 205, 110) }

-- b: el botón, ya redondo y con sus letras en un hijo (la sombra pintaría también las suyas). borde: su UIStroke, si ya trae. Regresa { borde, brincar() }
function Botones.vestir(b, borde)
	local sombra = Instance.new("UIGradient")
	sombra.Rotation = 90
	sombra.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(165, 150, 145))
	sombra.Parent = b
	borde = borde or Instance.new("UIStroke")
	borde.Color, borde.Thickness, borde.ApplyStrokeMode = Botones.DORADO, 4, Enum.ApplyStrokeMode.Border
	borde.Parent = b
	local escala = Instance.new("UIScale")
	escala.Parent = b
	local function a(tam, segs, estilo)
		TweenService:Create(escala, TweenInfo.new(segs, estilo or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = tam }):Play()
	end
	local function dedo(i) return i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 end
	b.InputBegan:Connect(function(i) if dedo(i) and i.UserInputState == Enum.UserInputState.Begin then a(0.9, 0.06) end end)
	b.InputEnded:Connect(function(i) if dedo(i) then a(1, 0.18, Enum.EasingStyle.Back) end end)
	return { borde = borde, brincar = function() -- ya se puede usar otra vez
		escala.Scale = 1.14
		a(1, 0.3, Enum.EasingStyle.Back)
	end }
end

return Botones
