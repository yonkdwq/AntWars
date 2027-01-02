-- Dos personas, una partida que acaba al caer una reina, la pausa y la partida siguiente, con el Servidor.lua de verdad.
-- LoadCharacter es de mentiras: prueba el orden de los pasos y el seguro, no lo que haga Roblox por dentro.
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
Config.HORMIGAS_POR_COLONIA = 1 -- sin bots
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
local function viva(j) local c = j.Character return c ~= nil and c:IsDescendantOf(workspace) and c.Humanoid.Health > 0 and not c.HumanoidRootPart.Anchored end
local function avisos(t) local n = 0 for _, e in ipairs(errores) do if e:find(t, 1, true) then n += errores[e] end end return n end
for _, j in gente do ver(viva(j), "nace al entrar", j.Name) end
for n = 1, 3 do ver(cuantosEventos("j1 paso " .. n) == 1, "embudo", n) end
ver(cuantosEventos("j1 paso 4") == 0, "todavía no come")

local function otraPartida(cambian, porTiempo)
	if porTiempo then avanzar(Config.DURACION_PARTIDA + 2) else -- la primera muerde a la reina enemiga hasta tirarla
		for _, m in workspace.Vivos:GetChildren() do
			if m.Name ~= "Reina" or m:GetAttribute("Colonia") ~= 2 then continue end
			local q = m.HumanoidRootPart
			m.Humanoid.Health = 0.5
			local p = q.Position + q.CFrame.LookVector * 7
			gente[1].Character.HumanoidRootPart.CFrame = CFrame.lookAt(p, q.Position)
		end
		R.Morder.OnServerEvent:Fire(gente[1])
		avanzar(1)
		ver(RS:GetAttribute("ReinaCaida") == 2 and gente[2].Character.HumanoidRootPart.Anchored, "cae la reina y todas quedan quietas")
	end
	ver(RS:GetAttribute("Fase") == "fin", "acaba la partida")
	do -- en los premios no se evoluciona
		local j = gente[2]
		local adn, forma = j:GetAttribute("ADN"), j:GetAttribute("Forma")
		j:SetAttribute("ADN", 100)
		R.Evolucionar.OnServerEvent:Fire(j) avanzar(0.1)
		ver(j:GetAttribute("ADN") == 100 and j:GetAttribute("Forma") == forma, "no crece en los premios", j:GetAttribute("ADN"))
		j:SetAttribute("ADN", adn)
	end
	if cambian then for n, j in gente do R.Renacer.OnServerEvent:Fire(j, nil, Config.JUGABLES[n + 2].id) end end
	local limite = T.now + 60
	while RS:GetAttribute("Fase") ~= "jugando" and T.now < limite do avanzar(0.25) end
	ver(RS:GetAttribute("Fase") == "jugando", "empieza la siguiente")
end
-- la primera partida: más de un minuto, una evolución, y gana la 1
avanzar(70)
do -- evolucionar no cura: si le falta vida, se queda con la que traía
	local h = gente[1].Character.Humanoid
	h.Health = h.MaxHealth * 0.4
	local vieja, traia = h.MaxHealth, h.Health
	gente[1]:SetAttribute("ADN", 3) R.Evolucionar.OnServerEvent:Fire(gente[1])
	ver(h.MaxHealth > vieja and math.abs(h.Health - traia) < 0.5, "evolucionar conserva la vida", h.Health, h.MaxHealth)
	ver(Config.vidaAlCrecer(80, 80, 120) == 120 and Config.vidaAlCrecer(79, 80, 120) == 79, "completa llega al máximo nuevo")
end
ver(cuantosEventos("j1 PrimeraVez 1 Primera evolucion") == 1 and cuantosEventos("j1 paso 5") == 0, "evolucionó sin comer: no se adelanta el embudo")
for vuelta, cambian in { false, true, false } do
	otraPartida(cambian, vuelta == 3) avanzar(3)
	for n, j in gente do
		ver(viva(j), "tiene hormiga nueva", vuelta, j.Name)
		ver(soltada[j], "se soltó la anterior antes de crearla", vuelta, j.Name)
		if cambian then ver(j.Character:GetAttribute("Especie") == Config.JUGABLES[n + 2].id, "con la especie que escogió", j.Name) end
	end
	local antes = cuantos[gente[1]]
	avanzar(10) ver(cuantos[gente[1]] == antes and avisos("sin hormiga") == 0, "el seguro no se mete si todo va bien")
