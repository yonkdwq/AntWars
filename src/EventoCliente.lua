-- LocalScript en StarterPlayerScripts. Lo que se ve del evento de cada mapa: la cuenta regresiva, el río crecido, la tormenta de arena y las migajas.
-- Las reglas las lleva EventosMapa.lua en el servidor; aquí solo se dibuja. La niebla de la tormenta la pone Cielo.lua (atributo "Velo" de Lighting).
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local L = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local Config = require(RS:WaitForChild("Config"))
local QUE, B, R2 = Config.EVENTO, Config.BLOQUE, math.sqrt(2)
if not QUE then return end
local yo = Players.LocalPlayer

local function en(u, v, y) return Vector3.new((u + v) / R2 * B, y, (u - v) / R2 * B) end
local function pieza(padre, nombre, tam, color, transparente)
	local p = Instance.new("Part")
	p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = nombre, true, false, false, false, false
	p.Material, p.Size, p.Color, p.Transparency = Enum.Material.SmoothPlastic, tam, color, transparente or 0
	p.Parent = padre
	return p
end
-- segundos desde que empezó el último, o nil
local function pasa()
	local desde = RS:GetAttribute("EventoDesde")
	return if desde and RS:GetAttribute("Fase") == "jugando" then workspace:GetServerTimeNow() - desde else nil
end
local carpeta = Instance.new("Folder")
carpeta.Name = "Evento"
carpeta.Parent = workspace

---------------------------------------------------------------- cuenta regresiva: chiquita, entre el reloj y los avisos
do
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.ResetOnSpawn = "CuentaEvento", false
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency, l.Font, l.TextSize, l.TextStrokeTransparency = 1, Enum.Font.GothamBold, 12, 0.5
	l.AnchorPoint, l.Position, l.Size, l.Visible = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 27), UDim2.fromOffset(220, 13), false
	l.TextColor3 = Color3.fromRGB(255, 232, 170)
	l.Parent = gui
	gui.Parent = yo:WaitForChild("PlayerGui")
	local nombre = ({ rio = "CRECE EL RÍO", termitas = "SALEN LAS TERMITAS", arena = "TORMENTA DE ARENA", migajas = "CAEN MIGAJAS" })[QUE]
	local function poner()
		local falta = RS:GetAttribute("EventoEn")
		l.Visible = falta ~= nil and yo:GetAttribute("Colonia") ~= nil and not yo:GetAttribute("Pruebas") and RS:GetAttribute("Fase") == "jugando"
		if falta then l.Text = ("%s EN %d"):format(nombre, falta) end
	end
	RS:GetAttributeChangedSignal("EventoEn"):Connect(poner)
	RS:GetAttributeChangedSignal("Fase"):Connect(poner)
	poner()
end

---------------------------------------------------------------- río: tablas de agua que suben juntas, y espuma que corre
if QUE == "rio" then
	local tablas, sitios, espuma = {}, {}, {}
	local tiras, cauce = Config.RIO_CRECE.tiras()
	local giro = CFrame.Angles(0, math.pi / 4, 0)
	local azar = Random.new(4)
	local function llenar()
		for n, q in tiras do
			table.insert(tablas, pieza(carpeta, "Agua", Vector3.new(q[4] * B, 0.5, q[3] * B), if n % 2 == 0 then Color3.fromRGB(82, 148, 156) else Color3.fromRGB(88, 156, 163), 0.16))
			sitios[n] = q
		end
		for n = 1, 16 do
			table.insert(espuma, { p = pieza(carpeta, "Espuma", Vector3.new(azar:NextNumber(5, 14), 0.2, azar:NextNumber(0.6, 1.3)), Color3.fromRGB(205, 232, 228), 0.4), v = azar:NextNumber(-36, 24), lado = azar:NextNumber(-3.8, 3.8), corre = azar:NextNumber(1.1, 1.9) })
		end
	end
	local quieta, ultima = false, 0
	RunService.Heartbeat:Connect(function()
		local t = pasa()
		if not t then
			if #tablas > 0 then
				carpeta:ClearAllChildren()
				table.clear(tablas)
				table.clear(espuma)
				quieta = false
			end
			return
		end
		if os.clock() - ultima < 1 / 30 then return end
		local dt = math.min(os.clock() - ultima, 0.2)
		ultima = os.clock()
		if #tablas == 0 then llenar() end
		local nivel = Config.crecida(t)
		if not quieta then -- al llegar arriba ya no se tocan
			local cf = {}
			for n, q in sitios do cf[n] = CFrame.new(en(q[1], q[2], nivel - 0.25)) * giro end
			workspace:BulkMoveTo(tablas, cf, Enum.BulkMoveMode.FireCFrameChanged)
			quieta = t > Config.EVENTOS.rio.sube
		end
		if workspace.CurrentCamera.CFrame.Position.Y < -12 then return end -- desde abajo no se ve
		local partes, cf = {}, {}
		for n, e in espuma do
			e.v -= e.corre * dt * (if quieta then 1 else 2)
			if e.v < -38 then e.v = 24 end
			local pend = cauce(e.v + 0.5) - cauce(e.v - 0.5)
			partes[n], cf[n] = e.p, CFrame.new(en(cauce(e.v) + e.lado, e.v, nivel + 0.08)) * giro * CFrame.Angles(0, -math.atan(pend), 0)
		end
		workspace:BulkMoveTo(partes, cf, Enum.BulkMoveMode.FireCFrameChanged)
	end)
