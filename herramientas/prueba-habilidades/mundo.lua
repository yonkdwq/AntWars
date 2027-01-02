CASCO = {}
local RS, SSS = game:GetService("ReplicatedStorage"), game:GetService("ServerScriptService")
-- lo que presta Servidor.lua (copiado de ahí, sin la partida)
local unidades, vivos = {}, nuevo("Folder", "Vivos") vivos.Parent = workspace
local Config = require(RS.Config)
local Cuerpos = require(SSS.Cuerpos)
local remotos = nuevo("Folder", "Remotos") remotos.Parent = RS
local function remoto(n) local r = nuevo("RemoteEvent", n) r.Parent = remotos return r end
local Morder, Golpe, Aviso = remoto("Morder"), remoto("Golpe"), remoto("Aviso")
local Lab = require(SSS.Laboratorio)
local A = Lab.A
local function registrar(modelo, datos)
	datos.modelo, datos.hum, datos.raiz, datos.golpes, datos.proxima = modelo, modelo.Humanoid, modelo.HumanoidRootPart, {}, 0
	unidades[modelo] = datos
	modelo:SetAttribute("Colonia", datos.colonia) modelo:SetAttribute("Tipo", datos.tipo)
	Cuerpos.agrupar(modelo, datos.colonia, datos.forma)
	modelo.Destroying:Connect(function() unidades[modelo] = nil end)
	return datos
end
local function alMorir(u)
	if u.muerta then return end
	u.muerta = true unidades[u.modelo] = nil u.raiz.Anchored = true
	Lab.alMorir(u)
end
local function senal2(u) u.modelo:SetAttribute("Mordida", (u.modelo:GetAttribute("Mordida") or 0) + 1) end
local function radio(u) return 1.6 * (u.modelo:GetAttribute("Escala") or 1) end
local function morder(u)
	if u.muerta or T.now < u.proxima or not Lab.puedeMorder(u) then return false end
	local f = u.f u.proxima = T.now + f.espera * 0.9 senal2(u)
	task.wait(Config.CIERRE)
	if u.muerta or u.hum.Health <= 0 then return end
	local bl = {}
	for _, o in unidades do if o.colonia ~= u.colonia and not o.muerta then
		local d = o.raiz.Position - u.raiz.Position local dist = d.Magnitude - radio(o)
		if dist < f.alcance + Config.MARGEN_MORDIDA and Config.deFrente(u.raiz, d, f.escala, radio(o)) then table.insert(bl, { u = o, d = dist }) end
	end end
	table.sort(bl, function(a, b) return a.d < b.d end)
	for i, b in bl do if i > 1 and not f.area then break end Lab.danar(u, b.u, f.dano * (if i > 1 then Config.DANO_AREA else 1), nil, { mordida = true }) end
	return #bl > 0
end
Morder.OnServerEvent:Connect(function(j) morder(unidades[j.Character]) end)
local function picar(u)
	local G = Config.AGUIJON
	if u.forma < 2 or T.now < math.max(u.proxima, u.proximoAguijon or 0) then return end
	u.proximoAguijon, u.proxima = T.now + G.espera * 0.96, T.now + G.carga + 0.3
	task.wait(G.carga)
	local b, m
	for _, o in unidades do if o.colonia ~= u.colonia and not o.muerta then
		local d = o.raiz.Position - u.raiz.Position local dist = d.Magnitude - radio(o)
		if dist < G.alcance[u.forma] + 2 and (not m or dist < m) and Config.deFrente(u.raiz, d, u.f.escala, radio(o)) then b, m = o, dist end
	end end
	if b then assert(b.lab) if not Lab.alPicar(u, b) then Lab.danar(u, b, G.dano[u.forma], "AGUIJÓN", {}) end end
