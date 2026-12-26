-- ModuleScript en ReplicatedStorage. El aviso de kill: arriba la especie que mataste y una fichita de tierra con calavera de hormiga por cada una.
-- Si ayudaste y otra la remató, la misma fichita con pinzas y ASSIST. Van juntas en la fila, en el orden en que cayeron.
-- Mismos cafés y dorado que las tarjetas de escoger hormiga. Lo enciende Cliente cuando el servidor manda "Kill".
-- En compu va abajo y a la izquierda de la mira; en celular, abajito del recuadro de la misión. La más nueva queda a la derecha y las otras se recorren a la izquierda. Sin sonido (yona lo verá después).
local RS = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Config = require(RS:WaitForChild("Config"))
local Dibujitos = require(RS:WaitForChild("Dibujitos"))

local DURA = 1.5 -- segundos desde la última kill
local CABEN = 4 -- fichas a la vista; de ahí en adelante la última dice x2, x3... o, si la nueva es de otro tipo, se va la más vieja
local CAFE, CREMA, DORADO = Color3.fromRGB(58, 48, 42), Color3.fromRGB(245, 236, 218), Color3.fromRGB(255, 205, 110)

local AvisoKill = {}

local function crear(clase, props, padre)
	local o = Instance.new(clase)
	for k, v in props do o[k] = v end
	o.Parent = padre
	return o
end
local function mover(o, segs, estilo, sentido, meta)
	TweenService:Create(o, TweenInfo.new(segs, estilo, sentido), meta):Play()
end

-- gui: un ScreenGui solo para esto. tactil: si se juega con el dedo. Regresa { kill(id de la especie, si fue asistencia), quitar() }
function AvisoKill.crear(gui, tactil)
	local r = {}
	local caja = crear("Frame", { Name = "Aviso", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1), Visible = false }, gui)
	local nombre = crear("TextLabel", { Name = "Especie", BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextColor3 = Config.MARCAS.rival, TextStrokeTransparency = 0, TextXAlignment = Enum.TextXAlignment.Right }, caja)
	local chico, ancho, alto, paso
	local fichas, vez = {}, 0

	local function acomodar()
		local pantalla = gui.AbsoluteSize
		chico = tactil and pantalla.Y < 500
		ancho, alto = if chico then 40 else 72, if chico then 40 else 78
		paso = ancho + (if chico then 5 else 10)
		local renglon = if chico then 18 else 30
		caja.Size = UDim2.fromOffset(paso * CABEN, renglon + alto)
		-- celular: la más nueva empieza donde termina el recuadro de la misión (Tutorial: 10 + 20 % del ancho, de 140 a 210) y debajo de sus renglones
		-- compu: siempre arriba de vida, ADN y EVOLUCIONAR
		caja.Position = if chico then UDim2.fromOffset(10 + math.clamp(pantalla.X * 0.2, 140, 210) + ancho, 178)
			else UDim2.new(0.5, -pantalla.Y * 0.2, 0, math.min(pantalla.Y * 0.78, pantalla.Y - 165))
		nombre.Size, nombre.TextSize = UDim2.new(1, 0, 0, renglon - 4), if chico then 13 else 22
	end

	-- dónde va el centro de la ficha n
	local function lugar(n) return UDim2.new(1, -ancho / 2 - (#fichas - n) * paso, 1, -alto / 2) end

	local function ficha(palabra)
		local f = crear("Frame", { Name = palabra, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(ancho, alto), BackgroundColor3 = CAFE, BackgroundTransparency = 0.1, BorderSizePixel = 0 }, caja)
		crear("UICorner", { CornerRadius = UDim.new(0, 8) }, f)
		crear("UIStroke", { Color = DORADO, Thickness = 2 }, f)
		crear("UIScale", { Name = "Golpe" }, f)
		local lado = if chico then 24 else 48 -- múltiplos de 12, para que los cuadritos salgan parejos
		local c = crear("Frame", { Name = "Calavera", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, if chico then 3 else 6), Size = UDim2.fromOffset(lado, lado) }, f)
		Dibujitos.pintar(if palabra == "KILL" then "calavera" else "pinzas", c)
		local t = crear("TextLabel", { Name = "Texto", Text = palabra, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, if chico then 0 else -2), Size = UDim2.new(1, -4, 0, if chico then 13 else 22), Font = Enum.Font.GothamBold, TextScaled = true, TextColor3 = CREMA }, f)
		crear("UITextSizeConstraint", { MaxTextSize = if chico then 10 else 17, MinTextSize = 6 }, t) -- "ASSIST x2" se encoge para caber
		return f
	end

	function r.quitar()
		vez += 1
		caja.Visible = false
		for _, f in fichas do f:Destroy() end
		table.clear(fichas)
	end

	function r.kill(id, ayuda)
		vez += 1
		local esta = vez
		if #fichas == 0 then acomodar() end
		local palabra = if ayuda then "ASSIST" else "KILL"
		nombre.Text = "Hormiga"
		for _, x in Config.JUGABLES do if x.id == id then nombre.Text = x.corto end end
		local ultima = fichas[#fichas]
		if #fichas == CABEN and ultima.Name == palabra then
			local n = (ultima:GetAttribute("Van") or 1) + 1
			ultima:SetAttribute("Van", n)
			ultima.Texto.Text = palabra .. " x" .. n
		else
			if #fichas == CABEN then table.remove(fichas, 1):Destroy() end
			table.insert(fichas, ficha(palabra))
			for n, f in fichas do -- las de antes se recorren para hacerle lugar
				if n == #fichas then f.Position = lugar(n) else mover(f, 0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { Position = lugar(n) }) end
			end
		end
		local nueva = fichas[#fichas] -- cae de golpe, con un destello dorado que se apaga
		nueva.BackgroundColor3, nueva.Rotation, nueva.Golpe.Scale = DORADO, -10, 1.6
		mover(nueva, 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { BackgroundColor3 = CAFE })
		mover(nueva, 0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Rotation = 0 })
		mover(nueva.Golpe, 0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Scale = 1 })
		caja.Visible = true
		task.delay(DURA, function()
			if vez ~= esta then return end -- cayó otra: el aviso sigue
			for _, f in fichas do mover(f.Golpe, 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { Scale = 0 }) end
			task.wait(0.15)
			if vez == esta then r.quitar() end
		end)
	end
	return r
end

return AvisoKill
