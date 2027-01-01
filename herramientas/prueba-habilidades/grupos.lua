-- Grupos de amigos y equipos parejos, con Servidor.lua, Grupos.lua y Equipos.lua de verdad. Primero escenas dictadas y luego miles de
-- pasos al azar con hasta 16 personas, revisando en cada uno las reglas que nunca se deben romper.
Config.HORMIGAS_POR_COLONIA = 8
Config.IGUALES = 3
Config.BOT.vida, Config.VIDA_REINA, Config.DURACION_PARTIDA = 1e6, 1e9, 1e6 -- que nadie muera ni se acabe la partida: así las bots se pueden contar
table.clear(gente)
local SSS = game:GetService("ServerScriptService")
local Equipos = require(RS.Equipos)
do -- aquí nada camina, y las bots que llevan rato atoradas se mueren: que no se den cuenta
	local deVeras = avanzar
	function avanzar(s)
		while s > 0 do
			for _, u in todasLasUnidades or {} do if u.tipo == "bot" then u.progreso = T.now end end
			deVeras(math.min(s, 1))
			s -= 1
		end
	end
end
local amistad, caida = {}, 0 -- amistad[a][b]. caida = cuántas veces seguidas falla Roblox al preguntar
local siguiente = 100
local function amigos(a, b) amistad[a.UserId] = amistad[a.UserId] or {} amistad[b.UserId] = amistad[b.UserId] or {} amistad[a.UserId][b.UserId], amistad[b.UserId][a.UserId] = true, true end
function Im:IsFriendsWithAsync(id)
	task.wait(0.05)
	if caida > 0 then caida -= 1 error("Roblox no contesta") end
	return amistad[self.UserId] ~= nil and amistad[self.UserId][id] == true
end
function Im:GetJoinData() return { ReferredByPlayerId = self.__p.invitada } end
-- llega alguien. sigue / invitada: el UserId de quien lo trajo
local function llega(opc)
	opc = opc or {}
	siguiente += 1
	local j = nuevo("Player", "p" .. siguiente)
	j.UserId, j.DisplayName, j.FollowUserId = siguiente, "p" .. siguiente, opc.sigue or 0
	j.__p.invitada = opc.invitada or 0
	for _, a in opc.amigos or {} do amigos(j, a) end
	j.Parent = game.Players
	table.insert(gente, j)
	game.Players.PlayerAdded:Fire(j)
	avanzar(0.3)
	return j
end
local function seVa(j)
	game.Players.PlayerRemoving:Fire(j) -- Roblox avisa con la persona todavía en la lista
	local i = table.find(gente, j)
	if i then table.remove(gente, i) end
	j:Destroy()
	avanzar(0.05)
end
local guion = nuevo("Script", "Servidor") guion.Parent = SSS
RS:SetAttribute("ConMenu", nil)
task.spawn(CARGAR_SERVIDOR, guion)
avanzar(1)
local R = RS.Remotos
local function pide(j, ...) R.Grupo.OnServerEvent:Fire(j, ...) avanzar(0.3) end
local function jugar(j, c, especie) R.Elegir.OnServerEvent:Fire(j, c or 1, especie) avanzar(0.3) end
local function equipo(j) return j:GetAttribute("Colonia") end
local function juntas(a, b) return a:GetAttribute("Grupo") ~= nil and a:GetAttribute("Grupo") == b:GetAttribute("Grupo") end
local function menu(si) RS:SetAttribute("Empieza", if si then T.now + 10 else nil) end
-- lo que hace CambioMapa con la gente después de una votación
local function otraPartida()
	for _, j in gente do
		local c = j:GetAttribute("Colonia")
		if c and not j:GetAttribute("Pruebas") then j:SetAttribute("ColoniaAntes", c) j:SetAttribute("Colonia", nil) end
	end
	menu(true)
end
local function vaciar()
	for _, j in table.clone(gente) do seVa(j) end
	menu(false) caida = 0
	avanzar(1)
