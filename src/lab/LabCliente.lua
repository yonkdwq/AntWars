-- LABORATORIO (se puede borrar entero). LocalScript en StarterPlayerScripts.
-- Botones de habilidades, poses y efectos de las especies, y el menú de la zona de pruebas.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local CollectionService = game:GetService("CollectionService")
local Config = require(RS:WaitForChild("Config"))
local Sonidos = require(RS:WaitForChild("Sonidos"))
local Dibujitos = require(RS:WaitForChild("Dibujitos"))
local Vista = require(RS:WaitForChild("Vista")) -- lo lejano que no se ve no se anima
local yo = Players.LocalPlayer
while not yo:GetAttribute("Colonia") do yo:GetAttributeChangedSignal("Colonia"):Wait() end
local enPruebas = yo:GetAttribute("Pruebas") == true -- en la partida normal solo se usan los botones de habilidad, las poses y los efectos
local R = RS:WaitForChild("Remotos")
local Pide, Fx, Mover = R:WaitForChild("LabPide"), R:WaitForChild("LabFx"), R:WaitForChild("LabMover")

local Especies, orden = {}, {}
for _, m in RS:WaitForChild("Especies"):GetChildren() do
	local ok, e = pcall(require, m)
	if ok and type(e) == "table" then
		e.id = m.Name
		Especies[m.Name] = e
		table.insert(orden, m.Name)
	end
end
local EN_JUEGO = Config.PRUEBAS.enJuego
table.sort(orden, function(a, b) -- primero las que sí están en el juego; en cada grupo, por rol
	local x, y = Especies[a], Especies[b]
	if (EN_JUEGO[a] or false) ~= (EN_JUEGO[b] or false) then return EN_JUEGO[a] == true end
	return if x.rol == y.rol then a < b else x.rol < y.rol
end)

local ROLES = { Tanque = 0x5B7FC7, Cazadora = 0xC7503F, Asesina = 0x8A4FC0, Apoyo = 0x4FAE6A, Tiradora = 0xC9A227, Invocadora = 0xB8683A, Control = 0x3FA7A0 }
local function hex(n) return Color3.fromHex(string.format("%06X", n)) end
local function colorRol(r) return hex(ROLES[r] or 0x888888) end

-- los números de la especie, para que el cliente muerda al mismo ritmo y distancia que revisa el servidor
local BASE = {}
for i, f in Config.FORMAS do BASE[i] = table.clone(f) end
local function ponerNumeros()
	local e = Especies[yo:GetAttribute("Especie") or ""]
	for i, f in Config.FORMAS do
		for k, v in BASE[i] do f[k] = v end
		for k, v in (e and e.stats) or {} do
			if type(BASE[i][k]) == "number" then f[k] = BASE[i][k] * v end
		end
		f.vida = math.round(f.vida)
		for k, v in (e and e.formas and e.formas[i]) or {} do f[k] = v end
	end
end
yo:GetAttributeChangedSignal("Especie"):Connect(ponerNumeros)
ponerNumeros()

---------------------------------------------------------------- efectos
local cosas = Instance.new("Folder")
cosas.Name = "LabEfectos"
cosas.Parent = workspace
local azar = Random.new()
local C = { azar = azar, carpeta = cosas }
local piezas = 0
-- con muchas hormigas juntas se tapaba lo importante: los efectos chicos de las demás salen con menos cubitos
local TOPE = if UIS.TouchEnabled then 300 else 500 -- cubitos a la vez; pasando de ahí ya no salen efectos chicos
local calma, yoEstoy = 1, nil -- parte de los cubitos que sale, y dónde ando
task.spawn(function()
	while task.wait(0.4) do
		local r = yo.Character and yo.Character:FindFirstChild("HumanoidRootPart")
		yoEstoy = r and r.Position
		local centro, n = yoEstoy or workspace.CurrentCamera.CFrame.Position, 0
		for _, m in CollectionService:GetTagged("Hormiga") do
			local q = m:FindFirstChild("HumanoidRootPart")
			if q and m:IsDescendantOf(workspace) and (q.Position - centro).Magnitude < 70 then n += 1 end
		end
		calma = math.clamp(1 - (n - 5) * 0.07, 0.35, 1) -- 5 o menos: completos; desde 15: un tercio
	end
end)
-- cuántos cubitos de "n" salen. Lo que pasa pegado a ti sale completo
function C.pocos(n, pos)
	if pos and yoEstoy and (pos - yoEstoy).Magnitude < 10 then return n end
	return math.max(1, math.round(n * calma))
end
-- caja de adorno sin choque. props como en Instance; dura en segundos
function C.pieza(props, dura)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Material = Enum.Material.SmoothPlastic
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	for k, v in props do p[k] = v end
	piezas += 1
	p.Destroying:Once(function() piezas -= 1 end)
	p.Parent = cosas
	if dura then game.Debris:AddItem(p, dura) end
	return p
end
function C.tween(o, t, props, estilo, dir) 
	local w = TweenService:Create(o, TweenInfo.new(t, Enum.EasingStyle[estilo or "Quad"], Enum.EasingDirection[dir or "Out"]), props)
	w:Play()
	return w
end
-- fn(k, dt) en cada cuadro, k de 0 a 1
function C.cuadros(dura, fn, alFinal)
	local t0 = os.clock()
	local c
	c = RunService.Heartbeat:Connect(function(dt)
		local k = math.min(1, (os.clock() - t0) / dura)
		local ok = pcall(fn, k, dt)
		if k >= 1 or not ok then
			c:Disconnect()
			if alFinal then alFinal() end
		end
	end)
end
function C.sonido(nombre, pos, tono) Sonidos.tocar(nombre, pos, tono) end
local temblor = 0
function C.temblar(fuerza, pos)
	local r = yo.Character and yo.Character:FindFirstChild("HumanoidRootPart")
	local k = if pos and r then math.clamp(1 - (r.Position - pos).Magnitude / 80, 0, 1) else 1
	temblor = math.max(temblor, fuerza * k)
end
function C.raiz(modelo) return modelo and modelo:FindFirstChild("HumanoidRootPart") end
-- qué tan transparente ve esta pantalla lo que esa hormiga trae encima (campo "claro" de su especie), y en qué grupo de piezas. nil = normal
function C.claro(m)
	local e = Especies[m:GetAttribute("Especie") or ""]
	local claro = e and e.claro
	if not claro then return nil end
	if m == yo.Character then return claro.mia, claro.grupo end
	local c = m:GetAttribute("Colonia")
	if c and c == yo:GetAttribute("Colonia") then return claro.aliada, claro.grupo end
	return nil
end

local BLANCO = Color3.new(1, 1, 1)
local efectos = {}
C.efectos = efectos
-- cubitos que salen volando. pos, color, n, fuerza, tam, dura, neon. fuerte = es importante: sale aunque haya muchos
function efectos.estallido(p)
	if piezas > TOPE and not p.fuerte then return end
	for _ = 1, if p.fuerte then p.n or 12 else C.pocos(p.n or 12, p.pos) do
		local t = (p.tam or 0.7) * azar:NextNumber(0.6, 1.4)
		local col = if type(p.color) == "table" then p.color[azar:NextInteger(1, #p.color)] else p.color or BLANCO
		local q = C.pieza({ Size = Vector3.one * t, Color = col, Position = p.pos, Orientation = Vector3.new(azar:NextNumber(0, 90), azar:NextNumber(0, 90), 0), Material = if p.neon then Enum.Material.Neon else Enum.Material.SmoothPlastic })
		local f = p.fuerza or 22
		local v = Vector3.new(azar:NextNumber(-1, 1), azar:NextNumber(0.2, 1.1), azar:NextNumber(-1, 1)) * f
		local o = p.pos
		local dura = (p.dura or 0.6) * azar:NextNumber(0.8, 1.2)
		C.cuadros(dura, function(k)
			local s = k * dura
			q.Position = o + v * s - Vector3.new(0, 45 * s * s, 0)
			q.Size = Vector3.one * t * (1 - k * 0.8)
		end, function() q:Destroy() end)
	end
end
function efectos.polvo(p) efectos.estallido({ pos = p.pos, n = p.n or 8, color = p.color or Color3.fromRGB(150, 125, 95), fuerza = p.fuerza or 13, tam = p.tam or 0.9, dura = 0.7 }) end
-- aro de cubos que crece por el piso. pos, radio, color, dura
function efectos.anillo(p)
	local picos = C.rival(p.colonia)
	local color = if picos then C.bando(p.colonia) else p.color or BLANCO -- la de tu equipo, con su color de siempre; la rival, roja y con picos
	if piezas > TOPE and not p.fuerte then return end
	local n = math.clamp(math.floor(p.radio * 2.2), 10, 40)
	local tam = p.tam or math.clamp(p.radio / 12, 0.5, 1.6)
	local qs = {}
	for i = 1, n do qs[i] = C.pieza({ Size = if picos and i % 2 == 0 then Vector3.new(tam, tam * 3, tam) else Vector3.one * tam, Color = color, Material = if p.neon == false then Enum.Material.SmoothPlastic else Enum.Material.Neon, Position = p.pos }) end
	C.cuadros(p.dura or 0.45, function(k)
		local r = p.radio * (1 - (1 - k) ^ 2)
		for i, q in qs do
			local a = i / n * math.pi * 2
			q.CFrame = CFrame.new(p.pos + Vector3.new(math.cos(a) * r, 0.4 + math.sin(k * math.pi) * (p.alto or 1), math.sin(a) * r)) * CFrame.Angles(0, -a, 0)
			q.Transparency = k * k
		end
	end, function() for _, q in qs do q:Destroy() end end)
end
-- aviso en el piso antes del golpe: círculo que se llena. pos, radio, color, dura
function efectos.aviso(p)
	local borde = C.pieza({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.12, p.radio * 2, p.radio * 2), CFrame = CFrame.new(p.pos + Vector3.new(0, 0.1, 0)) * CFrame.Angles(0, 0, math.pi / 2), Color = p.color or Color3.fromRGB(255, 80, 60), Transparency = 0.8 }, p.dura)
	local dentro = C.pieza({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.16, 0.5, 0.5), CFrame = borde.CFrame, Color = p.color or Color3.fromRGB(255, 80, 60), Transparency = 0.72 }, p.dura)
	C.tween(dentro, p.dura, { Size = borde.Size + Vector3.new(0.04, 0, 0) }, "Linear")
