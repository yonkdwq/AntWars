-- ModuleScript de ReplicatedStorage. Las tarjetas para escoger hormiga, por grupo (Config.GRUPOS), y las de las cuatro castas.
-- Las usan Equipo (al entrar) y Renacer (al morir). Solo dibuja: el servidor decide.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS:WaitForChild("Config"))
local Equipos = require(RS:WaitForChild("Equipos"))
local Bloques = require(RS:WaitForChild("Bloques"))
local crear, letra = Bloques.crear, Bloques.letra
local yo = Players.LocalPlayer
local C = Color3.fromHex
-- orilla y adentro de la tarjeta: normal, elegida, y la que no se puede
local NORMAL, ELEGIDA, CERRADA = { C("3A302A"), C("46392F") }, { C("FFCD6E"), C("6A4A26") }, { C("3A302A"), C("2C2622") }
local BLANCO, SOMBRA = Color3.new(1, 1, 1), Color3.fromRGB(110, 105, 100)
local ElegirHormiga = {}

function ElegirHormiga.datos(id)
	for _, x in Config.JUGABLES do if x.id == id then return x end end
	return nil
end
-- si ya hay 3 iguales en ese equipo, sin contarte
function ElegirHormiga.llena(colonia, id) return Equipos.traen(colonia, id, yo) >= Config.IGUALES end

-- la figura quieta: Roblox la dibuja una sola vez, así que no pesa. acerca = 1 la llena, menos la hace ver más chica
local function retrato(id, padre, props, acerca)
	local v = crear("ViewportFrame", { Name = "Retrato", BackgroundTransparency = 1, Ambient = Color3.fromRGB(215, 210, 200), LightColor = Color3.fromRGB(255, 248, 235), LightDirection = Vector3.new(-1, -1.5, -0.6), ZIndex = 2 }, padre)
	for k, p in props do v[k] = p end
	task.spawn(function()
		local figuras = RS:WaitForChild("Figuras", 30)
		local f = figuras and figuras:WaitForChild(id, 10)
		if not f or not v.Parent then return end
		local m = f:Clone()
		m.Parent = v
		local medio, tam = m:GetBoundingBox()
		local cam = crear("Camera", { FieldOfView = 30 }, v)
		local lejos = tam.Magnitude * 1.18 / acerca
		cam.CFrame = CFrame.lookAt(medio.Position + Vector3.new(0.62, 0.55, -0.72).Unit * lejos, medio.Position)
		v.CurrentCamera = cam
	end)
	return v
end

