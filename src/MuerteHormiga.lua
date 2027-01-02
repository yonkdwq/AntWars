-- LocalScript en StarterPlayerScripts. Cliente ya gira el cuerpo al morir.
local Coleccion = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Config"))
local Sonidos = require(game:GetService("ReplicatedStorage"):WaitForChild("Sonidos"))
local yo = game:GetService("Players").LocalPlayer
local ultimoCercano = -math.huge
local conexiones = {}

-- crujido al morir y golpe al caer. Las grandes suenan más grave; la tuya se oye completa
local function sonar(raiz, propia, escala, bicho)
	local ahora = os.clock()
	if not propia then
		local camara = workspace.CurrentCamera
		if not camara or (camara.CFrame.Position - raiz.Position).Magnitude > 110 then return end
		if ahora - ultimoCercano < 0.08 then return end
		ultimoCercano = ahora
	end
	Sonidos.tocar("muerte", if propia then nil else raiz, 0.95 / math.sqrt(escala) + math.random() * 0.12)
	if bicho then return end -- cada bicho cae a su tiempo: su golpe lo toca Bichos
	task.delay(0.42, function()
		-- en el lugar y no en el cuerpo: "callar" le quita el volumen a los sonidos de Roblox que van en un modelo
		if raiz.Parent then Sonidos.tocar("caida", if propia then nil else raiz.Position, 0.9 / math.sqrt(escala)) end
	end)
end

local function caer(modelo)
	local tipo = modelo:GetAttribute("Tipo")
	if tipo == "reina" then return end
	local raiz = modelo:FindFirstChild("HumanoidRootPart")
	if not raiz or not modelo:IsDescendantOf(workspace) then return end
	local propia = modelo == yo.Character
	local camara = workspace.CurrentCamera
	if not propia and (not camara or (camara.CFrame.Position - raiz.Position).Magnitude > 180) then return end
	sonar(raiz, propia, modelo:GetAttribute("Escala") or 1, tipo == "bicho")

	-- Cliente controla Transform. Plegamos desde la articulación local sin mover la raíz.
	for _, motor in modelo:GetDescendants() do
		if tipo == "bicho" or not motor:IsA("Motor6D") or motor.Name ~= "Pata" then continue end
		local lado = motor:GetAttribute("Lado")
		local i = motor:GetAttribute("Indice")
		if not lado or not i then continue end
		local recoger = motor.C0 * CFrame.Angles(0, lado * (i - 2) * 0.43, -lado * 1.66)
		local paso = TweenInfo.new(0.43, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, false, 0.11 + 0.055 * (i - 1))
		TweenService:Create(motor, paso, { C0 = recoger }):Play()
	end

	-- El servidor borra el cuerpo a los Config.CUERPO segundos.
	task.delay(Config.CUERPO - 0.7, function()
		if not modelo.Parent then return end
		local hum = modelo:FindFirstChildOfClass("Humanoid")
		if not hum or hum.Health > 0 then return end
		local fundido = TweenInfo.new(0.54, Enum.EasingStyle.Sine, Enum.EasingDirection.In)
		for _, pieza in modelo:GetChildren() do
			if pieza:IsA("BasePart") and pieza:GetAttribute("Visual") then
				TweenService:Create(pieza, fundido, { Transparency = 1 }):Play()
			end
		end
	end)
end

-- Roblox le pone a cada personaje sus sonidos de fábrica (el "uuh" al morir, pasos de plástico): se callan
local function callar(x)
	if x:IsA("Sound") and x.SoundId:find("^rbxasset://") then
		x.SoundId, x.Volume = "", 0
	end
end

local function observar(modelo)
	if conexiones[modelo] then return end
	if not modelo:GetAttribute("Callada") then
		modelo:SetAttribute("Callada", true)
		modelo.DescendantAdded:Connect(callar)
		for _, x in modelo:GetDescendants() do
			callar(x)
		end
	end
	local hum = modelo:FindFirstChildOfClass("Humanoid") or modelo:WaitForChild("Humanoid", 5)
	if not hum or hum.Health <= 0 or conexiones[modelo] or not Coleccion:HasTag(modelo, "Hormiga") then return end
	conexiones[modelo] = hum.Died:Once(function()
		caer(modelo)
	end)
end

Coleccion:GetInstanceAddedSignal("Hormiga"):Connect(observar)
Coleccion:GetInstanceRemovedSignal("Hormiga"):Connect(function(modelo)
	local conexion = conexiones[modelo]
	if conexion then
		conexion:Disconnect()
		conexiones[modelo] = nil
	end
end)
for _, modelo in Coleccion:GetTagged("Hormiga") do task.spawn(observar, modelo) end
