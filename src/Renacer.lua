-- LocalScript en StarterPlayerScripts. Pantalla al morir: quién te mató y las castas de tu misma hormiga: con tocar una renaces. "Cambiar
-- hormiga" enseña las demás. También sale ahí la invitación a un grupo de amigos.
-- Solo pide: el servidor guarda la elección, cobra el ADN y decide cuándo sales. Sin elegir no renaces.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Config = require(RS:WaitForChild("Config"))
local Bloques = require(RS:WaitForChild("Bloques"))
local Dibujitos = require(RS:WaitForChild("Dibujitos"))
local ElegirHormiga = require(RS:WaitForChild("ElegirHormiga"))
local Amigos = require(RS:WaitForChild("Amigos"))
local Mando = require(RS:WaitForChild("Mando"))
local R = RS:WaitForChild("Remotos")
local Murio, Renacer = R:WaitForChild("Murio"), R:WaitForChild("Renacer")
local yo = Players.LocalPlayer
local crear, letra, bloque, COLOR = Bloques.crear, Bloques.letra, Bloques.bloque, Bloques.COLOR

local gui = Bloques.pantalla("Renacer", 8)
gui.Enabled = false

local titulo, detalle, extra = "", "", "" -- quién te mató, con qué, y el ADN que te regresaron
local hormiga, elegida, sale = nil, nil, 0
local cambiando = false -- está viendo las demás hormigas
local pedida, pedidaDesde = nil, 0 -- la que acaba de tocar, mientras el servidor contesta
local raiz, pintar
local function adn() return yo:GetAttribute("ADN") or 0 end
local function elegir(n)
	if not gui.Enabled or cambiando or adn() < Config.precio(n) then return end
	elegida = n
	Renacer:FireServer(n, hormiga)
	pintar()
end
local function cambiar(si)
	cambiando = si
	if si and elegida then -- se arrepintió: el servidor deja de contar con esa casta
		elegida = nil
		Renacer:FireServer(0)
	end
	pintar()
	Mando.otraVez()
end
-- tocar una hormiga aparta su lugar y regresa a las castas
local function tocar(id)
	if ElegirHormiga.llena(yo:GetAttribute("Colonia"), id) then return end
	hormiga, pedida, pedidaDesde = id, id, os.clock()
	Renacer:FireServer(nil, id)
	cambiar(false)
end

