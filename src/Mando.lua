-- ModuleScript en ReplicatedStorage. Todo lo del control (Xbox, PlayStation): saber si se está usando, el dibujo de sus botones y moverse
-- por los menús. Con ratón o con el dedo no hace nada.
-- Cada pantalla se apunta con Mando.menu y dice qué botón se marca primero; aquí se cuida que siempre haya uno marcado mientras esté
-- abierta, que sea de la de encima, y que al cerrarse no quede ninguno (con uno marcado, la palanca mueve el menú y no a la hormiga).
-- En la partida: RT morder, LT y LB habilidades, A saltar, Y evolucionar, cruz arriba la ayuda (Cliente, LabCliente y Tutorial).
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local K = Enum.KeyCode
local Mando = {}
Mando.MORDER, Mando.EVOLUCIONAR, Mando.AYUDA, Mando.MAPA = K.ButtonR2, K.ButtonY, K.DPadUp, K.DPadDown
Mando.HABILIDAD = { K.ButtonL2, K.ButtonL1 }
Mando.SALTAR, Mando.ATRAS = K.ButtonA, K.ButtonB

function Mando.activo() return UIS.PreferredInput == Enum.PreferredInput.Gamepad end
-- si la pantalla lleva los botones y medidas de celular. Un celular con control conectado los conserva: la de computadora no cabe ahí
function Mando.tactil()
	if UIS.PreferredInput == Enum.PreferredInput.Touch then return true end
	return Mando.activo() and UIS.TouchEnabled and workspace.CurrentCamera.ViewportSize.Y < 500
end
-- en consola se juega lejos de la tele: lo que se lee jugando crece
function Mando.escala() return if GuiService:IsTenFootInterface() then 1.3 else 1 end

-- cómo se llama un botón en el control que traes: RT o R2, A o X
local PLAY = { ButtonA = "X", ButtonB = "CÍRCULO", ButtonX = "CUADRADO", ButtonY = "TRIÁNGULO", ButtonR2 = "R2", ButtonL2 = "L2", ButtonR1 = "R1", ButtonL1 = "L1" }
local XBOX = { ButtonA = "A", ButtonB = "B", ButtonX = "X", ButtonY = "Y", ButtonR2 = "RT", ButtonL2 = "LT", ButtonR1 = "RB", ButtonL1 = "LB" }
local CRUZ = { DPadUp = "ARRIBA", DPadDown = "ABAJO" }
local function deCual() -- qué control es. Cambia si conectas otro
	local ok, t = pcall(function() return UIS:GetStringForKeyCode(K.ButtonA) end)
	return if ok and t == "ButtonCross" then "play" else "xbox"
end
function Mando.nombre(tecla) return CRUZ[tecla.Name] or (if deCual() == "play" then PLAY else XBOX)[tecla.Name] or tecla.Name end

---------------------------------------------------------------- lo que cambia al tomar o soltar el control
local avisar = {} -- [objeto] = qué hacer
local modo -- lo último que se pintó
-- llama a f(si se usa el control) ahora y cada vez que cambie, mientras "objeto" exista
function Mando.alCambiar(objeto, f)
	avisar[objeto] = avisar[objeto] or {}
	table.insert(avisar[objeto], f)
	f(Mando.activo())
end
-- el dibujo de un botón, el que da Roblox para ese control. Solo se ve si se usa el control
function Mando.icono(padre, tecla, props)
	local i = Instance.new("ImageLabel")
	i.Name, i.BackgroundTransparency, i.ScaleType, i.ZIndex = "BotonControl", 1, Enum.ScaleType.Fit, 10
	for k, v in props do i[k] = v end
	local l = Instance.new("TextLabel") -- si Roblox no tiene el dibujo, su nombre
	l.BackgroundTransparency, l.Size, l.Font, l.TextScaled, l.TextColor3, l.TextStrokeTransparency, l.ZIndex = 1, UDim2.fromScale(1, 1), Enum.Font.GothamBold, true, Color3.new(1, 1, 1), 0.3, i.ZIndex
	l.Parent = i
	i.Parent = padre
	Mando.alCambiar(i, function(si)
		i.Visible = si
		if not si then return end
		local ok, img = pcall(function() return UIS:GetImageForKeyCode(tecla) end)
		i.Image = if ok and type(img) == "string" then img else ""
		l.Text = if i.Image == "" then Mando.nombre(tecla) else ""
	end)
	return i
end

---------------------------------------------------------------- menús
local menus = {}
-- opc: gui (al borrarse, se olvida), orden (gana el más alto), abierto(), primero() = el botón que se marca, atras() = lo que hace B,
-- tambien(o) = si vale un botón de otra pantalla, espera = segundos antes de marcar (que un salto no escoja por ti)
function Mando.menu(opc)
	table.insert(menus, opc)
	Mando.arrancar()
