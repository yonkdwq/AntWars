-- ModuleScript de ReplicatedStorage. Lo que se ve de los grupos de amigos: el botón "Invitar amigos", la lista para invitar o salirse y
-- la tarjeta para aceptar. Lo ponen Equipo (al entrar) y Renacer (al morir); jugando solo sale un aviso de texto, que manda Grupos.lua.
-- Solo pide: el servidor (Grupos.lua) decide y lo deja en los atributos que explica Equipos.lua.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SocialService = game:GetService("SocialService")
local Config = require(RS:WaitForChild("Config"))
local Equipos = require(RS:WaitForChild("Equipos"))
local Bloques = require(RS:WaitForChild("Bloques"))
local Mando = require(RS:WaitForChild("Mando"))
local crear, letra, COLOR = Bloques.crear, Bloques.letra, Bloques.COLOR
local yo = Players.LocalPlayer
local OTRA_VEZ = 10 -- segundos: lo mismo que espera Grupos.lua para volver a invitar a la misma persona
local CLARO = { Color3.fromHex("5A4A3E"), Color3.fromHex("1D1713") } -- botones de menos peso, sobre un cuadro oscuro
local Amigos = {}

-- si es tu amigo en Roblox. nil mientras Roblox contesta
local esAmigo, pedidos = {}, {}
local function amigo(j)
	if RunService:IsStudio() then return true end -- en Studio las personas de prueba no tienen amigos
	local id = j.UserId
	if esAmigo[id] == nil and os.clock() > (pedidos[id] or 0) then
		pedidos[id] = os.clock() + 5 -- si falla, otra vez en 5 s
		task.spawn(function()
			local ok, si = pcall(function() return yo:IsFriendsWithAsync(id) end)
			if ok then esAmigo[id] = si end
		end)
	end
	return esAmigo[id]
end

local invitados = {} -- [UserId] = cuándo lo invitaste
-- lo que se puede hacer con cada amigo de esta partida que no es de tu grupo
local function estado(j, lleno)
	if j:GetAttribute("InvitaDe") == yo.UserId or os.clock() - (invitados[j.UserId] or -99) < OTRA_VEZ then return "Invitado" end
	if j:GetAttribute("Grupo") then return "En otro grupo" end
	return if lleno then "Grupo lleno" else "Invitar"
end

