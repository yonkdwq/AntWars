-- ModuleScript en ServerScriptService. Todos los hongos que brillan salen de aquí, cada uno con el color de su
-- lugar: el del nido o el del desvío. Diseños de Codex: "grande" (el de la cueva) y "chico" (el de las veredas).
local Hongos = {}
local V = Vector3.new
local rayo, op = RaycastParams.new(), OverlapParams.new()
rayo.FilterType, op.FilterType = Enum.RaycastFilterType.Include, Enum.RaycastFilterType.Include

-- busca dónde plantar el pie sin que quede media base en el aire a la orilla de un escalón: prueba el lugar
-- pedido y luego alrededor, hasta 4 studs. Si nada está parejo, lo hunde hasta la esquina más baja
local function asiento(pos, medio, alto)
	rayo.FilterDescendantsInstances, op.FilterDescendantsInstances = { workspace.Mundo }, { workspace.Mundo }
	local function mirar(x, z)
		local menor, mayor = math.huge, -math.huge
		for _, e in { { 0, 0 }, { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } } do
			local t = workspace:Raycast(pos + V(x + e[1] * medio, 2.5, z + e[2] * medio), V(0, -14, 0), rayo)
			if not t then return nil end
			menor, mayor = math.min(menor, t.Position.Y), math.max(mayor, t.Position.Y)
		end
		return menor, mayor
	end
	for radio = 0, 4 do
		for n = 0, if radio == 0 then 0 else 11 do
			local a = n * math.pi / 6
			local x, z = math.cos(a) * radio, math.sin(a) * radio
			local menor, mayor = mirar(x, z)
			if menor and mayor - menor < 0.3 and math.abs(menor - pos.Y) < 3.5 then
				local libre = #workspace:GetPartBoundsInBox(CFrame.new(pos.X + x, mayor + 0.4 + alto / 2, pos.Z + z), V(medio * 2, alto, medio * 2), op) == 0
				if libre then return V(pos.X + x, menor, pos.Z + z) end
			end
		end
	end
	local menor = mirar(0, 0)
	return if menor and pos.Y - menor < 3.5 then V(pos.X, menor, pos.Z) else pos
end

-- base: CFrame en el piso; s: tamaño; brillo: color del lugar.
-- Devuelve la lámina que brilla (ahí va la luz) y las piezas que pueden volverse sólidas
local function armador(padre, base, s)
	local solidas = {}
	return function(nombre, x, y, z, w, h, d, color, solida)
		local p = Instance.new("Part")
		p.Name = nombre
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.Material = Enum.Material.SmoothPlastic
		p.Size, p.CFrame, p.Color = V(w, h, d) * s, base * CFrame.new(V(x, y, z) * s), color
		p.Parent = padre
		if solida then table.insert(solidas, p) end
		return p
	end, solidas
end

-- sombrero en tres pisos con las esquinas recortadas y la luz bajo el borde. Mide 2.9 x tamaño de alto
function Hongos.grande(padre, base, s, brillo)
	base = base.Rotation + asiento(base.Position, 0.6 * s, 1.6 * s)
	local bloque, solidas = armador(padre, base, s)
	local h, sat, v = brillo:ToHSV()
	local tapa = Color3.fromHSV(h, sat, v * 0.7)
	local claro = tapa:Lerp(brillo:Lerp(Color3.fromHex("FFE9C0"), 0.35), 0.45)
	-- la raíz sigue 2.2 studs bajo el piso: en las rampas los cubitos dejan escalones y se veía el hueco
	local raiz = 2.2 / s
	bloque("Base", 0, 0.21 - raiz / 2, 0, 0.92, 0.68 + raiz, 0.84, Color3.fromHex("B9936A"), true)
	bloque("Pie", 0.04, 0.87, 0, 0.68, 0.92, 0.64, Color3.fromHex("D8BB8C"), true)
	bloque("Pie", 0.13, 1.55, 0, 0.52, 0.62, 0.54, Color3.fromHex("F0DBB4"), true)
	local copa = bloque("Copa", 0.13, 1.85, 0, 1.82, 0.22, 1.72, brillo:Lerp(Color3.new(), 0.1))
	copa.Material = Enum.Material.Neon
	bloque("Sombrero", 0.13, 2.09, 0, 2.46, 0.34, 1.62, tapa, true)
	bloque("Sombrero", 0.13, 2.08, 0, 1.66, 0.31, 2.32, tapa, true)
	bloque("Sombrero", 0.13, 2.39, 0, 1.89, 0.35, 1.83, tapa:Lerp(claro, 0.52), true)
	bloque("Sombrero", 0.19, 2.69, 0.04, 1.17, 0.32, 1.09, claro, true)
	if s > 1 then
		local mota = brillo:Lerp(Color3.fromHex("FFF1D0"), 0.75)
		bloque("Mota", -0.15, 2.86, 0.14, 0.32, 0.06, 0.31, mota)
		bloque("Mota", 0.84, 2.58, -0.55, 0.23, 0.06, 0.26, mota)
	end
	return copa, solidas
end

-- hongo de vereda, de dos pisos. Los verdes salen más anchos y bajos. Mide 2.6 x tamaño de alto
function Hongos.chico(padre, base, s, brillo)
	base = base.Rotation + asiento(base.Position, 0.35 * s, 1.4 * s)
	local bloque, solidas = armador(padre, base, s)
	local verde = brillo.G > brillo.R and brillo.B < brillo.R
	local ancho, alto = if verde then 2.15 else 1.95, if verde then 1.68 else 1.95
	bloque("Pie", 0, alto / 2 - 0.1, 0, 0.54, alto + 0.27, 0.54, Color3.fromRGB(222, 210, 182), true)
	local copa = bloque("Copa", 0, alto, 0, ancho - 0.28, 0.24, 1.42, brillo:Lerp(Color3.new(), 0.12))
	copa.Material = Enum.Material.Neon
	bloque("Sombrero", 0, alto + 0.32, 0, ancho, 0.42, 1.68, brillo:Lerp(Color3.fromHex("45382F"), 0.42), true)
	bloque("Sombrero", 0.08, alto + 0.7, 0, ancho * 0.68, 0.39, 1.25, brillo:Lerp(Color3.fromHex("5A4836"), 0.22), true)
	if s > 1 then
		bloque("Mota", -0.21, alto + 0.92, 0.16, 0.38, 0.07, 0.41, brillo:Lerp(Color3.fromHex("FFF1C4"), 0.6))
	end
	return copa, solidas
end

return Hongos