end
local function bots(c)
	local n = 0
	for _, u in todasLasUnidades do if u.tipo == "bot" and u.colonia == c and not u.muerta then n += 1 end end
	return n
end

---------------------------------------------------------------- escenas
do -- se une a un amigo
	local a = llega() jugar(a, 2)
	local b = llega({ sigue = a.UserId, amigos = { a } })
	ver(juntas(a, b) and Equipos.lider(b) == a, "quien sigue a un amigo cae en su grupo, y lidera el amigo")
	ver(Equipos.entra(b, 1) == 2 and not Equipos.cabe(b, 1), "su pantalla ya marca el equipo del amigo")
	jugar(b, 1) ver(equipo(b) == 2, "pide rojo pero entra con su amigo", equipo(b))
	local c = llega({ invitada = b.UserId, amigos = { b } })
	ver(juntas(a, c) and Equipos.lider(c) == a, "quien llega invitada por uno del grupo cae en el mismo grupo")
	local d = llega({ sigue = a.UserId })
	ver(not d:GetAttribute("Grupo"), "si no son amigos, no")
	jugar(d, 2) ver(equipo(d) == 1, "y va al lado con menos gente", equipo(d))
	local e = llega({ sigue = 999999, amigos = { a } }) ver(not e:GetAttribute("Grupo"), "seguía a alguien que ya no está")
	caida = 2
	local f = llega({ sigue = a.UserId, amigos = { a } }) avanzar(4)
	ver(juntas(a, f), "Roblox falló dos veces y a la tercera contestó")
	seVa(a)
	ver(juntas(b, c) and Equipos.lider(c) == b, "se fue quien lideraba: sigue la que llegó después")
	jugar(c, 1) ver(equipo(c) == 2, "y el grupo sigue en su equipo")
	seVa(b) seVa(f) ver(not c:GetAttribute("Grupo") and not c:GetAttribute("GrupoOrden"), "de una persona no hay grupo")
	vaciar()
end
do -- invitar a alguien que ya está en la partida
	local a, b, c = llega(), llega(), llega()
	amigos(a, b)
	pide(a, "invitar", c.UserId) ver(not c:GetAttribute("InvitaDe"), "a desconocidos no se les invita")
	pide(a, "invitar", a.UserId) ver(not a:GetAttribute("InvitaDe"), "a ti tampoco")
	pide(a, "invitar", b.UserId) ver(b:GetAttribute("InvitaDe") == a.UserId and not a:GetAttribute("Grupo"), "invitada, sin grupo todavía")
	pide(b, "aceptar", c.UserId) ver(not b:GetAttribute("Grupo") and b:GetAttribute("InvitaDe") == a.UserId, "aceptar otra que no es la que tiene: nada")
	pide(b, "no", a.UserId) ver(not b:GetAttribute("InvitaDe") and not b:GetAttribute("Grupo"), "ahora no")
	pide(a, "invitar", b.UserId) ver(not b:GetAttribute("InvitaDe"), "no se puede insistir luego luego")
	avanzar(11) pide(a, "invitar", b.UserId) ver(b:GetAttribute("InvitaDe") == a.UserId, "después sí")
	pide(b, "aceptar", a.UserId) ver(juntas(a, b) and Equipos.lider(b) == a and not b:GetAttribute("InvitaDe"), "aceptó")
	pide(a, "equipo", 2) ver(Equipos.entra(b) == 2 and b:GetAttribute("GrupoEquipo") == 2, "quien lidera escoge y va todo el grupo")
	pide(b, "equipo", 1) ver(Equipos.entra(a) == 2, "las demás no escogen")
	jugar(b, 1) ver(equipo(b) == 2, "JUGAR entra al del grupo")
	pide(a, "equipo", 1) ver(Equipos.entra(a, 1) == 2, "quien lidera ya no puede cambiarlo: alguien ya entró")
	jugar(a, 1) ver(equipo(a) == 2 and not a:GetAttribute("GrupoEquipo"), "y también entra ahí")
	pide(b, "salir") ver(not a:GetAttribute("Grupo") and not b:GetAttribute("Grupo") and equipo(b) == 2, "salirse no cambia de equipo a media partida")
	vaciar()
