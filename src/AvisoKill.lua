-- ModuleScript en ReplicatedStorage. El aviso de kill: calavera de hormiga, la especie que mataste y un cuadrito KILL por cada una.
-- Va abajo y a la izquierda del centro, para no tapar a tu hormiga ni a la que muerdes. Lo enciende Cliente cuando el servidor manda "Kill".
-- Los cuadritos se alinean a la derecha y crecen hacia la izquierda. Sin sonido (yona lo verá después).
local RS = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Config = require(RS:WaitForChild("Config"))
local Dibujitos = require(RS:WaitForChild("Dibujitos"))

local DURA = 1.5 -- segundos desde la última kill
local CABEN = 4 -- cuadritos a la vista; de ahí en adelante el último dice KILL x2, x3...
local HUESO, OSCURO, DORADO = Color3.fromRGB(245, 239, 224), Color3.fromRGB(28, 24, 22), Color3.fromRGB(255, 197, 40)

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

-- gui: un ScreenGui solo para esto. tactil: si se juega con el dedo. Regresa { kill(id de la especie), quitar() }
function AvisoKill.crear(gui, tactil)
	local r = {}
	local caja = crear("Frame", { Name = "Aviso", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1), Visible = false }, gui)
	local calavera = crear("Frame", { Name = "Calavera", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5) }, caja)
	local golpe = crear("UIScale", {}, calavera)
	Dibujitos.pintar("calavera", calavera)
	local nombre = crear("TextLabel", { Name = "Especie", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Font = Enum.Font.GothamBold, TextColor3 = Config.MARCAS.rival, TextStrokeTransparency = 0.3, TextXAlignment = Enum.TextXAlignment.Right }, caja)
	local chico, ancho, alto, letra
	local cuadros, cuantas, vez = {}, 0, 0

	local function acomodar()
		local pantalla = gui.AbsoluteSize
		chico = tactil and pantalla.Y < 500
		local lado = if chico then 36 else 54
		ancho, alto, letra = if chico then 56 else 84, if chico then 22 else 32, if chico then 13 else 19
		local renglon = if chico then 18 else 26
		-- en celular queda arriba de EVOLUCIONAR y de la barra de recurso, entre la misión y tu hormiga
		caja.Size = UDim2.fromOffset((ancho + 4) * CABEN, lado + renglon + alto + 4)
		caja.Position = if chico then UDim2.new(0.5, -pantalla.Y * 0.2, 1, -130) else UDim2.new(0.5, -pantalla.Y * 0.2, 0.76, 0)
		calavera.Size, calavera.Position = UDim2.fromOffset(lado, lado), UDim2.new(1, -ancho / 2, 0, lado / 2)
		nombre.Size, nombre.Position, nombre.TextSize = UDim2.new(1, 0, 0, renglon), UDim2.new(1, 0, 0, lado), if chico then 14 else 20
	end

	local function cuadro()
		local c = crear("Frame", { Name = "Kill", AnchorPoint = Vector2.new(1, 1), BackgroundColor3 = OSCURO, BackgroundTransparency = 0.1, BorderSizePixel = 0, ClipsDescendants = true }, caja)
		crear("Frame", { Name = "Raya", BackgroundColor3 = DORADO, BorderSizePixel = 0, Size = UDim2.new(0, if chico then 4 else 6, 1, 0) }, c)
		crear("TextLabel", { Name = "Texto", Text = "KILL", BackgroundTransparency = 1, Position = UDim2.fromOffset(if chico then 4 else 6, 0), Size = UDim2.new(1, if chico then -4 else -6, 1, 0), Font = Enum.Font.GothamBold, TextSize = letra, TextColor3 = HUESO }, c)
		return c
	end

	function r.quitar()
		vez += 1
		caja.Visible, cuantas = false, 0
		for _, c in cuadros do c:Destroy() end
		table.clear(cuadros)
	end

	function r.kill(id)
		vez += 1
		local esta = vez
		cuantas += 1
		if cuantas == 1 then acomodar() end
		nombre.Text = "Hormiga"
		for _, x in Config.JUGABLES do if x.id == id then nombre.Text = x.corto end end
		if cuantas <= CABEN then
			for n, c in cuadros do -- las de antes se recorren para hacerle lugar
				mover(c, 0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { Position = UDim2.new(1, -(#cuadros - n + 1) * (ancho + 4), 1, 0) })
			end
			local c = cuadro()
			c.Position, c.Size = UDim2.fromScale(1, 1), UDim2.fromOffset(0, alto)
			mover(c, 0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Size = UDim2.fromOffset(ancho, alto) })
			table.insert(cuadros, c)
		else
			cuadros[CABEN].Texto.Text = "KILL x" .. cuantas - CABEN + 1
			cuadros[CABEN].Texto.TextSize = letra - (if chico then 2 else 3)
		end
		local nuevo = cuadros[#cuadros] -- destello dorado que se apaga
		nuevo.BackgroundColor3 = DORADO
		mover(nuevo, 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { BackgroundColor3 = OSCURO })
		caja.Visible = true
		golpe.Scale, calavera.Rotation = 1.7, -14
		mover(golpe, 0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Scale = 1 })
		mover(calavera, 0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Rotation = 0 })
		task.delay(DURA, function()
			if vez ~= esta then return end -- cayó otra: el aviso sigue
			mover(golpe, 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { Scale = 0 })
			for _, c in cuadros do mover(c, 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { Size = UDim2.fromOffset(0, alto) }) end
			task.wait(0.15)
			if vez == esta then r.quitar() end
		end)
	end
	return r
end

return AvisoKill
