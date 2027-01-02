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
local AnimacionesReina = require(RS:WaitForChild("AnimacionesReina"))
local CineReina = require(RS:WaitForChild("CineReina"))
local Dibujitos = require(RS:WaitForChild("Dibujitos"))
local R = RS:WaitForChild("Remotos")
local yo = Players.LocalPlayer
-- mientras se elige hormiga, los golpes de la partida se tiran: si no, se juntan y salen todos de golpe al entrar
local tirar = R:WaitForChild("Golpe").OnClientEvent:Connect(function() end)
while not yo:GetAttribute("Colonia") do yo:GetAttributeChangedSignal("Colonia"):Wait() end
tirar:Disconnect()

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
	local g = RS:GetAttribute("Ganadora") -- nil al empezar otra ronda, 0 si hay empate
	if g and RS:GetAttribute("ReinaCaida") and yo:GetAttribute("Colonia") and not yo:GetAttribute("Pruebas") then return end -- primero se ve caer a la reina; la toca Final
	if g then Sonidos.tocar(if g == yo:GetAttribute("Colonia") then "victoria" else "derrota") end
end)
-- mensajes del servidor que además suenan: principio del texto y sonido
local SUENAN = {
	{ "¡ATACAN A TU REINA!", "alerta" }, { "¡Cavan", "aviso" }, { "¡Muerdan", "inicio" }, { "+", "adn" },
	{ "¡Salida abierta", "desplome" }, { "¡ABRIERON", "desplome" }, { "¡Túnel abierto", "desplome" }, { "¡Cayó la araña", "siseo" },
	{ "El río va a crecer", "aviso" }, { "Las termitas van", "aviso" }, { "Se acerca una tormenta", "aviso" }, { "¡Últimos", "alerta" }, { "¡Mataron a la tortuga", "desplome" }, { "Van a caer", "aviso" }, -- eventos de cada mapa
	{ "¡Crece el río", "desplome" }, { "¡Salen las termitas", "siseo" }, { "¡Tormenta de arena", "desplome" }, { "¡Caen migajas", "inicio" },
}

for _, t in { "Health", "Backpack", "EmotesMenu", "PlayerList" } do -- la lista de jugadores tapaba "?", MAPA y la X de las láminas en computadora
	pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType[t], false) end)
end

local function miColor() return Config.COLONIAS[yo:GetAttribute("Colonia")].brillo end

---------------------------------------------------------------- interfaz
local Mando = require(RS:WaitForChild("Mando"))
local soloTactil = Mando.tactil() -- MouseEnabled a veces dice que sí en un celular
local TELE = if soloTactil then 1 else Mando.escala() -- en consola, lo que se lee jugando va más grande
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
-- 1240 -> "1,240"
local function miles(n) return (tostring(n):reverse():gsub("(%d%d%d)(%d)", "%1,%2"):reverse()) end

local marcador = require(RS:WaitForChild("Marcador")).crear(gui, soloTactil) -- las reinas, el reloj y tu caja de vida y ADN
-- mi reina parpadea un momento cada vez que le bajan la vida
local reinaAntes, reinaHerida = {}, 0
for c = 1, 2 do
	reinaAntes[c] = RS:GetAttribute("Reina" .. c) or 1
	RS:GetAttributeChangedSignal("Reina" .. c):Connect(function()
		local v = RS:GetAttribute("Reina" .. c) or 1
		if v < reinaAntes[c] and c == yo:GetAttribute("Colonia") then reinaHerida = os.clock() end
		reinaAntes[c] = v
	end)
end
local reloj = marcador.reloj
-- entraste antes de que empiece la partida (Config.MENU): cuánto falta para que se suelten todas
local cuenta = crear("Frame", { Name = "Cuenta", Visible = false, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.23), Size = UDim2.fromOffset(240, if soloTactil then 84 else 130) }, gui)
texto({ Text = "Empieza en", Size = UDim2.new(1, 0, 0, 24), TextSize = if soloTactil then 16 else 20 }, cuenta)
local cuentaNumero = texto({ Position = UDim2.fromOffset(0, 24), Size = UDim2.new(1, 0, 1, -24), TextSize = if soloTactil then 56 else 92, TextStrokeTransparency = 0.3 }, cuenta)

if yo:GetAttribute("Pruebas") then -- LAB: ahí no hay partida
	marcador.sinPartida()
end

local VERDE, AMARILLO, ROJO = Color3.fromRGB(85, 175, 75), Color3.fromRGB(235, 195, 54), Color3.fromRGB(215, 60, 50)
local NARANJA = Color3.fromRGB(239, 128, 40)
local function colorVida(v)
	if v >= 0.6 then return AMARILLO:Lerp(VERDE, math.clamp((v - 0.6) / 0.2, 0, 1)) end
	if v >= 0.4 then return NARANJA:Lerp(AMARILLO, (v - 0.4) / 0.2) end
	return ROJO:Lerp(NARANJA, math.clamp((v - 0.25) / 0.15, 0, 1))
end
-- la caja de abajo: tu hormiga y su vida, y abajo su ADN. En celular la acomoda acomodar()
local vidaBarra, vidaTexto, vidaFondo = marcador.vidaBarra, marcador.vidaTexto, marcador.vidaFondo
local vidaCura = crear("UIStroke", { Color = Color3.fromRGB(130, 255, 120), Thickness = 3, Transparency = 1 }, vidaFondo)
local adnBarra, adnTexto, adnFondo = marcador.adnBarra, marcador.adnTexto, marcador.adnFondo
if not soloTactil then
	marcador.estados.AnchorPoint, marcador.estados.Position, marcador.estados.Size = Vector2.new(1, 0), UDim2.fromOffset(-8, 0), UDim2.fromOffset(180, 56)
	local function acomodar() marcador.ponerCaja(gui.AbsoluteSize.X / 2, math.clamp(gui.AbsoluteSize.X * 0.28, 320, 440)) end
	acomodar()
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(acomodar)
end
-- el ADN lleva más decimales por dentro, pero en pantalla va de .25 en .25 (hacia abajo: si dice 2, ya tienes 2). De Supermajor, solo enteros.
-- La vida real baja al instante. Solo se anima la porción perdida.
-- La alerta depende de la vida restante, nunca del evento de golpe.
local actualizarBordes
do
	local capa = crear("ScreenGui", { Name = "VidaBaja", ResetOnSpawn = false, Enabled = false,
		ScreenInsets = Enum.ScreenInsets.None, DisplayOrder = -2 }, yo.PlayerGui)
	local bordes = {}
	local caida = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.3, 0.54),
		NumberSequenceKeypoint.new(0.7, 0.93), NumberSequenceKeypoint.new(1, 1),
	})
	for _, lado in { {0,0,0.2,1,0}, {0.8,0,0.2,1,180}, {0,0,1,0.24,90}, {0,0.76,1,0.24,270} } do
		local f = crear("Frame", { Position = UDim2.fromScale(lado[1], lado[2]), Size = UDim2.fromScale(lado[3], lado[4]),
			BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(183, 19, 26), BackgroundTransparency = 1 }, capa)
		crear("UIGradient", { Rotation = lado[5], Transparency = caida }, f)
		table.insert(bordes, f)
	end
	local intensidad, anterior, dueno = 0, 0, nil
	function actualizarBordes(h, vida, dt)
		if h ~= dueno or vida <= 0 or not gui.Enabled then
			dueno, intensidad, anterior = h, 0, 0
			capa.Enabled = false
			for _, f in bordes do f.BackgroundTransparency = 1 end -- Final vuelve a prender las pantallas que apagó: que esta regrese sin rojo
		end
		if not h or vida <= 0 or not gui.Enabled or (vida > 0.5 and intensidad == 0) then return end
		local peligro = math.clamp((0.5 - vida) / 0.4, 0, 1)
		local pulso = math.clamp((0.3 - vida) / 0.15, 0, 1)
		-- empieza a la mitad y entre menos vida, más roja; con muy poca, late
		local meta = if vida > 0.5 then 0 else 0.1 + 0.55 * peligro ^ 0.8 + pulso * 0.12 * (0.5 - 0.5 * math.cos(os.clock() * 5))
		intensidad += (meta - intensidad) * (1 - math.exp(-math.min(dt, 0.05) * 9))
		if meta == 0 and intensidad < 0.003 then intensidad = 0 end
		local valor = math.round(intensidad * 255)
		if valor == anterior then return end
		anterior = valor
		capa.Enabled = valor > 0
		for _, f in bordes do f.BackgroundTransparency = 1 - valor / 255 end
	end
end