end

---------------------------------------------------------------- arena
-- Se arma con pocas piezas: un frente de 27 cubos que se acerca, 6 tablas alrededor de la cámara que tapan el cielo,
-- 28 nubes de humo (una calcomanía cada una) que giran alrededor de tu hormiga en tres anillos, 40 rachas de arena que pasan volando,
-- cortinas en las bocas para verla desde adentro, y un emisor de unas 15 partículas
if QUE == "arena" then
	local A, AVISO = Config.EVENTOS.arena, Config.EVENTOS.aviso
	local DURA = A.entra + A.densa + A.sale
	local CLARO, MEDIO, OSCURO = Color3.fromRGB(226, 188, 134), Color3.fromRGB(205, 162, 108), Color3.fromRGB(178, 134, 88)
	local frente, caja, cortinas, nubes, rachas, bruma, azar = nil, nil, nil, nil, nil, nil, Random.new(7)
	local VIENTO = en(0.35, -1, 0).Unit
	local TONOS = { Color3.fromRGB(222, 178, 118), Color3.fromRGB(190, 143, 90), Color3.fromRGB(160, 116, 72), Color3.fromRGB(132, 94, 60) }
	-- studs hasta tu hormiga, nubes, tamaño, qué tanto tapan y vueltas (radianes por segundo)
	local ANILLOS = { { r = 21, n = 8, ancho = 36, alto = 24, tapa = 0.55, gira = 0.7 }, { r = 33, n = 10, ancho = 46, alto = 40, tapa = 0.8, gira = 0.45 }, { r = 47, n = 10, ancho = 64, alto = 66, tapa = 0.95, gira = 0.28 } }
	local function armar()
		frente, caja, cortinas = {}, {}, {}
		for capa = 1, 3 do
			for c = -4, 4 do
				local tam = Vector3.new(azar:NextNumber(100, 135), azar:NextNumber(150, 215) + capa * 22, 34)
				table.insert(frente, { p = pieza(carpeta, "Frente", tam, ({ MEDIO, OSCURO, OSCURO:Lerp(Color3.new(), 0.16) })[capa], ({ 0.4, 0.2, 0.05 })[capa]), u = c * 14.5 + azar:NextNumber(-2, 2), atras = (capa - 1) * 5.5 + azar:NextNumber(0, 2.5), alto = tam.Y / 2 - 22, fase = azar:NextNumber(0, 6) })
			end
		end
		for _, d in { Vector3.xAxis, -Vector3.xAxis, Vector3.yAxis, -Vector3.yAxis, Vector3.zAxis, -Vector3.zAxis } do
			local a = Vector3.new(math.abs(d.X), math.abs(d.Y), math.abs(d.Z))
			table.insert(caja, { p = pieza(carpeta, "Cielo", Vector3.one * 324 - a * 320, CLARO, 1), d = d * 160 })
		end
		for _, r in Config.RAMPAS do
			for c = 1, 2 do
				local abajo, arriba = Config.punto(c, r.a[1], r.a[2], 0), Config.punto(c, r.b[1], r.b[2], 0)
				local dir = (arriba - abajo).Unit
				for n = 1, 3 do
					local pos = arriba + dir * (n * 7) + Vector3.new(0, 10, 0)
					table.insert(cortinas, { p = pieza(carpeta, "Cortina", Vector3.new(64, 46, 2), ({ MEDIO, CLARO, OSCURO })[n], 1), cf = CFrame.lookAt(pos, pos + dir), n = n })
				end
			end
		end
		nubes, rachas = {}, {}
		for _, a in ANILLOS do
			for n = 1, a.n do
				local ancho, alto = a.ancho * azar:NextNumber(0.85, 1.25), a.alto * azar:NextNumber(0.75, 1.3)
				local p = pieza(carpeta, "Nube", Vector3.new(ancho, alto, 0.2), CLARO, 1)
				local d = Instance.new("Decal")
				d.Texture, d.Face, d.Color3, d.Transparency = "rbxasset://textures/particles/smoke_main.dds", Enum.NormalId.Back, TONOS[azar:NextInteger(1, #TONOS)], 1 -- la cara que ve a tu hormiga
				d.Parent = p
				table.insert(nubes, { p = p, d = d, a = a, ang = (n + azar:NextNumber(-0.3, 0.3)) / a.n * 2 * math.pi, y = alto * 0.3, fase = azar:NextNumber(0, 6) })
			end
		end
		for n = 1, 40 do
			local grueso = azar:NextNumber(0.12, 0.34)
			table.insert(rachas, { p = pieza(carpeta, "Racha", Vector3.new(grueso, grueso, azar:NextNumber(3, 9)), TONOS[n % 4 + 1]:Lerp(Color3.new(1, 0.95, 0.82), 0.35), 1), x = azar:NextNumber(-45, 45), y = azar:NextNumber(0, 1) ^ 1.6 * 26 - 1, z = azar:NextNumber(0, 110), vel = azar:NextNumber(85, 140), fase = azar:NextNumber(0, 6) })
		end
		bruma = pieza(carpeta, "Bruma", Vector3.new(80, 26, 20), CLARO, 1)
		local humo = Instance.new("ParticleEmitter")
		humo.Name, humo.Texture = "Humo", "rbxasset://textures/particles/smoke_main.dds"
		humo.Color, humo.LightInfluence = ColorSequence.new(CLARO), 0.7
		humo.Size = NumberSequence.new(9, 16)
		humo.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.4, 0.72), NumberSequenceKeypoint.new(1, 1) })
		humo.Rate, humo.Lifetime, humo.Rotation = 10, NumberRange.new(1, 1.5), NumberRange.new(0, 360)
		humo.Speed, humo.Acceleration, humo.Enabled = NumberRange.new(0), VIENTO * 60, false
		humo.Parent = bruma
	end
	local function quitar()
		carpeta:ClearAllChildren()
		frente, caja, cortinas, nubes, rachas, bruma = nil, nil, nil, nil, nil, nil
	end
	local anterior, vista, vivas = nil, 0, false
	RunService:BindToRenderStep("TormentaDeArena", Enum.RenderPriority.Camera.Value + 1, function()
		local t, falta = pasa(), RS:GetAttribute("EventoEn")
		if falta and RS:GetAttribute("Fase") == "jugando" then
			-- EventoEn cambia una vez por segundo: entre uno y otro se cuenta aquí
			if falta ~= anterior then anterior, vista = falta, os.clock() end
			t = -falta + math.min(1, os.clock() - vista)
		elseif not t or t > DURA then
			if frente then quitar() end
			return
		end
		if not frente then armar() end
		local camara, k = workspace.CurrentCamera, Config.tormenta(t)
		local ojo, velo, adentro = camara.CFrame.Position, L:GetAttribute("Velo") or 0, 1 - (L:GetAttribute("Afuera") or 1)
		-- el frente viene de un costado: las dos colonias lo ven llegar a la misma distancia
		local partes, cf = {}, {}
		if frente[1].p.Parent then
			if t > A.entra + 0.5 then
				for _, f in frente do f.p:Destroy() end
			else
				local v = if t < 0 then 36 - t / AVISO * 62 else 36 - t / A.entra * 70
				for n, f in frente do
					partes[n] = f.p
					cf[n] = CFrame.new(en(f.u, v + f.atras, f.alto + math.sin(t * 1.3 + f.fase) * 5)) * CFrame.Angles(0, -math.pi / 4 + math.sin(t * 0.7 + f.fase) * 0.09, math.sin(t + f.fase) * 0.05)
				end
			end
		end
		local tapa = math.clamp((velo - 0.3) / 0.45, 0, 1)
		for _, q in caja do
			q.p.Transparency = 1 - tapa
			if tapa > 0 then
				q.p.Color = L.FogColor
				table.insert(partes, q.p)
				table.insert(cf, CFrame.new(ojo + q.d))
			end
		end
		for _, q in cortinas do
			local deja = 1 - k * math.clamp(adentro * 1.6 - 0.3, 0, 1) * ({ 0.45, 0.6, 0.95 })[q.n]
			q.p.Transparency = deja
			if deja < 1 then
				table.insert(partes, q.p)
				table.insert(cf, q.cf * CFrame.new(math.sin(t * 2.2 + q.n * 2) * 5, math.sin(t * 3.1 + q.n) * 2, 0))
			end
		end
		-- nubes de arena que giran alrededor de tu hormiga, en tres anillos de tonos distintos. Las que quedan entre ella y la cámara no se ven
		if tapa > 0 or vivas then
			vivas = tapa > 0 -- un cuadro más después de apagarse, para que ninguna se quede a medias
			local yo, mira = camara.Focus.Position, camara.CFrame.LookVector * Vector3.new(1, 0, 1)
			mira = if mira.Magnitude > 0.05 then mira.Unit else Vector3.zAxis
			for _, q in nubes do
				local ang = q.ang + t * q.a.gira
				local hacia = Vector3.new(math.cos(ang), 0, math.sin(ang))
				local rafaga = 0.86 + 0.14 * math.sin(t * 2.3 + q.fase)
				q.d.Transparency = 1 - q.a.tapa * rafaga * tapa * math.clamp((hacia:Dot(mira) + 0.3) / 0.4, 0, 1)
				local pos = yo + hacia * (q.a.r + math.sin(t * 1.1 + q.fase) * 2.5) + Vector3.new(0, q.y + math.sin(t * 1.7 + q.fase) * 3, 0)
				table.insert(partes, q.p)
				table.insert(cf, CFrame.lookAt(pos, pos + hacia) * CFrame.Angles(0, 0, math.sin(t * 0.9 + q.fase) * 0.25))
			end
			-- arena que pasa volando con el viento
			local lado = VIENTO:Cross(Vector3.yAxis)
			for _, q in rachas do
				local z = (q.z + t * q.vel) % 110
				q.p.Transparency = 1 - 0.75 * tapa * math.min(1, z / 20, (110 - z) / 20)
				local pos = yo + VIENTO * (z - 55) + lado * (q.x + math.sin(t * 3 + q.fase) * 1.5) + Vector3.new(0, q.y + math.sin(t * 5 + q.fase) * 0.8, 0)
				table.insert(partes, q.p)
				table.insert(cf, CFrame.lookAt(pos, pos + VIENTO + Vector3.new(0, math.cos(t * 5 + q.fase) * 0.08, 0)))
			end
		end
		-- el humo va detrás de tu hormiga, nunca entre ella y la cámara
		table.insert(partes, bruma)
		table.insert(cf, camara.CFrame * CFrame.new(0, 0, -(camara.Focus.Position - ojo).Magnitude - 32))
		workspace:BulkMoveTo(partes, cf, Enum.BulkMoveMode.FireCFrameChanged)
		bruma.Humo.Enabled = velo > 0.3
	end)
