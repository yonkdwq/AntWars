-- LocalScript en StarterPlayerScripts. El contorno blanco sigue a cargo de Cliente.
local Coleccion = game:GetService("CollectionService")
local yo = game:GetService("Players").LocalPlayer
local marcas = {}

local function crearPunto(raiz)
	local gui = Instance.new("BillboardGui")
	gui.Name = "PuntoAliado"
	gui.Adornee = raiz
	gui.AlwaysOnTop = true
	gui.LightInfluence = 0
	gui.Size = UDim2.fromOffset(12, 32)

	-- Seis píxeles, un borde tenue y un espacio sobre la barra de vida.
	local punto = Instance.new("Frame")
	punto.Name = "Punto"
	punto.Position = UDim2.fromOffset(3, 2)
	punto.Size = UDim2.fromOffset(6, 6)
	punto.BackgroundColor3 = Color3.fromRGB(255, 219, 106)
	punto.BorderSizePixel = 0
	local redondo = Instance.new("UICorner")
	redondo.CornerRadius = UDim.new(1, 0)
	redondo.Parent = punto
	local borde = Instance.new("UIStroke")
	borde.Color = Color3.fromRGB(54, 39, 18)
	borde.Transparency = 0.25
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
		if tipo ~= "jugador" and tipo ~= "bot" then continue end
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
