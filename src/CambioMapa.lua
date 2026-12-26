-- Script en ServerScriptService. Cambia de mapa a petición de quien creó el juego (botón MAPA, SelectorMapa.lua).
-- El mapa se lee una sola vez al arrancar y lo usan todos los scripts, del servidor y de cada cliente. Por eso no
-- se cambia aquí mismo: se abre un servidor nuevo del mismo juego con ese mapa y se manda ahí a todos.
-- El clásico es el de los servidores normales, así que para regresar basta con volver a uno.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Teletransporte = game:GetService("TeleportService")
local Config = require(RS:WaitForChild("Config"))
local remotos = RS:WaitForChild("Remotos")
local Cambiar, Aviso = remotos:WaitForChild("CambiarMapa"), remotos:WaitForChild("Aviso")
local BLANCO, ROJO = Color3.new(1, 1, 1), Color3.fromRGB(255, 120, 100)

local function esCreador(j)
	if game:GetService("RunService"):IsStudio() then return true end
	if game.CreatorType == Enum.CreatorType.User then return j.UserId == game.CreatorId end
	local ok, rango = pcall(function() return j:GetRankInGroup(game.CreatorId) end)
	return ok and rango == 255
end
local permiso = {}
local function entrar(j)
	local si = esCreador(j)
	if not j.Parent then return end
	permiso[j] = si or nil
	j:SetAttribute("EligeMapa", si or nil) -- solo para enseñar el botón: aquí se vuelve a revisar con "permiso"
end
Players.PlayerAdded:Connect(entrar)
Players.PlayerRemoving:Connect(function(j) permiso[j] = nil end)
for _, j in Players:GetPlayers() do task.spawn(entrar, j) end

-- los avisos empiezan con "¡Te": son los únicos que también salen en la zona de pruebas
local cambiando = false
local intentos = {}

Cambiar.OnServerEvent:Connect(function(jugador, mapa)
	if not permiso[jugador] or cambiando or type(mapa) ~= "string" then return end
	local nombre
	for _, m in Config.MAPAS do if m[1] == mapa then nombre = m[2] end end
	if not nombre then return end
	if mapa == Config.MAPA then
		Aviso:FireClient(jugador, "¡Te encuentras ya en ese mapa!", BLANCO)
		return
	end
	cambiando = true
	table.clear(intentos)
	RS:SetAttribute("CambiandoMapa", nombre)
	local ok, e = pcall(function()
		local opciones = Instance.new("TeleportOptions")
		opciones:SetTeleportData({ mapa = mapa })
		if mapa == "clasico" then
			opciones.ForcePublicServer = true
		else
			local id = game:GetService("HttpService"):GenerateGUID(false)
			opciones.ReservedServerId = id
			-- el servidor nuevo lo lee en Config. Si falla no importa: también va con cada persona
			local guardado, falla = pcall(function() game:GetService("MemoryStoreService"):GetHashMap("MapaDelServidor"):SetAsync(id, mapa, 86400) end)
			if not guardado then warn("CambioMapa: " .. tostring(falla)) end
		end
		Teletransporte:TeleportAsync(game.PlaceId, Players:GetPlayers(), opciones)
	end)
	if not ok then
		warn("CambioMapa: " .. tostring(e))
		Aviso:FireClient(jugador, "¡Te quedas en este mapa! No se pudo cambiar, intenta otra vez", ROJO)
	else
		task.wait(30) -- quien siga aquí es porque su viaje falló; ya se puede volver a pedir
	end
	RS:SetAttribute("CambiandoMapa", nil)
	cambiando = false
end)

-- a quien no le salió el viaje se le vuelve a intentar, al mismo servidor que a los demás
Teletransporte.TeleportInitFailed:Connect(function(jugador, resultado, mensaje, lugar, opciones)
	warn("CambioMapa: " .. tostring(resultado) .. " " .. tostring(mensaje))
	intentos[jugador] = (intentos[jugador] or 0) + 1
	if intentos[jugador] > 3 then
		Aviso:FireClient(jugador, "¡Te quedas en este mapa! No se pudo cambiar", ROJO)
		return
	end
	task.wait(2 * intentos[jugador])
	if jugador.Parent then pcall(function() Teletransporte:TeleportAsync(lugar, { jugador }, opciones) end) end
end)
