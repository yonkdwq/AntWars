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

-- Flora de afuera, distinta en cada mapa: solo bocas y veredas. Idea de Codex (PR 51), segunda vuelta dibujada en Blender.
-- La tabla sale de herramientas/flora-exterior/diseno.py: cámbiala allá y vuelve a escribirla, no a mano.
-- { color o "L" (brilla) o false (invisible, solo choca), x, y, z, ancho, alto, fondo, giro, inclina, ladea, true si choca }
-- <flora>
local GRANDES = {
	Desierto = { -- 20 a la vista
		{ "56785A", 0, 3.9, 0, 3.85, 9, 2.6 }, { "56785A", 0, 4.17, 0, 5.92, 7.2, 2.44, 0, 0, 0, true }, { "56785A", 0, 4.44, 0, 7.4, 4.32, 2.28 },
		{ "678A66", -4.07, 9.45, 1.09, 3.02, 7, 2.2, 0.4, 0, 0.62 }, { "678A66", -4.19, 9.62, 1.14, 4.64, 5.6, 2.04, 0.4, 0, 0.62, true }, { "678A66", -4.3, 9.79, 1.19, 5.8, 3.36, 1.88, 0.4, 0, 0.62 },
		{ "61845F", 2.75, 11.03, 0.09, 3.22, 7.6, 2.3, -0.35, 0, -0.3 }, { "61845F", 2.82, 11.25, 0.11, 4.96, 6.08, 2.14, -0.35, 0, -0.3, true }, { "61845F", 2.88, 11.47, 0.13, 6.2, 3.65, 1.98, -0.35, 0, -0.3 },
		{ "86A574", 6.74, 14.01, 1.16, 2.03, 4.6, 1.8, -0.06, 0.09, -0.84 }, { "86A574", 6.84, 14.1, 1.18, 3.12, 3.68, 1.64, -0.06, 0.09, -0.84 }, { "86A574", 6.94, 14.19, 1.19, 3.9, 2.21, 1.48, -0.06, 0.09, -0.84 },
		{ "DDA544", -6.95, 11.87, 2.34, 2.02, 0.7, 2.02, 0.82, -0.28, 0.71 }, { "L", -7.27, 12.25, 2.52, 1.19, 0.66, 1.19, 0.82, -0.28, 0.71 }, { "DDA544", -4.18, 13.03, 1.07, 1.52, 0.53, 1.52, 0.82, -0.28, 0.11 },
		{ "L", -4.29, 13.41, 1.02, 0.89, 0.49, 0.89, 0.82, -0.28, 0.11 }, { "DDA544", 2.66, 15.22, 0.07, 1.92, 0.67, 1.92, 0.13, 0.14, -0.17 }, { "L", 2.75, 15.71, 0.13, 1.13, 0.63, 1.13, 0.13, 0.14, -0.17 },
		{ "DDA544", 8.77, 15.53, 1.41, 1.72, 0.6, 1.72, 0.3, 0.45, -0.84 }, { "L", 9.12, 15.8, 1.43, 1.01, 0.56, 1.01, 0.3, 0.45, -0.84 }, { false, 0, 1, 0, 5, 2, 5, 0, 0, 0, true },
		{ false, 0, 6, 0, 3.5, 10, 3.5, 0, 0, 0, true },
	},
	Sabana = { -- 24 a la vista
		{ "8C7238", 0, 0.7, 0, 3.8, 2.2, 3.8, 0.4 }, { "A89148", 1.59, 3.2, -2, 0.95, 7.09, 0.95, 2.47, 0.58 }, { "96803D", -1.51, 3.8, -1.38, 0.95, 7.7, 0.95, -2.31, 0.38 },
		{ "B79E52", -1.58, 2.7, 2.25, 0.95, 6.54, 0.95, -0.61, 0.73 }, { "A08643", 1.67, 3.4, 1.36, 0.95, 7.04, 0.95, 0.89, 0.45 }, { "A98C45", 1.01, 5.35, -0.2, 0.85, 10.1, 0.85, 1.77, 0.11 },
		{ "BD9F52", 2.5, 12.6, -0.51, 0.72, 5.48, 0.72, 1.77, 0.39 }, { "CDB062", 4.92, 14.48, -1, 0.64, 3.4, 0.64, -1.37, 1.23, 3.14 }, { "8A6248", 3.96, 13.59, -0.55, 0.89, 3.93, 0.81, -0.3, 0, 0.35 },
		{ "A67F5C", 5.52, 13.47, -1.12, 0.89, 3.09, 0.81, 0.2, 0, 0.55 }, { "8A6248", 6.82, 13.32, -1.67, 0.89, 2.24, 0.81, 0.7, 0, 0.75 }, { "A98C45", -0.81, 4.33, -0.9, 0.8, 8.11, 0.8, -2.41, 0.18 },
		{ "BD9F52", -2.09, 10.08, -2.34, 0.68, 4.82, 0.68, -2.41, 0.56 }, { "CDB062", -4.11, 11.58, -4.61, 0.6, 3.98, 0.6, 0.73, 1.34, 3.14 }, { "B8954F", -3.01, 10.67, -3.72, 0.84, 3.7, 0.76, 1.8, 0, 0.35 },
		{ "CDAE6A", -4.5, 10.63, -5.04, 0.84, 2.9, 0.76, 2.3, 0, 0.55 }, { "B8954F", -5.85, 10.57, -6.15, 0.84, 2.11, 0.76, 2.8, 0, 0.75 }, { "A98C45", -0.65, 3.65, 0.76, 0.75, 6.68, 0.75, -0.71, 0.16 },
		{ "BD9F52", -1.6, 8.4, 1.85, 0.64, 3.98, 0.64, -0.71, 0.54 }, { "CDB062", -3.15, 9.65, 3.65, 0.56, 3.16, 0.56, 2.43, 1.33, 3.14 }, { "8A6248", -2.65, 8.76, 2.73, 0.79, 3.47, 0.71, -2.78, 0, 0.35 },
		{ "A67F5C", -4.44, 8.41, 5.14, 0.79, 2.72, 0.71, -2.28, 0, 0.55 }, { "L", -1.6, 9.6, 1.6, 0.6, 0.6, 0.6, 0.6 }, { "L", 3, 7, 2, 0.5, 0.5, 0.5, 0.2 },
		{ false, 0, 1, 0, 5, 2, 5, 0, 0, 0, true }, { false, 0, 6, 0, 3.5, 10, 3.5, 0, 0, 0, true },
	},
	Picnic = { -- 25 a la vista
		{ "648654", 0.25, 3.25, 0, 1.7, 7.2, 1.7, 1.57, 0.08 }, { "74955E", 0.25, 9.35, 0.1, 1.45, 6.7, 1.45, -1.19, 0.09 }, { "567850", 2.06, 1.8, -1.41, 5, 0.7, 2.2, 0.6, 0, 0.42 },
		{ "648654", -2.62, 1.48, -0.65, 5.4, 0.7, 2.2, 2.9, 0, 0.42 }, { "567850", -0.03, 2.04, 2.2, 4.4, 0.7, 2.2, -1.58, 0, 0.42 }, { "EFE7DA", 3.78, 12.5, -1.94, 5.74, 0.8, 2.35, 0.5, 0.3, 0.12 },
		{ "FFFAF0", 1.96, 13.79, -3.53, 5.74, 0.8, 2.35, 1.15, 0.24, 0.3 }, { "EFE7DA", -0.74, 13.72, -3.96, 5.74, 0.8, 2.35, 1.77, 0.09, 0.41 }, { "FFFAF0", -3.02, 14.25, -2.53, 5.74, 0.8, 2.35, 2.37, -0.09, 0.41 },
		{ "EFE7DA", -4.28, 13.25, -0.31, 5.74, 0.8, 2.35, 2.99, -0.24, 0.3 }, { "FFFAF0", -3.76, 13.03, 2.37, 5.74, 0.8, 2.35, -2.64, -0.3, 0.12 }, { "EFE7DA", -1.94, 11.75, 3.97, 5.74, 0.8, 2.35, -1.99, -0.24, -0.06 },
		{ "FFFAF0", 0.76, 11.81, 4.39, 5.74, 0.8, 2.35, -1.37, -0.09, -0.17 }, { "EFE7DA", 3.04, 11.28, 2.96, 5.74, 0.8, 2.35, -0.77, 0.09, -0.17 }, { "FFFAF0", 4.3, 12.28, 0.75, 5.74, 0.8, 2.35, -0.15, 0.24, -0.06 },
		{ "L", 0.1, 13.37, 0.38, 3.64, 1.68, 3.64, 0.5, 0.3 }, { "D6A038", 0.2, 14.04, 0.56, 2.1, 1.26, 2.1, 0.92, 0.28, 0.12 }, { false, 0, 12.7, 0.2, 9.6, 1.3, 9.6, 0.5, 0.3, 0, true },
		{ "648654", -2.05, 5.45, -0.9, 1, 7.15, 1, -1.94, 0.84 }, { "EFE7DA", -5.47, 8.21, 0.09, 2.87, 0.55, 1.75, -1.96, 0.49, 0.23 }, { "FFFAF0", -3.59, 9.24, -0.35, 2.87, 0.55, 1.75, -0.9, 0.15, 0.6 },
		{ "EFE7DA", -2.57, 8.79, -2.23, 2.87, 0.55, 1.75, 0.05, -0.32, 0.51 }, { "FFFAF0", -3.76, 8.05, -3.91, 2.87, 0.55, 1.75, 1.19, -0.49, 0.01 }, { "EFE7DA", -5.64, 7.02, -3.47, 2.87, 0.55, 1.75, 2.24, -0.15, -0.36 },
		{ "FFFAF0", -6.66, 7.47, -1.59, 2.87, 0.55, 1.75, -3.09, 0.32, -0.27 }, { "L", -4.74, 8.41, -2, 1.82, 0.84, 1.82, -1.96, 0.49, 0.11 }, { false, 0, 1, 0, 5, 2, 5, 0, 0, 0, true },
		{ false, 0, 6.5, 0, 3.5, 11, 3.5, 0, 0, 0, true },
	},
	RioSeco = { -- 25 a la vista
		{ "8D8375", -3.1, 1.6, 0.9, 5.6, 4.6, 5, 0.35, 0, 0, true }, { "9C9283", -3.1, 4.1, 0.9, 3.92, 0.9, 3.4, 0.35 }, { "A3937A", 2.9, 1, 1.9, 4.8, 3.4, 4.2, -0.3, 0, 0, true },
		{ "B2A389", 2.9, 2.9, 1.9, 3.36, 0.9, 2.86, -0.3 }, { "776F66", 1.5, 1.3, -3, 5, 4, 3.8, 0.15, 0, 0, true }, { "5F7F55", 0.55, 3.85, 0.1, 1.2, 7.22, 1.2, 1.29, 0.11 },
		{ "6F9160", 0.55, 9.8, 0.3, 1, 6.05, 1, -1.29, 0.13 }, { "5F7F55", 2.3, 5.15, -0.6, 0.9, 8.03, 0.9, 1.85, 0.61 }, { "5F7F55", -1.7, 4.65, -0.9, 0.85, 6.89, 0.85, -2.06, 0.63 },
		{ "5F7F55", -1.6, 5.3, 1.1, 3.6, 0.6, 1.7, -0.6, 0, -0.5 }, { "6F9160", 2.1, 6.4, 1.2, 3.2, 0.6, 1.5, -0.7, 0, 0.5 }, { "8F74C9", 2.98, 13, -0.77, 4.37, 0.88, 3.22, 0.4, 0.32, 0.3 },
		{ "A78DDB", 0.02, 14.1, -2.41, 4.37, 0.88, 3.22, 1.67, 0.1, 0.61 }, { "8F74C9", -2.65, 13.95, -0.08, 4.37, 0.88, 3.22, 2.89, -0.26, 0.49 }, { "A78DDB", -1.39, 12.44, 2.9, 4.37, 0.88, 3.22, -2.09, -0.26, 0.11 },
		{ "8F74C9", 2.14, 12.3, 2.61, 4.37, 0.88, 3.22, -0.87, 0.1, -0.01 }, { "L", 0.3, 13.79, 0.64, 2.08, 1.56, 2.08, 0.82, 0.29, 0.13 }, { false, 0.25, 13.38, 0.52, 7.4, 1.3, 7.4, 0.4, 0.32, 0, true },
		{ "A78DDB", 3.19, 9.12, -2.7, 2.94, 0.6, 2.17, 2.45, 0.39, 0.53 }, { "BBA5E6", 3.08, 9.69, -0.38, 2.94, 0.6, 2.17, -2.64, -0.08, 0.74 }, { "A78DDB", 5.14, 9.07, 0.64, 2.94, 0.6, 2.17, -1.38, -0.45, 0.36 },
		{ "BBA5E6", 6.44, 7.9, -1.01, 2.94, 0.6, 2.17, -0.07, -0.19, -0.11 }, { "A78DDB", 5.37, 8.22, -3.12, 2.94, 0.6, 2.17, 1.09, 0.32, -0.02 }, { "L", 4.83, 9.2, -1.38, 1.4, 1.05, 1.4, 2.34, 0.41, 0.19 },
		{ "8F74C9", -3.6, 7.9, -1.9, 1.7, 1.9, 1.7, 0.5, 0, 0.3 }, { "L", -3.9, 9, -1.9, 0.8, 0.7, 0.8, 0.5, 0, 0.3 }, { false, 0, 1, 0, 5, 2, 5, 0, 0, 0, true },
		{ false, 0, 6, 0, 3.5, 10, 3.5, 0, 0, 0, true },
	},
	Tocon = { -- 22 a la vista
		{ "5A4030", 0, 6, 0, 3.8, 13, 3.8, 0, 0, 0, true }, { "4C3527", 0.4, 0.9, -0.3, 6, 2.6, 5.4, 0.35, 0, 0, true }, { "634735", -0.8, 13, -0.8, 1.7, 4.4, 1.7, 0.1, 0, 0.07 },
		{ "B98F5E", 0.6, 12.55, 0.5, 2.1, 0.5, 2.4 }, { "L", 1.06, 3.02, 2.91, 8.3, 0.6, 3.13, 0.35, -0.07 }, { "L", 1.38, 3.06, 3.78, 4.95, 0.6, 4.99, 0.35, -0.07 },
		{ "7C5341", 1.1, 3.79, 3.03, 9.6, 1.1, 3.48, 0.35, -0.07, 0, true }, { "7C5341", 1.51, 3.69, 4.12, 5.95, 0.86, 5.8, 0.35, -0.07, 0, true }, { "553A2E", 0.97, 4.55, 2.65, 6.14, 0.8, 3.02, 0.35, -0.07 },
		{ "L", -2.22, 6.6, 1.76, 5.7, 0.6, 2.59, -0.9, -0.07 }, { "L", -2.82, 6.63, 2.24, 3.34, 0.6, 4.13, -0.9, -0.07 }, { "8F6A4E", -2.29, 7.37, 1.82, 7, 1.1, 2.88, -0.9, -0.07, 0, true },
		{ "8F6A4E", -3.05, 7.25, 2.42, 4.34, 0.86, 4.8, -0.9, -0.07, 0, true }, { "654738", -2.02, 8.13, 1.6, 4.48, 0.8, 2.5, -0.9, -0.07 }, { "L", 1.67, 9.98, 1.98, 4.1, 0.6, 2.11, 0.7, -0.07 },
		{ "L", 2.07, 10, 2.46, 2.35, 0.6, 3.35, 0.7, -0.07 }, { "A78A66", 1.71, 10.75, 2.03, 5.4, 1.1, 2.34, 0.7, -0.07, 0, true }, { "A78A66", 2.22, 10.62, 2.63, 3.35, 0.86, 3.9, 0.7, -0.07, 0, true },
		{ "L", 0.64, 6.99, -2.59, 4.9, 0.6, 2.27, 2.9, -0.07 }, { "L", 0.8, 7.01, -3.24, 2.84, 0.6, 3.61, 2.9, -0.07 }, { "84604A", 0.66, 7.75, -2.66, 6.2, 1.1, 2.52, 2.9, -0.07, 0, true },
		{ "84604A", 0.86, 7.63, -3.49, 3.84, 0.86, 4.2, 2.9, -0.07, 0, true },
	},
	Pantano = { -- 25 a la vista
		{ "3D4A36", 0.4, 0.6, 0, 6.2, 2.2, 4.6, 0.3, 0, 0, true }, { "56703F", 1.2, 1.8, -0.4, 3.8, 0.6, 3.2, 0.5 }, { "A9B8A0", 0.25, 3.7, 0, 1.6, 6.19, 1.6, 1.57, 0.24, 0, true },
		{ "BCC9B0", 0.5, 8.7, 0, 1.35, 5.8, 1.35, -1.57, 0.15 }, { "L", 0, 11, 0, 8.4, 1.09, 5.46, 0.3, 0.12 }, { "L", 0, 10.92, -0.01, 5.46, 1.09, 8.4, 0.3, 0.12 },
		{ "5B7F74", 0.07, 12.88, 0.22, 6.8, 2.94, 5.04, 0.3, 0.12 }, { "5B7F74", 0.06, 12.75, 0.2, 5.04, 2.94, 6.8, 0.3, 0.12 }, { "86A892", 0.14, 14.92, 0.45, 4.41, 1.93, 4.41, 0.3, 0.12 },
		{ "L", -0.36, 15.81, 1.69, 1.09, 0.42, 1.09, 0.3, 0.12 }, { "L", 1.28, 15.9, 0.44, 0.8, 0.42, 0.8, 0.3, 0.12 }, { "L", -0.39, 16.07, -0.57, 0.67, 0.42, 0.67, 0.3, 0.12 },
		{ false, 0.06, 12.59, 0.18, 6.7, 3, 6.7, 0.3, 0.12, 0, true }, { "A9B8A0", -2.95, 3.7, 1.2, 1, 6.95, 1, -1.24, 0.6 }, { "L", -4.9, 6.3, 1.9, 5.6, 0.73, 3.64, -0.5, 0.22 },
		{ "L", -4.89, 6.25, 1.89, 3.64, 0.73, 5.6, -0.5, 0.22 }, { "5B7F74", -5.03, 7.53, 2.14, 4.54, 1.96, 3.36, -0.5, 0.22 }, { "5B7F74", -5.02, 7.45, 2.13, 3.36, 1.96, 4.54, -0.5, 0.22 },
		{ "86A892", -5.18, 8.87, 2.4, 2.94, 1.29, 2.94, -0.5, 0.22 }, { "A9B8A0", 2.95, 2.6, 1.8, 0.85, 4.98, 0.85, 0.93, 0.81 }, { "L", 4.4, 4.2, 2.9, 3.8, 0.49, 3.42, 1, 0.25 },
		{ "5B7F74", 4.58, 5.03, 3.01, 3.08, 1.33, 2.85, 1, 0.25 }, { "86A892", 4.77, 5.93, 3.14, 1.99, 0.87, 1.99, 1, 0.25 }, { "A9B8A0", 2.4, 4.3, -2.1, 0.8, 7.46, 0.8, 2.51, 0.39 },
		{ "L", 3.3, 7.5, -3.3, 3.4, 0.44, 3.06, 0.6, -0.2 }, { "5B7F74", 3.21, 8.25, -3.43, 2.75, 1.19, 2.55, 0.6, -0.2 }, { false, 0, 1, 0, 5, 2, 5, 0, 0, 0, true },
		{ false, 0, 6, 0, 3.5, 10, 3.5, 0, 0, 0, true },
	},
}
local CHICAS = {
	Desierto = { -- 8 a la vista
		{ "56785A", 0, 0.95, 0, 0.78, 2.1, 0.62 }, { "56785A", 0, 1.01, 0, 1.2, 1.68, 0.46 }, { "56785A", 0, 1.08, 0, 1.5, 1.01, 0.3 },
		{ "86A574", 0.64, 2.05, -0.09, 0.52, 1.25, 0.46, 0.3, 0, -0.5 }, { "86A574", 0.65, 2.08, -0.09, 0.8, 1, 0.3, 0.3, 0, -0.5 }, { "86A574", 0.67, 2.11, -0.1, 1, 0.6, 0.14, 0.3, 0, -0.5 },
		{ "DDA544", -0.21, 2.12, 0.01, 0.8, 0.28, 0.8, 0.5, 0, 0.12 }, { "L", -0.24, 2.34, 0.02, 0.46, 0.26, 0.46, 0.5, 0, 0.12 },
	},
	Sabana = { -- 8 a la vista
		{ "8C7238", 0, 0.12, 0, 0.7, 0.5, 0.7, 0.4 }, { "B0934A", 0.36, 1.4, -0.11, 0.17, 2.75, 0.17, 1.87, 0.24 }, { "8A6248", 0.82, 2.42, -0.25, 0.28, 0.85, 0.24, 0.3, 0, 0.5 },
		{ "B0934A", -0.4, 1.05, -0.3, 0.17, 2.17, 0.17, -2.21, 0.44 }, { "B8954F", -0.88, 1.72, -0.66, 0.28, 0.85, 0.24, 2.5, 0, 0.5 }, { "B0934A", -0.09, 0.85, 0.44, 0.17, 1.77, 0.17, -0.21, 0.49 },
		{ "8A6248", -0.21, 1.32, 0.98, 0.28, 0.85, 0.24, -1.78, 0, 0.5 }, { "L", 0.1, 1.55, 0.3, 0.16, 0.16, 0.16, 0.5 },
	},
	Picnic = { -- 11 a la vista
		{ "648654", 0, 1.1, 0, 0.32, 2.33, 0.32 }, { "567850", 0.5, 0.45, 0, 1.1, 0.18, 0.5, 0.6, 0, 0.45 }, { "EFE7DA", 0.77, 2.26, -0.34, 1.11, 0.2, 0.56, 0.4, 0.32, 0.12 },
		{ "FFFAF0", 0.33, 2.55, -0.73, 1.11, 0.2, 0.56, 1.21, 0.22, 0.35 }, { "EFE7DA", -0.31, 2.52, -0.74, 1.11, 0.2, 0.56, 1.97, 0, 0.44 }, { "FFFAF0", -0.76, 2.55, -0.27, 1.11, 0.2, 0.56, 2.73, -0.22, 0.35 },
		{ "EFE7DA", -0.78, 2.26, 0.31, 1.11, 0.2, 0.56, -2.74, -0.32, 0.12 }, { "FFFAF0", -0.32, 2.18, 0.77, 1.11, 0.2, 0.56, -1.93, -0.22, -0.11 }, { "EFE7DA", 0.3, 2, 0.72, 1.11, 0.2, 0.56, -1.17, 0, -0.2 },
		{ "FFFAF0", 0.77, 2.18, 0.31, 1.11, 0.2, 0.56, -0.41, 0.22, -0.11 }, { "L", 0.02, 2.43, 0.04, 0.7, 0.32, 0.7, 0.4, 0.32 },
	},
	RioSeco = { -- 9 a la vista
		{ "8D8375", -0.55, 0.3, 0.25, 1.1, 0.9, 1, 0.4 }, { "A3937A", 0.6, 0.2, -0.2, 0.9, 0.6, 0.9, -0.3 }, { "5F7F55", 0.03, 1.05, 0, 0.28, 2.21, 0.28, 1.57, 0.02 },
		{ "8F74C9", 0.74, 2.25, -0.29, 1.09, 0.22, 0.81, 0.4, 0.35, 0.3 }, { "A78DDB", 0.01, 2.54, -0.69, 1.09, 0.22, 0.81, 1.67, 0.11, 0.63 }, { "8F74C9", -0.66, 2.5, -0.11, 1.09, 0.22, 0.81, 2.88, -0.28, 0.51 },
		{ "A78DDB", -0.35, 2.1, 0.62, 1.09, 0.22, 0.81, -2.08, -0.28, 0.09 }, { "8F74C9", 0.53, 2.05, 0.55, 1.09, 0.22, 0.81, -0.87, 0.11, -0.03 }, { "L", 0.08, 2.45, 0.07, 0.52, 0.39, 0.52, 0.82, 0.32, 0.14 },
	},
	Tocon = { -- 7 a la vista
		{ "5A4030", 0, 1.35, 0, 0.75, 3.1, 0.75, 0, 0, 0.06 }, { "L", 0.29, 0.66, 0.81, 1.5, 0.16, 1.1, 0.35, -0.07 }, { "7C5341", 0.31, 0.85, 0.84, 1.8, 0.27, 1.3, 0.35, -0.07 },
		{ "L", -0.54, 1.4, 0.53, 1.1, 0.16, 0.9, -0.8, -0.07 }, { "8F6A4E", -0.57, 1.6, 0.55, 1.4, 0.27, 1.1, -0.8, -0.07 }, { "L", 0.41, 2.09, 0.48, 0.75, 0.16, 0.65, 0.7, -0.07 },
		{ "A78A66", 0.43, 2.29, 0.51, 1.05, 0.27, 0.85, 0.7, -0.07 },
	},
	Pantano = { -- 7 a la vista
		{ "A9B8A0", 0.06, 0.95, 0, 0.3, 2.02, 0.3, 1.57, 0.06 }, { "L", 0.12, 1.9, 0, 1.64, 0.21, 1.48, 0.4, 0.12 }, { "5B7F74", 0.14, 2.27, 0.04, 1.33, 0.57, 1.23, 0.4, 0.12 },
		{ "86A892", 0.16, 2.67, 0.08, 0.86, 0.38, 0.86, 0.4, 0.12 }, { "A9B8A0", -0.57, 0.5, 0.25, 0.22, 1.37, 0.22, -1.19, 0.68 }, { "L", -1, 1, 0.42, 1, 0.13, 0.9, 1, 0.22 },
		{ "5B7F74", -0.96, 1.22, 0.45, 0.81, 0.35, 0.75, 1, 0.22 },
	},
}
-- </flora>
-- con qué color brilla cada una. Ni naranja ni azul: son los contornos de rivales y aliadas
local tonos = {
	Desierto = "FFB73D", Sabana = "F7DC86", Picnic = "FFCB45",
	RioSeco = "DCC6FF", Tocon = "A2D38A", Pantano = "9BE3B5",
}
function Hongos.tonoExterior(mapa)
	return tonos[mapa] and Color3.fromHex(tonos[mapa])
