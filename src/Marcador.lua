-- ModuleScript en ReplicatedStorage. Lo que se lee mientras juegas: arriba las dos reinas, el reloj y el aviso de ataque; abajo tu caja de vida y ADN.
-- Solo es la cara y dónde va cada cosa: los números los pone Cliente.
local RS = game:GetService("ReplicatedStorage")
local GuiService = game:GetService("GuiService")
local Dibujitos = require(RS:WaitForChild("Dibujitos"))

local TIERRA, HUECO = Color3.fromRGB(34, 27, 22), Color3.fromRGB(74, 62, 54)
local CREMA, LILA = Color3.fromRGB(245, 236, 218), Color3.fromRGB(211, 167, 255)

local Marcador = {}

local function crear(clase, props, padre)
	local o = Instance.new(clase)
	for k, v in props do o[k] = v end
	o.Parent = padre
	return o
end
-- fondo de cubitos para un cuadro o botón: esquinas en escalón, orilla de arriba con luz y la de abajo con sombra.
-- p: cuánto mide cada escalón. Regresa { paso(p), color(c) }
function Marcador.cubito(f, p, transparencia)
	local filas, r = {}, {}
	f.BackgroundTransparency = 1
	for n = 1, 5 do
		filas[n] = crear("Frame", { Name = "Cubito", BackgroundTransparency = transparencia or 0.15, BorderSizePixel = 0, ZIndex = f.ZIndex - 1 }, f)
	end
	function r.paso(q)
		for n, x in { 2, 1, 0, 1, 2 } do
			filas[n].Position = UDim2.new(0, x * q, if n > 3 then 1 else 0, ({ 0, q, 2 * q, -2 * q, -q })[n])
			filas[n].Size = UDim2.new(1, -2 * x * q, if n == 3 then 1 else 0, if n == 3 then -4 * q else q)
		end
	end
	function r.color(c)
		for n, x in filas do x.BackgroundColor3 = if n == 1 then c:Lerp(Color3.new(1, 1, 1), 0.16) elseif n == 5 then c:Lerp(Color3.new(0, 0, 0), 0.45) else c end
	end
	r.paso(p)
	r.color(TIERRA)
	return r
end
local function letra(props, padre)
	local base = { BackgroundTransparency = 1, Text = "", Font = Enum.Font.GothamBold, TextColor3 = CREMA, TextStrokeTransparency = 0.7, TextXAlignment = Enum.TextXAlignment.Left }
	for k, v in props do base[k] = v end
	return crear("TextLabel", base, padre)
end
local function panel(nombre, padre)
	local f = crear("Frame", { Name = nombre, BorderSizePixel = 0 }, padre)
	return f, Marcador.cubito(f, 3)
end
-- el hueco oscuro y lo que lo llena
local function barra(nombre, padre, color)
	local fondo = crear("Frame", { Name = nombre, BackgroundColor3 = HUECO, BorderSizePixel = 0 }, padre)
	return fondo, crear("Frame", { Name = "Lleno", Size = UDim2.fromScale(1, 1), BackgroundColor3 = color, BorderSizePixel = 0 }, fondo)
end

