-- Controles, interfaz y animación de patas/mandíbulas.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local CollectionService = game:GetService("CollectionService")
local StarterGui = game:GetService("StarterGui")

local Config = require(RS:WaitForChild("Config"))
local Sonidos = require(RS:WaitForChild("Sonidos"))
local R = RS:WaitForChild("Remotos")
local yo = Players.LocalPlayer
while not yo:GetAttribute("Colonia") do yo:GetAttributeChangedSignal("Colonia"):Wait() end

-- sonidos que dependen de lo que confirma el servidor
local tierraAntes, formaAntes = yo:GetAttribute("Tierra"), yo:GetAttribute("Forma")
yo:GetAttributeChangedSignal("Tierra"):Connect(function()
	local t = yo:GetAttribute("Tierra")
	if t == tierraAntes - 1 then Sonidos.tocar("poner", yo.Character and yo.Character:FindFirstChild("HumanoidRootPart")) end
	tierraAntes = t
end)
yo:GetAttributeChangedSignal("Forma"):Connect(function()
	local f = yo:GetAttribute("Forma")
	if f > formaAntes then Sonidos.tocar("evolucionar") end
	formaAntes = f
end)
RS:GetAttributeChangedSignal("Ganadora"):Connect(function()
	if RS:GetAttribute("Ganadora") == yo:GetAttribute("Colonia") then Sonidos.tocar("victoria") end
end)

for _, t in { "Health", "Backpack", "EmotesMenu" } do
	pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType[t], false) end)
end

local function miColor() return Config.COLONIAS[yo:GetAttribute("Colonia")].brillo end

---------------------------------------------------------------- interfaz
local gui = Instance.new("ScreenGui")
gui.Name = "Interfaz"
gui.ResetOnSpawn = false
gui.Parent = yo:WaitForChild("PlayerGui")

local function crear(clase, props, padre)
	local o = Instance.new(clase)
	for k, v in props do o[k] = v end
	o.Parent = padre or gui
	return o
end
local function redondo(o, r) crear("UICorner", { CornerRadius = UDim.new(0, r or 8) }, o) return o end
local function texto(props, padre)
	local base = { BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextColor3 = Color3.new(1, 1, 1), TextSize = 16, TextStrokeTransparency = 0.6 }
	for k, v in props do base[k] = v end
	return crear("TextLabel", base, padre)