end
do
	local id = Config.JUGABLES[1].id
	ver(cuantosEventos("j1 Partida 1 " .. id .. " Gana") == 1 and cuantosEventos("j2 Partida 0 " .. id .. " Pierde") == 1, "mide quién ganó y con qué")
	local a, b = guardado.u_1, guardado.u_2
	ver(a and b and a.victorias == 1 and b.victorias == 0 and a.partidas == b.partidas and a.especies[id].victorias == 1, "y lo guarda")
	ver(a and a.partidas == 2, "la que duró segundos no cuenta", a and a.partidas) -- la primera y la que acabó por tiempo
end
-- alguien que ya estaba muerta cuando acabó también regresa
gente[1].Character.Humanoid.Health = 0
otraPartida(false, true) avanzar(3) ver(viva(gente[1]) and viva(gente[2]), "muerta al acabar")
-- morir a media partida: escoge y renace
avanzar(6) gente[1].Character.Humanoid.Health = 0
avanzar(6) R.Renacer.OnServerEvent:Fire(gente[1], 1) avanzar(1) ver(viva(gente[1]), "renace a media partida")
-- escoge casta, se regresa a especies antes de que acabe la espera: no renace hasta que vuelva a escoger
gente[1].Character.Humanoid.Health = 0
avanzar(0.5) R.Renacer.OnServerEvent:Fire(gente[1], 1) R.Renacer.OnServerEvent:Fire(gente[1], 0)
avanzar(8) ver(not viva(gente[1]), "regresó a especies: no renace sola")
R.Renacer.OnServerEvent:Fire(gente[1], 1) avanzar(1) ver(viva(gente[1]), "y renace al volver a escoger")
-- el seguro
for _, m in { "truena", "nunca", "borra" } do
	local antes = avisos("sin hormiga")
	for _, j in gente do modo[j] = m end
	otraPartida() avanzar(7)
	for _, j in gente do ver(viva(j), "el seguro la regresa", m, j.Name) end
	ver(avisos("sin hormiga") == antes + 2, "y avisa", m, avisos("sin hormiga") - antes)
end
-- si truena una parte de la ronda, todas nacen igual y el reloj sigue
do
	local function truena() error("parte de mentiras") end
	local r, h, t = MUNDO.restaurar, MUNDO.endurecerHongos, TIERRA.armar
	MUNDO.restaurar, MUNDO.endurecerHongos, TIERRA.armar = truena, truena, truena
	otraPartida(false, true) avanzar(3)
	for _, j in gente do ver(viva(j), "nace aunque truene el mapa", j.Name) end
	for _, x in { "restaurar el mapa", "los hongos", "la tierra floja" } do ver(avisos("falló " .. x) == 1, "avisa qué tronó", x) end
	local antes = RS:GetAttribute("Tiempo")
	avanzar(3) ver(RS:GetAttribute("Tiempo") < antes, "el reloj sigue")
	MUNDO.restaurar, MUNDO.endurecerHongos, TIERRA.armar = r, h, t
	otraPartida() avanzar(3)
	for _, j in gente do ver(viva(j), "y la que sigue sale normal", j.Name) end
end
-- la muerden dos y una la remata: KILL para esa y ASSIST para la otra
do
	Config.HORMIGAS_POR_COLONIA = 2
	local j = nuevo("Player", "j3")
	j.UserId, j.DisplayName, j.Parent = 3, "j3", game.Players
	table.insert(gente, j)
	game.Players.PlayerAdded:Fire(j) avanzar(1)
	R.Elegir.OnServerEvent:Fire(j, 1) avanzar(2)
	ver(viva(j) and viva(gente[1]) and viva(gente[2]), "las tres vivas")
	for _, x in gente do x.leaderstats.Bajas.Value = x.leaderstats.Bajas.Value or 0 end -- los IntValue de mentiras nacen sin número
	local salio = {}
	R.Kill.__p.oye = function(quien, especie, ayuda) table.insert(salio, quien.Name .. (if ayuda then " ASSIST " else " KILL ") .. especie) end
	local victima = gente[2].Character
	local q, especie = victima.HumanoidRootPart, victima:GetAttribute("Especie")
	for _, x in { gente[1], j } do
		local p = q.Position + q.CFrame.LookVector * 5
		x.Character.HumanoidRootPart.CFrame = CFrame.lookAt(p, q.Position)
		if x == j then victima.Humanoid.Health = 0.5 end
		R.Morder.OnServerEvent:Fire(x) avanzar(0.6)
		x.Character.HumanoidRootPart.CFrame += Vector3.new(0, 0, 300)
	end
	table.sort(salio)
	ver(table.concat(salio, ", ") == "j1 ASSIST " .. especie .. ", j3 KILL " .. especie, "kill y asistencia", table.concat(salio, ", "))
