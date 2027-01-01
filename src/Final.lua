-- LocalScript en StarterPlayerScripts. Lo que se ve al terminar la partida: el resultado en letras de cuadritos, los tres
-- premios con las hormigas de verdad subidas en montículos, y abajo tres mapas para votar el que sigue.
-- El servidor manda quién ganó cada premio en el atributo Premios, los mapas en Votacion y los votos en Votos1 a Votos3. Aquí solo se dibuja; el escenario se arma lejos del mapa y se borra.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local Config = require(RS:WaitForChild("Config"))
local Sonidos = require(RS:WaitForChild("Sonidos"))
local Cine = require(RS:WaitForChild("CineReina"))
local VotarMapa = RS:WaitForChild("Remotos"):WaitForChild("VotarMapa")
local yo = Players.LocalPlayer

local TIERRA, CREMA, DORADO = Color3.fromRGB(34, 27, 22), Color3.fromRGB(245, 236, 218), Color3.fromRGB(255, 205, 110)
local LUGAR = CFrame.new(-2600, 900, -2600) -- lejos de todo. La cámara ve hacia -Z, así que el mapa le queda atrás
local TAM = 1.4 -- de las hormigas del podio
local azar = Random.new()

-- en el orden en que se enseñan: el de en medio, más alto, al final
local PREMIOS = {
	{ id = "bajas", titulo = "MÁS KILLS", unidad = "kills", x = -9.6, alto = 4.4, dura = 2 },
	{ id = "defensa", titulo = "MEJOR DEFENSA DE LA REINA", unidad = "de daño junto a su reina", x = 9.6, alto = 3.6, dura = 2 },
	{ id = "dano", titulo = "MÁS DAÑO", unidad = "de daño", x = 0, alto = 6, dura = 2.6 },
}

local function crear(clase, props, padre)
	local o = Instance.new(clase)
	for k, v in props do o[k] = v end
	o.Parent = padre
	return o
end
local function tween(o, t, props, estilo, dir)
	local x = TweenService:Create(o, TweenInfo.new(t, Enum.EasingStyle[estilo or "Quad"], Enum.EasingDirection[dir or "Out"]), props)
	x:Play()
	return x
end

---------------------------------------------------------------- escenario
local function caja(padre, tam, cf, color, props)
	local p = crear("Part", { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Material = Enum.Material.SmoothPlastic, TopSurface = Enum.SurfaceType.Smooth, BottomSurface = Enum.SurfaceType.Smooth, Size = tam, CFrame = LUGAR * cf, Color = color }, nil)
	for k, v in props or {} do p[k] = v end
	p.Parent = padre
	return p
