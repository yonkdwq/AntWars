-- Script de ServerScriptService. Se ejecuta una vez por mapa, en los dos nidos.
local Config = require(game.ReplicatedStorage:WaitForChild("Config"))
local V, F = Vector3.new, CFrame.new
local arriba = Vector3.yAxis
local function bloque(padre, nombre, cf, tam, tono, solido)
	local p = Instance.new("Part")
	p.Name = nombre
	p.Size, p.CFrame = tam, cf
	p.Anchored, p.CanTouch = true, false
	p.CanCollide, p.CanQuery = solido == true, solido == true
	p.Material = Enum.Material.SmoothPlastic
	p.Color = if typeof(tono) == "Color3" then tono else Color3.fromHex(tono)
	p.Parent = padre
	return p
end

local function tramo(padre, a, b, grosor, tono)
	return bloque(padre, "Raíz", CFrame.lookAt(a:Lerp(b, 0.5), b),
		V(grosor, grosor, (a-b).Magnitude + grosor * 0.55), tono)
end

local function luz(p, color, alcance, brillo)
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness = color, alcance, brillo
	l.Parent = p
end

-- Entrada y rampa. Todo es adorno sin choque, pegado con rayos al túnel que ya talló Mundo:
-- así sigue la forma redonda y nunca angosta el paso. Z negativo entra al nido.
local ESTRATOS = { "4F3226", "6B4430", "875C3E", "A67C52", "7A5038", "5C3A2B" }
local function estrato(y, azar)
	local n = math.floor((y + 50) / 6.5 + math.noise(y / 9, 3.7) * 0.8)
	return Color3.fromHex(ESTRATOS[n % #ESTRATOS + 1]):Lerp(Color3.new(), azar:NextNumber(0, 0.16))
end

local function mata(padre, base, azar, talla)
	for i = -2, 2 do
		local h = azar:NextNumber(2.4, 5.2) * talla
		local b = base * CFrame.Angles(0, i * 1.36, 0) * CFrame.Angles(0.25 + math.abs(i) * 0.2, 0, 0)
		bloque(padre, "Hoja", b * F(0, h / 2 - 0.4, 0), V(1 * talla, h, 0.5 * talla), if i % 2 == 0 then "72953B" else "52782E")
		bloque(padre, "Punta", b * F(0, h, 0), V(0.65, 1.2, 0.4) * talla, "9FB94B")
	end
end

local function galeria(c, plantas, azar, mundo)
	local r = Config.RAMPAS[1]
	local a, boca = Config.punto(c, table.unpack(r.a)), Config.punto(c, table.unpack(r.b))
	local eje = (boca - a) * V(1, 0, 1)
	local inclinacion, largo = (boca.Y - a.Y) / eje.Magnitude, eje.Magnitude
	local marco = CFrame.lookAt(boca, boca - eje)
	local function punto(x, y, z)
		return marco:PointToWorldSpace(V(x, y + math.min(0, z) * inclinacion, z))
	end
	local filtro = RaycastParams.new()
	filtro.FilterType = Enum.RaycastFilterType.Include
	filtro.FilterDescendantsInstances = { mundo, workspace.Terrain }
	-- toca tierra de verdad: se salta los pisos y guías invisibles de la rampa
	local function tocar(desde, hacia)
		local resto = hacia
		for _ = 1, 6 do
			local t = workspace:Raycast(desde, resto, filtro)
			if not t then return nil end
			if t.Instance.Transparency < 1 or t.Instance:IsA("Terrain") then return t end
			resto -= hacia.Unit * (t.Distance + 0.2)
			desde = t.Position + hacia.Unit * 0.2
			if resto:Dot(hacia) <= 0 then return nil end
		end
		return nil
	end
	-- pared o techo del túnel en ese ángulo (0 = derecha, 90 grados = arriba)
	local function pared(z, angulo)
		local rumbo = marco:VectorToWorldSpace(V(math.cos(angulo), math.sin(angulo), 0))
		return tocar(punto(0, 7, z), rumbo * 34), rumbo
	end
	local function suelo(x, z)
		return tocar(marco:PointToWorldSpace(V(x, 60, z)), V(0, -90, 0))
	end
	-- orilla de arriba de la boca: el primer punto alto de la loma al ir hacia adentro
	local function labio(x)
		for z = 8, -34, -1 do
			local t = suelo(x, z)
			if t and t.Position.Y - boca.Y > 9 then return t.Position, z end
		end
		return nil
	end

	-- terrones por capas de tierra, medio hundidos en la pared
	for z = -largo - 4, -3, 4 do
		for paso = 0, 9 do
			if azar:NextNumber() < 0.38 then continue end
			local t, rumbo = pared(z + azar:NextNumber(-1.6, 1.6), math.rad(8 + paso * 18.2 + azar:NextNumber(-7, 7)))
			if not t then continue end
			local tam = V(azar:NextNumber(2, 4.6), azar:NextNumber(1.6, 3.4), azar:NextNumber(2.4, 5.4))
			bloque(plantas, "Terrón", marco.Rotation + t.Position + rumbo * azar:NextNumber(0.3, 1.1), tam, estrato(t.Position.Y, azar))
		end
	end

	-- raíces que rodean el túnel: bajan del techo por un lado, cada una a su manera
	for n = 1, 6 do
		local lado = if n % 2 == 0 then 1 else -1
		local z, antes, grosor = -largo * (n - 0.4) / 6, nil, azar:NextNumber(1.3, 2.1)
		for paso = 0, 5 do
			local t, rumbo = pared(z, math.rad(90 + lado * (-22 + paso * 20 + azar:NextNumber(-5, 5))))
			z += azar:NextNumber(-3.4, 3.4)
			if not t then antes = nil continue end
			local q = t.Position - rumbo * 0.35
			if antes then
				tramo(plantas, antes, q, grosor, if n % 3 == 0 then "7A4C32" else "5A3727")
				if paso > 2 then
					local punta = antes:Lerp(q, 0.5) - rumbo * 0.3 + marco:VectorToWorldSpace(V(0, -azar:NextNumber(2, 4), azar:NextNumber(-3, 3)))
					tramo(plantas, antes:Lerp(q, 0.4), punta, grosor * 0.4, "8A5A3B")
				end
			end
			antes = q
			grosor *= 0.83
		end
	end

	-- hongos que marcan el camino, al pie de la pared
	for j, z in { -10, -25, -40, -56 } do
		local lado = if j % 2 == 0 then 1 else -1
		local t = tocar(punto(0, 3, z), marco.RightVector * lado * 30)
		local x = if t then math.min(14.5, (t.Position - punto(0, 3, z)).Magnitude - 1.4) else 12
		for k = 1, 3 do
			local s = if k == 1 then 1.25 else azar:NextNumber(0.5, 0.8)
			local px, pz = lado * (x - (k % 2) * 0.8), z + (k - 2) * 1.7
			local pos = punto(px, -0.7 - Config.canal(r, (largo + pz) / Config.BLOQUE, math.abs(px) / Config.BLOQUE), pz)
			bloque(plantas, "Pie", F(pos + arriba * s * 0.9), V(0.5, 2.4, 0.5) * s, "DCB78D")
			local sombrero = bloque(plantas, "Luz", F(pos + arriba * 2.1 * s), V(1.7, 0.5, 1.7) * s, Config.COLONIAS[c].brillo)
			sombrero.Material = Enum.Material.Neon
			bloque(plantas, "Copa", F(pos + arriba * 2.55 * s), V(1.2, 0.45, 1.2) * s, Config.COLONIAS[c].color)
			if k == 1 then luz(sombrero, Config.COLONIAS[c].brillo:Lerp(Color3.fromRGB(255, 214, 170), 0.6), 20, 0.75) end
		end
	end

	-- luz del día que entra por la boca: contrasta con lo cálido de adentro
	local dia = bloque(plantas, "Luz de día", F(punto(0, 13, -12)), Vector3.one, "FFFFFF")
	dia.Transparency = 1
	luz(dia, Color3.fromRGB(206, 222, 232), 34, 0.9)

	-- orilla de la boca: terrones disparejos, pasto y raicillas que cuelgan
	for x = -16, 16, 2.2 do
		local q, z = labio(x + azar:NextNumber(-0.8, 0.8))
		if not q then continue end
		if azar:NextNumber() < 0.72 then
			local s = azar:NextNumber(2.2, 4.6)
			bloque(plantas, "Terrón", marco.Rotation * CFrame.Angles(0, azar:NextNumber(-0.4, 0.4), 0) + q + marco.LookVector * s * 0.45 - arriba * s * azar:NextNumber(0.05, 0.25), V(s, s * 0.75, s * 1.1), estrato(q.Y, azar))
		end
		if azar:NextNumber() < 0.6 then
			local ancho = azar:NextNumber(2.4, 5)
			bloque(plantas, "Musgo", marco.Rotation + q + arriba * 0.3 - marco.LookVector * -0.8, V(ancho, 0.9, ancho * 0.9), if azar:NextNumber() < 0.5 then "627E37" else "779746")
			local cuelga = azar:NextNumber(1.2, 3.6)
			bloque(plantas, "Musgo", marco.Rotation + marco:PointToWorldSpace(V(x, q.Y - boca.Y - cuelga / 2 + 0.4, z + 1.2)), V(azar:NextNumber(0.9, 2), cuelga, 0.6), "597832")
		end
	end
	-- raíces pegadas a la loma, distintas de cada lado para que no parezcan un marco
	for _, raiz in { { 2.2, -27, -21, -14, -7 }, { 1.7, 29, 24, 20 } } do
		local antes, grosor = nil, raiz[1]
		for n = 2, #raiz do
			local x = raiz[n]
			local q = if math.abs(x) < 16 then labio(x) else nil
			if not q then
				local t = suelo(x, if math.abs(x) > 20 then (n - 4) * 3 else -6)
				q = t and t.Position
			end
			if not q then continue end
			q += arriba * grosor * 0.25
			if antes then
				tramo(plantas, antes, q, grosor, if n % 2 == 0 then "563629" else "633F2D")
				tramo(plantas, antes:Lerp(q, 0.6), antes:Lerp(q, 0.6) + marco:VectorToWorldSpace(V(azar:NextNumber(-3, 3), -azar:NextNumber(2, 4), azar:NextNumber(1, 4))), grosor * 0.38, "7A4C32")
			end
			antes, grosor = q, grosor * 0.86
		end
	end

	-- plantas y ramitas de afuera, como en el diseño de Codex, pero apoyadas en el suelo real
	local function rama(puntos, grosor, tonos)
		for n = 2, #puntos do
			tramo(plantas, puntos[n - 1], puntos[n], grosor, tonos[n % #tonos + 1])
			grosor *= 0.82
		end
	end
	local tonosRama = { "5A3727", "6E442E", "7F5237" }
	for _, lado in { -1, 1 } do
		-- raíz que asoma del labio, se dobla en el aire y se clava junto a la entrada
		local alto = labio(lado * 12)
		local pie = suelo(lado * 20, 12)
		if alto and pie and lado == 1 then -- solo de un lado: dos iguales parecen un arco construido
			local codo = alto:Lerp(pie.Position, 0.35) + arriba * 3.4 + marco.RightVector * lado * 2
			local rodilla = alto:Lerp(pie.Position, 0.75) + arriba * 1.8
			rama({ alto + marco.LookVector * 5 - arriba * 1.5, alto + arriba * 0.8, codo, rodilla, pie.Position - arriba * 0.8 }, 2, tonosRama)
			rama({ codo, codo + marco:VectorToWorldSpace(V(-lado * 2.4, -2.6, 1.5)), codo + marco:VectorToWorldSpace(V(-lado * 2.8, -5, 1.2)) }, 0.65, tonosRama)
			rama({ rodilla, rodilla + marco:VectorToWorldSpace(V(lado * 3, 1.8, 2)), rodilla + marco:VectorToWorldSpace(V(lado * 4.6, 4.2, 2.6)) }, 0.7, tonosRama)
			bloque(plantas, "Musgo", marco.Rotation + codo + arriba * 0.8, V(2.6, 0.7, 2.2), "7C9A45")
			bloque(plantas, "Musgo", marco.Rotation + codo + marco:VectorToWorldSpace(V(lado * 0.6, -0.9, 1.1)), V(1.1, 2.6, 0.5), "5F7D36")
		end
		-- matas altas a los lados de la boca
		for _, m in { { 25, 4, 1.35 }, { 31, 12, 1 }, { 37, 1, 1.2 }, { 22, 19, 0.75 } } do
			local t = suelo(lado * (m[1] + azar:NextNumber(-1.5, 1.5)), m[2] + azar:NextNumber(-2, 2))
			if t then
				local base = marco.Rotation * CFrame.Angles(0, azar:NextNumber(0, 6), 0) + t.Position
				bloque(plantas, "Musgo", base + arriba * 0.05, V(2.6, 0.7, 2.3) * m[3], "627E37")
				mata(plantas, base, azar, m[3])
			end
		end
		-- brotes tiernos: tallo doblado con hojas
		for n = 1, 4 do
			local t = suelo(lado * azar:NextNumber(20, 40), azar:NextNumber(-10, 22))
			if not t then continue end
			local base = CFrame.Angles(0, n * 1.7, 0) + t.Position
			local h = azar:NextNumber(3.5, 6.5)
			local medio, punta = base * V(0, h * 0.6, 0.3), base * V(0, h, 1.3)
			rama({ base * V(0, -0.5, 0), medio, punta }, 0.55, { "557A32", "6D8F3B" })
			for k, s in { -1, 1 } do
				bloque(plantas, "Hoja", F(if k == 1 then medio else medio:Lerp(punta, 0.6)) * base.Rotation * CFrame.Angles(0, 0.4 * s, s * 0.45) * F(s * 1.3, 0, 0), V(2.8, 0.3, 1.4), if k == 1 then "7EA043" else "93B34E")
			end
			bloque(plantas, "Punta", base.Rotation + punta, V(1.3, 0.6, 1.5), "A9C45A")
		end
		-- ramitas secas tiradas en el suelo
		for n = 1, 3 do
			local x, z, giro = lado * azar:NextNumber(20, 36), azar:NextNumber(8, 24), azar:NextNumber(0, 6)
			local eje2 = V(math.cos(giro), 0, math.sin(giro))
			local t0 = suelo(x, z)
			local fin = t0 and tocar(t0.Position + eje2 * 6 + arriba * 8, -arriba * 20)
			if not fin then continue end
			local p0, p1 = t0.Position + arriba * 0.3, fin.Position + arriba * 0.3
			local medio = p0:Lerp(p1, 0.55)
			rama({ p0, medio, p1 }, 0.7, { "7A5A3E", "8C6A48" })
			rama({ medio, medio + eje2:Cross(arriba) * 2.2 + eje2 * 1.4 + arriba * 0.9 }, 0.4, { "8C6A48" })
		end
	end

	-- la loma: manchas de musgo y pasto, y bolitas de tierra recién sacada, como en un hormiguero de verdad
	for n = 1, 150 do
		local x, z = azar:NextNumber(-44, 44), azar:NextNumber(-62, 8)
		local t = suelo(x, z)
		if not t or t.Position.Y - boca.Y < 2.5 or t.Normal.Y < 0.9 then continue end
		local w, parejo = azar:NextNumber(2.4, 5.4), true
		for _, e in { { 1, 1 }, { 1, -1 }, { -1, 1 }, { -1, -1 } } do -- no se asoma de un escalón
			local q = suelo(x + e[1] * w * 0.45, z + e[2] * w * 0.4)
			if not q or math.abs(q.Position.Y - t.Position.Y) > 0.6 then parejo = false end
		end
		if not parejo then continue end
		local base = marco.Rotation * CFrame.Angles(0, math.rad(90) * (n % 4), 0) + t.Position
		bloque(plantas, "Musgo", base + arriba * 0.1, V(w, 0.7, w * 0.75), if n % 3 == 0 then "779746" else "5F7D36")
		bloque(plantas, "Musgo", base * F(w * 0.3, 0.35, w * 0.25), V(w * 0.55, 0.7, w * 0.5), "86A046")
		if n % 4 == 0 then mata(plantas, base, azar, azar:NextNumber(0.7, 1.1)) end
	end
	for _ = 1, 70 do
		local lado = if azar:NextNumber() < 0.5 then -1 else 1
		local x, z = lado * azar:NextNumber(17, 40), azar:NextNumber(-18, 20)
		local t = suelo(x, z)
		if not t then continue end
		local w = azar:NextNumber(0.5, 1.3)
		bloque(plantas, "Bolita", CFrame.Angles(0, azar:NextNumber(0, 3), 0) + t.Position + arriba * w * 0.25, V(w, w * 0.8, w), if azar:NextNumber() < 0.5 then "7A5038" else "946847").CastShadow = false
	end
end

-- cama de la reina: tierra fina, hojas y pelusa. Es plana, se camina por encima
local function cama(c, detalles, azar, tocarPiso)
	local centro = Config.punto(c, Config.REINA.i, Config.REINA.k, Config.REINA.capa)
	for n = 1, 64 do
		local ang, radio = n * 2.4, 3 + math.sqrt(n / 64) * 15
		local q = tocarPiso(centro + V(math.cos(ang) * radio, 8, math.sin(ang) * radio))
		if not q then continue end
		local w = azar:NextNumber(1.6, 4.2)
		local tono = if n % 7 == 0 then "7E8C45" elseif n % 5 == 0 then "C9A56B" elseif n % 2 == 0 then "B08A5C" else "9A7348"
		bloque(detalles, "Cama", CFrame.Angles(0, ang * 1.7, 0) + q + arriba * (0.02 + (n % 5) * 0.03), V(w, 0.22, w * azar:NextNumber(0.4, 0.9)), tono).CastShadow = false
	end
end

local function camara(c, mundo, detalles, azar)
	local centro = Config.punto(c,10,10.5,6)
	local signo = if c==1 then 1 else -1
	local rayos = RaycastParams.new()
	rayos.FilterType = Enum.RaycastFilterType.Include
	rayos.FilterDescendantsInstances = {mundo, workspace.Terrain}
	local function piso(x,z)
		local inicio = centro + V(x*signo,8,z*signo)
		local h = workspace:Raycast(inicio,-arriba*17,rayos)
		return if h then h.Position else nil
	end

	cama(c, detalles, azar, function(p)
		local h = workspace:Raycast(p, -arriba*17, rayos)
		return if h then h.Position else nil
	end)

	-- Contrafuertes de raíces en la periferia. No se ocupan ni la aparición ni la arena.
	for _, perfil in {{-36,-5,1},{-10,-37,-1},{14,-37,1},{38,-15,-1},{39,8,1},{-21,32,-1}} do
		local x,z,lado = table.unpack(perfil)
		local p = piso(x,z)
		if not p then continue end
		local techo = workspace:Raycast(p+arriba*3,arriba*39,rayos)
		if not techo then continue end
		local radial = V(x,0,z).Unit * signo
		local eje = radial:Cross(arriba)*lado
		local nudo = p:Lerp(techo.Position,azar:NextNumber(0.39,0.78)) - radial*azar:NextNumber(0.2,4.1) + eje*azar:NextNumber(-4,3)
		local codo = p:Lerp(techo.Position,0.25) + eje*azar:NextNumber(-2,4)
		local grosor = azar:NextNumber(1.63,3.55)
		tramo(detalles,techo.Position+arriba*1.3,nudo,grosor,"543326")
		tramo(detalles,nudo,codo,grosor*0.81,"603828")
		tramo(detalles,codo,p+eje*5-arriba*0.6,1.82,"693F2A")
		tramo(detalles,codo,p-radial*3.8-eje-arriba*1.1,1.22,"7E4A31")
		local punta = nudo-eje*azar:NextNumber(2.3,6)-arriba*azar:NextNumber(1,3.1)
		tramo(detalles,nudo,punta,1.06,"74442D")
		tramo(detalles,punta,punta-radial*1.6-arriba*azar:NextNumber(1.6,4.6),0.48,"966344")
		local rama = techo.Position - radial*5 - eje*5 - arriba*2
		tramo(detalles,techo.Position,rama,grosor*0.63,"69412D")
		tramo(detalles,rama,rama-eje*4-radial*2+arriba*1.6,0.85,"71412B")
		-- El perfil irregular de estas raíces queda dentro de los depósitos de arcilla.
		for j=1,7 do
			local w = azar:NextNumber(2.4,4.8)
			local alto = azar:NextNumber(2,4.6)
			local h = techo.Position - arriba*(alto/2-1) + radial*azar:NextNumber(-3,4) + eje*azar:NextNumber(-7,7)
			bloque(detalles,"Arcilla",F(h),V(w,alto,w*0.9),estrato(h.Y, azar))
		end
		for j=1,4 do
			local offset = eje*azar:NextNumber(-5.5,5.5)+radial*azar:NextNumber(-2.5,2.5)
			local q = piso(x+offset.X*signo,z+offset.Z*signo)
			if q then
				local w = azar:NextNumber(1.3,3.4)
				bloque(detalles,"Terrón",F(q+arriba*w*0.23)*CFrame.Angles(0,j*0.61,0),V(w,w*0.65,w*1.35),
					if j%3==0 then "805035" else "69412D")
			end
		end
	end

	-- Ramilletes de hongos y piedras señalan los rincones de la cría y la despensa.
	for _, par in {{-34,-17},{-28,-30},{27,-28},{22,-34},{-29,22},{27,23}} do
		local x,z = table.unpack(par)
		for i=1,3 do
			local q = piso(x+azar:NextNumber(-2.4,2.4),z+azar:NextNumber(-1.8,1.8))
			if q then
				local s = if i==1 then 1.08 else azar:NextNumber(0.39,0.81)
				bloque(detalles,"Pie",F(q+arriba*s),V(0.6,2.25,0.6)*s,"E3C596")
				local p = bloque(detalles,"Láminas",F(q+arriba*2.1*s),V(2.1,0.42,1.9)*s,"FFCE8C")
				p.Material = Enum.Material.Neon
				bloque(detalles,"Copa",F(q+arriba*2.59*s),V(1.68,0.62,1.49)*s,if i%2==0 then "AD5029" else "CE6E36")
				if i==1 then luz(p,Color3.fromRGB(255,182,104),15,0.57) end
			end
		end
	end
end

local function ambientar(mapa, mundo, detalles)
	-- Medidas sacadas de Config: si el mapa cambia de tamaño, los colores lo siguen.
	local boca, fondo = Config.punto(1,table.unpack(Config.RAMPAS[1].b)), Config.punto(1,table.unpack(Config.RAMPAS[1].a))
	local reina = Config.punto(1,10,10.5,0)
	local rumbo = ((fondo-boca)*V(1,0,1)).Unit
	-- Las manchas siguen la profundidad y las vetas, evitando el efecto de tablero.
	local function color(p, sendero)
		local v = p.Position
		local x,z = math.abs(v.X), math.abs(v.Z)
		if x<42 or z<42 or v.X*v.Z<=0 or v.Y>1 or v.Y< -50 then return end
		local dx,dz = x+boca.X,z+boca.Z
		local t, borde = -dx*rumbo.X-dz*rumbo.Z, math.abs(dx*rumbo.Z-dz*rumbo.X)
		local enRampa = t> -12 and t<72 and borde<26
		if not enRampa and (v.Y> -7 or (x+reina.X)^2+(z+reina.Z)^2>62^2) then return end
		local veta = math.noise(x/21,z/21,v.Y/10)*0.19
		local tono = if sendero then "8F6243" elseif v.Y+p.Size.Y/2 <= -34.7 then "765038"
			else ESTRATOS[math.floor((v.Y+50)/6.5+math.noise(x/30,z/30)*0.9)%#ESTRATOS+1]
		local base = Color3.fromHex(tono)
		p.Color = base:Lerp(p.Color,0.24):Lerp(if veta<0 then Color3.new() else Color3.new(1,0.82,0.61), math.abs(veta))
	end
	for _,p in mundo:GetChildren() do
		if p.Name=="B" and p:IsA("Part") then color(p,false) end
	end
	local reservas = {}
	for _,p in mapa:GetChildren() do
		if not p:IsA("Part") then continue end
		local v = p.Position
		if p.Name=="Tierra" then
			color(p,true)
		elseif p.Name=="Reserva" then
			table.insert(reservas,p)
		elseif p.Name=="Raiz" then
			-- Sustituidas por ramificaciones unidas al techo.
			p.Transparency=1
		elseif p.Name=="Copa" and v.Y< -15 and v.X*v.Z>0 and math.abs(v.X)>76 and math.abs(v.Z)>76 then
			local l = p:FindFirstChildOfClass("PointLight")
			if l then l.Brightness *= 0.53 end
		end
	end
	-- Semillas y recortes de hoja en montones bajos, con los mismos anclajes.
	local semillas = {"A98043","9C6135","BA9157","7C9440","98713F","8A9B4E"}
	table.sort(reservas,function(a,b)
		if a.Position.X~=b.Position.X then return a.Position.X<b.Position.X end
		return a.Position.Z<b.Position.Z
	end)
	for i,p in reservas do
		local j = if p.Position.X<0 then i else #reservas+1-i
		local base = p.Position-arriba*p.Size.Y/2
		local angulo = j*1.27
		local marco = F(base)*CFrame.Angles(0,angulo,0)
		p.Transparency = 1
		if j%3==0 then continue end
		local verde = j%2==0
		local h = if verde then 0.47 else 1.37
		bloque(detalles,"Reserva",marco*F(0,h/2,0),V(1.83,h,2.74),semillas[(j-1)%6+1])
		if verde then
			bloque(detalles,"Hoja",marco*F(0.32,h+0.24,0.26)*CFrame.Angles(0,0.48,0),V(1.64,0.48,2.81),"73863A")
			bloque(detalles,"Nervio",marco*F(0.32,h+0.55,0.26)*CFrame.Angles(0,0.48,0),V(0.21,0.14,2.7),"A4AE4A")
		else
			bloque(detalles,"Grano",marco*F(0,h+0.22,0),V(1.23,0.44,2.05),"C49859")
			bloque(detalles,"Cáscara",marco*F(0,h/2,-1.47),V(1.12,0.85,0.36),"69432D")
		end
	end
end

local function decorar(mapa)
	if mapa.Parent~=workspace or mapa:FindFirstChild("InteriorNidos") then return end
	local mundo=workspace:FindFirstChild("Mundo")
	if not mundo or not Config.RAMPAS or Config.TERRENO~="mixto" then return end
	local detalles=Instance.new("Folder")
	detalles.Name="InteriorNidos"
	for c=1,2 do
		galeria(c,detalles,Random.new(468),mundo)
		camara(c,mundo,detalles,Random.new(133))
	end
	ambientar(mapa,mundo,detalles)
	detalles.Parent=mapa
end

local function observar(mapa)
	if mapa.Name~="Mapa" or not mapa:IsA("Folder") then return end
	if mapa:FindFirstChild("Aparicion2") then
		decorar(mapa)
	else
		local conexion
		conexion=mapa.ChildAdded:Connect(function(p)
			if p.Name=="Aparicion2" then
				conexion:Disconnect()
				task.defer(decorar,mapa)
			end
		end)
	end
end

workspace.ChildAdded:Connect(observar)
local actual=workspace:FindFirstChild("Mapa")
if actual then observar(actual) end
