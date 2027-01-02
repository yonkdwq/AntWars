-- LocalScript en StarterPlayerScripts. Pantalla de inicio: tu hormiga parada en el mapa, los cuatro grupos para cambiarla, tu equipo,
-- Invitar amigos y JUGAR. También es el menú entre partidas (Config.MENU): con ColoniaAntes ya marca tu equipo y tu hormiga, y JUGAR
-- dice cuánto falta. Solo pide: el servidor decide a qué equipo entras (con la misma cuenta que Equipos.lua) y pone el atributo
-- Colonia, y con eso arranca Cliente. A la izquierda queda lugar para Enciclopedia y Tienda, que todavía no existen.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local GuiService = game:GetService("GuiService")
local Config = require(RS:WaitForChild("Config"))
local Equipos = require(RS:WaitForChild("Equipos"))
local Bloques = require(RS:WaitForChild("Bloques"))
local Dibujitos = require(RS:WaitForChild("Dibujitos"))
local ElegirHormiga = require(RS:WaitForChild("ElegirHormiga"))
local Amigos = require(RS:WaitForChild("Amigos"))
local Mando = require(RS:WaitForChild("Mando"))
local yo = Players.LocalPlayer
if yo:GetAttribute("Colonia") then return end
local Remotos = RS:WaitForChild("Remotos")
local Elegir, Grupo = Remotos:WaitForChild("Elegir"), Remotos:WaitForChild("Grupo")
if yo:GetAttribute("Colonia") then return end

local crear, letra, bloque, COLOR = Bloques.crear, Bloques.letra, Bloques.bloque, Bloques.COLOR
local GRIS = { Color3.fromRGB(110, 100, 90), Color3.fromRGB(66, 59, 52) }
local EQUIPOS = { { c = 2, nombre = "Azul" }, { c = 1, nombre = "Rojo" } } -- en el orden en que salen
local camara = workspace.CurrentCamera
local gui = Bloques.pantalla("Equipo", 10)

---------------------------------------------------------------- lo que llevas escogido
local antes = yo:GetAttribute("ColoniaAntes") -- tu equipo de la partida pasada, si vienes de una
local quiero -- el equipo que tocaste. Si ya no cabes ahí, entras al otro
local colonia = Equipos.entra(yo)
local elegida, tocada = antes and yo:GetAttribute("Especie") or "Solenopsis", false -- la que traías, o la de Fuego, la más fácil para empezar
local abierto = nil -- grupo desplegado. En computadora se abren los cuatro a la vez
local esperando, intento = false, 0
local reclamo, reclamoHasta = "", 0 -- por qué no se pudo cambiar de equipo
local function revisarHormiga() -- si ya hay 3 de la que sale sola, otra con lugar. La que tú tocaste no se cambia sin avisarte
	if tocada or not ElegirHormiga.llena(colonia, elegida) then return end
	for _, x in Config.JUGABLES do if not ElegirHormiga.llena(colonia, x.id) then elegida = x.id return end end
end
revisarHormiga()
-- segundos que faltan para que empiece la partida, o nil si ya empezó
local function falta()
	local cuando = RS:GetAttribute("Empieza")
	return cuando and math.ceil(math.clamp(cuando - workspace:GetServerTimeNow(), 0, Config.MENU)) -- primero el tope: redondear -0.3 daba "-0"
end

---------------------------------------------------------------- la que escogiste, parada en el mapa de verdad
local figura, parada, centro
local lugar = 0.5 -- en qué parte de lo ancho de la pantalla va la hormiga (0 a 1)
local function parar(id)
	if figura then figura:Destroy() end
	figura, parada = nil, id
	local figuras = RS:FindFirstChild("Figuras")
	local f = figuras and figuras:FindFirstChild(id)
	if not f or not centro then return end
	figura = f:Clone()
	figura.Parent = workspace
end