end
local BARRO = { Color3.fromRGB(104, 72, 48), Color3.fromRGB(92, 62, 42), Color3.fromRGB(118, 84, 56), Color3.fromRGB(80, 54, 38) }
local MUSGO = { Color3.fromRGB(108, 140, 62), Color3.fromRGB(126, 158, 72), Color3.fromRGB(88, 118, 54) }
local function uno(lista) return lista[azar:NextInteger(1, #lista)] end

-- la sala: pared y piso de cubos de tierra, cerrada por todos lados para que solo la alumbren sus luces
local function sala(padre)
	local L = 4
	for i = -7, 7 do
		for k = 0, 6 do -- la pared se curva hacia los lados, como cueva
			local fondo = -13 + math.abs(i) ^ 1.7 * 0.36 + azar:NextNumber(-0.9, 0.9)
			caja(padre, Vector3.new(L, L, 5), CFrame.new(i * L, k * L - 1, fondo), uno(BARRO):Lerp(Color3.fromRGB(40, 28, 22), 0.35 + k * 0.05))
		end
		for k = -2, 3 do
			caja(padre, Vector3.new(L, 2, L), CFrame.new(i * L, -1.2 + azar:NextNumber(-0.3, 0.3), k * L), uno(BARRO):Lerp(Color3.fromRGB(52, 37, 28), 0.3))
		end
	end
	local OSCURO = Color3.fromRGB(26, 19, 15)
	caja(padre, Vector3.new(90, 2, 90), CFrame.new(0, 25, 20), OSCURO)
	caja(padre, Vector3.new(90, 2, 90), CFrame.new(0, -4, 20), OSCURO)
	caja(padre, Vector3.new(90, 40, 2), CFrame.new(0, 10, 62), OSCURO)
	for _, l in { -1, 1 } do
		caja(padre, Vector3.new(2, 40, 90), CFrame.new(l * 33, 10, 20), OSCURO)
		-- hongos que brillan, chicos y a los lados
		for n, h in { { 17.5, 3.4, -4 }, { 20, 2.1, -1 }, { 15.6, 1.5, -6.5 } } do
			local x, alto, z = h[1] * l, h[2], h[3]
			caja(padre, Vector3.new(0.7, alto, 0.7), CFrame.new(x, alto / 2 - 0.2, z), Color3.fromRGB(226, 214, 186))
			local c = caja(padre, Vector3.new(2.6, 0.9, 2.6) * (0.7 + alto * 0.12), CFrame.new(x, alto, z), Color3.fromRGB(255, 176, 92), { Material = Enum.Material.Neon })
			caja(padre, Vector3.new(1.6, 0.6, 1.6) * (0.7 + alto * 0.12), CFrame.new(x, alto + 0.6, z), Color3.fromRGB(255, 200, 122), { Material = Enum.Material.Neon })
			if n == 1 then crear("PointLight", { Color = Color3.fromRGB(255, 190, 120), Range = 26, Brightness = 1.1, Shadows = false }, c) end
		end
	end
	for _ = 1, 9 do -- raíces que cuelgan del techo
		local x, largo = azar:NextNumber(-22, 22), azar:NextNumber(3, 7)
		caja(padre, Vector3.new(0.6, largo, 0.6), CFrame.new(x, 24 - largo / 2, azar:NextNumber(-8, -3)), Color3.fromRGB(70, 50, 36))
	end
end

-- montículo de cubos con su placa. Se arma en su lugar y se sube desde abajo del piso
local function monticulo(padre, x, alto)
	local m = crear("Model", { Name = "Monticulo" }, padre)
	local eje = caja(m, Vector3.new(0.2, 0.2, 0.2), CFrame.new(x, 0, 0), TIERRA, { Transparency = 1 })
	m.PrimaryPart = eje
	local filas = math.ceil(alto / 1.5)
	local h = alto / filas
	for f = 1, filas do
		local ancho = 8.4 + (filas - f) * 0.55
		local n = 4
		for i = 1, n do
			local cada = ancho / n
			caja(m, Vector3.new(cada - 0.04, h - 0.04, 6.4 + azar:NextNumber(-0.35, 0.35) + (filas - f) * 0.4), CFrame.new(x - ancho / 2 + (i - 0.5) * cada, (f - 0.5) * h - 0.2, 0), uno(BARRO))
		end
	end
	-- tapa de musgo, con unos cubitos que cuelgan
	caja(m, Vector3.new(8.8, 0.5, 6.9), CFrame.new(x, alto - 0.2, 0), MUSGO[1])
	for i = 1, 9 do
		local a = azar:NextNumber(0.4, 1)
		caja(m, Vector3.new(0.9, a, 0.4), CFrame.new(x - 4.4 + i * 0.88, alto - 0.25 - a / 2, 3.42), uno(MUSGO))
	end
	local placa = caja(m, Vector3.new(7.6, 2.9, 0.4), CFrame.new(x, alto - 2.15, 4.25), Color3.fromRGB(48, 37, 30), { Name = "Placa" })
	return m, placa
end

-- estandarte del color de su colonia, con el filo de abajo en escalones
local function estandarte(padre, x, alto, color)
	local m = crear("Model", { Name = "Estandarte" }, padre)
	local eje = caja(m, Vector3.new(8, 0.5, 0.6), CFrame.new(x, alto + 11.5, -6.6), Color3.fromRGB(88, 62, 42))
	m.PrimaryPart = eje
	local suave = color:Lerp(Color3.fromRGB(60, 40, 32), 0.25)
	caja(m, Vector3.new(7, 9, 0.2), CFrame.new(x, alto + 7, -6.6), suave)
	for i, baja in { 0.8, 1.6, 2.4, 1.6, 0.8 } do
		caja(m, Vector3.new(1.4, baja, 0.2), CFrame.new(x - 4.2 + i * 1.4, alto + 2.5 - baja / 2, -6.6), suave)
	end
	return m
end

---------------------------------------------------------------- hormigas
-- celebra: se alza, abre las pinzas y las cierra. En grados, como las poses de las especies
local ALZADA = { Cuerpo = { 0.35, 0.5, 21 }, Cabeza = 13, Patas1 = 34, Patas2 = -18, Patas3 = -22, Antenas = 24 }
local function hormiga(padre, especie, x, alto)
	local figuras = RS:FindFirstChild("Figuras")
	local f = figuras and figuras:FindFirstChild(especie)
	if not f then return nil end
	local m = f:Clone()
	local raiz = m:FindFirstChild("HumanoidRootPart")
	if not raiz then m:Destroy() return nil end
	m:ScaleTo(TAM)
	for _, p in m:GetDescendants() do if p:IsA("BasePart") then p.Anchored = p == raiz end end -- lo demás cuelga de sus uniones: así se puede mover
	local u = { modelo = m, uniones = {}, fase = azar:NextNumber(0, 6), alza = 0, abre = 0, y = 40, giro = 0 }
	for _, j in m:GetDescendants() do
		if j:IsA("Motor6D") and j.Name ~= "Cuerpo" then
			local clave = j.Name:gsub("^Lab_", "")
			if j.Name == "Pata" then clave = "Patas" .. (j:GetAttribute("Indice") or 1) end
			table.insert(u.uniones, { j = j, c0 = j.C0, clave = clave, espejo = clave:match("I%d*$") ~= nil })
		end
	end
	u.pie = LUGAR * CFrame.new(x, alto + 0.05 + 1.5 * TAM, 0.3)
	m.Parent = padre
	return u
end
local function moverHormiga(u, t)
	local k = u.alza
	u.modelo:PivotTo(u.pie * CFrame.new(0, u.y, 0) * CFrame.Angles(0, math.pi + u.giro, 0))
	for _, x in u.uniones do
		local c, v = x.clave, nil
		if c == "Cuerpo" then
			local a = ALZADA.Cuerpo
			v = CFrame.new(0, a[1] * k + math.sin(t * 2 + u.fase) * 0.04, a[2] * k) * CFrame.Angles(math.rad(a[3]) * k, 0, 0)
		elseif c:match("^Mandibula") then v = CFrame.Angles(0, math.rad(4 + 40 * u.abre) * (if x.espejo then 1 else -1), 0)
		elseif c:match("^Antena") then v = CFrame.Angles(math.rad(ALZADA.Antenas) * k + math.sin(t * 3.3 + u.fase + (if x.espejo then 1.7 else 0)) * 0.16, 0, 0)
		elseif c == "Gaster" then v = CFrame.Angles(math.sin(t * 1.8 + u.fase) * 0.05 - 0.25 * k, 0, 0)
		elseif ALZADA[c] then v = CFrame.Angles(math.rad(ALZADA[c]) * k + (if c == "Patas1" then math.sin(t * 9 + u.fase) * 0.18 * k else 0), 0, 0) end
		if v then x.j.C0 = x.c0 * v end
	end
end

---------------------------------------------------------------- letras de cuadritos, como las del inicio. Miden 7 de alto
local LETRAS = {
	V = "#...#,#...#,#...#,#...#,#...#,.#.#.,..#..", I = "###,.#.,.#.,.#.,.#.,.#.,###", C = ".####,#....,#....,#....,#....,#....,.####", T = "#####,..#..,..#..,..#..,..#..,..#..,..#..",
	O = ".###.,#...#,#...#,#...#,#...#,#...#,.###.", R = "####.,#...#,#...#,####.,#.#..,#..#.,#...#", A = ".###.,#...#,#...#,#####,#...#,#...#,#...#", D = "####.,#...#,#...#,#...#,#...#,#...#,####.",
	E = "#####,#....,#....,####.,#....,#....,#####", M = "#...#,##.##,#.#.#,#.#.#,#...#,#...#,#...#", P = "####.,#...#,#...#,####.,#....,#....,#....", ["!"] = "##,##,##,##,##,..,##",
}
-- cada letra es un bloque: orilla oscura, canto hacia abajo, cara con brillo arriba y sombra abajo.
-- Ganar o empatar: caen de golpe una por una y luego brincan en ola. Perder ("pesado"): caen, rebotan y se van venciendo
local function letrero(padre, palabra, arriba, abajo, pesado)
	local ancho = -1
	for l in palabra:gmatch(".") do ancho += #LETRAS[l]:split(",")[1] + 1 end
	local cubo = math.clamp(math.floor(padre.AbsoluteSize.X * 0.68 / ancho), 5, 24)
	local marco = crear("Frame", { Name = "Resultado", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.42), Size = UDim2.fromOffset(ancho * cubo, 7 * cubo) }, padre)
	crear("UIScale", { Name = "Todo" }, marco)
	local NEGRO, canto = Color3.fromRGB(24, 15, 11), abajo:Lerp(Color3.fromRGB(40, 20, 14), 0.55)
	local function bloque(letra, x, y, w, h, color, z) return crear("Frame", { BorderSizePixel = 0, BackgroundColor3 = color, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), ZIndex = z }, letra) end
	local orilla, fondo, filo = math.max(2, math.floor(cubo * 0.28)), math.max(2, math.floor(cubo * 0.6)), math.max(1, math.floor(cubo * 0.22))
	-- cubitos que brincan de donde pega una letra
	local function migajas(x, y, n)
		for _ = 1, n do
			local lado = azar:NextNumber(0.3, 0.75) * cubo
			local p = crear("Frame", { BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = arriba:Lerp(canto, azar:NextNumber()), Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(lado, lado), ZIndex = 1 }, marco)
			tween(p, azar:NextNumber(0.4, 0.7), { Position = UDim2.fromOffset(x + azar:NextNumber(-4.5, 4.5) * cubo, y + azar:NextNumber(-3, 2.5) * cubo), Size = UDim2.new(), Rotation = azar:NextNumber(-180, 180) }, "Cubic")
			game.Debris:AddItem(p, 0.75)
		end
	end
	local x, lista = 0, {}
	for l in palabra:gmatch(".") do
		local filas = LETRAS[l]:split(",")
		local w = #filas[1]
		local lugar = UDim2.fromOffset((x + w / 2) * cubo, 3.5 * cubo)
		local letra = crear("Frame", { Visible = false, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = lugar, Size = UDim2.fromOffset(w * cubo, 7 * cubo) }, marco)
		local function hay(cx, cy) return filas[cy] ~= nil and filas[cy]:sub(cx, cx) == "#" end
		for y, fila in filas do
			for desde, tramo in fila:gmatch("()(#+)") do
				local px, py, pw = (desde - 1) * cubo, (y - 1) * cubo, #tramo * cubo
				bloque(letra, px - orilla, py - orilla, pw + 2 * orilla, cubo + 2 * orilla + fondo, NEGRO, 2)
				bloque(letra, px, py, pw, cubo + fondo, canto, 3)
				bloque(letra, px, py, pw, cubo, arriba:Lerp(abajo, (y - 1) / 6), 4)
			end
			for cx = 1, w do
				if not hay(cx, y) then continue end
				if not hay(cx, y - 1) then bloque(letra, (cx - 1) * cubo, (y - 1) * cubo, cubo, filo, arriba:Lerp(Color3.new(1, 1, 1), 0.45), 5) end
				if not hay(cx, y + 1) then bloque(letra, (cx - 1) * cubo, y * cubo - filo, cubo, filo, abajo:Lerp(canto, 0.45), 5) end
			end
		end
		table.insert(lista, { f = letra, lugar = lugar, escala = crear("UIScale", {}, letra), x = (x + w / 2) * cubo })
		x += w + 1
	end
	for n, q in lista do
		task.delay((n - 1) * (if pesado then 0.1 else 0.075), function()
			if not q.f.Parent then return end
			q.f.Visible = true
			if pesado then
				q.f.Position, q.f.Rotation = q.lugar - UDim2.fromOffset(0, padre.AbsoluteSize.Y * 0.7), azar:NextNumber(-10, 10)
				tween(q.f, 0.75, { Position = q.lugar, Rotation = 0 }, "Bounce")
				task.wait(0.27) -- el primer rebote
			else
				q.escala.Scale, q.f.Rotation = 2.8, azar:NextNumber(-14, 14)
				tween(q.escala, 0.2, { Scale = 1 }, "Quad", "In")
				tween(q.f, 0.2, { Rotation = 0 }, "Quad", "In")
				task.wait(0.2)
				if not q.f.Parent then return end
				q.escala.Scale = 1.12 -- se aplasta tantito al pegar
				tween(q.escala, 0.25, { Scale = 1 }, "Back")
			end
			if q.f.Parent then migajas(q.x, 7 * cubo, if pesado then 5 else 7) end
		end)
	end
	task.delay(#lista * 0.1 + 0.6, function()
		if pesado then -- se vencen: unas se ladean y la última queda colgando
			for n, q in lista do
				if not q.f.Parent then return end
				local ultima = n == #lista
				if not ultima and n % 2 == 0 then continue end
				tween(q.f, if ultima then 0.9 else 0.6, { Rotation = if ultima then 17 else azar:NextNumber(3, 6) * (if n % 4 == 1 then -1 else 1), Position = q.lugar + UDim2.fromOffset(0, cubo * (if ultima then 1.3 else 0.35)) }, if ultima then "Bounce" else "Quad")
			end
			return
		end
		while marco.Parent do
			for _, q in lista do
				if not q.f.Parent then return end
				TweenService:Create(q.f, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, true), { Position = q.lugar - UDim2.fromOffset(0, cubo * 1.1) }):Play()
				task.wait(0.055)
			end
			task.wait(0.55)
		end
	end)
	return marco
