-- Una partida completa con el Servidor.lua de verdad, para medir a los bots: cuánto aguanta cada reina, quién la muerde y cuántas la defienden.
-- El piso es plano y sin paredes (solo las rampas de verdad), así que sirve para comparar una versión con otra, no para adivinar minutos exactos.
-- PERSONAS: cuántas "personas" hay en la colonia 1, y ENFRENTE, en la 2 (se pide como 4-2). Van derecho por la reina, muerden sin parar y crecen como alguien que junta bien.
math.randomseed(SEMILLA)
local RS, SP, SS = game:GetService("ReplicatedStorage"), servicio("StarterPlayer"), game:GetService("ServerScriptService")
game.CreatorType, game.CreatorId, SP.Name = 0, 0, "StarterPlayer"
local Config = require(RS.Config)
EVENTOS.PlayerAdded, EVENTOS.PlayerRemoving = 1, 1
function Im:ClearAllChildren() for _, h in self:GetChildren() do h:Destroy() end end
function Im:GetPivot() return self.HumanoidRootPart.CFrame end
function Im:GetNetworkPing() return 0 end
servicio("HttpService").__p.JSONEncode = function() return "{}" end
OverlapParams = RaycastParams
function Im:GetPartBoundsInBox() return {} end
function Im:MoveTo(p) self.__p.meta, self.__p.WalkToPoint, self.__p.dir = p, p, nil end
local PL = Vector3.new(1, 0, 1)
local rampas = {}
for _, r in Config.RAMPAS do for c = 1, 2 do table.insert(rampas, { a = Config.punto(c, r.a[1], r.a[2], 0), b = Config.punto(c, r.b[1], r.b[2], 0) }) end end
for _, x in rampas do x.ax, x.az, x.lx, x.lz = x.b.X, x.b.Z, x.a.X - x.b.X, x.a.Z - x.b.Z x.l2 = x.lx ^ 2 + x.lz ^ 2 end
Config.subida = function() return nil end -- aquí no hay paredes
local function enRampa(q, y) -- con números sueltos: se llama miles de veces
	local X, Z = q.X, q.Z
	for _, x in rampas do
		local dx, dz = X - x.ax, Z - x.az
		local s = (dx * x.lx + dz * x.lz) / x.l2
		if s > 0 and s < 1 and (dx - x.lx * s) ^ 2 + (dz - x.lz * s) ^ 2 < 196 and math.abs(y - (2 - 36 * s)) < 16 then return 2 - 36 * s end
	end
	return nil
end
function Im:Raycast(o, d)
	if d.Y < -30 then return { Position = v3(o.X, if o.Y < -20 then -36 else 0, o.Z), Normal = v3(0, 1), Instance = mundo } end
	return nil
end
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
servicio("DataStoreService").__p.GetDataStore = function() return { GetAsync = nada, UpdateAsync = nada } end
servicio("AnalyticsService").__p.LogOnboardingFunnelStepEvent = nada servicio("AnalyticsService").__p.LogCustomEvent = nada
local gente = {}
for n = 1, PERSONAS + ENFRENTE do local j = nuevo("Player", "j" .. n) j.UserId, j.DisplayName, j.Parent = n, "j" .. n, game.Players table.insert(gente, j) end
game.Players.GetPlayers = function() return table.clone(gente) end
local todas
do local S = require(SS.Sacrificio) local f = S.iniciar S.iniciar = function(p) todas = p.unidades f(p) end end

-- por especie y casta: segundos viva, daño (a hormigas, a la reina, a bichos, y cuánto fue con habilidad), bajas y muertes
local ESPECIES = {}
local function deEspecie(u)
	local k = u.especie.id .. " " .. u.forma
	ESPECIES[k] = ESPECIES[k] or { t = 0, hormiga = 0, reina = 0, bicho = 0, hab = 0, cura = 0, bajas = 0, muertes = 0 }
	return ESPECIES[k]
end
-- cuentas: se cuelgan de lo que el servidor le presta al laboratorio
local Lab = require(SS.Laboratorio)
local danoA, usos, muertes = { { gente = 0, bots = 0 }, { gente = 0, bots = 0 } }, { bien = 0, total = 0 }, { 0, 0 }
do
	local f = Lab.iniciar
	Lab.iniciar = function(p)
		local a, m, d = p.ajustarDano, p.alMorir, p.alDanar
		p.alDanar = function(x, v, n, o)
			local de = x.amo or x
			if de.tipo == "bot" and de.forma and v.colonia ~= de.colonia then
				local e = deEspecie(de)
				if v.tipo == "reina" then e.reina += n elseif v.tipo == "bicho" then e.bicho += n else e.hormiga += n end
				if not o.mordida then e.hab += n end
			end
			if v.tipo == "reina" then
				local q = x.amo or x
				danoA[v.colonia][if q.jugador then "gente" else "bots"] += n
				danoA[v.colonia].primera = danoA[v.colonia].primera or T.now
			elseif (x.tipo == "bot") and not o.mordida and not o.tic and v.forma then usos.golpes = (usos.golpes or 0) + n usos.dieron = (usos.dieron or 0) + 1 end
			return d(x, v, n, o)
		end
		return f(p)
	end
	local usar = Lab.usar
	Lab.usar = function(u, n) local r = usar(u, n) if r and u.tipo == "bot" then usos.total += 1 end return r end