-- una tarjeta vacía. e: escala de la pantalla. Regresa { caja, adentro, color(cual) }
local function tarjeta(padre, props, e, alTocar)
	local p = math.max(2, math.round(3 * e))
	local caja = crear("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, BorderSizePixel = 0 }, padre)
	for k, v in props do caja[k] = v end
	local orilla = Bloques.fondo(caja, p, NORMAL[1])
	local adentro = crear("Frame", { Name = "Adentro", BackgroundTransparency = 1, ClipsDescendants = true, Position = UDim2.fromOffset(p, p), Size = UDim2.new(1, -2 * p, 1, -2 * p) }, caja)
	local fondo = Bloques.fondo(adentro, p, NORMAL[2])
	caja.Activated:Connect(alTocar)
	return { caja = caja, adentro = adentro, color = function(par) orilla(par[1]) fondo(par[2]) end }
end

-- las hormigas de un grupo. columnas: cuántas de ancho; nil = todas en una fila, que se desliza de lado
-- opc: e, ancho y alto de cada tarjeta, letra, columnas, alTocar(id). Regresa { marco, pintar(elegida, colonia) }
function ElegirHormiga.lista(padre, props, grupo, opc)
	local e, tarjetas = opc.e, {}
	local sep = math.round(6 * e)
	local marco = crear("ScrollingFrame", { Name = "Hormigas", BackgroundTransparency = 1, BorderSizePixel = 0, Selectable = false, CanvasSize = UDim2.new(), ScrollBarThickness = math.round(4 * e), ScrollBarImageColor3 = Bloques.DORADO,
		AutomaticCanvasSize = if opc.columnas then Enum.AutomaticSize.Y else Enum.AutomaticSize.X, ScrollingDirection = if opc.columnas then Enum.ScrollingDirection.Y else Enum.ScrollingDirection.X }, padre)
	for k, v in props do marco[k] = v end
	crear("UIGridLayout", { CellSize = UDim2.fromOffset(opc.ancho, opc.alto), CellPadding = UDim2.fromOffset(sep, sep), SortOrder = Enum.SortOrder.LayoutOrder,
		FillDirection = if opc.columnas then Enum.FillDirection.Horizontal else Enum.FillDirection.Vertical, FillDirectionMaxCells = opc.columnas or 1,
		HorizontalAlignment = if opc.columnas or #grupo > 4 then Enum.HorizontalAlignment.Left else Enum.HorizontalAlignment.Right }, marco)
	for n, id in ipairs(grupo) do
		local x = ElegirHormiga.datos(id)
		if not x then continue end -- está en un grupo, pero fuera del juego
		local t = tarjeta(marco, { Name = id, LayoutOrder = n }, e, function() opc.alTocar(id) end)
		t.retrato = retrato(id, t.adentro, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromScale(0.96, 0.82) }, 1)
		t.nombre = Bloques.quepa(letra(t.adentro, { Name = "Nombre", Text = x.corto, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 2, 1, -math.round(4 * e)), Size = UDim2.new(1, -4, 0, math.ceil(opc.letra * 1.25)), TextSize = opc.letra, ZIndex = 4 }, 1))
		t.lleno = letra(t.adentro, { Name = "Llena", Text = `Ya hay {Config.IGUALES}`, Position = UDim2.fromScale(0, 0.3), Size = UDim2.fromScale(1, 0.25), TextSize = opc.letra, TextColor3 = Bloques.DORADO, ZIndex = 4 })
		tarjetas[id] = t
	end
	local r = { marco = marco }
	function r.pintar(elegida, colonia)
		for id, t in tarjetas do
			local llena = ElegirHormiga.llena(colonia, id)
			t.color(if id == elegida then ELEGIDA elseif llena then CERRADA else NORMAL)
			t.retrato.ImageColor3 = if llena then SOMBRA else BLANCO
			t.lleno.Visible = llena
		end
	end
	return r
end

-- las cuatro castas de una hormiga. opc: e, letra, alTocar(forma). Regresa { marco, poner(id), pintar(elegida, adn) }
function ElegirHormiga.castas(padre, props, opc)
	local e, tarjetas, especie = opc.e, {}, nil
	local marco = crear("Frame", { Name = "Castas", BackgroundTransparency = 1 }, padre)
	for k, v in props do marco[k] = v end
	local cuantas, sep = #Config.FORMAS, math.round(6 * e)
	local r = { marco = marco }
	for n, f in Config.FORMAS do
		local t = tarjeta(marco, { Name = "Casta" .. n, Position = UDim2.new((n - 1) / cuantas, math.round((n - 1) * sep / cuantas), 0, 0), Size = UDim2.new(1 / cuantas, -math.round(sep * (cuantas - 1) / cuantas), 1, 0) }, e, function() opc.alTocar(n) end)
		letra(t.adentro, { Name = "Nombre", Text = f.nombre, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, -math.round(27 * e)), Size = UDim2.new(1, 0, 0, math.round(22 * e)), TextSize = opc.letra, ZIndex = 4 }, 1)
		t.precio = Bloques.quepa(letra(t.adentro, { Name = "Precio", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 4, 1, -math.round(8 * e)), Size = UDim2.new(1, -8, 0, math.round(17 * e)), TextSize = math.round(opc.letra * 0.78), ZIndex = 4 }))
		tarjetas[n] = t
	end
	function r.poner(id)
		if id == especie then return end
		especie = id
		for n, t in tarjetas do
			if t.retrato then t.retrato:Destroy() end
			-- la misma figura, más grande en cada casta
			t.retrato = retrato(id, t.adentro, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.new(1, 0, 1, -math.round(46 * e)) }, 0.5 + 0.12 * n)
		end
	end
	function r.pintar(elegida, adn)
		for n, t in tarjetas do
			local precio = Config.precio(n)
			local alcanza = adn >= precio or n == elegida -- la elegida ya se pagó
			t.color(if n == elegida then ELEGIDA elseif alcanza then NORMAL else CERRADA)
			t.precio.Text = if n == 1 then "Gratis" elseif alcanza then precio .. " ADN" elseif precio > Config.ADN_TOPE then "Solo evolucionando" else `Te faltan {math.ceil((precio - adn) * 4) / 4} ADN`
			t.precio.TextColor3 = if alcanza then Bloques.LILA else C("B8A898")
			if t.retrato then t.retrato.ImageColor3 = if alcanza then BLANCO else SOMBRA end
		end
	end
	return r
end

return ElegirHormiga
