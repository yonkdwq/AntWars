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

local function ayuda(gui, tactil)
	local celular = tactil and gui.AbsoluteSize.Y < 500
	local marco = gui
	if celular then -- no cabía a lo alto: ocupa casi toda la pantalla, se recorre con el dedo y va encima de las habilidades
		local suya = crear("ScreenGui", { Name = "AyudaCelular", ResetOnSpawn = false, DisplayOrder = 7 }, gui.Parent)
		marco = crear("ScrollingFrame", { Name = "Recorre", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 4), Size = UDim2.new(1, -124, 1, -8), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 6, BackgroundColor3 = FONDO, BackgroundTransparency = 0.05, BorderSizePixel = 0, Active = true, Visible = false }, suya)
		crear("UICorner", { CornerRadius = UDim.new(0, 10) }, marco)
	end
	local tarjeta = panel({ Name = "Ayuda", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.48), Size = UDim2.new(0.9, 0, 0, 0), BackgroundTransparency = 0.05, Visible = false, ZIndex = 20 }, marco)
	if celular then
		tarjeta.AnchorPoint, tarjeta.Position, tarjeta.Size, tarjeta.BackgroundTransparency, tarjeta.Visible = Vector2.zero, UDim2.new(), UDim2.new(1, -8, 0, 0), 1, true
	else crear("UISizeConstraint", { MaxSize = Vector2.new(430, math.huge) }, tarjeta) end
	local orden = 0
	local function linea(t, titulo)
		orden += 1
		texto({ Text = t, Size = UDim2.fromScale(1, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = orden, ZIndex = 21, TextSize = if titulo then 17 else 14,
			Font = if titulo then Enum.Font.GothamBold else Enum.Font.GothamMedium, TextColor3 = if titulo then Color3.fromRGB(255, 205, 110) else Color3.new(1, 1, 1) }, tarjeta)
	end
	linea("Ganas al matar a la reina enemiga", true)
	linea("Formas de juntar ADN", true)
	linea("•  Muerde " .. (Config.PRESAS or "pulgones y " .. (if Config.TERMITAS then "termitas" else "escarabajos")) .. "\n•  Pelea: cada golpe suma, aunque otro remate\n•  Defiende: matar cerca de tu reina da extra\n•  Daña a la reina enemiga")
	linea("Tu hormiga", true)
	linea("•  Al evolucionar ganas la habilidad de tu especie\n•  Al morir puedes cambiar de especie\n•  Caben 3 iguales por colonia")
	linea("Trucos", true)
	linea("•  Muerde por la espalda: haces más daño\n•  Siendo chica le pegas más fuerte a las grandes\n•  El pasto alto te esconde hasta que muerdas\n•  Sigue " .. (if Config.MAPA == "clasico" then "los hongos que brillan: dorado, montaña con escarabajos; verde, tronco con acorazados; azul, cueva de la araña" else "los adornos que brillan: llevan a la cueva de la araña") .. "\n•  Mata a la araña y muerde la tierra clara de la cueva: abre un túnel al nido enemigo. La Supermajor no cabe\n•  En tu nido te curas, si llevas " .. Config.CURA_ESPERA .. " segundos sin que te peguen\n•  Si mueres pierdes tu forma, pero no tu ADN, y solo te regresan la cuarta parte de lo gastado")
	if not celular then linea(if tactil then "Toca ? para cerrar" else "H o ? para cerrar") end
	local boton = crear("TextButton", { Name = "BotonAyuda", Text = "?", Position = UDim2.new(1, -14, 0, 42), AnchorPoint = Vector2.new(1, 0), Size = UDim2.fromOffset(40, 40),
		BackgroundColor3 = FONDO, BackgroundTransparency = 0.25, TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = 20, ZIndex = 22 }, gui)
	crear("UICorner", { CornerRadius = UDim.new(1, 0) }, boton)
	local abre = if celular then marco else tarjeta
	local cerrar
	local function alternar()
		abre.Visible = not abre.Visible
		if cerrar then cerrar.Visible = abre.Visible end
	end
	boton.Activated:Connect(alternar)
	if celular then
		boton.Position, boton.Size = UDim2.new(1, -10, 0, 2), UDim2.fromOffset(44, 44) -- en la esquina: MAPA va debajo
		cerrar = boton:Clone() -- la X queda justo donde estaba el "?"
		cerrar.Name, cerrar.Text, cerrar.BackgroundTransparency, cerrar.Visible = "Cerrar", "X", 0, false
		cerrar.Parent = marco.Parent
		cerrar.Activated:Connect(alternar)
	end
	UIS.InputBegan:Connect(function(i, procesado)
		if not procesado and i.KeyCode == Enum.KeyCode.H then alternar() end
	end)
end

-- luces en el piso, desde la cámara de la reina hasta la superficie
local function luces(colonia)
	local carpeta = crear("Folder", { Name = "Guia" }, workspace)
	local rayo = RaycastParams.new()
	rayo.FilterType = Enum.RaycastFilterType.Include
	rayo.FilterDescendantsInstances = { workspace:WaitForChild("Mundo"), workspace.Terrain }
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
	local tactil = UIS.PreferredInput == Enum.PreferredInput.Touch
	ayuda(gui, tactil)
	local mision = panel({ Name = "Mision", Position = UDim2.new(0, 10, 0, 42), Size = UDim2.new(0.2, 0, 0, 0), BackgroundTransparency = 0.45 }, gui)
	crear("UISizeConstraint", { MinSize = Vector2.new(140, 0), MaxSize = Vector2.new(210, math.huge) }, mision)
	local titulo = texto({ Size = UDim2.fromScale(1, 0), AutomaticSize = Enum.AutomaticSize.Y, Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = Color3.fromRGB(255, 205, 110), LayoutOrder = 1 }, mision)
	local cuerpo = texto({ Size = UDim2.fromScale(1, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2, TextSize = if tactil then 13 else 12 }, mision)
	if tactil then titulo.TextSize = 11 end

	local function raiz()
		local h = jugador.Character and jugador.Character:FindFirstChildOfClass("Humanoid")
		return if h and h.Health > 0 then jugador.Character:FindFirstChild("HumanoidRootPart") else nil
	end
	local function forma() return jugador:GetAttribute("Forma") or 1 end
	local function costo() return Config.FORMAS[2].costo end
	local pasos = {
		{ t = function()
				local floja = workspace.Mundo:FindFirstChild("TierraFloja")
				if floja and floja:FindFirstChild("salida" .. jugador:GetAttribute("Colonia")) then return "La salida está tapada: acércate y muerde la tierra clara" end
				return "Sal del nido: sigue las luces"
			end,
			listo = function() local r = raiz() return r and r.Position.Y > -5 end },
		{ t = function() return ("Junta ADN: %s de %d\nMuerde bichos o enemigas"):format(Config.adnTexto(jugador:GetAttribute("ADN") or 0), costo()) end,
			listo = function() return forma() > 1 or (jugador:GetAttribute("ADN") or 0) >= costo() end },
		{ t = function() return if tactil then "¡Ya puedes crecer! Toca EVOLUCIONAR" else "¡Ya puedes crecer! Presiona T" end,
			listo = function() return forma() > 1 end },
		{ t = function()
				local quien = Config.JUGABLES[1]
				for _, j in Config.JUGABLES do if j.id == jugador:GetAttribute("Especie") then quien = j end end
				return (if tactil then "Toca el botón redondo: tu habilidad\n" else "Presiona E: tu habilidad\n") .. quien.hace
			end,
			dura = 40,
			listo = function() return (jugador:GetAttribute("LabEspera1") or 0) > workspace:GetServerTimeNow() end },
		{ t = function() return "Cuando mueras puedes escoger otra hormiga: hay " .. #Config.JUGABLES .. " y cada una pelea distinto" end,
			dura = 9, listo = function() return false end },
		{ t = function() return "Entra al nido enemigo y muerde a su reina" end,
			dura = 20, -- ya la leíste: no se queda estorbando toda la partida
			listo = function()
				local r = raiz()
				return r and (r.Position - Config.punto(3 - jugador:GetAttribute("Colonia"), Config.REINA.i, Config.REINA.k, Config.REINA.capa)).Magnitude < 45
			end },
	}
	task.spawn(function()
		local guia = luces(jugador:GetAttribute("Colonia"))
		for n, p in pasos do
			titulo.Text = ("MISIÓN %d DE %d"):format(n, #pasos)
			local desde = os.clock()
			while not p.listo() and os.clock() - desde < (p.dura or math.huge) do
				cuerpo.Text = p.t()
				task.wait(0.2)
			end
			if n == 1 then guia:Destroy() end
		end
		mision:Destroy()
	end)
end

return Tutorial
