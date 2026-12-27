-- Script de ServerScriptService. Se ejecuta una vez por mapa, en los dos nidos.
local Config = require(game.ReplicatedStorage:WaitForChild("Config"))
local Hongos = require(game.ServerScriptService:WaitForChild("Hongos"))
local Tierra = require(game.ServerScriptService:WaitForChild("Tierra"))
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
-- hongo del color del nido. Los chicos se quedan de adorno; los demás los vuelve sólidos Mundo.endurecerHongos
local function hongo(padre, pos, s, brillo, giro)
	local l, solidas = Hongos.grande(padre, F(pos) * CFrame.Angles(0, giro, 0), s * 1.15, brillo)
	if s > 0.9 then
		for _, p in solidas do p:SetAttribute("Macizo", true) end
	end
	return l
end

-- raíz delgada que sigue una lista de puntos y se va adelgazando
local function hebra(padre, puntos, grosor, tono)
	local base = Color3.fromHex(tono)
	for n = 2, #puntos do
		local g = grosor * (1 - 0.75 * (n - 2) / math.max(1, #puntos - 1))
		if (puntos[n] - puntos[n - 1]).Magnitude > 0.05 then tramo(padre, puntos[n - 1], puntos[n], g, base:Lerp(Color3.fromHex("9A6C48"), n / #puntos * 0.6)) end
	end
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

	-- raíces delgadas pegadas a la pared, cada una con su curva
	for n = 1, 4 do
		local lado = if n % 2 == 0 then 1 else -1
		local z, puntos = -largo * (n + 1.9) / 6, {}
		for paso = 0, 13 do
			local t, rumbo = pared(z, math.rad(90 + lado * (-14 + paso * 8 + azar:NextNumber(-2.5, 2.5))))
			z += azar:NextNumber(-1.8, 1.4)
			if t and (#puntos == 0 or (puntos[#puntos] - t.Position).Magnitude < 9) then table.insert(puntos, t.Position - rumbo * 0.15) end
		end
		hebra(plantas, puntos, azar:NextNumber(0.9, 1.4), "4C3022")
	end

	-- hongos que marcan el camino, al pie de la pared
	for j, z in { -12, -32, -50 } do
		local lado = if j % 2 == 0 then 1 else -1
		local t = tocar(punto(0, 3, z), marco.RightVector * lado * 30)
		local x = if t then math.min(14.5, (t.Position - punto(0, 3, z)).Magnitude - 1.4) else 12
		for k = 1, 2 do
			local s = if k == 1 then 1.2 else azar:NextNumber(0.45, 0.75)
			local px, pz = lado * (x - (k % 2) * 0.8), z + (k - 2) * 1.9
			local pos = punto(px, -0.5 - Config.canal(r, (largo + pz) / Config.BLOQUE, math.abs(px) / Config.BLOQUE), pz)
			local brillo = Config.COLONIAS[c].brillo
			local l = hongo(plantas, pos, s, brillo, j * 1.7 + k)
			if k == 1 then luz(l, brillo:Lerp(Color3.fromRGB(255, 214, 170), 0.65), 22, 0.8) end
		end
	end
	-- luz del día que entra por la boca: contrasta con lo cálido de adentro
	local dia = bloque(plantas, "Luz de día", F(punto(0, 13, -12)), Vector3.one, "FFFFFF")
	dia.Transparency = 1
	luz(dia, Color3.fromRGB(206, 222, 232), 34, 0.9)

	-- plantas y ramitas de afuera, como en el diseño de Codex, pero apoyadas en el suelo real
	local function rama(puntos, grosor, tonos)
		for n = 2, #puntos do
			tramo(plantas, puntos[n - 1], puntos[n], grosor, tonos[n % #tonos + 1])
			grosor *= 0.82
		end
	end
	for _, lado in { -1, 1 } do
		-- matas altas a los lados de la boca
		for _, m in { { 25, 4, 1.35 }, { 31, 12, 1 }, { 37, 1, 1.2 }, { 22, 19, 0.75 } } do
			local t = suelo(lado * (m[1] + azar:NextNumber(-1.5, 1.5)), m[2] + azar:NextNumber(-2, 2))
			if t then
				local base = marco.Rotation * CFrame.Angles(0, azar:NextNumber(0, 6), 0) + t.Position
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

	-- raíz que enmarca la boca por arriba y hojitas que cuelgan de ella
	local orilla = {}
	for x = -21, 21, 3.5 do
		local p = labio(x)
		if p and (#orilla == 0 or (orilla[#orilla] - p).Magnitude < 10) then table.insert(orilla, p + V(0, 0.3 + math.sin(x) * 0.35, 0)) end
	end
	for _ = 1, 2 do -- la loma es de escalones: se suaviza para que la raíz haga una sola curva
		local antes = table.clone(orilla)
		for n = 2, #orilla - 1 do orilla[n] = (antes[n - 1] + antes[n] * 2 + antes[n + 1]) / 4 end
	end
	local mitad = math.ceil(#orilla / 2)
	for lado = -1, 1, 2 do -- gruesa en medio y delgada en las puntas
		local puntos = {}
		for n = mitad, if lado < 0 then 1 else #orilla, lado do table.insert(puntos, orilla[n]) end
		hebra(plantas, puntos, 2.6, "6A4830")
	end
	for n, p in orilla do
		if n % 2 == 0 then
			local base = marco.Rotation * CFrame.Angles(0, n * 0.7, 0) + p
			bloque(plantas, "Hoja", base * F(0.3, 0.9, 0) * CFrame.Angles(0.5, 0, 0.3), V(1.5, 0.3, 2.6), if n % 4 == 0 then "7EA043" else "93B34E")
			bloque(plantas, "Hoja", base * F(-0.8, 0.7, 0.4) * CFrame.Angles(0.3, 1.6, -0.2), V(1.2, 0.3, 2), "6D8F3B")
		end
	end

	-- unas cuantas matas en la loma y bolitas de tierra recién sacada
	for n = 1, 26 do
		local t = suelo(azar:NextNumber(-44, 44), azar:NextNumber(-60, 6))
		if t and t.Position.Y - boca.Y > 2.5 and t.Position.Y - boca.Y < 19 and n % 3 == 0 then
			mata(plantas, CFrame.Angles(0, n, 0) + t.Position, azar, azar:NextNumber(0.5, 0.85))
		end
	end	for _ = 1, 70 do
		local lado = if azar:NextNumber() < 0.5 then -1 else 1
		local x, z = lado * azar:NextNumber(17, 40), azar:NextNumber(-18, 20)
		local t = suelo(x, z)
		if not t then continue end
		local w = azar:NextNumber(0.5, 1.3)
		bloque(plantas, "Bolita", CFrame.Angles(0, azar:NextNumber(0, 3), 0) + t.Position + arriba * w * 0.25, V(w, w * 0.8, w), if azar:NextNumber() < 0.5 then "7A5038" else "946847").CastShadow = false
	end
end

-- interior: raicillas del techo y hongos al pie de las paredes. Todo se busca con rayos
local function camara(c, mundo, detalles, azar)
	local rayos = RaycastParams.new()
	rayos.FilterType = Enum.RaycastFilterType.Include
	rayos.FilterDescendantsInstances = { mundo, workspace.Terrain }
	local signo = if c == 1 then 1 else -1
	for nombre, cam in Config.CAMARAS do
		if nombre == "cueva" then continue end
		local grande = nombre == "reina"
		local centro = Config.punto(c, cam.i, cam.k, 5)
		-- raicillas en grupitos, cerca de las paredes
		for g = 1, if grande then 7 else 3 do
			local ang, radio = g * 2.4 + azar:NextNumber(-0.4, 0.4), cam.ri * 6 * azar:NextNumber(0.45, 0.8)
			for _ = 1, 4 do
				local desde = centro + V(math.cos(ang) * radio + azar:NextNumber(-3, 3), 0, math.sin(ang) * radio + azar:NextNumber(-3, 3)) * signo
				local t = workspace:Raycast(desde, arriba * 40, rayos)
				if t then
					local p, puntos = t.Position + arriba * 0.5, {}
					table.insert(puntos, p)
					for _ = 1, azar:NextInteger(3, 5) do
						p += V(azar:NextNumber(-0.6, 0.6), -azar:NextNumber(0.7, 1.7), azar:NextNumber(-0.6, 0.6))
						table.insert(puntos, p)
					end
					hebra(detalles, puntos, azar:NextNumber(0.3, 0.55), "5B3B29")
				end
			end
		end
		-- hongos chicos donde la pared toca el piso
		for g = 1, if grande then 4 else 1 do
			local ang = g * 1.75 + (if grande then 0.5 else 2.2)
			local rumbo = V(math.cos(ang), 0, math.sin(ang)) * signo
			local pared = workspace:Raycast(centro - arriba * 1.5, rumbo * 60, rayos)
			if not pared or pared.Distance > cam.ri * 6 + 6 then continue end
			for k = 2, 3 do
				local desde = pared.Position - rumbo * azar:NextNumber(1, 3) + rumbo:Cross(arriba) * (k - 2) * 2
				local t = workspace:Raycast(desde + arriba * 3, -arriba * 16, rayos)
				if t then
					local l = hongo(detalles, t.Position - arriba * 0.2, if k == 2 then 1 else azar:NextNumber(0.4, 0.65), Config.COLONIAS[c].brillo, g * 1.7 + k)
					if k == 2 then luz(l, Color3.fromRGB(255, 200, 140), 18, 0.6) end
				end
			end
		end
	end
	-- raíces gruesas que suben por la pared y se pierden en el techo, y piedritas metidas en la tierra. Azar aparte: lo demás no se mueve
	local otro = Random.new(219)
	for nombre, grados in { reina = { 140, 178, 222, 268, 312 }, cria = { 60, 150 }, despensa = { 200, 300 } } do
		local cam = Config.CAMARAS[nombre]
		local centro = Config.punto(c, cam.i, cam.k, 5)
		local function toca(giro, alza)
			local g, a = math.rad(giro), math.rad(alza)
			local rumbo = V(math.cos(g) * math.cos(a) * signo, math.sin(a), math.sin(g) * math.cos(a) * signo)
			local t = workspace:Raycast(centro, rumbo * (cam.ri * 6 + 10), rayos)
			return t and t.Position, rumbo
		end
		for n, giro in grados do
			local puntos = {}
			for alza = -14, 66, 8 do
				local p, rumbo = toca(giro + math.sin(alza / 13 + n) * 5, alza)
				if not p or (#puntos > 0 and (puntos[#puntos] - p).Magnitude > 11) then break end
				table.insert(puntos, p - rumbo * 0.3)
			end
			if #puntos < 5 then continue end
			hebra(detalles, puntos, if nombre == "reina" then 2.6 else 1.9, "6A4932")
			local ramita = {}
			for k = 0, 3 do
				local p, rumbo = toca(giro + 6 + k * 6, 14 + k * 9)
				if p and (k == 0 or #ramita > 0 and (ramita[#ramita] - p).Magnitude < 9) then table.insert(ramita, p - rumbo * 0.2) end
			end
			hebra(detalles, ramita, 1.1, "7A563B")
		end
		for n = 1, if nombre == "reina" then 16 else 7 do
			local p, rumbo = toca(n * 137.5, otro:NextNumber(-9, 24))
			if p and (p - centro).Magnitude < cam.ri * 6 + 2 then
				local w = otro:NextNumber(1, 2)
				bloque(detalles, "Piedrita", CFrame.lookAt(p, p + rumbo) * F(0, 0, w * 0.15), V(w * 1.4, w * 0.8, w * 0.8), ({ "8A6F55", "9C8062", "77604B" })[n % 3 + 1]).CastShadow = false
			end
		end
	end
	-- despensa llena: montones de semillas y pilas de hojas cortadas, contra la pared
	local bodega = Config.CAMARAS.despensa
	local en = Config.punto(c, bodega.i, bodega.k, 5)
	for n, giro in { 196, 232, 300 } do
		local g = math.rad(giro)
		local rumbo = V(math.cos(g), 0, math.sin(g)) * signo
		local t = workspace:Raycast(en, rumbo * 40, rayos)
		local piso = t and workspace:Raycast(t.Position - rumbo * 5, -arriba * 14, rayos)
		if not piso then continue end
		local base = CFrame.lookAt(piso.Position, piso.Position - rumbo)
		if n == 2 then
			for k = 0, 5 do
				local cf = base * F(otro:NextNumber(-0.4, 0.4), 0.2 + k * 0.42, 0) * CFrame.Angles(0, k * 0.5, 0)
				bloque(detalles, "Hoja", cf, V(4.6 - k * 0.35, 0.42, 3.4 - k * 0.2), ({ "648139", "7B9A41", "56772F" })[k % 3 + 1])
				bloque(detalles, "Punta", cf * F(2.5 - k * 0.17, 0, 0), V(1, 0.38, 1.9), "8BA84A")
			end
		else
			for _, q in { { -1.9, 0.6, 0.5 }, { 0, 0.6, 0 }, { 1.9, 0.6, 0.6 }, { -0.9, 0.6, 1.9 }, { 1, 0.6, 2 }, { -0.9, 1.8, 0.7 }, { 0.9, 1.8, 0.7 }, { 0, 2.9, 0.7 } } do
				-- la pared y el piso no son parejos: cada semilla se separa de la pared y se apoya en lo que tenga abajo
				local z, y = q[3], q[2]
				local pared = workspace:Raycast((base * F(q[1], y + 0.6, -4)).Position, -base.LookVector * (z + 5.4), rayos)
				if pared then z = math.min(z, pared.Distance - 4 - 1.4) end
				if y < 1 then
					local suelo = workspace:Raycast((base * F(q[1], 3, z)).Position, -arriba * 6, rayos)
					if not suelo then continue end
					y += suelo.Position.Y - base.Position.Y
				end
				local cf = base * F(q[1], y, z) * CFrame.Angles(0, q[1] * 0.4 + q[2], 0)
				bloque(detalles, "Grano", cf, V(1.7, 1.25, 1.9), if n == 1 then "D09A4E" else "B9794A")
				bloque(detalles, "Lomo", cf * F(0, 0.66, 0), V(1.1, 0.24, 1.5), if n == 1 then "EBC67C" else "DBA673").CastShadow = false
			end
		end
	end
	-- para reconocer la despensa: letrero pegado a la pared del fondo, un caminito de semillas desde el pie de la rampa y un montón grande.
	-- Colgado en la entrada quedaba entre la cámara y tu hormiga y tapaba la pantalla
	local function lugar(i, k) return Config.punto(c, Config.NIDO.i + i, Config.NIDO.k + k, 4.5) end
	local paso, sala = lugar(19.1, 11.9), lugar(15.6, 15.4)
	local mira = CFrame.lookAt(paso + arriba * 3.5, V(sala.X, paso.Y + 3.5, sala.Z)) * CFrame.Angles(0, math.rad(-5), 0) * F(-1, 0, 0)
	local fondo = math.huge
	for x = -6.5, 6.5, 1.3 do
		for y = -2.3, 2.3, 2.3 do
			local t = workspace:Raycast((mira * F(x, y, 0)).Position, -mira.LookVector * 60, rayos)
			if t then fondo = math.min(fondo, t.Distance) end
		end
	end
	if fondo < math.huge then Tierra.letrero(detalles, mira * F(0, 0, fondo - 0.3), "DESPENSA", "semilla") end
	local function semilla(p, w, giro, tono)
		local t = workspace:Raycast(p, -arriba * 20, rayos)
		if not t then return end
		local cf = F(t.Position + arriba * w * 0.3) * CFrame.Angles(0, giro, 0)
		bloque(detalles, "Grano", cf, V(w, w * 0.74, w * 1.15), if tono == 1 then "D09A4E" else "B9794A")
		bloque(detalles, "Lomo", cf * F(0, w * 0.39, 0), V(w * 0.62, w * 0.14, w * 0.9), if tono == 1 then "EBC67C" else "DBA673").CastShadow = false
	end
	local camino = { lugar(15.6, 15.4), lugar(18.2, 13.6), lugar(19.4, 11.2), lugar(19.8, 9) }
	for n = 1, 3 do
		for k = 0, 2, 2 do -- pocas y chicas: con doce se veía cargado
			local p = camino[n]:Lerp(camino[n + 1], k / 4)
			semilla(p + V(otro:NextNumber(-1.6, 1.6), 0, otro:NextNumber(-1.6, 1.6)), otro:NextNumber(0.75, 1.15), n * 2 + k * 1.3, (n + k / 2) % 2)
		end
	end
	do -- el montón: capas de semillas grandes, cada vez menos, recargadas en la pared
		local g = math.rad(268)
		local rumbo = V(math.cos(g), 0, math.sin(g)) * signo
		local t = workspace:Raycast(en, rumbo * 40, rayos)
		local piso = t and workspace:Raycast(t.Position - rumbo * 5.5, -arriba * 16, rayos)
		if piso then
			local base = CFrame.lookAt(piso.Position, piso.Position - rumbo)
			for alto, fila in { { 7, 4.6 }, { 6, 2.9 }, { 3, 1.5 }, { 1, 0 } } do
				for k = 1, fila[1] do
					local a = k / fila[1] * 2 * math.pi + alto
					local cf = base * F(math.cos(a) * fila[2], 0.9 + (alto - 1) * 1.65, math.sin(a) * fila[2] * 0.7) * CFrame.Angles(0.12, a * 1.7, 0.1)
					bloque(detalles, "Grano", cf, V(2.9, 2.1, 3.3), ({ "D09A4E", "B9794A", "C68A3F" })[(k + alto) % 3 + 1])
					bloque(detalles, "Lomo", cf * F(0, 1.1, 0), V(1.8, 0.36, 2.6), if (k + alto) % 3 == 1 then "DBA673" else "EBC67C").CastShadow = false
				end
			end
			local foco = bloque(detalles, "Luz", base * F(0, 9, -6), Vector3.one, "FFFFFF")
			foco.Transparency = 1
			luz(foco, Color3.fromRGB(255, 214, 130), 26, 0.9)
		end
	end
	-- luz suave donde se juntan los caminos, para que las columnas no se vean negras
	for _, q in { { 13, 14.6 }, { 18.2, 12.6 }, { 10.2, 19.4 } } do
		local foco = bloque(detalles, "Luz", F(Config.punto(c, Config.NIDO.i + q[1], Config.NIDO.k + q[2], 3.6)), Vector3.one, "FFFFFF")
		foco.Transparency = 1
		luz(foco, Color3.fromRGB(255, 205, 155), 34, 0.55)
	end
	-- cama de la reina: pelusa y pedacitos de hoja sobre tierra fina
	local centro = Config.punto(c, Config.REINA.i, Config.REINA.k, Config.REINA.capa)
	for n = 1, 22 do -- dos vueltas de hojas secas: se ve desde la rampa que ahí vive la reina
		local afuera = n <= 13
		local ang = (if afuera then n / 13 else (n + 0.5) / 9) * 2 * math.pi + otro:NextNumber(-0.16, 0.16)
		local radio = (if afuera then 11 else 6.8) + otro:NextNumber(-0.9, 0.9)
		local t = workspace:Raycast(centro + V(math.cos(ang) * radio, 8, math.sin(ang) * radio) * V(signo, 1, signo), -arriba * 17, rayos)
		if t then
			local cf = CFrame.lookAt(t.Position, t.Position + V(math.cos(ang), 0, math.sin(ang)) * signo) * F(0, if afuera then 0.1 else 0.22, 0) * CFrame.Angles(0.05, otro:NextNumber(-0.45, 0.45), 0)
			bloque(detalles, "Cama", cf, V(otro:NextNumber(3, 4), 0.2 + n % 4 * 0.05, otro:NextNumber(4.4, 6.4)), ({ "8A7A48", "A08555", "76713F" })[n % 3 + 1]).CastShadow = false
			bloque(detalles, "Cama", cf * F(0, 0.17, 0), V(0.35, 0.16, 5), "BFA26C").CastShadow = false
		end
	end
	for n = 1, 34 do
		local ang, radio = n * 2.4, 4 + math.sqrt(n / 34) * 13
		local t = workspace:Raycast(centro + V(math.cos(ang) * radio, 8, math.sin(ang) * radio) * V(signo, 1, signo), -arriba * 17, rayos)
		if t then
			local w = azar:NextNumber(0.6, 1.7)
			bloque(detalles, "Cama", CFrame.Angles(0, ang * 1.7, 0) + t.Position + arriba * 0.05, V(w, 0.18, w * azar:NextNumber(0.35, 0.7)),
				if n % 6 == 0 then "7E8C45" elseif n % 2 == 0 then "B08A5C" else "94704A").CastShadow = false
		end
	end
end
local function racion(padre, cf, j)
	local function parte(nombre, x, y, z, w, h, l, tono)
		bloque(padre, nombre, cf * F(x,y,z), V(w,h,l), tono).CastShadow = false
	end
	if j % 2 == 0 then
		-- Recorte de hoja, con el nervio y una esquina mordida.
		parte("Hoja", 0,0.21,0, 1.86,0.42,1.8, "648139")
		parte("Punta", 0,0.2,-1.2, 1.04,0.4,0.7, "819E40")
		parte("Borde", -0.26,0.19,1.08, 1.19,0.38,0.52, "527237")
		parte("Nervio", 0,0.46,0.03, 0.15,0.13,2.73, "ADC65A")
		parte("Pecíolo", 0,0.27,1.49, 0.23,0.32,0.6, "8BA44D")
	elseif j == 5 or j == 11 then
		-- Trozo de fruta con piel y pulpa clara.
		parte("Piel", 0,0.21,0, 1.82,0.42,2.51, "A74030")
		parte("Pulpa", 0,0.79,0, 1.74,0.78,2.43, "F3CD83")
		parte("Pulpa", 0,1.34,0.39, 1.62,0.36,1.57, "FFE2A4")
		parte("Semilla", -0.24,1.53,0.44, 0.3,0.08,0.55, "653727")
	else
		parte("Grano", 0,0.59,0, 1.73,1.18,1.94, "C68A3F")
		parte("Lomo", 0,1.3,0, 1.15,0.34,1.77, "E4B968")
		parte("Surco", 0,1.48,0, 0.13,0.06,1.57, "A36932")
		parte("Germen", 0,0.53,-1.14, 1.18,0.86,0.46, "F2D48A")
		parte("Cáscara", 0,0.54,1.14, 1.11,0.8,0.46, "905629")
	end
end

local function ambientar(mapa, mundo, detalles)
	-- Colores de tierra que cambian suave: húmeda y oscura arriba, pisada y clara abajo, con manchas
	-- grandes de barro. Las medidas salen de Config, así siguen al mapa.
	local boca, sala = Config.punto(1, Config.BOCA.i, Config.BOCA.k, 0), Config.punto(1, Config.NIDO.i + 11, Config.NIDO.k + 12, 0)
	local cama = Config.punto(1, Config.REINA.i, Config.REINA.k, 0)
	local hex = Color3.fromHex
	local HUMEDA, PARED, PISO, BARRO, FINA, SECA = hex("38281F"), hex("6F4C35"), hex("7D5A3F"), hex("9C6C47"), hex("A17C56"), hex("A98159")
	local VETA, CLARO, SOMBRA = hex("BD9E77"), hex("B0987D"), hex("675452")
	-- cada mapa tiñe la misma tierra: TIERRA_NIDO = { pared, piso, material opcional }. Sin ella quedan estos colores, los del clásico
	local N = Config.TIERRA_NIDO
	local fisica = N and N[3] and PhysicalProperties.new(N[3])
	if N then
		local function tenir(antes, nueva) -- cuánto cambia cada canal
			local r, g, b = nueva.R / antes.R, nueva.G / antes.G, nueva.B / antes.B
			return function(col) return Color3.new(math.min(1, col.R * r), math.min(1, col.G * g), math.min(1, col.B * b)) end
		end
		local pared, piso = tenir(PARED, N[1]), tenir(PISO, N[2])
		HUMEDA, PARED, BARRO, VETA = pared(HUMEDA), pared(PARED), pared(BARRO), pared(VETA)
		PISO, FINA = piso(PISO), piso(FINA)
	end
	local function color(p, sendero)
		local v = p.Position
		local signo = if v.X > 0 then -1 else 1 -- el nido 2 es el 1 girado
		local x, z = v.X * signo, v.Z * signo
		local grano = math.noise(x / 4.1, v.Y / 4.1, z / 4.1) * 0.13
		local mancha = math.clamp(math.noise(x / 24, v.Y / 15, z / 24 + 3) * 1.7 + 0.25, 0, 1)
		local dBoca = math.sqrt((x - boca.X) ^ 2 + (z - boca.Z) ^ 2)
		local base
		if v.Y > 0.5 then
			-- la loma: seca y clara en la punta, húmeda abajo. El pasto se queda como está
			if dBoca > 80 or p.Color.G > p.Color.R then return end
			base = (if Config.LOMA then Config.LOMA[1] else PARED):Lerp(if Config.LOMA then Config.LOMA[2] else SECA, math.clamp(0.25 + v.Y / 42 + mancha * 0.45, 0, 1))
		elseif v.Y > -52 and (sendero and dBoca < 78 or v.Y < -3 and (x - sala.X) ^ 2 + (z - sala.Z) ^ 2 < 100 ^ 2) then
			local arribaT = math.clamp((v.Y + 32) / 24, 0, 1)
			if sendero then base = PISO:Lerp(FINA, 0.15 + mancha * 0.3)
			elseif v.Y + p.Size.Y / 2 < -34.5 then
				base = PISO:Lerp(FINA, math.clamp(1.15 - math.sqrt((x - cama.X) ^ 2 + (z - cama.Z) ^ 2) / 26, 0, 0.8) + mancha * 0.12)
			else
				base = PARED:Lerp(BARRO, mancha * 0.7):Lerp(HUMEDA, arribaT * 0.6)
				-- vetas de barro claro y de tierra negra, un poco onduladas
				local h = v.Y + math.noise(x / 19, z / 19, 7) * 4
				if h > -28 and h < -24.5 then base = base:Lerp(VETA, 0.62) elseif h > -21 and h < -18.5 then base = base:Lerp(HUMEDA, 0.59) end
			end
			-- Mantener la fricción original en los nidos con suelo especial.
			if fisica and not p.CustomPhysicalProperties then p.CustomPhysicalProperties = fisica end
			base = base:Lerp(if sendero then CLARO else SOMBRA, 0.23)
		else return end
		p.Color = base:Lerp(if grano < 0 then Color3.new() else Color3.new(1, 0.86, 0.68), math.abs(grano))
	end	for _,p in mundo:GetChildren() do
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
		elseif p.Name == "Copa" then
			local l = p:FindFirstChildOfClass("PointLight")
			if l then
				local s = if v.X > 0 then -1 else 1
				local m = Config.CORRIMIENTO
				if v.Y < -15 and v.X * s < m.X - 52 and v.Z * s < m.Z - 52 then l.Brightness *= 0.6 end
			end
		end
	end
	-- Conserva los puntos de la despensa y deja huecos entre porciones.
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
		racion(detalles, marco, j)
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
