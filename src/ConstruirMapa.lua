-- Se corre en modo Edit: deja una vista previa del mundo y la iluminación.
-- Al dar Play, el servidor lo vuelve a construir.
workspace.Terrain:Clear()
for _, n in { "Baseplate", "SpawnLocation" } do
	local v = workspace:FindFirstChild(n)
	if v then v:Destroy() end
end
pcall(function() workspace.StreamingEnabled = false end)

local L = game.Lighting
L.ClockTime = 14.5
L.Brightness = 2.5
L.Ambient = Color3.fromRGB(150, 140, 130)
L.OutdoorAmbient = Color3.fromRGB(150, 152, 145)
L.ShadowSoftness = 0.4
local aire = L:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere", L)
aire.Density, aire.Offset, aire.Haze, aire.Glare = 0.28, 0.1, 1.4, 0.2
aire.Color, aire.Decay = Color3.fromRGB(205, 220, 225), Color3.fromRGB(150, 170, 150)
local dof = L:FindFirstChildOfClass("DepthOfFieldEffect")
if dof then dof.Enabled = false end
game.StarterPlayer.CameraMaxZoomDistance = 60
game.StarterPlayer.CameraMinZoomDistance = 8
game.Players.CharacterAutoLoads = false

local n = require(game.ServerScriptService.Mundo:Clone()).construir()
return "mundo listo; cubos visibles=" .. n .. " streaming=" .. tostring(workspace.StreamingEnabled)
