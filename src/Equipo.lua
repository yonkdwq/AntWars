-- LocalScript en StarterPlayerScripts. Pantalla de inicio: escoges colonia y hormiga, luego la casta, y entras.
-- Solo pide: el servidor revisa que haya lugar y pone el atributo Colonia, y con eso arranca Cliente.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(RS:WaitForChild("Config"))
local ElegirHormiga = require(RS:WaitForChild("ElegirHormiga"))
local yo = Players.LocalPlayer
if yo:GetAttribute("Colonia") then return end
local Elegir = RS:WaitForChild("Remotos"):WaitForChild("Elegir")
if yo:GetAttribute("Colonia") then return end

local function crear(clase, props, padre)
	local o = Instance.new(clase)
	for k, v in props do o[k] = v end
	o.Parent = padre
	return o
end
local TIERRA, CREMA, DORADO = Color3.fromRGB(34, 27, 22), Color3.fromRGB(245, 236, 218), Color3.fromRGB(255, 205, 110)
local function texto(props, padre)
	local base = { BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextColor3 = CREMA, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left }
	for k, v in props do base[k] = v end
	return crear("TextLabel", base, padre)
end

local gui = crear("ScreenGui", { Name = "Equipo", ResetOnSpawn = false, DisplayOrder = 10 }, yo:WaitForChild("PlayerGui"))
local bajo = gui.AbsoluteSize.Y < 500 -- celular acostado

