-- ModuleScript en ReplicatedStorage. Láminas para quien entra por primera vez: pocas palabras y una escena que se mueve.
-- Las abre Equipo. Se dibujan con las figuras que el servidor deja en RS.Figuras; no tocan la partida ni el mapa.
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Players = game:GetService("Players")
local Config = require(RS:WaitForChild("Config"))
local AnimacionesReina = require(RS:WaitForChild("AnimacionesReina"))

local Laminas = {}
local TIERRA, CREMA, DORADO, VERDE = Color3.fromRGB(34, 27, 22), Color3.fromRGB(245, 236, 218), Color3.fromRGB(255, 205, 110), Color3.fromRGB(92, 158, 66)
local CADA = 1 / 30 -- las escenas se mueven a 30 por segundo, para celulares
local v3, cf, sen = Vector3.new, CFrame.new, math.sin

local function crear(clase, props, padre)
	local o = Instance.new(clase)
	for k, v in props do o[k] = v end
	o.Parent = padre
	return o
end
local function suave(t, a, b)
	local x = math.clamp((t - a) / (b - a), 0, 1)
	return x * x * (3 - 2 * x)
end

---------------------------------------------------------------- figuras que caminan
-- Las figuras vienen ancladas: aquí se acomoda cada pieza siguiendo sus uniones, con el mismo paso que usa Cliente
local function figura(nombre, padre)
	local figuras = RS:WaitForChild("Figuras", 20)
	local original = figuras and figuras:WaitForChild(nombre, 5)
	if not original then return nil end
	local m = original:Clone()
	local raiz = m:FindFirstChild("HumanoidRootPart")
	local de = {}
	for _, j in m:GetDescendants() do
		if j:IsA("JointInstance") and j.Part0 and j.Part1 then
			de[j.Part0] = de[j.Part0] or {}
			table.insert(de[j.Part0], j)
		end
	end
	local pasos, vistas, fila = {}, { [raiz] = true }, { raiz }
	while #fila > 0 do
		local p = table.remove(fila, 1)
		for _, j in de[p] or {} do
			if vistas[j.Part1] then continue end
			vistas[j.Part1] = true
			table.insert(fila, j.Part1)
			local movil = j:IsA("Motor6D")
			table.insert(pasos, { a = p, b = j.Part1, fijo = if movil then nil else p.CFrame:ToObjectSpace(j.Part1.CFrame), j = j, c0 = j.C0, c1 = j.C1:Inverse(),
				lado = j:GetAttribute("Lado"), i = j:GetAttribute("Indice"), quijada = if j.Name == "MandibulaI" then 1 elseif j.Name == "MandibulaD" then -1 else nil })
		end
	end
	for _, p in m:GetChildren() do if p:IsA("BasePart") and p.Transparency >= 1 and p ~= raiz and not de[p] then p:Destroy() end end
	m.Parent = padre
	local f = { m = m, raiz = raiz, alto = 1.5 * (m:GetAttribute("Escala") or 1), fase = math.random() * 6 }
	-- pies: dónde pisa y hacia dónde ve. paso: qué tanto camina (0 a 1). muerde: qué tanto abre las quijadas
	function f.poner(pies, paso, muerde)
		local donde = { [raiz] = pies * cf(0, f.alto, 0) }
		raiz.CFrame = donde[raiz]
		for _, u in pasos do
			local c
			if u.fijo then c = donde[u.a] * u.fijo
			else
				local giro = u.j.Transform
				if u.i then
					local w = f.fase + (if (u.i + (if u.lado == 1 then 0 else 1)) % 2 == 0 then 0 else math.pi)
					giro = CFrame.Angles(0, sen(w) * 0.5 * paso * u.lado, math.max(0, math.cos(w)) * 0.4 * paso * u.lado)
				elseif u.quijada then giro = CFrame.Angles(0, u.quijada * 0.75 * (muerde or 0), 0) end
				c = donde[u.a] * u.c0 * giro * u.c1
			end
			donde[u.b] = c
			if u.b.Parent then u.b.CFrame = c end
		end
	end
	function f.esconder() f.poner(cf(0, -500, 0), 0) end
	return f
end
local function mirar(p, hacia) return CFrame.lookAt(p, p + hacia) end

