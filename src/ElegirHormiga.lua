-- Las dos pantallas para escoger: primero la especie (con su dibujo y cuántas personas de tu colonia ya la traen) y luego la casta.
-- ModuleScript de ReplicatedStorage; lo usan Equipo (al entrar), Renacer (al morir) y Final (solo especies). Solo dibuja: el servidor decide.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS:WaitForChild("Config"))
local yo = Players.LocalPlayer

local DORADO, CAFE = Color3.fromRGB(255, 205, 110), Color3.fromRGB(58, 48, 42)
local ElegirHormiga = {}
-- se apunta al cargar, antes de tener especie: después LabCliente cambia los números de Config.FORMAS por los de la que traes
local VIDAS = {}
for n, f in Config.FORMAS do VIDAS[n] = f.vida end

local function crear(clase, props, padre)
	local o = Instance.new(clase)
	for k, v in props do o[k] = v end
	o.Parent = padre
	return o
end

function ElegirHormiga.datos(id)
	for _, x in Config.JUGABLES do if x.id == id then return x end end
	return nil
end
-- cuántas personas de esa colonia la traen, sin contarte
function ElegirHormiga.cuantas(colonia, id)
	local n = 0
	for _, j in Players:GetPlayers() do
		if j ~= yo and not j:GetAttribute("Pruebas") and j:GetAttribute("Colonia") == colonia and j:GetAttribute("Especie") == id then n += 1 end
	end
	return n
end

-- la figura quieta: Roblox la dibuja una sola vez, así que no pesa
-- props cambia lo que haga falta del recuadro; acerca = 1 la llena, menos la hace ver más chica
local function retrato(id, padre, props, acerca)
	local v = crear("ViewportFrame", { Name = "Retrato", BackgroundTransparency = 1, Position = UDim2.fromScale(0.04, 0.02), Size = UDim2.fromScale(0.92, 0.66), Ambient = Color3.fromRGB(165, 160, 150), LightColor = Color3.fromRGB(255, 245, 225), LightDirection = Vector3.new(-1, -1.5, -0.6) }, padre)
	for k, p in props or {} do v[k] = p end
	task.spawn(function()
		local figuras = RS:WaitForChild("Figuras", 30)
		local f = figuras and figuras:WaitForChild(id, 10)
		if not f or not v.Parent then return end
		local m = f:Clone()
		m.Parent = v
		local medio, tam = m:GetBoundingBox()
		local cam = crear("Camera", { FieldOfView = 30 }, v)
		local lejos = tam.Magnitude * 1.18 / (acerca or 1)
		cam.CFrame = CFrame.lookAt(medio.Position + Vector3.new(0.62, 0.55, -0.72).Unit * lejos, medio.Position)
		v.CurrentCamera = cam
	end)
	return v
end

-- opc: columnas, alto de cada fila en pixeles, alTocar(id), z (se suma a ZIndex). Regresa { marco, elegida, poner(id), pintar(colonia) }
function ElegirHormiga.crear(padre, props, opc)
	local r = { elegida = nil }
	local marco = crear("Frame", { Name = "Hormigas", BackgroundTransparency = 1 }, padre)
	for k, v in props do marco[k] = v end
	r.marco = marco
	local filas = math.ceil(#Config.JUGABLES / opc.columnas)
	crear("UIGridLayout", { CellSize = UDim2.new(1 / opc.columnas, -6, 1 / filas, -6), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder }, marco)
	local tarjetas, colonia = {}, 1
	function r.pintar(c)
		colonia = c or colonia
		for id, t in tarjetas do
			local n = ElegirHormiga.cuantas(colonia, id)
			t.llena = n >= Config.IGUALES
			t.boton.BackgroundColor3 = if id == r.elegida then Color3.fromRGB(96, 70, 40) else CAFE
			t.boton.BackgroundTransparency = if t.llena then 0.6 else 0.1
			t.borde.Transparency = if id == r.elegida then 0 else 1
			t.retrato.ImageTransparency = if t.llena then 0.65 else 0
			t.cuenta.Text = if t.llena then "LLENA" elseif n > 0 then `{n}/{Config.IGUALES}` else ""
		end
	end
	function r.poner(id)
		if not tarjetas[id] or tarjetas[id].llena then return false end
		r.elegida = id
		r.pintar()
		return true
	end
	for n, x in Config.JUGABLES do
		local b = crear("TextButton", { Name = x.id, Text = "", LayoutOrder = n, BorderSizePixel = 0, AutoButtonColor = false }, marco)
		crear("UICorner", { CornerRadius = UDim.new(0, 8) }, b)
		local nombre = crear("TextLabel", { Text = x.corto, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0.04, 0.97), Size = UDim2.fromScale(0.92, 0.28), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextColor3 = Color3.new(1, 1, 1), TextScaled = true, ZIndex = 2 }, b)
		crear("UITextSizeConstraint", { MaxTextSize = 15 }, nombre)
		tarjetas[x.id] = {
			boton = b, retrato = retrato(x.id, b),
			borde = crear("UIStroke", { Color = DORADO, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, b),
			cuenta = crear("TextLabel", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -5, 0, 3), Size = UDim2.fromOffset(50, 14), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = DORADO, ZIndex = 2 }, b),
		}
		b.Activated:Connect(function()
			if not r.poner(x.id) or not opc.alTocar then return end
			opc.alTocar(x.id)
			if not opc.alPerder then return end
			task.wait(1)
			local mia = Players.LocalPlayer:GetAttribute("Especie")
			if r.elegida == x.id and mia ~= x.id then -- alguien le ganó el último lugar: la pantalla regresa a la que sí trae
				r.elegida = mia
				r.pintar()
				opc.alPerder()
			end
		end)
	end
	for _, o in marco:GetDescendants() do if o:IsA("GuiObject") then o.ZIndex += opc.z or 0 end end
	r.pintar()
	return r
