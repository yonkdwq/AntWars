-- Se corre en modo Edit: deja una vista previa del mundo y la iluminación.
-- Al dar Play, el servidor lo vuelve a construir.
workspace.Terrain:Clear()
for _, n in { "Baseplate", "SpawnLocation" } do
	local v = workspace:FindFirstChild(n)
	if v then v:Destroy() end
end
pcall(function() workspace.StreamingEnabled = false end)

local L = game.Lighting
-- tarde polvorienta, de campo de batalla. El nido enemigo se debe seguir viendo desde el tuyo
L.ClockTime = 17
L.Brightness = 2.2
L.Ambient = Color3.fromRGB(138, 122, 110)
L.OutdoorAmbient = Color3.fromRGB(138, 128, 118)L.ShadowSoftness = 0.4
-- niebla: el nido enemigo apenas se distingue y el fondo se pierde (0.42 lo dejaba ver todo; 0.56 tapa el nido)
local aire = L:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere", L)
aire.Density, aire.Offset, aire.Haze, aire.Glare = 0.5, 0.05, 2.6, 0.3
aire.Color, aire.Decay = Color3.fromRGB(206, 178, 142), Color3.fromRGB(132, 92, 66)
local tinte = L:FindFirstChild("Guerra") or Instance.new("ColorCorrectionEffect")
tinte.Name = "Guerra"
tinte.Saturation, tinte.Contrast, tinte.TintColor = -0.18, 0.1, Color3.fromRGB(255, 243, 228)
tinte.Parent = L
local dof = L:FindFirstChildOfClass("DepthOfFieldEffect")
if dof then dof.Enabled = false end
game.StarterPlayer.CameraMaxZoomDistance = 60
game.StarterPlayer.CameraMinZoomDistance = 8
game.Players.CharacterAutoLoads = false

local n = require(game.ServerScriptService.Mundo:Clone()).construir()
-- en la vista previa también se ven los adornos de los nidos y las crías
for _, nombre in { "Nidos", "Crias" } do
	local guion = game.ServerScriptService:FindFirstChild(nombre)
	if guion then
		local m = Instance.new("ModuleScript")
		m.Source = guion.Source:gsub("workspace%.ChildAdded:Connect%b()", "") .. "\nreturn true"
		require(m)
	end
end
require(game.ServerScriptService.Tierra:Clone()).armar()
return "mundo listo; cubos visibles=" .. n .. " streaming=" .. tostring(workspace.StreamingEnabled)