---------------------------------------------------------------- escenario de cubos
local CAFES = { Color3.fromRGB(122, 82, 52), Color3.fromRGB(112, 74, 46), Color3.fromRGB(132, 91, 58), Color3.fromRGB(104, 68, 43) }
local VERDES = { Color3.fromRGB(104, 158, 62), Color3.fromRGB(92, 146, 54), Color3.fromRGB(118, 170, 72) }
local function cubo(padre, tam, donde, color)
	return crear("Part", { Anchored = true, CanCollide = false, Size = tam, CFrame = if typeof(donde) == "CFrame" then donde else cf(donde), Color = color, Material = Enum.Material.SmoothPlastic }, padre)
end
local function pasto(padre, azar, x, z, alto)
	for n = 1, 3 do
		cubo(padre, v3(0.35, alto * (0.6 + 0.2 * n), 0.35), cf(x + n * 0.6 - 1.2, alto * 0.35, z + azar:NextNumber(-0.5, 0.5)) * CFrame.Angles(0, 0, (2 - n) * 0.16), VERDES[azar:NextInteger(1, 3)])
	end
end
local function campo(padre)
	local azar = Random.new(7)
	for x = -15, 15 do
		for z = -4, 3 do cubo(padre, v3(3, 1, 3), v3(x * 3, -0.5 - (if (x + z) % 3 == 0 then 0.12 else 0), z * 3), VERDES[azar:NextInteger(1, 3)]) end
		cubo(padre, v3(3, 8, 3), v3(x * 3, -5, 9), CAFES[azar:NextInteger(1, 4)])
		if x % 2 == 0 then pasto(padre, azar, x * 3, -11 + azar:NextNumber(-1, 1), azar:NextNumber(3, 6)) end
	end
end

---------------------------------------------------------------- las escenas: cada una arma lo suyo y regresa qué hacer en cada cuadro
local ROJAS = { "Solenopsis", "Pheidole", "Paraponera" }
local FILA = { "Solenopsis", "Pheidole", "Paraponera", "Oecophylla" }
local function nido(v)
	local azar = Random.new(3)
	-- corte de la tierra: el túnel sube del cuarto a la luz
	local camino = { v3(-24, -11, 0), v3(-9, -11, 0), v3(6, 0, 0), v3(30, 0, 0) }
	local function piso(x)
		for n = 1, 3 do
			local a, b = camino[n], camino[n + 1]
			if x <= b.X or n == 3 then return a.Y + (b.Y - a.Y) * math.clamp((x - a.X) / (b.X - a.X), 0, 1) end
		end
		return 0
	end
	cubo(v, v3(96, 24, 1), v3(0, -12.6, -4), Color3.fromRGB(58, 38, 27))
	for x = -44, 44, 2 do
		for y = -21, -1, 2 do
			local p = piso(x)
			if y > p - 0.8 and y < p + 6.5 and x < 9 then continue end
			cubo(v, v3(2, 2, 6 + azar:NextNumber(0, 0.5)), v3(x, y, 0), if y == -1 then VERDES[azar:NextInteger(1, 3)] else CAFES[azar:NextInteger(1, 4)])
		end
		if x % 4 == 0 and (x < -2 or x > 9) then pasto(v, azar, x, -3, azar:NextNumber(3, 5.5)) end
	end
	for x = -40, 4, 4 do cubo(v, v3(1, 0.25, 1), v3(x, piso(x) - 0.1, 2.2), DORADO) end -- como las luces que marcan la salida
	local hormigas = {}
	for n, id in FILA do hormigas[n] = figura(id, v) end
	return { camara = { v3(0, 1, 40), v3(0, -5.2, 0) }, cada = function(t)
		for n, h in hormigas do
			local x = -42 + (t * 9 + (n + 1) * 21) % 84
			local p, q = piso(x - 1), piso(x + 1)
			h.fase += CADA * 13
			h.poner(mirar(v3(x, (p + q) / 2 + 0.15, 0.6), v3(2, q - p, 0)), 1)
		end
	end }
