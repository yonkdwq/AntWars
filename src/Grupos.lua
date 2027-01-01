-- ModuleScript de ServerScriptService. Grupos de amigos: invitar, aceptar, salirse, y que quien se une a un amigo caiga solo en su grupo.
-- Todo queda en atributos de cada persona (están explicados en Equipos.lua), que no se borran al cambiar de mapa: por eso un grupo
-- sigue junto en la partida que viene. Nada se arranca al cargarse: CambioMapa borra a Servidor y con eso se detiene lo de aquí.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local Config = require(RS:WaitForChild("Config"))
local Equipos = require(RS:WaitForChild("Equipos"))
local Grupos = {}

local CABEN = Config.HORMIGAS_POR_COLONIA -- personas en un grupo: lo que mide un equipo
local OTRA_VEZ = 10 -- segundos para volver a invitar a la misma persona. Amigos.lua deja el botón apagado ese rato
local SUYOS = { "Grupo", "GrupoOrden", "GrupoEquipo" }

local invitadas = setmetatable({}, { __mode = "k" }) -- [quien invita][UserId] = cuándo fue la última vez
local saliendo = setmetatable({}, { __mode = "k" }) -- quien se está yendo del juego todavía sale en la lista de Roblox
local function aqui(id)
	local j = type(id) == "number" and id == id and Players:GetPlayerByUserId(id)
	return if j and not saliendo[j] and not j:GetAttribute("Pruebas") then j else nil
end
local function amigas(a, b)
	if RunService:IsStudio() then return true end -- en Studio las personas de prueba no tienen amigos
	for n = 1, 3 do -- le pregunta a Roblox y a veces falla
		local ok, si = pcall(function() return a:IsFriendsWithAsync(b.UserId) end)
		if ok then return si end
		if n < 3 then task.wait(n) end
	end
	return false
end

local function sacar(j)
	for _, n in SUYOS do j:SetAttribute(n, nil) end
end
-- deja todo en orden: nadie se queda en un grupo de una persona, ni con la invitación de alguien que ya no está o que ya es de su grupo
function Grupos.revisar()
	local cuantas = {}
	for _, j in Players:GetPlayers() do
		if j:GetAttribute("Pruebas") or saliendo[j] then sacar(j) j:SetAttribute("InvitaDe", nil) end
		local g = j:GetAttribute("Grupo")
		if g then cuantas[g] = (cuantas[g] or 0) + 1 end
	end
	for _, j in Players:GetPlayers() do
		local g, id = j:GetAttribute("Grupo"), j:GetAttribute("InvitaDe")
		if g and cuantas[g] < 2 then sacar(j) end
		if id and (not aqui(id) or j:GetAttribute("Grupo")) then j:SetAttribute("InvitaDe", nil) end
	end
end