end

---------------------------------------------------------------- pantalla
local pantalla = crear("ScreenGui", { Name = "Final", ResetOnSpawn = false, DisplayOrder = 40, ClipToDeviceSafeArea = false, Enabled = false }, yo:WaitForChild("PlayerGui"))
local telon = crear("ScreenGui", { Name = "FinalTelon", ResetOnSpawn = false, DisplayOrder = 41, ScreenInsets = Enum.ScreenInsets.None, Enabled = false }, yo.PlayerGui)
local bajo = pantalla.AbsoluteSize.Y < 500 -- celular acostado
local ALTO = if bajo then 126 else math.clamp(math.floor(pantalla.AbsoluteSize.Y * 0.29), 196, 320)
local LETRA = if bajo then 15 else math.floor(ALTO * 0.095) -- la del encabezado; las de las tarjetas salen de aquí
local ENCABEZADO, ORILLA = if bajo then 26 else LETRA + 20, if bajo then 8 else 14
local BARRA, AIRE = if bajo then 7 else 12, if bajo then 6 else 10 -- la barra de los votos, debajo de las tarjetas, y lo que la separa
ALTO += BARRA + AIRE -- la tira crece hacia arriba: las tarjetas no se achican

local tira = crear("Frame", { Name = "Tira", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, ALTO + 40), Size = UDim2.new(1, 0, 0, ALTO), BackgroundTransparency = 1 }, pantalla)
crear("Frame", { Name = "Fondo", Position = UDim2.fromOffset(-300, 0), Size = UDim2.new(1, 600, 1, 100), BackgroundColor3 = TIERRA, BorderSizePixel = 0, ZIndex = 0 }, tira) -- llega hasta las orillas del celular, detrás de la cámara y la barra de abajo
local centro = crear("Frame", { Name = "Centro", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, tira)
crear("TextLabel", { Name = "Pregunta", Text = "Vota el siguiente mapa", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 4), Size = UDim2.new(0.65, 0, 0, ENCABEZADO - 6), Font = Enum.Font.GothamBold, TextSize = LETRA, TextColor3 = CREMA, TextXAlignment = Enum.TextXAlignment.Left }, centro)
local cuenta = crear("TextLabel", { Name = "Cuenta", Text = "", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 4), Size = UDim2.new(0.35, 0, 0, ENCABEZADO - 6), Font = Enum.Font.GothamBold, TextSize = LETRA, TextColor3 = DORADO, TextXAlignment = Enum.TextXAlignment.Right }, centro)