end
local function adn(v, marco)
	campo(v)
	local h, bicho = figura("Solenopsis", v), figura("Bicho", v)
	local gotas = {}
	for n = 1, 5 do gotas[n] = cubo(v, Vector3.one * 0.8, v3(0, -500, 0), DORADO) end
	local mas = crear("TextLabel", { Text = "+ADN", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromScale(0.3, 0.12), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextScaled = true, TextColor3 = DORADO, TextStrokeTransparency = 0.3, TextStrokeColor3 = TIERRA, Visible = false, ZIndex = 4 }, marco)
	return { camara = { v3(1, 9, 23), v3(0, 0.4, 0) }, dura = 4.2, cada = function(t)
		local llega = suave(t, 0, 1.1)
		local x = -15 + 13.2 * llega
		local golpe = if t > 1.1 and t < 2.3 then math.abs(sen((t - 1.1) / 0.4 * math.pi)) else 0
		h.fase += CADA * 13
		h.poner(mirar(v3(x + golpe * 0.7, 0, 0), v3(1, 0, 0.25)), if t < 1.1 then 1 else golpe * 0.4, golpe)
		if t < 2.3 then
			bicho.poner(mirar(v3(3 + golpe * 0.35, 0, 0), v3(0.5, 0, 0.8)) * CFrame.Angles(0, 0, golpe * 0.12), 0.15)
		else bicho.esconder() end
		for n, g in gotas do
			local k = suave(t, 2.3 + n * 0.09, 2.95 + n * 0.09)
			local de = v3(3, 1, 0) + v3(sen(n * 1.3) * 2, 0, math.cos(n * 1.3) * 2) * math.min(1, k * 3)
			g.CFrame = if t < 2.3 or k >= 1 then cf(0, -500, 0) else cf(de:Lerp(v3(x, 2, 0), k) + v3(0, sen(k * math.pi) * 4, 0)) * CFrame.Angles(t * 5, t * 4, 0)
		end
		mas.Visible = t > 2.9
		mas.Position = UDim2.fromScale(0.42, 0.36 - 0.08 * suave(t, 2.9, 3.4))
	end }
end
local function crece(v)
	campo(v)
	local castas, lugares = {}, { -11.5, -5.8, 1.2, 10.2 }
	for n = 1, 4 do castas[n] = figura("Casta" .. n, v) end
	return { camara = { v3(0, 9, 27), v3(0, 1, 0) }, dura = 5, cada = function(t)
		for n, h in castas do
			local ya = t - (n - 1) * 0.75
			if ya < 0 then h.esconder() continue end
			local brinca = math.max(0, sen(math.min(1, ya / 0.45) * math.pi)) * 2.2
			h.fase += CADA * 6
			h.poner(mirar(v3(lugares[n], brinca, 0), v3(0.55, 0, 0.85)), if ya < 0.45 then 0.8 else 0.12, if ya < 0.6 then suave(ya, 0.1, 0.3) else 0)
		end
	end }