-- el nombre del juego, hecho de cuadritos como todo lo demás. Cada letra mide 5 x 7
local LETRAS = {
	A = ".###.,#...#,#...#,#####,#...#,#...#,#...#", N = "#...#,##..#,##..#,#.#.#,#..##,#..##,#...#", T = "#####,..#..,..#..,..#..,..#..,..#..,..#..",
	W = "#...#,#...#,#...#,#.#.#,#.#.#,##.##,#...#", R = "####.,#...#,#...#,####.,#.#..,#..#.,#...#", S = ".####,#....,#....,.###.,....#,....#,####.",
}
local cubo = if bajo then 4 else 7
local logo = crear("Frame", { Name = "Logo", BackgroundTransparency = 1, Position = UDim2.fromOffset(if bajo then 14 else 30, if bajo then 6 else 24), Size = UDim2.fromOffset(cubo * 46, cubo * 8) }, gui)
do
	local x = 0
	for letra in ("ANT WARS"):gmatch(".") do
		if letra == " " then x += 3 continue end
		for y, fila in LETRAS[letra]:split(",") do
			for desde, tramo in fila:gmatch("()(#+)") do
				local pos, tam = UDim2.fromOffset((x + desde - 1) * cubo, (y - 1) * cubo), UDim2.fromOffset(#tramo * cubo, cubo)
				crear("Frame", { BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(58, 34, 22), Position = pos + UDim2.fromOffset(cubo * 0.6, cubo * 0.6), Size = tam }, logo)
				crear("Frame", { BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(255, 214, 120):Lerp(Color3.fromRGB(222, 110, 48), (y - 1) / 6), Position = pos, Size = tam, ZIndex = 2 }, logo)
			end
		end
		x += 6
	end
end

-- colonia: dos botones a la izquierda, debajo del nombre
local ANCHO = if bajo then 196 else 290
local colonia, esperando = nil, false
local botones, cuentas = {}, {}
local hormigas, castas, jugar, volver, lleno
local paso = 1 -- 1: especie. 2: casta
local function gente()
	local n = { 0, 0 }
	for _, j in Players:GetPlayers() do
		local c = j:GetAttribute("Colonia")
		if c and not j:GetAttribute("Pruebas") then n[c] += 1 end
	end
	return n
end
local function pintar()
	local n = gente()
	for c, b in botones do
		local si = c == colonia
		b.borde.Transparency, b.borde.Thickness = if si then 0 else 0.75, if si then 3 else 1
		b.boton.BackgroundTransparency = if si then 0 else 0.35
		cuentas[c].Text = if n[c] >= Config.HORMIGAS_POR_COLONIA then "Llena" else ("%d %s · %d bots"):format(n[c], if n[c] == 1 then "persona" else "personas", Config.HORMIGAS_POR_COLONIA - n[c])
	end
	hormigas.pintar(colonia)
	local x = ElegirHormiga.datos(hormigas.elegida)
	lleno = n[colonia] >= Config.HORMIGAS_POR_COLONIA or ElegirHormiga.cuantas(colonia, x.id) >= Config.IGUALES
	jugar.Text = if esperando then "ENTRANDO…" elseif lleno then "NO HAY LUGAR" elseif paso == 1 then "SIGUIENTE" else "JUGAR"
	jugar.BackgroundColor3 = if lleno or esperando then Color3.fromRGB(110, 100, 90) else Color3.fromRGB(92, 158, 66)
end
do -- empieza en la que tenga menos gente
	local n = gente()
	colonia = if n[1] == n[2] then math.random(2) elseif n[1] < n[2] then 1 else 2
end
for c, col in Config.COLONIAS do
	local alto = if bajo then 50 else 76
	local b = crear("TextButton", { Name = "Colonia" .. c, Text = "", AutoButtonColor = false, Position = UDim2.fromOffset(if bajo then 14 else 30, (if bajo then 48 else 104) + (c - 1) * (alto + 8)), Size = UDim2.fromOffset(ANCHO, alto), BackgroundColor3 = col.color, BorderSizePixel = 0 }, gui)
	crear("UICorner", { CornerRadius = UDim.new(0, 6) }, b)
	botones[c] = { boton = b, borde = crear("UIStroke", { Color = CREMA, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, b) }
	texto({ Text = col.nombre, Position = UDim2.new(0, 14, 0.14, 0), Size = UDim2.new(1, -20, 0.42, 0), Font = Enum.Font.GothamBold, TextSize = if bajo then 16 else 22 }, b)
	cuentas[c] = texto({ Position = UDim2.new(0, 14, 0.55, 0), Size = UDim2.new(1, -20, 0.32, 0), TextSize = if bajo then 11 else 14 }, b)
	b.Activated:Connect(function() colonia = c pintar() end)
end

-- a la derecha: qué hace la que escogiste, y el botón para entrar
local lado = crear("Frame", { Name = "Detalle", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, if bajo then -14 else -30, 0, if bajo then 48 else 104), Size = UDim2.fromOffset(ANCHO, if bajo then 108 else 160), BackgroundColor3 = TIERRA, BackgroundTransparency = 0.25, BorderSizePixel = 0 }, gui)
crear("UICorner", { CornerRadius = UDim.new(0, 6) }, lado)
local nombre = texto({ Position = UDim2.fromOffset(12, 8), Size = UDim2.new(1, -24, 0, if bajo then 20 else 28), Font = Enum.Font.GothamBold, TextSize = if bajo then 17 else 24, TextColor3 = DORADO }, lado)
local hace = texto({ Position = UDim2.fromOffset(12, if bajo then 30 else 42), Size = UDim2.new(1, -24, 1, if bajo then -36 else -50), TextSize = if bajo then 12 else 16, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top }, lado)

-- abajo: todas las hormigas
local ALTO = if bajo then 124 else 190 -- dos filas
local tira = crear("Frame", { Name = "Tira", AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, ALTO + 20), BackgroundColor3 = TIERRA, BackgroundTransparency = 0.25, BorderSizePixel = 0 }, gui)
jugar = crear("TextButton", { Name = "Jugar", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, if bajo then -14 else -30, 0.5, 0), Size = UDim2.fromOffset(if bajo then 128 else 200, if bajo then 82 else 110), BorderSizePixel = 0, Font = Enum.Font.GothamBold, TextSize = if bajo then 19 else 30, TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = true }, tira)
crear("UICorner", { CornerRadius = UDim.new(0, 6) }, jugar)

volver = crear("TextButton", { Name = "Volver", Text = "‹ Especies", Visible = false, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, if bajo then -14 else -30, 0, 10), Size = UDim2.fromOffset(if bajo then 128 else 200, if bajo then 38 else 50), BackgroundColor3 = Color3.fromRGB(58, 48, 42), BorderSizePixel = 0, Font = Enum.Font.GothamBold, TextSize = if bajo then 15 else 20, TextColor3 = CREMA }, tira)
crear("UICorner", { CornerRadius = UDim.new(0, 6) }, volver)

-- la que escogiste, parada en el mapa de verdad
local figura, centro
local function parar(id)
	if figura then figura:Destroy() figura = nil end
	local figuras = RS:FindFirstChild("Figuras")
	local f = figuras and figuras:FindFirstChild(id)
	if not f or not centro then return end
	figura = f:Clone()
	figura.Parent = workspace
end
local function mostrar(id)
	local x = ElegirHormiga.datos(id)
	nombre.Text, hace.Text = x.corto, x.hace
	parar(id)
	pintar()