end
local guion = nuevo("Script", "Servidor") guion.Parent = SS
task.spawn(CARGAR_SERVIDOR, guion)
if not todas then print(errores[1]) end
local R = RS.Remotos
local vistas = {}

-- la "persona": derecho a la reina rival; muerde a la reina, o a quien se le ponga enfrente en el camino
local plan = {}
local function persona(j)
	local m = j.Character
	local u = m and todas[m]
	j:SetAttribute("ADN", math.min(16, (j:GetAttribute("ADN") or 0) + 0.055 * 0.1 * (if Config.adnRinde then Config.adnRinde(u and u.forma or 1) / ({ 1.3, 1, 0.7, 0.7 })[u and u.forma or 1] else 1)))
	if u then j:SetAttribute("Llego" .. u.forma, j:GetAttribute("Llego" .. u.forma) or T.now) j:SetAttribute("Fue" .. u.forma, (j:GetAttribute("Fue" .. u.forma) or 0) + 1) end
	if not u or u.muerta then
		local f = 1
		for k = 2, 4 do if j:GetAttribute("ADN") >= Config.precio(k) then f = k end end
		R.Renacer.OnServerEvent:Fire(j, f)
		plan[j] = nil
		return
	end
	if u.forma < 4 and j:GetAttribute("ADN") >= Config.FORMAS[u.forma + 1].costo then R.Evolucionar.OnServerEvent:Fire(j) end
	local p = plan[j]
	if not p then
		for _, b in todas do if b.tipo == "bot" and b.colonia == u.colonia and not b.hondo then p = { ruta = b.ruta, n = 1 } break end end
		if not p then return end
		plan[j] = p
	end
	local pos, blanco, menor = u.raiz.Position, nil, nil
	for _, o in todas do
		if o.colonia == u.colonia or o.colonia == 0 or o.muerta or not o.raiz.Parent then continue end
		local d = (o.raiz.Position - pos).Magnitude
		if o.tipo == "reina" and d < 45 then blanco = o break end
		if o.forma and d < u.f.alcance + 6 and (not menor or d < menor) then blanco, menor = o, d end
	end
	while p.n < #p.ruta and ((p.ruta[p.n] - pos) * PL).Magnitude < 6 do p.n += 1 end
	local meta = p.ruta[p.n]
	if blanco then
		meta = blanco.raiz.Position
		local d = (meta - pos) * PL
		if d.Magnitude > 0.1 then u.raiz.CFrame = CFrame.lookAt(pos, pos + d) end
		if d.Magnitude < u.f.alcance + 3 then
			meta = pos
			if not Lab.usar(u, 1) then R.Morder.OnServerEvent:Fire(j) end
		end
	end
	u.hum:MoveTo(meta)
end

local function mover(dt)
	local lista = {}
	for _, u in todas do if u.raiz.Parent and not u.muerta and not u.agarre and u.tipo ~= "tapon" then table.insert(lista, u) end end
	for n, u in lista do -- los cuerpos chocan: dos rivales no caben en el mismo lugar
		local a, s = u.raiz.Position, u.modelo:GetAttribute("Escala") or 1
		for m = n + 1, #lista do
			local o = lista[m]
			if o.colonia == u.colonia then continue end
			local b = o.raiz.Position
			local x, z = b.X - a.X, b.Z - a.Z
			local cabe, d2 = 1.7 * (s + (o.modelo:GetAttribute("Escala") or 1)), x * x + z * z
			if d2 >= cabe * cabe or d2 < 0.001 or math.abs(b.Y - a.Y) > 12 then continue end
			local d = math.sqrt(d2)
			local k = (cabe - d) / d * 0.5
			if not u.raiz.Anchored then u.raiz.CFrame -= v3(x * k, 0, z * k) a = u.raiz.Position end
			if not o.raiz.Anchored then o.raiz.CFrame += v3(x * k, 0, z * k) end
		end
	end
	for _, u in table.clone(todas) do
		local r, h = u.raiz, u.hum
		if not r.Parent or r.Anchored or h.Health <= 0 then continue end
		if u.agarre then r.CFrame = u.agarre.de.raiz.CFrame * CFrame.new(0, 0, -4) continue end
		local p, meta = r.Position, h.__p.meta
		local q, mira = p, r.CFrame.LookVector
		local llevada = T.now < (u.movidaHasta or 0)
		local v = r.AssemblyLinearVelocity * PL
		if llevada or (v.Magnitude > 1 and T.now < (u.empujadaHasta or 0)) then q = p + v * dt
		else
			r.__p.AssemblyLinearVelocity = v3()
			if meta then
				local d = (meta - p) * PL
				if d.Magnitude > 0.05 and h.WalkSpeed > 0 then mira = d.Unit end
				if d.Magnitude > 0.3 then q = p + d.Unit * math.min(d.Magnitude, h.WalkSpeed * dt) r.__p.AssemblyLinearVelocity = d.Unit * h.WalkSpeed end
			end
		end
		local y = enRampa(q, p.Y) or (if p.Y < -20 then -34 else 2)
		r.CFrame = CFrame.lookAt(v3(q.X, y, q.Z), v3(q.X, y, q.Z) + mira * PL)
		local k = u.modelo:FindFirstChild("Casco") -- el casco va pegado al cuerpo: con él se mide a quién topa una embestida
		if k then k.CFrame = r.CFrame * (k:FindFirstChildOfClass("Weld") or k:FindFirstChildOfClass("Motor6D")).C0 end
	end
