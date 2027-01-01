-- Lo que le falta al Roblox de mentiras de prueba-habilidades/stubs.lua para correr pantallas: medidas, colores de verdad y botones.
local U, U2 = {}, {}
local function ud(s, o) return setmetatable({ Scale = s or 0, Offset = o or 0 }, U) end
local function ud2(a, b, c, d) return setmetatable({ X = ud(a, b), Y = ud(c, d) }, U2) end
U2.__add = function(a, b) return ud2(a.X.Scale + b.X.Scale, a.X.Offset + b.X.Offset, a.Y.Scale + b.Y.Scale, a.Y.Offset + b.Y.Offset) end
U2.__eq = function(a, b) return a.X.Scale == b.X.Scale and a.X.Offset == b.X.Offset and a.Y.Scale == b.Y.Scale and a.Y.Offset == b.Y.Offset end
UDim = { new = ud }
UDim2 = { new = ud2, fromScale = function(x, y) return ud2(x, 0, y, 0) end, fromOffset = function(x, y) return ud2(0, x, 0, y) end }
local C3 = {}
local function c3(r, g, b) assert(r and g and b, "color a medias") return setmetatable({ R = r, G = g, B = b }, C3) end
C3.__index = { Lerp = function(a, b, k) return c3(a.R + (b.R - a.R) * k, a.G + (b.G - a.G) * k, a.B + (b.B - a.B) * k) end, ToHSV = function() return 0.1, 0.5, 0.5 end,
	ToHex = function(s) return ("%02X%02X%02X"):format(math.round(s.R * 255), math.round(s.G * 255), math.round(s.B * 255)) end }