end
do -- se invitan las dos al mismo tiempo, y quien invita se va
	local a, b, c = llega(), llega(), llega()
	amigos(a, b) amigos(c, b)
	R.Grupo.OnServerEvent:Fire(a, "invitar", b.UserId) R.Grupo.OnServerEvent:Fire(b, "invitar", a.UserId) avanzar(0.5)
	ver(juntas(a, b) and not a:GetAttribute("InvitaDe") and not b:GetAttribute("InvitaDe"), "se invitan las dos: quedan juntas")
	pide(c, "invitar", b.UserId) ver(not b:GetAttribute("InvitaDe"), "a quien ya tiene grupo no se le invita")
	pide(b, "salir") avanzar(11) pide(c, "invitar", b.UserId) ver(b:GetAttribute("InvitaDe") == c.UserId, "sin grupo otra vez sí")
	seVa(c) ver(not b:GetAttribute("InvitaDe"), "quien invitó se fue: se quita el aviso")
	pide(a, "invitar", b.UserId)
	R.Elegir.OnServerEvent:Fire(a, 1, true) avanzar(0.3) ver(b:GetAttribute("InvitaDe") == a.UserId and not a:GetAttribute("Pruebas"), "sin permiso no entra a la zona de pruebas")
	a:SetAttribute("PuedeProbar", true) R.Elegir.OnServerEvent:Fire(a, 1, true) avanzar(0.3) ver(a:GetAttribute("Pruebas") and not b:GetAttribute("InvitaDe"), "quien invitó se fue a la zona de pruebas: se quita el aviso")
	vaciar()
end
do -- en equipos contrarios: se juntan en la que sigue
	local a, b, c = llega(), llega(), llega()
	amigos(a, b)
	jugar(a, 1) jugar(b, 2) ver(equipo(a) == 1 and equipo(b) == 2, "uno en cada equipo")
	pide(a, "invitar", b.UserId) pide(b, "aceptar", a.UserId)
	ver(juntas(a, b) and equipo(b) == 2, "aceptar no cambia de bando a media partida")
	jugar(c, 1)
	otraPartida()
	ver(Equipos.entra(b, 2) == 1, "en la que sigue va con quien lidera", Equipos.entra(b, 2))
	local n = Equipos.gente() ver(n[1] + n[2] == 3 and n[1] >= 2, "y su lugar ya se cuenta ahí", n[1], n[2])
	jugar(b, 2) jugar(a, 2) ver(equipo(a) == 1 and equipo(b) == 1, "quedaron juntas")
	jugar(c, 1) ver(equipo(c) == 1, "quien ya era de ese equipo sigue") -- venía de ahí: siempre se puede seguir
	vaciar()
