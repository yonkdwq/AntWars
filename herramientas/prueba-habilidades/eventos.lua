-- El evento de cada mapa con el Servidor.lua de verdad: avisos a tiempo, reglas, y bots que siguen caminando.
-- El piso es de mentiras (plano, con las rampas de la cueva); lo que se atora con piezas lo revisa prueba-mapa.
local ok, bad = 0, 0
local function ver(c, t, ...) if c then ok += 1 else bad += 1 print("  FALLA", MAPA, t, ...) end end
local RS, SP, SS = game:GetService("ReplicatedStorage"), servicio("StarterPlayer"), game:GetService("ServerScriptService")
game.CreatorType, game.CreatorId, SP.Name = 0, 0, "StarterPlayer"
local Config = require(RS.Config)
local B, R2 = Config.BLOQUE, math.sqrt(2)
EVENTOS.PlayerAdded, EVENTOS.PlayerRemoving = 1, 1
function Im:ClearAllChildren() for _, h in self:GetChildren() do h:Destroy() end end
function Im:GetPivot() return self.HumanoidRootPart.CFrame end
function Im:GetNetworkPing() return 0 end
servicio("HttpService").__p.JSONEncode = function() return "{}" end
OverlapParams = RaycastParams
function Im:GetPartBoundsInBox() return {} end
local rayoViejo = Im.Raycast
function Im:Raycast(o, d) if d.Y < -30 then return { Position = v3(o.X, 0, o.Z), Normal = v3(0, 1) } end return rayoViejo(self, o, d) end
local mapa = nuevo("Folder", "Mapa") mapa.Parent = workspace
for _, n in { "InteriorNidos", "Crias" } do nuevo("Folder", n).Parent = mapa end
for c = 1, 2 do for n = 1, #Config.APARICIONES do
	local a = nuevo("Part", "Aparicion" .. (if n > 1 then n .. "_" else "") .. c)
	a.CFrame = CFrame.new(Config.punto(c, Config.APARICIONES[n].i, Config.APARICIONES[n].k, 6)) a.Parent = mapa
end end
nuevo("Terrain", "Terrain").Parent = workspace
local nada = function() end
local function modulo(n, t) local m = nuevo("ModuleScript", n) m.Parent = SS fuentes[m] = function() return t end end
modulo("Mundo", { construir = nada, restaurar = nada, endurecerHongos = nada, centro = function() return v3() end, piso = function(c, i, k, y) return Config.punto(c, i, k, y) end, suelo = function(c, i, k, y) return Config.punto(c, i, k, y) end, indiceDe = nada, golpear = nada, tipo = nada, poner = nada })
TIERRA = { armar = nada, abrir = function() return {} end, viva = function() return false end, cerca = nada, enEstrecho = function() return false end, limpiarTelarana = nada, paso = nada, golpear = function() return {}, false end }
function Im:LoadCharacter() task.wait(0.2) local c = SP.StarterCharacter:Clone() c.Name, c.Parent, self.Character = self.Name, workspace, c end
servicio("DataStoreService").__p.GetDataStore = function() local d = {} return { GetAsync = function(_, k) return d[k] end, UpdateAsync = function(_, k, f) d[k] = f(d[k], nil) return d[k] end } end
servicio("AnalyticsService").__p.LogOnboardingFunnelStepEvent = nada servicio("AnalyticsService").__p.LogCustomEvent = nada
local gente = {}
for n = 1, 2 do local j = nuevo("Player", "j" .. n) j.UserId, j.DisplayName, j.Parent = n, "j" .. n, game.Players table.insert(gente, j) end
game.Players.GetPlayers = function() return table.clone(gente) end

