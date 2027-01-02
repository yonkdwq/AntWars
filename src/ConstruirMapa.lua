-- Se corre en modo Edit: deja una vista previa del mundo y la iluminación.
-- Al dar Play, el servidor lo vuelve a construir.
workspace.Terrain:Clear()
for _, n in { "Baseplate", "SpawnLocation" } do
	local v = workspace:FindFirstChild(n)
	if v then v:Destroy() end
end
pcall(function() workspace.StreamingEnabled = false end)

local L = game.Lighting
-- luz de día para la vista previa; en el juego la mueve Cielo.lua con los mismos números
local C = require(game.ReplicatedStorage.Config:Clone()).CIELO
local D = C.deDia
L.ClockTime, L.Brightness, L.Ambient, L.OutdoorAmbient, L.ShadowSoftness = D.hora, D.sol, D.sombra, D.afuera, 0.65
local aire = L:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere", L)
aire.Density, aire.Offset, aire.Haze, aire.Glare, aire.Color, aire.Decay = D.niebla, 0, D.bruma, 0, D.aire, D.fondo
local tinte = L:FindFirstChild("Guerra") or Instance.new("ColorCorrectionEffect")
tinte.Name = "Guerra"
tinte.Saturation, tinte.Contrast, tinte.TintColor = C.color, C.contraste, D.tinte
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