end
-- abanico de cubos hacia el frente. pos, dir, largo, grados, color, dura, n
function efectos.cono(p)
	if piezas > TOPE then return end
	local base = CFrame.lookAt(p.pos, p.pos + p.dir)
	for _ = 1, C.pocos(p.n or 26, p.pos) do
		local a = math.rad(azar:NextNumber(-0.5, 0.5) * (p.grados or 60))
		local d = (base * CFrame.Angles(0, a, 0)).LookVector
		local lejos, t = p.largo * azar:NextNumber(0.5, 1), (p.tam or 0.8) * azar:NextNumber(0.6, 1.5)
		local col = if type(p.color) == "table" then p.color[azar:NextInteger(1, #p.color)] else p.color or BLANCO
		local q = C.pieza({ Size = Vector3.one * t, Color = col, Position = p.pos, Material = if p.neon then Enum.Material.Neon else Enum.Material.SmoothPlastic })
		local arco = azar:NextNumber(0.5, 2.5) * (p.alto or 1)
		task.delay(azar:NextNumber(0, 0.12), function()
			C.cuadros((p.dura or 0.5) * azar:NextNumber(0.8, 1.2), function(k)
				q.Position = p.pos + d * lejos * (1 - (1 - k) ^ 2) + Vector3.new(0, math.sin(k * math.pi) * arco - k * 1, 0)
				q.Size = Vector3.one * t * (1 + k * 0.8)
				q.Transparency = k * k
			end, function() q:Destroy() end)
		end)
	end
end
-- rayo o hilo recto entre dos puntos. de, a, color, grosor, dura
function efectos.linea(p)
	local d = p.a - p.de
	if d.Magnitude < 0.1 then return end
	local g = p.grosor or 0.4
	local q = C.pieza({ Size = Vector3.new(g, g, d.Magnitude), CFrame = CFrame.lookAt((p.a + p.de) / 2, p.a), Color = p.color or BLANCO, Material = if p.neon == false then Enum.Material.SmoothPlastic else Enum.Material.Neon })
	C.tween(q, p.dura or 0.3, { Size = Vector3.new(0.05, 0.05, d.Magnitude), Transparency = 1 })
	game.Debris:AddItem(q, p.dura or 0.3)
end
-- hilo vivo entre dos hormigas. a, b (modelos), color, grosor, dura
function efectos.lazo(p)
	local q = C.pieza({ Color = p.color or BLANCO, Material = if p.neon == false then Enum.Material.SmoothPlastic else Enum.Material.Neon, Size = Vector3.one * 0.1 })
	C.cuadros(p.dura or 1, function()
		local a, b = C.raiz(p.a), C.raiz(p.b)
		if not a or not b then error("ya no") end
		local d = b.Position - a.Position
		q.Size = Vector3.new(p.grosor or 0.3, p.grosor or 0.3, d.Magnitude)
		q.CFrame = CFrame.lookAt((a.Position + b.Position) / 2, b.Position)
	end, function() q:Destroy() end)
end
-- tajo: media luna frente a la hormiga. modelo, color, tam
function efectos.tajo(p)
	local r = C.raiz(p.modelo)
	if not r then return end
	local s = (p.modelo:GetAttribute("Escala") or 1) * (p.tam or 1)
	for i = -4, 4 do
		local q = C.pieza({ Size = Vector3.new(0.9, 0.25, 0.5) * s, Color = p.color or BLANCO, Material = Enum.Material.Neon, CFrame = r.CFrame * CFrame.Angles(0, -i * 0.2, 0) * CFrame.new(0, 0.3 * s, -4.2 * s) })
		C.tween(q, 0.25, { Transparency = 1, Size = Vector3.new(1.3, 0.05, 0.1) * s, CFrame = q.CFrame * CFrame.new(0, 0, -1.4 * s) })
		game.Debris:AddItem(q, 0.26)
	end
end
-- cubitos que suben alrededor de una hormiga (cura, furia, armadura). modelo, color, n, dura
function efectos.aura(p)
	local s = p.modelo and p.modelo:GetAttribute("Escala") or 1
	local suya = C.raiz(p.modelo)
	local n = C.pocos(p.n or 10, suya and suya.Position)
	for i = 1, n do
		task.delay(i * (p.dura or 0.7) / n * 0.6, function()
			local r = C.raiz(p.modelo)
			if not r then return end
			local a, d = azar:NextNumber(0, 6.28), azar:NextNumber(1, 2.4) * s
			local q = C.pieza({ Size = Vector3.one * 0.4 * (p.tam or 1) * math.sqrt(s), Transparency = p.alfa or 0, Color = p.color or BLANCO, Material = Enum.Material.Neon, Position = r.Position + Vector3.new(math.cos(a) * d, -1 * s, math.sin(a) * d) })
			C.tween(q, 0.7, { Position = q.Position + Vector3.new(0, 3.5 * s, 0), Transparency = 1 })
			game.Debris:AddItem(q, 0.7)
		end)
	end
end
-- deja figuras fantasma detrás al moverse rápido. modelo, color, dura
function efectos.estela(p)
	local t0 = os.clock()
	task.spawn(function()
		while os.clock() - t0 < (p.dura or 0.4) and p.modelo and p.modelo.Parent and piezas < 450 do
			for _, q in p.modelo:GetChildren() do
				if q:GetAttribute("Visual") and q.Transparency < 0.9 and q.Size.Magnitude > 1.1 * (p.modelo:GetAttribute("Escala") or 1) then
					local f = C.pieza({ Size = q.Size, CFrame = q.CFrame, Color = p.color or BLANCO, Transparency = 0.55, Material = Enum.Material.Neon })
					C.tween(f, 0.3, { Transparency = 1 })
					game.Debris:AddItem(f, 0.3)
				end
			end
			task.wait(0.07)
		end
	end)
end
function efectos.temblor(p) C.temblar(p.fuerza or 1, p.pos) end
function efectos.sonido(p) Sonidos.tocar(p.nombre, p.pos, p.tono) end
local dichos = {} -- [texto] = { cuándo, dónde }: el mismo aviso en el mismo lugar no se repite seguido
local function flotante(pos, t, color, tam)
	if yoEstoy and (pos - yoEstoy).Magnitude > 45 then return end
	local d = dichos[t]
	if d and t:sub(1, 1) ~= "+" and os.clock() - d[1] < 1.2 and (d[2] - pos).Magnitude < 8 then return end
	dichos[t] = { os.clock(), pos }
	if UIS.TouchEnabled then tam = (tam or 20) * 0.75 end
	local q = C.pieza({ Size = Vector3.one * 0.1, Transparency = 1, Position = pos }, 1.2)
	local b = Instance.new("BillboardGui")
	b.Size, b.AlwaysOnTop, b.Adornee = UDim2.fromOffset(260, 34), true, q
	b.Parent = q
	local l = Instance.new("TextLabel")
	l.Size, l.BackgroundTransparency, l.Font, l.TextSize = UDim2.fromScale(1, 1), 1, Enum.Font.GothamBold, tam or 20
	l.Text, l.TextColor3, l.TextStrokeTransparency = t, color or BLANCO, 0.3
	l.Parent = b
	C.tween(q, 1.1, { Position = pos + Vector3.new(0, 4, 0) })
	C.tween(l, 1.1, { TextTransparency = 1, TextStrokeTransparency = 1 }, "Quad", "In")
end
function efectos.texto(p) flotante(p.pos, p.texto, p.color, p.tam) end
-- las curas seguidas a la misma se suman en un solo número, como el daño. Grande para quien cura y quien la recibe
-- lo que hace que una cura se sienta: la campanita y la orilla verde de la pantalla (la tuya)
local sentirCura
do
	local capa = Instance.new("ScreenGui")
	capa.Name, capa.ResetOnSpawn, capa.ScreenInsets, capa.DisplayOrder, capa.Parent = "OrillaCura", false, Enum.ScreenInsets.None, -1, yo:WaitForChild("PlayerGui")
	local orillas, sono = {}, 0
	for _, x in { { 0, 0, 0.16, 1, 0 }, { 0.84, 0, 0.16, 1, 180 }, { 0, 0, 1, 0.2, 90 }, { 0, 0.8, 1, 0.2, 270 } } do
		local f, g = Instance.new("Frame"), Instance.new("UIGradient")
		f.Position, f.Size, f.BorderSizePixel, f.BackgroundColor3, f.BackgroundTransparency = UDim2.fromScale(x[1], x[2]), UDim2.fromScale(x[3], x[4]), 0, Color3.fromRGB(70, 215, 80), 1
		g.Rotation, g.Transparency, g.Parent = x[5], NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.4, 0.6), NumberSequenceKeypoint.new(1, 1) }), f
		f.Parent = capa
		table.insert(orillas, f)
	end
	function sentirCura(p, r, mia, primera)
		if p.chica or not mia then return end
		local hora = os.clock()
		if primera and hora - sono > 0.25 then -- solo al empezar: las curas largas no la repiten
			sono = hora
			Sonidos.tocar("campanita")
		end
		if p.modelo ~= yo.Character then return end
		yo:SetAttribute("Curada", ("%.3f|%.1f"):format(hora, p.n)) -- Cliente hace brillar ese pedazo de la barra
		for _, f in orillas do
			f.BackgroundTransparency = if primera then 0.35 else 0.65
			C.tween(f, 0.7, { BackgroundTransparency = 1 })
		end
	end
end
function efectos.salvaste(p)
	local r = C.raiz(p.modelo)
	if not r then return end
	flotante(r.Position + Vector3.new(0, 3 * (p.modelo:GetAttribute("Escala") or 1) + 2, 0), "¡LA SALVASTE!", Color3.fromRGB(255, 220, 90), 30)
	Sonidos.tocar("campanita")
end
local curas = setmetatable({}, { __mode = "k" }) -- curas[modelo][etiqueta] = { b, l, total, vez }
function efectos.cura(p)
	local r = C.raiz(p.modelo)
	if not r or C.rival(p.modelo:GetAttribute("Colonia")) then return end -- lo que se curan las rivales no te sale
	local mia = p.modelo == yo.Character or p.de == yo
	if not mia and yoEstoy and (r.Position - yoEstoy).Magnitude > 45 then return end
	local s = p.modelo:GetAttribute("Escala") or 1
	local clave = p.etiqueta or ""
	curas[p.modelo] = curas[p.modelo] or {}
	local d = curas[p.modelo][clave]
	if not d or not d.b.Parent then
		local b = Instance.new("BillboardGui")
		b.Name, b.AlwaysOnTop, b.Size, b.Adornee = "Cura", true, UDim2.fromOffset(220, 40), r
		b.StudsOffsetWorldSpace, b.SizeOffset = Vector3.new(0, 2 * s + 1, 0), Vector2.new(0, 1.9) -- arriba del daño
		local l = Instance.new("TextLabel")
		l.Size, l.BackgroundTransparency, l.Font = UDim2.fromScale(1, 1), 1, Enum.Font.GothamBold
		l.TextColor3, l.TextStrokeTransparency, l.Parent = Color3.fromRGB(120, 255, 130), 0.2, b
		b.Parent = r
		d = { b = b, l = l, total = 0, vez = 0 }
		curas[p.modelo][clave] = d
	end
	d.total += p.n
	d.vez += 1
	d.mia = d.mia or mia
	sentirCura(p, r, mia, d.vez == 1)
	local l, vez = d.l, d.vez
	local tam = if d.mia then 32 else 16
	if UIS.TouchEnabled then tam *= 0.72 end
	l.Text = "+" .. math.floor(d.total + 0.5) .. (if p.etiqueta then " " .. p.etiqueta else "")
	l.TextSize = tam * 1.25
	C.tween(l, 0.18, { TextSize = tam })
	task.delay(1.4, function()
		if d.vez ~= vez then return end -- le siguió llegando: sigue sumando
		curas[p.modelo][clave] = nil
		C.tween(d.b, 0.5, { StudsOffsetWorldSpace = d.b.StudsOffsetWorldSpace + Vector3.new(0, 2, 0) })
		C.tween(l, 0.5, { TextTransparency = 1, TextStrokeTransparency = 1 })
		game.Debris:AddItem(d.b, 0.6)
	end)