local todas
do local S = require(SS.Sacrificio) local f = S.iniciar S.iniciar = function(p) todas = p.unidades f(p) end end
local guion = nuevo("Script", "Servidor") guion.Parent = SS
task.spawn(CARGAR_SERVIDOR, guion)
if not todas then print(errores[1]) end
local R, Ev = RS.Remotos, require(SS.EventosMapa)
local dichos = {}
R.Aviso.OnClientEvent:Connect(function(t) table.insert(dichos, { t = T.now, s = t }) end)
local function dicho(s) local n = 0 for _, d in dichos do if d.s:find(s, 1, true) then n += 1 end end return n end

-- camina a todas: en plano, y por las rampas de verdad bajan a la cueva y al nido
local rampas = {}
for _, r in Config.RAMPAS do for c = 1, 2 do table.insert(rampas, { a = Config.punto(c, r.a[1], r.a[2], 0), b = Config.punto(c, r.b[1], r.b[2], 0) }) end end
local PL = Vector3.new(1, 0, 1)
local porCueva, nadaron = {}, 0
local function mover(dt)
	for _, u in table.clone(todas) do
		local r, h = u.raiz, u.hum
		if not r.Parent or r.Anchored or h.Health <= 0 or u.jugador then continue end
		local p, meta = r.Position, h.__p.meta
		local q = p
		if r:GetAttribute("Nada") then q = p + r.AssemblyLinearVelocity * PL * dt nadaron += 1
		elseif meta then
			local d = (meta - p) * PL
			if d.Magnitude > 0.3 then q = p + d.Unit * math.min(d.Magnitude, h.WalkSpeed * dt) end
		end
		local y = if p.Y < -20 then -34 else 2
		for _, x in rampas do
			local l = (x.a - x.b) * PL
			local s = (q - x.b):Dot(l) / l:Dot(l)
			if s > 0 and s < 1 and ((q - x.b - l * s) * PL).Magnitude < 14 and math.abs(p.Y - (2 - 36 * s)) < 16 then y = 2 - 36 * s end
		end
		if y == -34 and (q * PL).Magnitude < 60 then porCueva[u] = true end
		r.CFrame = CFrame.new(q.X, y, q.Z)
	end
end
local function avanzar(s, cada)
	local fin = T.now + s
	while T.now < fin do
		local hasta = math.min(fin, T.now + 0.1)
		while true do
			local n
			for i, x in cola do if x.t <= hasta and (not n or x.t < cola[n].t) then n = i end end
			if not n then break end
			local x = table.remove(cola, n)
			T.now = math.max(T.now, x.t)
			x.f()
		end
		T.now = hasta
		mover(0.1)
		if cada then cada() end
	end
end
local function en(u, v, y) return v3((u + v) / R2 * B, y or 2, (u - v) / R2 * B) end
local function aUV(p) return (p.X + p.Z) / R2 / B, (p.X - p.Z) / R2 / B end
local function poner(j, p) j.Character.HumanoidRootPart.CFrame = CFrame.new(p) end
Config.HORMIGAS_POR_COLONIA = 6
avanzar(1)
for n, j in gente do R.Elegir.OnServerEvent:Fire(j, n) end
avanzar(2)
for _, j in gente do j.Character.Humanoid.MaxHealth, j.Character.Humanoid.Health = 1e6, 1e6 end
local function hasta(pasado) -- a los tantos segundos de partida
	for _, m in workspace.Vivos:GetChildren() do if m.Name == "Reina" then m.Humanoid.Health = m.Humanoid.MaxHealth end end
	avanzar(math.max(0, RS:GetAttribute("Tiempo") - (Config.DURACION_PARTIDA - pasado)))
