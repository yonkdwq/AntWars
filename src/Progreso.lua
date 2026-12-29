-- ModuleScript en ServerScriptService. Guarda lo que lleva cada persona y manda los eventos para medir el juego.
-- No cambia nada de la partida ni se ve. Si el guardado o la medición fallan, se avisa en la consola y se sigue jugando.
--
-- Cómo guarda: junta lo NUEVO (un lote) y se lo SUMA a lo que ya esté guardado, dentro de UpdateAsync. Nunca escribe
-- "el total que yo creo", así que no pisa datos aunque la carga haya fallado o la persona ya esté en otro servidor.
-- Cada lote lleva un sello: si Roblox dice que falló pero sí lo guardó, al reintentar no se suma dos veces.
--
-- Lo guardado, por persona ("u_" .. UserId en el almacén "Progreso"; en Studio es otro almacén, para no ensuciar):
--   { version, partidas, victorias, bajas, especies = { [id] = { partidas, victorias, bajas, usos } }, sellos }
-- "usos" es cuántas veces nació con esa especie. La zona de pruebas y las bots no cuentan.
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local ESTUDIO = game:GetService("RunService"):IsStudio()

local VERSION = 1
local INTENTOS = 5
local CADA = 180 -- segundos entre guardados, si hay algo nuevo. También se guarda al acabar la partida, al salir y al cerrar
local CIERRE = 25 -- Roblox da 30 segundos al cerrar el servidor
local MINIMO = 60 -- segundos con hormiga viva para que la partida cuente
local SELLOS = 5 -- cuántas visitas recientes recuerdan su último lote
local CASTAS = { "Obrera", "Soldado", "Major", "Supermajor" }
local PASOS = { "Entra", "Elige colonia", "Nace", "Primera comida", "Primera evolucion", "Termina partida" }

local Progreso = { PASOS = { entra = 1, elige = 2, nace = 3, come = 4, evoluciona = 5, termina = 6 } }

local avisado = {}
local function avisar(que, e)
	if avisado[que] then return end -- una vez por servidor: si Roblox está caído no se llena la consola
	avisado[que] = true
	warn(("Progreso: %s: %s"):format(que, tostring(e)))
end

---------------------------------------------------------------- guardado
local almacen
do
	local ok, e = pcall(function() almacen = game:GetService("DataStoreService"):GetDataStore(if ESTUDIO then "Progreso_Studio" else "Progreso") end)
	if not ok then avisar("sin guardado, se juega igual", e) end
end

local sesiones = {} -- [jugador] = su sesión, hasta que termina su último guardado
local cerrando = false

local function numero(x) return if type(x) == "number" and x == x then x else 0 end
local function vacio() return { partidas = 0, victorias = 0, bajas = 0, especies = {} } end
local function sumar(a, b)
	for _, k in { "partidas", "victorias", "bajas" } do a[k] = numero(a[k]) + numero(b[k]) end
	if type(a.especies) ~= "table" then a.especies = {} end
	for id, x in b.especies do
		local suya = a.especies[id]
		if type(suya) ~= "table" then
			suya = {}
			a.especies[id] = suya
		end
		for _, k in { "partidas", "victorias", "bajas", "usos" } do suya[k] = numero(suya[k]) + numero(x[k]) end
	end
	return a
end
-- lo que no se entiende, o lo guardó una versión más nueva del juego, no se toca
local function sirve(d) return d == nil or (type(d) == "table" and numero(d.version) <= VERSION) end

-- intenta varias veces, esperando cada vez más. Regresa si se pudo y lo que dio
local function insistir(que, f)
	for n = 1, INTENTOS do
		if not almacen then return false end
		local ok, r = pcall(f)
		if ok then return true, r end
		if ESTUDIO and tostring(r):find("403") then -- Studio sin permiso: no va a cambiar, ya no se intenta
			almacen = nil
			avisar("Studio no tiene permiso de guardar, se juega igual", r)
			return false
		end
		if n == INTENTOS then avisar("no se pudo " .. que, r) return false end
		task.wait(2 ^ (n - 1) * (0.75 + math.random() * 0.5))
	end
	return false
end

