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

-- Solo para bocas y veredas de superficie. Las cajas sólidas se conservan
-- incluso cuando una hoja o un pétalo sustituye su dibujo.
local tonos = {
	Desierto = "FFBC47", Sabana = "FFDF73", Picnic = "FFCF48",
	RioSeco = "91E2FA", Tocon = "C9E779", Pantano = "63E4CE",
}
function Hongos.tonoExterior(mapa)
	return tonos[mapa] and Color3.fromHex(tonos[mapa])
end

local function flora(padre, base, s, mapa, cajas, chica)
	local luz = Hongos.tonoExterior(mapa):Lerp(Color3.new(), if mapa=="Sabana" then 0.18 else 0.41)
	local function pieza(x,y,z,w,h,d,color,giro,angulo)
		local p = Instance.new("Part")
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true,false,false,false,false
		p.Size = V(w,h,d)*s
		p.CFrame = base * CFrame.new(V(x,y,z)*s) * CFrame.Angles(0,giro or 0,angulo or 0)
		p.Name = if color then "Follaje" else "Lumbre"
		p.Color = if color then Color3.fromHex(color) else luz
		p.Material = if color then Enum.Material.SmoothPlastic else Enum.Material.Neon
		p.Parent = padre
		return p
	end
	local function pintar(i, color)
		local p = cajas[i]
		p.Transparency = 0
		p.Color = if color then Color3.fromHex(color) else luz
		p.Material = if color then Enum.Material.SmoothPlastic else Enum.Material.Neon
		p.CastShadow = false
	end
	for _, p in cajas do p.Transparency, p.CastShadow = 1, false end
	if chica then
		local y = (cajas[2].Position.Y-base.Position.Y)/s
		if mapa == "Sabana" then
			pintar(1,"907039")
			pieza(0.4,0.76,0,0.31,1.85,0.28,"C9A555",0,-0.42)
			pieza(-0.14,y+0.26,0,0.49,0.43,0.43)
		elseif mapa == "Tocon" then
			pintar(1,"63422F")
			pintar(2,"926038")
			pieza(0,y-0.25,0,1.73,0.16,1.46)
			pieza(-0.42,1.02,0,1.24,0.29,1.03,"CF935A")
		elseif mapa == "Desierto" then
			pintar(1,"397858")
			pieza(0.37,1,0,0.64,1.13,0.4,"69A05E",0,-0.36)
			pieza(0,y-0.03,0,0.89,0.37,0.8,"E77843")
			pieza(0,y+0.21,0,0.49,0.28,0.51)
		else
			local petalo = if mapa=="Picnic" then "FFF4D9" elseif mapa=="Pantano" then "93BAA4" else "7196D6"
			pintar(1,"538044")
			pieza(0,y-0.09,0,1.93,0.28,0.67,petalo)
			pieza(0,y-0.05,0,0.65,0.32,1.71,petalo)
			pieza(0,y+0.22,0,0.64,0.36,0.64)
		end
		return
	end

	if mapa == "Desierto" then
		-- Nopal de pencas anchas, dos flores de tuna.
		pintar(1,"355F41")
		pintar(2,"447346")
		pieza(-3.2,7,0,4.8,7,2.8,"5D9559",0,0.4)
		pieza(3.1,8,0,4.7,7.6,3.1,"639451",0,-0.45)
		pieza(-0.6,12,0,5,5.7,3.6,"76A65D",0,0.14)
		pieza(-4.5,10.7,0,3,1.8,2.7,"E47745")
		pieza(-4.5,11.8,0,1.6,1.1,1.5)
		pieza(-1,14.9,0,4.5,1.6,3.7,"D66838")
		pieza(-1,16.1,0,2.7,1.3,2.8)
	elseif mapa == "Sabana" then
		-- Espigas y tres luciérnagas, sin emisores.
		pintar(1,"92713D")
		for i, a in { -0.42, 0.08, 0.45 } do
			local h = ({11,14,9})[i]
			local x = h*math.sin(a)
			pieza(x/2,h*math.cos(a)/2,i-2,1.28,h+0.5,1.5,"B89B44",0,-a)
			pieza(x,h*math.cos(a),i-2,2.2,3.7,2,"EFCA71",0,-a)
		end
		pieza(-3,7,2,1.1,1,1)
		pieza(4,12,-1,0.91,0.88,0.87)
		pieza(-3.6,15,-2,0.84,0.78,0.88)
	elseif mapa == "Tocon" then
		pintar(1,"493124")
		pintar(2,"694332")
		pieza(0,11,0,4.1,6,4.3,"805437")
		for i, x in {-2.6,2.4,-1.1} do
			local y, w = 2.4+i*3.8, if i==2 then 8 else 7
			pieza(x,y-0.58,0,w+0.32,0.66,6.26)
			pieza(x,y,0,w,1.25,6,"B77E48")
			pieza(x,y+0.83,0,w-1.8,0.68,4.4,"73482D")
		end
	elseif mapa == "Pantano" then
		pintar(1,"314D45")
		pintar(2,"508078")
		pintar(4)
		pintar(5,"205E68")
		pintar(6,"287E78")
		pintar(7,"489788")
		pieza(2.1,16.24,0,1.5,0.26,1.5)
		pieza(-2,16.24,-1.3,0.9,0.25,0.9)
		pieza(-3.6,4,0,2.4,8.8,2.3,"456961",0,0.43)
		pieza(-5.7,7.6,0,5.8,0.77,5.15)
		pieza(-5.7,8.5,0,6.2,1.3,5.4,"338D86")
	else
		local rio = mapa=="RioSeco"
		pintar(1,if rio then "74695E" else "496832")
		pintar(2,if rio then "416F61" else "638937")
		for _, lado in {-1,1} do
			pieza(lado*3,if lado<0 then 5 else 7,0,5.4,1.6,2.8,if rio then "559985" else "81AA46",0,lado*0.44)
		end
		if rio then
			pieza(-2.8,1.5,0,5.4,3.8,5,"85796C",0.3)
			pieza(2.7,1,1,4.4,2.6,4,"A28F74",-0.24)
		end
		local n = if rio then 5 else 6
		for i=1,n do
			local a = i*math.pi*2/n
			pieza(math.cos(a)*4,12.04+i*0.018,math.sin(a)*4,5.8,1.75,if rio then 4.7 else 3.15,
				if rio then (if i%2==0 then "638CCF" else "88B9E2") else (if i%2==0 then "FFF3D5" else "FFFBEC"),-a,if rio then 0.47 else 0.18)
		end
		pieza(0,12.7,0,4.8,3.4,4.8)
	end