end
local cuenta, defienden, pocas = 0, 0, 0
local function medir()
	for u in vistas do if u.muerta then
		vistas[u] = nil
		if not u.retirado then
			muertes[u.colonia] += 1
			if u.tipo == "bot" then deEspecie(u).muertes += 1 end
			local q = u.ultimo and (u.ultimo.amo or u.ultimo)
			if q and q.tipo == "bot" and q.forma then deEspecie(q).bajas += 1 end
		end
	end end
	for u in vistas do if u.tipo == "bot" then deEspecie(u).t += 0.1 end end
	for _, u in todas do if u.forma and not u.cria and not u.muerta and (u.tipo == "bot" or u.jugador) then vistas[u] = true end end
	for _, q in todas do
		if q.tipo ~= "reina" or q.muerta or not q.ultimo or T.now - (q.golpeada or -99) > 3 then continue end
		if #gente > 0 and q.colonia ~= 2 then continue end
		local n = 0
		for _, u in todas do if u.tipo == "bot" and u.colonia == q.colonia and not u.muerta and (u.raiz.Position - q.raiz.Position).Magnitude < 45 then n += 1 end end
		cuenta += 1 defienden += n if n <= 1 then pocas += 1 end
	end
end
local function avanzar(s)
	local fin = T.now + s
	while T.now < fin and RS:GetAttribute("Fase") ~= "fin" do
		local hasta = math.min(fin, T.now + 0.05)
		while true do -- saca de una pasada todo lo que ya toca: buscar el siguiente uno por uno era lo más lento
			local ya, k = {}, 0
			for i = 1, #cola do
				local x = cola[i]
				if x.t <= hasta then table.insert(ya, x) else k += 1 cola[k] = x end
			end
			if #ya == 0 then break end
			for i = #cola, k + 1, -1 do cola[i] = nil end
			table.sort(ya, function(a, b) return a.t < b.t end)
			for _, x in ya do T.now = math.max(T.now, x.t) x.f() end
		end
		T.now = hasta
		RunS.Heartbeat:Fire(0.05)
		mover(0.05)
		if math.floor(T.now * 10) ~= math.floor((T.now - 0.05) * 10) then for _, j in gente do persona(j) end medir() end
	end
