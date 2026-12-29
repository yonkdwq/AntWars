-- Script en ServerScriptService. Cambia de mapa sin mover a nadie de servidor. Lo pide la votación del final (Servidor.lua) o
-- quien creó el juego (botón MAPA, SelectorMapa.lua).
-- El mapa se lee al arrancar y lo usan todos los scripts. Por eso el juego se reinicia por dentro: se borran los scripts y lo que
-- crearon, se ponen copias nuevas y arrancan con el otro mapa. CambioCliente.lua hace lo mismo en cada pantalla.
-- Si lo pide la votación, la gente pasa antes por el menú (Config.MENU): su colonia queda en ColoniaAntes y Equipo.lua sale otra vez.
-- Se conservan la gente, su colonia y su especie (atributos del jugador) y lo guardado (Progreso no se reinicia).
-- OJO: al borrar un script se detiene todo lo que él llamó, también dentro de los módulos. Lo que un ModuleScript arranca al
-- cargarse (Connect o task.spawn sueltos, fuera de sus funciones) NO se detiene nunca: hay que arrancarlo desde una función.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local SSS = game:GetService("ServerScriptService")
local Config = require(RS:WaitForChild("Config")) -- solo para la lista de mapas: Config.MAPA es el del arranque, el de ahora es el atributo Mapa
local BLANCO = Color3.new(1, 1, 1)

local QUEDAN = { CambioMapa = true, Medidor = true, Progreso = true } -- de ServerScriptService, lo que no se reinicia
local ATRIBUTOS = { Mapa = true, CambiandoMapa = true, Fase = true } -- de ReplicatedStorage, los que no se borran
local ESPERA = 60 -- segundos: si el mapa no queda listo en este tiempo, se avisa en la consola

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

local function borrar(donde, nombres)
	for _, n in nombres do
		local o = donde:FindFirstChild(n)
		if o then o:Destroy() end
	end
end

local function cambiar(mapa, nombre, menu)
	-- cada pantalla borra lo que no traiga esta etiqueta: es lo que crearon sus propios scripts
	for _, donde in { workspace, game:GetService("Lighting") } do
		for _, o in donde:GetChildren() do o:AddTag("DelServidor") end
	end
	RS:SetAttribute("CambiandoMapa", nombre) -- las pantallas se tapan y se detienen
	if RS:GetAttribute("Fase") ~= "fin" then RS:SetAttribute("Fase", "cambio") end

	-- primero se detiene todo; las copias arrancan hasta el final
	local modulos, scripts = {}, {}
	for _, o in SSS:GetChildren() do
		if QUEDAN[o.Name] or not o.Archivable or not o:IsA("LuaSourceContainer") then continue end -- los que mete Roblox no se pueden copiar
		table.insert(if o:IsA("ModuleScript") then modulos else scripts, { o:Clone(), SSS })
		o:Destroy()
	end
	task.wait(1) -- que a todas las pantallas les dé tiempo de taparse antes de quitar el mapa

	for _, o in RS:GetChildren() do
		if o:IsA("ModuleScript") or o.Name == "Especies" or o.Name == "Mapas" then
			table.insert(modulos, { o:Clone(), RS })
			o:Destroy()
		end
	end
	for _, j in Players:GetPlayers() do
		local cuerpo = j.Character
		j.Character = nil
		if cuerpo then cuerpo:Destroy() end
		borrar(j, { "leaderstats" })
	end
	borrar(RS, { "Remotos", "Figuras" })
	borrar(game:GetService("StarterPlayer"), { "StarterCharacter" })
	borrar(workspace, { "Vivos", "Comidas", "Migajas", "SombrasMigajas", "Mapa", "Mundo" })
	for n in RS:GetAttributes() do
		if not ATRIBUTOS[n] then RS:SetAttribute(n, nil) end
	end
	if menu then
		for _, j in Players:GetPlayers() do
			local c = j:GetAttribute("Colonia")
			if not c or j:GetAttribute("Pruebas") then continue end
			j:SetAttribute("ColoniaAntes", c)
			j:SetAttribute("Colonia", nil)
			RS:SetAttribute("ConMenu", true) -- Servidor lo lee al arrancar. Si no hay a quién enseñárselo, no hay menú
		end
	end
	task.wait()

	RS:SetAttribute("Mapa", mapa)
	for _, lista in { modulos, scripts } do
		for _, x in lista do x[1].Parent = x[2] end
	end
	local antes = os.clock()
	local function listo() return RS:GetAttribute("Fase") == "jugando" or RS:GetAttribute("Fase") == "espera" end
	while not listo() and os.clock() - antes < ESPERA do task.wait(0.1) end
	if not listo() then warn("CambioMapa: " .. mapa .. " no quedó listo en " .. ESPERA .. " segundos") end
	RS:SetAttribute("CambiandoMapa", nil) -- las pantallas arrancan otra vez
end

local cambiando = false
local function cambiarA(mapa, menu)
	if cambiando then return end
	local nombre
	for _, m in Config.MAPAS do if m[1] == mapa then nombre = m[2] end end
	if not nombre then return end
	cambiando = true
	local ok, e = xpcall(cambiar, function(m) return debug.traceback(tostring(m), 2) end, mapa, nombre, menu)
	if not ok then
		warn("CambioMapa: " .. tostring(e))
		RS:SetAttribute("CambiandoMapa", nil)
	end
	cambiando = false
end
local votado = Instance.new("BindableEvent")
votado.Name = "CambiarA"
votado.Event:Connect(function(m) task.defer(cambiarA, m, Config.MENU > 0) end) -- después: un script que se borra mientras está pidiendo esto no se detiene
votado.Parent = script

local function pedir(jugador, mapa)
	if not permiso[jugador] or cambiando or type(mapa) ~= "string" then return end
	if mapa == RS:GetAttribute("Mapa") then
		-- los avisos empiezan con "¡Te": son los únicos que también salen en la zona de pruebas
		RS.Remotos.Aviso:FireClient(jugador, "¡Te encuentras ya en ese mapa!", BLANCO)
		return
	end
	cambiarA(mapa)
end

-- Servidor crea los eventos otra vez en cada cambio
local function escuchar(remotos)
	if remotos.Name == "Remotos" then remotos:WaitForChild("CambiarMapa").OnServerEvent:Connect(pedir) end
end
RS.ChildAdded:Connect(escuchar)
if RS:FindFirstChild("Remotos") then escuchar(RS.Remotos) end