-- la barra se reparte según los votos: un color por mapa, el mismo de su tarjeta. Sin votos, tres partes iguales
local COLORES = { Color3.fromRGB(84, 158, 245), Color3.fromRGB(122, 204, 92), Color3.fromRGB(238, 92, 78) }
local barra = crear("Frame", { Name = "Barra", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, -ORILLA), Size = UDim2.new(1, 0, 0, BARRA), BackgroundColor3 = TIERRA, BorderSizePixel = 0, ClipsDescendants = true }, centro)
crear("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Thickness = 2, Color = Color3.fromRGB(14, 10, 8) }, barra)
local partes, rayas = {}, {}
for n = 1, 3 do partes[n] = crear("Frame", { Name = "Parte" .. n, BackgroundColor3 = COLORES[n], BorderSizePixel = 0 }, barra) end
for n = 1, 2 do rayas[n] = crear("Frame", { Name = "Raya" .. n, AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.new(0, if bajo then 2 else 4, 1, 0), BackgroundColor3 = CREMA, BorderSizePixel = 0, ZIndex = 2 }, barra) end
local function repartir(deGolpe)
	local votos, total = {}, 0
	for n = 1, 3 do votos[n] = RS:GetAttribute("Votos" .. n) or 0 total += votos[n] end
	local info = TweenInfo.new(if deGolpe then 0 else 0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	local x = 0
	for n = 1, 3 do
		local ancho = if total == 0 then 1 / 3 else votos[n] / total
		TweenService:Create(partes[n], info, { Position = UDim2.fromScale(x, 0), Size = UDim2.fromScale(ancho, 1) }):Play()
		x += ancho
		if rayas[n] then
			rayas[n].Visible = x > 0.001 and x < 0.999
			TweenService:Create(rayas[n], info, { Position = UDim2.fromScale(x, 0) }):Play()
		end
	end
end
repartir(true)

-- las tres tarjetas: foto, nombre y cuántos votos lleva. Un toque vota y otro en otra cambia el voto
local miVoto
local tarjetas = {}
local function pintar()
	local mapas = (RS:GetAttribute("Votacion") or ""):split(",")
	for n, t in tarjetas do
		local id, votos = mapas[n], RS:GetAttribute("Votos" .. n) or 0
		for _, m in Config.MAPAS do if m[1] == id then t.nombre.Text = m[2] end end
		t.foto.Image = if Config.FOTOS_MAPA[id] then "rbxassetid://" .. Config.FOTOS_MAPA[id] else ""
		t.votos.Text = if votos == 1 then "1 voto" else votos .. " votos"
		t.tuya.Visible = miVoto == n
		t.orilla.Color = if miVoto == n then DORADO else Color3.fromRGB(62, 52, 45)
	end
end
local repartiendo = false
for n = 1, 3 do
	local b = crear("TextButton", { Name = "Mapa" .. n, Text = "", AutoButtonColor = false, BackgroundColor3 = COLORES[n], BorderSizePixel = 0 }, centro)
	local radio = UDim.new(0, if bajo then 6 else 9)
	crear("UICorner", { CornerRadius = radio }, b)
	local t = { boton = b }
	t.orilla = crear("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Thickness = if bajo then 2 else 3 }, b)
	t.foto = crear("ImageLabel", { Name = "Foto", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, if bajo then 4 else 6), Size = UDim2.new(1, 0, 1, if bajo then -4 else -6), ScaleType = Enum.ScaleType.Crop }, b)
	crear("UICorner", { CornerRadius = radio }, t.foto)
	local sombra = crear("Frame", { Name = "Sombra", BackgroundColor3 = Color3.fromRGB(18, 13, 10), BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.fromScale(1, 0.5), ZIndex = 2 }, b)
	crear("UICorner", { CornerRadius = radio }, sombra)
	crear("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.6, 0.3), NumberSequenceKeypoint.new(1, 0.1) }) }, sombra)
	local letra, margen = if bajo then 14 else LETRA - 3, if bajo then 8 else 12
	t.nombre = crear("TextLabel", { Name = "Nombre", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, margen, 1, -4), Size = UDim2.new(0.64, -margen, 0, letra + 10), Font = Enum.Font.GothamBold, TextSize = letra, TextColor3 = Color3.new(1, 1, 1), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 3 }, b)
	t.votos = crear("TextLabel", { Name = "Votos", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -margen, 1, -4), Size = UDim2.new(0.36, 0, 0, letra + 10), Font = Enum.Font.GothamBold, TextSize = letra - 2, TextColor3 = DORADO, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 3 }, b)
	t.tuya = crear("TextLabel", { Name = "TuVoto", Text = "Tu voto", Visible = false, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -margen + 2, 0, margen - 2), Size = UDim2.fromOffset(letra * 4.2, letra * 1.4), BackgroundColor3 = DORADO, BorderSizePixel = 0, Font = Enum.Font.GothamBold, TextSize = letra * 0.8, TextColor3 = TIERRA, ZIndex = 3 }, b)
	crear("UICorner", { CornerRadius = UDim.new(1, 0) }, t.tuya)
	b.Activated:Connect(function()
		if miVoto == n or not RS:GetAttribute("Siguiente") then return end
		miVoto = n
		VotarMapa:FireServer(n)
		Sonidos.tocar("evolucionar")
		pintar()
	end)
	tarjetas[n] = t
	RS:GetAttributeChangedSignal("Votos" .. n):Connect(function()
		pintar()
		if repartiendo then return end -- al cambiar un voto cambian dos cuentas: la barra se mueve una sola vez
		repartiendo = true
		task.defer(function()
			repartiendo = false
			repartir()
		end)
	end)
