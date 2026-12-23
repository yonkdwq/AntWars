-- LocalScript en StarterPlayerScripts. Cliente ya gira el cuerpo al morir.
local Coleccion = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Config"))
local yo = game:GetService("Players").LocalPlayer
local ultimoCercano = -math.huge
local conexiones = {}

local function sonar(raiz, propia)
	local ahora = os.clock()
	if not propia then
		local camara = workspace.CurrentCamera
		if not camara or (camara.CFrame.Position - raiz.Position).Magnitude > 42 then return end
		if ahora - ultimoCercano < 0.35 then return end
		ultimoCercano = ahora
	end

	-- crujido de caparazón, de ProSoundEffects
	local sonido = Instance.new("Sound")
	sonido.Name = "CaidaHormiga"
	sonido.SoundId = "rbxassetid://9113660777"
	sonido.Volume = if propia then 0.45 else 0.25
	sonido.PlaybackSpeed = 0.85
	sonido.RollOffMinDistance = 8
	sonido.RollOffMaxDistance = 42
	sonido.Parent = if propia then game:GetService("SoundService") else raiz
	Debris:AddItem(sonido, 2)
	sonido:Play()
end

local function caer(modelo)
	local tipo = modelo:GetAttribute("Tipo")
	if tipo ~= "jugador" and tipo ~= "bot" then return end
	local raiz = modelo:FindFirstChild("HumanoidRootPart")
	if not raiz or not modelo:IsDescendantOf(workspace) then return end
	local propia = modelo == yo.Character
	local camara = workspace.CurrentCamera
	if not propia and (not camara or (camara.CFrame.Position - raiz.Position).Magnitude > 180) then return end
	sonar(raiz, propia)

	-- Cliente controla Transform. Plegamos desde la articulación local sin mover la raíz.
	for _, motor in modelo:GetDescendants() do
		if not motor:IsA("Motor6D") or motor.Name ~= "Pata" then continue end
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
