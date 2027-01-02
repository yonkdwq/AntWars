-- Instrucciones dentro del juego: luces que marcan la salida del nido y el botón "?" que abre las láminas. Solo corre en el cliente.
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Config = require(RS.Config)
local Marcador = require(RS:WaitForChild("Marcador"))
local Mando = require(RS:WaitForChild("Mando"))

local Tutorial = {}
local CREMA = Color3.fromRGB(245, 236, 218)

local function crear(clase, props, padre)
	local o = Instance.new(clase)
	for k, v in props do o[k] = v end
	o.Parent = padre
	return o
end
-- el "?" (o la H) abre las láminas del tutorial en plena partida, y la X o la H las cierran
local function ayuda(gui, tactil)
	local celular = tactil and gui.AbsoluteSize.Y < 500
	local boton = crear("TextButton", { Name = "BotonAyuda", Text = "?", Position = UDim2.new(1, -14, 0, 8), AnchorPoint = Vector2.new(1, 0), Size = UDim2.fromOffset(44, 44),
		BackgroundTransparency = 1, TextColor3 = CREMA, Font = Enum.Font.GothamBold, TextSize = 24, ZIndex = 22 }, gui)
	Marcador.cubito(boton, if celular then 4 else 5) -- escalón grande: queda como círculo de cubitos
	if celular then
		boton.Size, boton.TextSize = UDim2.fromOffset(40, 40), 22
		local function colocar() -- en el mismo renglón que las reinas (Marcador), hasta arriba
			local libre = GuiService.TopbarInset
			boton.Position = UDim2.new(1, libre.Max.X - gui.AbsoluteSize.X - 10, 0, 2 - libre.Height)
		end
		colocar()
		gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(colocar)
		GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(colocar)
	end
	Mando.icono(boton, Mando.AYUDA, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, 2), Size = UDim2.fromOffset(24, 24), ZIndex = 23 })
	local cerrar
	local function alternar()
		if cerrar then cerrar() return end
		cerrar = require(RS:WaitForChild("Laminas")).mostrar(function() cerrar = nil end, true)
	end
	boton.Activated:Connect(alternar)
	UIS.InputBegan:Connect(function(i, procesado)
		if procesado then return end
		if i.KeyCode == Enum.KeyCode.H or (i.KeyCode == Mando.AYUDA and not Mando.enMenu()) then alternar() end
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
	local tactil = Mando.tactil()
	ayuda(gui, tactil)
	-- las luces se quitan la primera vez que sales
	task.spawn(function()
		local guia = luces(jugador:GetAttribute("Colonia"))
		while true do
			local h = jugador.Character and jugador.Character:FindFirstChildOfClass("Humanoid")
			local r = h and h.Health > 0 and jugador.Character:FindFirstChild("HumanoidRootPart")
			if r and r.Position.Y > -5 then break end
			task.wait(0.2)
		end
		guia:Destroy()
	end)
end

return Tutorial