end
-- el grito de la Legionaria: un aro en los pies de cada una que lo trae, y se va cerrando hasta que se le acaba
local gritos = setmetatable({}, { __mode = "k" })
function efectos.grito(p)
	local r = C.raiz(p.modelo)
	if not r then return end
	local s = p.modelo:GetAttribute("Escala") or 1
	local vez = (gritos[p.modelo] or 0) + 1
	gritos[p.modelo] = vez
	local cubos, radio = {}, 2.3 * s
	for i = 1, 20 do cubos[i] = C.pieza({ Size = Vector3.new(0.45, 0.25, 0.45) * math.sqrt(s), Color = p.color, Material = Enum.Material.Neon, Position = r.Position }, p.dura + 0.2) end
	local function quitar() for _, q in cubos do q:Destroy() end end
	C.cuadros(p.dura, function(t)
		local rr = C.raiz(p.modelo)
		local h = p.modelo and p.modelo:FindFirstChildOfClass("Humanoid")
		if not rr or gritos[p.modelo] ~= vez or (h and h.Health <= 0) then quitar() error("fin") end
		local quedan = math.ceil(#cubos * (1 - t))
		for i, q in cubos do
			local a = i / #cubos * math.pi * 2
			q.Position = Vector3.new(rr.Position.X + math.cos(a) * radio, rr.Position.Y - 1.5 * s + 0.25, rr.Position.Z + math.sin(a) * radio)
			q.Transparency = if i <= quedan then 0.1 else 1
		end
	end, quitar)
end
-- proyectiles (los mueve cada cliente; el servidor decide si pegan)
local tiros, charcos = {}, {}
function efectos.tiro(p)
	local t = p.tam or 1
	local q = C.pieza({ Shape = if p.forma == "bola" then Enum.PartType.Ball else Enum.PartType.Block, Size = if typeof(t) == "Vector3" then t else Vector3.one * t, Color = p.color or BLANCO, Position = p.desde, Material = if p.neon then Enum.Material.Neon else Enum.Material.SmoothPlastic })
	tiros[p.id] = q
	local ultimo = 0
	C.cuadros(p.dura, function(k)
		if tiros[p.id] ~= q then error("fin") end
		local s = k * p.dura
		local pos = p.desde + p.v * s - Vector3.new(0, p.g * s * s / 2, 0)
		local v = p.v - Vector3.new(0, p.g * s, 0)
		q.CFrame = CFrame.lookAt(pos, pos + v)
		if p.rastro and piezas < TOPE and os.clock() - ultimo > 0.035 / calma then
			ultimo = os.clock()
			local g = C.pieza({ Size = q.Size * 0.6, CFrame = q.CFrame, Color = q.Color, Transparency = 0.4, Material = q.Material })
			C.tween(g, 0.3, { Size = Vector3.one * 0.05, Transparency = 1 })
			game.Debris:AddItem(g, 0.3)
		end
	end, function() q:Destroy() tiros[p.id] = nil end)
end
function efectos.finTiro(p)
	local q = tiros[p.id]
	tiros[p.id] = nil
	if q then efectos.estallido({ pos = q.Position, color = q.Color, n = 6, tam = q.Size.X * 0.5, fuerza = 14, dura = 0.4 }) end
end
-- de quién es lo que está puesto en el piso, visto desde esta pantalla: verde si es de tu equipo, rojo si es de las rivales
function C.bando(colonia) return if colonia == yo:GetAttribute("Colonia") then Color3.fromRGB(70, 200, 80) else Color3.fromRGB(225, 55, 45) end
function C.rival(colonia) return colonia ~= nil and colonia ~= yo:GetAttribute("Colonia") end
-- zonas del piso hechas de cubos: charco (plano), nube (flota), red (hilos), anillo (solo la orilla)
-- las de tu equipo se ven con su color de siempre; a las de las rivales la orilla les sale roja y con picos, igual en todas
function efectos.charco(p)
	local col = p.color or Color3.fromRGB(140, 200, 60)
	local lista, n = {}, 0
	local tipo = p.tipo
	local function nuevo(dx, dy, dz, tam, alfa)
		n += 1
		local q = C.pieza({ Size = tam, Color = col:Lerp(if n % 2 == 0 then Color3.new(0, 0, 0) else BLANCO, 0.1), Transparency = 1, Position = p.pos })
		C.tween(q, 0.25, { Transparency = alfa })
		table.insert(lista, { q = q, d = Vector3.new(dx, dy, dz), f = azar:NextNumber(0, 6.28) })
	end
	local r = p.radio
	local picos = C.rival(p.colonia)
	if picos or tipo == "anillo" then
		local relleno = col
		if picos then col = C.bando(p.colonia) end
		local cubos = math.max(22, math.floor(r * 2.6)) -- que la orilla se lea igual en uno grande
		for i = 1, cubos do
			local a = i / cubos * math.pi * 2
			local alto = if picos and i % 3 == 0 then 1.8 else 0.4
			nuevo(math.cos(a) * r, alto / 2, math.sin(a) * r, Vector3.new(0.7, alto, 0.7), if picos then 0.1 else p.alfa or 0.3)
		end
		col = relleno
	end
	if tipo == "anillo" then -- solo la orilla
	elseif tipo == "red" then
		for i = 1, 6 do
			local a = i / 6 * math.pi
			nuevo(0, 0.15, 0, Vector3.new(0.18, 0.1, r * 2), p.alfa or 0.2)
			lista[#lista].giro = a
		end
		for a = 1, 3 do
			for i = 1, 12 do
				local b, rr = i / 12 * math.pi * 2, r * a / 3.2
				nuevo(math.cos(b) * rr, 0.15, math.sin(b) * rr, Vector3.new(0.16, 0.1, rr * 0.54), p.alfa or 0.2)
				lista[#lista].giro = -b
			end
		end
	else
		local paso = math.max(1.6, r / 5)
		for x = -r, r, paso do
			for z = -r, r, paso do
				if x * x + z * z < r * r * azar:NextNumber(0.75, 1.05) then
					if tipo == "nube" then
						if azar:NextNumber() < 0.55 then nuevo(x, azar:NextNumber(0.5, p.alto or 5), z, Vector3.one * paso * azar:NextNumber(0.7, 1.3), p.alfa or 0.6) end
					else
						nuevo(x, 0.08 + azar:NextNumber(0, 0.12), z, Vector3.new(paso, 0.2, paso), p.alfa or 0.35)
					end
				end
			end
		end
	end
	charcos[p.id] = lista
	local function borrar()
		for _, x in lista do C.tween(x.q, 0.35, { Transparency = 1 }) game.Debris:AddItem(x.q, 0.4) end
	end
	C.cuadros(p.dura + 0.5, function()
		if charcos[p.id] ~= lista then error("fin") end
		local base = p.pos
		if p.sigue then
			local rr = C.raiz(p.sigue)
			if not rr then error("fin") end
			base = Vector3.new(rr.Position.X, rr.Position.Y - 1.5 * (p.sigue:GetAttribute("Escala") or 1), rr.Position.Z) -- su raíz va a 1.5 del piso: con 2, a las grandes se les enterraba
		end
		local t = os.clock()
		for _, x in lista do
			local y = if tipo == "nube" then math.sin(t * 1.5 + x.f) * 0.5 else 0
			x.q.CFrame = CFrame.new(base + x.d + Vector3.new(0, y, 0)) * CFrame.Angles(0, x.giro or (if tipo == "nube" then t * 0.3 + x.f else 0), 0)
		end
	end, borrar)
end
function efectos.finCharco(p) charcos[p.id] = nil end

local function correr(nombre, p)
	local ok, m
	if nombre == "propio" then
		local e = Especies[p.especie]
		local f = e and e.fx and e.fx[p.nombre]
		-- si cambió de especie a media habilidad, el efecto es de la especie anterior
		if not f then
			for _, x in Especies do if x.fx and x.fx[p.nombre] then f = x.fx[p.nombre] break end end
		end
		if not f then warn("LAB: no hay efecto " .. tostring(p.especie) .. ":" .. tostring(p.nombre)) return end
		ok, m = pcall(f, C, p.p)
	else
		if not efectos[nombre] then warn("LAB: no hay efecto " .. tostring(nombre)) return end
		ok, m = pcall(efectos[nombre], p)
	end
	if not ok then warn("LAB efecto " .. nombre .. " " .. tostring(p.nombre or "") .. ": " .. tostring(m)) end
end
Fx.OnClientEvent:Connect(correr)

-- la que se borra (Lasius): mientras está invisible las rivales no ven ni su sombra; ella y sus aliadas la ven transparente
local borradas = {}
task.spawn(function()
	while task.wait() do
		for _, m in CollectionService:GetTagged("Hormiga") do
			local e = Especies[m:GetAttribute("Especie") or ""]
			local si = e ~= nil and e.seBorra == true and m:GetAttribute("Colonia") ~= yo:GetAttribute("Colonia") and table.find((m:GetAttribute("Estados") or ""):split(","), "invisible") ~= nil
			if si == (borradas[m] ~= nil) then continue end
			if si then
				borradas[m] = {}
				for _, p in m:GetDescendants() do
					if p:IsA("BasePart") and p.LocalTransparencyModifier < 1 then
						borradas[m][p] = p.LocalTransparencyModifier
						p.LocalTransparencyModifier = 1
					end
				end
			else
				for p, antes in borradas[m] do p.LocalTransparencyModifier = antes end
				borradas[m] = nil
			end
		end
		for m in borradas do if not m.Parent then borradas[m] = nil end end
	end
end)

-- lo que tapa la vista (las hojas de Atta) cada pantalla lo ve transparente en la suya y, un poco menos, en sus aliadas
local claras = {} -- piezas que esta pantalla aclaró
task.spawn(function()
	while task.wait() do
		local siguen = {}
		for _, m in CollectionService:GetTagged("Hormiga") do
			local alfa, grupo = C.claro(m)
			if not alfa then continue end
			for _, p in m:GetChildren() do
				local g = p:GetAttribute("Grupo")
				if not g or g:sub(1, #grupo) ~= grupo then continue end
				siguen[p] = true
				-- en 1 está escondida por la cinemática o por una animación que dibuja su copia
				if p.LocalTransparencyModifier < 1 then p.LocalTransparencyModifier = alfa end
			end
		end
		for p in claras do -- cambió de colonia o de especie: se ve normal
			if not siguen[p] and p.Parent and p.LocalTransparencyModifier < 1 then p.LocalTransparencyModifier = 0 end
		end
		claras = siguen
	end
end)

-- saltos, embestidas y empujones de tu propia hormiga
local vezMover = 0
local embiste -- embestida propia en curso: { dir, hasta, h, paso, antes }
-- regresa su paso normal, salvo que el servidor ya se lo haya cambiado (por ejemplo, quedó aturdida)
local function dejaEmbestir()
	local e = embiste
	embiste = nil
	if e and math.abs(e.h.WalkSpeed - e.paso) < 0.1 then e.h.WalkSpeed = e.antes end
end
-- aventada: { dir, llano, mueve, hasta, h, salto }. Ni las teclas ni la cámara la giran hasta que termina
local fijo
local function dejaFijo()
	if fijo and fijo.h.Parent then fijo.h.AutoRotate = true end
	fijo = nil
end
local function encarar(r, dir)
	if r.CFrame.LookVector:Dot(dir) < 0.9995 then r.CFrame = CFrame.lookAt(r.Position, r.Position + dir) end
end
-- hacia dónde tiene el cuerpo, plano
local function frente(r)
	local d = r.CFrame.LookVector * Vector3.new(1, 0, 1)
	return if d.Magnitude > 0.05 then d.Unit else Vector3.zAxis
end
Mover.OnClientEvent:Connect(function(vel, dur, salto, recto, dir, caida)
	local m = yo.Character
	local r, h = C.raiz(m), m and m:FindFirstChildOfClass("Humanoid")
	if not r or not h then return end
	if not dir then -- se planta hacia donde ella ya está viendo, y se lo dice al servidor (A.plantar)
		dir = frente(r)
		Pide:FireServer("fijo", math.atan2(dir.X, dir.Z))
	end
	vezMover += 1
	local vez, t0 = vezMover, os.clock()
	r:SetAttribute("Empujada", os.clock() + dur)
	if salto then h:ChangeState(Enum.HumanoidStateType.Freefall) end
	-- se lanza ella misma hacia donde mira: también "camina" hacia allá y a esa velocidad, o su propio paso la frenaba a la mitad
	dejaEmbestir()
	dejaFijo()
	local llano = vel * Vector3.new(1, 0, 1)
	if recto then
		fijo = { dir = dir, llano = if llano.Magnitude > 0.1 then llano.Unit else Vector3.zero, mueve = t0 + dur, hasta = t0 + recto, h = h, salto = salto }
		h.AutoRotate = false
		encarar(r, dir)
	end
	-- las que van muy lento (la tortuga tapada) lo ocupan también en pasitos cortos
	if not salto and h.WalkSpeed > 0 and llano.Magnitude > math.min(20, math.max(8, h.WalkSpeed)) and llano.Unit:Dot(r.CFrame.LookVector) > 0.9 then
		embiste = { dir = llano.Unit, hasta = t0 + dur, h = h, paso = llano.Magnitude, antes = h.WalkSpeed }
		h.WalkSpeed = llano.Magnitude
	end
	r.AssemblyLinearVelocity = vel
	local c
	c = RunService.Heartbeat:Connect(function()
		if vez ~= vezMover or os.clock() - t0 > dur or not r.Parent or h.Health <= 0 then
			c:Disconnect()
			if vez == vezMover then dejaEmbestir() end
			return
		end
		if r:GetAttribute("Nada") then return end -- en el río manda la corriente
		r.AssemblyLinearVelocity = Vector3.new(vel.X, if caida then vel.Y - caida * (os.clock() - t0) else r.AssemblyLinearVelocity.Y, vel.Z)
	end)
end)

-- hecha bola: rueda sola hacia adelante y tú la guías. "Rodando" = grados por segundo que alcanza a girar a toda velocidad
local controles
task.spawn(function()
	local ok, c = pcall(function() return require(yo:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule", 10)):GetControls() end)
	if ok then controles = c end
end)
-- hacia dónde pide ir la persona: X a la derecha, Z hacia atrás (igual que GetMoveVector).
-- El PlayerModule nuevo ya no trae GetControls: usa un InputAction que se llama MoveAction
local accion
task.spawn(function()
	while not controles and not accion do
		for _, donde in { yo, game:GetService("StarterPlayer") } do
			local a = donde:FindFirstChild("MoveAction", true)
			if a and a:IsA("InputAction") then accion = a break end
		end
		task.wait(1)
	end
end)
local TECLAS = { [Enum.KeyCode.W] = { 0, -1 }, [Enum.KeyCode.Up] = { 0, -1 }, [Enum.KeyCode.S] = { 0, 1 }, [Enum.KeyCode.Down] = { 0, 1 }, [Enum.KeyCode.A] = { -1, 0 }, [Enum.KeyCode.D] = { 1, 0 } }
local function pideMover()
	local v = if controles then controles:GetMoveVector() else Vector3.zero
	if v.Magnitude < 0.1 and accion then
		local e = accion:GetState()
		if typeof(e) == "Vector2" then v = Vector3.new(e.X, 0, -e.Y) end
	end
	if v.Magnitude < 0.1 and not UIS:GetFocusedTextBox() then
		for tecla, d in TECLAS do
			if UIS:IsKeyDown(tecla) then v += Vector3.new(d[1], 0, d[2]) end
		end
	end
	return v
end
-- habilidades que se apuntan: mientras dura "Apunta", el cuerpo gira hacia donde ve la cámara
local apuntaYa, girando = 0, false -- al picar el botón empieza de una vez, sin esperar la respuesta del servidor
local ultimaMira = 0
local function rumboCamara()
	local d = workspace.CurrentCamera.CFrame.LookVector
	return math.atan2(d.X, d.Z)
end
local function apuntar(m, r, h, dt)
	local falta = (m and m:GetAttribute("Apunta") or 0) - workspace:GetServerTimeNow()
	local estados = m and m:GetAttribute("Estados") or ""
	local si = r and h and h.Health > 0 and not fijo and (falta > 0 or os.clock() < apuntaYa) and not estados:find("agarrada") and not estados:find("aturdida")
	if not si then
		if girando and h and not fijo then h.AutoRotate = true end
		girando = false
		return
	end
	local mira, d = workspace.CurrentCamera.CFrame.LookVector * Vector3.new(1, 0, 1), r.CFrame.LookVector * Vector3.new(1, 0, 1)
	if mira.Magnitude < 0.05 or d.Magnitude < 0.05 then return end
	girando, h.AutoRotate = true, false
	if os.clock() - ultimaMira > 0.05 then -- el tiro sale hacia donde ve la cámara, no hacia donde el servidor ve el cuerpo
		ultimaMira = os.clock()
		Pide:FireServer("mira", rumboCamara())
	end
	mira, d = mira.Unit, d.Unit
	local angulo = math.atan2(d:Cross(mira).Y, d:Dot(mira))
	local tope = math.rad(if falta > 0 then m:GetAttribute("ApuntaGiro") or 540 else 540) * dt
	if math.abs(angulo) > 0.003 then r.CFrame = CFrame.lookAt(r.Position, r.Position + CFrame.Angles(0, math.clamp(angulo, -tope, tope), 0):VectorToWorldSpace(d)) end
end
local rumbo
local vuelta, impulso = 0, 1 -- giro que lleva (radianes por segundo) y qué parte de su velocidad conserva
RunService:BindToRenderStep("LabRodar", Enum.RenderPriority.Input.Value + 5, function(dt)
	local m = yo.Character
	local r, h = C.raiz(m), m and m:FindFirstChildOfClass("Humanoid")
	local giro = m and m:GetAttribute("Rodando")
	if embiste and h and os.clock() < embiste.hasta then h:Move(embiste.dir, false) end
	if fijo then
		local t = os.clock()
		-- si brincó de un lugar alto, sigue derecha hasta tocar el piso
		local cae = fijo.salto and t < fijo.hasta + 1 and h ~= nil and h.FloorMaterial == Enum.Material.Air
		local cargada = m ~= nil and (m:GetAttribute("Estados") or ""):find("agarrada") ~= nil -- va soldada a otra: girarla las movería a las dos
		if h ~= fijo.h or not r or h.Health <= 0 or cargada or (t > fijo.hasta and not cae) then
			dejaFijo()
		else
			h:Move(if t < fijo.mueve then fijo.llano else Vector3.zero, false)
			encarar(r, fijo.dir)
		end
	end
	apuntar(m, r, h, dt)
	if not giro or not r or not h or h.Health <= 0 then rumbo, vuelta, impulso = nil, 0, 1 return end
	if not rumbo then
		local d = r.CFrame.LookVector * Vector3.new(1, 0, 1)
		rumbo = if d.Magnitude > 0.05 then d.Unit else Vector3.zAxis
	end
	local pide, quiere, conserva = pideMover(), 0, 1
	if pide.Magnitude > 0.1 then
		local mira = workspace.CurrentCamera.CFrame.LookVector * Vector3.new(1, 0, 1)
		if mira.Magnitude > 0.05 then
			local hacia = CFrame.lookAt(Vector3.zero, mira):VectorToWorldSpace(Vector3.new(pide.X, 0, pide.Z)).Unit
			local falta = math.atan2(rumbo:Cross(hacia).Y, rumbo:Dot(hacia))
			-- casi media vuelta: sigue por el lado al que ya iba, para que no dude entre los dos
			if math.abs(falta) > 2.6 and falta * vuelta < 0 then falta -= math.sign(falta) * 2 * math.pi end
			local cuanto = math.min(math.abs(falta), math.pi)
			-- si le pides ir para atrás, primero pierde impulso; y mientras más lenta va, más cerrado puede girar
			conserva = 1 - 0.5 * math.clamp((cuanto - 0.9) / 1.6, 0, 1)
			local tope = math.rad(giro) * math.min(1.7, 1 / impulso) * math.clamp((pide.Magnitude - 0.1) / 0.5, 0.2, 1) -- joystick apenas movido: curva suave
			quiere = math.sign(falta) * math.min(tope, cuanto * 4, math.sqrt(cuanto * 11)) -- suelta la vuelta antes de llegar: ni se pasa ni para en seco
		end
	end
	-- pesa: la vuelta y la velocidad cambian poco a poco, y al soltar sigue derecho
	vuelta += (quiere - vuelta) * (1 - math.exp(-dt * 10))
	impulso += (conserva - impulso) * (1 - math.exp(-dt * (if conserva < impulso then 6 else 3.5)))
	rumbo = CFrame.Angles(0, vuelta * dt, 0):VectorToWorldSpace(rumbo).Unit
	h:Move(rumbo * impulso, false)
end)

---------------------------------------------------------------- poses
-- opciones: mantiene (no regresa sola), suave (corrido, sin parar en cada cuadro), entra (segundos para llegar desde la pose anterior), acelera
-- cuadros clave: { segundo, Parte = { giroX, giroY, giroZ } o { x, y, z, giroX, giroY, giroZ }, … }. Cuerpo siempre lleva 6; Mandibulas un número (abre)
local POSES = {
	embestida = { { 0 }, { 0.12, Cuerpo = { 0, 0, 0.6, 6, 0, 0 }, Cabeza = { -10, 0, 0 } }, { 0.25, Cuerpo = { 0, 0, -0.8, -8, 0, 0 }, Cabeza = { 8, 0, 0 } }, { 0.55 } },
	rugido = { { 0 }, { 0.2, Cuerpo = { 0, 0.7, 0.4, 28, 0, 0 }, Mandibulas = 45, Patas1 = { 30, 0, 0 } }, { 0.7, Cuerpo = { 0, 0.7, 0.4, 26, 0, 0 }, Mandibulas = 45, Patas1 = { 30, 0, 0 } }, { 0.95 } },
	cabezazo = { { 0 }, { 0.18, Cabeza = { 28, 0, 0 }, Cuerpo = { 0, 0.2, 0.4, 8, 0, 0 } }, { 0.28, Cabeza = { -30, 0, 0 }, Cuerpo = { 0, -0.1, -0.9, -10, 0, 0 } }, { 0.6 } },
	rocio = { { 0 }, { 0.3, Cuerpo = { 0, 0.8, 0, 22, 0, 0 }, Gaster = { 95, 0, 0 }, Cola = { 30, 0, 0 } }, { 0.6, Cuerpo = { 0, 0.8, 0, 22, 0, 0 }, Gaster = { 110, 0, 0 }, Cola = { 35, 0, 0 } }, { 0.9 } },
	rociar_arriba = { { 0 }, { 0.3, Gaster = { -70, 0, 0 }, Cola = { -30, 0, 0 }, Cuerpo = { 0, 0, 0, -8, 0, 0 } }, { 0.6, Gaster = { -85, 0, 0 }, Cola = { -40, 0, 0 }, Cuerpo = { 0, 0, 0, -8, 0, 0 } }, { 0.9 } },
	aguijonazo = { { 0 }, { 0.32, Gaster = { 0, 57, 0 }, Cola = { 0, 40, 0 }, Cuerpo = { 0, 0, 0.3, 0, 17, 0 } }, { 0.4, Gaster = { 0, 92, 0 }, Cola = { 0, 60, 0 }, Cuerpo = { 0, 0, -1.2, 0, 52, 0 } }, { 0.8 } },
	salto = { { 0, Cuerpo = { 0, -0.5, 0, 0, 0, 0 } }, { 0.1, Cuerpo = { 0, 0, 0, 20, 0, 0 }, Patas3 = { 25, 0, 0 } }, { 0.5, Cuerpo = { 0, 0, 0, -6, 0, 0 } }, { 0.7 } },
	giro = { { 0 }, { 0.15, Cuerpo = { 0, 0, 0, 0, 120, 0 } }, { 0.3, Cuerpo = { 0, 0, 0, 0, 240, 0 } }, { 0.45, Cuerpo = { 0, 0, 0, 0, 360, 0 } }, { 0.46 } },
	agachada = { mantiene = true, { 0 }, { 0.25, Cuerpo = { 0, -0.7, 0, 0, 0, 0 }, Cabeza = { -12, 0, 0 }, Antenas = { -40, 0, 0 } } },
}
local CERO = { 0, 0, 0, 0, 0, 0 }
local cuerpos = {} -- [modelo] = { uniones, pose }

-- el cuerpo llega por partes desde el servidor: hay que releer cuando llega otra articulación,
-- sin confundir una ya girada por una pose con su lugar original
local originales = setmetatable({}, { __mode = "k" })
local vigilados = setmetatable({}, { __mode = "k" })

local function leer(m)
	if not vigilados[m] then
		vigilados[m] = true
		m.DescendantAdded:Connect(function(x)
			if x:IsA("Motor6D") and cuerpos[m] then cuerpos[m].testigo = nil end
		end)
	end
	local d = { partes = {}, nucleo = nil }
	for _, x in m:GetDescendants() do
		if x:IsA("Motor6D") then
			local n = x.Name
			local claves
			if n == "Reina_Torax" then d.testigo = x end -- las reinas traen sus propias poses (Cliente)
			if n:sub(1, 4) == "Lab_" then
				local g = n:sub(5)
				claves = { g, (g:gsub("[DI]%d*$", "s")) } -- AntenaD responde a AntenaD y a Antenas
				if g:match("[DI]%d*$") == nil then claves[2] = nil end
			elseif n == "Pata" and x:GetAttribute("Lado") then
				local l = if x:GetAttribute("Lado") == 1 then "D" else "I"
				claves = { "Pata" .. l .. x:GetAttribute("Indice"), "Patas" .. x:GetAttribute("Indice"), "Patas" }
			elseif n == "MandibulaD" or n == "MandibulaI" then claves = { n, "Mandibulas" }
			elseif n == "Gaster" or n == "Cola" then claves = { n } end
			if claves then
				originales[x] = originales[x] or x.C0
				table.insert(d.partes, { m = x, c0 = originales[x], claves = claves, espejo = claves[1]:match("I%d*$") ~= nil, mandibula = n:match("^Mandibula") ~= nil })
				d.testigo = d.testigo or x
			end
		end
	end
	return d
end
-- "suave": curva que pasa por los cuadros sin frenarse en cada uno (solo donde el movimiento cambia de sentido)
local function pendiente(x, y, z, dx, dy)
	local m1, m2 = (y - x) / dx, (z - y) / dy
	return if m1 * m2 <= 0 then 0 else 2 * m1 * m2 / (m1 + m2)
end
local function corrido(pose, i, t, clave, va, vb)
	local a, b, antes, luego = pose[i], pose[i + 1], pose[i - 1], pose[i + 2]
	local dt = math.max(0.001, b[1] - a[1])
	local k = math.clamp((t - a[1]) / dt, 0, 1)
	local function curva(x, y, w, z)
		local m1 = if antes then pendiente(w, x, y, a[1] - antes[1], dt) else 0
		local m2 = if luego then pendiente(x, y, z, dt, luego[1] - b[1]) else 0
		local k2, k3 = k * k, k * k * k
		return (2 * k3 - 3 * k2 + 1) * x + (k3 - 2 * k2 + k) * dt * m1 + (3 * k2 - 2 * k3) * y + (k3 - k2) * dt * m2
	end
	local vw, vz = antes and antes[clave], luego and luego[clave]
	if type(va) == "number" or type(vb) == "number" then return curva(va or 0, vb or 0, vw or 0, vz or 0) end
	local r = {}
	for j = 1, #(va or vb) do r[j] = curva((va or CERO)[j] or 0, (vb or CERO)[j] or 0, (vw or CERO)[j] or 0, (vz or CERO)[j] or 0) end
	return r
end
-- valor de una parte en el segundo t
local function muestra(pose, t, clave)
	local a, b
	for i = 1, #pose do
		if pose[i][1] <= t then a = pose[i] else b = pose[i] break end
	end
	a = a or pose[1]
	if not b then
		if pose.mantiene then return a[clave] else return nil end
	end
	local va, vb = a[clave], b[clave]
	if not va and not vb then return nil end
	if pose.suave then return corrido(pose, table.find(pose, a), t, clave, va, vb) end
	local k = math.clamp((t - a[1]) / math.max(0.001, b[1] - a[1]), 0, 1)
	k = k * k * (3 - 2 * k)
	if type(va) == "number" or type(vb) == "number" then return (va or 0) + ((vb or 0) - (va or 0)) * k end
	local n = #(va or vb)
	local r = {}
	for i = 1, n do
		local x, y = (va or CERO)[i] or 0, (vb or CERO)[i] or 0
		r[i] = x + (y - x) * k
	end
	return r
end
local function cf(v, s, espejo)
	if #v >= 6 then
		return CFrame.new(v[1] * s * (if espejo then -1 else 1), v[2] * s, v[3] * s) * CFrame.Angles(math.rad(v[4]), math.rad(v[5]) * (if espejo then -1 else 1), math.rad(v[6]) * (if espejo then -1 else 1))
	end
	return CFrame.Angles(math.rad(v[1] or 0), math.rad(v[2] or 0) * (if espejo then -1 else 1), math.rad(v[3] or 0) * (if espejo then -1 else 1))
end

-- la bola gira lo que de verdad avanza, hacia donde avanza y sobre su centro, como una esfera. Sirve para todas: la tuya, otras personas y bots
local function rodarBola(d, r, s, dt)
	local b = d.bola
	if not b then
		b = { giro = r.CFrame.Rotation, pos = r.Position, ladeo = 0 }
		d.bola = b
	end
	local paso = (r.Position - b.pos) * Vector3.new(1, 0, 1)
	b.pos = r.Position
	local largo, inclina = paso.Magnitude, 0
	if largo > 0.02 and largo < 12 then -- más que eso es que la movieron de lugar
		local dir = paso / largo
		local eje = Vector3.yAxis:Cross(dir)
		b.giro = CFrame.fromAxisAngle(eje, largo / (1.5 * s)) * b.giro
		-- no es una esfera perfecta: poco a poco vuelve a rodar sobre su lado redondo
		local lomo = b.giro.RightVector
		if lomo:Dot(eje) < 0 then eje = -eje end
		local tuerce = lomo:Cross(eje)
		if tuerce.Magnitude > 0.001 then
			b.giro = CFrame.fromAxisAngle(tuerce.Unit, math.acos(math.clamp(lomo:Dot(eje), -1, 1)) * (1 - math.exp(-dt * 4))) * b.giro
		end
		-- se recarga hacia adentro de la curva
		if b.dir then inclina = math.atan(math.asin(math.clamp(b.dir:Cross(dir).Y, -1, 1)) * largo / (dt * dt) / 320) end
		b.dir = dir
	end
	b.ladeo += (inclina - b.ladeo) * (1 - math.exp(-dt * 8))
	local mundo = if b.dir then CFrame.fromAxisAngle(-b.dir, b.ladeo) * b.giro else b.giro
	-- el centro de la bola queda abajo del tórax (0.79) y a 1.5 del piso
	return CFrame.new(0, -0.35 * s, 0) * r.CFrame.Rotation:Inverse() * mundo * CFrame.new(0, 0.79 * s, -0.1 * s)
end

RunService:BindToRenderStep("LabPoses", Enum.RenderPriority.Camera.Value - 8, function(dt)
	local camara = workspace.CurrentCamera.CFrame.Position
	local t = os.clock()
	Vista.mirar(workspace.CurrentCamera)
	for _, m in CollectionService:GetTagged("Hormiga") do
		if not m:GetAttribute("Especie") or not m:IsDescendantOf(workspace) then continue end
		local r = m:FindFirstChild("HumanoidRootPart")
		local h = m:FindFirstChildOfClass("Humanoid")
		if not r or not h then continue end
		-- lejos y sin verse no se posa, pero sí se anota qué pose lleva y desde cuándo, para no repetirla tarde al volver
		local duerme = m ~= yo.Character and ((r.Position - camara).Magnitude > 200 or Vista.duerme(m, r, m:GetAttribute("Escala") or 1))
		local d = cuerpos[m]
		if not d or not d.testigo or not d.testigo.Parent then
			local v = d or {}
			d = leer(m)
			d.marca, d.pose, d.desde, d.ritmo, d.fase = v.marca, v.pose, v.desde, v.ritmo, v.fase or azar:NextNumber(0, 6)
			cuerpos[m] = d
		end
		if h.Health <= 0 then continue end
		local marca = m:GetAttribute("Pose")
		if marca ~= d.marca then
			d.marca = marca
			local nombre, _, ritmo = (marca or "||1"):match("^(.-)|(.-)|(.-)$")
			local e = Especies[m:GetAttribute("Especie")]
			d.pose = (e and e.poses and e.poses[nombre]) or POSES[nombre]
			d.desde, d.ritmo = t, tonumber(ritmo) or 1
			-- "entra": sale de como venía el cuerpo en vez de brincar al primer cuadro
			d.entra = not duerme and d.pose and d.pose.entra
			if d.entra then for _, p in d.partes do p.previa = p.ultima or CFrame.identity end end
			if nombre and nombre ~= "" and not d.pose then warn("LAB: no hay pose " .. nombre .. " en " .. m:GetAttribute("Especie")) end
		end
		local s = m:GetAttribute("Talla") or m:GetAttribute("Escala") or 1
		local pose, tp = d.pose, if d.desde then (t - d.desde) * d.ritmo else 0
		if pose and not pose.mantiene and tp > pose[#pose][1] then d.pose, pose = nil, nil end
		if duerme then d.bola = nil continue end
		local rueda = m:GetAttribute("Rodando") ~= nil
		if not rueda then d.bola = nil end
		for _, p in d.partes do
			local v
			if pose then
				for i, c in p.claves do
					v = muestra(pose, tp, c)
					if v then
						-- "Antenas" y "Patas1" se escriben para la derecha y la izquierda las refleja; "PataI1" va tal cual
						if p.mandibula then
							local g = if type(v) == "table" then v[1] else v
							v = CFrame.Angles(0, math.rad(g) * (if p.espejo then 1 else -1), 0)
						else
							v = cf(v, s, p.espejo and i > 1)
						end
						break
					end
				end
			end
			if not v then
				-- quieta: respira y mueve las antenas
				local c = p.claves[1]
				if c == "Gaster" and p.m.Name == "Lab_Gaster" then v = CFrame.Angles(math.sin(t * 1.7 + d.fase) * 0.03, 0, 0)
				elseif c:match("^Antena") then v = CFrame.Angles(math.sin(t * 3.1 + d.fase + (if p.espejo then 1.7 else 0)) * 0.12, math.sin(t * 2.3 + d.fase) * 0.1 * (if p.espejo then -1 else 1), 0) end
			end
			if pose and d.entra and tp < d.entra and p.previa then
				local k = tp / d.entra
				k = if pose.acelera then k * (0.5 + 0.5 * k) else 1 - (1 - k) * (1 - k)
				v = p.previa:Lerp(v or CFrame.identity, k)
			end
			if rueda and p.claves[1] == "Cuerpo" then v = rodarBola(d, r, s, dt) end
			p.ultima = v
			if v or p.movida then
				-- la mordida (Cliente) también gira las pinzas con Transform: sumadas se abrían de más y atravesaban la cabeza. Aquí manda la pose
				if v and p.mandibula then v *= p.m.Transform:Inverse() end
				p.m.C0 = p.c0 * (v or CFrame.identity)
				p.movida = v ~= nil
			end
		end
	end
	for m in cuerpos do if not m.Parent then cuerpos[m] = nil end end
end)
RunService:BindToRenderStep("LabTemblor", Enum.RenderPriority.Camera.Value + 5, function(dt)
	if temblor > 0.02 then
		local f = temblor * 0.35
		workspace.CurrentCamera.CFrame *= CFrame.new(azar:NextNumber(-f, f), azar:NextNumber(-f, f), 0)
		temblor *= math.exp(-dt * 7)
	else
		temblor = 0
	end
end)

---------------------------------------------------------------- estados sobre la cabeza
-- los dibujitos de 12 x 12 están en src/Dibujitos.lua
local PUNTO = 2 -- pixeles por cuadrito
local LADO = PUNTO * (Dibujitos.LADO + 2) -- con un cuadrito de margen por lado
local moldes = {}
local function icono(nombre)
	if not moldes[nombre] then
		local f = Instance.new("Frame")
		f.Name, f.Size, f.BackgroundColor3, f.BackgroundTransparency, f.BorderSizePixel = nombre, UDim2.fromOffset(LADO, LADO), Color3.fromRGB(28, 23, 20), 0.3, 0
		Dibujitos.pintar(nombre, f, PUNTO, PUNTO, PUNTO)
		moldes[nombre] = f
	end
	return moldes[nombre]:Clone()
end
local TINTES = { ardor = Color3.fromRGB(255, 95, 45), veneno = Color3.fromRGB(140, 220, 70), acido = Color3.fromRGB(230, 220, 70), sangrado = Color3.fromRGB(200, 30, 35), furia = Color3.fromRGB(255, 120, 40), regenera = Color3.fromRGB(110, 240, 120), rapida = Color3.fromRGB(190, 235, 255) }
-- del más al menos importante. Sobre las demás solo sale uno; los que no están en su lista no les salen
local EN_MI = { "agarrada", "paralizada", "aturdida", "enredada", "silenciada", "lenta", "sangrado", "veneno", "acido", "ardor", "debil", "marcada", "puerta", "escudo", "inmune", "firme", "furia", "armadura", "rapida", "regenera", "invisible" }
local EN_OTRAS = { "agarrada", "paralizada", "aturdida", "enredada", "puerta", "inmune", "escudo", "silenciada", "lenta", "sangrado", "veneno", "acido", "ardor", "marcada", "debil", "furia", "armadura", "firme" }
local CELULAR = UIS.TouchEnabled
local MIOS = if CELULAR then 2 else 3 -- cuántos salen junto a tu vida
local TAMANO = if CELULAR then 0.7 else 1
local LEJOS_RIVAL, LEJOS_ALIADA = if CELULAR then 35 else 45, if CELULAR then 18 else 25 -- studs desde ti
local AGUANTAN = 0.6 -- segundos que se queda uno que ya se quitó: si se renueva enseguida, no parpadea
local letras, vistos = {}, setmetatable({}, { __mode = "k" }) -- vistos[modelo][estado] = última vez que lo tuvo
-- los primeros "cuantos" de "orden" que lleva
local function escoger(m, orden, cuantos)
	local lista, ahora = {}, os.clock()
	for _, n in orden do
		if #lista >= cuantos then break end
		if vistos[m] and ahora - (vistos[m][n] or -9) < AGUANTAN and Dibujitos.existe(n) then table.insert(lista, n) end
	end
	return lista
end
-- pone los dibujitos en "b". Solo lo vuelve a armar si cambió algo
local function pintarEn(b, lista, escala, fondo)
	local t = table.concat(lista, ",") .. (escala or "")
	if b:GetAttribute("Lleva") == t then return end
	b:SetAttribute("Lleva", t)
	for _, x in b:GetChildren() do if x:IsA("Frame") then x:Destroy() end end
	for k, n in lista do
		local f = icono(n)
		f.LayoutOrder, f.BackgroundTransparency = k, fondo or f.BackgroundTransparency
		if escala then
			local z = Instance.new("UIScale")
			z.Scale = escala
			z.Parent = f
		end
		f.Parent = b
	end
end
-- los tuyos van abajo, a la izquierda de tu vida, para no tapar la pelea. El lugar lo pone Cliente
local function pintarMios(m)
	local b = yo.PlayerGui:FindFirstChild("MisEstados", true)
	if not b then return end
	if not b:FindFirstChildOfClass("UIListLayout") then
		local l = Instance.new("UIListLayout")
		l.FillDirection, l.HorizontalAlignment, l.VerticalAlignment, l.Padding, l.SortOrder = Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center, UDim.new(0, 3), Enum.SortOrder.LayoutOrder
		l.Parent = b
	end
	pintarEn(b, if m and m:GetAttribute("Estados") then escoger(m, EN_MI, MIOS) else {}, b.Size.Y.Offset / LADO, 0.6) -- el tamaño lo pone Cliente; el fondo, más transparente que en las demás
end
task.spawn(function()
	while true do
		task.wait(0.15)
		local mio, ahora = yo.Character, os.clock()
		for _, m in CollectionService:GetTagged("Hormiga") do
			local e = m:GetAttribute("Estados")
			local r = C.raiz(m)
			if not e or not r or not m:IsDescendantOf(workspace) then continue end
			local s = m:GetAttribute("Escala") or 1
			for n in e:gmatch("[^,]+") do
				vistos[m] = vistos[m] or {}
				vistos[m][n] = ahora
				if TINTES[n] and not borradas[m] and azar:NextNumber() < 0.2 * calma and piezas < 200 then -- cubitos sueltos del color del estado
					local q = C.pieza({ Size = Vector3.one * 0.35 * math.sqrt(s), Color = TINTES[n], Position = r.Position + Vector3.new(azar:NextNumber(-1.3, 1.3), azar:NextNumber(0, 1), azar:NextNumber(-1.5, 2)) * s })
					C.tween(q, 0.6, { Position = q.Position + Vector3.new(0, 2 * s, 0), Transparency = 1 })
					game.Debris:AddItem(q, 0.6)
				end
			end
			if m == mio then continue end
			local lista, b = escoger(m, EN_OTRAS, 1), letras[m]
			local cerca = if m:GetAttribute("Colonia") == yo:GetAttribute("Colonia") then LEJOS_ALIADA else LEJOS_RIVAL
			local desde = yoEstoy or workspace.CurrentCamera.CFrame.Position
			if #lista == 0 or (r.Position - desde).Magnitude > cerca then
				if b then b:Destroy() letras[m] = nil end
				continue
			end
			if not b or not b.Parent then
				b = Instance.new("BillboardGui")
				b.Name, b.LightInfluence, b.Size = "Estados", 0, UDim2.fromOffset(LADO * TAMANO, LADO * TAMANO)
				-- a la derecha de su barra de vida, a la misma altura: así no se encima con el letrero de arriba ni con el daño
				b.SizeOffset = Vector2.new((if m:GetAttribute("Tipo") == "reina" then 64 else 31) / (LADO * TAMANO) + 0.5, 0)
				b.Parent = m
				letras[m] = b
			end
			b.Adornee = r
			b.StudsOffsetWorldSpace = Vector3.new(0, 2 * s + 1, 0) -- igual que la barra de vida
			b.MaxDistance = 110
			pintarEn(b, lista, TAMANO)
		end
		pintarMios(mio)
		for m in letras do if not m.Parent then letras[m] = nil end end
	end
end)

-- la gota del pulgón: una rayita color miel arriba de él que se llena mientras junta la que sigue. La ven todas
local leches = {}
task.spawn(function()
	while task.wait(0.1) do
		for _, m in CollectionService:GetTagged("Hormiga") do
			local dato = m:GetAttribute("Leche")
			local r = dato and C.raiz(m)
			if not r or not m:IsDescendantOf(workspace) then continue end
			local b = leches[m]
			if not b then
				b = Instance.new("BillboardGui")
				b.Name, b.LightInfluence, b.Size, b.MaxDistance = "Leche", 0, UDim2.fromOffset(52, 9), 90
				b.SizeOffset = Vector2.new(0, 1.2) -- arriba de su barra de vida, sin encimarse
				b.StudsOffsetWorldSpace, b.Adornee = Vector3.new(0, 2 * (m:GetAttribute("Escala") or 1) + 1, 0), r
				local fondo = Instance.new("Frame")
				fondo.Size, fondo.BackgroundColor3, fondo.BorderSizePixel, fondo.Parent = UDim2.fromScale(1, 1), Color3.fromRGB(20, 18, 16), 0, b
				local barra = Instance.new("Frame")
				barra.Name, barra.Position, barra.BorderSizePixel, barra.Parent = "Barra", UDim2.fromOffset(1, 1), 0, fondo
				b.Parent = m
				leches[m] = b
			end
			local lista, cada = dato:match("^(.-)|(.-)$")
			local k = 1 - math.clamp((tonumber(lista) - workspace:GetServerTimeNow()) / tonumber(cada), 0, 1)
			local barra = b:FindFirstChildOfClass("Frame").Barra
			barra.Size = UDim2.new(k, -2 * k, 1, -2)
			barra.BackgroundColor3 = if k >= 1 then Color3.fromRGB(255, 205, 70) else Color3.fromRGB(214, 142, 38) -- llena brilla más
		end
		for m in leches do if not m.Parent then leches[m] = nil end end
	end
end)
-- el círculo verde con cruz sobre el pulgón: lo ve todo su equipo, a través de las paredes, para que sepan que ahí se curan. Las rivales no.
-- El tuyo se ve de lejos; el de tu equipo, a 150 studs. Se apaga mientras no tiene gota
task.spawn(function()
	local puntos = {}
	local function cuadro(padre, pos, tam, color)
		local f = Instance.new("Frame")
		f.AnchorPoint, f.Position, f.Size, f.BackgroundColor3, f.BorderSizePixel, f.Parent = Vector2.new(0.5, 0.5), pos, tam, color, 0, padre
		return f
	end
	while task.wait(0.25) do
		local seVe = RS:GetAttribute("Fase") ~= "fin" and (game:GetService("Lighting"):GetAttribute("Velo") or 0) <= Config.EVENTOS.arena.sinMarcas -- en la tormenta de arena no hay marcas
		for _, m in CollectionService:GetTagged("Hormiga") do
			local r = m:GetAttribute("Pastora") and C.raiz(m)
			if not r or puntos[m] or not m:IsDescendantOf(workspace) then continue end
			local b = Instance.new("BillboardGui")
			b.Name, b.AlwaysOnTop, b.LightInfluence, b.Size, b.Adornee = "MiPulgon", true, 0, UDim2.fromOffset(28, 28), r
			b.MaxDistance = if m:GetAttribute("Pastora") == yo.UserId then math.huge else 150
			b.SizeOffset = Vector2.new(0, 1.15) -- arriba de su vida y de su rayita de miel
			b.StudsOffsetWorldSpace = Vector3.new(0, 2 * (m:GetAttribute("Escala") or 1) + 1, 0)
			local medio = UDim2.fromScale(0.5, 0.5)
			local punto = cuadro(b, medio, UDim2.fromOffset(22, 22), Color3.new())
			punto.Name = "Punto"
			local redondo, borde = Instance.new("UICorner"), Instance.new("UIStroke")
			redondo.CornerRadius, redondo.Parent = UDim.new(1, 0), punto
			borde.Color, borde.Thickness, borde.Parent = BLANCO, 2, punto
			puntos[m] = { b = b, punto = punto, borde = borde, cruz = { cuadro(punto, medio, UDim2.fromOffset(14, 4), BLANCO), cuadro(punto, medio, UDim2.fromOffset(4, 14), BLANCO) } }
			b.Parent = m
		end
		for m, x in puntos do
			if not x.b.Parent or not m:IsDescendantOf(workspace) then puntos[m] = nil continue end
			x.b.Enabled = seVe and m:GetAttribute("Colonia") == yo:GetAttribute("Colonia")
			local lista = (m:GetAttribute("Leche") or ""):match("^0%.00|") ~= nil
			x.punto.BackgroundColor3 = if lista then Color3.fromRGB(60, 180, 50) else Color3.fromRGB(52, 84, 46)
			x.borde.Transparency = if lista then 0 else 0.55
			for _, f in x.cruz do f.BackgroundTransparency = if lista then 0 else 0.55 end
		end
	end
end)

---------------------------------------------------------------- interfaz
local function crear(clase, props, padre)
	local o = Instance.new(clase)
	for k, v in props do o[k] = v end
	o.Parent = padre
	return o
end
local function redondo(o, r) crear("UICorner", { CornerRadius = UDim.new(0, r or 8) }, o) return o end
local OSCURO, CAFE = Color3.fromRGB(28, 23, 20), Color3.fromRGB(70, 58, 50)
local gui = crear("ScreenGui", { Name = "Laboratorio", ResetOnSpawn = false, DisplayOrder = 5 }, yo:WaitForChild("PlayerGui"))
local soloPruebas = if enPruebas then gui else crear("ScreenGui", { Name = "LaboratorioMenu", ResetOnSpawn = false, Enabled = false }, yo.PlayerGui) -- los paneles de la zona
local Mando = require(RS:WaitForChild("Mando"))
local tactil = Mando.tactil()
local TELE = if tactil then 1 else Mando.escala() -- en consola todo más grande
local function boton(props, padre, alTocar)
	local base = { BackgroundColor3 = CAFE, BorderSizePixel = 0, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = BLANCO }
	for k, v in props do base[k] = v end
	local b = redondo(crear("TextButton", base, padre))
	b.Activated:Connect(alTocar)
	return b
end
local function letra(props, padre)
	local base = { BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextSize = 14, TextColor3 = BLANCO, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true }
	for k, v in props do base[k] = v end
	return crear("TextLabel", base, padre)
end

-- botones de habilidad: círculos con su espera
local teclas = { "E", "F" }
local botones = {}
local function usar(n)
	local m = yo.Character
	local e = m and Especies[m:GetAttribute("Especie") or ""]
	local h = e and e.habilidades and e.habilidades[n]
	if h and h.apunta and (m:GetAttribute("Forma") or 1) > n and (yo:GetAttribute("LabEspera" .. n) or 0) <= workspace:GetServerTimeNow() then apuntaYa = os.clock() + 0.25 end
	Pide:FireServer("habilidad", n, if h and h.apunta then rumboCamara() else nil)
end
-- las que se mantienen (hormiga bala) necesitan saber cuándo sueltas, aunque el dedo ya no esté sobre el botón
local apretando
local function apretar(n, entrada)
	usar(n)
	apretando = entrada
end
local function soltarBoton(i)
	if not apretando then return end
	if i == apretando or (i.UserInputType == apretando.UserInputType and i.KeyCode == apretando.KeyCode and i.UserInputType ~= Enum.UserInputType.Touch) then
		apretando = nil
		-- si estaba apuntando (Cabezona), ahí mismo deja de girar: sale hacia donde veía al soltar
		local m = yo.Character
		local r, h = C.raiz(m), m and m:FindFirstChildOfClass("Humanoid")
		local dir
		if r and h and h.Health > 0 and not fijo and m:GetAttribute("Apuntando") == true then
			dir = frente(r)
			fijo = { dir = dir, llano = Vector3.zero, mueve = 0, hasta = os.clock() + 0.5, h = h }
			h.AutoRotate = false
		end
		Pide:FireServer("soltar", if dir then math.atan2(dir.X, dir.Z) else nil)
	end
end
UIS.InputEnded:Connect(soltarBoton)
UIS.GamepadDisconnected:Connect(function() -- se apagó el control con la habilidad apretada
	if apretando and apretando.UserInputType.Name:find("Gamepad") then soltarBoton(apretando) end
end)
for n = 1, 2 do
	local tam = if tactil then (if n == 1 then 80 else 74) else 88 -- en celular: la primera a la izquierda de MORDER, la segunda arriba de ella
	local b = redondo(crear("TextButton", { Name = "Habilidad" .. n, Text = "", AnchorPoint = Vector2.new(1, 1), Size = UDim2.fromOffset(tam, tam), BackgroundColor3 = CAFE, BorderSizePixel = 0, AutoButtonColor = false,
		Position = if tactil then (if n == 1 then UDim2.new(1, -118, 1, -10) else UDim2.new(1, -121, 1, -102)) else UDim2.new(1, -32 * TELE, 1, -47 * TELE) }, gui), 99)
	local ropa = require(RS:WaitForChild("Botones")).vestir(b, nil, if tactil then nil else teclas[n], Mando.HABILIDAD[n])
	b.InputBegan:Connect(function(i)
		if i.UserInputState ~= Enum.UserInputState.Begin then return end -- un dedo que solo pasa por encima al mover la cámara no cuenta
		if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then apretar(n, i) end
	end)
	botones[n] = { b = b, ropa = ropa }
end
-- en computadora también se ve el ataque, a la izquierda de las habilidades. Es solo un dibujo: se muerde con el clic o la Q (Cliente)
local ataque
if not tactil and not enPruebas then
	local b = redondo(crear("Frame", { Name = "Ataque", AnchorPoint = Vector2.new(1, 1), Size = UDim2.fromOffset(88, 88), BorderSizePixel = 0, Visible = false }, gui), 99)
	ataque = { b = b, ropa = require(RS:WaitForChild("Botones")).vestir(b, nil, "Q", Mando.MORDER) }
	ataque.ropa.pon("Morder")
end
-- en celular, todas las barras van chicas arriba del botón de SALTAR (Botones.saltar), a la derecha: en medio tapaban la pelea (yona)
local ARRIBA_DE_SALTAR, CHICAS = 196, 0.72
local recurso = redondo(crear("Frame", { Name = "Recurso", AnchorPoint = Vector2.new(1, 1), Position = if tactil then UDim2.new(1, -12, 1, -ARRIBA_DE_SALTAR) else UDim2.new(1, -20 * TELE, 1, -156 * TELE), Size = UDim2.fromOffset(190, 22), BackgroundColor3 = OSCURO, BackgroundTransparency = 0.2, BorderSizePixel = 0, Visible = false }, gui))
local recursoBarra = redondo(crear("Frame", { Size = UDim2.fromScale(0, 1), BorderSizePixel = 0 }, recurso))
local recursoTexto = letra({ Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center, Font = Enum.Font.GothamBold, TextSize = 13, ZIndex = 3 }, recurso)
-- la reserva (la miel, las hojas): el dibujo, cuántas traes y una parte de la barra por cada una. Va en el mismo lugar que la otra
local reserva = crear("Frame", { Name = "Reserva", AnchorPoint = recurso.AnchorPoint, Position = recurso.Position, Size = UDim2.fromOffset(190, 34), BackgroundTransparency = 1, Visible = false }, gui)
if tactil or TELE ~= 1 then for _, f in { recurso, reserva } do crear("UIScale", { Scale = if tactil then CHICAS else TELE }, f) end end
local reservaNumero = letra({ AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 32, 0.5, 0), Size = UDim2.fromOffset(30, 30), TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center, Font = Enum.Font.GothamBlack, TextSize = 26, TextStrokeTransparency = 0.2, TextColor3 = BLANCO }, reserva)
local reservaTexto = letra({ Position = UDim2.fromOffset(69, 19), Size = UDim2.fromOffset(121, 15), TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.GothamBold, TextSize = 13, TextStrokeTransparency = 0.3, TextColor3 = BLANCO }, reserva)
local reservaPartes, reservaDibujos = {}, {}

local zafar = redondo(crear("Frame", { Name = "Zafar", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.3), Size = UDim2.fromOffset(360, 34), BackgroundColor3 = OSCURO, BackgroundTransparency = 0.15, BorderSizePixel = 0, Visible = false }, gui))
if TELE ~= 1 then crear("UIScale", { Scale = TELE }, zafar) end
local zafarBarra = redondo(crear("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.fromRGB(110, 190, 80), BorderSizePixel = 0 }, zafar))
local zafarTexto = letra({ Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center, Font = Enum.Font.GothamBold, TextSize = 16, ZIndex = 3 }, zafar)

-- la barrita: lisa, con un dibujo aparte en la punta. En computadora va siempre debajo de tu hormiga, sin taparla, aunque acerques la cámara; en celular, arriba de SALTAR. Hoy: la carga de la Bala, la de la hoja de la Atta (en 3 partes) y el escudo de la Tortuga.
-- Para otra hormiga: A.carga (se llena sola) o A.barrita (cuánto queda)
local BORDE, HUECO = Color3.fromRGB(28, 23, 20), Color3.fromRGB(84, 70, 60)
local LARGA = if tactil then 130 else 190
local barrita = crear("Frame", { Name = "Barrita", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(LARGA, 12), BackgroundTransparency = 1, Visible = false }, gui)
local barritaEscala, barritaY, botonEvo = nil, 0, nil
-- La forma de tu hormiga se toma una vez, al salir la barrita: si se midiera mientras se anima, la barrita subiría y bajaría con la cola.
-- De cada esquina se guarda su lado, qué tan lejos del centro queda a lo largo y su altura
local forma, formaDe, formaEscala, quieta = {}, nil, nil, 0
local function tomarForma(m, r)
	table.clear(forma)
	formaDe, formaEscala = m, m:GetAttribute("Escala")
	for _, p in m:GetDescendants() do
		if not p:IsA("BasePart") or p.Transparency > 0.9 then continue end
		local c, h = r.CFrame:ToObjectSpace(p.CFrame), p.Size / 2
		for i = 0, 7 do
			local q = c * Vector3.new(if i % 2 == 0 then h.X else -h.X, if i % 4 < 2 then h.Y else -h.Y, if i < 4 then h.Z else -h.Z)
			table.insert(forma, Vector3.new(q.X, q.Y, math.abs(q.Z)))
		end
	end
end
-- como si siempre te diera la espalda o la cara: así tampoco se mueve cuando volteas
local function medirAbajo(r, camara)
	local y, medio, ancho = 0, gui.AbsoluteSize.X / 2, LARGA / 2 + 50
	local lado = camara.CFrame.RightVector
	local atras = lado:Cross(Vector3.yAxis)
	for _, e in forma do
		local q = camara:WorldToScreenPoint(r.Position + lado * e.X + Vector3.yAxis * e.Y + atras * e.Z)
		if q.Z > 0 and q.Y > y and math.abs(q.X - medio) < ancho then y = q.Y end
	end
	return y
end
-- a qué altura de la pantalla va: abajo de tu hormiga (las patas de los lados no cuentan), y sin llegar a las barras de abajo. Solo cambia si acercas o inclinas la cámara
local function alturaBarrita(deja)
	local alto = gui.AbsoluteSize.Y
	local m = yo.Character
	local r = C.raiz(m)
	if r then
		local nueva = not barrita.Visible or formaDe ~= m or formaEscala ~= m:GetAttribute("Escala")
		if nueva then tomarForma(m, r) end
		local a = medirAbajo(r, workspace.CurrentCamera)
		if nueva or math.abs(a - quieta) > 10 then quieta = a end
	end
	local y = math.max(alto * 0.66, quieta + deja)
	if not botonEvo then
		local i = yo.PlayerGui:FindFirstChild("Interfaz")
		botonEvo = i and i:FindFirstChild("Evolucionar")
	end
	local evo = botonEvo ~= nil and botonEvo.Visible
	return math.min(y, alto - (if evo then 172 else 112) * TELE)
end
barritaEscala = crear("UIScale", {}, barrita)
-- viste un cuadro como la barrita: la orilla con las esquinas escalonadas, el hueco y lo lleno, con su brillo. Regresa lo lleno
local function vestirBarra(f)
	crear("Frame", { Position = UDim2.fromOffset(-3, 0), Size = UDim2.new(1, 6, 1, 0), BackgroundColor3 = BORDE, BorderSizePixel = 0 }, f)
	crear("Frame", { Position = UDim2.fromOffset(0, -3), Size = UDim2.new(1, 0, 1, 6), BackgroundColor3 = BORDE, BorderSizePixel = 0 }, f)
	crear("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = HUECO, BorderSizePixel = 0 }, f)
	local llena = crear("Frame", { Size = UDim2.fromScale(0, 1), BorderSizePixel = 0 }, f)
	crear("Frame", { Size = UDim2.new(1, 0, 0, 3), BackgroundColor3 = BLANCO, BackgroundTransparency = 0.75, BorderSizePixel = 0, ZIndex = 3 }, llena)
	return llena
end
local barritaLlena = vestirBarra(barrita)
-- la carga en partes: las que ya se llenaron se aclaran, y una raya separa cada una
local barritaHechas = crear("Frame", { Size = UDim2.fromScale(0, 1), BorderSizePixel = 0, ZIndex = 2 }, barrita)
local barritaCortes = {}
for i = 1, 2 do barritaCortes[i] = crear("Frame", { AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.new(0, 4, 1, 0), BackgroundColor3 = BORDE, BorderSizePixel = 0, ZIndex = 4, Visible = false }, barrita) end
-- n: cuántas trae (con fracción: la que se va llenando o gastando); tope: cuántas le caben
local function pintarReserva(n, tope, color, dibujo, letrero)
	if not reservaDibujos[dibujo] then
		local x, y = Dibujitos.mide(dibujo)
		reservaDibujos[dibujo] = crear("Frame", { Name = dibujo, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 15, 0.5, 0), Size = UDim2.fromOffset(x * 2, y * 2), BackgroundTransparency = 1 }, reserva)
		Dibujitos.pintar(dibujo, reservaDibujos[dibujo], 2)
	end
	for nombre, f in reservaDibujos do f.Visible = nombre == dibujo end
	local hueco = 9 -- entre una parte y otra, contando las dos orillas
	local ancho = (118 - hueco * (tope - 1)) / tope
	for i = 1, math.max(tope, #reservaPartes) do
		local p = reservaPartes[i]
		if not p then
			p = { f = crear("Frame", { Name = "Parte" .. i, BackgroundTransparency = 1 }, reserva) }
			p.llena = vestirBarra(p.f)
			reservaPartes[i] = p
		end
		p.f.Visible = i <= tope
		local k = math.clamp(n - i + 1, 0, 1)
		p.f.Position, p.f.Size = UDim2.fromOffset(math.floor(69 + (i - 1) * (ancho + hueco) + 0.5), 4), UDim2.fromOffset(math.floor(ancho + 0.5), 12)
		p.llena.Size = UDim2.fromScale(k, 1)
		p.llena.BackgroundColor3 = if k >= 1 then color else color:Lerp(HUECO, 0.45) -- la que no está entera se ve apagada: todavía no cuenta
	end
	reservaNumero.Text, reservaTexto.Text = tostring(math.floor(n + 0.001)), letrero
end
local barritaTexto = letra({ AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 0, -6), Size = UDim2.fromOffset(210, 18), TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.GothamBold, TextSize = 16, TextStrokeTransparency = 0.3, TextColor3 = BLANCO }, barrita)
local puntas, seVe = {}, 0
local function punta(nombre)
	if not puntas[nombre] and Dibujitos.existe(nombre) then
		local x, y = Dibujitos.mide(nombre)
		local p = if nombre == "bala" and not tactil then 3 else 2
		puntas[nombre] = crear("Frame", { Name = nombre, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(1, 9, 0.5, 0), Size = UDim2.fromOffset(x * p, y * p), BackgroundTransparency = 1 }, barrita)
		Dibujitos.pintar(nombre, puntas[nombre], p)
	end
	for n, f in puntas do f.Visible = n == nombre end
end
RunService.Heartbeat:Connect(function(dt)
	local t0, dura, partes, col, lista, dibujo = table.unpack((yo:GetAttribute("LabCarga") or ""):split("|"))
	local k, color, texto
	if dibujo then
		k = math.clamp((workspace:GetServerTimeNow() - tonumber(t0)) / tonumber(dura), 0, 1)
		color, texto = if k >= 1 then Color3.fromRGB(255, 215, 90) else Color3.fromHex(col), if k >= 1 then lista else ""
	else
		local d, cuanto, tinte = table.unpack((yo:GetAttribute("LabBarrita") or ""):split("|"))
		local h = yo.Character and yo.Character:FindFirstChildOfClass("Humanoid")
		if cuanto and h and h.Health > 0 then
			dibujo, color, texto = d, Color3.fromHex(tinte), ""
			k = tonumber(cuanto)
			if barrita.Visible then k = barritaLlena.Size.X.Scale + (k - barritaLlena.Size.X.Scale) * math.min(1, dt * 12) end -- que no brinque entre un aviso y otro
		end
	end
	if k and tactil then
		barrita.Position = UDim2.new(1, -100, 1, -ARRIBA_DE_SALTAR - (if reserva.Visible or recurso.Visible then 40 else 10)) -- si hay miel u hojas, encima de ellas
	elseif k then
		local y = alturaBarrita(if lista then 32 else 20) -- la que trae letrero necesita más aire arriba
		barritaY = if barrita.Visible then barritaY + (y - barritaY) * math.min(1, dt * 10) else y
		barrita.Position = UDim2.new(0.5, 0, 0, barritaY)
	end
	barrita.Visible = k ~= nil
	seVe = if k then math.min(1, seVe + dt / 0.12) else 0
	if not k then return end
	punta(dibujo)
	barritaEscala.Scale = (0.7 + 0.3 * seVe) * (if tactil then 0.85 else TELE)
	barritaLlena.Size, barritaLlena.BackgroundColor3, barritaTexto.Text = UDim2.fromScale(k, 1), color, texto
	local n = if lista then tonumber(partes) else 1
	barritaHechas.Visible = n > 1 and k < 1
	barritaHechas.Size, barritaHechas.BackgroundColor3 = UDim2.fromScale(math.floor(k * n) / n, 1), color:Lerp(BLANCO, 0.4)
	for i, x in barritaCortes do
		x.Visible = i < n
		x.Position = UDim2.fromScale(i / n, 0)
	end
end)

-- panel chico de la izquierda
local caja = redondo(crear("ScrollingFrame", { Name = "Caja", Position = UDim2.fromOffset(14, 50), Size = UDim2.fromOffset(212, 100), CanvasSize = UDim2.new(), ScrollBarThickness = 4, ScrollingDirection = Enum.ScrollingDirection.Y, BackgroundColor3 = OSCURO, BackgroundTransparency = 0.15, BorderSizePixel = 0 }, soloPruebas), 10)
crear("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 10), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, caja)
local listaCaja = crear("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, caja)
local ALTO = if tactil then 36 else 28 -- para el dedo, más altos
local vezOrden = 0
local function sigue() vezOrden += 1 return vezOrden end
local menu
local especieTexto = letra({ LayoutOrder = sigue(), Size = UDim2.new(1, 0, 0, 34), Font = Enum.Font.GothamBold, TextSize = 15 }, caja)
boton({ Name = "Menu", Text = "ELEGIR ESPECIE" .. (if tactil then "" else "  [M]"), LayoutOrder = sigue(), Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = Color3.fromRGB(150, 95, 210), TextSize = 15 }, caja, function() menu.Visible = not menu.Visible end)
local function filaFormas(que)
	local fila = crear("Frame", { Name = que, LayoutOrder = sigue(), Size = UDim2.new(1, 0, 0, ALTO * 2 + 6), BackgroundTransparency = 1 }, caja)
	crear("UIGridLayout", { CellSize = UDim2.new(0.5, -3, 0, ALTO), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder }, fila)
	for n, f in BASE do boton({ Name = "Forma" .. n, Text = f.nombre, LayoutOrder = n }, fila, function() Pide:FireServer(que, n) end) end
	return fila
end
local misFormas = filaFormas("forma")
-- al viajar, la cámara queda detrás de la hormiga y no viendo al lado contrario
local function viajar(donde)
	Pide:FireServer(donde)
	task.delay(0.35, function()
		local r = yo.Character and yo.Character:FindFirstChild("HumanoidRootPart")
		if r then workspace.CurrentCamera.CFrame = CFrame.lookAt(r.Position - r.CFrame.LookVector * 16 + Vector3.new(0, 8, 0), r.Position) end
	end)
end
local bando = boton({ Name = "Bando", Text = "", LayoutOrder = sigue(), Size = UDim2.new(1, 0, 0, ALTO) }, caja, function() viajar("bando") end)
local sinEsperas = boton({ Name = "SinEsperas", Text = "", LayoutOrder = sigue(), Size = UDim2.new(1, 0, 0, ALTO) }, caja, function() Pide:FireServer("sinEsperas") end)
boton({ Name = "Curar", Text = "Curarme", LayoutOrder = sigue(), Size = UDim2.new(1, 0, 0, ALTO) }, caja, function() Pide:FireServer("curar") end)
local rivalTexto = letra({ LayoutOrder = sigue(), Size = UDim2.new(1, 0, 0, 18), Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = Color3.fromRGB(255, 205, 110) }, caja)
filaFormas("rivalForma")
local pelea = boton({ Name = "Rival", LayoutOrder = sigue(), Size = UDim2.new(1, 0, 0, ALTO) }, caja, function() Pide:FireServer("rival") end)
boton({ Name = "Batalla", Text = "Batalla 6 contra 6 al azar", LayoutOrder = sigue(), Size = UDim2.new(1, 0, 0, ALTO), BackgroundColor3 = Color3.fromRGB(160, 90, 40) }, caja, function() viajar("batalla") end)
do
	local fila = crear("Frame", { LayoutOrder = sigue(), Size = UDim2.new(1, 0, 0, ALTO), BackgroundTransparency = 1 }, caja)
	boton({ Name = "Inicio", Text = "Ir al centro", Size = UDim2.new(0.5, -3, 1, 0) }, fila, function() viajar("inicio") end)
	boton({ Name = "Museo", Text = "Ir al museo", Size = UDim2.new(0.5, -3, 1, 0), Position = UDim2.new(0.5, 3, 0, 0) }, fila, function() viajar("museo") end)
end
local dano = letra({ LayoutOrder = sigue(), Size = UDim2.new(1, 0, 0, 18), TextSize = 13, TextColor3 = Color3.fromRGB(255, 160, 130), Text = "" }, caja)
-- en pantallas chicas el panel empieza cerrado, para no tapar el juego, y se recorre con el dedo
local chico, abierta = false, true
local atajos = crear("Frame", { Name = "Atajos", Position = UDim2.fromOffset(14, 6), Size = UDim2.fromOffset(230, 38), BackgroundTransparency = 1, Visible = false }, soloPruebas)
local function acomodar()
	local alto = gui.AbsoluteSize.Y
	local cabe = listaCaja.AbsoluteContentSize.Y + 20
	caja.CanvasSize = UDim2.fromOffset(0, cabe)
	caja.Size = UDim2.fromOffset(212, math.min(cabe, math.max(120, alto - 60)))
	caja.Visible = abierta and not (menu and menu.Visible)
	atajos.Visible = chico and not (menu and menu.Visible)
end
boton({ Name = "Panel", Text = "PRUEBAS", Size = UDim2.fromOffset(104, 38), BackgroundColor3 = OSCURO, TextSize = 14 }, atajos, function() abierta = not abierta acomodar() end)
boton({ Name = "Especies", Text = "ESPECIES", Position = UDim2.fromOffset(110, 0), Size = UDim2.fromOffset(104, 38), BackgroundColor3 = Color3.fromRGB(150, 95, 210), TextSize = 14 }, atajos, function() menu.Visible = true end)
local function ajustar()
	local era = chico
	chico = tactil or gui.AbsoluteSize.Y < 500 -- en tablet también: abierto tapa donde va el pulgar que camina
	if chico ~= era then abierta = not chico end
	acomodar()
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(ajustar)
listaCaja:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(acomodar)

---------------------------------------------------------------- menú grande de especies
menu = redondo(crear("Frame", { Name = "MenuEspecies", Visible = false, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0.94, 0, 0.9, 0), BackgroundColor3 = OSCURO, BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 20, Active = true }, soloPruebas), 14)
crear("UISizeConstraint", { MaxSize = Vector2.new(1120, 680) }, menu)
letra({ Position = UDim2.fromOffset(18, 12), Size = UDim2.new(0.6, 0, 0, 28), Text = "ESPECIES  ·  " .. #orden, Font = Enum.Font.GothamBold, TextSize = 21, ZIndex = 21 }, menu)
boton({ Name = "Cerrar", Text = "X", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 10), Size = UDim2.fromOffset(38, 32), ZIndex = 22, TextSize = 17 }, menu, function() menu.Visible = false end)
local rejilla = crear("ScrollingFrame", { Name = "Rejilla", Position = UDim2.fromOffset(14, 50), Size = UDim2.new(0.56, -20, 1, -64), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 8, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 21 }, menu)
crear("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, rejilla)
-- dos grupos de tarjetas: las que sí están en el juego y, abajo y separadas, las que todavía no
local function grupo(orden0, titulo, color, n, arriba)
	letra({ Name = "Titulo" .. orden0, LayoutOrder = orden0, Size = UDim2.new(1, -8, 0, 20 + arriba), Text = `{titulo}  ·  {n}`, Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = color, TextYAlignment = Enum.TextYAlignment.Bottom, ZIndex = 22 }, rejilla)
	local f = crear("Frame", { Name = "Grupo" .. orden0, LayoutOrder = orden0 + 1, Size = UDim2.new(1, 0, 0, math.ceil(n / 3) * 82), BackgroundTransparency = 1, ZIndex = 21 }, rejilla)
	crear("UIGridLayout", { CellSize = UDim2.new(0.333, -8, 0, 74), CellPadding = UDim2.fromOffset(8, 8), FillDirectionMaxCells = 3, SortOrder = Enum.SortOrder.LayoutOrder }, f)
	return f
end
local cuantas = 0
for _, id in orden do if EN_JUEGO[id] then cuantas += 1 end end
local grupoSi = grupo(1, "YA ESTÁN EN EL JUEGO", Color3.fromRGB(150, 220, 130), cuantas, 0)
local grupoNo = grupo(3, "TODAVÍA NO ESTÁN", Color3.fromRGB(170, 160, 150), #orden - cuantas, 28)
local lado = crear("ScrollingFrame", { Name = "Detalle", Position = UDim2.new(0.56, 6, 0, 50), Size = UDim2.new(0.44, -20, 1, -64), BackgroundColor3 = Color3.fromRGB(42, 35, 30), BorderSizePixel = 0, ScrollBarThickness = 6, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 21 }, menu)
redondo(lado, 10)
crear("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 12), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 14) }, lado)
crear("UIListLayout", { Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder }, lado)

ajustar()

-- votos: se quedan mientras dura la partida y salen en un texto que se puede copiar
local votos = {}
local tarjetas = {}
local resumen
local function pintarVotos()
	local si, no = {}, {}
	for _, id in orden do
		if votos[id] == 1 then table.insert(si, Especies[id].nombre) elseif votos[id] == -1 then table.insert(no, Especies[id].nombre) end
		tarjetas[id].voto.Text = if votos[id] == 1 then "👍" elseif votos[id] == -1 then "👎" else ""
	end
	if resumen then resumen.Text = "Me gustan: " .. (if #si > 0 then table.concat(si, ", ") else "—") .. "\nNo me gustan: " .. (if #no > 0 then table.concat(no, ", ") else "—") end
end

local elegida
local giro
local function detalle(id)
	elegida = id
	local e = Especies[id]
	for _, o in lado:GetChildren() do if o:IsA("GuiObject") then o:Destroy() end end
	if giro then giro:Disconnect() giro = nil end
	local n = 0
	local function pon(o) n += 1 o.LayoutOrder = n o.ZIndex = 22 return o end
	-- la hormiga dando vueltas
	local vista = pon(redondo(crear("ViewportFrame", { Size = UDim2.new(1, 0, 0, if gui.AbsoluteSize.Y < 560 then 72 else 190), BackgroundColor3 = Color3.fromRGB(88, 104, 76), BorderSizePixel = 0, Ambient = Color3.fromRGB(150, 150, 150), LightColor = Color3.fromRGB(255, 245, 225), LightDirection = Vector3.new(-1, -1.5, -0.6) }, lado), 10))
	local zona = workspace.Mundo:FindFirstChild("Pruebas")
	local original = zona and zona.Museo:FindFirstChild(id)
	if original then
		local m = original:Clone()
		m.Parent = vista
		local medio, tam = m:GetBoundingBox()
		local cam = crear("Camera", { FieldOfView = 35 }, vista)
		vista.CurrentCamera = cam
		local a = 2.6
		giro = RunService.RenderStepped:Connect(function(dt)
			if not vista.Parent or not menu.Visible then return end
			a += dt * 0.6
			local lejos = tam.Magnitude * 1.25
			cam.CFrame = CFrame.lookAt(medio.Position + Vector3.new(math.sin(a) * lejos, lejos * 0.42, math.cos(a) * lejos), medio.Position)
		end)
	end
	local function parrafo(t, props)
		local base = { Text = t, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }
		for k, v in props or {} do base[k] = v end
		return pon(letra(base, lado))
	end
	parrafo(e.nombre, { Font = Enum.Font.GothamBold, TextSize = 21 })
	local fila = pon(crear("Frame", { Size = UDim2.new(1, 0, 0, 38), BackgroundTransparency = 1 }, lado))
	boton({ Name = "Ser", Text = "SER ESTA", Size = UDim2.new(0.4, -4, 1, 0), BackgroundColor3 = Color3.fromRGB(80, 150, 75), TextSize = 15, ZIndex = 23 }, fila, function() Pide:FireServer("especie", id) menu.Visible = false if chico then abierta = false acomodar() end end)
	boton({ Name = "DeRival", Text = "DE RIVAL", Size = UDim2.new(0.3, -4, 1, 0), Position = UDim2.new(0.4, 2, 0, 0), BackgroundColor3 = Color3.fromRGB(160, 60, 45), ZIndex = 23 }, fila, function() Pide:FireServer("rivalEspecie", id) end)
	boton({ Name = "Si", Text = "👍", Size = UDim2.new(0.15, -3, 1, 0), Position = UDim2.new(0.7, 3, 0, 0), TextSize = 19, ZIndex = 23 }, fila, function() votos[id] = if votos[id] == 1 then nil else 1 pintarVotos() end)
	boton({ Name = "No", Text = "👎", Size = UDim2.new(0.15, -3, 1, 0), Position = UDim2.new(0.85, 3, 0, 0), TextSize = 19, ZIndex = 23 }, fila, function() votos[id] = if votos[id] == -1 then nil else -1 pintarVotos() end)
	parrafo((e.rol or "") .. "  ·  " .. (e.cientifico or ""), { TextColor3 = colorRol(e.rol):Lerp(BLANCO, 0.35), Font = Enum.Font.GothamBold, TextSize = 14 })
	parrafo(e.lema or "", { TextColor3 = Color3.fromRGB(255, 225, 160), TextSize = 15 })
	-- barras contra la hormiga normal
	for _, x in { { "Vida", "vida" }, { "Mordida", "dano" }, { "Velocidad", "velocidad" }, { "Alcance", "alcance" } } do
		local v = (e.stats and e.stats[x[2]]) or 1
		local f = pon(crear("Frame", { Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1 }, lado))
		letra({ Text = x[1], Size = UDim2.new(0, 80, 1, 0), TextSize = 13, ZIndex = 23 }, f)
		local fondo = redondo(crear("Frame", { Position = UDim2.new(0, 84, 0, 3), Size = UDim2.new(1, -140, 0, 10), BackgroundColor3 = Color3.fromRGB(20, 17, 15), BorderSizePixel = 0, ZIndex = 23 }, f), 5)
		redondo(crear("Frame", { Size = UDim2.fromScale(math.clamp(v / 2, 0.04, 1), 1), BackgroundColor3 = if v > 1.05 then Color3.fromRGB(110, 200, 100) elseif v < 0.95 then Color3.fromRGB(215, 110, 80) else Color3.fromRGB(200, 185, 150), BorderSizePixel = 0, ZIndex = 24 }, fondo), 5)
		letra({ Text = ("%d%%"):format(math.round(v * 100)), Size = UDim2.new(0, 48, 1, 0), Position = UDim2.new(1, -48, 0, 0), TextSize = 13, ZIndex = 23 }, f)
	end
	if e.pasiva then parrafo("PASIVA  ·  " .. e.pasiva.nombre .. "\n" .. e.pasiva.texto, { TextSize = 14 }) end
	for i, h in e.habilidades or {} do
		parrafo(("%s  ·  %s   (%s, desde %s)\n%s"):format(teclas[i], h.nombre:upper(), if h.gasta then `gasta {h.gasta}` elseif (h.espera or 6) > 900 then "se recarga mordiendo" else `{h.espera or 6} s`, BASE[h.desde or i + 1].nombre, h.texto), { TextSize = 14, TextColor3 = if i == 1 then Color3.fromRGB(215, 235, 255) else Color3.fromRGB(255, 215, 190) })
	end
	if e.real then parrafo("EN LA VIDA REAL\n" .. e.real, { TextSize = 13, TextColor3 = Color3.fromRGB(190, 215, 175) }) end
	parrafo("TUS VOTOS (tócalo y copia con Ctrl+A, Ctrl+C)", { TextSize = 12, TextColor3 = Color3.fromRGB(170, 160, 150) })
	resumen = pon(redondo(crear("TextBox", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = Color3.fromRGB(20, 17, 15), BorderSizePixel = 0, TextEditable = false, ClearTextOnFocus = false, Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = BLANCO, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, MultiLine = true }, lado)))
	for i, t in tarjetas do t.borde.Transparency = if i == id then 0 else 0.75 end
	pintarVotos()
end
for i, id in orden do
	local e = Especies[id]
	local b = boton({ Name = id, Text = "", LayoutOrder = i, BackgroundColor3 = colorRol(e.rol):Lerp(OSCURO, 0.55), ZIndex = 22 }, if EN_JUEGO[id] then grupoSi else grupoNo, function() detalle(id) end)
	letra({ Position = UDim2.fromOffset(9, 7), Size = UDim2.new(1, -30, 0, 36), Text = e.nombre, Font = Enum.Font.GothamBold, TextSize = 14, ZIndex = 23 }, b)
	letra({ Position = UDim2.new(0, 9, 1, -22), Size = UDim2.new(1, -12, 0, 16), Text = e.rol or "", TextSize = 12, TextColor3 = colorRol(e.rol):Lerp(BLANCO, 0.5), ZIndex = 23 }, b)
	local voto = letra({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -6, 0, 6), Size = UDim2.fromOffset(22, 22), Text = "", TextSize = 16, ZIndex = 23 }, b)
	tarjetas[id] = { voto = voto, borde = crear("UIStroke", { Color = colorRol(e.rol), Thickness = 2, Transparency = 0.75, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, b) }
end
Mando.menu({ gui = menu, orden = 20, abierto = function() return menu.Visible end, atras = function() menu.Visible = false end,
	primero = function() return tarjetas[elegida or yo:GetAttribute("Especie") or orden[1]].voto.Parent end })
menu:GetPropertyChangedSignal("Visible"):Connect(function()
	acomodar()
	if menu.Visible then detalle(elegida or yo:GetAttribute("Especie") or orden[1]) end
end)

-- atrapada (Camponotus): saltar ayuda a zafarte (espacio, o el botón de saltar en celular). También cuenta cada clic o toque.
-- El espacio y la A del control llegan siempre como "procesado", porque son para saltar: por eso aquí se revisa aparte si está escribiendo
local function escribiendo()
	if UIS:GetFocusedTextBox() then return true end
	local chat = game:GetService("TextChatService"):FindFirstChildOfClass("ChatInputBarConfiguration")
	return chat ~= nil and chat.IsFocused
end
UIS.InputBegan:Connect(function(i)
	if not yo:GetAttribute("LabZafar") then return end
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch or i.KeyCode == Mando.MORDER or i.KeyCode == Mando.SALTAR or (i.KeyCode == Enum.KeyCode.Space and not escribiendo()) then
		Pide:FireServer("zafar")
		zafar.Size = UDim2.fromOffset(384, 40) -- la barra brinca con cada clic, sin esperar al servidor
		C.tween(zafar, 0.12, { Size = UDim2.fromOffset(360, 34) })
	end
end)
UIS.InputBegan:Connect(function(i, procesado)
	if procesado or (i.UserInputType.Name:find("Gamepad") and Mando.enMenu()) then return end
	if i.KeyCode == Enum.KeyCode.E or i.KeyCode == Mando.HABILIDAD[1] then apretar(1, i)
	elseif i.KeyCode == Enum.KeyCode.F or i.KeyCode == Mando.HABILIDAD[2] then apretar(2, i)
	elseif enPruebas and (i.KeyCode == Enum.KeyCode.M or i.KeyCode == Mando.MAPA) then menu.Visible = not menu.Visible end
end)

-- refresco
task.spawn(function()
	while true do
		task.wait(0.1)
		local e = Especies[yo:GetAttribute("Especie") or ""]
		local forma = yo:GetAttribute("Forma") or 1
		if e then
			especieTexto.Text = e.nombre .. "\n" .. (e.rol or "")
			especieTexto.TextColor3 = colorRol(e.rol):Lerp(BLANCO, 0.45)
		end
		for n, x in botones do
			local h = e and e.habilidades and e.habilidades[n]
			if h and h.soloPartida and (enPruebas or forma < h.desde) then h = nil end
			x.b.Visible = h ~= nil and not menu.Visible and (enPruebas or (yo.Character ~= nil and RS:GetAttribute("Fase") ~= "fin"))
			if h then
				local desde = h.desde or n + 1
				local falta = (yo:GetAttribute("LabEspera" .. n) or 0) - workspace:GetServerTimeNow()
				local otra = h.repite and yo.Character and table.find((yo.Character:GetAttribute("Estados") or ""):split(","), h.repite.estado) ~= nil -- en uso: el botón hace otra cosa
				if otra then falta = 0 end
				local queda = h.gasta and tonumber((yo:GetAttribute("LabRecurso") or ""):match("|(.-)|"))
				local lista = forma >= desde and falta <= 0 and (otra or not (queda and queda < h.gasta)) -- sin hojas se ve apagado
				x.ropa.lista(lista)
				x.ropa.pon(h.nombre, if forma >= desde and falta > 0 and falta <= 900 then math.ceil(falta) else nil,
					if otra then h.repite.texto elseif forma < desde then "Desde " .. BASE[desde].nombre elseif falta > 900 then "MUERDE" else nil)
				if lista and x.lista == false then x.ropa.brincar() end -- volvió a estar lista
				x.lista = lista
			end
		end
		if not tactil then -- de derecha a izquierda: F si la tiene, E y el ataque
			local corre = -32 * TELE
			for n = 2, 1, -1 do
				if botones[n].b.Visible then botones[n].b.Position = UDim2.new(1, corre, 1, -47 * TELE) corre -= 134 * TELE end
			end
			if ataque then
				ataque.b.Visible, ataque.b.Position = botones[1].b.Visible, UDim2.new(1, corre, 1, -47 * TELE)
				ataque.ropa.lista(not (yo.Character ~= nil and yo.Character:GetAttribute("BocaLlena") == true))
			end
		end
		for n = 1, 4 do misFormas["Forma" .. n].BackgroundColor3 = if n == forma then Color3.fromRGB(80, 150, 75) else CAFE end
		local roja = yo:GetAttribute("Colonia") == 1
		bando.Text = if roja then "Bando: ROJAS (cambiar)" else "Bando: NEGRAS (cambiar)"
		bando.BackgroundColor3 = if roja then Color3.fromRGB(165, 55, 40) else Color3.fromRGB(45, 45, 52)
		local s = yo:GetAttribute("LabSinEsperas")
		sinEsperas.Text = if s then "Sin esperas: SÍ" else "Sin esperas: no"
		sinEsperas.BackgroundColor3 = if s then Color3.fromRGB(80, 150, 75) else CAFE
		local z = yo:GetAttribute("LabZafar")
		zafar.Visible = z ~= nil
		if z then
			local lleva, meta = z:match("^(%d+)|(%d+)$")
			zafarBarra.Size = UDim2.fromScale(math.clamp(tonumber(lleva) / tonumber(meta), 0, 1), 1)
			zafarTexto.Text = (if Mando.activo() then `¡PICA {Mando.nombre(Mando.SALTAR)} PARA ZAFARTE!` elseif tactil then "¡TOCA SALTAR PARA ZAFARTE!" else "¡PICA ESPACIO PARA ZAFARTE!") .. `  {lleva} / {meta}`
		end
		local p = yo:GetAttribute("RivalPelea")
		pelea.Text = if p then "Rival: peleando" else "Rival: quieta (toca para pelear)"
		pelea.BackgroundColor3 = if p then Color3.fromRGB(160, 60, 45) else CAFE
		local re = Especies[yo:GetAttribute("RivalEspecie") or "Solenopsis"]
		rivalTexto.Text = "Rival: " .. (if re then re.nombre else "")
		dano.Text = yo:GetAttribute("LabDano") or ""
		local rec = yo:GetAttribute("LabRecurso")
		-- mientras corre una cuenta regresiva, esa barra la enseña
		local que, fin, dura, tinte = (yo:GetAttribute("LabCuenta") or ""):match("^(.-)|(.-)|(.-)|(.-)$")
		local resta = if que then tonumber(fin) - workspace:GetServerTimeNow() else 0
		local trae = (rec or ""):split("|")
		reserva.Visible = resta <= 0 and trae[5] ~= nil
		recurso.Visible = resta > 0 or (rec ~= nil and trae[5] == nil)
		if reserva.Visible then
			pintarReserva(tonumber(trae[2]), tonumber(trae[3]), Color3.fromHex(trae[4]), trae[5], trae[6])
			continue
		end
		if resta > 0 then
			recursoBarra.Size = UDim2.fromScale(math.clamp(resta / tonumber(dura), 0, 1), 1)
			recursoBarra.BackgroundColor3 = Color3.fromHex(tinte)
			recursoTexto.Text = ("%s: %.1f s"):format(que, resta)
			continue
		end
		if rec then
			local n, c, m, col = rec:match("^([^|]*)|([^|]*)|([^|]*)|([^|]*)")
			c, m = tonumber(c) or 0, tonumber(m) or 1
			recursoBarra.Size = UDim2.fromScale(math.clamp(c / m, 0, 1), 1)
			recursoBarra.BackgroundColor3 = Color3.fromHex(col)
			recursoTexto.Text = ("%s  %g / %g"):format(n, math.floor(c * 10 + 0.5) / 10, m)
		end
	end
end)
