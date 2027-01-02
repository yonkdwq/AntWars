-- LocalScript en StarterPlayerScripts. Punto azul sobre las aliadas que están lejos: de cerca estorbaba en las peleas; barras, nombres y contornos los pone Cliente.
local Coleccion = game:GetService("CollectionService")
local yo = game:GetService("Players").LocalPlayer
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Config"))
local Cine = require(game:GetService("ReplicatedStorage"):WaitForChild("CineReina"))
local Lighting = game:GetService("Lighting")
local marcas = {}
local APARECE, DESAPARECE = 75, 65 -- studs desde tu cámara; la diferencia evita que parpadee en la orilla

local function crearPunto(raiz)
	local gui = Instance.new("BillboardGui")
	gui.Name = "PuntoAliado"
	gui.Adornee = raiz
	gui.AlwaysOnTop = true
	gui.LightInfluence = 0
	gui.Size = UDim2.fromOffset(18, 42)

	-- Ocho píxeles, un borde blanco y un espacio sobre la barra de vida.
	local punto = Instance.new("Frame")
	punto.Name = "Punto"
	punto.Position = UDim2.fromOffset(5, 5)
	punto.Size = UDim2.fromOffset(8, 8)
	punto.BackgroundColor3 = Config.MARCAS.aliada
	punto.BorderSizePixel = 0
	local redondo = Instance.new("UICorner")
	redondo.CornerRadius = UDim.new(1, 0)
	redondo.Parent = punto
	local borde = Instance.new("UIStroke")
	borde.Color = Color3.new(1, 1, 1)
	borde.Transparency = 0.15
	borde.Thickness = 1
	borde.Parent = punto
	punto.Parent = gui
	gui.Parent = raiz
	return gui
end

local function actualizar()
	local colonia = yo:GetAttribute("Colonia")
	local visibles = {}
	local camara = workspace.CurrentCamera.CFrame.Position
	for _, m in Coleccion:GetTagged("Hormiga") do
		local tipo = m:GetAttribute("Tipo")
		if Cine.activa or not colonia or colonia == 0 or m == yo.Character or m:GetAttribute("Colonia") ~= colonia then continue end
		if (tipo ~= "jugador" and tipo ~= "bot" and tipo ~= "maniqui") or m:GetAttribute("SinMarca") or m.Name == "Cria" then continue end
		if not m:IsDescendantOf(workspace) then continue end
		local raiz = m:FindFirstChild("HumanoidRootPart")
		local hum = m:FindFirstChildOfClass("Humanoid")
		if not raiz or not hum or hum.Health <= 0 then continue end
		if (Lighting:GetAttribute("Velo") or 0) > Config.EVENTOS.arena.sinMarcas then continue end -- en la tormenta de arena no hay marcas
		if (raiz.Position - camara).Magnitude < (if marcas[raiz] then DESAPARECE else APARECE) then continue end
		local gui = marcas[raiz]
		if not gui or not gui.Parent then gui = crearPunto(raiz) end
		local altura = 2 * (m:GetAttribute("Escala") or 1) + 1
		if gui.StudsOffsetWorldSpace.Y ~= altura then
			gui.StudsOffsetWorldSpace = Vector3.new(0, altura, 0)
		end
		visibles[raiz] = gui
	end
	for raiz, gui in marcas do
		if not visibles[raiz] then gui:Destroy() end
	end
	marcas = visibles
end

-- El BillboardGui sigue a la hormiga por sí solo. Revisar únicamente altas y cambios.
yo:GetAttributeChangedSignal("Colonia"):Connect(actualizar)
while true do
	actualizar()
	task.wait(0.25)
end