local sentirVida, sentirADN
local retrocesos = setmetatable({}, { __mode = "k" })
do
	local rastro = crear("Frame", { Name = "Rastro", Size = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.fromRGB(250, 247, 233), BorderSizePixel = 0 }, vidaFondo)
	vidaBarra.ZIndex = 2
	local pulso = crear("UIScale", { Scale = 1 }, vidaFondo)
	local antes, tope, dueno, claro, ultimo, fuerza = 0, 0, nil, 0, -9, 0
	-- lo que te acaban de curar brilla en la barra, y la barra salta (el aviso lo pone LabCliente)
	local brillo = crear("Frame", { Name = "Brillo", BackgroundColor3 = Color3.fromRGB(225, 255, 205), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 3 }, vidaFondo)
	local curada, pedazo = -9, 0
	yo:GetAttributeChangedSignal("Curada"):Connect(function()
		pedazo = if os.clock() - curada < 1.4 then pedazo else 0 -- las curas seguidas suman el mismo pedazo
		curada, pedazo = os.clock(), pedazo + (tonumber((yo:GetAttribute("Curada") or ""):match("|(.+)$")) or 0)
	end)
	function sentirVida(h, vida)
		local ahora = os.clock()
		if not h or h ~= dueno or h.MaxHealth ~= tope then
			dueno, tope, antes, claro, ultimo = h, h and h.MaxHealth or 0, vida, vida, -9
		end
		local perdido = antes - vida
		if perdido > 0.0005 then
			claro = math.max(antes, rastro.Size.X.Scale)
			ultimo, fuerza = ahora, math.min(1, perdido * 6)
		end
		antes = vida
		local t = ahora - ultimo
		local resto = 1 - math.clamp((t - 0.16) / 0.28, 0, 1)
		local tramo = math.max(0, claro - vida) * resto ^ 2
		rastro.Size = UDim2.fromScale(vida + tramo, 1)
		rastro.Visible = tramo > 0.001
		vidaBarra.Size = UDim2.fromScale(vida, 1)
		local latido = if vida > 0 and vida <= 0.25 then 0.018 * math.max(0, math.sin(ahora * 5)) ^ 4 else 0
		local c = ahora - curada
		pulso.Scale = 1 + latido + 0.048 * fuerza * math.sin(math.pi * math.min(1, t / 0.22)) + 0.05 * math.sin(math.pi * math.min(1, c / 0.3))
		brillo.Visible = c < 0.8 and vida > 0
		if brillo.Visible then
			local desde = math.max(0, vida - pedazo / math.max(1, tope))
			brillo.Position, brillo.Size = UDim2.fromScale(desde, 0), UDim2.fromScale(vida - desde, 1)
			brillo.BackgroundTransparency = math.clamp((c - 0.25) / 0.55, 0, 1)
		end
	end

	local aviso = texto({ Name = "Gano", AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.fromOffset(if soloTactil then 36 else 75, 16), TextSize = 13, TextColor3 = Color3.fromRGB(235, 215, 255), TextStrokeTransparency = 0.15, Visible = false, ZIndex = 5 }, if soloTactil then adnFondo else marcador.caja)
	local borde = crear("UIStroke", { Color = Color3.fromRGB(240, 208, 255), Thickness = 2, Transparency = 1 }, adnFondo)
	local tramo = crear("Frame", { Name = "Ganancia", BackgroundColor3 = Color3.fromRGB(211, 167, 255),
		BorderSizePixel = 0, ZIndex = 2, Visible = false }, adnFondo)
	local escalaADN = crear("UIScale", { Scale = 1 }, adnFondo)
	local inicio = 0
	local previo, etapa, mostrado, suma, cuando, listo = nil, nil, 0, 0, -9, -9
	function sentirADN(adn, forma, sig, dt)
		local ahora = os.clock()
		local meta = if sig then math.min(1, adn / sig.costo) else 1
		if etapa ~= forma or not previo or adn < previo then
			mostrado, cuando, listo = meta, -9, -9
		elseif adn > previo then
			local paso = if sig then 4 else 1
			local gano = (math.floor(adn * paso) - math.floor(previo * paso)) / paso
			if gano > 0 then
				if ahora - cuando >= 0.45 then inicio = mostrado end
			suma = (if ahora - cuando < 0.45 then suma else 0) + gano
				cuando = ahora
				aviso.Text = "+" .. Config.adnTexto(suma) .. (if soloTactil then "" else " ADN") -- en celular va adentro de la barra, junto al número
			end
			if sig and previo < sig.costo and adn >= sig.costo then listo = ahora end
		end
		etapa, previo = forma, adn
		if mostrado ~= meta then
			mostrado += (meta - mostrado) * (1 - math.exp(-dt * 12))
			if math.abs(meta - mostrado) < 0.001 then mostrado = meta end
		end
		adnBarra.Size = UDim2.fromScale(mostrado, 1)
		local t = ahora - cuando
		escalaADN.Scale = 1 + 0.045 * math.sin(math.pi * math.min(1, t / 0.28))
		tramo.Visible = t < 0.56 and mostrado > inicio
		if tramo.Visible then
			tramo.Position = UDim2.fromScale(inicio, 0)
			tramo.Size = UDim2.fromScale(mostrado - inicio, 1)
			tramo.BackgroundTransparency = 0.12 + 0.88 * (t / 0.56) ^ 2
		end
		aviso.Visible = t < 1 and (not soloTactil or (sig ~= nil and adn < Config.ADN_TOPE))
		if aviso.Visible then
			aviso.Position = if soloTactil then UDim2.new(1, -38, 0.5, 0) else UDim2.new(1, 8, 1, -18 - 12 * t)
			aviso.TextTransparency = math.clamp((t - 0.65) / 0.35, 0, 1)
			aviso.TextStrokeTransparency = 0.15 + 0.85 * aviso.TextTransparency
		end
		borde.Transparency = math.min(1, (ahora - listo) / 0.55)
	end
end
-- solo sale mientras estás escondida: lo demás va dentro de la barra
local formaTexto = texto({ Position = UDim2.new(0.5, 0, 1, if soloTactil then -64 else -92 * TELE), AnchorPoint = Vector2.new(0.5, 1), Size = UDim2.fromOffset(300, 18), TextSize = 14 })
local function especieCorta()
	for _, x in Config.JUGABLES do if x.id == yo:GetAttribute("Especie") then return x.corto end end
	return nil
end
local tierraTexto = texto({ Position = UDim2.new(0.5, 162, 1, -16), AnchorPoint = Vector2.new(0, 1), Size = UDim2.fromOffset(120, 22), TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Color3.fromRGB(225, 180, 130) })
tierraTexto.Visible = Config.EXCAVAR
local botonEvo = crear("TextButton", { Name = "Evolucionar", Position = UDim2.new(0.5, 0, 1, -112 * TELE), AnchorPoint = Vector2.new(0.5, 1), Size = UDim2.fromOffset(310, 40),
	BackgroundColor3 = Color3.fromRGB(150, 95, 210), TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = 18, Visible = false, BorderSizePixel = 0 })
local brilloEvo = crear("UIStroke", { Color = Color3.fromRGB(255, 225, 130), Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, botonEvo)
Mando.icono(botonEvo, Mando.EVOLUCIONAR, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(40, 40) })
if TELE ~= 1 then crear("UIScale", { Scale = TELE }, botonEvo) end
local ayuda = texto({ Position = UDim2.new(0, 14, 1, -14), AnchorPoint = Vector2.new(0, 1), Size = UDim2.fromOffset(300, 90), TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Bottom,
	Text = (if Config.EXCAVAR then "Clic o Q: morder hacia el frente; si no hay enemigo, cavar\nR: poner tierra" else "Clic o Q: morder hacia el frente") .. "\nT: evolucionar  ·  H: ayuda\nCamina contra un muro para trepar", Font = Enum.Font.GothamMedium })