end
-- DUELO = casta: en vez de partida, una contra una en campo abierto, todas contra todas. Las maneja el cerebro de los bots
if DUELO then
	Config.HORMIGAS_POR_COLONIA, Config.BOT.guardias, Config.BOT.renace, Config.CUERPO = 1, 0, 0.3, 0.1
	local ids = {}
	for _, x in Config.JUGABLES do table.insert(ids, x.id) end
	local function limpiar() for _, u in table.clone(todas) do if u.tipo == "bicho" then u.modelo:Destroy() end end end
	for a = 1, #ids do for b = a + 1, #ids do
		if (a * 15 + b) % PARTES ~= PARTE then continue end
		local dos
		for _ = 1, 40 do
			avanzar(0.5)
			dos = {}
			for _, u in todas do if u.tipo == "bot" and not u.muerta and u.raiz.Parent then dos[u.colonia] = u end end
			if dos[1] and dos[2] then break end
		end
		if not dos[1] or not dos[2] then print("SIN BOTS") break end
		limpiar()
		local lado = math.random(0, 1)
		local centro = Config.punto(1, (Config.ANCHO - 1) / 2, (Config.ANCHO - 1) / 2, 0)
		for c = 1, 2 do
			local u = dos[c]
			local id = if (c + lado) % 2 == 0 then ids[a] else ids[b]
			u.mem, u.estados, u.esperas, u.serie, u.fijo, u.movidaHasta = {}, {}, {}, u.serie + 1, nil, nil
			ESPECIES[id .. " " .. DUELO] = nil -- solo cuenta lo de este duelo
			u.forma = DUELO
			Lab.vestirBot(u, id, DUELO)
			u.f.velocidad -= Config.BOT.lenta
			u.forma = DUELO
			Lab.paso(u)
			u.hum.MaxHealth = u.f.vida * Config.BOT.vida
			u.hum.Health = u.hum.MaxHealth
			u.dano = u.f.dano * Config.BOT.dano
			u.asalto, u.guardia, u.hondo = false, false, false
			local p = centro + v3((c * 2 - 3) * 14, 2, math.random() * 6)
			u.raiz.CFrame = CFrame.lookAt(p, v3(centro.X, p.Y, centro.Z))
			u.ruta, u.punto = { p, centro, centro + v3(2) }, 2
		end
		local t = T.now
		while T.now - t < 45 and not dos[1].muerta and not dos[2].muerta and dos[1].raiz.Parent and dos[2].raiz.Parent do avanzar(0.2) limpiar() end
		local function v(u) return if u.muerta or not u.raiz.Parent then 0 else u.hum.Health / u.hum.MaxHealth end
		local x, y = v(dos[1]), v(dos[2])
		local function h(u) local e = deEspecie(u) return e.hab / math.max(1, e.hormiga) end
		print(("DUELO %s %s %.2f %.2f %.1f %.2f %.2f"):format(dos[1].especie.id, dos[2].especie.id, x, y, T.now - t, h(dos[1]), h(dos[2])))
		for c = 1, 2 do if not dos[c].muerta then dos[c].hum.Health = 0 end end
	end end
	for _, e in ipairs(errores) do print("ERROR", errores[e], e) end
	return
end
local HORMIGAS = { "Solenopsis", "Pheidole", "Paraponera" } -- no caben más de 3 iguales
for n, j in gente do
	local c = if n <= PERSONAS then 1 else 2
	j:SetAttribute("ColoniaAntes", c) -- siempre se puede seguir en el equipo que traías: así caben 6 contra 2
	R.Elegir.OnServerEvent:Fire(j, c, HORMIGAS[((if c == 1 then n else n - PERSONAS) - 1) // 3 + 1])
end
local t0 = T.now
avanzar(905)
local dura = T.now - t0
local a, b = RS:GetAttribute("Reina1") or 0, RS:GetAttribute("Reina2") or 0
for _, q in todas do if q.tipo == "reina" then if q.colonia == 1 then a = q.hum.Health / q.hum.MaxHealth else b = q.hum.Health / q.hum.MaxHealth end end end
if RS:GetAttribute("ReinaCaida") == 1 then a = 0 elseif RS:GetAttribute("ReinaCaida") == 2 then b = 0 end
local function des(c) return if danoA[c].primera then ("%d"):format(danoA[c].primera - t0) else "nunca" end
-- cuándo llegó a cada forma la primera persona (segundos), y qué parte del tiempo fue Supermajor
local function llego(f) local x = gente[1] and gente[1]:GetAttribute("Llego" .. f) return if x then ("%d"):format(x - t0) else "nunca" end
local suma = 0
for f = 1, 4 do suma += gente[1] and gente[1]:GetAttribute("Fue" .. f) or 0 end
local superP = (gente[1] and gente[1]:GetAttribute("Fue4") or 0) / math.max(1, suma)
local nb, sb = 0, 0
for _, q in todas do if q.tipo == "bot" and q.forma and not q.cria then nb += 1 if q.forma == 4 then sb += 1 end end end
local superB = sb / math.max(1, nb)
print(("DATOS dura=%d cayo=%s vida1=%.2f vida2=%.2f gente2=%d bots1=%d bots2=%d primera1=%s primera2=%s llego2=%s llego3=%s llego4=%s super=%.2f botsSuper=%.2f defienden=%.1f solas=%.2f bajas1=%d bajas2=%d habilidades=%d daHab=%d"):format(
	dura, tostring(RS:GetAttribute("ReinaCaida")), a, b, danoA[2].gente, danoA[1].bots, danoA[2].bots, des(1), des(2), llego(2), llego(3), llego(4), superP, superB, defienden / math.max(cuenta, 1), pocas / math.max(cuenta, 1), muertes[1], muertes[2], usos.total, usos.golpes or 0))
for i, e in ipairs(errores) do if i <= 4 then print("ERROR", errores[e], e) end end
for k, e in ESPECIES do print(("ESP %s %.0f %.0f %.0f %.0f %.0f %d %d"):format(k, e.t, e.hormiga, e.reina, e.bicho, e.hab, e.bajas, e.muertes)) end
