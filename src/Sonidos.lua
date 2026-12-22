-- ModuleScript en ReplicatedStorage. El cliente llama a Sonidos.tocar.
local Debris = game:GetService("Debris")
local SoundService = game:GetService("SoundService")
local azar = Random.new()
local MAX_POR_EFECTO = 4

-- Origen de cada archivo: content-sounds.zip del cliente oficial de Roblox.
-- Las últimas tres señales usan el mismo timbre con distintas alturas.
-- PINZAS: "Crab Claw Smaller Snaps Plasticky (SFX)" de ProSoundEffects, biblioteca de audio de Roblox.
-- Solo esta: las otras tres de la serie traen varios chasquidos y sonaban a muchas mordidas.
local PINZAS = { 9113957831 }
local efectos = {
	morder = { ids = PINZAS, volumen = 0.35, tono = 1 },
	morderOtra = { ids = PINZAS, volumen = 0.15, tono = 0.9 }, -- las demás hormigas, más bajito
	golpe = { archivo = "action_jump_land.mp3", volumen = 1, tono = 0.78 },
	cavar = { archivo = "action_get_up.mp3", volumen = 0.8, tono = 1.6 },
	romper = { archivo = "impact_explosion_03.mp3", volumen = 0.075, tono = 2.6 },
	poner = { archivo = "action_jump_land.mp3", volumen = 0.75, tono = 1.36 },
	evolucionar = { archivo = "volume_slider.ogg", volumen = 0.4, tono = 1.5 },
	alerta = { archivo = "volume_slider.ogg", volumen = 0.5, tono = 0.76 },
	victoria = { archivo = "volume_slider.ogg", volumen = 0.55, tono = 1 },
}

local Sonidos = {}
local activos = {}

-- Sin destino se oye en todo el cliente. Para audio 3D se acepta una
-- BasePart, un Attachment o la posición Vector3 de un cubo ya destruido.
function Sonidos.tocar(nombre, donde)
	local efecto = efectos[nombre]
	if not efecto then return end

	local punto
	if typeof(donde) == "Vector3" then
		punto = Instance.new("Attachment")
		punto.Parent = workspace.Terrain
		punto.WorldPosition = donde
		donde = punto
	elseif donde ~= nil and (typeof(donde) ~= "Instance" or not (donde:IsA("BasePart") or donde:IsA("Attachment"))) then
		return
	end

	local sonido = Instance.new("Sound")
	sonido.Name = nombre
	sonido.SoundId = if efecto.ids then "rbxassetid://" .. efecto.ids[azar:NextInteger(1, #efecto.ids)] else "rbxasset://sounds/" .. efecto.archivo
	sonido.Volume = efecto.volumen
	sonido.PlaybackSpeed = efecto.tono * azar:NextNumber(0.96, 1.04)
	sonido.RollOffMinDistance = 15
	sonido.RollOffMaxDistance = 120
	sonido.Parent = donde or SoundService

	-- Solo destruimos objetos propios. Una ráfaga de mordidas no corta una alerta.
	local objeto = punto or sonido
	local lista = activos[nombre] or {}
	activos[nombre] = lista
	if #lista >= MAX_POR_EFECTO then
		table.remove(lista, 1):Destroy()
	end
	table.insert(lista, objeto)
	objeto.Destroying:Once(function()
		local i = table.find(lista, objeto)
		if i then table.remove(lista, i) end
	end)
	sonido.Ended:Once(function() objeto:Destroy() end)
	Debris:AddItem(objeto, 5) -- Respaldo si el audio no carga o no emite Ended.
	sonido:Play()
end

-- cargar las pinzas al entrar, para que la primera mordida ya suene
task.spawn(function()
	local lista = {}
	for _, id in PINZAS do
		local s = Instance.new("Sound")
		s.SoundId = "rbxassetid://" .. id
		table.insert(lista, s)
	end
	pcall(function() game:GetService("ContentProvider"):PreloadAsync(lista) end)
end)

return Sonidos
