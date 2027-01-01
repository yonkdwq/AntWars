-- ModuleScript de ReplicatedStorage. Las piezas de la pantalla de inicio (Equipo), la de morir (Renacer) y los grupos de amigos
-- (Amigos): bloques oscuros de esquinas en escalón, con un canto más oscuro abajo, y sus letras. Diseño aprobado por yona (v12, 1 ene).
-- Las pantallas que lo usan llevan ZIndexBehavior = Sibling: cada cosa se dibuja encima de la que la contiene.
local Bloques = {}
local C = Color3.fromHex
Bloques.COLOR = {
	oscuro = { C("2B221C"), C("120D0A") }, verde = { C("5C9E42"), C("3D6D2B") }, dorado = { C("FFCD6E"), C("4A2F10") },
	{ C("A53020"), C("6B1C12") }, { C("34578A"), C("20375A") }, -- por colonia: roja y azul
}
Bloques.CREMA, Bloques.DORADO, Bloques.TINTA, Bloques.LILA = C("F5ECDA"), C("FFCD6E"), C("2B211A"), C("D3A7FF")
local APAGADO, LINEA = C("221B16"), C("FFF6E0")

local function crear(clase, props, padre)
	local o = Instance.new(clase)
	for k, v in props do o[k] = v end
	o.Parent = padre
	return o
end
Bloques.crear = crear

function Bloques.pantalla(nombre, orden)
	return crear("ScreenGui", { Name = nombre, ResetOnSpawn = false, DisplayOrder = orden, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, ClipToDeviceSafeArea = false }, game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui"))
end
-- color de un botón que no está elegido: el mismo, tirando al oscuro de los demás
function Bloques.apagar(par) return { APAGADO:Lerp(par[1], 0.62), APAGADO:Lerp(par[2], 0.62) } end

-- la figura: cinco tiras que juntas dejan las esquinas en escalón. p = cuánto mide cada escalón. mete = cuánto se encoge por cada lado
local function tiras(f, p, mete, z)
	local r = {}
	for n, x in { 2, 1, 0, 1, 2 } do
		local lado = x * p + mete
		r[n] = crear("Frame", { Name = "Tira", BorderSizePixel = 0, ZIndex = z,
			Position = UDim2.new(0, lado, if n > 3 then 1 else 0, ({ mete, mete + p, mete + 2 * p, -mete - 2 * p, -mete - p })[n]),
			Size = UDim2.new(1, -2 * lado, if n == 3 then 1 else 0, if n == 3 then -2 * mete - 4 * p else p) }, f)
	end
	return r
end
local function pintar(r, color, transparencia)
	for _, t in r do t.BackgroundColor3, t.BackgroundTransparency = color, transparencia or 0 end
end
-- fondo plano con esa figura, sin canto: para cuadros y placas
function Bloques.fondo(f, p, color, transparencia)
	f.BackgroundTransparency = 1
	local r = tiras(f, p, 0, 0)
	pintar(r, color, transparencia)
	return function(otro, t) pintar(r, otro, t) end
end

-- un bloque con canto. Con alTocar es un botón: se hunde al presionarlo. Todo lo que lleve encima va en "cara".
-- opc: p (escalón), canto, color (uno de Bloques.COLOR), alTocar. Regresa { caja, cara, color(par), linea(si) }
function Bloques.bloque(padre, props, opc)
	local r, p, canto, puesto = {}, opc.p or 4, opc.canto or 5, nil
	local base = { BackgroundTransparency = 1, BorderSizePixel = 0 }
	if opc.alTocar then base.Text, base.AutoButtonColor = "", false end
	for k, v in props do base[k] = v end
	local caja = crear(if opc.alTocar then "TextButton" else "Frame", base, padre)
	local sombra = tiras(caja, p, 0, 0)
	local cara = crear("Frame", { Name = "Cara", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, -canto), ZIndex = 1 }, caja)
	local frente = tiras(cara, p, 0, 0)
	local raya
	r.caja, r.cara = caja, cara
	function r.color(par)
		if puesto == par then return end
		puesto = par
		pintar(sombra, par[2])
		pintar(frente, par[1])
		if raya then pintar(raya, par[1]) end
	end
	-- línea clara por dentro de la orilla, sin que el botón cambie de tamaño: es el elegido
	function r.linea(si)
		if si and not raya then raya = tiras(cara, p, opc.grueso or 2, 1) end
		if not raya then return end
		pintar(frente, if si then LINEA else puesto[1])
		pintar(raya, puesto[1])
	end
	r.color(opc.color or Bloques.COLOR.oscuro)
	if opc.alTocar then
		local function hundir(si) cara.Position = UDim2.fromOffset(0, if si then canto - 1 else 0) end
		caja.MouseButton1Down:Connect(function() hundir(true) end)
		caja.MouseButton1Up:Connect(function() hundir(false) end)
		caja.MouseLeave:Connect(function() hundir(false) end)
		caja.Activated:Connect(opc.alTocar)
	end
	return r
end

-- letras. sombra = cuántos pixeles baja su sombra: solo para las que van directo sobre el mapa
local sombras = setmetatable({}, { __mode = "k" }) -- [letra] = su sombra, para que se encojan juntas
function Bloques.letra(padre, props, sombra)
	local base = { BackgroundTransparency = 1, BorderSizePixel = 0, Font = Enum.Font.GothamBold, TextColor3 = Bloques.CREMA, TextSize = 14, Text = "", ZIndex = 2 }
	for k, v in props do base[k] = v end
	local l = crear("TextLabel", base, padre)
	if sombra then
		local s = l:Clone()
		s.Name, s.ZIndex, s.TextColor3, s.TextTransparency, s.RichText = "Sombra", base.ZIndex - 1, Color3.new(0, 0, 0), 0.45, false
		s.Position += UDim2.fromOffset(0, sombra)
		s.Parent = padre
		sombras[l] = s
		l:GetPropertyChangedSignal("Text"):Connect(function() s.Text = l.Text end)
		l:GetPropertyChangedSignal("Position"):Connect(function() s.Position = l.Position + UDim2.fromOffset(0, sombra) end)
		l:GetPropertyChangedSignal("Size"):Connect(function() s.Size = l.Size end)
	end
	return l
end
-- un nombre larguísimo, recortado para que no empuje a lo demás
function Bloques.corto(nombre)
	if (utf8.len(nombre) or 0) <= 14 then return nombre end
	return nombre:sub(1, utf8.offset(nombre, 14) - 1) .. "…"
end
-- que un texto más largo que su lugar se encoja en vez de salirse
function Bloques.quepa(l, tope)
	for _, x in { l, sombras[l] } do
		x.TextScaled = true
		crear("UITextSizeConstraint", { MaxTextSize = tope or l.TextSize }, x)
	end
	return l
end

return Bloques
