-- LocalScript en StarterPlayerScripts. La parte de cada pantalla al cambiar de mapa (CambioMapa.lua): la tapa, borra los scripts y
-- lo que crearon, y cuando el mapa nuevo está listo los arranca otra vez, como si la persona acabara de entrar.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local ORIGINALES = game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts")
local yo = Players.LocalPlayer
local pantallas, scripts = yo:WaitForChild("PlayerGui"), yo:WaitForChild("PlayerScripts")
local QUEDAN = { CambioCliente = true, MedidorCliente = true } -- no se reinician
local DE_ROBLOX = { TouchGui = true, Chat = true, BubbleChat = true, Freecam = true, ProximityPrompts = true } -- pantallas que pone Roblox, no el juego

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder, gui.ScreenInsets, gui.Enabled = "CambioCliente", false, 100, Enum.ScreenInsets.None, false
local fondo = Instance.new("Frame")
fondo.Size, fondo.BackgroundColor3, fondo.BorderSizePixel, fondo.Active = UDim2.fromScale(1, 1), Color3.fromRGB(28, 23, 20), 0, true
fondo.Parent = gui
local letrero = Instance.new("TextLabel")
letrero.AnchorPoint, letrero.Position, letrero.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.new(0.8, 0, 0, 64)
letrero.BackgroundTransparency, letrero.Font, letrero.TextSize, letrero.TextWrapped, letrero.TextColor3 = 1, Enum.Font.GothamBold, 24, true, Color3.new(1, 1, 1)
letrero.Parent = fondo
gui.Parent = pantallas

local function nuestros()
	local r = {}
	for _, s in ORIGINALES:GetChildren() do
		if not QUEDAN[s.Name] and s.Archivable then table.insert(r, s) end -- los que mete Roblox no se pueden copiar
	end
	return r
end

local function desmontar()
	for _, s in nuestros() do
		local v = scripts:FindFirstChild(s.Name)
		if v then v:Destroy() end
	end
	for _, o in pantallas:GetChildren() do
		if o == gui then continue end
		if not DE_ROBLOX[o.Name] then
			o:Destroy()
		elseif o:GetAttribute("Tapada") then -- la escondió Final
			o.Enabled = true
			o:SetAttribute("Tapada", nil)
		end
	end
	local saltar = pantallas:FindFirstChild("JumpButton", true)
	if saltar then saltar:ClearAllChildren() end -- el disfraz que le puso Botones
	for _, donde in { workspace, Lighting } do
		for _, o in donde:GetChildren() do
			if not o:HasTag("DelServidor") and not o:IsA("Terrain") and not o:IsA("Camera") and not Players:GetPlayerFromCharacter(o) then o:Destroy() end
		end
	end
	for _, n in { "Viento", "Rugido", "Velo", "Afuera" } do Lighting:SetAttribute(n, nil) end -- la tormenta y el río
	game:GetService("SoundService"):ClearAllChildren()
	workspace.CurrentCamera.CameraType, workspace.CurrentCamera.FieldOfView = Enum.CameraType.Custom, 70
end

local function montar()
	for _, s in nuestros() do s:Clone().Parent = scripts end
	-- destapar cuando ya haya hormiga; quien no ha elegido va directo a la pantalla de inicio
	local antes = os.clock()
	while yo:GetAttribute("Colonia") and not (yo.Character and yo.Character:FindFirstChild("HumanoidRootPart")) and os.clock() - antes < 8 do task.wait() end
	task.wait(0.5)
end

local cambio = RS:GetAttributeChangedSignal("CambiandoMapa")
while true do
	while not RS:GetAttribute("CambiandoMapa") do cambio:Wait() end
	letrero.Text = "Cambiando a: " .. RS:GetAttribute("CambiandoMapa")
	gui.Enabled = true
	local ok, e = pcall(desmontar)
	if not ok then warn("CambioCliente: " .. tostring(e)) end
	while RS:GetAttribute("CambiandoMapa") do cambio:Wait() end
	montar()
	gui.Enabled = false
end