end
local function reina(v, marco)
	campo(v)
	local q = figura("ReinaRival", v)
	local vive = q and AnimacionesReina.preparar(q.m, q.m:GetAttribute("Escala") or 3)
	local hormigas = {}
	local lugares = { v3(-10.5, 0, 3.5), v3(9.5, 0, 4.5), v3(-8, 0, -5) }
	for n, id in ROJAS do hormigas[n] = figura(id, v) end
	local barra = crear("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.04), Size = UDim2.new(0.3, 0, 0, 18), BackgroundColor3 = TIERRA, BorderSizePixel = 0, ZIndex = 4 }, marco)
	crear("UICorner", { CornerRadius = UDim.new(1, 0) }, barra)
	crear("UIStroke", { Color = CREMA, Thickness = 2 }, barra)
	local llena = crear("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Config.MARCAS.rival, BorderSizePixel = 0, ZIndex = 5 }, barra)
	crear("UICorner", { CornerRadius = UDim.new(1, 0) }, llena)
	return { camara = { v3(0, 12, 31), v3(0, 3, 0) }, dura = 7.2, cada = function(t)
		local CAE = 4
		local vida = math.clamp(1 - (t - 0.4) / (CAE - 0.4), 0, 1)
		llena.Size = UDim2.fromScale(vida, 1)
		if vive then vive(t, vida, (t + 0.8) % 1.6, t % 0.5, if t > CAE then math.min(t - CAE, AnimacionesReina.DURACION_MUERTE) else nil) end
		if q then q.poner(mirar(v3(0, 0, -1), v3(-0.7, 0, 0.7)), 0) end
		for n, h in hormigas do
			local d = -lugares[n].Unit
			local g = if t < CAE then math.abs(sen(t * 5 + n * 1.1)) else 0
			local gusto = if t > CAE + 1.3 then math.abs(sen(t * 7 + n)) * 1.3 else 0
			h.fase += CADA * 9
			h.poner(mirar(lugares[n] + d * g * 1.6 + v3(0, gusto, 0), d), 0.35, 1 - g)
		end
	end }
end

local LAMINAS = {
	{ "Sal del nido", "Sube por la rampa y únete al ataque contra la reina rival.", nido },
	{ "Consigue ADN", "Muerde bichos y hormigas rivales para ganar ADN.", adn },
	{ "Evoluciona", "Con %s ADN puedes ser Soldado y usar la habilidad de tu especie.", crece },
	{ "Defiende a tu reina", "Ataca a la reina rival con tu equipo. Si la tuya cae, pierdes.", reina },
}

local function control(n)
	local tactil = UIS.PreferredInput == Enum.PreferredInput.Touch
	local mando = UIS.PreferredInput == Enum.PreferredInput.Gamepad
	if n == 2 then
		return if tactil then "Mantén MORDER" elseif mando then "Mantén R2" else "Mantén clic o Q"
	elseif n == 3 then
		return if tactil then "Toca EVOLUCIONAR" elseif mando then "Pulsa Y" else "Pulsa T"
	end
	return ""
end

---------------------------------------------------------------- la pantalla
function Laminas.mostrar(alCerrar)
	local gui = crear("ScreenGui", { Name = "Laminas", ResetOnSpawn = false, DisplayOrder = 20, ClipToDeviceSafeArea = false }, Players.LocalPlayer:WaitForChild("PlayerGui"))
	local fondo = crear("Frame", { Name = "Fondo", Active = true, BorderSizePixel = 0, Position = UDim2.fromOffset(-200, -200), Size = UDim2.new(1, 400, 1, 400), BackgroundColor3 = Color3.new(1, 1, 1) }, gui)
	crear("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(120, 186, 222), Color3.fromRGB(226, 238, 214)) }, fondo)
	local marco = crear("Frame", { Name = "Escena", BackgroundTransparency = 1 }, gui)
	local pie = crear("Frame", { Name = "Pie", AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), BackgroundColor3 = TIERRA, BorderSizePixel = 0, ZIndex = 6 }, gui)
	crear("Frame", { Position = UDim2.fromOffset(-200, 0), Size = UDim2.new(1, 400, 1, 200), BackgroundColor3 = TIERRA, BorderSizePixel = 0, ZIndex = 6 }, pie)
	local function rotulo(nombre, color, fuente, maximo)
		local o = crear("TextLabel", { Name = nombre, AnchorPoint = Vector2.new(0.5, 0), BackgroundTransparency = 1,
			Font = fuente, TextColor3 = color, TextScaled = true, TextWrapped = true, ZIndex = 7 }, pie)
		crear("UITextSizeConstraint", { MinTextSize = 10, MaxTextSize = maximo }, o)
		return o
	end
	local titulo = rotulo("Titulo", DORADO, Enum.Font.GothamBlack, 34)
	local nota = rotulo("Nota", CREMA, Enum.Font.GothamMedium, 20)
	local function boton(nombre, texto, color, padre)
		local b = crear("TextButton", { Name = nombre, Text = texto, Size = UDim2.fromOffset(96, 44),
			BackgroundColor3 = color, BorderSizePixel = 0, Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = CREMA, ZIndex = 8 }, padre)
		crear("UICorner", { CornerRadius = UDim.new(0, 8) }, b)
		return b
	end
	local atras = boton("Atras", "Atrás", Color3.fromRGB(82, 65, 53), pie)
	local sigue = boton("Sigue", "Siguiente", VERDE, pie)
	local saltar = boton("Saltar", "Omitir", TIERRA, gui)
	sigue.TextScaled = true
	crear("UITextSizeConstraint", { MinTextSize = 10, MaxTextSize = 16 }, sigue)
	saltar.AnchorPoint = Vector2.new(1, 0)
	saltar.Position = UDim2.new(1, -10, 0, 8)
	saltar.BackgroundTransparency = 0.14
	local puntos = {}
	for n in LAMINAS do
		puntos[n] = crear("Frame", { AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, (n - (#LAMINAS + 1) / 2) * 14, 1, -31),
			Size = UDim2.fromOffset(8, 8), BorderSizePixel = 0, ZIndex = 8 }, pie)
		crear("UICorner", { CornerRadius = UDim.new(1, 0) }, puntos[n])
	end
	local camaraActiva
	local function ajustar()
		local ancho = gui.AbsoluteSize.X
		local bajo = gui.AbsoluteSize.Y < 500
		local alto = if bajo then 126 else 168
		if camaraActiva then
			local proporcion = ancho / math.max(1, gui.AbsoluteSize.Y - alto)
			camaraActiva.FieldOfView = math.clamp(2 * math.deg(math.atan(0.48 / math.max(0.1, proporcion))), if bajo then 30 else 40, 92)
		end
		local tam = math.clamp((ancho - 90) / 2, 80, 154)
		marco.Size = UDim2.new(1, 0, 1, -alto)
		pie.Size = UDim2.new(1, 0, 0, alto)
		titulo.Position = UDim2.new(0.5, 0, 0, 6)
		titulo.Size = UDim2.new(1, -24, 0, if bajo then 24 else 40)
		nota.Position = UDim2.new(0.5, 0, 0, if bajo then 32 else 48)
		nota.Size = UDim2.fromOffset(math.max(1, math.min(ancho - 28, 660)), alto - (if bajo then 90 else 106))
		atras.Size, sigue.Size = UDim2.fromOffset(tam, 44), UDim2.fromOffset(tam, 44)
		local borde = math.max(10, (ancho - 640) / 2)
		atras.Position = UDim2.new(0, borde, 1, -53)
		sigue.Position = UDim2.new(1, -borde - tam, 1, -53)
	end
	ajustar()
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(ajustar)

	local va, escena, cuadro, vuelta = 0, nil, nil, 0
	local lazos = {}
	local cerrada = false
	local function cerrar()
		if cerrada then return end
		cerrada = true
		vuelta += 1
		for _, l in lazos do l:Disconnect() end
		gui:Destroy()
		if alCerrar then alCerrar() end
	end
	local function poner(n)
		if cerrada or n < 1 then return end
		if n > #LAMINAS then cerrar() return end
		va = n
		vuelta += 1
		local mia, l = vuelta, LAMINAS[n]
		escena, camaraActiva = nil, nil
		if cuadro then cuadro:Destroy() end
		local tecla = control(n)
		titulo.Text = l[1] .. (if tecla == "" then "" else "  ·  " .. tecla)
		nota.Text = if n == 3 then l[2]:format(Config.adnTexto(Config.FORMAS[2].costo)) else l[2]
		atras.Visible = n > 1
		saltar.Visible = n < #LAMINAS
		sigue.Text = if n == #LAMINAS then "Elegir colonia" else "Siguiente"
		for k, p in puntos do p.BackgroundColor3 = if k == n then DORADO else Color3.fromRGB(110, 92, 76) end
		cuadro = crear("Frame", { Name = "Lamina" .. n, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, marco)
		local v = crear("ViewportFrame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(-200, 0), Size = UDim2.new(1, 400, 1, 0), Ambient = Color3.fromRGB(165, 160, 150), LightColor = Color3.fromRGB(255, 245, 225), LightDirection = v3(-0.6, -1.4, -0.8) }, cuadro)
		task.spawn(function()
			local ok, e = pcall(l[3], v, cuadro)
			if mia ~= vuelta or not v.Parent then return end -- ya pasó a otra
			if not ok then warn("Laminas: " .. tostring(e)) return end -- queda la frase, sin dibujo
			v.CurrentCamera = crear("Camera", { FieldOfView = if gui.AbsoluteSize.Y < 500 then 30 else 40, CFrame = CFrame.lookAt(e.camara[1], e.camara[2]) }, v)
			camaraActiva = v.CurrentCamera
			ajustar()
			e.t = 0
			escena = e
		end)
	end
	saltar.Activated:Connect(cerrar)
	atras.Activated:Connect(function() poner(va - 1) end)
	sigue.Activated:Connect(function() poner(va + 1) end)
	table.insert(lazos, UIS.InputBegan:Connect(function(i, procesado)
		if procesado then return end
		if i.KeyCode == Enum.KeyCode.Right or i.KeyCode == Enum.KeyCode.Return or i.KeyCode == Enum.KeyCode.ButtonA then poner(va + 1)
		elseif i.KeyCode == Enum.KeyCode.Left or i.KeyCode == Enum.KeyCode.ButtonB then poner(va - 1) end
	end))
	local falta = 0
	table.insert(lazos, RunService.RenderStepped:Connect(function(dt)
		falta += dt
		if not escena or falta < CADA then return end
		escena.t += falta
		falta = 0
		if escena.dura and escena.t > escena.dura then escena.t = 0 end
		local ok, e = pcall(escena.cada, escena.t)
		if not ok then warn("Laminas: " .. tostring(e)) escena = nil end
	end))
	poner(1)
	return cerrar
end

return Laminas