end
local function acomodar()
	local alto = ALTO - ENCABEZADO - AIRE - BARRA - ORILLA
	local entre = if bajo then 12 else 18
	local ancho = math.min(math.floor(alto * 1.92), (pantalla.AbsoluteSize.X - 24 - 2 * entre) // 3)
	centro.Size = UDim2.new(0, ancho * 3 + entre * 2, 1, 0)
	for n, t in tarjetas do
		t.boton.Position, t.boton.Size = UDim2.fromOffset((n - 1) * (ancho + entre), ENCABEZADO), UDim2.fromOffset(ancho, alto)
	end
end
acomodar()
pantalla:GetPropertyChangedSignal("AbsoluteSize"):Connect(acomodar)
local saltar = crear("TextButton", { Name = "Saltar", Text = "Saltar", Visible = false, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 10), Size = UDim2.fromOffset(if bajo then 84 else 110, if bajo then 44 else 40), BackgroundColor3 = TIERRA, BackgroundTransparency = 0.3, BorderSizePixel = 0, Font = Enum.Font.GothamBold, TextSize = if bajo then 14 else 16, TextColor3 = CREMA }, pantalla)

RS:GetAttributeChangedSignal("Siguiente"):Connect(function()
	local n = RS:GetAttribute("Siguiente")
	cuenta.Text = if n then "Quedan " .. n .. " s" else ""
	if not n or not pantalla.Enabled then return end
	if n <= 5 then
		cuenta.TextColor3 = Color3.fromRGB(255, 140, 90)
		Sonidos.tocar("aviso")
	else cuenta.TextColor3 = DORADO end
end)