local function cargar(s)
	local ok, d = insistir("cargar", function() return almacen:GetAsync(s.clave) end)
	if not ok or s.datos then return end -- si mientras tanto ya guardó, eso es más nuevo
	if not sirve(d) then
		s.bloqueada = true
		avisar("datos que no se entienden, no se tocan", s.clave)
		return
	end
	s.datos, s.nueva = d or vacio(), d == nil
end

local function mandar(s)
	if not s.enviando then
		if not s.lote then return true end
		s.numero += 1
		s.enviando, s.lote = s.lote, nil -- lo que pase desde aquí va en el siguiente lote
	end
	local ok, d = insistir("guardar", function()
		return almacen:UpdateAsync(s.clave, function(viejo, info)
			if not sirve(viejo) then return nil end -- nil cancela y deja lo que había
			local personas, extra = if info then info:GetUserIds() else { s.id }, if info then info:GetMetadata() else nil
			local d = viejo or vacio()
			if type(d.sellos) ~= "table" then d.sellos = {} end
			local sello = d.sellos[s.visita]
			if sello and numero(sello.n) >= s.numero then return d, personas, extra end -- este lote ya estaba
			sumar(d, s.enviando)
			d.version = VERSION
			d.sellos[s.visita] = { n = s.numero, t = os.time() }
			local viejos = {}
			for v, x in d.sellos do if v ~= s.visita then table.insert(viejos, { v = v, t = numero(type(x) == "table" and x.t) }) end end
			table.sort(viejos, function(a, b) return a.t > b.t end)
			for n = SELLOS, #viejos do d.sellos[viejos[n].v] = nil end
			return d, personas, extra
		end)
	end)
	if not ok then return false end -- el lote se queda igual, con su número, para la próxima
	s.enviando = nil
	if d == nil then
		s.bloqueada = true
		avisar("datos que no se entienden, no se tocan", s.clave)
	else
		s.datos = d
	end
	return true
end
-- de uno en uno por persona. Regresa si ya no queda nada por guardar
local function guardar(s)
	while s.ocupada do task.wait(0.1) end
	if not almacen or s.bloqueada then return false end
	s.ocupada = true
	local seguro, ok = pcall(function() return mandar(s) and mandar(s) end) -- dos: el que se había quedado a medias y lo nuevo
	s.ocupada = false
	if not seguro then avisar("falló al guardar", ok) end
	return seguro and ok
end

local function lote(s)
	s.lote = s.lote or vacio()
	return s.lote
end
local function deEspecie(l, id)
	l.especies[id] = l.especies[id] or { partidas = 0, victorias = 0, bajas = 0, usos = 0 }
	return l.especies[id]
end

---------------------------------------------------------------- medición
-- Roblox solo recibe eventos del juego publicado, no de Studio. Tope: 120 por minuto + 20 por persona conectada
local function evento(f)
	if ESTUDIO then return end
	local ok, e = pcall(function() f(game:GetService("AnalyticsService")) end)
	if not ok then avisar("no se pudo medir", e) end
end
local function campos(a, b)
	return { [Enum.AnalyticsCustomFieldKeys.CustomField01.Name] = a, [Enum.AnalyticsCustomFieldKeys.CustomField02.Name] = b }
end
local function primeraVez(j, que) -- solo en la primera visita de cada persona
	if not sesiones[j].nueva then return end
	evento(function(A) A:LogCustomEvent(j, "PrimeraVez", 1, campos(que)) end)
end

---------------------------------------------------------------- lo que avisa el servidor
local P = {}

-- Embudo de inicio. Roblox da por hechos los pasos anteriores al que se manda, así que uno adelantado (acabar la partida sin
-- haber evolucionado) se queda esperando a que se cumplan los de antes. "PrimeraVez" cuenta los tres últimos sin importar el orden
function P.paso(j, n)
	local s = sesiones[j]
	if not s or s.pasos[n] then return end
	s.pasos[n] = true
	while s.pasos[s.paso + 1] do
		s.paso += 1
		local va = s.paso
		evento(function(A) A:LogOnboardingFunnelStepEvent(j, va, PASOS[va]) end)
	end
	if n >= 4 then primeraVez(j, PASOS[n]) end
end
function P.zonaPruebas(j) if sesiones[j] then primeraVez(j, "Zona de pruebas") end end