function Marcador.crear(gui, tactil)
	local r = {}
	local function chico() return tactil and gui.AbsoluteSize.Y < 500 end

	-- arriba: tu reina siempre a la izquierda y la enemiga a la derecha; el color de la barra dice de qué colonia es
	local reinas = {}
	for n = 1, 2 do
		local d = {}
		d.caja, d.cubito = panel(if n == 1 then "TuReina" else "ReinaEnemiga", gui)
		d.caja.AnchorPoint = Vector2.new(if n == 1 then 1 else 0, 0)
		d.cabeza = crear("Frame", { Name = "Cabeza", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 0.5) }, d.caja) -- la de su colonia: la pinta reina()
		d.nombre = letra({ Name = "Nombre", Text = if n == 1 then "TU REINA" else "ENEMIGA" }, d.caja)
		d.numero = letra({ Name = "Numero", TextXAlignment = Enum.TextXAlignment.Right }, d.caja)
		d.fondo, d.barra = barra("Vida", d.caja, CREMA)
		reinas[n] = d
	end
	local cajaReloj, cubitoReloj = panel("Reloj", gui)
	cajaReloj.AnchorPoint = Vector2.new(0.5, 0)
	r.reloj = letra({ Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center }, cajaReloj)

	-- los avisos bajan de renglón debajo de las reinas; el de ataque va primero
	r.avisos = crear("Frame", { Name = "Avisos", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0) }, gui)
	crear("UIListLayout", { HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }, r.avisos)
	local alerta = panel("Alerta", r.avisos) -- chico y un momento: lo que sigue avisando es la caja de tu reina, que parpadea
	alerta.LayoutOrder, alerta.Visible = -1, false
	local signo = crear("Frame", { Name = "Signo", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 8, 0.5, 0), Size = UDim2.fromOffset(12, 12) }, alerta)
	Dibujitos.pintar("peligro", signo)
	local grito = letra({ Text = "¡Atacan a tu reina!", TextColor3 = Color3.fromRGB(255, 160, 130), Position = UDim2.fromOffset(25, 0), Size = UDim2.new(1, -25, 1, 0) }, alerta)

	-- abajo: tu hormiga
	local caja, cubitoCaja = panel("MiHormiga", gui)
	caja.AnchorPoint = Vector2.new(0.5, 1)
	r.caja = caja
	local nombre = letra({ Name = "Nombre", RichText = true }, caja)
	r.vidaTexto = letra({ Name = "VidaTexto", TextXAlignment = Enum.TextXAlignment.Right, TextStrokeTransparency = 0.4 }, caja)
	r.vidaFondo, r.vidaBarra = barra("Vida", caja, CREMA)
	local adn = letra({ Name = "ADN", Text = "ADN", TextColor3 = LILA }, caja)
	r.adnTexto = letra({ Name = "ADNTexto", TextColor3 = LILA, TextXAlignment = Enum.TextXAlignment.Right }, caja)
	r.adnFondo, r.adnBarra = barra("BarraADN", caja, Color3.fromRGB(165, 105, 230))
	r.estados = crear("Frame", { Name = "MisEstados", BackgroundTransparency = 1 }, caja) -- aquí LabCliente pone tus estados, del alto de este cuadro

	-- una raya por cada ADN que cuesta la siguiente forma
	local rayas, trozos = crear("Frame", { Name = "Rayas", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 4 }, r.adnFondo), 0
	function r.trozos(n)
		if n == trozos then return end
		trozos = n
		rayas:ClearAllChildren()
		for i = 1, n - 1 do
			crear("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(i / n, 0), Size = UDim2.new(0, 3, 1, 0), BackgroundColor3 = TIERRA, BorderSizePixel = 0, ZIndex = 4 }, rayas)
		end
	end
	local puesto
	function r.nombre(forma, especie)
		local ancha = especie and caja.Size.X.Offset >= 230 -- con la pantalla parada solo cabe la forma
		local t = if ancha then ('%s  <font color="#FFCD6E" size="%d">%s</font>'):format(forma, if chico() then 10 else 12, especie:upper()) else forma
		if t ~= puesto then puesto = t nombre.Text = t end
	end

	-- centro y ancho en pixeles
	function r.ponerCaja(centro, ancho)
		local c = chico()
		local alto, m = if c then 54 else 78, if c then 8 else 12
		local fila, dentro = if c then 15 else 20, ancho - m * 2
		cubitoCaja.paso(if c then 2 else 3)
		caja.Position, caja.Size = UDim2.new(0, centro, 1, if c then -8 else -12), UDim2.fromOffset(ancho, alto)
		nombre.Position, nombre.Size, nombre.TextSize = UDim2.fromOffset(m, if c then 5 else 8), UDim2.fromOffset(dentro, fila), if c then 14 else 18
		r.vidaTexto.Position, r.vidaTexto.Size, r.vidaTexto.TextSize = nombre.Position, nombre.Size, if c then 14 else 18
		r.vidaFondo.Position, r.vidaFondo.Size = UDim2.fromOffset(m, if c then 22 else 32), UDim2.fromOffset(dentro, if c then 10 else 14)
		local y, h, izq, der = if c then 36 else 53, if c then 13 else 16, if c then 30 else 40, if c then 58 else 76
		adn.Position, adn.Size, adn.TextSize = UDim2.fromOffset(m, y), UDim2.fromOffset(izq, h), if c then 12 else 14
		r.adnTexto.Position, r.adnTexto.Size, r.adnTexto.TextSize = UDim2.fromOffset(ancho - m - der, y), UDim2.fromOffset(der, h), if c then 12 else 14
		r.adnFondo.Position, r.adnFondo.Size = UDim2.fromOffset(m + izq, y + (if c then 3 else 3)), UDim2.fromOffset(dentro - izq - der, if c then 7 else 10)
	end

	local function arriba()
		local c, ancho = chico(), gui.AbsoluteSize.X
		-- en celular van hasta arriba, en el renglón de los botones de Roblox, que no miden lo mismo en cada equipo: libre dice qué deja
		local libre = GuiService.TopbarInset
		local y, alto, medio = if c then 6 - libre.Height else 8, if c then 32 else 44, if c then 54 else 84
		-- en compu y tablet dejan libres MAPA y el "?"
		local lados = if c then 2 * math.max(libre.Min.X, ancho - libre.Max.X) + 12 else 272
		local cada = math.floor(math.clamp((ancho - lados - medio - 12) / 2, 80, if c then 180 else 300))
		cajaReloj.Position, cajaReloj.Size, r.reloj.TextSize = UDim2.new(0.5, 0, 0, y), UDim2.fromOffset(medio, alto), if c then 16 else 24
		cubitoReloj.paso(if c then 2 else 3)
		for n, d in reinas do
			d.cubito.paso(if c then 2 else 3)
			d.caja.Position, d.caja.Size = UDim2.new(0.5, (medio / 2 + 6) * (if n == 1 then -1 else 1), 0, y), UDim2.fromOffset(cada, alto)
			local lado = if c then 24 else 36 -- múltiplos de 12, para que los cuadritos salgan parejos
			d.cabeza.Position, d.cabeza.Size = UDim2.new(0, 5, 0.5, 0), UDim2.fromOffset(lado, lado)
			local x = lado + 10
			local largo = cada - x - (if c then 7 else 10)
			for _, l in { d.nombre, d.numero } do
				l.Position, l.Size, l.TextSize = UDim2.fromOffset(x, if c then 4 else 7), UDim2.fromOffset(largo, if c then 13 else 16), if c then 11 else 13
			end
			d.nombre.Text = if n == 1 then (if cada < 130 then "TUYA" else "TU REINA") else (if cada < 130 then "RIVAL" else "ENEMIGA")
			d.nombre.Visible = cada >= 110 -- en los celulares más chicos no cabe: ahí basta la cabeza y su color
			d.completo = cada >= 220
			d.fondo.Position, d.fondo.Size = UDim2.fromOffset(x, if c then 20 else 27), UDim2.fromOffset(largo, if c then 7 else 9)
		end
		alerta.Size, grito.TextSize = UDim2.fromOffset(if c then 143 else 162, if c then 18 else 22), if c then 11 else 13
	end
	arriba()
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(arriba)
	GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(arriba)

	-- n: 1 la tuya, 2 la enemiga. vida de 0 a 1; late: 0 a 1, qué tan roja va la caja
	local ROJO = Color3.fromRGB(190, 38, 28)
	function r.reina(n, colonia, vida, color, queda, total, late)
		local d = reinas[n]
		d.barra.Size, d.barra.BackgroundColor3 = UDim2.fromScale(vida, 1), color
		d.numero.Text = if d.completo then queda .. " / " .. total else queda
		if d.colonia ~= colonia then
			d.colonia = colonia
			d.cabeza:ClearAllChildren()
			Dibujitos.pintar(if colonia == 1 then "reinaRoja" else "reinaAzul", d.cabeza)
		end
		if late or d.late then d.cubito.color(TIERRA:Lerp(ROJO, late or 0)) end -- sin ataque no se toca: moverlo redibuja la interfaz
		d.late = late
	end
	function r.alerta(si)
		if alerta.Visible ~= si then alerta.Visible = si end
	end
	function r.sinPartida() -- LAB: ahí no hay reinas ni reloj
		cajaReloj.Visible = false
		for _, d in reinas do d.caja.Visible = false end
	end
	return r
end

return Marcador