-- todo mide como en el celular del diseño (750 x 311) y crece o se encoge junto
local function armar()
	if raiz then raiz:Destroy() end
	local vista, W, H = workspace.CurrentCamera.ViewportSize, gui.AbsoluteSize.X, gui.AbsoluteSize.Y
	local barra = math.max(GuiService.TopbarInset.Height, GuiService:GetGuiInset().Y)
	local alado, abajo = math.max(0, 12 - (vista.X - W) / 2), math.max(0, 8 - (vista.Y - H - barra))
	local e = math.clamp(math.min((W - 2 * alado) / 750, (H - abajo) / 311), 0.6, 1.7)
	local function px(n) return math.round(n * e) end
	local function pt(n) return math.max(10, px(n)) end -- letras
	raiz = crear("Frame", { Name = "Todo", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, gui)
	crear("Frame", { Name = "Velo", Active = true, BackgroundColor3 = Color3.fromRGB(28, 23, 20), BackgroundTransparency = if H < 500 then 0.14 else 0.3, BorderSizePixel = 0, Position = UDim2.fromOffset(-400, -200), Size = UDim2.new(1, 800, 1, 400), ZIndex = 0 }, raiz)
	local caja = crear("Frame", { Name = "Caja", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, -math.round(abajo / 2)), Size = UDim2.fromOffset(px(750), px(311)) }, raiz)

	local izquierda, al = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right
	local tTitulo = Bloques.quepa(letra(caja, { Name = "Titulo", Font = Enum.Font.GothamBlack, Position = UDim2.fromOffset(0, px(2)), Size = UDim2.new(1, 0, 0, px(25)), TextSize = pt(21) }, 1))
	local tDetalle = Bloques.quepa(letra(caja, { Name = "Detalle", Position = UDim2.fromOffset(0, px(28)), Size = UDim2.new(1, 0, 0, px(16)), TextSize = pt(13), TextColor3 = Bloques.DORADO }))
	local tQue = letra(caja, { Name = "Que", RichText = true, Position = UDim2.fromOffset(px(2), px(48)), Size = UDim2.new(0.55, 0, 0, px(20)), TextSize = pt(14), TextXAlignment = izquierda })
	local tAdn = letra(caja, { Name = "Adn", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -px(2), 0, px(48)), Size = UDim2.new(0.45, 0, 0, px(20)), TextSize = pt(14), TextXAlignment = al, TextColor3 = Bloques.LILA })

	local lugar, tam = UDim2.fromOffset(0, px(72)), UDim2.new(1, 0, 0, px(178))
	local castas = ElegirHormiga.castas(caja, { Position = lugar, Size = tam }, { e = e, letra = pt(17), alTocar = elegir })
	-- las demás: una columna por grupo
	local todas, listas = crear("Frame", { Name = "Todas", BackgroundTransparency = 1, Visible = false, Position = lugar, Size = tam }, caja), nil
	local function armarTodas() -- hasta que las pida: casi siempre se renace con la misma
		listas = {}
		local cuantos, sep = #Config.GRUPOS, px(6)
		local ancho = (px(750) - sep * (cuantos - 1)) // cuantos
		for n, g in Config.GRUPOS do
			local col = crear("Frame", { Name = g.nombre, BackgroundTransparency = 1, Position = UDim2.fromOffset((n - 1) * (ancho + sep), 0), Size = UDim2.new(0, ancho, 1, 0) }, todas)
			Bloques.fondo(col, px(3), COLOR.oscuro[1], 0)
			Dibujitos.pintar(g.dibujo, crear("Frame", { Name = "Dibujo", BackgroundTransparency = 1, Position = UDim2.fromOffset(px(10), px(6)), Size = UDim2.fromOffset(px(18), px(18)) }, col))
			letra(col, { Text = g.nombre, Position = UDim2.fromOffset(px(34), px(5)), Size = UDim2.new(1, -px(40), 0, px(20)), TextSize = pt(13), TextXAlignment = izquierda })
			listas[n] = ElegirHormiga.lista(col, { Position = UDim2.fromOffset(px(5), px(28)), Size = UDim2.new(1, -px(6), 1, -px(33)) }, g, { e = e, columnas = 2, ancho = (ancho - px(10) - px(6)) // 2, alto = (px(178) - px(33) - px(6)) // 2, letra = pt(11.5), alTocar = tocar })
		end
	end

	local P, CANTO = px(4), px(5)
	local volver = bloque(caja, { Name = "Cambiar", Position = UDim2.fromOffset(0, px(257)), Size = UDim2.fromOffset(px(170), px(52)) }, { p = P, canto = CANTO, alTocar = function() cambiar(not cambiando) end })
	local bVolver = Mando.icono(volver.cara, Mando.ATRAS, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, px(8), 0.5, 0), Size = UDim2.fromOffset(px(26), px(26)) })
	local tVolver = letra(volver.cara, { Size = UDim2.fromScale(1, 1), TextSize = pt(15) })
	local estado = bloque(caja, { Name = "Estado", Position = UDim2.fromOffset(px(178), px(257)), Size = UDim2.fromOffset(px(440), px(52)) }, { p = P, canto = CANTO })
	local tEstado = Bloques.quepa(letra(estado.cara, { RichText = true, Position = UDim2.fromScale(0.04, 0.15), Size = UDim2.fromScale(0.92, 0.7), TextSize = pt(18) }))
	local amigos = Amigos.poner(raiz, e, { padre = caja,
		boton = { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, px(257)), Size = UDim2.fromOffset(px(124), px(52)) }, letra = pt(13), p = P, canto = CANTO,
		tarjeta = { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, 0, 0, px(46)) }, -- arriba del ADN, a un lado de quién te mató: no tapa ninguna casta
	})

	function pintar()
		if not raiz.Parent then return end
		if pedida then
			local mia = yo:GetAttribute("Especie")
			if mia == pedida then pedida = nil
			elseif os.clock() - pedidaDesde > 1.5 then -- alguien le ganó el último lugar: se queda con la que sí trae y vuelve a las demás
				hormiga, pedida, elegida, cambiando = mia, nil, nil, true
			end
		end
		tTitulo.Text, tDetalle.Text = titulo, detalle
		local x, toca = ElegirHormiga.datos(hormiga), if Mando.activo() then "Escoge" else "Toca"
		tQue.Text = if cambiando then toca .. " la hormiga que quieras" else (toca .. ' una y renaces de <font color="#FFCD6E">%s</font>'):format(if x then x.corto:upper() else "")
		tAdn.Text = ("Tienes %s ADN"):format(Config.adnTexto(adn())) .. extra
		castas.marco.Visible, todas.Visible = not cambiando, cambiando
		if cambiando then
			if not listas then armarTodas() end
			for _, l in listas do l.pintar(hormiga, yo:GetAttribute("Colonia")) end
		else
			if hormiga then castas.poner(hormiga) end
			castas.pintar(elegida, adn())
		end
		bVolver.Visible = cambiando and Mando.activo()
		tVolver.Text = if cambiando then "Regresar" else "Cambiar hormiga"
		local falta = math.ceil(sale - os.clock())
		tEstado.Text = if cambiando then "Escoge tu hormiga"
			elseif not elegida then toca .. " una casta para renacer"
			elseif falta > 0 then ('Renaces de %s en <font color="#FFCD6E">%d</font>'):format(Config.FORMAS[elegida].nombre, falta)
			else "Renaciendo…"
		amigos.pintar()
		local ancho = UDim2.new(1, if amigos.teInvitan then -px(262) else 0, 0, 0) -- que la invitación no tape quién te mató
		tTitulo.Size, tDetalle.Size = ancho + UDim2.fromOffset(0, px(25)), ancho + UDim2.fromOffset(0, px(16))
	end
	pintar()