end
Lab.iniciar({ unidades = unidades, vivos = vivos, rayoSuelo = {}, registrar = registrar, alMorir = alMorir, senalMordida = senal2, picar = picar, jugando = function() return true end, Golpe = Golpe, Aviso = Aviso, remoto = remoto })
local Mover = remotos.LabMover
local Pide = remotos.LabPide
JUG:SetAttribute("Colonia", 1) JUG:SetAttribute("Pruebas", true) JUG:SetAttribute("Forma", 2) JUG:SetAttribute("Especie", "Solenopsis")
Lab.preparar()
for _, p in mundo:GetDescendants() do if p:IsA("Part") and p.CanCollide and p.CanQuery and p.Size.Y >= 6.5 and p.Transparency < 1 then table.insert(CAJAS, { p.Position - p.Size / 2, p.Position + p.Size / 2 }) end end
local C0 = Config.PRUEBAS.centro
-- física mínima
local empujon = {} -- [raiz] = { vel, hasta } del cliente
Mover.__p.oye = function(j, vel, dur) local r = j.Character.HumanoidRootPart empujon[r] = { v = vel, hasta = T.now + dur, y = vel.Y } r.AssemblyLinearVelocity = vel end
local giroYo
local function fisica(dt)
	for m, u in unidades do
		local r, h = u.raiz, u.hum
		local kk = m:FindFirstChild('Casco') if kk and not CASCO[kk] then CASCO[kk] = r.CFrame:ToObjectSpace(kk.CFrame) end
		if r.Anchored or not r.Parent then continue end
		if u.agarre then r.CFrame = u.agarre.de.raiz.CFrame * u.agarre.union.C0 continue end
		local s = u.modelo:GetAttribute("Escala") or 1
		local alto = PISO + 1.5 * s
		local v, p = r.AssemblyLinearVelocity, r.CFrame.p
		assert(v.X == v.X and p.X == p.X, "NaN en " .. u.nombre)
		local dir = h.dir or v3()
		if u.jugador then
			local giro = m:GetAttribute("Rodando")
			if giro then dir = (r.CFrame.LookVector * v3(1, 0, 1)).Unit
				if TIMON then local falta = math.atan2(dir:Cross(TIMON).Y, dir:Dot(TIMON)) local tope = math.rad(giro) * dt dir = CFrame.Angles(0, math.clamp(falta, -tope, tope), 0):VectorToWorldSpace(dir) end
			else dir = QUIERE or v3() end
		elseif h.meta then local d = (h.meta - p) * v3(1, 0, 1) if d.Magnitude < 1 then h.meta = nil dir = v3() else dir = d.Unit end end
		local suelo = p.Y <= alto + 0.05
		local e = empujon[r]
		if e and T.now < e.hasta then v = v3(e.v.X, v.Y, e.v.Z)
		elseif suelo and v.Y <= 0.1 then local q = dir * h.WalkSpeed local k = math.min(1, dt * 12) v = v3(v.X + (q.X - v.X) * k, 0, v.Z + (q.Z - v.Z) * k) end
		if not suelo or v.Y > 0.1 then v = v3(v.X, v.Y - 196.2 * dt, v.Z) end
		local paso = v * v3(dt, 0, dt)
		if paso.Magnitude > 0 and workspace:Raycast(p, paso + paso.Unit * 1.1 * s) and workspace:Raycast(p, paso + paso.Unit * 1.1 * s).Normal.Y == 0 then paso = v3() v = v3(0, v.Y, 0) end
		p += paso + v3(0, v.Y * dt, 0)
		if p.Y < alto then p = v3(p.X, alto, p.Z) v = v3(v.X, 0, v.Z) end
		r.__p.AssemblyLinearVelocity = v
		if dir.Magnitude > 0.1 then r.CFrame = CFrame.lookAt(p, p + dir) else r.CFrame = r.CFrame.Rotation + p end
		local k = m:FindFirstChild('Casco') if k then k.CFrame = r.CFrame * CASCO[k] end
	end
end
local tPensar, CLIENTE = 0, false
local function avanzar(segs, cada)
	local fin = T.now + segs
	while T.now < fin - 1e-6 do
		T.now += 1 / 60
		local ya = {}
		for i = #cola, 1, -1 do if cola[i].t <= T.now then table.insert(ya, cola[i]) table.remove(cola, i) end end
		table.sort(ya, function(a, b) return a.t < b.t end)
		for _, x in ya do x.f() end
		RunS.Heartbeat:Fire(1 / 60)
		if CLIENTE then for n, f in pasosRender do local ok, e = pcall(f, 1 / 60) if not ok then fallo("render " .. n .. ": " .. e) end end end
		tPensar += 1 / 60
		if tPensar > 0.1 then tPensar = 0 for _, u in table.clone(unidades) do if u.tipo == "maniqui" then local ok, e = pcall(Lab.pensar, u) if not ok then fallo("pensar " .. e) end end end end
		fisica(1 / 60)
		if cada then cada() end
	end
end
-- jugadora
local function nacer(especie, forma, pos, mira)
	if JUG.Character and unidades[JUG.Character] then unidades[JUG.Character].muerta = true JUG.Character:Destroy() end
	JUG:SetAttribute("LabSinEsperas", nil) JUG:SetAttribute("Especie", especie)
	local m = Cuerpos.base("yo") m.Parent = vivos JUG.Character = m
	local u = registrar(m, { tipo = "jugador", colonia = 1, jugador = JUG, nombre = "yo", forma = 1, prueba = true })
	m:PivotTo(CFrame.lookAt(C0 + pos + v3(0, 4, 0), C0 + pos + v3(0, 4, 0) + (mira or v3(0, 0, -1))))
	u.hum.Died:Once(function() alMorir(u) end)
	Lab.vestirJugador(JUG, u, forma)
	QUIERE, TIMON = nil, nil
	return u
end
-- enemigas y aliadas de laboratorio: se sacan de los muñecos que ya hay
local function limpiar() for _, u in table.clone(unidades) do if u.tipo == "maniqui" and not u.reina then u.muerta = true u.retirado = true u.modelo:Destroy() end end end
local crear
local function otra(especie, forma, pos, colonia, ia, mira)
	-- A.invocar crea unidades: la usamos con una dueña falsa
	local falsa = { especie = Lab.Especies[especie], colonia = colonia or 2, raiz = { CFrame = CFrame.lookAt(v3(), mira or v3(0, 0, 1)), Position = v3() }, estados = {}, golpes = {}, modelo = nuevo("Model"), hum = { Health = 0 } }
	local u = A.invocar(falsa, { especie = especie, forma = forma, pos = C0 + pos, dura = 9999, ia = ia or "quieta" })
	u.cria, u.amo = nil, nil
	return u
end
