-- Script en ServerScriptService. Junta lo que mide MedidorCliente y deja una ficha por persona y partida, sin nombre ni id.
-- No cambia nada de la partida: si Roblox no deja guardar, se avisa una vez en la consola y se sigue jugando.
-- Se guarda en MemoryStore porque se puede leer desde fuera sin permisos nuevos (herramientas/rendimiento/LEEME.md).
-- Roblox lo borra a los 45 días y da poco lugar (64 KB): por eso las fichas son chicas y al llenarse se van las más viejas.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local MemoryStore = game:GetService("MemoryStoreService")

local DURA = 45 * 24 * 3600 -- segundos, lo más que permite Roblox
local CABEN = { Rendimiento_movil = 90, Rendimiento_otros = 30 } -- aparte, para que las de PC no saquen a las de celular
local MINIMO = 30 -- segundos medidos para que valga la pena guardar
local EQUIPOS = { celular = "Rendimiento_movil", tablet = "Rendimiento_movil", pc = "Rendimiento_otros", consola = "Rendimiento_otros" }
local MOMENTOS = { "camina", "pelea", "nido", "evento" }

local remoto = Instance.new("RemoteEvent")
remoto.Name = "Medidor"
remoto.Parent = RS

local fichas, cuando = {}, {} -- [jugador] = lo último que mandó y a qué hora
local pendientes = 0
local avisado = false

local function numero(x, tope, decimales)
	if type(x) ~= "number" or x ~= x then return 0 end
	local d = 10 ^ (decimales or 0)
	return math.round(math.clamp(x, 0, tope) * d) / d
end
-- lo que llega de una pantalla no es de fiar: se arma otra vez, solo con números en su rango. nil si no sirve
local function revisar(d)
	if type(d) ~= "table" or type(d.eq) ~= "string" or not EQUIPOS[d.eq] or type(d.momentos) ~= "table" then return nil end
	local f = {
		v = 1, eq = d.eq, px = numero(d.px, 9999) .. "x" .. numero(d.py, 9999), cal = numero(d.calidad, 21),
		hor = numero(d.hormigas, 999), bot = numero(d.bots, 999), mb = numero(d.mb, 99999), ping = numero(d.ping, 9999),
		cpu = numero(d.cpu, 999, 1), gpu = numero(d.gpu, 999, 1), m = {},
	}
	local total = 0
	for _, k in MOMENTOS do
		local x = d.momentos[k]
		if type(x) ~= "table" or type(x.h) ~= "table" then continue end
		local s, t = numero(x.s, 3600), numero(x.t, 9999, 3)
		if s == 0 or t == 0 then continue end
		local h = {}
		for n = 1, 6 do h[n] = numero(x.h[n], 3600) end
		-- s = segundos, f = FPS promedio, p = el peor segundo, t = cuadros de más de 0.1 s, h = segundos en 0-9, 10-19 ... 50 o más
		f.m[k] = { s = s, f = numero(numero(x.n, 9999999) / t, 999, 1), p = numero(x.peor, 999), t = numero(x.tirones, 99999), h = h }
		total += s
	end
	return if total >= MINIMO then f else nil
end

remoto.OnServerEvent:Connect(function(j, d)
	local ahora = os.clock()
	if ahora - (cuando[j] or -99) < 1 then return end -- la pantalla manda cada 30 s; de más seguido no se hace caso
	cuando[j] = ahora
	local ok, f = pcall(revisar, d)
	if not ok or not f then return end
	f.mapa, f.per, f.ver, f.dia = RS:GetAttribute("Mapa"), #Players:GetPlayers(), game.PlaceVersion, os.time()
	fichas[j] = f
end)

local function guardar(j)
	local f = fichas[j]
	fichas[j] = nil
	if not f then return end
	pendientes += 1
	local nombre = EQUIPOS[f.eq]
	local ok, e
	for n = 1, 3 do
		ok, e = pcall(function()
			local mapa = MemoryStore:GetSortedMap(nombre)
			local sobran = mapa:GetSizeAsync() - CABEN[nombre] + 1
			if n > 1 then sobran = math.max(sobran, 5) end -- falló: puede que ya no quepa
			if sobran > 0 then
				for _, vieja in mapa:GetRangeAsync(Enum.SortDirection.Ascending, math.min(sobran, 20)) do mapa:RemoveAsync(vieja.key) end
			end
			mapa:SetAsync(f.dia .. "_" .. math.random(100000, 999999), f, DURA, f.dia)
		end)
		if ok then break end
		task.wait(2 ^ n)
	end
	pendientes -= 1
	if not ok and not avisado then
		avisado = true
		warn("Medidor: no se pudo guardar, se juega igual: " .. tostring(e))
	end
end

RS:GetAttributeChangedSignal("Fase"):Connect(function()
	if RS:GetAttribute("Fase") == "jugando" or RS:GetAttribute("Fase") == "espera" then return end -- acabó la partida o cambiaron el mapa a la mitad
	task.wait(2) -- que llegue lo último de cada pantalla
	for j in table.clone(fichas) do task.spawn(guardar, j) end
end)
Players.PlayerRemoving:Connect(function(j)
	guardar(j)
	cuando[j] = nil
end)
game:BindToClose(function()
	for j in table.clone(fichas) do task.spawn(guardar, j) end
	local limite = os.clock() + 20
	while pendientes > 0 and os.clock() < limite do task.wait(0.1) end
end)