-- la pantalla se llena de cubos de tierra y luego se destapa: tapar(true) y tapar(false). Cada cubo crece y se asienta, en ola.
-- Con "orillas" se cierra de afuera hacia el centro. "color": con el que llegan antes de volverse tierra
local OLA, CRECE = 0.5, 0.26 -- segundos entre el primer cubo y el último, y lo que tarda cada uno
local cubos = {}
local function tapar(si, orillas, color)
	if #cubos == 0 then
		for i = 0, 15 do
			for k = 0, 8 do
				local tierra = uno(BARRO):Lerp(TIERRA, 0.6)
				local f = crear("Frame", { BorderSizePixel = 0, Visible = false, ZIndex = 0, AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = tierra, Position = UDim2.fromScale((i + 0.5) / 16, (k + 0.5) / 9) }, telon)
				crear("Frame", { BorderSizePixel = 0, ZIndex = 0, BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.93, Size = UDim2.fromScale(1, 0.09) }, f) -- canto de arriba, con luz
				crear("Frame", { BorderSizePixel = 0, ZIndex = 0, BackgroundColor3 = Color3.new(), BackgroundTransparency = 0.78, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.fromScale(1, 0.11) }, f)
				table.insert(cubos, { f = f, tierra = tierra, lejos = math.clamp(Vector2.new((i - 7.5) / 7.5, (k - 4) / 4).Magnitude / 1.42, 0, 1) })
			end
		end
	end
	local LLENO = UDim2.new(1 / 16, 1, 1 / 9, 1)
	for _, c in cubos do
		local espera = math.clamp((if orillas then 1 - c.lejos else c.lejos) + azar:NextNumber(-0.1, 0.1), 0, 1) * OLA
		local function info(estilo, dir, dura) return TweenInfo.new(dura, Enum.EasingStyle[estilo], Enum.EasingDirection[dir], 0, false, espera) end
		if si then
			c.f.Size, c.f.Visible, c.f.BackgroundColor3 = UDim2.new(), true, if color then c.tierra:Lerp(color, 0.55) else c.tierra
			TweenService:Create(c.f, info("Back", "Out", CRECE), { Size = LLENO }):Play()
			if color then TweenService:Create(c.f, info("Quad", "In", CRECE + 0.25), { BackgroundColor3 = c.tierra }):Play() end
		else
			TweenService:Create(c.f, info("Back", "In", CRECE), { Size = UDim2.new() }):Play()
		end
	end
	task.wait(OLA + CRECE + 0.03)
	if not si then for _, c in cubos do c.f.Visible = false end end
end

---------------------------------------------------------------- función
-- Roblox no pasa la cámara a la hormiga nueva si nace mientras la cámara está en Scriptable, como aquí: se quedaba con la
-- anterior, ya borrada, donde murió la reina. Se hace al nacer y también al cerrar esta pantalla, porque puede llegar antes una u otra
local function seguir(m)
	local h = m and m:WaitForChild("Humanoid", 10)
	if h and yo.Character == m then workspace.CurrentCamera.CameraSubject = h end
end
yo.CharacterAdded:Connect(seguir)