end
do -- el mapa se cambió con el botón, sin menú: nadie pasa por la pantalla de escoger
	local a, b = llega(), llega()
	amigos(a, b) jugar(a, 1, "Atta") jugar(b, 2, "Atta")
	pide(a, "invitar", b.UserId) pide(b, "aceptar", a.UserId)
	for _ = 1, 2 do local x = llega({ sigue = a.UserId, amigos = { a } }) jugar(x, 1, "Atta") end
	local G = fuentes[SSS.Grupos](SSS.Grupos) -- como si el módulo se cargara otra vez
	local movio = {}
	G.reunir(function(j, c) table.insert(movio, j) ver(c == 1 and j:GetAttribute("Especie") == "Atta" and Equipos.traen(1, "Atta", j) == 3, "se pasa, y hay que buscarle otra especie") end)
	ver(equipo(b) == 1 and #movio == 1 and movio[1] == b, "solo se mueve quien estaba del otro lado")
	vaciar()
end
do -- parejos
	local g = {}
	for n = 1, 6 do g[n] = llega() jugar(g[n], 1) end
	local n = Equipos.gente() ver(n[1] == 3 and n[2] == 3, "seis personas que piden rojo quedan 3 y 3", n[1], n[2])
	local a = llega({ sigue = g[1].UserId, amigos = { g[1] } }) jugar(a)
	local b = llega({ sigue = g[1].UserId, amigos = { g[1] } }) jugar(b)
	n = Equipos.gente() ver(math.abs(n[1] - n[2]) == 2, "los amigos entran aunque quede disparejo", n[1], n[2])
	avanzar(6) ver(bots(1) + n[1] == 8 and bots(2) + n[2] == 8, "las bots emparejan", bots(1), bots(2))
	local x = llega() local chico = if n[1] < n[2] then 1 else 2
	ver(Equipos.entra(x, 3 - chico) == chico and not Equipos.cabe(x, 3 - chico), "quien llega sola va al chico")
	vaciar()
end
do -- más de 8 en un equipo por un grupo
	local g = { llega() } jugar(g[1], 1)
	for n = 2, 8 do g[n] = llega({ sigue = g[1].UserId, amigos = { g[1] } }) jugar(g[n]) end
	ver(Equipos.gente()[1] == 8, "un grupo de 8 llena el equipo", Equipos.gente()[1])
	local h = llega({ sigue = g[1].UserId, amigos = { g[1] } })
	ver(not h:GetAttribute("Grupo"), "en un grupo no caben 9")
	pide(g[1], "salir") jugar(h) ver(equipo(h) == 2, "sin grupo va al otro")
	local i = llega({ sigue = g[2].UserId, amigos = { g[2] } }) ver(juntas(i, g[2]), "se abrió un lugar en el grupo")
	jugar(i) ver(equipo(i) == 1 and Equipos.gente()[1] == 9, "y entra aunque ya haya 8", Equipos.gente()[1])
	avanzar(12) ver(bots(1) == 0 and bots(2) == 8, "el otro equipo crece igual: 9 y 9", bots(1), bots(2))
	vaciar()
	avanzar(20) ver(bots(1) == 8 and bots(2) == 8, "y luego regresan a 8", bots(1), bots(2))
end
do -- cupo por especie dentro del grupo
	local a = llega() jugar(a, 1, "Atta")
	local otras = {}
	for n = 1, 3 do otras[n] = llega({ sigue = a.UserId, amigos = { a } }) end
	local aviso R.Elegir.__p.oye = function(j) aviso = j end
	jugar(otras[1], 1, "Atta") jugar(otras[2], 1, "Atta") jugar(otras[3], 1, "Atta")
	ver(equipo(otras[2]) == 1 and not equipo(otras[3]) and aviso == otras[3], "la cuarta Atta no entra y su pantalla se entera luego luego")
	jugar(otras[3], 1, "Lasius") ver(equipo(otras[3]) == 1, "con otra sí")
	R.Elegir.__p.oye = nil
	vaciar()
end
do -- zona de pruebas
	local a, b = llega(), llega() amigos(a, b)
	pide(a, "invitar", b.UserId) pide(b, "aceptar", a.UserId)
	b:SetAttribute("PuedeProbar", true) R.Elegir.OnServerEvent:Fire(b, 1, true) avanzar(1)
	ver(b:GetAttribute("Pruebas") and not b:GetAttribute("Grupo") and not a:GetAttribute("Grupo"), "quien entra a la zona de pruebas sale del grupo")
	pide(a, "invitar", b.UserId) pide(b, "invitar", a.UserId) ver(not b:GetAttribute("InvitaDe") and not a:GetAttribute("InvitaDe"), "y desde ahí no hay invitaciones")
	vaciar()
end
do -- no vuelve a meter a quien se salió
	local a = llega() local b = llega({ sigue = a.UserId, amigos = { a } })
	pide(b, "salir") ver(not b:GetAttribute("Grupo"), "se salió")
	local G = fuentes[SSS.Grupos](SSS.Grupos) G.iniciar(nuevo("RemoteEvent", "Otro"), R.Aviso) avanzar(1)
	ver(not b:GetAttribute("Grupo"), "y el cambio de mapa no la regresa")
	vaciar()
end
do -- basura por el remoto
	local a, b = llega(), llega() amigos(a, b)
	for _, x in { { "invitar" }, { "invitar", "hola" }, { "invitar", {} }, { "invitar", 0 / 0 }, { "invitar", -5 }, { "invitar", 1e300 }, { "equipo" }, { "equipo", 7 }, { "equipo", "1" }, { "equipo", 1 }, { "aceptar" }, { "aceptar", b.UserId }, { "no" }, { "salir" }, { "nada", 1 }, { 5 }, { {} }, {} } do pide(a, table.unpack(x)) end
	ver(not a:GetAttribute("Grupo") and not a:GetAttribute("GrupoEquipo") and not b:GetAttribute("InvitaDe"), "basura por el remoto: no pasa nada")
	for _, x in { { 1, 5 }, { 3 }, { "1" }, { 0 / 0 }, { {} }, {} } do R.Elegir.OnServerEvent:Fire(a, table.unpack(x)) end avanzar(0.3)
	ver(not equipo(a), "ni por el de entrar")
	vaciar()
end

do -- bots completas del lado con menos personas
	local function completas(c)
		local n = 0
		for _, u in todasLasUnidades do if u.tipo == "bot" and u.colonia == c and not u.muerta and u.fuerte then n += 1 end end
		return n
	end
	local function cuadran() -- vida, daño y paso de cada una, según si es completa o no
		for _, u in todasLasUnidades do
			if u.tipo ~= "bot" or u.muerta then continue end
			local B = Config.BOT
			if math.abs(u.hum.MaxHealth - u.f.vida * (if u.fuerte then 1 else B.vida)) > 0.01 then return "vida" end
			if math.abs(u.dano - u.f.dano * (if u.fuerte then 1 else B.dano)) > 0.01 then return "daño" end
			if math.abs(u.f.velocidad - u.pasoPleno + (if u.fuerte then 0 else B.lenta)) > 0.01 then return "paso" end
			if u.hum.Health > u.hum.MaxHealth + 0.01 then return "más vida de la que cabe" end
		end
		return nil
	end
	avanzar(30)
	ver(completas(1) == 0 and completas(2) == 0, "sin personas, todas las bots con rebaja", completas(1), completas(2))
	local a = llega() jugar(a, 1)
	local b = llega({ sigue = a.UserId, amigos = { a } }) jugar(b)
	local c = llega({ sigue = a.UserId, amigos = { a } }) jugar(c)
	avanzar(30)
	ver(equipo(c) == 1 and completas(1) == 0 and completas(2) == 3, "tres amigos contra nadie: tres bots completas enfrente", completas(1), completas(2))
	ver(bots(1) == 5 and bots(2) == 8, "y siguen siendo 8 contra 8", bots(1), bots(2))
	ver(not cuadran(), "con su vida, daño y paso", cuadran())
	local d = llega() jugar(d) avanzar(30)
	ver(equipo(d) == 2 and completas(2) == 2 and bots(2) == 7, "entra alguien enfrente: queda una completa menos", completas(2), bots(2))
	for _, u in todasLasUnidades do if u.tipo == "bot" and u.fuerte then u.hum.Health = u.hum.MaxHealth / 2 end end
	seVa(b) seVa(c) avanzar(6)
	ver(completas(1) == 0 and completas(2) == 0 and not cuadran(), "se fueron los amigos: ninguna completa", completas(2), cuadran())
	vaciar() avanzar(20)
	ver(completas(1) == 0 and completas(2) == 0 and bots(1) == 8 and bots(2) == 8, "y todo vuelve a como estaba", bots(1), bots(2))
end
do -- cada hormiga está en un grupo de la pantalla, y solo en uno
	local veces = {}
	for _, g in Config.GRUPOS do for _, id in ipairs(g) do veces[id] = (veces[id] or 0) + 1 end end
	local bien, total = true, 0
	for _, x in Config.JUGABLES do total += 1 if veces[x.id] ~= 1 or not x.frase then bien = false print("  ", x.id, veces[x.id], x.frase) end veces[x.id] = nil end
	ver(bien and next(veces) == nil, "las hormigas están en un grupo y solo en uno, con su frase", total, next(veces))
end

---------------------------------------------------------------- al azar
local function revisar(que)
	local grupos = {}
	for _, j in gente do
		local g = j:GetAttribute("Grupo")
		if g then
			grupos[g] = grupos[g] or {}
			table.insert(grupos[g], j)
			if j:GetAttribute("Pruebas") then return "con grupo en la zona de pruebas" end
			if j:GetAttribute("InvitaDe") then return "con grupo y con invitación" end
			if not j:GetAttribute("GrupoOrden") then return "sin orden" end
		elseif j:GetAttribute("GrupoOrden") or j:GetAttribute("GrupoEquipo") then return "restos de un grupo" end
		local id = j:GetAttribute("InvitaDe")
		if id and (id == j.UserId or not game.Players:GetPlayerByUserId(id)) then return "invitación de nadie" end
		if not j:GetAttribute("Pruebas") then
			if not Equipos.cabe(j, 1) and not Equipos.cabe(j, 2) then return "no cabe en ningún lado" end
			for _, q in { 0, 1, 2 } do local e = Equipos.entra(j, if q > 0 then q else nil) if e ~= 1 and e ~= 2 then return "entra a ningún lado" end end
		end
	end
	for _, g in grupos do
		if #g < 2 then return "grupo de una" end
		if #g > 8 then return "grupo de más de 8" end
		local vistos = {}
		for _, j in g do
			if vistos[j:GetAttribute("GrupoOrden")] then return "dos con el mismo orden" end
			vistos[j:GetAttribute("GrupoOrden")] = true
			if Equipos.lider(j) ~= Equipos.lider(g[1]) then return "no están de acuerdo en quién lidera" end
			if not equipo(j) and not equipo(g[1]) and Equipos.entra(j) ~= Equipos.entra(g[1]) then return "no están de acuerdo en el equipo" end
		end
	end
	return nil
end
math.randomseed(7)
local cuenta, mal = {}, {}
local function una() return gente[math.random(math.max(1, #gente))] end
local pasos = {
	llega = function() if #gente >= 16 then return end
		local a = una() local con = if a and math.random() < 0.6 then a else nil
		llega({ sigue = if con and math.random() < 0.5 then con.UserId else nil, invitada = if con then con.UserId else nil, amigos = if con and math.random() < 0.85 then { con } else {} }) end,
	seVa = function() if #gente > 3 then seVa(una()) end end,
	amistad = function() local a, b = una(), una() if a and a ~= b then amigos(a, b) end end,
	invitar = function() local a, b = una(), una() if a then pide(a, "invitar", b.UserId) end end,
	aceptar = function() for _, j in gente do local id = j:GetAttribute("InvitaDe") if id and math.random() < 0.6 then
		local de = game.Players:GetPlayerByUserId(id) local antes, lleno = equipo(j), #Equipos.grupo(de) >= 8
		pide(j, "aceptar", id)
		if equipo(j) ~= antes then return "aceptar cambió de equipo" end
		if not lleno and not juntas(j, de) then return "aceptó y no quedaron juntas" end
		break end end end,
	no = function() local a = una() if a then pide(a, "no", a:GetAttribute("InvitaDe")) end end,
	salir = function() local a = una() if a then local antes = equipo(a) pide(a, "salir") if a:GetAttribute("Grupo") or equipo(a) ~= antes then return "salir" end end end,
	equipo = function() local a = una() if not a then return end
		local c, puede = math.random(2), Equipos.lider(a) == a and #Equipos.grupo(a) > 1 and not Equipos.cerrado(a) and not a:GetAttribute("Pruebas")
		puede = puede and Equipos.cabe(a, c)
		local antes = Equipos.entra(a) pide(a, "equipo", c)
		if puede then for _, j in Equipos.grupo(a) do if Equipos.entra(j, 3 - c) ~= c then return "quien lidera escogió y no fueron" end end
		elseif #Equipos.grupo(a) > 1 and Equipos.entra(a) ~= antes then return "cambió el equipo sin poder" end end,
	jugar = function() for _ = 1, math.random(4) do local a = una() if a and not equipo(a) then
		local pedido = math.random(2)
		local debe, cerrado, g, antes, n = Equipos.entra(a, pedido), Equipos.cerrado(a), Equipos.grupo(a), a:GetAttribute("ColoniaAntes"), Equipos.gente(a)
		jugar(a, pedido)
		if equipo(a) ~= debe then return "entró a otro del que decía su pantalla" end
		if cerrado and debe ~= cerrado then return "no entró con su grupo" end
		if #g == 1 and not antes and n[debe] > n[3 - debe] then return "sola y al lado con más gente" end
		if #g == 1 and antes and debe ~= antes and n[debe] > n[3 - debe] then return "se cambió al lado con más gente" end
		if a:GetAttribute("ColoniaAntes") then return "se quedó con ColoniaAntes" end
		for _, x in Config.JUGABLES do if Equipos.traen(debe, x.id) > 3 then return "cuatro de la misma" end end
	end end end,
	otra = function() if math.random() < 0.25 then otraPartida() end end,
	empieza = function() menu(false) end,
	pruebas = function() if math.random() < 0.08 then local a = una() if a and not equipo(a) then a:SetAttribute("PuedeProbar", true) R.Elegir.OnServerEvent:Fire(a, 1, true) avanzar(0.3) end end end,
	tiempo = function() avanzar(math.random(4)) end,
}
local nombres = {} for n in pasos do table.insert(nombres, n) end table.sort(nombres)
for vuelta = 1, 6000 do
	local n = nombres[math.random(#nombres)]
	local e = pasos[n]() or revisar(n)
	cuenta[n] = (cuenta[n] or 0) + 1
	if e then mal[n .. ": " .. e] = (mal[n .. ": " .. e] or 0) + 1 end
	if RS:GetAttribute("Fase") ~= "jugando" then RS:SetAttribute("Fase", "jugando") end
	if vuelta % 1500 == 0 then vaciar() end
end
for e, n in mal do ver(false, e, n) end
ver(next(mal) == nil, "6000 pasos al azar sin romper una regla")
avanzar(15)
do
	local n = Equipos.gente(nil, false)
	local debe = math.max(8, n[1], n[2])
	local todasPruebas = #gente > 0
	for _, j in gente do if equipo(j) and not j:GetAttribute("Pruebas") then todasPruebas = false end end
	ver(todasPruebas or (bots(1) + n[1] <= debe + 1 and bots(1) + n[1] >= 8 and bots(2) + n[2] <= debe + 1 and bots(2) + n[2] >= 8), "después de todo, las bots siguen parejas", bots(1) + n[1], bots(2) + n[2], debe)
end
local fallas = 0
for _, e in ipairs(errores) do fallas += 1 if fallas < 6 then print("  ", e) end end
ver(fallas == 0, "sin errores en la consola", fallas)
print("bien", ok, "mal", bad)
