-- Una partida completa con el Servidor.lua de verdad, para medir a los bots: cuánto aguanta cada reina, quién la muerde y cuántas la defienden.
-- El piso es plano y sin paredes (solo las rampas de verdad), así que sirve para comparar una versión con otra, no para adivinar minutos exactos.
-- PERSONAS: cuántas "personas" hay en la colonia 1. Van derecho por la reina, muerden sin parar y crecen como alguien que junta bien.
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
modulo("Mundo", { construir = nada, restaurar = nada, endurecerHongos = nada, centro = function() return v3() end, piso = function(c, i, k, y) return Config.punto(c, i, k, y) end, indiceDe = nada, golpear = nada, tipo = nada, poner = nada })
TIERRA = { armar = nada, abrir = function() return {} end, viva = function() return false end, cerca = nada, enEstrecho = function() return false end, limpiarTelarana = nada, paso = nada, golpear = function() return {}, false end }
function Im:LoadCharacter() task.wait(0.2) local c = SP.StarterCharacter:Clone() c.Name, c.Parent, self.Character = self.Name, workspace, c end
servicio("DataStoreService").__p.GetDataStore = function() return { GetAsync = nada, UpdateAsync = nada } end
servicio("AnalyticsService").__p.LogOnboardingFunnelStepEvent = nada servicio("AnalyticsService").__p.LogCustomEvent = nada
local gente = {}
for n = 1, PERSONAS do local j = nuevo("Player", "j" .. n) j.UserId, j.DisplayName, j.Parent = n, "j" .. n, game.Players table.insert(gente, j) end
game.Players.GetPlayers = function() return table.clone(gente) end
local todas
do local S = require(SS.Sacrificio) local f = S.iniciar S.iniciar = function(p) todas = p.unidades f(p) end end

-- cuentas: se cuelgan de lo que el servidor le presta al laboratorio
local Lab = require(SS.Laboratorio)
local danoA, usos, muertes = { { gente = 0, bots = 0 }, { gente = 0, bots = 0 } }, { bien = 0, total = 0 }, { 0, 0 }
do
	local f = Lab.iniciar
	Lab.iniciar = function(p)
		local a, m, d = p.ajustarDano, p.alMorir, p.alDanar
		p.alDanar = function(x, v, n, o)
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
	j:SetAttribute("ADN", math.min(16, (j:GetAttribute("ADN") or 0) + 0.055 * 0.1))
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
	end
end
local cuenta, defienden, pocas = 0, 0, 0
local function medir()
	for u in vistas do if u.muerta then vistas[u] = nil if not u.retirado then muertes[u.colonia] += 1 end end end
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
for _, j in gente do R.Elegir.OnServerEvent:Fire(j, 1, "Solenopsis") end
local t0 = T.now
avanzar(905)
local dura = T.now - t0
local a, b = RS:GetAttribute("Reina1") or 0, RS:GetAttribute("Reina2") or 0
for _, q in todas do if q.tipo == "reina" then if q.colonia == 1 then a = q.hum.Health / q.hum.MaxHealth else b = q.hum.Health / q.hum.MaxHealth end end end
if RS:GetAttribute("ReinaCaida") == 1 then a = 0 elseif RS:GetAttribute("ReinaCaida") == 2 then b = 0 end
local function des(c) return if danoA[c].primera then ("%d"):format(danoA[c].primera - t0) else "nunca" end
print(("DATOS dura=%d cayo=%s vida1=%.2f vida2=%.2f gente2=%d bots1=%d bots2=%d primera1=%s primera2=%s defienden=%.1f solas=%.2f bajas1=%d bajas2=%d habilidades=%d daHab=%d"):format(
	dura, tostring(RS:GetAttribute("ReinaCaida")), a, b, danoA[2].gente, danoA[1].bots, danoA[2].bots, des(1), des(2), defienden / math.max(cuenta, 1), pocas / math.max(cuenta, 1), muertes[1], muertes[2], usos.total, usos.golpes or 0))
for i, e in ipairs(errores) do if i <= 4 then print("ERROR", errores[e], e) end end