-- raiz: la pantalla completa, para la lista. e: la escala de esa pantalla. Regresa { pintar() }: hay que llamarlo seguido
-- opc: padre (del botón y la invitación; si no, raiz), boton y tarjeta (sus propiedades), letra (tamaño), p y canto del bloque
function Amigos.poner(raiz, e, opc)
	local R, padre = RS:WaitForChild("Remotos"):WaitForChild("Grupo"), opc.padre or raiz
	local r, lista = {}, nil
	local function px(n) return math.round(n * e) end
	local function pt(n) return math.max(10, px(n)) end -- letras

	---------------------------------------------------------------- el botón
	local boton, mas, texto
	local aviso, avisoHasta = nil, 0
	local function deRoblox()
		local ok, puede = pcall(function() return SocialService:CanSendGameInviteAsync(yo) end)
		if ok and puede then ok = pcall(function() SocialService:PromptGameInvite(yo) end) end
		if ok and puede then return end
		aviso, avisoHasta = "No se pudo abrir", os.clock() + 3 -- en Studio, o si su cuenta no puede invitar
		if texto.Parent then r.pintar() end
	end
	local function otros() -- amigos que están en esta partida y no son de tu grupo
		local g, s = yo:GetAttribute("Grupo"), {}
		for _, j in Players:GetPlayers() do
			if j ~= yo and not j:GetAttribute("Pruebas") and not (g and j:GetAttribute("Grupo") == g) and amigo(j) then table.insert(s, j) end
		end
		return s
	end
	boton = Bloques.bloque(padre, opc.boton, { p = opc.p, canto = opc.canto, alTocar = function()
		if lista then lista.cerrar() return end
		if #Equipos.grupo(yo) < 2 and #otros() == 0 then deRoblox() return end -- nadie a quien agregar aquí: directo a la invitación de Roblox
		lista = r.abrir()
		r.pintar()
	end })
	boton.caja.Name = "Invitar"
	mas = letra(boton.cara, { Name = "Mas", Text = "+", Position = UDim2.fromScale(0.07, 0), Size = UDim2.fromScale(0.24, 0.94), TextSize = math.round(opc.letra * 2.1), TextColor3 = Color3.fromHex("8FD16A") })
	texto = Bloques.quepa(letra(boton.cara, { Name = "Texto", TextSize = opc.letra, LineHeight = 1.05 }))

	---------------------------------------------------------------- la lista
	function r.abrir()
		local t = {}
		local tapa = crear("TextButton", { Name = "Lista", Text = "", AutoButtonColor = false, Selectable = false, BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.55, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 600, 1, 600), ZIndex = 50 }, raiz)
		local caja = crear("TextButton", { Name = "Cuadro", Text = "", AutoButtonColor = false, Selectable = false, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(px(350), px(272)) }, tapa)
		Bloques.fondo(caja, px(4), COLOR.oscuro[1], 0)
		Mando.encerrar(caja)
		function t.cerrar() tapa:Destroy() lista = nil end
		tapa.Activated:Connect(t.cerrar) -- tocar afuera también la cierra
		local titulo = letra(caja, { Name = "Titulo", Position = UDim2.fromOffset(px(18), px(10)), Size = UDim2.new(1, -px(74), 0, px(28)), TextSize = pt(18), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Bloques.DORADO })
		local x = Bloques.bloque(caja, { Name = "Cerrar", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -px(10), 0, px(9)), Size = UDim2.fromOffset(px(42), px(36)) }, { p = px(3), canto = px(4), color = CLARO, alTocar = t.cerrar })
		local tX = letra(x.cara, { Text = "X", Size = UDim2.fromScale(1, 1), TextSize = pt(15) })
		Mando.icono(x.cara, Mando.ATRAS, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(px(26), px(26)) })
		Mando.alCambiar(tX, function(si) tX.Visible = not si end)
		local renglones = crear("ScrollingFrame", { Name = "Renglones", BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(px(14), px(50)), Size = UDim2.new(1, -px(28), 1, -px(112)), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = px(4), ScrollBarImageColor3 = Bloques.DORADO }, caja)
		crear("UIListLayout", { Padding = UDim.new(0, px(5)), SortOrder = Enum.SortOrder.LayoutOrder }, renglones)
		local abajo = UDim2.new(1, -px(14), 1, -px(10))
		local invitar = Bloques.bloque(caja, { Name = "DeRoblox", AnchorPoint = Vector2.new(0, 1), Size = UDim2.fromOffset(px(158), px(42)) }, { p = px(3), canto = px(5), color = COLOR.verde, alTocar = deRoblox })
		local tInvitar = Bloques.quepa(letra(invitar.cara, { Position = UDim2.fromScale(0.06, 0), Size = UDim2.fromScale(0.88, 1), TextSize = pt(13) }))
		local salir = Bloques.bloque(caja, { Name = "Salir", AnchorPoint = Vector2.new(1, 1), Position = abajo, Size = UDim2.fromOffset(px(158), px(42)) }, { p = px(3), canto = px(5), color = COLOR[1], alTocar = function() R:FireServer("salir") end })
		letra(salir.cara, { Text = "Salir del grupo", Size = UDim2.fromScale(1, 1), TextSize = pt(13) })

		Mando.menu({ gui = tapa, orden = 60, abierto = function() return true end, atras = t.cerrar,
			primero = function() return renglones:FindFirstChild("Agregar", true) or invitar.caja end })
		local firma
		function t.pintar()
			local g, filas, f = Equipos.grupo(yo), {}, ""
			local enGrupo = #g > 1
			if enGrupo then
				for n, j in g do table.insert(filas, { j, if n == 1 then "Escoge equipo" else "" }) end
			end
			for _, j in otros() do table.insert(filas, { j, estado(j, #g >= Config.HORMIGAS_POR_COLONIA) }) end
			for _, x in filas do f ..= x[1].UserId .. x[2] .. ";" end
			tInvitar.Text = if os.clock() < avisoHasta then aviso else "Invitar por Roblox"
			if f == firma then return end -- igual que hace un momento: rehacerla le quitaría el botón a quien lo está tocando
			firma = f
			titulo.Text = if enGrupo then "Tu grupo" else "Amigos en esta partida"
			salir.caja.Visible = enGrupo
			invitar.caja.AnchorPoint = Vector2.new(if enGrupo then 0 else 0.5, 1)
			invitar.caja.Position = if enGrupo then UDim2.new(0, px(14), 1, -px(10)) else UDim2.new(0.5, 0, 1, -px(10))
			for _, o in renglones:GetChildren() do if o:IsA("GuiObject") then o:Destroy() end end
			for n, x in filas do
				local j, que = x[1], x[2]
				local fila = crear("Frame", { Name = "Renglon", LayoutOrder = n, BackgroundTransparency = 1, Size = UDim2.new(1, -px(8), 0, px(36)) }, renglones)
				Bloques.fondo(fila, px(2), Color3.fromHex("46392F"), 0)
				letra(fila, { Text = j.DisplayName .. (if j == yo then " (tú)" else ""), Position = UDim2.fromOffset(px(12), 0), Size = UDim2.new(1, -px(130), 1, 0), TextSize = pt(14), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd })
				if que == "Invitar" then
					local b = Bloques.bloque(fila, { Name = "Agregar", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -px(5), 0.5, 0), Size = UDim2.fromOffset(px(92), px(29)) }, { p = px(2), canto = px(4), color = COLOR.verde, alTocar = function()
						invitados[j.UserId] = os.clock()
						R:FireServer("invitar", j.UserId)
						r.pintar()
					end })
					letra(b.cara, { Text = que, Size = UDim2.fromScale(1, 1), TextSize = pt(13) })
				else
					letra(fila, { Text = que, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -px(12), 0, 0), Size = UDim2.new(0, px(110), 1, 0), TextSize = pt(12), TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = if que == "Escoge equipo" then Bloques.DORADO else Color3.fromHex("B8A898") })
				end
			end
			if #filas == 0 then
				letra(renglones, { Text = "Ninguno de tus amigos está en esta partida.", Size = UDim2.new(1, 0, 0, px(50)), TextSize = pt(13), TextWrapped = true })
			end
		end
		return t
	end

	---------------------------------------------------------------- te invitan
	local tarjeta = crear("Frame", { Name = "TeInvitan", BackgroundTransparency = 1, Visible = false, Active = true, Size = UDim2.fromOffset(px(256), px(82)), ZIndex = 20 }, padre)
	for k, v in opc.tarjeta do tarjeta[k] = v end
	Bloques.fondo(tarjeta, px(4), COLOR.oscuro[1], 0)
	local quien = Bloques.quepa(letra(tarjeta, { Name = "Quien", Position = UDim2.fromOffset(px(12), px(6)), Size = UDim2.new(1, -px(24), 0, px(17)), TextSize = pt(14) }))
	local nota = Bloques.quepa(letra(tarjeta, { Name = "Nota", Position = UDim2.fromOffset(px(12), px(23)), Size = UDim2.new(1, -px(24), 0, px(14)), TextSize = pt(11), Font = Enum.Font.GothamMedium }))
	local vista -- la invitación que está en la pantalla
	local function contestar(que) return function()
		if vista then R:FireServer(que, vista) end
	end end
	local si = Bloques.bloque(tarjeta, { Name = "Aceptar", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, px(8), 1, -px(6)), Size = UDim2.new(0.5, -px(11), 0, px(36)) }, { p = px(3), canto = px(5), color = COLOR.verde, alTocar = contestar("aceptar") })
	letra(si.cara, { Text = "Aceptar", Size = UDim2.fromScale(1, 1), TextSize = pt(14) })
	local no = Bloques.bloque(tarjeta, { Name = "AhoraNo", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -px(8), 1, -px(6)), Size = UDim2.new(0.5, -px(11), 0, px(36)) }, { p = px(3), canto = px(5), color = CLARO, alTocar = contestar("no") })
	letra(no.cara, { Text = "Ahora no", Size = UDim2.fromScale(1, 1), TextSize = pt(14) })

	function r.pintar()
		local g = Equipos.grupo(yo)
		local enGrupo = #g > 1
		local fallo = os.clock() < avisoHasta
		mas.Visible = not enGrupo and not fallo
		texto.Position = if mas.Visible then UDim2.fromScale(0.3, 0) else UDim2.fromScale(0.04, 0)
		texto.Size = if mas.Visible then UDim2.fromScale(0.66, 1) else UDim2.fromScale(0.92, 1)
		texto.Text = if fallo then aviso elseif enGrupo then ("Tu grupo\n%d personas"):format(#g) else "Invitar\namigos"
		local id = yo:GetAttribute("InvitaDe")
		local de = id and Players:GetPlayerByUserId(id)
		vista = de and id
		tarjeta.Visible, r.teInvitan = de ~= nil, de ~= nil
		if de then
			local suyo, mio = Equipos.cerrado(de), yo:GetAttribute("Colonia")
			quien.Text = Bloques.corto(de.DisplayName) .. " te invita a su grupo"
			nota.Text = if mio and suyo and mio ~= suyo then "Mismo equipo desde la próxima partida" else "Entran siempre al mismo equipo"
		end
		if lista then lista.pintar() end
	end
	r.pintar()
	return r
end

return Amigos