end

function Hongos.exterior(padre, base, s, mapa, molde, macizos)
	local grupo = Instance.new("Model")
	grupo.Name = "FloraExterior"
	local cajas = {}
	local bloque = armador(grupo,base,s)
	for _,d in molde do
		if typeof(d)=="table" and d[1].Y>0.5 then
			local t, pos = d[1],d[2].Position
			local p = bloque("Soporte",pos.X,pos.Y,pos.Z,t.X,t.Y,t.Z,Color3.new())
			p.CFrame = base*(d[2].Rotation+pos*s)
			table.insert(cajas,p)
			table.insert(macizos,p)
		end
	end
	flora(grupo,base,s,mapa,cajas,false)
	grupo.Parent=padre
end

-- hongo de vereda, de dos pisos. Los verdes salen más anchos y bajos. Mide 2.6 x tamaño de alto
function Hongos.chico(padre, base, s, brillo, mapa, firme)
	base = base.Rotation + asiento(base.Position, 0.35 * s, 1.4 * s)
	local bloque, solidas = armador(padre, base, s)
	local verde = brillo.G > brillo.R and brillo.B < brillo.R
	local ancho, alto = if verde then 2.15 else 1.95, if verde then 1.68 else 1.95
	bloque("Pie", 0, alto / 2 - 0.1, 0, 0.54, alto + 0.27, 0.54, Color3.fromRGB(222, 210, 182), true)
	if Hongos.tonoExterior(mapa) then
		local grupo = Instance.new("Model")
		grupo.Name = "BroteExterior"
		solidas[1].Parent = grupo
		bloque("Soporte", 0, alto + 0.32, 0, ancho, 0.42, 1.68, brillo, true)
		if firme then bloque("Soporte", 0.08, alto + 0.7, 0, ancho * 0.68, 0.39, 1.25, brillo, true) end
		flora(grupo,base,s,mapa,solidas,true)
		if not firme and solidas[2].Transparency==1 then solidas[2]:Destroy() end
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