end
local E, QUE = Config.EVENTOS, Config.EVENTO
local D = E[QUE]
ver(Config.DURACION_PARTIDA == 900 and E.inicio == 240, "15 minutos y el evento a los 4")
hasta(E.inicio - E.aviso - 3)
ver(RS:GetAttribute("EventoEn") == nil and RS:GetAttribute("EventoDesde") == nil and #dichos > 0, "antes del aviso no hay nada")
avanzar(4.2)
ver((RS:GetAttribute("EventoEn") or 0) >= 17 and RS:GetAttribute("EventoEn") <= 20, "avisa 20 s antes", RS:GetAttribute("EventoEn"))
local rutas = 0
if QUE == "rio" then
	for _, u in todas do if u.tipo == "bot" then for n = 4, #u.ruta - 1 do if Config.RIO_CRECE.enAgua(aUV(u.ruta[n])) and not u.hondo then
		local _, v = aUV(u.ruta[n]) if math.abs(math.abs(v) - 14.6) > 1 then rutas += 1 end end end end end
	ver(rutas == 0, "ningún bot se queda con el camino del centro", rutas)
end
hasta(E.inicio) avanzar(1.5)
ver(RS:GetAttribute("EventoDesde") ~= nil and RS:GetAttribute("EventoEn") == nil, "empieza a los 4:00")

if QUE == "rio" then
	avanzar(E.rio.sube + 1)
	-- cae una persona de cada colonia, en distintos lugares: el servidor no la mueve, solo le avisa
	local RIO, tiras, cauce = Config.RIO_CRECE, Config.RIO_CRECE.tiras()
	local mal = 0
	for n, j in gente do
		local p = en(cauce(4), 4, -5)
		for _, u in todas do if u.jugador == j then u.mojada = true end end -- venía de pisar un charco
		poner(j, p) avanzar(0.5)
		if (j.Character.HumanoidRootPart.Position - p).Magnitude > 0.1 then mal += 1 end
	end
	ver(mal == 0 and dicho("La corriente te lleva a la orilla") == 2, "no te teletransporta y avisa", mal, dicho("La corriente te lleva a la orilla"))
	-- lo que hace Cliente.lua: caigas donde caigas sales por la orilla más cercana, aunque nades con todo hacia la otra
	local cruza, tarda, noSale, saltos, equivoca = 0, 0, 0, 0, 0
	for _, f in Config.FORMAS do for v = -24, 24, 3 do for lado = -7, 7, 2 do for _, terco in { true, false } do
		local lugar, vel, s = en(cauce(v) + lado, v, -4), v3(), 0
		local c = Config.orillaCerca(lugar)
		if (lado < 0) ~= (c == 1) and math.abs(v) < 1 then equivoca += 1 end
		local rival = (en(if c == 1 then 1 else -1, 0, 0)) .Unit
		local sale
		while s < 25 do -- quien sale junto a la presa y va en contra tarda en llegar
			local a = Config.nadar({ Position = lugar, CFrame = CFrame.new(lugar) }, c, f.escala, f.velocidad, if terco then rival else v3(), 60, true, nil)
			if not a then sale = true break end
			vel = vel:Lerp(a - v3(0, 1.6), 1 - math.exp(-6 / 30))
			if vel.Magnitude > 45 then saltos += 1 end
			lugar += vel / 30 s += 1 / 30
		end
		local u, w = aUV(lugar)
		local _, _, lejos = RIO.corriente(c, u, w)
		if s > 0 and lejos > 8.5 then cruza += 1 end -- s = 0: ahí no había agua. 7.6 es la mitad
		if not terco then tarda = math.max(tarda, s) if not sale then noSale += 1 end end
	end end end end
	ver(equivoca == 0, "te toca la orilla más cercana", equivoca)
	ver(cruza == 0, "nadando no se cruza", cruza)
	ver(noSale == 0 and tarda < 9, "la corriente te saca por esa orilla", noSale, tarda)
	ver(saltos == 0, "te lleva sin brincos", saltos)
	print(("   de donde caigas a la orilla, %.1f s"):format(tarda))
	avanzar(1, function() for _, u in todas do if u.clase == "pulgon" and u.raiz.Parent and RIO.enAgua(aUV(u.raiz.Position)) then u.raiz.CFrame = CFrame.new(u.raiz.Position * PL + v3(0, -5)) end end end)
	for _, u in todas do if u.clase == "pulgon" and u.casa and RIO.enAgua(aUV(u.casa)) then mal += 1 print("  casa en el agua", u.clase, aUV(u.casa)) end end
	ver(mal == 0, "los bichos se mudan a la orilla", mal)
	poner(gente[1], en(5.6, 14.6, 9)) avanzar(1)
	ver((gente[1].Character.HumanoidRootPart.Position - en(5.6, 14.6, 9)).Magnitude < 1, "en el puente no")
	poner(gente[1], en(0, 0, -34)) avanzar(1)
	ver(gente[1].Character.HumanoidRootPart.Position.Y == -34, "en la cueva no")
	poner(gente[1], en(-30, 0)) poner(gente[2], en(30, 0))
	table.clear(porCueva)
	local cruzan, atoradas, lado = 0, 0, {}
	for _ = 1, 4 do
		for _, m in workspace.Vivos:GetChildren() do if m.Name == "Reina" then m.Humanoid.Health = m.Humanoid.MaxHealth end end
		avanzar(45, function()
			for _, u in todas do
				if u.tipo ~= "bot" then continue end
				local a = aUV(u.raiz.Position)
				local suyo = a * (if u.colonia == 1 then -1 else 1) > 12
				local otro = a * (if u.colonia == 1 then -1 else 1) < -12
				if suyo then lado[u] = lado[u] or 1 elseif otro and lado[u] == 1 then lado[u] = 2 cruzan += 1 end
			end
		end)
	end
	local c = 0 for _ in porCueva do c += 1 end
	ver(cruzan >= 6, "los bots cruzan con el río crecido", cruzan)
	ver(c >= 2, "y algunos por la cueva", c)
	ver(dicho("¡Crece el río!") == 1, "crece una sola vez")
	print(("   cruzaron %d bots, %d por la cueva"):format(cruzan, c))
elseif QUE == "termitas" then
	for _, j in gente do poner(j, en(if j == gente[1] then -30 else 30, 0)) end
	local mas, sale, vistas, fin, traen, cuidan, mayores = 0, 0, {}, 0, 0, {}, {}
	local hoyo = Config.MARCHA[#Config.MARCHA]
	hoyo = Config.punto(1, hoyo[1], hoyo[2], 0)
	table.clear(porCueva)
	local ultima = 0
	avanzar(120, function()
		local n = 0
		for _, u in todas do if u.marcha then
			n += 1
			if not vistas[u] then vistas[u] = true sale += 1 ultima = T.now end
			if ((u.raiz.Position - hoyo) * PL).Magnitude < 8 and vistas[u] == true then vistas[u] = 1 fin += 1 end
			if math.abs((aUV(u.raiz.Position))) > 9 then vistas.lejos = u end
			if u.carga and vistas[u] ~= 2 and select(2, aUV(u.raiz.Position)) > 19 then vistas[u] = 2 traen += 1 end
			if u.puesto and u.paso > #u.marcha then (if u.clase == "termitaMarchaMayor" then mayores else cuidan)[u] = true end
		end end
		mas = math.max(mas, n)
	end)
	ver(sale >= 32 and mas <= D.obreras + #D.soldados + #D.mayores and mas >= 28, "salen por oleada y con tope", sale, mas)
	ver(T.now - ultima > 60, "dejan de salir", T.now - ultima)
	local quedan = 0 for _, u in todas do if u.marcha then quedan += 1 end end
	ver(quedan == 0, "se vacía el camino entre oleadas", quedan)
	ver(fin > 10, "llegan al hoyo", fin)
	ver(traen > 8, "regresan con comida", traen)
	local function cuenta(t) local n = 0 for _ in t do n += 1 end return n end
	ver(cuenta(cuidan) >= #D.soldados - 1 and cuenta(mayores) == #D.mayores, "las que cuidan llegan a su lugar", cuenta(cuidan), cuenta(mayores))
	ver(not vistas.lejos, "no se van de su camino")
	local function cuantos() local b, c = 0, 0 for _, u in todas do if u.tipo == "bot" and not u.muerta then b += 1 if u.hondo then c += 1 end end end return b, c end
	hasta(E.inicio + E.cada - E.aviso - 2)
	local bots, cueva = cuantos()
	print(("   entre oleadas, por la cueva %d de %d"):format(cueva, bots))
	ver(cueva < bots * 0.5, "entre oleadas regresan a sus caminos", cueva, bots)
	for vuelta = 2, 3 do
		hasta(E.inicio + (vuelta - 1) * E.cada - 4) ver(RS:GetAttribute("EventoEn") ~= nil, "avisa la vuelta", vuelta)
		avanzar(35)
		local n = 0 for _, u in todas do if u.marcha then n += 1 end end
		ver(n > 20, "vuelven a salir", vuelta, n)
		if vuelta == 2 then -- a cada forma le pegan más
			local j, suya, guarda = gente[1], nil, nil
			for _, u in todas do if u.jugador == j then suya = u elseif u.clase == "termitaMarchaSoldado" and not u.muerta then guarda = guarda or u end end
			local forma, especie, h, casa = suya.forma, suya.especie, j.Character.Humanoid, j.Character.HumanoidRootPart.Position
			suya.especie, h.MaxHealth = { id = especie.id, nombre = especie.nombre }, 1e6
			for f = 1, 4 do
				suya.forma, h.Health = f, 5e5
				local antes, menor = h.Health, math.huge
				poner(j, guarda.raiz.Position + v3(4))
				avanzar(3, function() local d = antes - h.Health if d > 6.5 and suya.ultimo and suya.ultimo.marcha then menor = math.min(menor, d) end antes = h.Health end) -- las de siempre pegan 5 y 6
				local base = menor / ({ 1, 1.5, 2, 2.5 })[f]
				ver(math.abs(base - 8) < 0.3 or math.abs(base - 12) < 0.3 or math.abs(base - 20) < 0.3, "daño por forma", f, menor)
				print("   forma", f, menor)
			end
			suya.forma, suya.especie = forma, especie
			poner(j, casa)
		end
	end
	ver(dicho("¡Salen las termitas!") == 3, "tres oleadas", dicho("¡Salen las termitas!"))
	bots, cueva = 0, 0
	for _, u in todas do if u.tipo == "bot" then bots += 1 if u.hondo then cueva += 1 end end end
	ver(cueva >= bots * 0.5, "la mayoría de los bots va por la cueva", cueva, bots)
	local c = 0 for _ in porCueva do c += 1 end
	ver(c >= 2, "y sí bajan", c)
	print(("   salieron %d, llegaron %d, trajeron %d, a la vez %d; bots por la cueva %d de %d"):format(sale, fin, traen, mas, cueva, bots))
	-- muerde a quien se le pone enfrente
	local j = gente[1]
	j.Character.Humanoid.Health = 5000
	j.Character.Humanoid.MaxHealth = 1e6
	poner(j, en(0, 6)) avanzar(12)
	ver(j.Character.Humanoid.Health < 5000 + 1e6 * 0.5, "muerden a quien estorba")
	-- el ADN de la marcha tiene tope
	local antes = j:GetAttribute("Juntado")
	local da = 0
	for _ = 1, 40 do da += Ev.cobrar(j, 0.75) end
	ver(da <= D.junta + 40 * D.luego and da > D.junta - 0.8, "tope de ADN", da)
elseif QUE == "migajas" then
	local suma, peor = 0, 0
	for vuelta = 1, 3 do
		if vuelta > 1 then hasta(E.inicio + (vuelta - 1) * E.cada - 4) ver(RS:GetAttribute("EventoEn") ~= nil, "avisa la vuelta", vuelta) avanzar(6) end
		local m = workspace.Migajas:GetChildren()
		ver(#m == 6 or vuelta > 1 and #m >= 4, "caen seis", vuelta, #m)
	end
	for _ = 1, 200 do
		local l = Ev.lugares()
		ver(#l == 6, "seis lugares", #l)
		local d = { 0, 0 }
		for _, q in l do local c = if q.u < 0 then 1 else 2 d[c] += math.sqrt((math.abs(q.u) - 20.5) ^ 2 + q.v ^ 2) end
		peor = math.max(peor, math.abs(d[1] - d[2]))
	end
	ver(peor < 2, "la misma caminata para las dos colonias", peor)
	print(("   en 200 repartos, la mayor diferencia entre las tres de cada lado: %.1f studs"):format(peor * B))
	do -- el bloqueo: caja de 6 x 5 x 6 girada, con las cuatro escalas
		local tapa, malos = Config.migajaTapa, 0
		local cf, tam = CFrame.new(10, 2.5, 4) * CFrame.Angles(0, 0.6, 0), v3(6, 5, 6)
		for _, f in Config.FORMAS do
			local s = f.escala
			local function a(x, z, y) return cf * v3(x, (y or 1.5 * s) - 2.5, z) end
			if tapa(false, a(0, 0), s, cf, tam) then malos += 1 end -- le cae encima: blanda
			if tapa(false, a(3 + s, 0), s, cf, tam) then malos += 1 end -- todavía la roza
			if not tapa(false, a(3 + 1.6 * s + 0.7, 0), s, cf, tam) then malos += 1 end -- ya salió: maciza
			for n = 0, 40 do -- pegada a un lado o a una esquina, sigue maciza
				local g = n / 40 * math.pi / 2
				if not tapa(true, a(3 + s * math.cos(g), 3 + s * math.sin(g)), s, cf, tam) or not tapa(true, a(-3 - s, -3 + 6 * n / 40), s, cf, tam) then malos += 1 end
			end
			if tapa(true, a(1, 1), s, cf, tam) then malos += 1 end -- aparece o crece adentro: se ablanda
			if not tapa(true, a(0, 0, 5 + 1.5 * s), s, cf, tam) or not tapa(false, a(0, 0, 5 + 1.5 * s), s, cf, tam) then malos += 1 end -- parada arriba
			-- caminando para salir nunca la vuelve a encerrar
			local era = false
			for paso = 0, 60 do local d = paso * 0.2 era = tapa(era, a(d, 0), s, cf, tam) if era and d < 3 + s then malos += 1 end end
			if not era then malos += 1 end
			-- a esa distancia la mordida sí llega
			if 3 + 1.5 * s > f.alcance + Config.MARGEN_MORDIDA + 3.3 then malos += 1 end
		end
		ver(malos == 0, "la migaja tapa el paso sin atorar a nadie", malos)
	end
	local m = workspace.Migajas:GetChildren()
	local j = gente[1]
	if m[1] then
		poner(j, m[1].PrimaryPart.Position + v3(0, 2))
		for _, u in todas do if u.jugador == j then ver(Ev.migajaCerca(u) == nil, "en el aire todavía no se muerde") end end
		avanzar(2)
		m = workspace.Migajas:GetChildren()
		local antes = j:GetAttribute("Juntado")
		local lugar = m[1].PrimaryPart.Position
		poner(j, lugar + v3(0, 2)) avanzar(0.6)
		ver(j:GetAttribute("Juntado") - antes < 1 and m[1].Parent ~= nil, "pasar por encima no la recoge", j:GetAttribute("Juntado") - antes)
		local r = j.Character.HumanoidRootPart
		local function muerde(de, mira) r.CFrame = CFrame.lookAt(de, Vector3.new(mira.X, de.Y, mira.Z)) R.Morder.OnServerEvent:Fire(j) avanzar(0.5) end
		local lado = lugar + v3(7, 0) -- vacía de rivales, o la mordida se va con ellas
		for _, u in todas do if u.tipo ~= "jugador" and (u.raiz.Position - lugar).Magnitude < 40 then u.raiz.CFrame = CFrame.new(0, 300, 0) end end
		avanzar(0.5) muerde(lado, lado + v3(9, 0))
		ver(m[1].Parent ~= nil, "de espaldas no la muerde")
		antes = j:GetAttribute("Juntado")
		avanzar(1) muerde(lado, lugar)
		ver(j:GetAttribute("Juntado") - antes > D.valor * Config.ADN_FORMA[j:GetAttribute("Forma")] - 0.001 and not m[1].Parent, "se come de una mordida y da su ADN", j:GetAttribute("Juntado") - antes)
		local x for _, u in todas do if u.tipo == "bot" and u.raiz.Parent and not u.muerta then x = u break end end
		m = workspace.Migajas:GetChildren()
		if x and m[1] then
			local tenia = x.adn or 0
			x.raiz.CFrame = CFrame.new(m[1].PrimaryPart.Position + v3(6, 0))
			ver(Ev.migajaCerca(x) ~= nil and Ev.morderMigaja(x) and x.adn - tenia > D.valor * Config.ADN_FORMA[x.forma] - 0.001 and not m[1].Parent, "los bots también la muerden")
		end
	end
	avanzar(D.dura) ver(#workspace.Migajas:GetChildren() == 0, "se quitan solas")
elseif QUE == "arena" then
	local u for _, x in todas do if x.jugador then u = x end end
	poner(gente[1], en(0, 0)) poner(gente[2], en(5, 0))
	for _, x in todas do if x.jugador == gente[1] then u = x end end
	local paso = u.f.velocidad * (u.paso or 1)
	local function va(x) return u.hum.WalkSpeed / paso - x end
	avanzar(E.arena.entra + 1)
	ver(Ev.vista(u) < 0.4, "los bots casi no ven", Ev.vista(u))
	ver(math.abs(va(1 - E.arena.freno)) < 0.01, "afuera el viento frena", u.hum.WalkSpeed, paso)
	local bots, frenados = 0, 0
	for _, x in todas do if x.tipo == "bot" and x.raiz.Parent and x.raiz.Position.Y > -8 then bots += 1 if x.viento == E.arena.freno then frenados += 1 end end end
	ver(bots == frenados, "a los bots también", bots, frenados)
	poner(gente[1], en(0, 0, -34)) avanzar(0.4)
	ver(Ev.vista(u) == 1, "en la cueva sí")
	ver(math.abs(va(1)) < 0.01, "en la cueva no frena", u.hum.WalkSpeed, paso)
	poner(gente[1], en(0, 0)) avanzar(E.arena.densa + E.arena.sale + 1)
	ver(Ev.vista(u) == 1, "y se acaba")
	ver(math.abs(va(1)) < 0.01, "y vuelves a tu paso", u.hum.WalkSpeed, paso)
	hasta(E.inicio + 2 * E.cada + 2) ver(dicho("¡Tormenta de arena!") == 3, "tres veces", dicho("¡Tormenta de arena!"))
end
-- la siguiente partida empieza limpia
hasta(899) avanzar(3)
local limite = T.now + 90
while RS:GetAttribute("Fase") ~= "jugando" and T.now < limite do avanzar(0.5) end
avanzar(3)
ver(RS:GetAttribute("Fase") == "jugando" and RS:GetAttribute("EventoDesde") == nil and RS:GetAttribute("EventoEn") == nil and #workspace.Migajas:GetChildren() == 0, "la siguiente partida empieza sin evento")
for _, e in ipairs(errores) do if not e:find("sin hormiga", 1, true) then bad += 1 print(errores[e], e:sub(1, 500)) end end
print(MAPA, "bien", ok, "mal", bad)