-- el nombre del juego, hecho de cuadritos como todo lo demás. Cada letra mide 5 x 7
local LETRAS = {
	A = ".###.,#...#,#...#,#####,#...#,#...#,#...#", N = "#...#,##..#,##..#,#.#.#,#..##,#..##,#...#", T = "#####,..#..,..#..,..#..,..#..,..#..,..#..",
	W = "#...#,#...#,#...#,#.#.#,#.#.#,##.##,#...#", R = "####.,#...#,#...#,####.,#.#..,#..#.,#...#", S = ".####,#....,#....,.###.,....#,....#,####.",
}
local function logo(padre, x0, y0, cubo)
	local marco = crear("Frame", { Name = "Logo", BackgroundTransparency = 1, Position = UDim2.fromOffset(x0, y0), Size = UDim2.fromOffset(cubo * 46, cubo * 8) }, padre)
	local x = 0
	for l in ("ANT WARS"):gmatch(".") do
		if l == " " then x += 3 continue end
		for y, fila in LETRAS[l]:split(",") do
			for desde, tramo in fila:gmatch("()(#+)") do
				local pos, tam = UDim2.fromOffset((x + desde - 1) * cubo, (y - 1) * cubo), UDim2.fromOffset(#tramo * cubo, cubo)
				crear("Frame", { BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(58, 34, 22), Position = pos + UDim2.fromOffset(cubo * 0.6, cubo * 0.6), Size = tam }, marco)
				crear("Frame", { BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(255, 214, 120):Lerp(Color3.fromRGB(222, 110, 48), (y - 1) / 6), Position = pos, Size = tam, ZIndex = 2 }, marco)
			end
		end
		x += 6
	end
end

---------------------------------------------------------------- la pantalla
-- medidas del diseño: celular de 844 x 390 (750 x 311 sin los bordes que aparta Roblox) y computadora de 1280 x 720 (1280 x 662).
-- En otras pantallas todo crece o se encoge junto (e), pegado a sus esquinas
local raiz, pintar
local apagado = { Bloques.apagar(COLOR[1]), Bloques.apagar(COLOR[2]) }
local function armar()
	if raiz then raiz:Destroy() end
	local vista, W, H = camara.ViewportSize, gui.AbsoluteSize.X, gui.AbsoluteSize.Y
	local barra = math.max(GuiService.TopbarInset.Height, GuiService:GetGuiInset().Y) -- lo que mide arriba la franja de los botones de Roblox
	local celular = H < 500
	-- donde Roblox no aparta nada a los lados o abajo, que no quede pegado a la orilla
	local alado, abajo = math.max(0, 12 - (vista.X - W) / 2), if celular then math.max(0, 8 - (vista.Y - H - barra)) else 0
	W -= 2 * alado
	H -= abajo
	local e = if celular then math.clamp(math.min(W / 750, H / 311), 0.65, 1.4) else math.clamp(math.min(W / 1280, H / 662), 0.6, 1.8)
	local function px(n) return math.round(n * e) end
	local function pt(n) return math.max(10, px(n)) end -- letras: en la pantalla más chica, que todavía se lean
	local function caja(x, y, w, h) return UDim2.fromOffset(px(w), px(h)), UDim2.new(if x < 0 then 1 else 0, px(x), if y < 0 then 1 else 0, px(y)) end
	raiz = crear("Frame", { Name = "Todo", BackgroundTransparency = 1, Position = UDim2.fromOffset(alado, 0), Size = UDim2.new(1, -2 * alado, 1, -abajo) }, gui)
	local P, CANTO = if celular then px(4) else px(5), if celular then px(5) else px(8)

	-- tocar el mapa cierra lo desplegado
	local atras = crear("TextButton", { Name = "Atras", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Selectable = false, Size = UDim2.fromScale(1, 1), ZIndex = 0 }, raiz)

	local nombre = letra(raiz, { Name = "Nombre", AnchorPoint = Vector2.new(0.5, 0), Font = Enum.Font.GothamBlack, TextColor3 = Bloques.DORADO, TextSize = pt(if celular then 34 else 60), Size = UDim2.fromOffset(px(if celular then 400 else 560), px(if celular then 42 else 74)) }, px(2))
	local frase = letra(raiz, { Name = "Frase", AnchorPoint = Vector2.new(0.5, 0), TextSize = pt(if celular then 15 else 23), Size = UDim2.fromOffset(px(if celular then 340 else 520), px(if celular then 20 else 30)) }, 1)

	-- los cuatro grupos, a la derecha. En celular cada uno abre sus tarjetas en dos columnas; en computadora uno abre los cuatro
	local grupos, listas = {}, {}
	local altoPanel = if celular then math.min(px(234), H - px(72) + px(6) - px(8)) else 0 -- hasta donde empieza JUGAR
	local function abrir(n)
		if listas[n] then return end
		local g = Config.GRUPOS[n]
		local function tocar(id)
			if ElegirHormiga.llena(colonia, id) then return end
			elegida, tocada = id, true
			pintar()
		end
		local tam, pos = caja(-384, -6, 230, 0)
		if celular then tam, pos = UDim2.fromOffset(px(230), altoPanel), UDim2.new(1, -px(384), 0, -px(6)) else tam, pos = UDim2.fromOffset(px(486), px(116)), UDim2.new(1, -px(670), 0, px(12 + (n - 1) * 125)) end
		local panel = crear("Frame", { Name = "Panel" .. n, BackgroundTransparency = 1, Active = true, Position = pos, Size = tam, ZIndex = 3 }, raiz)
		Bloques.fondo(panel, px(3), Color3.fromRGB(34, 27, 22), 0.14)
		local lista
		if celular then
			lista = ElegirHormiga.lista(panel, { Position = UDim2.fromOffset(px(6), px(6)), Size = UDim2.new(1, -px(8), 1, -px(12)) }, g, { e = e, columnas = 2, ancho = px(106), alto = (altoPanel - px(12) - math.round(6 * e)) // 2, letra = pt(14), alTocar = tocar })
		else
			lista = ElegirHormiga.lista(panel, { Position = UDim2.fromOffset(px(6), px(6)), Size = UDim2.new(1, -px(12), 1, -px(8)) }, g, { e = e, ancho = (px(486) - px(12) - 3 * math.round(6 * e)) // 4, alto = math.min(px(104), px(116) - px(8)), letra = pt(15), alTocar = tocar })
		end
		listas[n] = { panel = panel, lista = lista }
	end
	for n, g in Config.GRUPOS do
		local b
		local function tocar()
			abierto = if celular then (if abierto == n then nil else n) else (if abierto then nil else n)
			pintar()
		end
		if celular then
			local paso = math.min(px(57), (H - px(72) - px(4) + px(6)) // #Config.GRUPOS)
			b = bloque(raiz, { Name = g.nombre, Position = UDim2.new(1, -px(146), 0, -px(6) + (n - 1) * paso), Size = UDim2.fromOffset(px(146), paso - px(6)), ZIndex = 4 }, { p = P, canto = CANTO, alTocar = tocar })
			Dibujitos.pintar(g.dibujo, crear("Frame", { Name = "Dibujo", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, px(10), 0.5, 0), Size = UDim2.fromOffset(px(28), px(28)), ZIndex = 2 }, b.cara))
			b.letra = letra(b.cara, { Text = g.nombre, Position = UDim2.fromOffset(px(46), 0), Size = UDim2.new(1, -px(50), 1, 0), TextSize = pt(15), TextXAlignment = Enum.TextXAlignment.Left })
		else
			b = bloque(raiz, { Name = g.nombre, Position = UDim2.new(1, -px(180), 0, px(12 + (n - 1) * 125)), Size = UDim2.fromOffset(px(150), px(116)), ZIndex = 4 }, { p = P, canto = CANTO, alTocar = tocar })
			Dibujitos.pintar(g.dibujo, crear("Frame", { Name = "Dibujo", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, px(20)), Size = UDim2.fromOffset(px(44), px(44)), ZIndex = 2 }, b.cara))
			b.letra = letra(b.cara, { Text = g.nombre, Position = UDim2.fromOffset(0, px(69)), Size = UDim2.new(1, 0, 0, px(24)), TextSize = pt(18) })
		end
		grupos[n] = b
	end
	atras.Activated:Connect(function() if abierto then abierto = nil pintar() end end)

	-- abajo a la izquierda: equipo e invitar
	local x0, ancho, alto, f = 3, 80, 46, 11.5
	local y0 = -48
	if not celular then x0, ancho, alto, f, y0 = 36, 118, 64, 16, -94 end
	local altoPlaca = f * 1.25 * 1.9
	local placa = crear("Frame", { Name = "CambiarDeEquipo", BackgroundTransparency = 1 }, raiz)
	placa.Size, placa.Position = caja(x0, y0 - 7 - altoPlaca, 2 * ancho + 9, altoPlaca)
	Bloques.fondo(placa, P, Color3.fromHex("221B16"), 0.12)
	local dice = Bloques.quepa(letra(placa, { Position = UDim2.fromScale(0.07, 0.14), Size = UDim2.fromScale(0.86, 0.72), TextSize = pt(f * 1.25) }))
	local botones = {}
	for n, q in EQUIPOS do
		local tam, pos = caja(x0 + (n - 1) * (ancho + 9), y0, ancho, alto)
		local b = bloque(raiz, { Name = q.nombre, Size = tam, Position = pos }, { p = P, canto = px(4), color = COLOR[q.c], grueso = math.max(2, px(2)), alTocar = function()
			if esperando or colonia == q.c then return end
			local g = Equipos.grupo(yo)
			if Equipos.cerrado(yo) then reclamo = "Tu grupo ya entró a jugar"
			elseif g[1] ~= yo then reclamo = "Escoge " .. Bloques.corto(g[1].DisplayName)
			elseif not Equipos.cabe(yo, q.c) then reclamo = "Ese ya tiene más gente"
			else
				reclamo = ""
				if #g > 1 then Grupo:FireServer("equipo", q.c) else quiero = q.c end
			end
			reclamoHasta = if reclamo == "" then 0 else os.clock() + 2.5
			pintar()
		end })
		letra(b.cara, { Text = q.nombre, Position = UDim2.fromScale(0, 0.13), Size = UDim2.fromScale(1, 0.44), TextSize = pt(f * 1.3) })
		b.cuenta = Bloques.quepa(letra(b.cara, { Position = UDim2.fromScale(0.05, 0.52), Size = UDim2.fromScale(0.9, 0.36), TextSize = pt(f * 0.92) }))
		botones[q.c] = b
	end
	local tamInvitar, posInvitar = caja(x0 + 2 * (ancho + 9) + 6, y0, ancho, alto)
	local tarjeta = { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, px(x0 + 3 * ancho + 36), 1, px(y0 + alto)) } -- a un lado de Invitar
	local amigos = Amigos.poner(raiz, if celular then e else e * 1.3, { boton = { Size = tamInvitar, Position = posInvitar }, letra = pt(f), p = P, canto = px(4), tarjeta = tarjeta })

	-- JUGAR
	local tamJugar, posJugar = caja(-190, -72, 190, 70)
	if not celular then tamJugar, posJugar = caja(-300, -128, 270, 98) end
	local jugar = bloque(raiz, { Name = "Jugar", Size = tamJugar, Position = posJugar, ZIndex = 4 }, { p = P, canto = px(6), color = COLOR.verde, alTocar = function()
		if esperando or ElegirHormiga.llena(colonia, elegida) then return end
		esperando = true
		intento += 1
		local este = intento
		pintar()
		Elegir:FireServer(colonia, elegida)
		task.wait(5) -- el servidor contesta siempre; esto es por si se perdió en el camino
		if este == intento and gui.Parent then esperando = false pintar() end
	end })
	local letrero = letra(jugar.cara, { Name = "Letrero", Font = Enum.Font.GothamBlack, TextColor3 = Color3.new(1, 1, 1) })
	local debajo = letra(jugar.cara, { Name = "Debajo", TextColor3 = Color3.new(1, 1, 1) })

	-- zona de pruebas: el servidor decide a quién deja entrar (Config.PRUEBAS.paraTodos)
	local pruebas
	if not celular then logo(raiz, px(30), px(16), px(6)) end

	function pintar()
		if not raiz.Parent then return end
		local g = Equipos.grupo(yo)
		local cerrado = Equipos.cerrado(yo)
		colonia = Equipos.entra(yo, quiero)
		if not esperando then revisarHormiga() end
		local x, llena = ElegirHormiga.datos(elegida), ElegirHormiga.llena(colonia, elegida)
		if parada ~= elegida then parar(elegida) end

		-- nombre y frase, arriba de la hormiga: al centro del lugar que queda libre
		local cx = if celular then (if abierto then (W - px(384)) * 0.62 else W * 0.457) else (if abierto then (W - px(670)) * 0.5 else W * 0.469)
		local y = if celular then -36 else (if abierto then 92 else 12)
		nombre.Text, frase.Text = x.corto:upper(), x.frase
		local yPx = px(y)
		if celular and (cx + alado - nombre.TextBounds.X / 2 < GuiService.TopbarInset.Min.X + 6 or barra < px(38)) then yPx = 0 end -- que no se encime con los botones de Roblox
		nombre.Position, frase.Position = UDim2.fromOffset(cx, yPx), UDim2.fromOffset(cx, yPx + px(if celular then 40 else 70))
		lugar = ((vista.X - gui.AbsoluteSize.X) / 2 + alado + cx) / math.max(1, vista.X)

		for n, b in grupos do
			local si = celular and abierto == n
			b.color(if si then COLOR.dorado else COLOR.oscuro)
			b.letra.TextColor3 = if si then Bloques.TINTA else Bloques.CREMA
			local ver = if celular then si else abierto ~= nil
			if ver then abrir(n) end
			if listas[n] then
				listas[n].panel.Visible = ver
				if ver then listas[n].lista.pintar(elegida, colonia) end
			end
		end

		-- las demás, más tú y tu grupo en el que tienen marcado
		local n = Equipos.gente(yo)
		for _, j in g do n[j:GetAttribute("Colonia") or colonia] += 1 end
		for c, b in botones do
			b.color(if c == colonia then COLOR[c] else apagado[c])
			b.linea(c == colonia)
			b.cuenta.Text = if n[c] == 1 then "1 persona" else n[c] .. " personas"
		end
		dice.Text = if os.clock() < reclamoHasta then reclamo elseif cerrado then "Equipo de tu grupo" elseif g[1] ~= yo then "Escoge " .. Bloques.corto(g[1].DisplayName) else "Cambiar de equipo"

		local quedan = falta()
		local grande = if esperando then "ENTRANDO…" elseif llena then "ESCOGE OTRA" else "JUGAR"
		local chico = if esperando then "" elseif llena then "Ya hay 3 de esa" elseif quedan then "Empieza en " .. quedan else ""
		letrero.Text, debajo.Text = grande, chico
		letrero.TextSize = pt((if celular then 27 else 38) * (if grande == "JUGAR" then 1 else 0.72))
		letrero.Position, letrero.Size = UDim2.fromScale(0, if chico == "" then 0 else 0.12), UDim2.fromScale(1, if chico == "" then 1 else 0.5)
		debajo.Position, debajo.Size, debajo.TextSize = UDim2.fromScale(0, 0.6), UDim2.fromScale(1, 0.24), pt(if celular then 12.5 else 17.5)
		jugar.color(if llena or esperando then GRIS else COLOR.verde)

		if not pruebas and yo:GetAttribute("PuedeProbar") then -- en Roblox el permiso llega después que esta pantalla
			local tam, pos = caja(3, 40, 132, 34)
			if not celular then tam, pos = caja(36, 236, 180, 46) end
			pruebas = bloque(raiz, { Name = "Pruebas", Size = tam, Position = pos }, { p = px(3), canto = px(4), alTocar = function() Elegir:FireServer(1, true) end })
			letra(pruebas.cara, { Text = "Zona de pruebas", Size = UDim2.fromScale(1, 1), TextSize = pt(if celular then 13 else 16) })
		end
		amigos.pintar()
	end
	pintar()
end
armar()
-- con control empieza marcado JUGAR, y B cierra las hormigas. El botón MAPA está en otra pantalla, pero también se llega a él
Mando.menu({ gui = gui, orden = 10, abierto = function() return gui.Enabled end, primero = function() return raiz:FindFirstChild("Jugar") end,
	tambien = function(o) return o.Name == "Mapa" end, atras = function() if abierto then abierto = nil pintar() end end })
-- si cambia el tamaño (se acomodó la pantalla, o se estiró la ventana) se arma otra vez, cuando deja de moverse
local cambios = 0
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
	cambios += 1
	local este = cambios
	task.wait(0.15)
	if este == cambios and gui.Parent then
		Mando.otraVez() -- si se borra el botón marcado, Roblox marca otro (MAPA)
		armar()
	end
end)
Elegir.OnClientEvent:Connect(function() -- no se pudo: alguien tomó el último lugar de esa hormiga
	esperando, tocada = false, true
	intento += 1
	if gui.Parent then pintar() end
end)

---------------------------------------------------------------- el lugar: sobre el camino, viendo hacia el centro del mapa
local medio = (Config.ANCHO - 1) / 2
local atras, adelante = Config.punto(1, medio - 8, medio - 8, 0), Config.punto(1, medio, medio, 0)
local hacia = ((adelante - atras) * Vector3.new(1, 0, 1)).Unit
local derecha = hacia:Cross(Vector3.yAxis).Unit
local LEJOS, ANGULO = 13, 55 -- studs atrás de la hormiga, y campo de visión
local rayo = RaycastParams.new()
rayo.FilterType = Enum.RaycastFilterType.Include
local quitarMusica = require(RS:WaitForChild("Sonidos")).menu()

-- si entras a media partida, quienes pasen peleando atravesarían a la tuya y a la cámara: de cerca no se ven, solo en esta pantalla
local ocultas = {}
local function ocultar(c)
	local ya = {}
	for _, m in if c then CollectionService:GetTagged("Hormiga") else {} do
		if m ~= figura and m:IsA("Model") and m:IsDescendantOf(workspace) and ((m:GetPivot().Position - c + hacia * LEJOS / 2) * Vector3.new(1, 0.4, 1)).Magnitude < 20 then ya[m] = true end
	end
	for m in ocultas do if not ya[m] then for _, p in m:GetDescendants() do if p:IsA("BasePart") then p.LocalTransparencyModifier = 0 end end end end
	for m in ya do for _, p in m:GetDescendants() do if p:IsA("BasePart") then p.LocalTransparencyModifier = 1 end end end
	ocultas = ya
end

local repinta, giro, recorre = 0, 2.5, nil
local vuelta = RunService.RenderStepped:Connect(function(dt)
	if not centro then
		local mundo = workspace:FindFirstChild("Mundo")
		if mundo then
			rayo.FilterDescendantsInstances = { mundo, workspace.Terrain }
			local t = workspace:Raycast(atras + Vector3.new(0, 80, 0), Vector3.new(0, -120, 0), rayo)
			if t then centro = t.Position end
		end
	elseif not figura then parar(elegida) end
	local c = centro or atras
	giro += dt * 0.35
	-- la cámara se recorre de lado para que la hormiga quede en "lugar" y no debajo de las tarjetas
	local v = camara.ViewportSize
	local debe = (0.5 - lugar) * 2 * LEJOS * math.tan(math.rad(ANGULO / 2)) * v.X / math.max(1, v.Y)
	recorre = if recorre then recorre + (debe - recorre) * math.min(1, dt * 9) else debe
	camara.CameraType = Enum.CameraType.Scriptable
	camara.FieldOfView = ANGULO
	camara.CFrame = CFrame.lookAt(c - hacia * LEJOS + Vector3.new(0, 6.5, 0), c + Vector3.new(0, 2.2, 0)) + derecha * recorre
	if figura then figura:PivotTo(CFrame.new(c + Vector3.new(0, 1.5, 0)) * CFrame.Angles(0, giro, 0)) end
	if os.clock() > repinta then repinta = os.clock() + 0.25 pintar() ocultar(c) end
end)
-- quien entra por primera vez ve antes las láminas. El aviso del servidor puede llegar después que esta pantalla.
-- En Studio, donde no se guarda nada, se ven con la casilla VerTutorial de ReplicatedStorage.ElegirMapa
local cerrarLaminas
local function primeraVez()
	if cerrarLaminas or esperando or antes or yo:GetAttribute("Colonia") then return end
	local casillas = RunService:IsStudio() and RS:FindFirstChild("ElegirMapa")
	if not yo:GetAttribute("PrimeraVez") and not (casillas and casillas:GetAttribute("VerTutorial")) then return end
	gui.Enabled = false
	cerrarLaminas = require(RS:WaitForChild("Laminas")).mostrar(function() gui.Enabled = true end)
end
yo:GetAttributeChangedSignal("PrimeraVez"):Connect(primeraVez)
task.spawn(primeraVez)
while not yo:GetAttribute("Colonia") do yo:GetAttributeChangedSignal("Colonia"):Wait() end
if cerrarLaminas then cerrarLaminas() end
vuelta:Disconnect()
quitarMusica()
if figura then figura:Destroy() end
ocultar(nil)
camara.FieldOfView = 70
camara.CameraType = Enum.CameraType.Custom
gui:Destroy()
-- al renacer, Roblox pone la cámara detrás de tu hormiga; recién salida de esta pantalla no lo hace, y se quedaba viendo hacia donde
-- veía aquí: en el nido Azul, de espaldas a la pared
local cuerpo = yo.Character or yo.CharacterAdded:Wait()
local raizMia = cuerpo:WaitForChild("HumanoidRootPart", 10)
if raizMia then
	local p = camara.CFrame.Position
	camara.CFrame = CFrame.lookAt(p, p + (raizMia.CFrame * CFrame.Angles(math.rad(-15), 0, 0)).LookVector)
end
