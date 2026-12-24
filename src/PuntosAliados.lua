-- LocalScript en StarterPlayerScripts. Punto azul sobre cada aliada; barras, nombres y contornos los pone Cliente.
local Coleccion = game:GetService("CollectionService")
local yo = game:GetService("Players").LocalPlayer
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Config"))
local marcas = {}

local function crearPunto(raiz)
	local gui = Instance.new("BillboardGui")
	gui.Name = "PuntoAliado"
	gui.Adornee = raiz
	gui.AlwaysOnTop = true
	gui.LightInfluence = 0
	gui.Size = UDim2.fromOffset(18, 42)

	-- Diez píxeles, un borde blanco y un espacio sobre la barra de vida.
	local punto = Instance.new("Frame")
	punto.Name = "Punto"
	punto.Position = UDim2.fromOffset(4, 3)
	punto.Size = UDim2.fromOffset(10, 10)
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
	for _, m in Coleccion:GetTagged("Hormiga") do
		local tipo = m:GetAttribute("Tipo")
		if not colonia or colonia == 0 or m == yo.Character or m:GetAttribute("Colonia") ~= colonia then continue end
		if (tipo ~= "jugador" and tipo ~= "bot" and tipo ~= "maniqui") or m:GetAttribute("SinMarca") then continue end
		if not m:IsDescendantOf(workspace) then continue end
		local raiz = m:FindFirstChild("HumanoidRootPart")
		local hum = m:FindFirstChildOfClass("Humanoid")
		if not raiz or not hum or hum.Health <= 0 then continue end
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