local vez = 0 -- cambia al empezar y al terminar: lo que venía corriendo se detiene
local limpiar
local function funcion()
	vez += 1
	local mia = vez
	local salto = false
	local function sigue() return vez == mia end
	local function esperar(s)
		local t = os.clock() + s
		while sigue() and not salto and os.clock() < t do task.wait() end
		return sigue()
	end
	local tapadas = {}
	for _, g in yo.PlayerGui:GetChildren() do
		if g:IsA("ScreenGui") and g.Enabled and g ~= pantalla and g ~= telon then -- el de renacer se apaga solo, pero puede ir un instante después
			if g.Name == "Renacer" then continue end
			g.Enabled = false
			g:SetAttribute("Tapada", true) -- si cambia el mapa durante los premios, CambioCliente destapa las que son de Roblox (palanca, chat)
			table.insert(tapadas, g)
		end
	end
	local toca = saltar.Activated:Connect(function() salto = true saltar.Visible = false end)
	local escena, vuelta, resultado
	local camara = workspace.CurrentCamera
	function limpiar()
		vez += 1
		limpiar = nil
		Cine.soltar()
		toca:Disconnect()
		if vuelta then vuelta:Disconnect() end
		if escena then escena:Destroy() end
		if resultado then resultado:Destroy() end
		for _, c in cubos do c.f.Visible = false end
		for _, g in tapadas do if g.Parent then g.Enabled = true g:SetAttribute("Tapada", nil) end end
		pantalla.Enabled, telon.Enabled, saltar.Visible = false, false, false
		tira.Position = UDim2.new(0, 0, 1, ALTO + 40)
		camara.FieldOfView, camara.CameraType = 70, Enum.CameraType.Custom
		task.spawn(seguir, yo.Character)
	end
	miVoto = nil
	pintar()
	repartir(true)
	pantalla.Enabled, telon.Enabled, saltar.Visible = true, true, true

	-- murió una reina: primero se le ve caer, se cierra la pantalla y el resultado sale sobre la tierra
	local caida = RS:GetAttribute("ReinaCaida")
	if caida then
		local g, alEmpezar = RS:GetAttribute("Ganadora"), vez
		task.delay(Config.CINE_REINA.musica, function()
			local gane = g == yo:GetAttribute("Colonia")
			if vez == alEmpezar then Sonidos.tocar(if gane then "victoria" else "derrota", nil, nil, if gane then 3 else nil) end -- la de derrota pega desde el principio: entra de golpe
		end)
		Cine.ver(caida, function() return sigue() and not salto end)
		if not sigue() then return end
		Sonidos.tocar("desplome", nil, 1.1)
		tapar(true, true, if g == 0 then nil elseif g == yo:GetAttribute("Colonia") then Color3.fromRGB(236, 160, 60) else Color3.fromRGB(150, 40, 32))
		if not sigue() then return end
		Cine.soltar()
		salto, saltar.Visible = false, true -- "Saltar" se brinca una parte a la vez
	end

	local g = RS:GetAttribute("Ganadora")
	if g == 0 then resultado = letrero(telon, "EMPATE", CREMA, Color3.fromRGB(170, 160, 145))
	elseif g == yo:GetAttribute("Colonia") then resultado = letrero(telon, "VICTORIA!", Color3.fromRGB(255, 226, 130), Color3.fromRGB(236, 140, 48))
	else resultado = letrero(telon, "DERROTA", Color3.fromRGB(240, 120, 92), Color3.fromRGB(150, 44, 36), true) end
	if not esperar(2.7) then return end

	local ok, ganan = pcall(HttpService.JSONDecode, HttpService, RS:GetAttribute("Premios") or "{}")
	if not ok or type(ganan) ~= "table" then ganan = {} end
	if not caida then tapar(true) end -- si cayó una reina ya está tapada
	if not sigue() then return end
	tween(resultado.Todo, 0.22, { Scale = 0 }, "Back", "In")
	task.wait(0.23)
	if not sigue() then return end
	resultado:Destroy()

	escena = crear("Folder", { Name = "Premios" }, workspace)
	sala(escena)
	local puestos, ultimo = {}, nil
	for _, p in PREMIOS do
		local quien = ganan[p.id]
		local m, placa = monticulo(escena, p.x, p.alto)
		local s = { p = p, quien = quien, m = m, sube = if quien then -(p.alto + 1.5) else 0, fin = m:GetPivot() }
		m:PivotTo(s.fin + Vector3.new(0, s.sube, 0))
		local cara = crear("SurfaceGui", { Face = Enum.NormalId.Back, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 40, LightInfluence = 0, Adornee = placa }, placa)
		local function texto(t, y, alto, color, tope)
			local l = crear("TextLabel", { Text = t, BackgroundTransparency = 1, Position = UDim2.fromScale(0.04, y), Size = UDim2.fromScale(0.92, alto), Font = Enum.Font.GothamBold, TextScaled = true, TextColor3 = color }, cara)
			crear("UITextSizeConstraint", { MaxTextSize = tope }, l)
			return l
		end
		local soyYo = quien and quien.persona == yo.UserId
		texto(p.titulo, 0.05, 0.24, DORADO, 24)
		s.nombre = texto(if quien then quien.nombre .. (if soyYo then " (tú)" else "") else "Nadie esta vez", 0.31, 0.38, if soyYo then Color3.fromRGB(255, 232, 150) else CREMA, 40)
		s.cifra = texto("", 0.71, 0.23, Color3.fromRGB(200, 188, 168), 22)
		if quien then
			s.hormiga = hormiga(escena, quien.especie, p.x, p.alto)
			s.tela = estandarte(escena, p.x, p.alto, Config.COLONIAS[quien.colonia].color)
			s.telaFin = s.tela:GetPivot()
			s.cuelga = 16
			s.tela:PivotTo(s.telaFin + Vector3.new(0, s.cuelga, 0))
			s.foco = crear("SpotLight", { Face = Enum.NormalId.Bottom, Angle = 62, Range = 34, Brightness = 0, Color = Color3.fromRGB(255, 236, 200), Shadows = not bajo }, caja(escena, Vector3.one, CFrame.new(p.x * 0.9, p.alto + 16, 9) * CFrame.Angles(math.rad(30), 0, 0), TIERRA, { Transparency = 1 }))
			ultimo = s
		end
		table.insert(puestos, s)
	end

	-- cubitos que vuelan: terrones al caer cada hormiga y confeti al final
	local vuelan = {}
	local function soltar(pos, vel, color, tam, dura, piso)
		table.insert(vuelan, { p = caja(escena, Vector3.one * tam, CFrame.new(pos), color, { CastShadow = false }), pos = pos, v = vel, hasta = os.clock() + dura, eje = Vector3.new(azar:NextNumber(-1, 1), azar:NextNumber(-1, 1), 0.3).Unit, giro = azar:NextNumber(3, 9), piso = piso })
	end
	local function terrones(x, y, n, colores)
		for i = 1, n do
			local a = i / n * math.pi * 2
			soltar(Vector3.new(x + math.cos(a) * 2, y, math.sin(a) * 2), Vector3.new(math.cos(a) * azar:NextNumber(5, 11), azar:NextNumber(7, 15), math.sin(a) * azar:NextNumber(5, 11)), uno(colores), azar:NextNumber(0.3, 0.75), 1.4, -0.2)
		end
	end

	-- la cámara va suave de una toma a otra. El encuadre general sube el podio lo que tapan las tarjetas
	local FOV, tiembla = 50, 0
	local tapa = ALTO / math.max(1, pantalla.AbsoluteSize.Y)
	local function toma(x, y, z, mx, my) return { ojo = Vector3.new(x, y, z), mira = Vector3.new(mx, my, 0) } end
	local angosta = math.max(1, 1.5 / (camara.ViewportSize.X / math.max(1, camara.ViewportSize.Y)))
	local lejos = 22.5 * angosta
	-- entre el borde de arriba y las tarjetas deben caber desde la placa más baja (queda 4.25 más cerca) hasta la hormiga de en medio alzada
	local T, libre = math.tan(math.rad(FOV / 2)), 1 - 2 * tapa
	local lejosCierre = math.max(lejos, (17.3 + T * (1 + 4.25 * libre)) / (T * (1 + libre)))
	local mitad = (lejosCierre - 4.25) * T * libre - 0.5
	local general = toma(0, 8.5, lejos, 0, 6.4)
	local cierre = toma(0, mitad + 2.5, lejosCierre, 0, mitad + 2.5 - 2.5 * lejosCierre / (lejosCierre - 4.25))
	local va = general
	local ojo, mira = Vector3.new(0, 14, lejos + 5), Vector3.new(0, 5, 0)
	local confeti, colorGana = 0, if g and g > 0 then Config.COLONIAS[g].brillo else CREMA
	vuelta = RunService.RenderStepped:Connect(function(dt)
		dt = math.min(dt, 0.1)
		local t, k = os.clock(), 1 - math.exp(-dt * 4.2)
		ojo, mira = ojo:Lerp(va.ojo, k), mira:Lerp(va.mira, k)
		tiembla *= math.exp(-dt * 7)
		local mece = Vector3.new(math.sin(t * 0.5) * 0.5, math.sin(t * 0.37) * 0.25, 0)
		local brinco = Vector3.new(azar:NextNumber(-1, 1), azar:NextNumber(-1, 1), 0) * tiembla
		camara.CameraType, camara.FieldOfView = Enum.CameraType.Scriptable, FOV
		camara.CFrame = CFrame.lookAt(LUGAR * (ojo + mece + brinco), LUGAR * (mira + brinco))
		for _, s in puestos do if s.hormiga then moverHormiga(s.hormiga, t) end end
		if t < confeti and #vuelan < 70 and azar:NextNumber() < dt * 26 then
			soltar(Vector3.new(azar:NextNumber(-17, 17), 21, azar:NextNumber(-5, 5)), Vector3.new(0, -2, 0), if azar:NextNumber() < 0.55 then colorGana else DORADO, azar:NextNumber(0.25, 0.5), 5, nil)
		end
		for n = #vuelan, 1, -1 do
			local x = vuelan[n]
			if t > x.hasta then
				x.p:Destroy()
				table.remove(vuelan, n)
				continue
			end
			x.v += Vector3.new(0, if x.piso then -34 * dt else (-6 - x.v.Y) * dt, 0)
			x.pos += x.v * dt
			if x.piso and x.pos.Y < x.piso then x.pos, x.v = Vector3.new(x.pos.X, x.piso, x.pos.Z), Vector3.new(x.v.X * 0.5, -x.v.Y * 0.3, x.v.Z * 0.5) end
			x.p.CFrame = LUGAR * CFrame.new(x.pos) * CFrame.fromAxisAngle(x.eje, t * x.giro)
			if x.hasta - t < 0.4 then x.p.Transparency = 1 - (x.hasta - t) / 0.4 end
		end
	end)
	RunService.RenderStepped:Wait()
	tapar(false)
	if not esperar(0.5) then return end

	local function curva(dura, f) -- f(0 a 1). Con "Saltar" llega al final de una vez
		local t0 = os.clock()
		repeat
			local k = if salto then 1 else math.min(1, (os.clock() - t0) / dura)
			f(k)
			if k < 1 then task.wait() end
		until k >= 1 or not sigue()
		return sigue()
	end
	for _, s in puestos do
		local p, h = s.p, s.hormiga
		if not s.quien then continue end
		local grande = s == ultimo
		if not salto then va = toma(p.x * 0.82, p.alto + 3.2, if grande then 17 else 16, p.x, p.alto + 1.2) end
		-- sube el montículo tirando tierra
		if not salto then
			Sonidos.tocar(if grande then "inicio" else "desplome")
			terrones(p.x, 0.4, 8, BARRO)
		end
		if not curva(0.5, function(k)
			local q = 1 - (1 - k) ^ 3
			s.m:PivotTo(s.fin + Vector3.new(0, s.sube * (1 - q), 0))
			s.tela:PivotTo(s.telaFin + Vector3.new(0, s.cuelga * (1 - q), 0))
			s.foco.Brightness = q * 5
		end) then return end
		-- cae la hormiga, se aplasta tantito y se alza
		if h then
			if not curva(0.32, function(k) h.y, h.giro = 17 * (1 - k * k), (1 - k) * 2.4 + 0.42 * (if p.x < 0 then 1 else -1) end) then return end
			if not salto then
				tiembla = if grande then 0.55 else 0.3
				Sonidos.tocar("caida")
				terrones(p.x, p.alto + 0.3, if grande then 16 else 10, MUSGO)
			end
			if not curva(0.4, function(k)
				h.y = if k < 0.3 then -0.35 * math.sin(k / 0.3 * math.pi) else 0
				h.alza = math.clamp((k - 0.25) / 0.6, 0, 1)
				h.abre = math.clamp((k - 0.3) / 0.5, 0, 1)
			end) then return end
			h.abre = 0
			if not salto then Sonidos.tocar("morder") end
			-- luego festeja sola: baja, y cada rato se vuelve a alzar y truena las pinzas
			task.spawn(function()
				while sigue() do
					for _, e in { { 0.9, 0.35 }, { 0.35, 1 } } do
						local de, t0 = h.alza, os.clock()
						while sigue() and os.clock() - t0 < e[1] do
							local k = (os.clock() - t0) / e[1]
							h.alza = de + (e[2] - de) * k * k * (3 - 2 * k)
							h.abre = if e[2] == 1 then math.sin(k * math.pi) else 0
							task.wait()
						end
					end
					task.wait(azar:NextNumber(0.6, 1.8))
				end
			end)
		end
		-- la cifra va contando
		if not curva(if grande then 0.7 else 0.45, function(k)
			s.cifra.Text = ("%s %s"):format(tostring(math.floor(s.quien.cuanto * k + 0.5)):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", ""), if s.quien.cuanto == 1 and p.unidad == "kills" then "kill" else p.unidad)
		end) then return end
		if not salto then Sonidos.tocar("evolucionar") end
		if grande then confeti = os.clock() + 9 end
		if not esperar(p.dura - 1.5) then return end
	end
	if ultimo then
		va = general
		if not esperar(1.6) then return end
	end
	-- las tarjetas suben y la cámara acomoda el podio arriba de ellas
	saltar.Visible = false
	va = cierre
	tween(tira, 0.5, { Position = UDim2.fromScale(0, 1) }, "Back")
end

RS:GetAttributeChangedSignal("Fase"):Connect(function()
	if limpiar then limpiar() end
	if RS:GetAttribute("Fase") ~= "fin" or yo:GetAttribute("Pruebas") or not yo:GetAttribute("Colonia") then return end
	if not RS:GetAttribute("ReinaCaida") then task.wait(0.3) end -- a que lleguen la ganadora y los premios. Con la reina hay tiempo de sobra
	if RS:GetAttribute("Fase") == "fin" then funcion() end
end)