C3.__eq = function(a, b) return a.R == b.R and a.G == b.G and a.B == b.B end
Color3.new = function(r, g, b) return c3(r or 0, g or 0, b or 0) end
Color3.fromRGB = function(r, g, b) return c3(r / 255, g / 255, b / 255) end
Color3.fromHex = function(h) h = h:gsub("#", "") assert(#h == 6, h) return c3(tonumber(h:sub(1, 2), 16) / 255, tonumber(h:sub(3, 4), 16) / 255, tonumber(h:sub(5, 6), 16) / 255) end
for _, e in { "MouseButton1Down", "MouseButton1Up", "MouseEnter", "MouseLeave", "CharacterAdded", "GameInvitePromptClosed" } do EVENTOS[e] = 1 end

local GUI = { Frame = 1, TextLabel = 1, TextButton = 1, ScrollingFrame = 1, ViewportFrame = 1, ImageLabel = 1 }
local PROPIOS = { AnchorPoint = { X = 0, Y = 0 }, Visible = true, ZIndex = 1, LayoutOrder = 0, BackgroundTransparency = 0, TextTransparency = 0, Text = "", TextSize = 14, Rotation = 0 }
TAM = { W = 750, H = 311, VW = 844, VH = 390, barra = 58, libre = 100 } -- la pantalla: gui, ventana completa, franja de Roblox
local cero = ud2(0, 0, 0, 0)
local leer, poner = Inst.__index, Inst.__newindex
Inst.__index = function(o, k)
	local p = rawget(o, "__p")
	if p.ClassName == "ScreenGui" then
		if k == "AbsoluteSize" then return { X = TAM.W, Y = TAM.H } end
		if k == "Enabled" and p.Enabled == nil then return true end
	elseif GUI[p.ClassName] then
		if p[k] == nil then
			if k == "Position" or k == "Size" then return cero end
			if PROPIOS[k] ~= nil then return PROPIOS[k] end
			if k == "TextBounds" then return { X = utf8.len(o.Text) * o.TextSize * 0.72, Y = o.TextSize } end
		end
	end
	return leer(o, k)
end
-- los nombres de las cosas de Roblox, para que un error de dedo truene aquí y no en Studio
local VALE = {}
for clase, props in {
	GuiObject = "Name Parent Position Size AnchorPoint Visible ZIndex LayoutOrder BackgroundColor3 BackgroundTransparency BorderSizePixel Active Selectable SelectionGroup SelectionBehaviorUp SelectionBehaviorDown SelectionBehaviorLeft SelectionBehaviorRight ClipsDescendants Rotation AutomaticSize",
	Texto = "Text TextSize Font TextColor3 TextTransparency TextScaled TextWrapped TextXAlignment TextYAlignment RichText TextTruncate LineHeight TextStrokeTransparency TextStrokeColor3",
	TextButton = "AutoButtonColor", ScrollingFrame = "CanvasSize CanvasPosition AutomaticCanvasSize ScrollBarThickness ScrollBarImageColor3 ScrollingDirection ScrollingEnabled",
	ImageLabel = "Image ScaleType", ViewportFrame = "Ambient LightColor LightDirection ImageColor3 ImageTransparency CurrentCamera", ScreenGui = "Name Parent ResetOnSpawn DisplayOrder ZIndexBehavior ClipToDeviceSafeArea Enabled ScreenInsets IgnoreGuiInset",
	UIGridLayout = "Name Parent CellSize CellPadding SortOrder FillDirection FillDirectionMaxCells HorizontalAlignment VerticalAlignment", UIListLayout = "Name Parent Padding SortOrder FillDirection HorizontalAlignment VerticalAlignment",
	UITextSizeConstraint = "Name Parent MaxTextSize MinTextSize",
} do VALE[clase] = {} for n in props:gmatch("%S+") do VALE[clase][n] = true end end
Inst.__newindex = function(o, k, v)
	local p = o.__p
	local c = p.ClassName
	if GUI[c] then
		local si = VALE.GuiObject[k] or (VALE[c] and VALE[c][k]) or (c:sub(1, 4) == "Text" and VALE.Texto[k])
		assert(si, c .. " no tiene " .. tostring(k))
		if k == "Position" or k == "Size" then assert(getmetatable(v) == U2, k .. " sin UDim2") end
		if k == "TextSize" then assert(type(v) == "number" and v == v and v > 0, "TextSize " .. tostring(v)) end
		if k == "Text" then assert(type(v) == "string" or type(v) == "number", "Text " .. tostring(v)) v = tostring(v) end
	elseif VALE[c] then assert(VALE[c][k], c .. " no tiene " .. tostring(k)) end
	if k == "Position" and getmetatable(v) == U2 then
		if p.Position == v then return end
		p.Position = v
	else
		if GUI[c] and p[k] == v then return end
		poner(o, k, v)
	end
	local s = o.__s["@." .. tostring(k)]
	if s then s:Fire() end
end
local GS = servicio("GuiService")
GS.__p.GetGuiInset = function() return { X = 0, Y = TAM.barra }, { X = 0, Y = 0 } end
local function medirPantalla(t)
	TAM = t
	GS.__p.TopbarInset = { Min = { X = t.libre, Y = 0 }, Max = { X = t.W, Y = t.barra }, Height = t.barra }
	workspace.CurrentCamera.ViewportSize = { X = t.VW, Y = t.VH }
	for _, g in game.Players.LocalPlayer.PlayerGui:GetChildren() do local s = g.__s["@.AbsoluteSize"] if s then s:Fire() end end
end
UIS.__p.PreferredInput = Enum.PreferredInput.Touch
UIS.__p.TouchEnabled = true
UIS.__p.GetStringForKeyCode = function(_, k) return k.Name end
UIS.__p.GetImageForKeyCode = function() return "" end
GS.__p.IsTenFootInterface = function() return false end
GS.__p.MenuIsOpen = false

---------------------------------------------------------------- para el navegador
local function texto(t) return '"' .. t:gsub("\\", "\\\\"):gsub('"', '\\"'):gsub("\n", "\\n") .. '"' end
local function json(x)
	if type(x) == "string" then return texto(x) elseif type(x) ~= "table" then return tostring(x) end
	if getmetatable(x) == C3 then return '"#' .. x:ToHex() .. '"' end
	if getmetatable(x) == U2 then return ("[%g,%g,%g,%g]"):format(x.X.Scale, x.X.Offset, x.Y.Scale, x.Y.Offset) end
	if getmetatable(x) == U then return ("[%g,%g]"):format(x.Scale, x.Offset) end
	if x.Name and x.Value then return texto(x.Name) end
	if x.X and x.Y then return ("[%g,%g]"):format(x.X, x.Y) end
	local r = {}
	if #x > 0 or next(x) == nil then for _, v in ipairs(x) do table.insert(r, json(v)) end return "[" .. table.concat(r, ",") .. "]" end
	for k, v in x do table.insert(r, texto(k) .. ":" .. json(v)) end
	return "{" .. table.concat(r, ",") .. "}"
end
local PASAN = { "Position", "Size", "AnchorPoint", "Visible", "ZIndex", "LayoutOrder", "BackgroundColor3", "BackgroundTransparency", "ClipsDescendants", "Text", "TextSize", "Font", "TextColor3", "TextTransparency", "TextScaled", "TextWrapped", "TextXAlignment", "TextYAlignment", "RichText", "TextTruncate", "LineHeight", "ImageColor3", "CellSize", "CellPadding", "Padding", "FillDirection", "FillDirectionMaxCells", "HorizontalAlignment", "SortOrder", "MaxTextSize", "AutomaticCanvasSize", "ScrollBarThickness", "DisplayOrder", "Active" }
local function volcar(o)
	local r = { clase = o.ClassName, nombre = o.Name, hijos = {} }
	for _, k in PASAN do local v = o.__p[k] if v == nil and GUI[o.ClassName] then v = if k == "Position" or k == "Size" then cero else PROPIOS[k] end if v ~= nil then r[k] = v end end
	if o.ClassName == "ViewportFrame" then for _, h in o:GetChildren() do if h.ClassName == "Model" then r.figura = h.Name end end return r end
	for _, h in o:GetChildren() do if GUI[h.ClassName] or h.ClassName:sub(1, 2) == "UI" then table.insert(r.hijos, volcar(h)) end end
	return r
end
local function foto(nombre)
	local pantallas = {}
	for _, g in game.Players.LocalPlayer.PlayerGui:GetChildren() do if g.ClassName == "ScreenGui" and g.Enabled then table.insert(pantallas, volcar(g)) end end
	table.sort(pantallas, function(a, b) return (a.DisplayOrder or 0) < (b.DisplayOrder or 0) end)
	print("FOTO " .. json({ foto = nombre, tam = { W = TAM.W, H = TAM.H, VW = TAM.VW, VH = TAM.VH, barra = TAM.barra, libre = TAM.libre }, pantallas = if #pantallas > 0 then pantallas else { { clase = "nada", hijos = {} } } }))
end
local function buscar(...) -- camino de nombres, a cualquier profundidad
	local o = game.Players.LocalPlayer.PlayerGui
	for _, n in { ... } do
		local r
		local function f(x) for _, h in x:GetChildren() do if h.Name == n then r = r or h end if not r then f(h) end end end
		f(o)
		if not r then return nil end
		o = r
	end
	return o
end
-- toca un botón como lo haría alguien: solo si se ve
local function tocar(...)
	local b = buscar(...)
	assert(b, "no está el botón " .. table.concat({ ... }, " > "))
	local p = b
	while p and p.ClassName ~= "PlayerGui" do
		if GUI[p.ClassName] and not p.Visible or (p.ClassName == "ScreenGui" and not p.Enabled) then error("no se ve el botón " .. table.concat({ ... }, " > ")) end
		p = p.Parent
	end
	b.MouseButton1Down:Fire() b.MouseButton1Up:Fire() b.Activated:Fire()
end