end
-- varias personas a la vez
do
	local function pegada(x, q, lejos) -- x queda enfrente de q, viéndola
		local p = q.Position + q.CFrame.LookVector * (lejos or 5)
		x.Character.HumanoidRootPart.CFrame = CFrame.lookAt(p, q.Position)
	end
	local function morir(j) j.Character.Humanoid.Health = 0 avanzar(6) R.Renacer.OnServerEvent:Fire(j, 1) avanzar(1) end
	-- muerde, muere, renace y remata a la misma: cobra una vez, no dos
	otraPartida(false, true) avanzar(4)
	local a, b, c = gente[1], gente[2], gente[3]
	local q = b.Character.HumanoidRootPart
	pegada(a, q) R.Morder.OnServerEvent:Fire(a) avanzar(0.6)
	morir(a)
	q = b.Character.HumanoidRootPart
	b.Character.Humanoid.Health = 0.5
	pegada(a, q)
	local antes = a:GetAttribute("Juntado")
	R.Morder.OnServerEvent:Fire(a) avanzar(0.6)
	local gano = (a:GetAttribute("Juntado") - antes) / Config.adnRinde(a:GetAttribute("Forma") or 1)
	ver(not viva(b) and gano > 0 and gano <= Config.ADN_MATAR[1] + Config.ADN_DEFENSA + Config.ADN_MORDIDA + Config.ADN_TIEMPO + 0.01, "la misma muerte se cobra una vez", gano)
	R.Renacer.OnServerEvent:Fire(b, 1) avanzar(6) R.Renacer.OnServerEvent:Fire(b, 1) avanzar(1)
	ver(viva(b), "la víctima regresa")
	-- se queda sin lugar la especie que pidió: no renace con otra sin avisarle
	local id = Config.JUGABLES[5].id
	local tope = Config.IGUALES
	Config.IGUALES = 1
	c:SetAttribute("Especie", id)
	a.Character.Humanoid.Health = 0 avanzar(6)
	R.Renacer.OnServerEvent:Fire(a, 1, id) avanzar(1)
	ver(not viva(a) and a:GetAttribute("Especie") ~= id, "último lugar ganado: espera a que escoja otra")
	R.Renacer.OnServerEvent:Fire(a, 1, Config.JUGABLES[6].id) avanzar(1)
	ver(viva(a) and a:GetAttribute("Especie") == Config.JUGABLES[6].id, "y renace con la que sí hay")
	Config.IGUALES = tope
	-- se sale con un golpe en camino: el golpe entra, mata a la reina y la partida acaba igual
	local reina
	for _, m in workspace.Vivos:GetChildren() do if m.Name == "Reina" and m:GetAttribute("Colonia") == 2 then reina = m end end
	reina.Humanoid.Health = 0.5
	local vieja = todasLasUnidades[c.Character]
	table.remove(gente, 3) game.Players.PlayerRemoving:Fire(c) c:Destroy()
	require(game:GetService("ServerScriptService").Laboratorio).danar(vieja, todasLasUnidades[reina], 5, "GOTA", {})
	avanzar(0.5)
	ver(RS:GetAttribute("Fase") == "fin", "la reina cae aunque se haya salido quien le tiró")
	local limite = T.now + 60
	while RS:GetAttribute("Fase") ~= "jugando" and T.now < limite do avanzar(0.25) end
	avanzar(4)
	-- se sale mientras Roblox le crea el cuerpo: no queda una hormiga sin nadie
	local d = nuevo("Player", "j4")
	d.UserId, d.DisplayName, d.Parent = 4, "j4", game.Players
	table.insert(gente, d)
	game.Players.PlayerAdded:Fire(d) avanzar(0.5)
	R.Elegir.OnServerEvent:Fire(d, 1) avanzar(0.1)
	table.remove(gente, 3) game.Players.PlayerRemoving:Fire(d) d:Destroy() avanzar(1)
	local sola = false
	for _, u in todasLasUnidades do if u.jugador == d then sola = true end end
	ver(not sola, "no queda hormiga fantasma")
	-- un servidor lento que se brinca segundos no se come el ADN por tiempo
	local espera = task.wait
	local junto = a:GetAttribute("Juntado")
	task.wait = function(s) return espera(if s == 1 then 2 else s) end
	avanzar(Config.ADN_CADA * 4 + 1)
	task.wait = espera
	local van = (a:GetAttribute("Juntado") - junto) / Config.ADN_TIEMPO / Config.adnRinde(a:GetAttribute("Forma") or 1)
	ver(van > 3.5 and van < 5.5, "ADN por tiempo completo", van)
	local t, f = RSx:GetAttribute("Tiempo"), Config.REINA_FINAL.segundos
	for _, x in { { f + 1, 1 }, { f, Config.ADN_FINAL }, { 1, Config.ADN_FINAL }, { 0, 1 } } do
		RSx:SetAttribute("Tiempo", x[1])
		ver(math.abs(Config.adnRinde(1) / Config.ADN_FORMA[1] - x[2]) < 0.001, "el ADN vale doble solo en el último tramo", x[1], RSx:GetAttribute("Fase"))
	end
	RSx:SetAttribute("Tiempo", t)
	-- las bots que caen al vacío se reponen
	Config.HORMIGAS_POR_COLONIA = 3
	avanzar(30)
	local function bots() local n = 0 for _, u in todasLasUnidades do if u.tipo == "bot" and u.raiz.Parent then n += 1 end end return n end
	ver(bots() >= 2, "hay bots", bots())
	for _, u in table.clone(todasLasUnidades) do if u.tipo == "bot" then u.raiz:Destroy() end end
	avanzar(6) ver(bots() >= 3, "las bots que cayeron se reponen", bots()) -- puede faltar una: entre ellas también se matan
	Config.HORMIGAS_POR_COLONIA = 2
	local e = nuevo("Player", "j3")
	e.UserId, e.DisplayName, e.Parent = 3, "j3", game.Players
	table.insert(gente, e)
	game.Players.PlayerAdded:Fire(e) avanzar(1)
	R.Elegir.OnServerEvent:Fire(e, 1) avanzar(2)
