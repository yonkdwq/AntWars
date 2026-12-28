-- Progreso.lua con un guardado de mentiras que falla de todas las formas que se nos ocurrieron.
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
local function copia(x) if type(x) ~= "table" then return x end local r = {} for k, v in x do r[k] = copia(v) end return r end
local SS = game:GetService("ServerScriptService")
local PL = game:GetService("Players")
local estudio = false
game:GetService("RunService").__p.IsStudio = function() return estudio end
rawset(game, "GetService", function(_, n) return servicio(n) end)

local disco, leer, escribir, llamadas = {}, nil, nil, 0
-- leer / escribir: nil = bien, "falla" = truena, "miente" = lo guarda pero dice que falló, número = tarda esos segundos
local almacen = {
	GetAsync = function(_, k)
		llamadas += 1
		if type(leer) == "number" then task.wait(leer) end
		if leer == "falla" then error("500: de mentiras") end
		return copia(disco[k])
	end,
	UpdateAsync = function(_, k, f)
		llamadas += 1
		if type(escribir) == "number" then task.wait(escribir) end
		if escribir == "falla" then error("500: de mentiras") end
		if escribir == "403" then error("403: Cannot write to DataStore from studio if API access is not enabled.") end
		local d = f(copia(disco[k]), nil)
		if d == nil then return nil end
		disco[k] = copia(d)
		if escribir == "miente" then escribir = nil error("500: sí se guardó, pero dice que no") end
		return copia(d)
	end,
}
local DS = servicio("DataStoreService").__p
local eventos = {}
local function anota(_, j, a, b, c) table.insert(eventos, tostring(a) .. " " .. tostring(b) .. " " .. (if type(c) == "table" then tostring(c.CustomField01) else "")) end
servicio("AnalyticsService").__p.LogCustomEvent = anota
servicio("AnalyticsService").__p.LogOnboardingFunnelStepEvent = anota
local function hubo(t) local n = 0 for _, e in eventos do if e == t then n += 1 end end return n end

local gente = {}
PL.__p.GetPlayers = function() return table.clone(gente) end
local ids = 100
local function servidor(tienda) -- arranca un servidor nuevo
	PL.__s.PlayerAdded, PL.__s.PlayerRemoving = nil, nil
	table.clear(cola) table.clear(alCerrar) table.clear(eventos) table.clear(gente)
	leer, escribir = nil, nil
	DS.GetDataStore = tienda or function() return almacen end
	return fuentes[SS.Progreso](SS.Progreso)
end
local function entra(id)
	local j = nuevo("Player", "j")
	if not id then ids += 1 id = ids end
	j.UserId, j.Parent = id, PL
	table.insert(gente, j)
	PL.PlayerAdded:Fire(j)
	return j, "u_" .. id
end
local function sale(j) table.remove(gente, table.find(gente, j)) PL.PlayerRemoving:Fire(j) end
local function partida(P, gana, especie, s)
	P.empieza()
	for _, j in gente do for _ = 1, s or 100 do P.segundo(j, especie or "Atta") end end
	P.termina(gana, function() return 1 end)
end

do -- lo normal, y volver a entrar
	local P = servidor()
	local j, k = entra() avanzar(1)
	ver(P.de(j) and P.de(j).partidas == 0, "nueva: cero")
	P.nace(j, "Atta", 1) P.baja(j, "Atta") partida(P, 1) avanzar(6)
	local d = disco[k]
	ver(d and d.partidas == 1 and d.victorias == 1 and d.bajas == 1 and d.especies.Atta.usos == 1 and d.especies.Atta.victorias == 1, "guarda al acabar")
	P.baja(j, "Lasius") sale(j) avanzar(1)
	ver(disco[k].bajas == 2 and disco[k].especies.Lasius.bajas == 1, "guarda al salir")
	for n = 1, 9 do
		local q = entra(j.UserId) avanzar(1)
		ver(P.de(q).bajas == 1 + n, "regresa con lo suyo") P.baja(q, "Atta") sale(q) avanzar(1)
	end
	local n = 0 for _ in disco[k].sellos do n += 1 end
	ver(disco[k].bajas == 11 and n == 5, "suma visitas y no junta sellos de más", disco[k].bajas, n)
end
do -- falla la carga: no se trata como nueva ni se pisa
	local P = servidor()
	disco.u_7 = { version = 1, partidas = 50, victorias = 20, bajas = 300, especies = { Atta = { partidas = 50, victorias = 20, bajas = 300, usos = 90 } }, otra = "algo" }
	leer = "falla"
	local j = entra(7) P.baja(j, "Atta") avanzar(60)
	ver(P.de(j) == nil, "si no cargó, dice nil")
	sale(j) avanzar(1)
	ver(disco.u_7.bajas == 301 and disco.u_7.partidas == 50 and disco.u_7.otra == "algo", "sumó sin pisar")
end
do -- dice que falló pero sí guardó
	local P = servidor()
	local j, k = entra() avanzar(1)
	P.baja(j, "Atta") escribir = "miente" sale(j) avanzar(10)
	ver(disco[k].bajas == 1, "no suma dos veces", disco[k].bajas)
end
do -- caído un rato largo, y luego regresa
	local P = servidor()
	local j, k = entra() avanzar(1)
	P.baja(j, "Atta") escribir = "falla" avanzar(400) ver(disco[k] == nil, "sigue caído")
	P.baja(j, "Atta") ver(P.de(j).bajas == 2, "en memoria no se pierde") escribir = nil avanzar(400)
	ver(disco[k].bajas == 2, "se guarda todo al volver", disco[k] and disco[k].bajas)