end
local function barra(pos, tam, ancla, color)
	local f = redondo(crear("Frame", { Position = pos, Size = tam, AnchorPoint = ancla, BackgroundColor3 = Color3.fromRGB(20, 18, 16), BackgroundTransparency = 0.3, BorderSizePixel = 0 }))
	local r = redondo(crear("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = color, BorderSizePixel = 0 }, f))
	local t = texto({ Size = UDim2.fromScale(1, 1), TextSize = 13, ZIndex = 3 }, f)
	return r, t
end

local reinaBarra, reinaTexto = {}, {}
for c = 1, 2 do
	local lado = if c == 1 then -1 else 1
	reinaBarra[c], reinaTexto[c] = barra(UDim2.new(0.5, 50 * lado, 0, 10), UDim2.new(0.26, 0, 0, 22), Vector2.new(if c == 1 then 1 else 0, 0), Config.COLONIAS[c].brillo:Lerp(Color3.new(0, 0, 0), 0.35))
end
local reloj = texto({ Position = UDim2.new(0.5, 0, 0, 8), AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(90, 26), TextSize = 20 })

local vidaBarra, vidaTexto = barra(UDim2.new(0.5, 0, 1, -16), UDim2.fromOffset(300, 22), Vector2.new(0.5, 1), Color3.fromRGB(95, 175, 80))
local adnBarra, adnTexto = barra(UDim2.new(0.5, 0, 1, -44), UDim2.fromOffset(300, 22), Vector2.new(0.5, 1), Color3.fromRGB(150, 95, 210))
local formaTexto = texto({ Position = UDim2.new(0.5, 0, 1, -70), AnchorPoint = Vector2.new(0.5, 1), Size = UDim2.fromOffset(300, 24), TextSize = 20 })
local tierraTexto = texto({ Position = UDim2.new(0.5, 162, 1, -16), AnchorPoint = Vector2.new(0, 1), Size = UDim2.fromOffset(120, 22), TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Color3.fromRGB(225, 180, 130) })
tierraTexto.Visible = Config.EXCAVAR
local botonEvo = redondo(crear("TextButton", { Name = "Evolucionar", Position = UDim2.new(0.5, 0, 1, -100), AnchorPoint = Vector2.new(0.5, 1), Size = UDim2.fromOffset(260, 40),
	BackgroundColor3 = Color3.fromRGB(150, 95, 210), TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = 18, Visible = false }))
local ayuda = texto({ Position = UDim2.new(0, 14, 1, -14), AnchorPoint = Vector2.new(0, 1), Size = UDim2.fromOffset(300, 90), TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Bottom,
	Text = (if Config.EXCAVAR then "Clic: morder al enemigo marcado; si no hay, cavar\nF o R: poner tierra" else "Clic: morder al enemigo marcado") .. "\nE: evolucionar\nCamina contra un muro para trepar", Font = Enum.Font.GothamMedium })
local avisos = crear("Frame", { BackgroundTransparency = 1, Position = UDim2.new(0.5, 0, 0, 70), AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(600, 200) })
crear("UIListLayout", { HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 2) }, avisos)

R.Aviso.OnClientEvent:Connect(function(t, color)
	if t == "¡ATACAN A TU REINA!" then Sonidos.tocar("alerta") end
	local l = texto({ Size = UDim2.new(1, 0, 0, 24), Text = t, TextColor3 = color, TextSize = 18 }, avisos)
	local filas = {}
	for _, h in avisos:GetChildren() do if h:IsA("TextLabel") then table.insert(filas, h) end end
	if #filas > 6 then filas[1]:Destroy() end
	task.wait(3)
	TweenService:Create(l, TweenInfo.new(0.6), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	task.wait(0.6)
	l:Destroy()
end)

-- letreros de los nidos y vida de las reinas sobre el mapa
for c, col in Config.COLONIAS do
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.Transparency = true, false, false, 1
	p.Size = Vector3.one
	p.Position = Config.punto(c, 15, 15, 0) + Vector3.new(0, 34, 0)
	p.Parent = workspace
	local b = crear("BillboardGui", { Size = UDim2.fromOffset(160, 24), AlwaysOnTop = true, Adornee = p }, gui)
	local l = texto({ Size = UDim2.fromScale(1, 1), TextColor3 = col.brillo, TextSize = 15 }, b)
	local function poner() l.Text = if yo:GetAttribute("Colonia") == c then "▼ TU NIDO" else "▼ NIDO ENEMIGO" end
	poner()
	yo:GetAttributeChangedSignal("Colonia"):Connect(poner)
end

---------------------------------------------------------------- acciones
local ultimaMordida = 0
local soloTactil = UIS.TouchEnabled and not UIS.MouseEnabled
local mordiendo = false
local peleando = false -- si el clic empezó en pelea, no cava hasta que lo sueltes
local ultimoEnemigo = 0 -- última vez que hubo un enemigo al alcance
local objetivo -- posición del enemigo marcado: a ese le va la mordida
local giroHasta = 0
local impulsos = {} -- [modelo] = momento de la última mordida

local function miCuerpo()
	local m = yo.Character
	local h = m and m:FindFirstChildOfClass("Humanoid")
	local r = m and m:FindFirstChild("HumanoidRootPart")
	if h and r and h.Health > 0 then return m, h, r end
	return nil
end

local function morder()
	local m, _, r = miCuerpo()
	if not m then return end
	local f = Config.FORMAS[yo:GetAttribute("Forma")]
	if os.clock() - ultimaMordida < f.espera then return end
	ultimaMordida = os.clock()
	impulsos[m] = os.clock()
	if objetivo then
		-- voltear hacia el enemigo y dar un pasito si está justo fuera de alcance
		local d = objetivo - r.Position
		local dir = Vector3.new(d.X, 0, d.Z)
		if dir.Magnitude > 0.1 then
			giroHasta = os.clock() + 0.25
			r.CFrame = CFrame.lookAt(r.Position, r.Position + dir)
			if dir.Magnitude > f.alcance * 0.7 then
				r.AssemblyLinearVelocity = dir.Unit * 45 + Vector3.new(0, r.AssemblyLinearVelocity.Y, 0)
			end
		end
	end
	Sonidos.tocar("morder", r)
	R.Morder:FireServer()
end

---------------------------------------------------------------- bloques: apuntar, quitar, poner
local mundo = workspace:WaitForChild("Mundo")
local rayoMundo = RaycastParams.new()
rayoMundo.FilterType = Enum.RaycastFilterType.Include
rayoMundo.FilterDescendantsInstances = { mundo }

local marco = crear("SelectionBox", { LineThickness = 0.06, Color3 = Color3.new(1, 1, 1), SurfaceTransparency = 0.85, SurfaceColor3 = Color3.new(1, 1, 1) }, workspace)
local apuntado, cara -- pieza bajo el cursor y lado que se ve
local toque, toqueHasta = nil, 0 -- en celular: último punto tocado

local function apuntar()
	apuntado, cara = nil, nil
	local m, _, r = miCuerpo()
	if m then
		local tocando = toque and os.clock() < toqueHasta
		local t
		if soloTactil and not tocando then
			-- con el botón en celular: el cubo que la hormiga tiene enfrente
			t = workspace:Raycast(r.Position, r.CFrame.LookVector * Config.alcanceBloque(m:GetAttribute("Escala") or 1), rayoMundo)
		else
			local p = if tocando then toque else UIS:GetMouseLocation()
			local rayoCam = workspace.CurrentCamera:ViewportPointToRay(p.X, p.Y)
			t = workspace:Raycast(rayoCam.Origin, rayoCam.Direction * 150, rayoMundo)
		end
		if t and (t.Instance.Position - r.Position).Magnitude <= Config.alcanceBloque(m:GetAttribute("Escala") or 1) then
			apuntado, cara = t.Instance, t.Normal
		end
	end
	marco.Adornee = if objetivo or not Config.EXCAVAR then nil else apuntado -- no estorbar en plena pelea
end

-- marca al enemigo más cercano, dando preferencia al que está bajo el cursor
local marcaEnemigo = crear("Highlight", { FillTransparency = 1, OutlineColor = Color3.fromRGB(255, 70, 50), DepthMode = Enum.HighlightDepthMode.Occluded, Enabled = false }, gui)
local function buscarObjetivo()
	objetivo = nil
	local m, _, r = miCuerpo()
	local mejor, modelo
	if m then
		local alcance = Config.FORMAS[yo:GetAttribute("Forma")].alcance + Config.MARGEN_APUNTADO
		local raton = UIS:GetMouseLocation()
		for _, o in CollectionService:GetTagged("Hormiga") do
			local h, raiz = o:FindFirstChildOfClass("Humanoid"), o:FindFirstChild("HumanoidRootPart")
			if o ~= m and h and raiz and h.Health > 0 and o:IsDescendantOf(workspace) and o:GetAttribute("Colonia") ~= yo:GetAttribute("Colonia") then
				local cerca = Config.puntoCercano(raiz, o:GetAttribute("Tipo"), o:GetAttribute("Escala") or 1, r.Position)
				local d = cerca - r.Position
				local dist = d.Magnitude - 1.6 * (o:GetAttribute("Escala") or 1)
				if dist < alcance and not workspace:Raycast(r.Position, d, rayoMundo) then
					local p, enPantalla = workspace.CurrentCamera:WorldToViewportPoint(cerca)
					local lejosDelCursor = if soloTactil then 0 elseif enPantalla then (Vector2.new(p.X, p.Y) - raton).Magnitude / 60 else 20
					local puntos = dist + math.min(lejosDelCursor, 12)
					if not mejor or puntos < mejor then mejor, objetivo, modelo = puntos, cerca, o end
				end
			end
		end
	end
	marcaEnemigo.Adornee = modelo
	marcaEnemigo.Enabled = modelo ~= nil
	if objetivo then ultimoEnemigo = os.clock() end
end

local ultimoBloque = 0
local function cavar()
	local m, _, r = miCuerpo()
	if not m or not apuntado or os.clock() - ultimoBloque < Config.ESPERA_CAVAR then return end
	ultimoBloque = os.clock()
	impulsos[m] = os.clock()
	Sonidos.tocar("cavar", r)
	R.Cavar:FireServer(apuntado.Position)
end

local function poner()
	if not Config.EXCAVAR then return end
	local m, _, r = miCuerpo()
	if not m then return end
	local pieza, lado = apuntado, cara
	if soloTactil and not pieza then
		-- sin muro enfrente: sobre el piso, justo delante de la hormiga
		local delante = r.Position + r.CFrame.LookVector * (Config.BLOQUE + 1.5 * (m:GetAttribute("Escala") or 1))
		local t = workspace:Raycast(delante, Vector3.new(0, -12, 0), rayoMundo)
		if t then pieza, lado = t.Instance, t.Normal end
	end
	if pieza then R.Poner:FireServer(pieza.Position + lado * Config.BLOQUE) end
end

R.Rompio.OnClientEvent:Connect(function(pos, color)
	if (workspace.CurrentCamera.CFrame.Position - pos).Magnitude > 120 then return end
	Sonidos.tocar("romper", pos)
	for _ = 1, 8 do
		local c = crear("Part", { Size = Vector3.one * (0.6 + math.random() * 0.7), Color = color, CanCollide = false, CanQuery = false, CanTouch = false,
			Position = pos + Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 4 }, workspace)
		c.AssemblyLinearVelocity = Vector3.new(math.random(-14, 14), math.random(10, 26), math.random(-14, 14))
		game.Debris:AddItem(c, 0.6)
	end
end)

UIS.TouchTapInWorld:Connect(function(p, procesado)
	if procesado then return end
	toque = p + game:GetService("GuiService"):GetGuiInset()
	toqueHasta = os.clock() + 1.6
end)

local function evolucionar() R.Evolucionar:FireServer() end
botonEvo.Activated:Connect(evolucionar)

UIS.InputBegan:Connect(function(i, procesado)
	if procesado then return end
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.KeyCode == Enum.KeyCode.ButtonR2 then mordiendo = true
	elseif i.KeyCode == Enum.KeyCode.E or i.KeyCode == Enum.KeyCode.ButtonY then evolucionar()
	elseif i.KeyCode == Enum.KeyCode.F or i.KeyCode == Enum.KeyCode.R or i.KeyCode == Enum.KeyCode.ButtonX then poner() end
end)
UIS.InputEnded:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.KeyCode == Enum.KeyCode.ButtonR2 then mordiendo = false end
end)

if soloTactil then
	ayuda.Visible = false
	local function boton(t, pos, tam, alBajar, alSubir)
		local b = redondo(crear("TextButton", { Text = t, Position = pos, AnchorPoint = Vector2.new(1, 1), Size = UDim2.fromOffset(tam, tam), BackgroundColor3 = Color3.fromRGB(30, 26, 24), BackgroundTransparency = 0.35, TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = 14 }), 99)
		b.InputBegan:Connect(alBajar)
		if alSubir then b.InputEnded:Connect(alSubir) end
	end
	boton("MORDER", UDim2.new(1, -100, 1, -30), 84, function() mordiendo = true end, function() mordiendo = false end)
	if Config.EXCAVAR then boton("PONER", UDim2.new(1, -196, 1, -30), 66, poner) end
end

---------------------------------------------------------------- golpes: número flotante y destello
R.Golpe.OnClientEvent:Connect(function(modelo, cantidad, autor, desde)
	local r = modelo and modelo:FindFirstChild("HumanoidRootPart")
	if not r then return end
	if autor == yo then
		Sonidos.tocar("golpe", r)
	end
	if modelo == yo.Character and desde then
		local d = Vector3.new(r.Position.X - desde.X, 0, r.Position.Z - desde.Z)
		if d.Magnitude > 0.1 then
			r.AssemblyLinearVelocity = d.Unit * Config.EMPUJE / (modelo:GetAttribute("Escala") or 1) + Vector3.new(0, 10, 0)
		end
	end
	if autor == yo or modelo == yo.Character then
		local s = modelo:GetAttribute("Escala") or 1
		local b = crear("BillboardGui", { Size = UDim2.fromOffset(80, 30), AlwaysOnTop = true, Adornee = r, StudsOffsetWorldSpace = Vector3.new(math.random(-10, 10) / 10, 2 * s + 1, 0) }, gui)
		local l = texto({ Size = UDim2.fromScale(1, 1), Text = tostring(cantidad), TextSize = 22, TextColor3 = if autor == yo then Color3.fromRGB(255, 235, 120) else Color3.fromRGB(255, 90, 80) }, b)
		TweenService:Create(b, TweenInfo.new(0.7), { StudsOffsetWorldSpace = b.StudsOffsetWorldSpace + Vector3.new(0, 3, 0) }):Play()
		TweenService:Create(l, TweenInfo.new(0.7), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
		game.Debris:AddItem(b, 0.8)
	end
	if not modelo:FindFirstChild("Destello") then
		local h = crear("Highlight", { Name = "Destello", FillColor = Color3.new(1, 1, 1), FillTransparency = 0.4, OutlineTransparency = 1, DepthMode = Enum.HighlightDepthMode.Occluded }, modelo)
		game.Debris:AddItem(h, 0.1)
	end
end)

---------------------------------------------------------------- animación
local cuerpos = {} -- [modelo] = articulaciones
local rayo = RaycastParams.new()
rayo.FilterType = Enum.RaycastFilterType.Include
rayo.FilterDescendantsInstances = { mundo }

local function leer(m)
	local d = { patas = {}, fase = math.random() * 6, giro = CFrame.identity }
	d.raiz = m:FindFirstChild("HumanoidRootPart")
	d.hum = m:FindFirstChildOfClass("Humanoid")
	for _, x in m:GetDescendants() do
		if x:IsA("Motor6D") then
			if x.Name == "Pata" then table.insert(d.patas, x)
			elseif x.Name == "Cuerpo" then d.cuerpo = x
			elseif x.Name == "MandibulaI" then d.mi = x
			elseif x.Name == "MandibulaD" then d.md = x end
		end
	end
	return if d.raiz and d.hum and d.cuerpo and #d.patas == 6 then d else nil
end

local function ponerVida(m, d)
	if m == yo.Character then return end
	local tipo = m:GetAttribute("Tipo")
	local enemigo = m:GetAttribute("Colonia") ~= yo:GetAttribute("Colonia")
	local s = m:GetAttribute("Escala") or 1
	local b = crear("BillboardGui", { Name = "Vida", Size = UDim2.fromOffset(if tipo == "reina" then 120 else 44, 6), Adornee = d.raiz, StudsOffsetWorldSpace = Vector3.new(0, 2 * s + 1, 0), MaxDistance = 130 }, m)
	local fondo = crear("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(20, 18, 16), BorderSizePixel = 0 }, b)
	d.vida = crear("Frame", { Size = UDim2.fromScale(1, 1), BorderSizePixel = 0,
		BackgroundColor3 = if tipo == "bicho" then Color3.fromRGB(225, 205, 90) elseif enemigo then Color3.fromRGB(230, 75, 60) else Color3.fromRGB(95, 195, 90) }, fondo)
end

task.spawn(function()
	while true do
		for _, m in CollectionService:GetTagged("Hormiga") do
			if m:IsDescendantOf(workspace) then
				local d = cuerpos[m]
				if not d or not d.cuerpo.Parent or d.forma ~= m:GetAttribute("Forma") then
					local n = leer(m)
					if n then
						n.forma = m:GetAttribute("Forma")
						n.mordida = m:GetAttribute("Mordida")
						if d then n.vida = d.vida else ponerVida(m, n) end
						cuerpos[m] = n
					end
				end
			end
		end
		for m in cuerpos do
			if not m:IsDescendantOf(workspace) then cuerpos[m] = nil impulsos[m] = nil end
		end
		task.wait(0.25)
	end
end)

RunService.Stepped:Connect(function(_, dt)
	local camara = workspace.CurrentCamera.CFrame.Position
	for m, d in cuerpos do
		if d.raiz.Parent and d.cuerpo.Parent and (d.raiz.Position - camara).Magnitude < 180 then
			local s = m:GetAttribute("Escala") or 1
			local vel = d.raiz.AssemblyLinearVelocity
			local rapidez = vel.Magnitude
			local muerta = d.hum.Health <= 0
			d.fase += rapidez * dt * 1.5 / s
			local paso = math.min(1, rapidez / 6)
			for _, p in d.patas do
				local lado, i = p:GetAttribute("Lado"), p:GetAttribute("Indice")
				if lado then
					if muerta then
						p.Transform = CFrame.Angles(0, 0, lado * 0.9)
					else
						-- trípode alterno, como caminan las hormigas de verdad
						local f = d.fase + (if (i + (if lado == 1 then 1 else 0)) % 2 == 0 then math.pi else 0)
						p.Transform = CFrame.Angles(0, math.sin(f) * 0.38 * paso * lado, math.max(0, math.cos(f)) * 0.4 * paso * lado)
					end
				end
			end
			-- pegarse a la pared al trepar, o inclinarse con el piso
			local giro = CFrame.identity
			if muerta then
				giro = CFrame.Angles(0, 0, math.pi)
			elseif vel.Y > 8 and workspace:Raycast(d.raiz.Position - Vector3.new(0, 0.9 * s, 0), d.raiz.CFrame.LookVector * (2 * s + 2), rayo) then
				giro = CFrame.Angles(1.3, 0, 0)
			else
				local toque = workspace:Raycast(d.raiz.Position, Vector3.new(0, -5 * s, 0), rayo)
				if toque then
					local n = d.raiz.CFrame:VectorToObjectSpace(toque.Normal)
					local eje = Vector3.yAxis:Cross(n)
					if eje.Magnitude > 0.02 then giro = CFrame.fromAxisAngle(eje.Unit, math.min(0.8, math.acos(math.clamp(n.Y, -1, 1)))) end
				end
			end
			d.giro = d.giro:Lerp(giro, math.min(1, dt * 9))
			-- mordida
			local n = m:GetAttribute("Mordida")
			if n ~= d.mordida then
				d.mordida = n
				if m ~= yo.Character then impulsos[m] = os.clock() end
			end
			local t = (os.clock() - (impulsos[m] or 0)) / 0.28
			local abre, avance = 0.12, 0
			if t < 1 then
				abre = if t < 0.4 then 0.12 + t / 0.4 * 0.75 else 0.87 - (t - 0.4) / 0.6 * 1.05
				avance = math.sin(t * math.pi) * 0.9 * s
			end
			d.cuerpo.Transform = d.giro * CFrame.new(0, 0, -avance)
			if d.mi and d.md then
				d.mi.Transform = CFrame.Angles(0, abre, 0)
				d.md.Transform = CFrame.Angles(0, -abre, 0)
			end
		end
		if d.vida and d.hum.MaxHealth > 0 then d.vida.Size = UDim2.fromScale(math.clamp(d.hum.Health / d.hum.MaxHealth, 0, 1), 1) end
	end
end)

---------------------------------------------------------------- refresco de la interfaz
local formaCamara
RunService.Heartbeat:Connect(function()
	buscarObjetivo()
	apuntar()
	-- un solo botón: si hay enemigo (o lo hubo hace un instante) muerde; si no, cava
	if mordiendo or (toque and os.clock() < toqueHasta) then
		if os.clock() - ultimoEnemigo < 0.8 then peleando = true end
		if peleando then morder() elseif Config.EXCAVAR and apuntado then cavar() elseif mordiendo then morder() end
	else
		peleando = false
	end
	-- trepar: caminar contra un cubo te sube
	local yoM, yoH, yoR = miCuerpo()
	if yoH then yoH.AutoRotate = os.clock() > giroHasta end
	if yoM and yoH.MoveDirection.Magnitude > 0.1 then
		local s = yoM:GetAttribute("Escala") or 1
		if Config.hayPared(yoR, yoH.MoveDirection, s, rayoMundo) then
			local v = yoR.AssemblyLinearVelocity
			yoR.AssemblyLinearVelocity = Vector3.new(v.X, 22, v.Z)
		end
	end
	tierraTexto.Text = "Tierra " .. (yo:GetAttribute("Tierra") or 0) .. "/" .. Config.TIERRA_MAXIMA
	local forma, adn = yo:GetAttribute("Forma") or 1, yo:GetAttribute("ADN") or 0
	local f, sig = Config.FORMAS[forma], Config.FORMAS[forma + 1]
	formaTexto.Text = f.nombre:upper()
	formaTexto.TextColor3 = miColor()
	if sig then
		adnBarra.Size = UDim2.fromScale(math.min(1, adn / sig.costo), 1)
		adnTexto.Text = ("ADN %d / %d"):format(adn, sig.costo)
		botonEvo.Text = "EVOLUCIONAR A " .. sig.nombre:upper() .. "  [E]"
	else
		adnBarra.Size = UDim2.fromScale(1, 1)
		adnTexto.Text = ("ADN %d  ·  FORMA MÁXIMA"):format(adn)
	end
	local _, h = miCuerpo()
	botonEvo.Visible = sig ~= nil and adn >= sig.costo and h ~= nil
	vidaBarra.Size = UDim2.fromScale(if h then math.clamp(h.Health / h.MaxHealth, 0, 1) else 0, 1)
	vidaTexto.Text = if h then ("%d / %d"):format(math.ceil(h.Health), h.MaxHealth) else "Reapareciendo…"
	for c = 1, 2 do
		local v = RS:GetAttribute("Reina" .. c) or 1
		reinaBarra[c].Size = UDim2.fromScale(v, 1)
		reinaTexto[c].Text = (if yo:GetAttribute("Colonia") == c then "Tu reina " else "Reina enemiga ") .. math.ceil(v * 100) .. "%"
	end
	local t = RS:GetAttribute("Tiempo") or 0
	reloj.Text = if RS:GetAttribute("Fase") == "fin" then "FIN" else ("%d:%02d"):format(t // 60, t % 60)
	if formaCamara ~= forma then
		formaCamara = forma
		yo.CameraMaxZoomDistance = 30 + forma * 8
		yo.CameraMinZoomDistance = 9 + forma * 4
	end
end)