-- mete a "j" al grupo de "de". Si "de" no tenía, se hace uno y lo lidera. Regresa si se pudo
local function juntar(de, j)
	if de == j or saliendo[de] or saliendo[j] or not de.Parent or not j.Parent or de:GetAttribute("Pruebas") or j:GetAttribute("Pruebas") or j:GetAttribute("Grupo") then return false end
	local g = Equipos.grupo(de)
	if #g >= CABEN then return false end
	if not de:GetAttribute("Grupo") then
		de:SetAttribute("GrupoOrden", 1)
		de:SetAttribute("GrupoEquipo", nil)
		de:SetAttribute("Grupo", HttpService:GenerateGUID(false))
	end
	-- el orden va antes que el grupo: así ninguna pantalla la ve, ni un instante, al frente de un grupo ajeno
	j:SetAttribute("GrupoOrden", (g[#g]:GetAttribute("GrupoOrden") or 0) + 1)
	j:SetAttribute("GrupoEquipo", nil)
	j:SetAttribute("Grupo", de:GetAttribute("Grupo"))
	Grupos.revisar()
	return true
end

-- quien entra siguiendo a alguien, o porque alguien la invitó, queda en su grupo si son amigos de Roblox. Se revisa una vez por
-- visita: si se sale del grupo, el cambio de mapa no la regresa
local function llega(j)
	if j:GetAttribute("GrupoVisto") then return end
	j:SetAttribute("GrupoVisto", true)
	local de = aqui(j.FollowUserId)
	if not de then
		local ok, datos = pcall(function() return j:GetJoinData() end)
		de = ok and type(datos) == "table" and aqui(datos.ReferredByPlayerId) or nil
	end
	if de and de ~= j and amigas(j, de) then juntar(de, j) end
end

local pedidos, Aviso = {}, nil
function pedidos.invitar(de, id)
	local j = aqui(id)
	if not j or j == de or j:GetAttribute("Grupo") or #Equipos.grupo(de) >= CABEN then return end
	local suyas = invitadas[de] or {}
	invitadas[de] = suyas
	if os.clock() - (suyas[id] or -math.huge) < OTRA_VEZ or j:GetAttribute("InvitaDe") == de.UserId then return end
	suyas[id] = os.clock()
	if not amigas(de, j) then return end
	if aqui(id) ~= j or j:GetAttribute("Grupo") or not de.Parent or saliendo[de] or de:GetAttribute("Pruebas") then return end -- pasó algo mientras Roblox contestaba
	if de:GetAttribute("InvitaDe") == id and juntar(j, de) then return end -- se invitaron las dos: ya están de acuerdo
	j:SetAttribute("InvitaDe", de.UserId) -- una a la vez: la más nueva
	if j:GetAttribute("Colonia") then -- está jugando: un aviso de texto. El botón para aceptar sale al morir o en el menú (Amigos.lua)
		Aviso:FireClient(j, de.DisplayName .. " te invita a su grupo. Acepta al morir o antes de la próxima partida", Color3.fromRGB(150, 255, 140))
	end
end
-- "id" es la invitación que vio en su pantalla: si llegó otra mientras tocaba, no la mete con alguien que no escogió
function pedidos.aceptar(j, id)
	if id ~= j:GetAttribute("InvitaDe") then return end
	local de = aqui(id)
	j:SetAttribute("InvitaDe", nil)
	if de then juntar(de, j) end
end
function pedidos.no(j, id)
	if id == j:GetAttribute("InvitaDe") then j:SetAttribute("InvitaDe", nil) end
end
function pedidos.salir(j) Grupos.salir(j) end
-- solo quien lidera, y solo mientras nadie del grupo haya entrado a jugar
function pedidos.equipo(j, c)
	if c ~= 1 and c ~= 2 then return end
	local g = Equipos.grupo(j)
	if #g < 2 or g[1] ~= j or Equipos.cerrado(j) or not Equipos.cabe(j, c) then return end
	for _, otra in g do otra:SetAttribute("GrupoEquipo", c) end -- en todas: si quien lidera se va, no se pierde
end

function Grupos.salir(j)
	sacar(j)
	Grupos.revisar()
end
-- ya entró a jugar: desde aquí manda su Colonia
function Grupos.entro(j)
	for _, otra in Equipos.grupo(j) do otra:SetAttribute("GrupoEquipo", nil) end
end
-- amigos que se aceptaron jugando en equipos contrarios: al empezar otra partida se pasan con quien lidera. Con menú no hace falta
-- (ahí nadie tiene Colonia y cada quien entra con su grupo). alMover(persona, equipo) le busca especie si la suya ya se llenó allá
function Grupos.reunir(alMover)
	for _, j in Players:GetPlayers() do
		local suya, c = j:GetAttribute("Colonia"), Equipos.cerrado(j)
		if not suya or j:GetAttribute("Pruebas") or suya == c then continue end
		j:SetAttribute("Colonia", c)
		alMover(j, c)
	end
end

function Grupos.iniciar(remoto, aviso)
	Aviso = aviso
	remoto.OnServerEvent:Connect(function(j, que, dato)
		local f = type(que) == "string" and pedidos[que]
		if f and not saliendo[j] and not j:GetAttribute("Pruebas") then f(j, dato) end
	end)
	Players.PlayerRemoving:Connect(function(j)
		saliendo[j] = true
		Grupos.revisar()
	end)
	Players.PlayerAdded:Connect(llega)
	for _, j in Players:GetPlayers() do task.spawn(llega, j) end
	Grupos.revisar() -- alguien pudo irse mientras cambiaba el mapa
end

return Grupos