end
do -- dos servidores a la vez (botón MAPA): la nueva entra antes de que la vieja acabe de guardar
	local A = servidor()
	local j, k = entra() avanzar(1) A.baja(j, "Atta") escribir = 5 sale(j)
	local viejos = cola
	leer, escribir = nil, nil
	PL.__s.PlayerAdded, PL.__s.PlayerRemoving = nil, nil table.clear(gente)
	local B = fuentes[SS.Progreso](SS.Progreso)
	local q = entra(j.UserId) B.baja(q, "Lasius") sale(q) avanzar(10)
	ver(disco[k].bajas == 2, "suman las dos", disco[k].bajas)
end
do -- lento, y lo que pasa mientras guarda
	local P = servidor()
	local j, k = entra() avanzar(1) P.baja(j, "Atta") escribir = 3 sale(j) P.baja(j, "Atta") avanzar(20)
	ver(disco[k].bajas == 2, "lo de mientras guarda también entra", disco[k].bajas)
end
do -- cerrar el servidor
	local P = servidor()
	local ks = {}
	for n = 1, 12 do local j, k = entra() ks[n] = k avanzar(0.1) P.baja(j, "Atta") end
	escribir = 4
	local fin
	local t0 = T.now
	task.spawn(function() alCerrar[1]() fin = T.now - t0 end)
	avanzar(40)
	local n = 0 for _, k in ks do if disco[k] and disco[k].bajas == 1 then n += 1 end end
	ver(n == 12 and fin and fin < 10, "guarda a las 12 a la vez", n, fin)
	P.baja(gente[1], "Atta") escribir = 1000 fin = nil
	P = servidor() entra() P.baja(gente[1], "Atta") escribir = 1000 t0 = T.now
	task.spawn(function() alCerrar[1]() fin = T.now - t0 end) avanzar(40)
	ver(fin and fin < 27, "no se queda esperando de más", fin)
end
do -- datos raros o de una versión más nueva: no se tocan
	for n, d in { "basura", { version = 99, partidas = 3 } } do
		local P = servidor()
		disco["u_" .. n] = d
		local j = entra(n) avanzar(1) P.baja(j, "Atta") sale(j) avanzar(5)
		ver(disco["u_" .. n] == d and P.de(j) == nil, "no toca lo que no entiende", n)
		leer = "falla" j = entra(n) avanzar(60) P.baja(j, "Atta") sale(j) avanzar(5)
		ver(type(d) == "string" and disco["u_" .. n] == d or type(d) == "table" and disco["u_" .. n].partidas == 3 and disco["u_" .. n].bajas == nil, "ni aunque no haya cargado", n)
	end
end
do -- sin guardado: se juega igual
	local P = servidor(function() error("You must publish this place to the web to access DataStore.") end)
	local j = entra() P.nace(j, "Atta", 1) P.baja(j, "Atta") partida(P, 1) avanzar(400)
	ver(P.de(j) == nil and hubo("Partida 1 Atta") == 1, "mide aunque no guarde") sale(j) avanzar(1)
	estudio = true
	P = servidor() j = entra() avanzar(1) P.baja(j, "Atta") escribir = "403" avanzar(200)
	local antes = llamadas P.baja(j, "Atta") avanzar(1000)
	ver(llamadas == antes, "en Studio sin permiso deja de intentar") ver(#eventos == 0, "Studio no mide")
	estudio = false
end
do -- partidas que cuentan, y el embudo en orden
	local P = servidor()
	local j, k = entra() avanzar(1)
	partida(P, 1, "Atta", 20) avanzar(6) ver(disco[k] == nil, "veinte segundos no es una partida")
	P.empieza() for _ = 1, 40 do P.segundo(j, "Atta") end for _ = 1, 50 do P.segundo(j, "Formica") end
	P.termina(0, function() return 1 end) avanzar(6)
	ver(disco[k].partidas == 1 and disco[k].victorias == 0 and disco[k].especies.Formica.partidas == 1 and not disco[k].especies.Atta, "empate, y va a la que más jugó")
	ver(hubo("6 Termina partida ") == 0, "no se adelanta")
	P.paso(j, 2) P.nace(j, "Atta", 2) P.paso(j, 4)
	ver(hubo("6 Termina partida ") == 1 and hubo("5 Primera evolucion ") == 1 and hubo("4 Primera comida ") == 1, "sale todo al completarse")
	P.paso(j, 4) ver(hubo("4 Primera comida ") == 1, "una sola vez")
	ver(hubo("PrimeraVez 1 Primera comida") == 1, "primera visita") ver(j:GetAttribute("PrimeraVez") == true, "la primera visita ve las láminas") sale(j) avanzar(1)
	j = entra(j.UserId) avanzar(1) P.paso(j, 4) ver(hubo("PrimeraVez 1 Primera comida") == 1, "la segunda visita ya no es la primera vez") ver(j:GetAttribute("PrimeraVez") == nil, "la segunda ya no las ve")
	P.baja(nil, "Atta") P.termina(1, function() error("x") end) ver(true, "no truena")
end
for _, e in ipairs(errores) do if not e:find("WARN Progreso", 1, true) then bad += 1 end print(errores[e], e:sub(1, 260)) end
print("bien", ok, "mal", bad)