function P.nace(j, especie, forma)
	local s = sesiones[j]
	if not s then return end
	deEspecie(lote(s), especie).usos += 1
	evento(function(A) A:LogCustomEvent(j, "Nace", 1, campos(especie, CASTAS[forma])) end)
	P.paso(j, 3)
	if forma > 1 then P.paso(j, 5) end -- pagó la casta al renacer
end

function P.baja(j, especie)
	local s = sesiones[j]
	if not s then return end
	local l = lote(s)
	l.bajas += 1
	deEspecie(l, especie).bajas += 1
end

-- cada segundo con hormiga viva: dice con cuál especie jugó más la partida
function P.segundo(j, especie)
	local s = sesiones[j]
	if s then s.tiempos[especie] = (s.tiempos[especie] or 0) + 1 end
end
function P.empieza()
	for _, s in sesiones do s.tiempos = {} end
end
-- ganadora: 1, 2 o 0 si empataron. La partida se le apunta a la especie con la que más jugó
function P.termina(ganadora, coloniaDe)
	for j, s in sesiones do
		local c = coloniaDe(j)
		local total, especie, mas = 0, nil, 0
		for id, t in s.tiempos do
			total += t
			if t > mas then especie, mas = id, t end
		end
		s.tiempos = {}
		if s.salio or not c or total < MINIMO then continue end
		local gano = if c == ganadora then 1 else 0
		local l = lote(s)
		local e = deEspecie(l, especie)
		l.partidas += 1
		e.partidas += 1
		l.victorias += gano
		e.victorias += gano
		-- con valor 1 o 0, el promedio por especie es su porcentaje de victorias y la cuenta es cuánto se usa
		evento(function(A) A:LogCustomEvent(j, "Partida", gano, campos(especie, if ganadora == 0 then "Empate" elseif gano == 1 then "Gana" else "Pierde")) end)
		P.paso(j, 6)
		s.guardaEn = os.clock() + math.random() * 5 -- repartidos: que no guarden todas en el mismo instante
	end
end

-- lo que llame el servidor nunca truena la partida
for nombre, f in P do
	Progreso[nombre] = function(...)
		local ok, e = pcall(f, ...)
		if not ok then avisar("falló " .. nombre, e) end
	end
end

-- lo que lleva una persona, con lo que aún no se guarda. nil si no se pudo cargar: NO tratarla como si fuera nueva
function Progreso.de(j)
	local s = sesiones[j]
	if not s or not s.datos then return nil end
	local d = sumar(vacio(), if type(s.datos.especies) == "table" then s.datos else vacio())
	if s.enviando then sumar(d, s.enviando) end
	if s.lote then sumar(d, s.lote) end
	return d
end

---------------------------------------------------------------- entrar, salir y cerrar
local function entrar(j)
	if sesiones[j] then return end
	local s = { id = j.UserId, clave = "u_" .. j.UserId, visita = HttpService:GenerateGUID(false), numero = 0, pasos = {}, paso = 0, tiempos = {} }
	sesiones[j] = s
	Progreso.paso(j, 1)
	task.spawn(function()
		cargar(s)
		if s.nueva and not s.salio then j:SetAttribute("PrimeraVez", true) end -- Equipo le enseña las láminas
	end)
	task.wait(CADA * (0.5 + math.random() * 0.5))
	while not s.salio do
		guardar(s)
		task.wait(CADA)
	end
end
local function salir(j)
	local s = sesiones[j]
	if not s or s.salio then return end
	s.salio = true
	guardar(s)
	sesiones[j] = nil
end
-- lo guarda este módulo y no quien llamó a "termina": si cambia el mapa, Servidor se borra y dejaría el guardado a medias
task.spawn(function()
	while true do
		task.wait(0.5)
		for _, s in table.clone(sesiones) do
			if s.guardaEn and os.clock() >= s.guardaEn then
				s.guardaEn = nil
				task.spawn(guardar, s)
			end
		end
	end
end)
Players.PlayerAdded:Connect(entrar)
Players.PlayerRemoving:Connect(salir)
for _, j in Players:GetPlayers() do task.spawn(entrar, j) end

game:BindToClose(function()
	if cerrando then return end
	cerrando = true
	local faltan = 0
	for _, s in sesiones do
		faltan += 1
		task.spawn(function()
			guardar(s)
			faltan -= 1
		end)
	end
	local limite = os.clock() + CIERRE
	while faltan > 0 and os.clock() < limite do task.wait(0.1) end
end)

return Progreso
