-- Cuántas mordidas se pierden entre el clic y el servidor, con el Servidor.lua de verdad y una red dispareja de mentiras.
-- El cliente de aquí muerde como el de verdad: botón apretado, 60 cuadros, con la espera de su especie y casta.
local ok, bad = 0, 0
local function ver(c, t, ...) if c then ok += 1 else bad += 1 print("  FALLA", t, ...) end end
local function avanzar(s)
	local fin = T.now + s
	while true do
		local n
		for i, x in cola do if x.t <= fin and (not n or x.t < cola[n].t) then n = i end end
		if not n then break end
		local x = table.remove(cola, n)
		T.now = math.max(T.now, x.t)
		x.f()
	end
	T.now = fin
end
local RS, SP = game:GetService("ReplicatedStorage"), servicio("StarterPlayer")
game.CreatorType, game.CreatorId = 0, 0
SP.Name = "StarterPlayer"
local Config = require(RS.Config)
EVENTOS.PlayerAdded, EVENTOS.PlayerRemoving = 1, 1
function Im:ClearAllChildren() for _, h in self:GetChildren() do h:Destroy() end end
function Im:GetNetworkPing() return 0 end
servicio("HttpService").__p.JSONEncode = function() return "{}" end
local mapa = nuevo("Folder", "Mapa") mapa.Parent = workspace
for _, n in { "InteriorNidos", "Crias" } do nuevo("Folder", n).Parent = mapa end
for c = 1, 2 do for n = 1, #Config.APARICIONES do
	local a = nuevo("Part", "Aparicion" .. (if n > 1 then n .. "_" else "") .. c)
	a.CFrame = CFrame.new(Config.punto(c, Config.APARICIONES[n].i, Config.APARICIONES[n].k, 6)) a.Parent = mapa
end end
nuevo("Terrain", "Terrain").Parent = workspace
local nada = function() end
local function modulo(n, t) local m = nuevo("ModuleScript", n) m.Parent = game:GetService("ServerScriptService") fuentes[m] = function() return t end end
MUNDO = { construir = nada, restaurar = nada, endurecerHongos = nada, centro = function() return v3() end, piso = function(c, i, k, y) return Config.punto(c, i, k, y) end, suelo = function(c, i, k, y) return Config.punto(c, i, k, y) end, indiceDe = nada, golpear = nada, tipo = nada, poner = nada }
modulo("Mundo", MUNDO)
TIERRA = { armar = nada, abrir = function() return {} end, viva = function() return false end, cerca = nada, enEstrecho = function() return false end, limpiarTelarana = nada, paso = nada, golpear = function() return {}, false end }

-- jugadoras. "modo" dice cómo falla el siguiente LoadCharacter de cada quien
local gente, modo, cuantos, soltada = {}, {}, {}, {}
function Im:LoadCharacter()
	cuantos[self] = (cuantos[self] or 0) + 1
	soltada[self] = self.Character == nil
	local m = modo[self]
	modo[self] = nil
	if m == "truena" then error("LoadCharacter de mentiras") end
	if m == "nunca" then coroutine.yield() end
	task.wait(0.2)
	if self.Character then self.Character:Destroy() end
	local c = SP.StarterCharacter:Clone()
	c.Name, c.Parent, self.Character = self.Name, workspace, c
	if m == "borra" then task.delay(1, function() c:Destroy() end) end
end
for n = 1, 2 do
	local j = nuevo("Player", "j" .. n)
	j.UserId, j.DisplayName, j.Parent = n, "j" .. n, game.Players
	table.insert(gente, j)
end
game.Players.GetPlayers = function() return table.clone(gente) end
Config.HORMIGAS_POR_COLONIA, Config.DURACION_PARTIDA = 1, 1e6 -- sin bots, y una sola partida
-- guardado y medición de mentiras, para ver que el servidor avise lo que debe
local guardado, eventos = {}, {}
servicio("DataStoreService").__p.GetDataStore = function() return {
	GetAsync = function(_, k) return guardado[k] end,
	UpdateAsync = function(_, k, f) guardado[k] = f(guardado[k], nil) return guardado[k] end,
} end
servicio("AnalyticsService").__p.LogOnboardingFunnelStepEvent = function(_, j, n) table.insert(eventos, j.Name .. " paso " .. n) end
servicio("AnalyticsService").__p.LogCustomEvent = function(_, j, que, valor, c) table.insert(eventos, table.concat({ j.Name, que, valor, c.CustomField01, c.CustomField02 }, " ")) end
local function cuantosEventos(t) local n = 0 for _, e in eventos do if e == t then n += 1 end end return n end
local todasLasUnidades -- la tabla de hormigas del servidor, para revisarla desde aquí
do
	local S = require(game:GetService("ServerScriptService").Sacrificio)
	local iniciar = S.iniciar
	S.iniciar = function(p) todasLasUnidades = p.unidades iniciar(p) end
end
local guion = nuevo("Script", "Servidor") guion.Parent = game:GetService("ServerScriptService")
task.spawn(CARGAR_SERVIDOR, guion)
avanzar(1)
local R = RS.Remotos
for n, j in gente do R.Elegir.OnServerEvent:Fire(j, n) end
avanzar(2)
local Lab, azar = require(game:GetService("ServerScriptService").Laboratorio), Random.new(5)
local j = gente[1]
local u = todasLasUnidades[j.Character]
ver(u ~= nil, "hay hormiga")
local function cuantas() return j.Character:GetAttribute("Mordida") or 0 end
-- red: lo más que se atrasa un clic además de los 50 ms de siempre. Llegan en orden, como en Roblox
local function pelea(id, forma, red, cada)
	u.f = Lab.ficha(require(RS.Especies[id]), forma)
	avanzar(3)
	local antes, desde, pedidas, ultima, llega = cuantas(), T.now, 0, -99, 0
	for cuadro = 0, 30 * 60 do
		local t = cuadro / 60
		if t - ultima >= (cada or u.f.espera) then
			ultima, pedidas = t, pedidas + 1
			llega = math.max(llega, math.ceil((t + 0.05 + azar:NextNumber() * red) * 60) / 60)
			task.delay(llega, function() R.Morder.OnServerEvent:Fire(j) end)
		end
	end
	avanzar(32)
	return pedidas, cuantas() - antes
end
for _, id in { "Solenopsis", "Paraponera", "Carebara", "Lasius" } do for forma = 1, 4 do
	local t = {}
	for _, red in { 0, 0.06, 0.12, 0.2 } do
		local pide, entran = pelea(id, forma, red)
		table.insert(t, ("%d ms: %d de %d"):format(red * 1000, entran, pide))
		ver(entran >= pide * 0.98, "se pierden mordidas", id, forma, red, entran, pide)
	end
	local _, spam = pelea(id, forma, 0, 0.05) -- picando como loca no muerde más rápido que el tope de siempre
	ver(spam <= 30 / (u.f.espera * 0.9) + 2, "muerde de más", id, forma, spam)
	print(id, forma, table.concat(t, "   "), "picando rápido", spam)
end end
print("bien", ok, "mal", bad)