end
-- con control empieza marcada la casta que lleves o la primera; en las demás, la hormiga que traes. Espera tantito: que un salto no escoja por ti
Mando.menu({ gui = gui, orden = 15, espera = 0.6, abierto = function() return gui.Enabled and raiz ~= nil end,
	primero = function()
		local caja = raiz.Caja
		return if cambiando then caja.Todas:FindFirstChild(hormiga or "", true) or caja:FindFirstChild("Cambiar") else caja.Castas:FindFirstChild("Casta" .. (elegida or 1))
	end, atras = function() if cambiando then cambiar(false) end end })
local cambios = 0
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
	cambios += 1
	local este = cambios
	task.wait(0.15)
	if este == cambios and gui.Enabled then armar() end
end)

local TECLAS = { [Enum.KeyCode.One] = 1, [Enum.KeyCode.Two] = 2, [Enum.KeyCode.Three] = 3, [Enum.KeyCode.Four] = 4 }
UIS.InputBegan:Connect(function(i, procesado)
	if not procesado and TECLAS[i.KeyCode] then elegir(TECLAS[i.KeyCode]) end
end)
yo:GetAttributeChangedSignal("ADN"):Connect(function() if gui.Enabled then pintar() end end)
yo.CharacterAdded:Connect(function() gui.Enabled = false end)
RS:GetAttributeChangedSignal("Fase"):Connect(function() if RS:GetAttribute("Fase") == "fin" then gui.Enabled = false end end)

local vez = 0
Murio.OnClientEvent:Connect(function(asesino, regreso, segundos, sacrificio, arma)
	if RS:GetAttribute("Fase") == "fin" then return end
	titulo = if sacrificio then "Te sacrificaste por tu colonia" elseif asesino then "Te mató " .. asesino else "Moriste"
	local x = arma and arma.especie and ElegirHormiga.datos(arma.especie)
	detalle = if x then ("%s %s"):format(x.corto, Config.FORMAS[arma.forma].nombre) else ""
	if arma and arma.con then detalle = if detalle == "" then "Con " .. arma.con else detalle .. ", con " .. arma.con end
	extra = if regreso > 0 then ("  ·  te regresaron %g"):format(regreso) else ""
	hormiga, elegida, cambiando, pedida, sale = yo:GetAttribute("Especie"), nil, false, nil, os.clock() + segundos
	gui.Enabled = true -- con la misma hormiga: un clic y renaces
	armar()
	vez += 1
	local esta = vez
	while gui.Enabled and esta == vez do
		task.wait(0.1)
		if gui.Enabled then pintar() end
	end
end)
