-- ModuleScript de ReplicatedStorage. Quién está con quién: los grupos de amigos, cuánta gente hay en cada equipo y a cuál entra
-- cada quien. Solo lee atributos de las personas (los pone el servidor: Grupos.lua y Servidor.lua), así que las pantallas y el
-- servidor siempre sacan la misma cuenta.
-- Atributos: Colonia (ya juega en ese equipo), ColoniaAntes (en el que jugó la partida pasada), Grupo (cuál), GrupoOrden (en qué
-- orden entró: la primera que siga aquí es quien lidera), GrupoEquipo (el que escogió quien lidera), InvitaDe (quién la invita).
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS:WaitForChild("Config"))
local Equipos = {}

-- las personas de su grupo, empezando por quien lidera. Sin grupo, solo ella
function Equipos.grupo(j)
	local id = j:GetAttribute("Grupo")
	if not id then return { j } end
	local r = {}
	for _, otra in Players:GetPlayers() do
		if otra == j or (otra:GetAttribute("Grupo") == id and not otra:GetAttribute("Pruebas")) then table.insert(r, otra) end
	end
	table.sort(r, function(a, b) return (a:GetAttribute("GrupoOrden") or 0) < (b:GetAttribute("GrupoOrden") or 0) end)
	return r
end
function Equipos.lider(j) return Equipos.grupo(j)[1] end

-- primer valor de ese atributo en el grupo, empezando por quien lidera
local function primero(grupo, atributo)
	for _, j in grupo do
		local v = j:GetAttribute(atributo)
		if v then return v end
	end
	return nil
end
-- el equipo de su grupo cuando alguien ya le dio JUGAR: desde ahí ya no cambia. Si no, nil
function Equipos.cerrado(j) return primero(Equipos.grupo(j), "Colonia") end

-- corre el menú de antes de la partida
local function hayMenu() return RS:GetAttribute("Empieza") ~= nil end

-- personas de cada equipo, sin contar a "menos" ni a su grupo. Mientras corre el menú, quien no ha entrado aparta su lugar:
-- con su grupo, o en el equipo que traía. menu = true o false para no preguntarle a "Empieza"
function Equipos.gente(menos, menu)
	local n, fuera = { 0, 0 }, menos and menos:GetAttribute("Grupo")
	if menu == nil then menu = hayMenu() end
	for _, j in Players:GetPlayers() do
		if j == menos or j:GetAttribute("Pruebas") or (fuera and j:GetAttribute("Grupo") == fuera) then continue end
		local c = j:GetAttribute("Colonia")
		if not c and menu then
			local g = Equipos.grupo(j)
			c = primero(g, "Colonia") or (#g > 1 and primero(g, "GrupoEquipo")) or primero(g, "ColoniaAntes")
		end
		if c then n[c] += 1 end
	end
	return n
end

-- si puede escoger ese equipo (ella, o quien lidera su grupo). Siempre se puede seguir en el que traías; al otro solo si no tiene
-- más gente. Las demás del grupo van con quien lidera aunque quede lleno o disparejo: de eso se encargan las bots
function Equipos.cabe(j, c)
	local g = Equipos.grupo(j)
	local cerrado = primero(g, "Colonia")
	if cerrado then return c == cerrado end
	if c == primero(g, "ColoniaAntes") then return true end
	local n = Equipos.gente(j)
	return n[c] < Config.HORMIGAS_POR_COLONIA and n[c] <= n[3 - c]
end

-- a qué equipo entra si le da JUGAR en este momento. quiere = el que tiene marcado en su pantalla; en un grupo cuenta el de quien lidera
function Equipos.entra(j, quiere)
	local g = Equipos.grupo(j)
	local cerrado = primero(g, "Colonia")
	if cerrado then return cerrado end
	if #g > 1 then quiere = primero(g, "GrupoEquipo") end
	if quiere and ((#g > 1 and hayMenu()) or Equipos.cabe(j, quiere)) then return quiere end
	local antes = primero(g, "ColoniaAntes")
	if antes then return antes end
	local n = Equipos.gente(j)
	return if n[2] < n[1] then 2 else 1
end

-- cuántas personas de ese equipo traen esa especie, sin contar a "menos"
function Equipos.traen(c, especie, menos)
	local n = 0
	for _, j in Players:GetPlayers() do
		if j ~= menos and not j:GetAttribute("Pruebas") and j:GetAttribute("Colonia") == c and j:GetAttribute("Especie") == especie then n += 1 end
	end
	return n
end

return Equipos
