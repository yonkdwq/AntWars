-- Tarjetas para escoger especie, con su dibujo y cuántas personas de tu colonia ya la traen.
-- ModuleScript de ReplicatedStorage; lo usan Equipo (al entrar) y Renacer (al morir). Solo dibuja: el servidor decide.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS:WaitForChild("Config"))
local yo = Players.LocalPlayer

local DORADO, CAFE = Color3.fromRGB(255, 205, 110), Color3.fromRGB(58, 48, 42)
local ElegirHormiga = {}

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
local function retrato(id, padre)
	local v = crear("ViewportFrame", { Name = "Retrato", BackgroundTransparency = 1, Position = UDim2.fromScale(0.04, 0.02), Size = UDim2.fromScale(0.92, 0.66), Ambient = Color3.fromRGB(165, 160, 150), LightColor = Color3.fromRGB(255, 245, 225), LightDirection = Vector3.new(-1, -1.5, -0.6) }, padre)
	task.spawn(function()
		local figuras = RS:WaitForChild("Figuras", 30)
		local f = figuras and figuras:WaitForChild(id, 10)
		if not f or not v.Parent then return end
		local m = f:Clone()
		m.Parent = v
		local medio, tam = m:GetBoundingBox()
		local cam = crear("Camera", { FieldOfView = 30 }, v)
		local lejos = tam.Magnitude * 1.18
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
		b.Activated:Connect(function() if r.poner(x.id) and opc.alTocar then opc.alTocar(x.id) end end)
	end
	for _, o in marco:GetDescendants() do if o:IsA("GuiObject") then o.ZIndex += opc.z or 0 end end
	r.pintar()
	return r
end

return ElegirHormiga
