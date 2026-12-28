-- Instrucciones dentro del juego: una misión a la vez, luces que marcan la salida
-- del nido y una tarjeta de ayuda. Solo corre en el cliente.
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local Config = require(RS.Config)

local Tutorial = {}
local FONDO = Color3.fromRGB(28, 23, 20)

local function crear(clase, props, padre)
	local o = Instance.new(clase)
	for k, v in props do o[k] = v end
	o.Parent = padre
	return o
end
local function texto(props, padre)
	local base = { BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextColor3 = Color3.new(1, 1, 1), TextSize = 15,
		TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left }
	for k, v in props do base[k] = v end
	return crear("TextLabel", base, padre)
end
local function panel(props, padre)
	local base = { BackgroundColor3 = FONDO, BackgroundTransparency = 0.2, BorderSizePixel = 0, AutomaticSize = Enum.AutomaticSize.Y }
	for k, v in props do base[k] = v end
	local p = crear("Frame", base, padre)
	crear("UICorner", { CornerRadius = UDim.new(0, 10) }, p)
	crear("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), PaddingTop = UDim.new(0, 9), PaddingBottom = UDim.new(0, 9) }, p)
	crear("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, p)
	return p
end

local DORADO = Color3.fromRGB(255, 207, 115)
local function controles()
	if UIS.PreferredInput == Enum.PreferredInput.Touch then
		return "Mantén MORDER", "Toca EVOLUCIONAR", "Toca el botón de habilidad"
	elseif UIS.PreferredInput == Enum.PreferredInput.Gamepad then
		return "Mantén R2", "Pulsa Y", "Pulsa L2"
	end
	return "Mantén clic o Q", "Pulsa T", "Pulsa E"
end

local function especie(jugador)
	for _, ficha in Config.JUGABLES do
		if ficha.id == jugador:GetAttribute("Especie") then return ficha end
	end
end

local function ayuda(gui, jugador, estado, actualizar)
	local boton = crear("TextButton", { Name = "BotonAyuda", Text = "?", AnchorPoint = Vector2.new(1, 0),
		BackgroundColor3 = FONDO, BackgroundTransparency = 0.2, TextColor3 = DORADO,
		Font = Enum.Font.GothamBold, TextSize = 20, ZIndex = 22 }, gui)
	crear("UICorner", { CornerRadius = UDim.new(1, 0) }, boton)
	local function colocar()
		local chico = gui.AbsoluteSize.Y < 500
		boton.Position = UDim2.new(1, -10, 0, if chico then 2 else 42)
		boton.Size = UDim2.fromOffset(44, 44)
	end
	colocar()
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(colocar)

	local capa = crear("ScreenGui", { Name = "AyudaColonia", ResetOnSpawn = false, DisplayOrder = 7, Enabled = false }, gui.Parent)
	gui.Destroying:Connect(function() capa:Destroy() end)
	local caja = crear("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -24, 1, -16), BackgroundColor3 = FONDO, BorderSizePixel = 0, Active = true }, capa)
	crear("UISizeConstraint", { MaxSize = Vector2.new(420, 324) }, caja)
	crear("UICorner", { CornerRadius = UDim.new(0, 12) }, caja)
	local function accion(t, x, y, w, dx)
		local b = crear("TextButton", { Text = t, Position = UDim2.new(x, dx, y, if y == 1 then -50 else 4),
			Size = UDim2.new(w, -12, 0, 44), TextSize = 14, Font = Enum.Font.GothamBold,
			BackgroundColor3 = Color3.fromRGB(65, 51, 40), TextColor3 = DORADO }, caja)
		crear("UICorner", { CornerRadius = UDim.new(0, 8) }, b)
		return b
	end
	local cerrar = accion("X", 1, 0, 0.2, -50)
	cerrar.Size = UDim2.fromOffset(44, 44)
	local guia = accion("", 0, 1, 0.5, 8)
	local siguiente = accion("", 0.5, 1, 0.5, 4)
	local titulo = texto({ Position = UDim2.fromOffset(14, 4), Size = UDim2.new(1, -68, 0, 44),
		TextColor3 = DORADO, TextSize = 17, Font = Enum.Font.GothamBold }, caja)
	local zona = crear("ScrollingFrame", { Position = UDim2.fromOffset(14, 54), Size = UDim2.new(1, -28, 1, -112),
		BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4, CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y }, caja)
	local contenido = texto({ Size = UDim2.new(1, -10, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LineHeight = 1.1 }, zona)
	local pagina = 1
	local function mostrar()
		local morder, crecer, usar = controles()
		local ficha = especie(jugador)
		local presas = Config.PRESAS or (if Config.TERMITAS then "pulgones y termitas" else "pulgones y escarabajos")
		local paginas = {
			{ "La partida", "Derriba a la reina rival y protege a la tuya.\n\n" .. morder .. " frente a una presa o enemiga. Busca " .. presas .. ". También ganas ADN por ayudar en combate y atacar a la reina.\n\n" .. crecer .. " cuando tengas " .. Config.adnTexto(Config.FORMAS[2].costo) .. " ADN." },
			{ "Tu hormiga", (if ficha then ficha.corto .. " · " .. ficha.hace else "Elige una especie al aparecer.") .. "\n\n" .. usar .. " desde Soldado.\n\nAl morir puedes cambiar de especie. Caben " .. Config.IGUALES .. " iguales por colonia." },
			{ "Rutas y defensa", "En tu nido te curas tras " .. Config.CURA_ESPERA .. " s sin recibir daño. Muerde por detrás para hacer más daño.\n\n" ..
				(if Config.MAPA == "clasico" then "Los hongos azules" else "Los adornos luminosos") .. " marcan la cueva. Derrota a la araña y muerde la tierra clara para abrir un atajo. La Supermajor no cabe." },
		}
		titulo.Text = pagina .. "/3   " .. paginas[pagina][1]
		contenido.Text = paginas[pagina][2]
		zona.CanvasPosition = Vector2.zero
		siguiente.Text = if pagina == 3 then "Volver al inicio" else "Siguiente  ›"
		guia.Text = if estado.activa then "Omitir guía" else "Mostrar guía"
	end
	local function alternar()
		capa.Enabled = not capa.Enabled
		estado.ayuda = capa.Enabled
		if capa.Enabled then
			pagina = 1
			mostrar()
		end
		actualizar()
	end
	siguiente.Activated:Connect(function()
		pagina = pagina % 3 + 1
		mostrar()
	end)
	guia.Activated:Connect(function()
		estado.activa = not estado.activa
		estado.salio, estado.usada = false, false
		alternar()
	end)
	cerrar.Activated:Connect(alternar)
	boton.Activated:Connect(alternar)
	UIS.InputBegan:Connect(function(i, procesado)
		if not procesado and i.KeyCode == Enum.KeyCode.H then alternar() end
	end)
end

-- luces en el piso, desde la cámara de la reina hasta la superficie
local function luces(colonia)
	local carpeta = crear("Folder", { Name = "Guia" }, workspace)
	local rayo = RaycastParams.new()
	rayo.FilterType = Enum.RaycastFilterType.Include
	rayo.FilterDescendantsInstances = { workspace.Mundo, workspace.Terrain }
	local r = Config.RUTA_SALIDA
	local cria = Config.APARICIONES[2]
	for _, r in { r, { { cria.i, cria.k, cria.capa }, cria.sale, r[2] } } do for n = 1, #r - 1 do
		local a, b = r[n], r[n + 1]
		local pa, pb = Config.punto(colonia, a[1], a[2], a[3]), Config.punto(colonia, b[1], b[2], b[3])
		local pasos = math.max(1, math.round((pb - pa).Magnitude / 9))
		for s = 0, pasos - 1 do
			local p = pa:Lerp(pb, s / pasos) + Vector3.new(0, 4, 0)
			local t = workspace:Raycast(p, Vector3.new(0, -24, 0), rayo)
			if t and t.Instance.Name ~= "Floja" then
				crear("Part", { Name = "Luz", Shape = Enum.PartType.Ball, Size = Vector3.one * 0.9, Position = t.Position + Vector3.new(0, 0.6, 0), Color = Color3.fromRGB(255, 225, 120),
					Material = Enum.Material.Neon, Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }, carpeta)
			end
		end
	end end
	return carpeta
end

function Tutorial.iniciar(jugador, gui)
	local estado = { activa = true, ayuda = false, salio = false, usada = false }
	local mision = panel({ Name = "Mision", Position = UDim2.fromOffset(10, 42), Size = UDim2.fromScale(0.2, 0),
		BackgroundTransparency = 0.18, Visible = false }, gui)
	crear("UISizeConstraint", { MinSize = Vector2.new(140, 0), MaxSize = Vector2.new(210, math.huge) }, mision)
	local titulo = texto({ Size = UDim2.fromScale(1, 0), AutomaticSize = Enum.AutomaticSize.Y,
		Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = DORADO, LayoutOrder = 1 }, mision)
	local cuerpo = texto({ Size = UDim2.fromScale(1, 0), AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 2, TextSize = 13 }, mision)
	local pista, coloniaAnterior, personaje, fin
	local function limpiar()
		if pista then
			pista:Destroy()
			pista = nil
		end
	end
	gui.Destroying:Connect(limpiar)
	local function indicar(t, detalle)
		if titulo.Text ~= t then titulo.Text = t end
		if cuerpo.Text ~= detalle then cuerpo.Text = detalle end
		mision.Visible = true
	end
	local function actualizar()
		local colonia = jugador:GetAttribute("Colonia")
		local h = jugador.Character
		local vida = h and h:FindFirstChildOfClass("Humanoid")
		local raiz = h and h:FindFirstChild("HumanoidRootPart")
		local mundo = workspace:FindFirstChild("Mundo")
		if personaje ~= h or coloniaAnterior ~= colonia or RS:GetAttribute("Fase") == "fin" then
			limpiar()
			personaje, coloniaAnterior = h, colonia
			estado.salio = false
		end
		if not estado.activa or not mundo or not vida or vida.Health <= 0 or not raiz or raiz.Anchored
			or (colonia ~= 1 and colonia ~= 2) or RS:GetAttribute("Fase") ~= "jugando" then
			mision.Visible = false
			limpiar()
			return
		end
		local forma = jugador:GetAttribute("Forma") or 1
		local adn = jugador:GetAttribute("ADN") or 0
		local costo = Config.FORMAS[2].costo
		local morder, crecer, usar = controles()
		if raiz.Position.Y > -5 then estado.salio = true end
		if not estado.ayuda and not estado.usada and forma > 1 and (jugador:GetAttribute("LabEspera1") or 0) > workspace:GetServerTimeNow() then
			estado.usada = true
			fin = os.clock() + 9
		end
		if estado.ayuda then
			mision.Visible = false
			return
		end
		if estado.usada or estado.salio then limpiar() end
		if estado.usada then
			if os.clock() >= fin then
				estado.activa = false
				mision.Visible = false
			else
				indicar("¡Listo para atacar!", "Ve con tu colonia al nido rival y muerde a su reina.")
			end
		elseif estado.salio and forma == 1 and adn >= costo then
			indicar("3/4   Evoluciona", crecer .. " para ser Soldado y desbloquear tu habilidad.")
		elseif not estado.salio then
			if not pista then pista = luces(colonia) end
			local tierra = mundo:FindFirstChild("TierraFloja")
			if tierra and tierra:FindFirstChild("salida" .. colonia) then
				indicar("Abre la salida", morder .. " frente a la tierra clara.")
			else
				indicar(if forma == 1 then "1/4   Sal del nido" else "Sal del nido", "Sigue las luces doradas. Tu objetivo es derrotar a la reina rival.")
			end
		elseif forma == 1 then
			indicar("2/4   " .. Config.adnTexto(adn) .. " / " .. Config.adnTexto(costo) .. " ADN",
				morder .. " frente a una enemiga o presa. Busca " .. (Config.PRESAS or "pulgones") .. ".")
		else
			local ficha = especie(jugador)
			indicar("4/4   " .. (if ficha then ficha.corto else "Habilidad"), usar .. ". " .. (if ficha then ficha.hace else "Prueba tu habilidad."))
		end
	end
	local enCurso = false
	local function iniciarCiclo()
		actualizar()
		if enCurso or not estado.activa then return end
		enCurso = true
		task.spawn(function()
			while gui.Parent and estado.activa do
				task.wait(0.25)
				if gui.Parent and estado.activa then actualizar() end
			end
			enCurso = false
			limpiar()
		end)
	end
	ayuda(gui, jugador, estado, iniciarCiclo)
	iniciarCiclo()
end

return Tutorial