end
local function irA(n)
	paso = n
	hormigas.marco.Visible, castas.marco.Visible, volver.Visible = n == 1, n == 2, n == 2
	jugar.AnchorPoint = Vector2.new(1, if n == 1 then 0.5 else 1)
	jugar.Position = UDim2.new(1, if bajo then -14 else -30, if n == 1 then 0.5 else 1, if n == 1 then 0 else -10)
	if n == 1 then return mostrar(hormigas.elegida) end
	castas.elegida = 1 -- se entra sin ADN: las otras salen con candado para que se vea a qué se puede llegar
	castas.pintar(yo:GetAttribute("ADN") or 0)
	castas.poner(hormigas.elegida)
	nombre.Text, hace.Text = "Escoge tu casta", "Todas empiezan de Obrera, la más frágil. Junta ADN en la partida para crecer."
	pintar()
end
hormigas = ElegirHormiga.crear(tira, { Position = UDim2.fromOffset(if bajo then 14 else 30, 10), Size = UDim2.new(1, if bajo then -164 else -266, 0, ALTO + 6) }, { columnas = 8, alTocar = mostrar })
castas = ElegirHormiga.castas(tira, { Visible = false, Position = hormigas.marco.Position, Size = hormigas.marco.Size }, { alTocar = function(n) castas.elegida = n castas.pintar() end })
volver.Activated:Connect(function() if not esperando then irA(1) end end)

jugar.Activated:Connect(function()
	if esperando or lleno then return end
	if paso == 1 then return irA(2) end
	esperando = true
	pintar()
	Elegir:FireServer(colonia, hormigas.elegida)
	task.wait(3) -- si no entró es que alguien le ganó el lugar
	esperando = false
	if gui.Parent then pintar() end
end)

-- zona de pruebas: el servidor decide a quién deja entrar (Config.PRUEBAS.paraTodos).
-- En Roblox el permiso llega después que esta pantalla, así que hay que esperarlo
local puesto = false
local function ponerPruebas()
	if puesto or not yo:GetAttribute("PuedeProbar") or not gui.Parent then return end
	puesto = true
	local b = crear("TextButton", { Name = "Pruebas", Text = "Zona de pruebas", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, if bajo then -14 else -30, 0, if bajo then 8 else 30), Size = UDim2.fromOffset(if bajo then 130 else 180, if bajo then 32 else 44), BackgroundColor3 = TIERRA, BackgroundTransparency = 0.25, BorderSizePixel = 0, Font = Enum.Font.GothamBold, TextSize = if bajo then 13 else 16, TextColor3 = CREMA }, gui)
	crear("UICorner", { CornerRadius = UDim.new(0, 6) }, b)
	b.Activated:Connect(function() Elegir:FireServer(1, true) end)
end
yo:GetAttributeChangedSignal("PuedeProbar"):Connect(ponerPruebas)
ponerPruebas()

-- el lugar: sobre el camino, viendo hacia el centro del mapa
local medio = (Config.ANCHO - 1) / 2
local atras, adelante = Config.punto(1, medio - 8, medio - 8, 0), Config.punto(1, medio, medio, 0)
local hacia = ((adelante - atras) * Vector3.new(1, 0, 1)).Unit
local rayo = RaycastParams.new()
rayo.FilterType = Enum.RaycastFilterType.Include
local quitarMusica = require(RS:WaitForChild("Sonidos")).menu()
hormigas.poner(Config.JUGABLES[math.random(#Config.JUGABLES)].id)
mostrar(hormigas.elegida)

local camara, repinta, giro = workspace.CurrentCamera, 0, 2.5
local vuelta = RunService.RenderStepped:Connect(function(dt)
	if not centro then
		local mundo = workspace:FindFirstChild("Mundo")
		if mundo then
			rayo.FilterDescendantsInstances = { mundo, workspace.Terrain }
			local t = workspace:Raycast(atras + Vector3.new(0, 80, 0), Vector3.new(0, -120, 0), rayo)
			if t then centro = t.Position end
		end
	elseif not figura then parar(hormigas.elegida) end
	local c = centro or atras
	giro += dt * 0.35
	camara.CameraType = Enum.CameraType.Scriptable
	camara.FieldOfView = 55
	camara.CFrame = CFrame.lookAt(c - hacia * 13 + Vector3.new(0, 6.5, 0), c + Vector3.new(0, 2.2, 0))
	if figura then figura:PivotTo(CFrame.new(c + Vector3.new(0, 1.5, 0)) * CFrame.Angles(0, giro, 0)) end
	if os.clock() > repinta then repinta = os.clock() + 0.5 pintar() end
end)
while not yo:GetAttribute("Colonia") do yo:GetAttributeChangedSignal("Colonia"):Wait() end
vuelta:Disconnect()
quitarMusica()
if figura then figura:Destroy() end
camara.FieldOfView = 70
camara.CameraType = Enum.CameraType.Custom
gui:Destroy()