if TELE ~= 1 then crear("UIScale", { Scale = TELE }, ayuda) end
local ayudaTeclado = ayuda.Text
Mando.alCambiar(ayuda, function(si)
	ayuda.Text = if si then ("%s: morder hacia el frente  ·  %s: saltar\n%s: evolucionar  ·  Cruz arriba: ayuda\nCamina contra un muro para trepar"):format(Mando.nombre(Mando.MORDER), Mando.nombre(Mando.SALTAR), Mando.nombre(Mando.EVOLUCIONAR)) else ayudaTeclado
end)
task.delay(45, function() TweenService:Create(ayuda, TweenInfo.new(1), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play() end) -- luego queda la tarjeta de la tecla H
local avisos = marcador.avisos
if not soloTactil then avisos.Position, avisos.Size = UDim2.new(0.5, 0, 0, 72 * TELE), UDim2.fromOffset(600, 200) end


local motivo = texto({ Name = "Motivo", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(0, -8, 1, -20), Size = UDim2.fromOffset(170, 20), Text = "", TextSize = 12, Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = Color3.fromRGB(215, 190, 245), TextTransparency = 1 }, marcador.caja)
local motivoVez = 0
-- el ADN que ganas sale donde cayó lo que mataste (en la comida entregada, sobre ti); dorado cuando vale doble
local function flotarADN(cuanto, pos)
	local raiz = yo.Character and yo.Character:FindFirstChild("HumanoidRootPart")
	pos = pos or raiz and raiz.Position
	if not pos then return end
	local n = ("%.1f"):format(cuanto):gsub("%.0$", "")
	local q = crear("Part", { Name = "MasADN", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.one * 0.1, Position = pos + Vector3.new(0, 2.5, 0) }, workspace)
	local b = crear("BillboardGui", { Size = UDim2.fromOffset(200, 40), AlwaysOnTop = true, Adornee = q, SizeOffset = Vector2.new(0, 1.7) }, q) -- arriba del número de daño
	local tam = if UIS.TouchEnabled then 20 else 28
	local l = texto({ Size = UDim2.fromScale(1, 1), Text = "+" .. n .. " ADN", TextSize = tam * 1.3, TextStrokeTransparency = 0.2,
		TextColor3 = if Config.adnFinal() then Color3.fromRGB(255, 215, 90) else Color3.fromRGB(211, 167, 255) }, b)
	TweenService:Create(l, TweenInfo.new(0.18), { TextSize = tam }):Play()
	TweenService:Create(q, TweenInfo.new(1.4), { Position = q.Position + Vector3.new(0, 3.5, 0) }):Play()
	TweenService:Create(l, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 0.9), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	game.Debris:AddItem(q, 1.5)
end
R.Aviso.OnClientEvent:Connect(function(t, color, cuanto, pos)
	if cuanto then flotarADN(cuanto, pos) end
	if yo:GetAttribute("Pruebas") and not t:find("^¡Te ") then return end -- en la zona de pruebas no importa la partida
	local titulo, detalle = t:match("^(.-)\n(.+)$")
	local function suena()
		if titulo then Sonidos.tocar("cartel") end
		for _, s in SUENAN do
			if t:sub(1, #s[1]) == s[1] then Sonidos.tocar(s[2]) break end
		end
	end
	if titulo then marcador.cartel(titulo, detalle, color, suena) return end
	suena()
	if t == "¡ATACAN A TU REINA!" then return end -- sin letrero (yona, 29 dic): solo suena y parpadea la caja de tu reina
	if t:sub(1, 1) == "+" then -- de dónde salió tu ADN: chiquito, junto a su barra, uno a la vez
		motivoVez += 1
		local vez = motivoVez
		if soloTactil then return end
		motivo.Text, motivo.TextTransparency, motivo.TextStrokeTransparency = t, 0.1, 0.6
		task.wait(1.6)
		if vez == motivoVez then TweenService:Create(motivo, TweenInfo.new(0.4), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play() end
		return
	end
	-- en celular solo lo que te sirve para jugar: ni quién cayó ni quién creció, y un aviso a la vez
	if soloTactil and (t:find(" cayó ante ", 1, true) or t:find(" evolucionó a ", 1, true)) then return end
	local l = texto({ Size = UDim2.new(1, 0, 0, if soloTactil then 18 else 20), Text = t, TextColor3 = color, TextSize = if soloTactil then 14 else 15,
		TextWrapped = soloTactil, AutomaticSize = if soloTactil then Enum.AutomaticSize.Y else Enum.AutomaticSize.None }, avisos)
	local filas = {}
	for _, h in avisos:GetChildren() do if h:IsA("TextLabel") then table.insert(filas, h) end end
	if #filas > (if soloTactil then 1 else 3) then filas[1]:Destroy() end
	task.wait(3)
	TweenService:Create(l, TweenInfo.new(0.6), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	task.wait(0.6)
	l:Destroy()
end)

-- cuadrito de KILL. Va en su propia pantalla, debajo de la de morir y la de premios
do
	local kills = require(RS:WaitForChild("AvisoKill")).crear(crear("ScreenGui", { Name = "Kills", ResetOnSpawn = false, DisplayOrder = 2 }, yo:WaitForChild("PlayerGui")), soloTactil)
	R:WaitForChild("Kill").OnClientEvent:Connect(function(especie, ayuda)
		if RS:GetAttribute("Fase") ~= "fin" then kills.kill(especie, ayuda) end
	end)
	RS:GetAttributeChangedSignal("Fase"):Connect(kills.quitar)
end

-- letrero arriba de cada nido: la corona, qué te toca hacer con esa reina y de quién es
for c, col in Config.COLONIAS do
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.Transparency = true, false, false, 1
	p.Size = Vector3.one
	p.Position = Config.punto(c, Config.BOCA.i, Config.BOCA.k, 0) + Vector3.new(0, 22, 0) -- a 50 se salía por arriba de la pantalla justo al acercarte
	p.Parent = workspace
	local b = crear("BillboardGui", { Name = "LetreroNido", Size = UDim2.fromOffset(170, 86), SizeOffset = Vector2.new(0, 0.34), AlwaysOnTop = true, LightInfluence = 0, Adornee = p }, p)
	local f = crear("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1), Size = UDim2.fromOffset(170, 86), BackgroundTransparency = 1 }, b)
	local tam = crear("UIScale", {}, f)
	Dibujitos.pintar("corona", f, 3, 67, 0)
	-- el enemigo lleva placa roja y va más grande; el tuyo, sin placa y chico
	local toca = redondo(texto({ AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 33), Size = UDim2.fromOffset(104, 27), BackgroundColor3 = Color3.fromRGB(205, 38, 30), BorderSizePixel = 0 }, f), 6)
	local l = texto({ Position = UDim2.fromOffset(0, 62), Size = UDim2.new(1, 0, 0, 22), TextSize = 16, TextStrokeTransparency = 0.2 }, f)
	local function poner()
		local mia = yo:GetAttribute("Colonia") == c
		l.Text = if mia then "▼ TU NIDO" else "▼ NIDO ENEMIGO"
		l.TextColor3 = if mia then col.brillo else Color3.fromRGB(255, 110, 95)
		toca.Text, toca.TextColor3 = if mia then "DEFIENDE" else "ATACA", if mia then Color3.fromRGB(110, 230, 120) else Color3.new(1, 1, 1)
		toca.BackgroundTransparency, toca.TextSize, toca.TextStrokeTransparency = if mia then 1 else 0.1, if mia then 16 else 20, if mia then 0.3 else 0.7
		tam.Scale = if mia then 0.8 else 1
	end
	poner()
	yo:GetAttributeChangedSignal("Colonia"):Connect(poner)
end

-- marca en el lugar exacto donde el rival está cavando hacia tu despensa. Se ve a través de la tierra y se quita sola
do
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency = true, false, false, false, 1
	p.Size, p.Parent = Vector3.one, workspace
	local b = crear("BillboardGui", { Name = "MarcaCavan", Size = UDim2.fromOffset(150, 24), AlwaysOnTop = true, LightInfluence = 0, Enabled = false, Adornee = p }, p)
	texto({ Size = UDim2.fromScale(1, 1), TextColor3 = Color3.fromRGB(255, 150, 70), TextSize = 16, TextStrokeTransparency = 0.3, Text = "▼ CAVAN AQUÍ" }, b)
	local DURA = 5 -- segundos desde la última mordida
	task.spawn(function()
		while true do
			local c = yo:GetAttribute("Colonia")
			local cuando, donde = c and RS:GetAttribute("Cavan" .. c), c and RS:GetAttribute("CavanDonde" .. c)
			b.Enabled = cuando ~= nil and donde ~= nil and not yo:GetAttribute("Pruebas") and workspace:GetServerTimeNow() - cuando < DURA and RS:GetAttribute("Fase") == "jugando"
			if b.Enabled then p.Position = donde + Vector3.new(0, 7, 0) end
			task.wait(0.25)
		end
	end)
end

-- «CAVA» con mandíbulas de cubitos, enfrente del túnel que lleva a la despensa rival. Sale al acercarte y solo con la araña muerta:
-- Tierra pone "Cava1" y "Cava2" (dónde) y los quita cuando el túnel se abre
do
	local p = Instance.new("Part")
	p.Name = "AvisoCava"
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency = true, false, false, false, 1
	p.Size, p.Parent = Vector3.one, workspace
	local b = crear("BillboardGui", { Name = "AvisoCava", Size = UDim2.fromOffset(132, 36), AlwaysOnTop = true, LightInfluence = 0, Enabled = false, Adornee = p }, p)
	local CUBITO, CAFE = 3, Color3.fromRGB(42, 26, 16)
	local dibujo = { "110000011", "010010010", "010010010", "101111101", "100111001", "010010010", "011000110", "001101100" }
	for _, orilla in { true, false } do -- primero la orilla oscura, encima el dibujo
		for y, fila in dibujo do
			for x = 1, #fila do
				if fila:sub(x, x) ~= "1" then continue end
				local g = if orilla then 2 else 0
				crear("Frame", { BorderSizePixel = 0, BackgroundColor3 = if orilla then CAFE else Color3.fromRGB(255, 208, 96), ZIndex = if orilla then 1 else 2,
					Position = UDim2.fromOffset(6 + (x - 1) * CUBITO - g, 6 + (y - 1) * CUBITO - g), Size = UDim2.fromOffset(CUBITO + g * 2, CUBITO + g * 2) }, b)
			end
		end
	end
	local l = texto({ Position = UDim2.fromOffset(42, 0), Size = UDim2.new(1, -42, 1, 0), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Color3.fromRGB(255, 240, 197), TextSize = 26, TextStrokeTransparency = 1, Text = "CAVA" }, b)
	crear("UIStroke", { Color = CAFE, Thickness = 2.5 }, l)
	local CERCA = 35 -- studs de tu hormiga al aviso
	task.spawn(function()
		while true do
			local c, m = yo:GetAttribute("Colonia"), yo.Character
			local raiz = m and m:FindFirstChild("HumanoidRootPart")
			local donde = c and RS:GetAttribute("Cava" .. 3 - c)
			b.Enabled = donde ~= nil and raiz ~= nil and (raiz.Position - donde).Magnitude < CERCA and not yo:GetAttribute("Pruebas") and RS:GetAttribute("Fase") == "jugando"
			if donde then p.Position = donde end
			task.wait(0.25)
		end
	end)
end

---------------------------------------------------------------- acciones
local ultimaMordida = 0
local mordiendo = false
local peleando = false -- si el clic empezó en pelea, no cava hasta que lo sueltes
local ultimoEnemigo = 0 -- última vez que hubo un enemigo al alcance
local objetivo -- posición del enemigo marcado: el que recibiría la mordida
local destellos = {} -- [modelo] = momento del último golpe que recibió
local impulsos = {} -- [modelo] = momento de la última mordida

local function miCuerpo()
	local m = yo.Character
	local h = m and m:FindFirstChildOfClass("Humanoid")
	local r = m and m:FindFirstChild("HumanoidRootPart")
	if h and r and h.Health > 0 then return m, h, r end
	return nil
end

-- la Pastora con el pulgón en la boca no puede morder: se lo dice un solo letrero, que se queda mientras siga intentando
local pulgonAviso = texto({ Name = "PonPulgon", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, if soloTactil then 0.6 else 0.64), Size = UDim2.fromOffset(330, 24), Text = "Pon tu pulgón para atacar", TextSize = if soloTactil then 16 else 19, TextColor3 = Color3.fromRGB(190, 240, 130), TextStrokeTransparency = 0.3, Visible = false })
local pulgonHasta, pulgonDicho = 0, nil
task.spawn(function()
	while task.wait(0.1) do
		local m = miCuerpo()
		local llena = m ~= nil and m:GetAttribute("BocaLlena") == true
		if llena and pulgonDicho ~= m and RS:GetAttribute("Fase") ~= "fin" then pulgonDicho, pulgonHasta = m, os.clock() + 5 end -- la primera vez que lo trae: al nacer o al llegar a Soldado
		pulgonAviso.Visible = llena and os.clock() < pulgonHasta
	end
end)

local function morder()
	local m = miCuerpo()
	if not m then return end
	local f = Config.FORMAS[yo:GetAttribute("Forma")]
	if os.clock() - ultimaMordida < f.espera then return end
	ultimaMordida = os.clock()
	if m:GetAttribute("BocaLlena") then pulgonHasta = math.max(pulgonHasta, os.clock() + 2) else impulsos[m] = os.clock() end -- LAB: con el pulgón en la boca no se lanza a morder
	R.Morder:FireServer()
end

---------------------------------------------------------------- bloques: apuntar, quitar, poner
local mundo = workspace:WaitForChild("Mundo")
local rayoMundo = RaycastParams.new()
rayoMundo.FilterType = Enum.RaycastFilterType.Include
rayoMundo.FilterDescendantsInstances = { mundo, workspace.Terrain }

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

-- marca al enemigo que recibiría la mordida: hay que estar cerca y de frente. Apuntar es tu trabajo
-- a una rival se le rellena más su contorno naranja; este otro es para los bichos, que no traen
local marcada -- modelo de la rival al alcance
local marcaEnemigo = crear("Highlight", { FillTransparency = 1, OutlineColor = Color3.fromRGB(255, 70, 50), DepthMode = Enum.HighlightDepthMode.Occluded, Enabled = false }, gui)
local function buscarObjetivo()
	objetivo = nil
	local m, _, r = miCuerpo()
	local mejor, modelo
	if m then
		local alcance = Config.FORMAS[yo:GetAttribute("Forma")].alcance + Config.MARGEN_MORDIDA
		for _, o in CollectionService:GetTagged("Hormiga") do
			local h, raiz = o:FindFirstChildOfClass("Humanoid"), o:FindFirstChild("HumanoidRootPart")
			if o ~= m and h and raiz and h.Health > 0 and o:IsDescendantOf(workspace) and o:GetAttribute("Colonia") ~= yo:GetAttribute("Colonia") then
				local cerca = Config.puntoCercano(raiz, o:GetAttribute("Tipo"), o:GetAttribute("Escala") or 1, r.Position)
				local d = cerca - r.Position
				local dist = d.Magnitude - 1.6 * (o:GetAttribute("Escala") or 1)
				if dist < alcance and Config.deFrente(r, d, m:GetAttribute("Escala") or 1, 1.6 * (o:GetAttribute("Escala") or 1), o:GetAttribute("Tipo") == "bicho") and (dist < 9 or not o:GetAttribute("Escondida")) and not workspace:Raycast(r.Position, d, rayoMundo) then
					if not mejor or dist < mejor then mejor, objetivo, modelo = dist, cerca, o end
				end
			end
		end
	end
	marcada = if modelo and modelo:FindFirstChild("Rival") then modelo else nil
	marcaEnemigo.Adornee = if marcada then nil else modelo
	marcaEnemigo.Enabled = modelo ~= nil and not marcada and (game.Lighting:GetAttribute("Velo") or 0) <= Config.EVENTOS.arena.sinMarcas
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

local ultimoRomper = 0
R.Rompio.OnClientEvent:Connect(function(pos, color, capa)
	if (workspace.CurrentCamera.CFrame.Position - pos).Magnitude > 120 then return end
	if os.clock() - ultimoRomper > 0.18 then -- cada mordida rompe varios terrones: que suene una vez
		ultimoRomper = os.clock()
		Sonidos.tocar("romper", pos)
	end
	if capa then Sonidos.tocar("desplome", pos) end
	local ancho, grande = if capa then 16 else 4, if capa then 1.8 else 1
	for _ = 1, if capa then 24 else 8 do
		local c = crear("Part", { Size = Vector3.one * (0.6 + math.random() * 0.7) * grande, Color = color, CanCollide = false, CanQuery = false, CanTouch = false,
			Position = pos + Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * ancho }, workspace)
		c.AssemblyLinearVelocity = Vector3.new(math.random(-14, 14), math.random(10, 26), math.random(-14, 14))
		game.Debris:AddItem(c, if capa then 0.9 else 0.6)
	end
end)

UIS.TouchTapInWorld:Connect(function(p, procesado)
	if procesado then return end
	toque = p + game:GetService("GuiService"):GetGuiInset()
	toqueHasta = os.clock() + 1.6
end)

-- aguijón: E, o su botón. Curva el abdomen a la derecha y pica lo que tengas enfrente
local aguijon = { picadas = {}, lista = 0 }
function aguijon.puede() return (yo:GetAttribute("Forma") or 1) >= 2 and Config.AGUIJON.enPartida and not yo:GetAttribute("Pruebas") end -- la zona de pruebas trae sus propios botones
function aguijon.usar()
	local m = miCuerpo()
	if not m or not aguijon.puede() or os.clock() < aguijon.lista or os.clock() - ultimaMordida < Config.FORMAS[yo:GetAttribute("Forma")].espera then return end
	aguijon.lista = os.clock() + Config.AGUIJON.espera
	ultimaMordida = os.clock() + Config.AGUIJON.carga + 0.3 - Config.FORMAS[yo:GetAttribute("Forma")].espera -- mientras pica no muerde
	aguijon.picadas[m] = os.clock()
	R.Aguijon:FireServer()
end
aguijon.boton = redondo(crear("TextButton", { Name = "Aguijon", Text = "AGUIJÓN", Visible = false, AnchorPoint = Vector2.new(1, 1), Position = if soloTactil then UDim2.new(1, -194, 1, -30) else UDim2.new(1, -24, 1, -24), Size = UDim2.fromOffset(84, 84),
	BackgroundColor3 = Color3.fromRGB(120, 62, 150), BackgroundTransparency = 0.2, TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = 14 }), 99)
aguijon.boton.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then aguijon.usar() end
end)
task.spawn(function()
	while true do
		task.wait(0.1)
		local b, falta = aguijon.boton, aguijon.lista - os.clock()
		b.Visible = aguijon.puede() and miCuerpo() ~= nil
		b.Text = if falta > 0 then tostring(math.ceil(falta)) elseif soloTactil then "AGUIJÓN" else "AGUIJÓN\n[E]"
		b.BackgroundTransparency = if falta > 0 then 0.65 else 0.2
	end
end)

local function evolucionar() R.Evolucionar:FireServer() end
botonEvo.Activated:Connect(evolucionar)

-- con qué está mordiendo: clic, Q o gatillo. Soltar uno no corta la mordida si el otro sigue apretado
local muerden = {}
local function conQueMuerde(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 then return "clic" end
	return if i.KeyCode == Enum.KeyCode.Q then "Q" elseif i.KeyCode == Enum.KeyCode.ButtonR2 then "gatillo" else nil
end
UIS.InputBegan:Connect(function(i, procesado)
	if procesado or (i.UserInputType.Name:find("Gamepad") and Mando.enMenu()) then return end
	local con = conQueMuerde(i)
	if con then
		muerden[con] = true
		mordiendo = true
	elseif i.KeyCode == Enum.KeyCode.T or i.KeyCode == Enum.KeyCode.ButtonY then evolucionar()
	elseif i.KeyCode == Enum.KeyCode.E or i.KeyCode == Enum.KeyCode.ButtonL2 then aguijon.usar()
	elseif i.KeyCode == Enum.KeyCode.R or i.KeyCode == Enum.KeyCode.ButtonX then poner() end
end)
UIS.InputEnded:Connect(function(i)
	local con = conQueMuerde(i)
	if con then
		muerden[con] = nil
		mordiendo = next(muerden) ~= nil
	end
end)
UIS.GamepadDisconnected:Connect(function() -- se apagó el control con el gatillo apretado
	muerden.gatillo = nil
	mordiendo = next(muerden) ~= nil
end)

if soloTactil then
	ayuda.Visible = false
	botonEvo.TextScaled = true
	crear("UITextSizeConstraint", { MaxTextSize = 14 }, botonEvo)
	crear("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, botonEvo)
	local function boton(t, pos, tam, alBajar, alSubir)
		local b = redondo(crear("TextButton", { Text = t, Position = pos, AnchorPoint = Vector2.new(1, 1), Size = UDim2.fromOffset(tam, tam), BackgroundColor3 = Color3.fromRGB(196, 78, 46), BackgroundTransparency = 0.1, AutoButtonColor = false, TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = 14 }), 99)
		b.InputBegan:Connect(alBajar)
		if alSubir then b.InputEnded:Connect(alSubir) end
		return b
	end
	local morderBoton = boton("", UDim2.new(1, -14, 1, -14), 92, function() mordiendo = true end, function() mordiendo = false end)
	local Botones = require(RS:WaitForChild("Botones"))
	local morderCara = Botones.vestir(morderBoton, nil, nil, Mando.MORDER)
	morderCara.pon("Morder")
	Botones.saltar(yo)
	task.spawn(function() -- LAB: apagado mientras trae el pulgón en la boca, como una habilidad que no está lista
		while task.wait(0.1) do
			morderCara.lista(not (yo.Character ~= nil and yo.Character:GetAttribute("BocaLlena") == true))
		end
	end)
	local ponerBoton = if Config.EXCAVAR then boton("PONER", UDim2.new(1, -196, 1, -30), 66, poner) else nil
	-- corre: en tablet todo lo del centro va más holgado
	local function acomodar()
		local corre = if math.min(gui.AbsoluteSize.X, gui.AbsoluteSize.Y) > 500 then 80 else 0
		aguijon.boton.Position = UDim2.new(1, -214 - corre, 1, -30)
		if ponerBoton then ponerBoton.Position = UDim2.new(1, -214 - corre, 1, -30) end
		-- con la pantalla parada no caben al centro: las barras se recorren a la izquierda de MORDER
		local ancho = gui.AbsoluteSize.X
		local libre = ancho - 118 - corre - 80 - 10 -- hasta dónde pueden llegar
		local chica = math.clamp(libre - 8, 0, 190)
		local mitad = math.clamp(ancho * 0.35, chica, 420) / 2
		local centro = math.min(ancho / 2, libre - mitad)
		marcador.ponerCaja(centro, mitad * 2)
		-- tus estados: a la izquierda de la vida; si ahí no caben (pantalla parada), arriba de EVOLUCIONAR
		local lado, caben = if corre > 0 then 56 else 42, marcador.estados
		local arriba = centro - mitad < lado * 2 + 11
		caben.Size, caben.AnchorPoint = UDim2.fromOffset(lado * 2 + 3, lado), Vector2.new(if arriba then 0 else 1, if arriba then 1 else 0)
		caben.Position = if arriba then UDim2.fromOffset(0, if corre > 0 then -24 else -48) else UDim2.fromOffset(-8, if corre > 0 then 10 else 6)
		formaTexto.Position = UDim2.new(0, centro, 1, if corre > 0 then -92 else -64)
		if corre > 0 then -- tablet: arriba de la habilidad, junto al pulgar
			botonEvo.AnchorPoint, botonEvo.Position, botonEvo.Size = Vector2.new(1, 1), UDim2.new(1, -180, 1, -212), UDim2.fromOffset(230, 40)
		else -- celular: pegado arriba de la barra de ADN, en el lugar del nombre de la casta. Arriba chocaba con los avisos
			botonEvo.AnchorPoint, botonEvo.Position, botonEvo.Size = Vector2.new(0.5, 1), UDim2.new(0, centro, 1, -66), UDim2.fromOffset(math.max(mitad * 2, math.min(200, libre - 8)), 40)
		end
		-- los avisos que no caben a lo ancho bajan de renglón
		if gui.AbsoluteSize.Y < 300 then -- tan bajita que la habilidad sube hasta los avisos: se recorren a su izquierda
			avisos.Position, avisos.Size = UDim2.new(0, (ancho - 194) / 2, 0, -4), UDim2.fromOffset(math.max(160, ancho - 210), 200)
		else
			avisos.Position, avisos.Size = UDim2.new(0.5, 0, 0, if corre > 0 then 72 else -4), UDim2.fromOffset(math.clamp(ancho - 40, 160, 600), 200)
		end
	end
	acomodar()
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(acomodar)
end

---------------------------------------------------------------- golpes: número flotante y destello
-- las mordidas seguidas a la misma hormiga se suman en un solo número
local sumas = {} -- [modelo] = { gui, letra, total, espalda, vez }
local function mostrarDano(modelo, r, cantidad, mio, espalda)
	local d = sumas[modelo]
	if not d or not d.gui.Parent then
		local s = modelo:GetAttribute("Escala") or 1
		local b = crear("BillboardGui", { Name = "Dano", Size = UDim2.fromOffset(220, 44), AlwaysOnTop = true, Adornee = r, StudsOffsetWorldSpace = Vector3.new(0, 2 * s + 1, 0), SizeOffset = Vector2.new(0, 1.45) }, r) -- arriba del nombre
		d = { gui = b, letra = texto({ Size = UDim2.fromScale(1, 1), TextStrokeTransparency = 0.2 }, b), total = 0, vez = 0 }
		sumas[modelo] = d
	end
	d.total += cantidad
	d.vez += 1
	d.espalda = mio and espalda
	local l, vez = d.letra, d.vez
	l.Text = if d.espalda then d.total .. " ¡" .. d.espalda .. "!" else tostring(d.total)
	l.TextColor3 = if d.espalda then Color3.fromRGB(255, 195, 50) elseif mio then Color3.new(1, 1, 1) else Color3.fromRGB(255, 80, 70)
	local tam = if UIS.TouchEnabled then 18 else 25 -- en celular tapaban la pelea
	l.TextSize = tam * 1.25
	TweenService:Create(l, TweenInfo.new(0.18), { TextSize = tam }):Play()
	task.delay(1.2, function()
		if d.vez ~= vez then return end -- hubo otra mordida: sigue sumando
		sumas[modelo] = nil
		TweenService:Create(d.gui, TweenInfo.new(0.5), { StudsOffsetWorldSpace = d.gui.StudsOffsetWorldSpace + Vector3.new(0, 2, 0) }):Play()
		TweenService:Create(l, TweenInfo.new(0.5), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
		game.Debris:AddItem(d.gui, 0.6)
	end)
end

R.Golpe.OnClientEvent:Connect(function(modelo, cantidad, autor, desde, espalda)
	local r = modelo and modelo:FindFirstChild("HumanoidRootPart")
	if not r then return end
	local h = modelo:FindFirstChildOfClass("Humanoid")
	local fraccion = cantidad / math.max(1, h and h.MaxHealth or 100)
	local fuerza = math.min(1, fraccion * 5)
	local ahora = os.clock()
	local anterior = retrocesos[modelo]
	if espalda ~= "ESCUDO" and (not anterior or ahora - anterior.t >= 0.12) then
		if autor == yo and desde then Sonidos.tocar("golpe", nil, 0.97 - fuerza * 0.16) end
		if modelo == yo.Character then Sonidos.tocar("herida", nil, 0.64 - fuerza * 0.15) end
		retrocesos[modelo] = { t = ahora, fuerza = if desde and fraccion >= 0.03 then fuerza else 0 }
	end
	if modelo == yo.Character and desde then
		local d = Vector3.new(r.Position.X - desde.X, 0, r.Position.Z - desde.Z)
		if d.Magnitude > 0.1 then
			r.AssemblyLinearVelocity = d.Unit * Config.EMPUJE / (modelo:GetAttribute("Escala") or 1) + Vector3.new(0, 10, 0)
			r:SetAttribute("Empujada", os.clock())
		end
	end
	if autor == yo or modelo == yo.Character then mostrarDano(modelo, r, cantidad, autor == yo, espalda) end
	local contorno = modelo:FindFirstChild("Rival")
	if contorno and contorno.Enabled then
		destellos[modelo] = os.clock() -- dos Highlight en el mismo modelo se estorban: destella con el suyo
	elseif not modelo:FindFirstChild("Destello") then
		local h = crear("Highlight", { Name = "Destello", FillColor = Color3.new(1, 1, 1), FillTransparency = 0.4, OutlineTransparency = 1, DepthMode = Enum.HighlightDepthMode.Occluded }, modelo)
		game.Debris:AddItem(h, 0.1)
	end
end)

---------------------------------------------------------------- animación
local cuerpos = {} -- [modelo] = articulaciones
local Vista = require(RS:WaitForChild("Vista")) -- lo lejano que no se ve no se anima
local Bichos = require(RS:WaitForChild("Bichos")) -- cómo muere cada bicho y cómo se arrastra la gallina ciega
local rayo = RaycastParams.new()
rayo.FilterType = Enum.RaycastFilterType.Include
rayo.FilterDescendantsInstances = { mundo, workspace.Terrain }

local function leer(m)
	local d = { patas = {}, fase = math.random() * 6, giro = CFrame.identity }
	d.raiz = m:FindFirstChild("HumanoidRootPart")
	d.hum = m:FindFirstChildOfClass("Humanoid")
	for _, x in m:GetDescendants() do
		if x:IsA("Motor6D") then
			if x.Name == "Pata" then table.insert(d.patas, x)
			elseif x.Name == "Cuerpo" then d.cuerpo = x
			elseif x.Name == "Reina_Torax" then d.cuerpo = x
			elseif x.Name == "Gaster" then d.gaster = x
			elseif x.Name == "Cola" then d.cola = x
			elseif x.Name == "MandibulaI" then d.mi = x
			elseif x.Name == "MandibulaD" then d.md = x end
		end
	end
	if d.cuerpo and d.cuerpo.Name == "Reina_Torax" then d.reina = AnimacionesReina.preparar(m, m:GetAttribute("Escala") or 3) end
	local ocho = #d.patas >= 8 -- la araña o la garrapata, que es chiquita
	d.esArana = ocho and (m:GetAttribute("Escala") or 1) > 2
	d.garrapata = ocho and not d.esArana
	d.bicho = m:GetAttribute("Tipo") == "bicho"
	if d.bicho and d.cuerpo then Bichos.anillos(m, d, m:GetAttribute("Escala") or 1) end
	return if d.raiz and d.hum and d.cuerpo and (d.reina or #d.patas >= 6) then d else nil
end

-- la reina trae sus propias poses: aquí solo se le dice hace cuánto mordió, le dolió o murió
local CLAC_REINA = 0.35 -- segundo en que cierra las pinzas en su animación; se ajusta a Config.CIERRE, que es cuando entra el daño
local function moverReina(m, d, camara)
	local ahora = os.clock()
	local vida = d.hum.Health / math.max(1, d.hum.MaxHealth)
	if vida < (d.vidaAntes or vida) and ahora - (d.dolio or -99) > 0.43 then d.dolio = ahora end -- completo antes de repetirse: con muchas mordidas temblaba
	d.vidaAntes = vida
	local n = m:GetAttribute("Mordida")
	if n ~= d.mordida then
		d.mordida, impulsos[m] = n, ahora
	end
	local C = Config.CIERRE
	local t = ahora - (impulsos[m] or -99)
	if vida > 0 and t >= C and impulsos[m] and d.clac ~= impulsos[m] then
		d.clac = impulsos[m]
		if t < C + 0.2 and (d.raiz.Position - camara).Magnitude < 90 then Sonidos.tocar("morderOtra", d.raiz) end
	end
	if vida <= 0 then d.murio = d.murio or ahora end
	d.reina(ahora, vida, if t < C then t * CLAC_REINA / C else t - C + CLAC_REINA, ahora - (d.dolio or -99), if d.murio then CineReina.reloj(m) or ahora - d.murio else nil)
end

-- naranja y azul son solo para las hormigas que pelean: ni bichos, ni reinas, ni pulgones
local function llevaMarca(m)
	local tipo = m:GetAttribute("Tipo")
	return tipo ~= "bicho" and tipo ~= "reina" and not m:GetAttribute("SinMarca")
end
local function esRival(m)
	local mia, suya = yo:GetAttribute("Colonia"), m:GetAttribute("Colonia")
	return llevaMarca(m) and (mia == 1 or mia == 2) and (suya == 1 or suya == 2) and mia ~= suya
end

local function ponerVida(m, d)
	if m == yo.Character then return end
	local tipo = m:GetAttribute("Tipo")
	local enemigo = m:GetAttribute("Colonia") ~= yo:GetAttribute("Colonia")
	local marca = llevaMarca(m)
	local s = m:GetAttribute("Escala") or 1
	local b = crear("BillboardGui", { Name = "Vida", Size = if marca then UDim2.fromOffset(54, 10) else UDim2.fromOffset(if tipo == "reina" then 120 else 52, 8), Adornee = d.raiz, StudsOffsetWorldSpace = Vector3.new(0, 2 * s + 1, 0), MaxDistance = 130 }, m)
	d.vidaGui = b
	local fondo = crear("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(20, 18, 16), BorderSizePixel = 0 }, b)
	if marca then -- orilla oscura, para que el color no se pierda con el fondo
		local uno = UDim.new(0, 1)
		crear("UIPadding", { PaddingTop = uno, PaddingBottom = uno, PaddingLeft = uno, PaddingRight = uno }, fondo)
	end
	d.vida = crear("Frame", { Size = UDim2.fromScale(1, 1), BorderSizePixel = 0,
		BackgroundColor3 = if tipo == "bicho" then Color3.fromRGB(225, 205, 90) elseif marca then (if enemigo then Config.MARCAS.rival else Config.MARCAS.aliada) elseif enemigo then Color3.fromRGB(230, 75, 60) else Color3.fromRGB(95, 195, 90) }, fondo)
	-- Uno por rival y para siempre: prender y apagar es gratis; crear y borrar, no. Roblox dibuja hasta 255
	if esRival(m) then
		d.contorno = crear("Highlight", { Name = "Rival", FillColor = Config.MARCAS.rival, FillTransparency = 1, OutlineColor = Config.MARCAS.rival, OutlineTransparency = 0.5, DepthMode = Enum.HighlightDepthMode.Occluded, Enabled = false }, m)
	end
end

-- arriba de la barra. Aliada: nombre y qué hormiga es, solo personas. Rival: primero qué hormiga es, también las bots,
-- y solo las más cercanas (abajo se escogen). No atraviesa paredes
local CORTOS = {}
for _, x in Config.JUGABLES do CORTOS[x.id] = x.corto end
local LETREROS, LETRERO_CERCA = if UIS.TouchEnabled then 3 else 5, 45 -- cuántas rivales a la vez, y a cuántos studs de ti
local function ponerNombre(m, d)
	local j = Players:GetPlayerFromCharacter(m)
	if j == yo or m.Name == "Cria" or not llevaMarca(m) then return end
	local enemigo = m:GetAttribute("Colonia") ~= yo:GetAttribute("Colonia")
	if not j and not enemigo then return end
	d.persona, d.rival = j and j.DisplayName, enemigo
	d.nombreGui = crear("BillboardGui", { Name = "Nombre", Enabled = false, Size = UDim2.fromOffset(200, 34), Adornee = d.raiz, LightInfluence = 0, SizeOffset = Vector2.new(0, 0.68), MaxDistance = 110 }, m)
	d.nombreArriba = texto({ Size = UDim2.new(1, 0, 0, 18), Text = d.persona or "", TextSize = 16, TextStrokeTransparency = 0.3, TextColor3 = if enemigo then Config.MARCAS.rival:Lerp(Color3.new(1, 1, 1), 0.3) else Config.MARCAS.aliada:Lerp(Color3.new(1, 1, 1), 0.4) }, d.nombreGui)
	d.nombreForma = texto({ Position = UDim2.fromOffset(0, 18), Size = UDim2.new(1, 0, 0, 14), TextSize = 12, TextStrokeTransparency = 0.4 }, d.nombreGui)
end

-- en la zona de pruebas alguien se puede cambiar de bando: su letrero, o todos si eres tú, cambian de color
local function repintar(m, d)
	for _, n in { "Vida", "Nombre", "Rival" } do
		local g = m:FindFirstChild(n)
		if g then g:Destroy() end
	end
	d.vida, d.vidaGui, d.nombreGui, d.nombreArriba, d.nombreForma, d.contorno = nil, nil, nil, nil, nil, nil
	d.colonia = m:GetAttribute("Colonia")
	ponerVida(m, d)
end
yo:GetAttributeChangedSignal("Colonia"):Connect(function()
	for m, d in cuerpos do if m.Parent then repintar(m, d) end end
end)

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
						n.piquetes = m:GetAttribute("Aguijon")
						if d then n.vida, n.vidaGui, n.nombreGui, n.nombreForma, n.contorno, n.nombreArriba, n.persona, n.rival, n.deCerca = d.vida, d.vidaGui, d.nombreGui, d.nombreForma, d.contorno, d.nombreArriba, d.persona, d.rival, d.deCerca else ponerVida(m, n) end
						n.colonia = if d then d.colonia else m:GetAttribute("Colonia") -- la de sus letreros: si cambió, abajo se repinta
						cuerpos[m] = n
						d = n
					end
				end
				if d and d.colonia ~= m:GetAttribute("Colonia") then repintar(m, d) end
				if d and d.vidaGui then
					if not d.nombreGui then ponerNombre(m, d) end
					-- al crecer, los letreros suben con ella
					local alto = 2 * (m:GetAttribute("Escala") or 1) + 1
					d.vidaGui.StudsOffsetWorldSpace = Vector3.new(0, alto, 0)
					if d.nombreGui then
						d.nombreGui.StudsOffsetWorldSpace = Vector3.new(0, alto, 0)
						local f = Config.FORMAS[m:GetAttribute("Forma")]
						local forma, corto = if f then f.nombre else "", CORTOS[m:GetAttribute("Especie") or ""]
						if d.rival then
							d.nombreArriba.Text = corto or forma
							d.nombreForma.Text = (if corto then forma else "") .. (if d.persona then "  ·  " .. d.persona else "")
						else
							d.nombreForma.Text = forma .. (if corto then "  ·  " .. corto else "")
						end
					end
				end
			end
		end
		-- de las rivales solo se lee qué son las que tienes más cerca: con todas a la vez no se distinguía ninguna
		local mia, cerca = yo.Character and yo.Character:FindFirstChild("HumanoidRootPart"), {}
		for m, d in cuerpos do
			if not d.rival or not d.nombreGui then continue end
			d.deCerca = false
			local lejos = if mia and d.raiz.Parent and d.hum.Health > 0 and not m:GetAttribute("Escondida") then (d.raiz.Position - mia.Position).Magnitude else math.huge
			if lejos < LETRERO_CERCA then table.insert(cerca, { d = d, lejos = lejos }) end
		end
		table.sort(cerca, function(a, b) return a.lejos < b.lejos end)
		for i = 1, math.min(LETREROS, #cerca) do cerca[i].d.deCerca = true end
		for m in cuerpos do
			if not m:IsDescendantOf(workspace) then cuerpos[m] = nil impulsos[m] = nil destellos[m] = nil end
		end
		task.wait(0.25)
	end
end)

-- El cuerpo (y tu cámara) siguen la altura con suavidad, sin brincar en cada escalón.
-- Va después de la física y antes de la cámara; por eso mueve C0 y no Transform.
RunService:BindToRenderStep("Suavizar", Enum.RenderPriority.Camera.Value - 10, function(dt)
	local camara = workspace.CurrentCamera.CFrame.Position
	for m, d in cuerpos do
		if not d.reina and not d.duerme and d.raiz.Parent and d.cuerpo.Parent and (d.raiz.Position - camara).Magnitude < 180 then
			local s = m:GetAttribute("Escala") or 1
			local y = d.raiz.Position.Y
			d.y = math.clamp((d.y or y) + (y - (d.y or y)) * (1 - math.exp(-dt * 10)), y - 0.8 * s, y + 0.8 * s)
			d.c0 = d.c0 or d.cuerpo.C0
			local ajuste = Vector3.new(0, d.y - y, 0)
			d.cuerpo.C0 = CFrame.new(ajuste) * d.c0
			local golpe = retrocesos[m]
			local t = if golpe then (os.clock() - golpe.t) / 0.12 else 1
			local peso = if t < 1 then golpe.fuerza * math.sin(math.pi * t) * (1 - t) else 0
			if peso > 0 and d.hum.Health > 0 then
				d.cuerpo.C0 *= CFrame.new(0, -0.1 * s * peso, 0.14 * s * peso) * CFrame.Angles(-0.09 * peso, 0, 0)
			end
			if m == yo.Character then d.hum.CameraOffset = ajuste + Vector3.new(0, -0.085 * peso, 0) end
		else
			d.y = nil
		end
	end
end)

-- crucecitas verdes sobre quien se está curando en su nido: la tuya y las que tengas cerca, pocas y chicas
task.spawn(function()
	local VERDE_CURA = Color3.fromRGB(120, 235, 110)
	while true do
		task.wait(if UIS.TouchEnabled then 1.1 else 0.8)
		local camara = workspace.CurrentCamera.CFrame
		for m, d in cuerpos do
			if not m:GetAttribute("Curando") or not d.raiz.Parent or d.hum.Health <= 0 or (d.raiz.Position - camara.Position).Magnitude > (if m == yo.Character then 90 else 45) then continue end
			local s = m:GetAttribute("Escala") or 1
			local cf = CFrame.new(d.raiz.Position + Vector3.new((math.random() - 0.5) * 3 * s, 0.6 * s, (math.random() - 0.5) * 3 * s)) * camara.Rotation
			for _, t in { Vector3.new(0.9, 0.3, 0.25), Vector3.new(0.3, 0.9, 0.26) } do
				local q = crear("Part", { Name = "Cruz", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Material = Enum.Material.SmoothPlastic, Color = VERDE_CURA, Size = t * (0.45 + 0.15 * s), CFrame = cf }, workspace)
				TweenService:Create(q, TweenInfo.new(0.95, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { CFrame = cf + Vector3.new(0, 2.6 + s, 0), Transparency = 1 }):Play()
				game.Debris:AddItem(q, 1)
			end
		end
	end
end)

-- cada hormiga cae distinto (los bichos, en Bichos): patas arriba, de lado o desplomada
local function caer(d)
	local azar, lado = math.random(), if math.random() < 0.5 then -1 else 1
	d.murio = os.clock()
	d.caida = if azar < 0.35 then CFrame.Angles(0, 0, lado * math.pi) elseif azar < 0.75 then CFrame.Angles(0, lado * 0.4, lado * 1.75) else CFrame.Angles(0.12, lado * 0.5, lado * 0.25)
end
-- lo que pasa mientras no se anima: cuándo mordió, cuándo picó y cuándo murió. Los sonidos que se oyen de cerca siguen saliendo
local function llevarCuenta(m, d, lejos)
	local ahora = os.clock()
	if d.hum.Health <= 0 and not d.murio then caer(d) end
	local n = m:GetAttribute("Mordida")
	if n ~= d.mordida then d.mordida, impulsos[m] = n, ahora end
	local t = ahora - (impulsos[m] or 0)
	if impulsos[m] and t >= Config.CIERRE and d.clac ~= impulsos[m] then
		d.clac = impulsos[m]
		if t < Config.CIERRE + 0.2 and lejos < 90 then
			local bicho = m:GetAttribute("Tipo") == "bicho"
			Sonidos.tocar(if not bicho then "morderOtra" elseif (m:GetAttribute("Escala") or 1) > 3 then "siseo" else "alas", d.raiz)
		end
	end
	local piquetes = m:GetAttribute("Aguijon")
	if piquetes ~= d.piquetes then d.piquetes, aguijon.picadas[m] = piquetes, ahora end
	local desde = aguijon.picadas[m]
	if d.gaster and desde and d.pico ~= desde and ahora - desde >= Config.AGUIJON.carga then
		d.pico = desde
		if ahora - desde < Config.AGUIJON.carga + 0.2 and lejos < 90 and m:GetAttribute("Especie") ~= "Solenopsis" then Sonidos.tocar("aguijon", d.raiz) end
	end
end

RunService.Stepped:Connect(function(_, dt)
	local camara = workspace.CurrentCamera.CFrame.Position
	local sinMarcas = (game.Lighting:GetAttribute("Velo") or 0) > Config.EVENTOS.arena.sinMarcas
	Vista.mirar(workspace.CurrentCamera)
	for m, d in cuerpos do
		-- las que duermen (lejos y sin verse) solo llevan la cuenta de lo que les pasa: al despertar no repiten mordidas ni muertes viejas
		local antes, lejos = d.duerme, if d.raiz.Parent then (d.raiz.Position - camara).Magnitude else 0
		d.duerme = not d.reina and not d.esArana and m ~= yo.Character and d.raiz.Parent ~= nil and (lejos >= 180 or Vista.duerme(m, d.raiz, m:GetAttribute("Escala") or 1))
		if d.duerme then
			llevarCuenta(m, d, lejos)
		elseif d.reina then
			if d.raiz.Parent and (d.raiz.Position - camara).Magnitude < 180 then moverReina(m, d, camara) end
		elseif d.bicho and d.hum.Health <= 0 and d.raiz.Parent and d.cuerpo.Parent then
			if not d.murio then caer(d) end
			d.cuerpo.Transform = Bichos.morir(m, d, m:GetAttribute("Escala") or 1, os.clock() - d.murio, d.giro, lejos < 90)
		elseif d.raiz.Parent and d.cuerpo.Parent and (d.raiz.Position - camara).Magnitude < 180 then
			local s = m:GetAttribute("Escala") or 1
			local vel = d.raiz.AssemblyLinearVelocity
			local rapidez = vel.Magnitude
			local muerta = d.hum.Health <= 0
			d.fase += rapidez * dt * 0.75 / s
			local paso = math.min(1, rapidez / 6)
			for _, p in d.patas do
				local lado, i = p:GetAttribute("Lado"), p:GetAttribute("Indice")
				if lado then
					if muerta then
						p.Transform = CFrame.Angles(0, 0, lado * 0.9)
					else
						-- trípode alterno, como caminan las hormigas de verdad
						local f = d.fase + (if (i + (if lado == 1 then 1 else 0)) % 2 == 0 then math.pi else 0)
						p.Transform = CFrame.Angles(0, math.sin(f) * 0.5 * paso * lado, math.max(0, math.cos(f)) * 0.4 * paso * lado)
						if d.garrapata and i == 1 and paso < 1 then -- parada, alza las patas de adelante y tantea el aire
							local v = os.clock() * 2.2 + lado * 0.9
							p.Transform *= CFrame.Angles(0, math.sin(v) * 0.22 * (1 - paso), (0.5 + 0.18 * math.sin(v * 1.7)) * (1 - paso) * lado)
						end
					end
				end
			end
			-- pegarse a la pared al trepar, o inclinarse con el piso
			local giro = CFrame.identity
			if muerta then
				if not d.murio then caer(d) end
				giro = d.caida
			elseif vel.Y > 8 and workspace:Raycast(d.raiz.Position + Vector3.new(0, s, 0), d.raiz.CFrame.LookVector * (1.6 * s + 1.5), rayo) then -- solo en muros, no en escalones
				giro = CFrame.Angles(1.3, 0, 0)
			elseif not m:GetAttribute("Llano") then -- las termitas del evento son muchas y su camino es parejo
				local toque = workspace:Raycast(d.raiz.Position, Vector3.new(0, -5 * s, 0), rayo)
				if toque and toque.Normal.Y > 0.98 then
					-- sobre cubos el piso siempre es plano: la inclinación sale de comparar adelante y atrás
					local frente, abajo = d.raiz.CFrame.LookVector * 1.4 * s, Vector3.new(0, -4.5 * s, 0)
					local inicio = d.raiz.Position + Vector3.new(0, s, 0)
					local a, b = workspace:Raycast(inicio + frente, abajo, rayo), workspace:Raycast(inicio - frente, abajo, rayo)
					if a and b then giro = CFrame.Angles(math.clamp(math.atan((a.Position.Y - b.Position.Y) / (2.8 * s)), -0.7, 0.7), 0, 0) end
				elseif toque then
					local n = d.raiz.CFrame:VectorToObjectSpace(toque.Normal)
					local eje = Vector3.yAxis:Cross(n)
					if eje.Magnitude > 0.02 then giro = CFrame.fromAxisAngle(eje.Unit, math.min(0.8, math.acos(math.clamp(n.Y, -1, 1)))) end
				end
			end
			d.giro = if antes then giro else d.giro:Lerp(giro, 1 - math.exp(-dt * (if muerta then 9 else 6))) -- recién despierta: directo a como va
			-- mordida
			local n = m:GetAttribute("Mordida")
			if n ~= d.mordida then
				d.mordida = n
				if m ~= yo.Character then
					impulsos[m] = os.clock()
				end
			end
			-- abre, se lanza, cierra de golpe en Config.CIERRE (clac y daño) y vuelve
			local t = os.clock() - (impulsos[m] or 0)
			local abre, avance = 0.12, 0
			local C = Config.CIERRE
			if t < C * 0.7 then
				abre = 0.12 + t / (C * 0.7) * 0.78
				avance = t / C * 0.9 * s
			elseif t < C then
				abre = 0.9 - (t - C * 0.7) / (C * 0.3) * 1.05
				avance = t / C * 0.9 * s
			elseif t < C + 0.24 then
				local v = (t - C) / 0.24
				abre = -0.15 + v * 0.27
				avance = (1 - v) * 0.9 * s
			end
			if m:GetAttribute("Cargando") then avance = 0 end
			if impulsos[m] and t >= C and d.clac ~= impulsos[m] then
				d.clac = impulsos[m] -- un solo clac por mordida
				if t < C + 0.2 and (d.raiz.Position - camara).Magnitude < 90 then 
					local bicho = m:GetAttribute("Tipo") == "bicho"
					Sonidos.tocar(if m == yo.Character then "morder" elseif not bicho then "morderOtra" elseif s > 3 then "siseo" else "alas", d.raiz)
				end
			end
			-- aguijón: el abdomen se va a la derecha en curva (carga), da el latigazo hacia el frente y regresa
			local vuelta, lejos = 0, 0
			local piquetes = m:GetAttribute("Aguijon")
			if piquetes ~= d.piquetes then
				d.piquetes = piquetes
				if m ~= yo.Character or os.clock() - (aguijon.picadas[m] or 0) > 1 then aguijon.picadas[m] = os.clock() end
			end
			if d.gaster then
				local g, cola, desde = 0, 0, aguijon.picadas[m]
				local v = if desde and not muerta then os.clock() - desde else 9
				local A = Config.AGUIJON.carga
				if v < A then
					local k = math.sin(v / A * math.pi / 2)
					g, cola, vuelta, lejos = 1.0 * k, 0.7 * k, 0.3 * k, -0.3 * s * k
				elseif v < A + 0.08 then
					local k = (v - A) / 0.08
					g, cola, vuelta, lejos = 1.0 + 0.6 * k, 0.7 + 0.35 * k, 0.3 + 0.6 * k, (-0.3 + 1.5 * k) * s
				elseif v < A + 0.45 then
					local k = 1 - (v - A - 0.08) / 0.37
					k = k * k * (3 - 2 * k)
					g, cola, vuelta, lejos = 1.6 * k, 1.05 * k, 0.9 * k, 1.2 * s * k
				end
				d.gaster.Transform = CFrame.Angles(0, g, 0)
				if d.cola then d.cola.Transform = CFrame.Angles(0, cola, 0) end
				if desde and v >= A and d.pico ~= desde then
					d.pico = desde
					-- el de la hormiga de fuego suena a espada y lo toca su especie: cambia de tono según el piquete que va
					if v < A + 0.2 and m:GetAttribute("Especie") ~= "Solenopsis" and (d.raiz.Position - camara).Magnitude < 90 then Sonidos.tocar("aguijon", d.raiz) end
				end
			end
			if m:GetAttribute("Paralizada") and not muerta then vuelta += math.sin(os.clock() * 70) * 0.06 end -- tiembla
			-- al morir da un saltito y rebota un poquito
			local salto = 0
			if d.murio then
				local v = os.clock() - d.murio
				if v < 0.42 then
					salto = (1.4 + 0.9 * s) * 4 * (v / 0.42) * (1 - v / 0.42)
				elseif v < 0.62 then
					local w = (v - 0.42) / 0.2
					salto = 0.3 * s * 4 * w * (1 - w)
				end
			end
			d.cuerpo.Transform = CFrame.new(0, salto, 0) * d.giro * CFrame.new(0, 0, -avance - lejos) * CFrame.Angles(0, vuelta, 0)
			if d.anillos then d.cuerpo.Transform *= CFrame.new(Bichos.arrastrar(d, s, dt, paso)) end
			if d.mi and d.md then
				d.mi.Transform = CFrame.Angles(0, abre, 0)
				d.md.Transform = CFrame.Angles(0, -abre, 0)
			end
		end
		if d.vidaGui then d.vidaGui.Enabled = d.hum.Health > 0 and (not m:GetAttribute("Escondida") or m:GetAttribute("Colonia") == yo:GetAttribute("Colonia")) end
		if d.vidaGui and m:GetAttribute("Llano") and d.hum.Health >= d.hum.MaxHealth then d.vidaGui.Enabled = false end -- son muchas: su barra sale hasta que las muerden
		-- en la tormenta de arena nadie trae barra, nombre ni contorno: hay que reconocerse de cerca
		if d.vidaGui and sinMarcas then d.vidaGui.Enabled = false end
		if d.nombreGui then d.nombreGui.Enabled = d.vidaGui.Enabled and (not d.rival or d.deCerca == true) end
		if d.contorno then
			-- escondida en el pasto o invisible no se delata, salvo que ya la tengas al alcance
			local golpeada = os.clock() - (destellos[m] or 0) < 0.1
			d.contorno.Enabled = not m:FindFirstChild("Presa") and if sinMarcas then golpeada else m == marcada or (d.vidaGui.Enabled and (d.raiz.Position - camara).Magnitude < 180) -- el destello blanco del golpe sí se queda
			d.contorno.FillColor = if golpeada then Color3.new(1, 1, 1) else Config.MARCAS.rival
			d.contorno.FillTransparency = if golpeada then 0.4 elseif m == marcada then 0.88 else 1
			d.contorno.OutlineTransparency = if sinMarcas then 1 elseif m == marcada then 0.1 else 0.5 -- tenue; se aviva solo la que ya tienes al alcance
		end
		if d.vida and d.hum.MaxHealth > 0 then d.vida.Size = UDim2.fromScale(math.clamp(d.hum.Health / d.hum.MaxHealth, 0, 1), 1) end
	end
end)

---------------------------------------------------------------- refresco de la interfaz
local formaCamara
local nadando, orilla -- la velocidad que lleva en el río, o nil, y a qué lado la saca
local brincando = false -- en el aire por un salto normal, no por un empujón ni una habilidad
RunService.Heartbeat:Connect(function(dtCuadro)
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
	Sonidos.ambiente(dtCuadro, workspace.CurrentCamera.CFrame.Position.Y, if yoM and yoH.MoveDirection.Magnitude > 0.1 then (yoR.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude else 0, if yoM then yoM:GetAttribute("Escala") or 1 else 1)
	if yoM and yoH.MoveDirection.Magnitude > 0.1 and yoH.WalkSpeed > 0 and not yoM:GetAttribute("Rodando") then -- LAB: hecha bola no trepa muros
		local s = yoM:GetAttribute("Escala") or 1
		local sube = Config.subida(yoR, yoH.MoveDirection, s, rayoMundo)
		if sube then
			local v = yoR.AssemblyLinearVelocity
			yoR.AssemblyLinearVelocity = Vector3.new(v.X, sube, v.Z)
		elseif os.clock() - (yoR:GetAttribute("Empujada") or 0) > 0.35 then
			local v = Config.cuesta(yoR, yoH.MoveDirection, s, yoH.WalkSpeed * math.min(1, yoH.MoveDirection.Magnitude), rayoMundo)
			if v then yoR.AssemblyLinearVelocity = v end
		end
	end
	-- saltando no se avanza más rápido que caminando
	if yoM then
		local estado = yoH:GetState()
		if os.clock() - (yoR:GetAttribute("Empujada") or 0) < 0.35 or yoM:GetAttribute("Rodando") then brincando = false
		elseif estado == Enum.HumanoidStateType.Jumping then brincando = true
		elseif estado ~= Enum.HumanoidStateType.Freefall then brincando = false end
		local v = yoR.AssemblyLinearVelocity
		local llano = Vector3.new(v.X, 0, v.Z)
		if brincando and yoH.WalkSpeed > 0 and llano.Magnitude > yoH.WalkSpeed * 1.02 then
			llano = llano.Unit * yoH.WalkSpeed
			yoR.AssemblyLinearVelocity = Vector3.new(llano.X, v.Y, llano.Z)
		end
	end
	-- río crecido: flota y la corriente la lleva a la orilla que tenía más cerca al caer. Le gana a cualquier embestida
	local desde = Config.EVENTO == "rio" and RS:GetAttribute("EventoDesde")
	if desde and yoR and not nadando then orilla = Config.orillaCerca(yoR.Position) end
	local agua = if desde and yoM and yoH.Health > 0 and not yoR.Anchored and RS:GetAttribute("Fase") == "jugando"
		then Config.nadar(yoR, orilla, yoM:GetAttribute("Escala") or 1, yoH.WalkSpeed, yoH.MoveDirection, workspace:GetServerTimeNow() - desde, nadando ~= nil, rayoMundo) else nil
	if agua then
		if not nadando then yoR:SetAttribute("Nada", true) end
		nadando = (nadando or yoR.AssemblyLinearVelocity):Lerp(agua, 1 - math.exp(-6 * dtCuadro))
		Config.flotar(yoR, yoH, nadando, yoH.MoveDirection, dtCuadro)
	elseif nadando then
		nadando = nil
		if yoR then yoR:SetAttribute("Nada", nil) end
		if yoH and yoH.Health > 0 and yoH:GetState() == Enum.HumanoidStateType.Physics then yoH:ChangeState(Enum.HumanoidStateType.Freefall) end
	end
	tierraTexto.Text = "Tierra " .. (yo:GetAttribute("Tierra") or 0) .. "/" .. Config.TIERRA_MAXIMA
	local forma, adn = yo:GetAttribute("Forma") or 1, yo:GetAttribute("ADN") or 0
	local f, sig = Config.FORMAS[forma], Config.FORMAS[forma + 1]
	sentirADN(adn, forma, sig, dtCuadro)
	local corta = especieCorta()
	formaTexto.Text = if yo.Character and yo.Character:GetAttribute("Escondida") then "ESCONDIDA" else ""
	marcador.nombre(f.nombre, corta)
	marcador.doble(if Config.adnFinal() and not yo:GetAttribute("Pruebas") then Config.ADN_FINAL else nil)
	marcador.trozos(if sig then sig.costo else 1)
	formaTexto.TextColor3 = miColor()
	formaTexto.Visible = not (soloTactil and botonEvo.Visible and botonEvo.AnchorPoint.X == 0.5) -- en celular el botón va en su lugar
	if sig then
		adnTexto.Text = ("%s / %d"):format(Config.adnTexto(adn), sig.costo)
		botonEvo.Text = "EVOLUCIONAR A " .. sig.nombre:upper() .. (if soloTactil or Mando.activo() then "" else "  [T]")
	else
		adnTexto.Text = tostring(math.floor(adn))
	end
	if adn >= Config.ADN_TOPE then adnTexto.Text = Config.ADN_TOPE .. " LLENO" end
	local _, h = miCuerpo()
	botonEvo.Visible = sig ~= nil and adn >= sig.costo and h ~= nil and not (soloTactil and yo:GetAttribute("Pruebas")) -- LAB: en celular quedaba encimado con la habilidad; ahí la forma se cambia en el panel
	if botonEvo.Visible then brilloEvo.Transparency = 0.45 + 0.45 * math.sin(os.clock() * 5) end -- moverlo escondido redibujaba toda la interfaz
	local vida = if h then math.clamp(h.Health / h.MaxHealth, 0, 1) else 0
	sentirVida(h, vida)
	-- al terminar la partida se apagan: si no, quien ganaba con poca vida se quedaba con la pantalla roja en los premios
	actualizarBordes(if RS:GetAttribute("Fase") == "fin" then nil else h, vida, dtCuadro)
	vidaBarra.BackgroundColor3 = colorVida(vida)
	vidaTexto.TextColor3 = colorVida(vida):Lerp(Color3.new(1, 1, 1), 0.45)
	local cura = yo.Character and yo.Character:GetAttribute("Curando")
	vidaCura.Transparency = if cura then 0.35 + 0.35 * math.sin(os.clock() * 6) else 1
	vidaTexto.Text = if h then (if cura then "+  %d / %d" else "%d / %d"):format(math.ceil(h.Health), h.MaxHealth) elseif RS:GetAttribute("Siguiente") then "Empieza en "..RS:GetAttribute("Siguiente") else "Sin vida"
	local ataque = os.clock() - reinaHerida
	for c = 1, 2 do
		local v, mia = RS:GetAttribute("Reina" .. c) or 1, yo:GetAttribute("Colonia") == c
		marcador.reina(if mia then 1 else 2, c, v, Config.COLONIAS[c].brillo, miles(math.ceil(v * Config.VIDA_REINA - 0.01)), miles(Config.VIDA_REINA),
			if mia and ataque < 2 then 0.5 - 0.5 * math.sin(os.clock() * 14) else nil)
	end
	local empieza = RS:GetAttribute("Empieza")
	cuenta.Visible = empieza ~= nil and not yo:GetAttribute("Pruebas")
	if empieza then cuentaNumero.Text = tostring(math.clamp(math.ceil(empieza - workspace:GetServerTimeNow()), 0, Config.MENU)) end
	local t = RS:GetAttribute("Tiempo") or 0
	reloj.Text = if RS:GetAttribute("Fase") == "fin" then "FIN" else ("%d:%02d"):format(t // 60, t % 60)
	reloj.TextColor3 = if t <= Config.REINA_FINAL.segundos and RS:GetAttribute("Fase") ~= "fin" then Color3.fromRGB(255, 150, 150) else Color3.new(1, 1, 1) -- las reinas ya reciben más daño
	if formaCamara ~= forma then
		formaCamara = forma
		yo.CameraMaxZoomDistance = 30 + forma * 8
		yo.CameraMinZoomDistance = 9 + forma * 4
	end
end)

if not yo:GetAttribute("Pruebas") then require(RS:WaitForChild("Tutorial")).iniciar(yo, gui) end