end
-- quien se sale y vuelve a entrar empieza de cero: ni ADN ni casta
do
	local j = table.remove(gente)
	j:SetAttribute("ADN", 9) j:SetAttribute("Forma", 3)
	game.Players.PlayerRemoving:Fire(j) j:Destroy() avanzar(1)
	local otra = nuevo("Player", "j3")
	otra.UserId, otra.DisplayName, otra.Parent = 3, "j3", game.Players
	table.insert(gente, otra)
	game.Players.PlayerAdded:Fire(otra) avanzar(1)
	R.Elegir.OnServerEvent:Fire(otra, 1) avanzar(2)
	ver(viva(otra) and otra:GetAttribute("ADN") < 1 and otra:GetAttribute("Forma") == 1, "vuelve a entrar sin ADN", otra:GetAttribute("ADN"), otra:GetAttribute("Forma"))
end
-- la mordida de la reina: completa a todas las de enfrente, a ninguna de atrás, y sin empujar
do
	for _, u in todasLasUnidades do if u.tipo == "bot" then u.raiz.CFrame = CFrame.new(0, 500, 0) end end
	local reina
	for _, u in todasLasUnidades do if u.tipo == "reina" and u.colonia == 2 then reina = u end end
	local dos = { gente[1], gente[3] }
	local golpes, danar = {}, require(game:GetService("ServerScriptService").Laboratorio).danar
	local L = require(game:GetService("ServerScriptService").Laboratorio)
	L.danar = function(a, v, n, e, opc) if a == reina and v.jugador then table.insert(golpes, { v.jugador, danar(a, v, n, e, opc), opc.empuje, os.clock() }) return 0 end return danar(a, v, n, e, opc) end
	local function poner(lugares)
		for n, j in dos do
			local r = j.Character.HumanoidRootPart
			j.Character.Humanoid.MaxHealth, j.Character.Humanoid.Health = 1e5, 1e5
			r.CFrame = CFrame.new(reina.raiz.Position + reina.raiz.CFrame.LookVector * lugares[n][1] + reina.raiz.CFrame.RightVector * lugares[n][2])
		end
	end
	ver(viva(dos[1]) and viva(dos[2]) and dos[1]:GetAttribute("Colonia") == 1 and dos[2]:GetAttribute("Colonia") == 1, "dos rivales de la reina 2")
	poner({ { 9, -4 }, { 9, 4 } }) avanzar(3)
	local cuenta, bien = { [dos[1]] = 0, [dos[2]] = 0 }, true
	for _, g in golpes do cuenta[g[1]] += 1 if g[2] < Config.DANO_REINA or g[3] ~= 0 then bien = false end end
	ver(cuenta[dos[1]] >= 1 and cuenta[dos[1]] == cuenta[dos[2]], "la reina muerde a las dos a la vez", cuenta[dos[1]], cuenta[dos[2]])
	ver(bien and #golpes > 0, "daño completo a cada una y sin empujar")
	table.clear(golpes) reina.proxima = 0
	poner({ { 9, 0 }, { -12, 0 } }) avanzar(1)
	cuenta = { [dos[1]] = 0, [dos[2]] = 0 }
	for _, g in golpes do cuenta[g[1]] += 1 end
	ver(cuenta[dos[1]] == 1 and cuenta[dos[2]] == 0, "a la de atrás no", cuenta[dos[1]], cuenta[dos[2]])
	L.danar = danar
end
-- votación del mapa que sigue
do
	local r = Random.new()
	local primeros, cuantos = {}, 0
	for _ = 1, 300 do primeros[Config.mapasAVotar(nil, r)[1]] = true end
	for _ in primeros do cuantos += 1 end
	ver(cuantos == 6 and not primeros.clasico, "un servidor nuevo puede arrancar en cualquiera de los seis, nunca en el de siempre", cuantos)
	for _ = 1, 200 do
		local m = Config.mapasAVotar("Desierto", r)
		if #m ~= 3 or m[1] == m[2] or m[2] == m[3] or m[1] == m[3] or table.find(m, "Desierto") or table.find(m, "clasico") then ver(false, "tres mapas distintos, sin el que se jugó ni el de siempre", table.concat(m, " ")) break end
	end
	ver(Config.masVotado({ 0, 0, 0 }, r) == nil and Config.masVotado({ 1, 3, 2 }, r) == 2, "gana el más votado; sin votos, nadie")
	local salen = {}
	for _ = 1, 200 do salen[Config.masVotado({ 2, 0, 2 }, r)] = true end
	ver(salen[1] and salen[3] and not salen[2], "el empate se sortea solo entre las empatadas")

	local pedidos = {}
	local cambio, boton = nuevo("Script", "CambioMapa"), nuevo("BindableEvent", "CambiarA")
	boton.Parent, cambio.Parent = cambio, game:GetService("ServerScriptService")
	boton.Fire = function(_, m) table.insert(pedidos, m) end
	local function votos() return ("%d %d %d"):format(RS:GetAttribute("Votos1"), RS:GetAttribute("Votos2"), RS:GetAttribute("Votos3")) end
	local function votar(j, n) R.VotarMapa.OnServerEvent:Fire(j, n) end
	local function acabar() local limite = T.now + Config.DURACION_PARTIDA + 5 while RS:GetAttribute("Fase") ~= "fin" and T.now < limite do avanzar(0.5) end ver(RS:GetAttribute("Fase") == "fin" and votos() == "0 0 0", "se abre en ceros", votos()) end
	local function seguir() local limite = T.now + 60 while RS:GetAttribute("Fase") ~= "jugando" and T.now < limite do avanzar(0.25) end avanzar(4) end
	avanzar(1) votar(gente[1], 1)
	acabar() seguir()
	ver(#pedidos == 1 and pedidos[1] == Config.MAPA and RS:GetAttribute("Fase") == "jugando", "si nadie vota se repite el mapa, y votar a media partida no cuenta")
	acabar()
	local mapas = RS:GetAttribute("Votacion"):split(",")
	votar(gente[1], 1) votar(gente[1], 1) votar(gente[2], 3) ver(votos() == "1 0 1", "un voto por persona", votos())
	votar(gente[1], 3) ver(votos() == "0 0 2", "se puede cambiar", votos())
	for _, x in { 0, 4, 1.5, "1", {}, 0 / 0 } do votar(gente[1], x) end votar(gente[1], nil) ver(votos() == "0 0 2", "lo que no es 1, 2 o 3 no cuenta", votos())
	gente[2]:SetAttribute("Pruebas", true) votar(gente[2], 1) gente[2]:SetAttribute("Pruebas", nil) ver(votos() == "0 0 2", "en la zona de pruebas no se vota", votos())
	local j = table.remove(gente, 3)
	votar(j, 2) ver(votos() == "0 1 2", "vota la tercera", votos())
	game.Players.PlayerRemoving:Fire(j) j:Destroy() ver(votos() == "0 0 2", "si se sale, su voto también", votos())
	seguir()
	ver(#pedidos == 2 and pedidos[2] == mapas[3], "pide el mapa que ganó", pedidos[2], mapas[3])
	ver(RS:GetAttribute("Fase") == "jugando" and viva(gente[1]), "y si no se pudo cambiar, sigue la partida en el mismo")
end
-- premios: uno por persona
do
	local function m(n, dano, bajas, defensa, bot) return { n = n, dano = dano, bajas = bajas, defensa = defensa, bot = bot == true } end
	local function caso(t, lista, dano, bajas, defensa)
		local r = Config.repartirPremios(lista)
		local function n(q) return if r[q] then r[q].n else "-" end
		ver(n("dano") == dano and n("bajas") == bajas and n("defensa") == defensa, "premios: " .. t, n("dano"), n("bajas"), n("defensa"))
	end
	caso("cada quien ganó uno", { m("a", 900, 1, 5), m("b", 800, 6, 9), m("c", 100, 2, 300) }, "a", "b", "c")
	caso("quien gana dos se queda con el que mejor hizo", { m("a", 1000, 9, 10), m("b", 900, 3, 20), m("c", 100, 1, 200) }, "b", "a", "c")
	caso("quien gana los tres deja dos", { m("a", 1000, 4, 900), m("b", 900, 3, 100), m("c", 500, 2, 50) }, "b", "c", "a")
	caso("dos personas, sin bots", { m("a", 1000, 5, 60), m("b", 700, 1, 50) }, "b", "a", "-")
	caso("dos personas y bots: el tercero es de una bot", { m("a", 1000, 5, 60), m("b", 700, 1, 50), m("x", 5000, 9, 80, true), m("y", 10, 1, 90, true) }, "x", "a", "b")
	caso("primero las personas, aunque la bot lo haga mejor", { m("a", 1000, 0, 0), m("b", 10, 0, 0), m("x", 5000, 9, 80, true) }, "a", "x", "-")
	caso("si es la única que lo hizo, se queda con ese", { m("a", 1000, 1, 0), m("b", 900, 0, 0) }, "b", "a", "-")
	caso("una persona sola", { m("a", 1000, 3, 0) , m("x", 500, 3, 40, true), m("y", 90, 1, 0, true) }, "a", "y", "x")
	caso("nadie hizo nada", { m("a", 0, 0, 0) }, "-", "-", "-")
	for _ = 1, 500 do -- al azar: nadie repite, nadie gana lo que no hizo y no queda vacío un premio que alguien sin premio sí hizo
		local lista, bien = {}, true
		for k = 1, math.random(1, 10) do lista[k] = m(k, math.random(0, 5) * 100, math.random(0, 4), math.random(0, 3) * 50, math.random() < 0.4) end
		local r, visto = Config.repartirPremios(lista), {}
		for q, x in r do if visto[x] or x[q] <= 0 then bien = false end visto[x] = true end
		for _, q in { "dano", "bajas", "defensa" } do if not r[q] then for _, x in lista do if not visto[x] and x[q] > 0 then bien = false end end end end
		if not bien then ver(false, "premios al azar") break end
	end
end
for _, e in ipairs(errores) do if not e:find("sin hormiga", 1, true) and not e:find("de mentiras", 1, true) and not e:find("No se pudo cambiar", 1, true) then bad += 1 end print(errores[e], e:sub(1, 260)) end
print("bien", ok, "mal", bad)