end

---------------------------------------------------------------- migajas: caen del cielo y una luz las señala mientras nadie se las lleve
if QUE == "migajas" then
	local CAE, ALTO = Config.EVENTOS.migajas.cae, 110
	local cayendo = {}
	local function nueva(m)
		if not m:IsA("Model") then return end
		task.wait() -- que terminen de llegar sus piezas
		local t = pasa()
		local base = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart")
		if not base then return end
		local luz = pieza(m, "Luz", Vector3.new(2.2, 70, 2.2), Color3.fromRGB(255, 243, 200), 0.78)
		luz.Material = Enum.Material.Neon
		luz.CFrame = CFrame.new(base.Position + Vector3.new(0, 38, 0))
		if not t or t > CAE then return end
		local q = { partes = {}, cf = {}, desde = os.clock() - t }
		for _, p in m:GetChildren() do
			if p.Name == "Pan" then table.insert(q.partes, p) table.insert(q.cf, p.CFrame) end
		end
		cayendo[m] = q
	end
	RunService.Heartbeat:Connect(function()
		for m, q in cayendo do
			local s = math.min((os.clock() - q.desde) / CAE, 1)
			if not m.Parent then cayendo[m] = nil continue end
			-- cae acelerando y al tocar el piso da un brinquito
			local alto = if s < 0.82 then ALTO * (1 - (s / 0.82) ^ 2) else 3 * math.sin((s - 0.82) / 0.18 * math.pi)
			local cf = {}
			for n, c in q.cf do cf[n] = c + Vector3.new(0, alto, 0) end
			workspace:BulkMoveTo(q.partes, cf, Enum.BulkMoveMode.FireCFrameChanged)
			if s == 1 then cayendo[m] = nil end
		end
	end)
	local todas = workspace:WaitForChild("Migajas")
	todas.ChildAdded:Connect(nueva)
	for _, m in todas:GetChildren() do task.spawn(nueva, m) end
end