end
-- que la palanca no se salga de este cuadro
function Mando.encerrar(f)
	f.SelectionGroup = true
	for _, d in { "Up", "Down", "Left", "Right" } do f["SelectionBehavior" .. d] = Enum.SelectionBehavior.Stop end
end
local function deEncima()
	local mejor
	for n = #menus, 1, -1 do
		local m = menus[n]
		if not m.gui:IsDescendantOf(game) then table.remove(menus, n)
		elseif m.abierto() then
			if os.clock() - (m.visto or -9) > 0.5 then m.desde = os.clock() end -- recién abierto; estar debajo de otro no cuenta
			m.visto = os.clock()
			if not mejor or m.orden > mejor.orden then mejor = m end
		end
	end
	return mejor
end
-- si hay un menú abierto: los botones del control son para él, no para la hormiga
function Mando.enMenu() return deEncima() ~= nil end
local function seVe(o)
	while o and not o:IsA("LayerCollector") do
		if o:IsA("GuiObject") and not o.Visible then return false end
		o = o.Parent
	end
	return o ~= nil and o.Enabled
end

local actual, puse = nil, false
local function cuidar()
	local como = if Mando.activo() then deCual() else "no"
	if como ~= modo then
		modo = como
		for o, fs in avisar do for _, f in fs do task.spawn(f, como ~= "no") end end
	end
	for o in avisar do if not o:IsDescendantOf(game) then avisar[o] = nil end end
	if como == "no" then
		if puse then GuiService.SelectedObject, puse, actual = nil, false, nil end
		return
	end
	if GuiService.MenuIsOpen then return end -- el menú de Roblox
	local m = deEncima()
	if m ~= actual then actual, GuiService.SelectedObject = m, nil end
	local o = GuiService.SelectedObject
	if not m then
		if o then GuiService.SelectedObject = nil end
		return
	end
	if o and seVe(o) and (o:IsDescendantOf(m.gui) or (m.tambien and m.tambien(o))) then return end
	if os.clock() - m.desde < (m.espera or 0) then
		if o then GuiService.SelectedObject = nil end
		return
	end
	local b = m.primero()
	if b and seVe(b) then GuiService.SelectedObject, puse = b, true elseif o then GuiService.SelectedObject = nil end
end

-- el botón marcado lleva una orilla blanca, gruesa, con su sombra
function Mando.otraVez() if puse then GuiService.SelectedObject = nil end end -- cambió lo que enseña el menú: que marque otra vez el primero
local function marca()
	local pantallas = Players.LocalPlayer:WaitForChild("PlayerGui")
	local f = Instance.new("Frame")
	f.Name, f.BackgroundTransparency, f.Position, f.Size = "Marcado", 1, UDim2.fromOffset(2, 2), UDim2.new(1, -4, 1, -4)
	for n, x in { { Color3.fromRGB(18, 13, 10), 7 }, { Color3.new(1, 1, 1), 4 } } do
		local capa = Instance.new("Frame")
		capa.BackgroundTransparency, capa.Size, capa.ZIndex, capa.Parent = 1, UDim2.fromScale(1, 1), n, f
		local s = Instance.new("UIStroke")
		s.Color, s.Thickness, s.LineJoinMode, s.Parent = x[1], x[2], Enum.LineJoinMode.Miter, capa
	end
	pantallas.SelectionImageObject = f
end

-- al cambiar de mapa se borran los scripts (CambioCliente), y con ellos podría irse lo que dejaron corriendo: si se detuvo, arranca otra vez
local latido, lazo = -9, nil
function Mando.arrancar()
	if os.clock() - latido < 0.5 then return end
	latido = os.clock()
	GuiService.AutoSelectGuiEnabled = false -- si no, el botón View deja marcado un botón de la pelea y la hormiga ya no camina
	task.spawn(marca)
	if GuiService:IsTenFootInterface() then -- Roblox pide que en consola no salga la ventana del chat
		pcall(function() game:GetService("TextChatService"):FindFirstChildOfClass("ChatWindowConfiguration").Enabled = false end)
	end
	if lazo then lazo:Disconnect() end
	lazo = UIS.InputBegan:Connect(function(i)
		if i.KeyCode ~= Mando.ATRAS or GuiService.MenuIsOpen then return end
		local m = deEncima()
		if m and m.atras then m.atras() end
	end)
	task.spawn(function()
		while true do
			latido = os.clock()
			local ok, e = pcall(cuidar)
			if not ok then warn("Mando: " .. tostring(e)) end
			task.wait(0.1)
		end
	end)
end

return Mando