end

local function flora(grupo, base, s, mapa, tabla, solidas)
	local luz = Hongos.tonoExterior(mapa):Lerp(Color3.new(), 0.3) -- el neón a todo color se quema en blanco
	for _, d in tabla[mapa] do
		local p = Instance.new("Part")
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.Size = V(d[5], d[6], d[7]) * s
		p.CFrame = base * CFrame.new(V(d[2], d[3], d[4]) * s) * CFrame.Angles(0, d[8] or 0, 0) * CFrame.Angles(d[9] or 0, 0, d[10] or 0)
		if d[1] == "L" then
			p.Color, p.Material = luz, Enum.Material.Neon
		else
			p.Material = Enum.Material.SmoothPlastic
			if d[1] then p.Color = Color3.fromHex(d[1]) else p.Transparency = 1 end
		end
		p.Parent = grupo
		if d[11] or not d[1] then table.insert(solidas, p) end -- se quedan con el nombre "Part": Config.subida deja trepar el hongo grande por ese nombre
	end
end

function Hongos.exterior(padre, base, s, mapa, macizos)
	local grupo = Instance.new("Model")
	grupo.Name = "FloraExterior"
	flora(grupo, base, s, mapa, GRANDES, macizos)
	grupo.Parent = padre
end

-- hongo de vereda, de dos pisos. Los verdes salen más anchos y bajos. Mide 2.6 x tamaño de alto
function Hongos.chico(padre, base, s, brillo, mapa, firme)
	base = base.Rotation + asiento(base.Position, 0.35 * s, 1.4 * s)
	local bloque, solidas = armador(padre, base, s)
	local verde = brillo.G > brillo.R and brillo.B < brillo.R
	local ancho, alto = if verde then 2.15 else 1.95, if verde then 1.68 else 1.95
	bloque("Pie", 0, alto / 2 - 0.1, 0, 0.54, alto + 0.27, 0.54, Color3.fromRGB(222, 210, 182), true)
	if Hongos.tonoExterior(mapa) then -- choca lo mismo que el hongo de siempre; el dibujo es de cada mapa
		local grupo = Instance.new("Model")
		grupo.Name = "BroteExterior"
		if firme then
			solidas[1].Transparency, solidas[1].Parent = 1, grupo
			bloque("Sombrero", 0, alto + 0.32, 0, ancho, 0.42, 1.68, brillo, true).Transparency = 1
			bloque("Sombrero", 0.08, alto + 0.7, 0, ancho * 0.68, 0.39, 1.25, brillo, true).Transparency = 1
		else
			solidas[1]:Destroy()
		end
		flora(grupo, base, s, mapa, CHICAS, {})
		grupo.Parent = padre
		return nil, solidas
	end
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