end

---------------------------------------------------------------- castas
-- vida real de esa especie en esa forma: la misma cuenta que hace el servidor en Laboratorio
local function fichaDe(id)
	local especies = RS:FindFirstChild("Especies")
	local m = especies and especies:FindFirstChild(id)
	if not m then return nil end
	local ok, e = pcall(require, m)
	return if ok then e else nil
end
local function vidaDe(e, forma)
	local suya = e and e.formas and e.formas[forma]
	if suya and suya.vida then return suya.vida end
	return math.round(VIDAS[forma] * (e and e.stats and e.stats.vida or 1))
end
-- qué gana al llegar a esa casta, en una línea
local function gana(e, forma)
	if forma == 1 then return "La más frágil. Todavía no tiene habilidad." end
	local nuevas = {}
	for n, h in e and e.habilidades or {} do
		if (h.desde or n + 1) == forma then table.insert(nuevas, h.nombre) end
	end
	local t = table.concat(nuevas, " y ")
	if forma == 2 then return if t ~= "" then "Gana habilidad: " .. t else "Gana su habilidad" end
	return if t ~= "" then "Pega más y gana: " .. t else "Aguanta más y su habilidad es más fuerte"
end

-- opc: alTocar(forma), z. Regresa { marco, elegida, poner(especie), pintar(adn) }. Las que no alcanza el ADN salen con candado
function ElegirHormiga.castas(padre, props, opc)
	local r = { elegida = nil }
	local marco = crear("Frame", { Name = "Castas", BackgroundTransparency = 1 }, padre)
	for k, v in props do marco[k] = v end
	r.marco = marco
	crear("UIGridLayout", { CellSize = UDim2.new(1 / #Config.FORMAS, -6, 1, -6), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder }, marco)
	local z = opc.z or 0
	local tarjetas, especie, adn = {}, nil, 0
	local function renglon(b, y, alto, tope, color, fuente)
		local t = crear("TextLabel", { Text = "", Position = UDim2.new(0, 8, y, 0), Size = UDim2.new(1, -16, alto, 0), BackgroundTransparency = 1, Font = fuente or Enum.Font.GothamBold, TextColor3 = color, TextScaled = true, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 2 + z }, b)
		crear("UITextSizeConstraint", { MaxTextSize = tope }, t)
		return t
	end
	function r.pintar(tiene)
		adn = tiene or adn
		for n, t in tarjetas do
			local precio = Config.precio(n)
			local alcanza = adn >= precio
			t.boton.BackgroundColor3 = if n == r.elegida then Color3.fromRGB(96, 70, 40) else CAFE
			t.boton.BackgroundTransparency = if alcanza then 0.1 else 0.55
			t.borde.Transparency = if n == r.elegida then 0 else 1
			t.precio.Text = if n == 1 then "Gratis" elseif alcanza then precio .. " ADN" elseif precio > Config.ADN_TOPE then "🔒 Evolucionando" else "🔒 " .. precio .. " ADN"
			t.nombre.TextTransparency = if alcanza then 0 else 0.35
			t.vida.TextTransparency, t.gana.TextTransparency = t.nombre.TextTransparency, t.nombre.TextTransparency
			if t.retrato then t.retrato.ImageTransparency = if alcanza then 0 else 0.6 end
		end
	end
	function r.poner(id)
		if id ~= especie then
			especie = id
			local e = fichaDe(id)
			for n, t in tarjetas do
				t.vida.Text = "Vida " .. vidaDe(e, n)
				t.gana.Text = gana(e, n)
				if t.retrato then t.retrato:Destroy() end
				-- la misma figura, más grande en cada casta
				t.retrato = retrato(id, t.boton, { Position = UDim2.fromScale(0.44, 0.02), Size = UDim2.fromScale(0.55, 0.52), ZIndex = 1 + z }, 0.7 + 0.15 * n)
			end
		end
		r.pintar()
	end
	for n, f in Config.FORMAS do
		local b = crear("TextButton", { Name = "Casta" .. n, Text = "", LayoutOrder = n, BorderSizePixel = 0, AutoButtonColor = false, ZIndex = 1 + z }, marco)
		crear("UICorner", { CornerRadius = UDim.new(0, 8) }, b)
		local blanco = Color3.new(1, 1, 1)
		local t = {
			boton = b, borde = crear("UIStroke", { Color = DORADO, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, b),
			nombre = renglon(b, 0.03, 0.16, 20, blanco), vida = renglon(b, 0.26, 0.14, 15, Color3.fromRGB(150, 215, 130)),
			gana = renglon(b, 0.53, 0.28, 14, Color3.fromRGB(235, 225, 210), Enum.Font.GothamMedium), precio = renglon(b, 0.83, 0.14, 16, DORADO),
		}
		t.vida.Size = UDim2.new(0.46, -8, 0.14, 0)
		t.nombre.Text = f.nombre
		tarjetas[n] = t
		b.Activated:Connect(function() if adn >= Config.precio(n) then opc.alTocar(n) end end)
	end
	return r
end

return ElegirHormiga
