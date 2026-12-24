-- ModuleScript en ServerScriptService. La cueva de la araña es distinta en cada mapa: aquí van sus adornos.
-- La forma y los colores de la sala los da CUEVA en el archivo del mapa, y los talla Mundo. El clásico no trae CUEVA: se queda como estaba.
-- Todo se escribe para un lado, en bloques { u, v } desde el centro, y se repite girado: queda parejo para los dos nidos.
-- Lo que choca va en workspace.Mundo; lo demás en workspace.Mapa. Nada tapa la rampa ni la boca del túnel (de eso se encarga "libre").
-- Colores: nada de naranja vivo ni azul brillante, que son de las marcas de rival y aliada.
local Config = require(game.ReplicatedStorage:WaitForChild("Config"))
local V, C, A = Vector3.new, CFrame.new, CFrame.Angles
local B, W = Config.BLOQUE, Config.ANCHO
local function hex(n) return Color3.fromRGB(n // 65536, n // 256 % 256, n % 256) end
local Cuevas = {}

local rayo = RaycastParams.new()
rayo.FilterType = Enum.RaycastFilterType.Include
local ALTURA = -21 -- a media sala: desde aquí se buscan piso, techo y paredes
local mapa, solidos

local function mundo(u, v, y) return V((u + v) / math.sqrt(2) * B, y or ALTURA, (u - v) / math.sqrt(2) * B) end
local function buscar(u, v, hacia)
	local t = workspace:Raycast(mundo(u, v), hacia, rayo)
	return if t then t.Position else nil
end
-- lejos de la bajada, del túnel y de donde vive la araña
local function libre(u, v, margen)
	if math.sqrt(u * u + v * v) < 2.6 then return false end
	local function cerca(p, r)
		local i, k = p[1] - (W - 1) / 2, p[2] - (W - 1) / 2
		local pu, pv = (i + k) / math.sqrt(2), (i - k) / math.sqrt(2)
		return math.min(math.sqrt((u - pu) ^ 2 + (v - pv) ^ 2), math.sqrt((u + pu) ^ 2 + (v + pv) ^ 2)) < r + margen
	end
	return not cerca(Config.RAMPAS[2].a, 3) and not cerca(Config.TIERRA_FLOJA.tunel.camino[1], 2.4)
end

-- dibujar(pon, azar): "pon" agrega un cubo. "choca" lo vuelve sólido
local function grupo(nombre, base, dibujar, semilla)
	local m = Instance.new("Model")
	m.Name = nombre
	dibujar(function(tam, cf, color, op)
		op = op or {}
		local p = Instance.new("Part")
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.Material = if op.brilla then Enum.Material.Neon else Enum.Material.SmoothPlastic
		p.Size, p.CFrame, p.Color = tam, base * cf, color
		p.CastShadow = not op.brilla and tam.Magnitude > 3
		p.Transparency = op.alfa or 0
		if op.choca then
			p.CanCollide, p.CanQuery, p.Parent = true, true, solidos
		else
			p.Parent = m
		end
		if op.luz then
			local l = Instance.new("PointLight")
			l.Color, l.Range, l.Brightness, l.Shadows = op.luz, op.alcance or 30, op.fuerza or 0.9, false
			l.Parent = p
		end
	end, Random.new(semilla or 1))
	m.Parent = mapa
end
-- las tres formas de acomodar algo: en el piso, colgado del techo, o pegado a la pared que quede en ese rumbo (viendo hacia adentro)
local function enPiso(nombre, u, v, dibujar, semilla)
	if not libre(u, v, 0) then return end
	for s = 1, -1, -2 do
		local p = buscar(u * s, v * s, V(0, -30, 0))
		if p then grupo(nombre, C(p) * A(0, math.atan2(u + v, u - v) + (if s < 0 then math.pi else 0), 0), dibujar, semilla) end
	end
end
local function enTecho(nombre, u, v, dibujar, semilla)
	for s = 1, -1, -2 do
		local p = buscar(u * s, v * s, V(0, 30, 0))
		if p and p.Y < -5 then grupo(nombre, C(p) * A(0, math.atan2(u + v, u - v) + (if s < 0 then math.pi else 0), 0), dibujar, semilla) end
	end
end
local function enPared(nombre, grados, alto, dibujar, semilla)
	local u, v = math.cos(math.rad(grados)), math.sin(math.rad(grados))
	if not libre(u * 7, v * 7, 0.6) then return end
	for s = 1, -1, -2 do
		local hacia = mundo(u * s, v * s, 0).Unit
		local t = workspace:Raycast(V(0, -33 + alto, 0) + hacia * 24, hacia * 80, rayo)
		if t then grupo(nombre, CFrame.lookAt(t.Position, t.Position - hacia), dibujar, semilla) end
	end
end
-- cubos apilados que se van haciendo angostos: estalactitas (signo -1) y estalagmitas (signo 1)
local function punta(pon, x, z, alto, ancho, signo, colores, op)
	local y, n = 0, math.max(2, math.ceil(alto / 1.8))
	for i = 1, n do
		local h, a = alto / n, ancho * (1 - (i - 1) / n * 0.82)
		pon(V(a, h + 0.05, a), C(x + (i % 2) * 0.12, signo * (y + h / 2 - 0.15), z) * A(0, i * 0.5, 0), colores[(i - 1) % #colores + 1], op)
		y += h
	end
end

---------------------------------------------------------------- en todas: señas de que aquí vive una araña
local SEDA, SEDA2 = hex(0xE9E4D4), hex(0xCFC9BA)
-- bulto envuelto en seda que cuelga del techo
local function capullo(pon, r)
	local largo = r:NextNumber(2.5, 5)
	pon(V(0.22, largo, 0.22), C(0, -largo / 2, 0), SEDA2)
	for n, a in { 1.5, 2.5, 2.7, 2.1, 1.2 } do
		pon(V(a, 1.15, a), C(0, -largo - n * 1.05 + 0.4, 0) * A(0, n * 0.45, 0), if n % 2 == 0 then SEDA2 else SEDA)
	end
	for l = -1, 1, 2 do pon(V(0.3, 0.3, 1.9), C(l * 1.1, -largo - 2.4, -1) * A(0.5, l * 0.5, 0), hex(0x4A3428)) end -- se le salen las patas
end
-- telaraña de rincón, hecha de tiras
local function tela(pon, r)
	local t = r:NextNumber(0.9, 1.25)
	for n = -2, 2 do pon(V(0.2, 8.5 * t, 0.2), A(0, 0, n * 0.36) * C(0, -4.2 * t, 0.6), SEDA, { alfa = 0.15 }) end
	for f = 1, 3 do
		for n = -2, 1 do pon(V(2.3 * f * 0.42 * t, 0.18, 0.18), A(0, 0, (n + 0.5) * 0.36) * C(0, -2.4 * f * t, 0.62), SEDA2, { alfa = 0.15 }) end
	end
end

---------------------------------------------------------------- una función por mapa
local ESTILOS = {}

-- Tres claros: la araña vive debajo de un árbol enorme. Sus raíces salen de un nudo en el techo, cruzan la sala y bajan al piso
function ESTILOS.raices()
	local RAIZ, RAIZ2, RAIZ3, PUNTA = hex(0xBFA280), hex(0xD0B693), hex(0xA18566), hex(0xDFCCA8)
	local MUSGO, MUSGO2 = hex(0x4F7038), hex(0x7C9A48)
	local LUZ = hex(0xDCE8A4)
	-- una raíz: cubos que siguen una curva por los puntos { u, v, y }. Sin "y" va pegada al techo
	local function raiz(puntos, grueso, fin, semilla, op)
		for s = 1, -1, -2 do
			local r, q = Random.new(semilla), {}
			for n, p in puntos do
				local t = if p[3] then nil else buscar(p[1] * s, p[2] * s, V(0, 30, 0))
				q[n] = mundo(p[1] * s, p[2] * s, p[3] or (if t then t.Y else -13) - grueso * 0.2)
			end
			local function curva(x) -- pasa suave por todos los puntos
				local n = math.clamp(math.floor(x), 1, #q - 1)
				local t, b, c = x - n, q[n], q[n + 1]
				local a, d = q[n - 1] or b * 2 - c, q[n + 2] or c * 2 - b
				return (b * 2 + (c - a) * t + (a * 2 - b * 5 + c * 4 - d) * t ^ 2 + (b * 3 - a - c * 3 + d) * t ^ 3) / 2
			end
			local largo = 0
			for n = 2, #q do largo += (q[n] - q[n - 1]).Magnitude end
			local total = math.ceil(largo / 5.2)
			grupo("Raiz", C(), function(pon)
				local antes = curva(1)
				for i = 1, total do
					local va = curva(1 + (#q - 1) * i / total)
					local g = grueso + (fin - grueso) * i / total + (if i % 2 == 0 then 0.35 else 0)
					pon(V(g, g * 0.92, (va - antes).Magnitude + g * 0.45), CFrame.lookAt((va + antes) / 2, va) * A(0, 0, r:NextNumber(-0.25, 0.25)), if i % 4 == 0 then RAIZ3 elseif i % 2 == 0 then RAIZ2 else RAIZ, op)
					antes = va
				end
			end)
		end
	end
	-- el nudo de donde salen todas, arriba de la araña
	enTecho("Nudo", 0, 0.01, function(pon)
		pon(V(17, 5, 12), C(0, -0.4, 0) * A(0.05, 0, 0.04), RAIZ3)
		pon(V(11, 6, 9), C(2, -1.4, 1) * A(0.07, 0.5, 0.06), RAIZ)
	end)
	-- arcos: se pasa por abajo. Uno frente a la bajada y otro frente al túnel; estos sí chocan
	local duro = { choca = true }
	raiz({ { -6.3, -3.5, -39 }, { -5.5, -3.7, -28 }, { -3.8, -4.2, -18 }, { -1.6, -4.7, -15.4 }, { 0.9, -5.1, -18 }, { 2.3, -5.4, -28 }, { 2.7, -5.6, -39 } }, 5, 4.4, 3, duro)
	raiz({ { -7.4, 1.4, -39 }, { -6.9, 1.7, -29 }, { -5.8, 2.7, -20 }, { -4.6, 3.8, -18 }, { -3.5, 4.8, -21 }, { -2.9, 5.4, -30 }, { -2.7, 5.6, -39 } }, 4.2, 3.6, 4, duro)
	-- las que cruzan el techo y bajan por la pared
	raiz({ { 0, 0 }, { -3, -1.4 }, { -6, -2.6 }, { -8.2, -3, -20 }, { -9, -3.1, -27 }, { -9.3, -3.1, -38 } }, 5.4, 3.4, 5)
	raiz({ { 0, 0 }, { -3.2, 0.9 }, { -6, 0.6 }, { -8, 0.1, -21 }, { -8.5, 0, -37 } }, 4.8, 3, 6)
	raiz({ { 0, 0 }, { 0.4, -3 }, { 1, -6 }, { 1.2, -7.7, -20 }, { 1.2, -8, -37 } }, 4.6, 3, 7)
	raiz({ { -1.5, 0.6 }, { -3, 3 }, { -4.4, 5.4 }, { -4.6, 6.9, -22 } }, 3.8, 2.4, 8)
	-- ramas delgadas que se despegan de las gruesas
	raiz({ { -3, -1.4 }, { -4.2, -2.6, -15.5 }, { -5, -3.8, -16.5 } }, 2, 1.4, 9)
	-- dedos al pie de los arcos: van medio enterrados y no chocan
	raiz({ { -5.9, -3.6, -31.5 }, { -5.1, -3, -35.2 }, { -4, -2.2, -36.4 }, { -3.2, -2, -37.4 } }, 3, 1.4, 10)
	raiz({ { 2.6, -5.5, -32 }, { 2.3, -4.9, -35.6 }, { 1.7, -4, -36.4 }, { 1.4, -3.3, -37.4 } }, 2.8, 1.4, 11)
	raiz({ { -7.1, 1.6, -31.5 }, { -6.3, 1.2, -35.2 }, { -5.2, 0.8, -36.4 }, { -4.4, 0.8, -37.4 } }, 2.8, 1.4, 12)
	-- raicillas que cuelgan del techo, con la punta clara
	for n = 1, 9 do
		local a, d = n * 2.4, 2.4 + n % 5 * 1.1
		enTecho("Raicilla", math.cos(a) * d, math.sin(a) * d * 0.8, function(pon, r)
			for i = 1, 2 do
				local l, x, z = r:NextNumber(2.5, 5), i * 2 - 3, r:NextNumber(-1.2, 1.2)
				pon(V(0.8, l, 0.8), C(x, 0.4 - l / 2, z), if i == 1 then RAIZ3 else RAIZ)
				pon(V(0.45, 1.6, 0.45), C(x + 0.1, -0.2 - l, z), PUNTA)
			end
		end, n)
	end
	-- honguitos que alumbran las raíces
	for n, q in { { -7.6, -3.2 }, { -5.6, 1.2 } } do
		enPiso("Honguitos", q[1], q[2], function(pon)
			for i = 1, 3 do
				local x, z, h = math.cos(i * 2.1) * 1.3, math.sin(i * 2.1) * 1.3, 1.2 + i * 0.7
				pon(V(0.5, h + 0.4, 0.5), C(x, h / 2 - 0.2, z), PUNTA)
				pon(V(1.7, 0.7, 1.7), C(x, h + 0.4, z) * A(0, i, 0), LUZ, { brilla = true, luz = if i == 3 then LUZ else nil, alcance = 34 })
			end
		end, n)
	end
	-- musgo y tréboles que se colaron
	for n, q in { { -8, -2 }, { -5, -1.2 }, { 0.8, -4 }, { -3.6, -3 } } do
		enPiso("Musgo", q[1], q[2], function(pon, r)
			for i = 1, 3 do pon(V(r:NextNumber(2.4, 5), 0.35, r:NextNumber(2.4, 5)), C(r:NextNumber(-2, 2), 0.05 + i * 0.07, r:NextNumber(-2, 2)) * A(0, i, 0), if i % 2 == 0 then MUSGO else MUSGO2) end
			for i = 1, 2 do
				local a = i * 2.1 + n
				pon(V(0.3, 2.2, 0.3), C(math.cos(a) * 1.6, 1, math.sin(a) * 1.6), MUSGO)
				pon(V(1.7, 0.3, 1.7), C(math.cos(a) * 1.6, 2.2, math.sin(a) * 1.6) * A(0.15, a, 0), MUSGO2)
			end
		end, n)
	end
	return { capullos = { { -7.4, -4 }, { -3, -2.6 }, { 3.4, 1.4 } }, telas = { 12, 44, 185, 214 } }
end

-- Río seco: a donde se fue el agua. Una poza en medio y piedra que gotea
function ESTILOS.poza()
	local ROCA, ROCA2, CAL = hex(0x5C6468), hex(0x737B7C), hex(0xA9ADA2)
	local a = Config.CUEVA.poza
	-- la tierra café que se asomaba entre la piedra se pinta de roca. Junto a la bajada solo de la mitad para abajo: arriba sigue siendo tierra
	local r = Config.RAMPAS[2]
	local function plano(p) -- de { i, k } a u, v
		local i, k = p[1] - (W - 1) / 2, p[2] - (W - 1) / 2
		return Vector2.new((i + k) / math.sqrt(2), (i - k) / math.sqrt(2))
	end
	local pie, boca = plano(r.a), plano(r.b)
	local pared, piso = Config.CUEVA.pared, Config.CUEVA.piso
	for _, p in solidos:GetChildren() do
		if p.Name ~= "B" or p.Position.Y > -6 then continue end
		local x, z = p.Position.X / B, p.Position.Z / B
		local c, gris = Vector2.new((x + z) / math.sqrt(2), (x - z) / math.sqrt(2)), p.Color
		if c.Magnitude > 13.5 or gris.R < gris.B * 1.12 then continue end
		if c:Dot(boca) < 0 then c *= -1 end
		local rumbo = (boca - pie).Unit
		local d = c - pie
		local avance, lado = d:Dot(rumbo), math.abs(d.X * rumbo.Y - d.Y * rumbo.X)
		if avance > 0 and lado < 5 and p.Position.Y > -19 + math.noise(x * 0.4, z * 0.4, 3.7) * 9 then continue end
		local tono = 0.92 + math.abs(p.Position.X * 7.3 + p.Position.Y * 13.7 + p.Position.Z * 29.1) % 97 / 97 * 0.12
		local color = if p.Position.Y < -35 then piso else pared
		p.Color = Color3.new(color.R * tono, color.G * tono, color.B * tono)
	end
	-- la poza va por cuadros de 3 studs. El hoyo mide un bloque: se rellena con lajas para que quede bajita,
	-- con un escalón en la orilla, y así la Obrera camina con el lomo de fuera
	local L, N = B / 2, math.ceil((a[1] + 2) * 2)
	local hoyo = {}
	for i = -N, N - 1 do
		for k = -N, N - 1 do
			local t = workspace:Raycast(V((i + 0.5) * L, ALTURA, (k + 0.5) * L), V(0, -30, 0), rayo)
			local u, v = (i + k + 1) / 2 / math.sqrt(2), (i - k) / 2 / math.sqrt(2)
			if t and t.Position.Y < -36.9 and (u / a[1]) ^ 2 + (v / a[2]) ^ 2 < 1.6 then hoyo[i * 100 + k] = 2 end
		end
	end
	for id in hoyo do
		for _, d in { -101, -100, -99, -1, 1, 99, 100, 101 } do if not hoyo[id + d] then hoyo[id] = 1 end end
	end
	-- junta cuadros iguales en rectángulos: menos piezas y menos uniones a la vista
	local function juntar(vale, maximo, hacer)
		local usado = {}
		for i = -N, N - 1 do
			for k = -N, N - 1 do
				local function sirve(x, z) return hoyo[x * 100 + z] and vale(hoyo[x * 100 + z]) and not usado[x * 100 + z] end
				if not sirve(i, k) then continue end
				local ancho, largo = 1, 1
				while largo < maximo and sirve(i, k + largo) do largo += 1 end
				while ancho < maximo do
					local cabe = true
					for z = k, k + largo - 1 do cabe = cabe and sirve(i + ancho, z) end
					if not cabe then break end
					ancho += 1
				end
				for x = i, i + ancho - 1 do for z = k, k + largo - 1 do usado[x * 100 + z] = true end end
				hacer(V((i + ancho / 2) * L, 0, (k + largo / 2) * L), ancho * L, largo * L)
			end
		end
	end
	local LAMA, LAMA2 = hex(0x4B5A52), hex(0x3C4C4A)
	grupo("Fondo", C(), function(pon, azar)
		juntar(function(t) return t == 1 end, 4, function(p, x, z) pon(V(x, 3, z), C(p + V(0, -37.25 - 1.5, 0)), LAMA:Lerp(ROCA2, azar:NextNumber(0, 0.4)), { choca = true }) end)
		juntar(function(t) return t == 2 end, 4, function(p, x, z) pon(V(x, 3, z), C(p + V(0, -38.4 - 1.5, 0)), LAMA2:Lerp(LAMA, azar:NextNumber(0, 0.5)), { choca = true }) end)
	end)
	-- el agua: una sola capa delgada de un solo tono; lo hondo se nota por el fondo más oscuro
	local y = -36.7
	grupo("Poza", C(0, y, 0), function(pon)
		juntar(function() return true end, 40, function(p, x, z) pon(V(x, 0.1, z), C(p), hex(0x3F8583), { alfa = 0.38 }) end)
	end)
	for s = 1, -1, -2 do
		for n = 1, 6 do -- brillos sueltos, cortos y largos
			local g, d = n * 2.4, 0.3 + n % 3 * 0.22
			grupo("Reflejo", C(mundo(math.cos(g) * a[1] * d * s, math.sin(g) * a[2] * d * s, y + 0.1)), function(pon)
				pon(V(0.45, 0.06, 2 + n % 3 * 1.3), C(), hex(0xBFE3DA), { alfa = 0.5 })
				pon(V(0.45, 0.06, 1.3), C(0.9, 0, 1.1), hex(0xBFE3DA), { alfa = 0.6 })
			end)
		end
		-- gotera: una estalactita larga, su hilo de agua y las ondas donde cae
		for n, q in { { 1.9, 1.1 } } do
			local techo = buscar(q[1] * s, q[2] * s, V(0, 30, 0))
			if not techo then continue end
			grupo("Gotera", C(techo), function(pon)
				punta(pon, 0, 0, 8, 3.2, -1, { ROCA, ROCA2, CAL })
				local desde, hasta = techo.Y - 7.9, y + 0.05
				pon(V(0.1, desde - hasta, 0.1), C(0, (desde + hasta) / 2 - techo.Y, 0), hex(0xBFE3DA), { alfa = 0.6 })
				for o = 1, 2 do
					for l = 0, 3 do pon(V(o * 1.8 + 0.22, 0.06, 0.22), C(0, y + 0.18 - techo.Y, 0) * A(0, l * math.pi / 2, 0) * C(0.11, 0, o * 0.9), hex(0xBFE3DA), { alfa = 0.3 + o * 0.15 }) end
				end
			end, n)
		end
	end
	grupo("Resplandor", C(0, y + 5, 0), function(pon) pon(V(0.2, 0.2, 0.2), C(), CAL, { alfa = 1, luz = hex(0xA9D8C8), alcance = 34, fuerza = 0.7 }) end)
	for n = 1, 14 do -- techo con picos
		local g, d = n * 2.4, 1.6 + n % 6 * 1.05
		enTecho("Estalactita", math.cos(g) * d, math.sin(g) * d, function(pon, r)
			punta(pon, 0, 0, r:NextNumber(3, 6.5), r:NextNumber(1.6, 2.6), -1, { ROCA, ROCA2, CAL })
			if n % 2 == 0 then punta(pon, 2, 1, r:NextNumber(2, 3.4), 1.2, -1, { ROCA2, CAL }) end
		end, n)
	end
	for n, q in { { -6.6, -4.6 }, { -4.2, -7 }, { -7.6, -2 }, { -1.4, -7.4 }, { -7, 3.4 }, { 5, -2.8 } } do
		enPiso("Estalagmita", q[1], q[2], function(pon, r)
			punta(pon, 0, 0, r:NextNumber(4, 7), 3, 1, { ROCA, ROCA2, CAL }, { choca = true })
			punta(pon, 2.4, 1.2, r:NextNumber(1.8, 3), 1.8, 1, { ROCA2, CAL })
			punta(pon, -1.7, 1.9, 1.7, 1.4, 1, { ROCA2, CAL })
		end, n)
	end
	for n = 1, 9 do -- piedras de río a la orilla
		local g = n * 0.72
		local u, v = math.cos(g) * (a[1] + 0.5), math.sin(g) * (a[2] + 0.5)
		enPiso("Canto", u, v, function(pon, r)
			for i = 1, 3 do
				local t = r:NextNumber(0.9, 2)
				pon(V(t * 1.4, t * 0.7, t), C(i * 1.7 - 3.4, t * 0.25, r:NextNumber(-1, 1)) * A(0, i, 0), if i % 2 == 0 then ROCA2 else CAL)
			end
		end, n)
	end
	return { capullos = { { -5.4, -5.6 }, { 4.2, -1.8 } }, telas = { 205, 240, 20 } }
end

-- Tronco caído: un pedazo de tronco enterrado y podrido por dentro
function ESTILOS.madera()
	local TABLA, TABLA2, TABLA3, CORAZON = hex(0x6E4E34), hex(0x82603F), hex(0x553A28), hex(0xA9835A)
	local LUZ = hex(0xC6E86A)
	-- costillas de madera: cada una sube por la pared y se dobla al techo
	for n, g in { 2, 14, 26, 38, 50, 96, 160, 172, 184, 196, 208, 220 } do
		enPared("Costilla", g, 10, function(pon, r)
			for i = 0, 3 do pon(V(2.4, 4.3, 1.4), C(0, -8 + i * 4.2, 0.2 - (if i == 3 then 1.6 else 0)) * A(if i == 3 then -0.5 else 0, 0, r:NextNumber(-0.04, 0.04)), if (n + i) % 3 == 0 then TABLA3 elseif i % 2 == 0 then TABLA else TABLA2) end
			if n % 3 == 0 then -- hoyos de carcoma
				for i = 1, 3 do pon(V(0.9, 0.9, 0.3), C(r:NextNumber(-0.6, 0.6), -7 + i * 3, -0.62), hex(0x2A1C14)) end
			end
		end, n)
	end
	-- repisas de hongo que alumbran
	for n, g in { 8, 32, 166, 190, 214 } do
		enPared("Repisa", g, 8 + n % 2 * 4, function(pon, r)
			for i = 0, 2 do
				local t = 4.4 - i * 1.1
				pon(V(t, 0.7, t * 0.62), C(r:NextNumber(-0.6, 0.6), i * 1.9, -t * 0.25), hex(0xD9CBA0))
				pon(V(t * 0.86, 0.3, t * 0.52), C(0, i * 1.9 - 0.45, -t * 0.25), LUZ, { brilla = true, luz = if i == 0 then LUZ else nil, alcance = 26 })
			end
		end, n)
	end
	-- montones de aserrín y astillas
	for n, q in { { -9.8, -2.2 }, { -7.4, -4.2 }, { -11, -4 }, { -5, -1.4 }, { 1.2, -5 }, { -8.6, 0.4 } } do
		enPiso("Aserrin", q[1], q[2], function(pon, r)
			for i = 0, 2 do pon(V(5.4 - i * 1.7, 0.7, 4.6 - i * 1.5), C(0, 0.2 + i * 0.6, 0) * A(0, i * 0.6, 0), CORAZON:Lerp(TABLA2, i * 0.18)) end
			for i = 1, 4 do pon(V(0.4, 0.35, r:NextNumber(2, 4)), C(r:NextNumber(-3, 3), 0.4, r:NextNumber(-3, 3)) * A(r:NextNumber(-0.3, 0.3), i * 1.4, 0), TABLA2) end
		end, n)
	end
	return { capullos = { { -8.6, -3.6 }, { -4.4, -2.4 }, { 3.8, 0.8 } }, telas = { 20, 178, 202 } }
end

-- Desierto: arenisca con cristales y los huesos de una lagartija
function ESTILOS.cristales()
	local HUESO, HUESO2 = hex(0xE4D8BC), hex(0xC8B896)
	local LILA, LILA2, MENTA = hex(0xB58CF0), hex(0xD9C2FA), hex(0x8FE6CF)
	local ARENA, ARENA2 = hex(0xD9B880), hex(0xC9A468)
	local function cristal(color, claro)
		return function(pon, r)
			for i = 1, 5 do
				local a, l = i * 1.26, if i == 1 then 6.5 else r:NextNumber(2.4, 4.6)
				local g = l * 0.24
				local cf = A(0, a, 0) * A(if i == 1 then 0.1 else r:NextNumber(0.35, 0.7), 0, 0)
				pon(V(g, l, g), cf * C(0, l / 2 - 0.4, 0) * A(0, 0.6, 0), color, { brilla = i % 2 == 1, luz = if i == 1 then color else nil, alcance = 28 })
				pon(V(g * 0.6, g * 0.9, g * 0.6), cf * C(0, l, 0) * A(0, 0.6, 0), claro)
			end
		end
	end
	for n, q in { { -9.6, -2.8 }, { -7, -5.6 }, { -8.8, 1.8 }, { 1.4, -6 }, { -4.6, -3.6 } } do enPiso("Cristal", q[1], q[2], cristal(if n % 2 == 0 then MENTA else LILA, LILA2), n) end
	for n, g in { 10, 40, 176, 200, 222 } do
		enPared("Cristal", g, 13, function(pon, r)
			local dibujo = cristal(if n % 2 == 0 then LILA else MENTA, LILA2)
			dibujo(function(tam, cf, color, op) pon(tam * 0.7, A(-math.pi / 2, 0, 0) * (cf.Rotation + cf.Position * 0.7), color, op) end, r)
		end, n)
	end
	-- costillar medio enterrado: se pasa por dentro
	enPiso("Costillar", -6.8, -1.2, function(pon)
		for z = -2, 2 do
			for l = -1, 1, 2 do
				pon(V(0.8, 4.6, 0.8), C(l * 4.3, 1.8, z * 3) * A(0, 0, l * 0.12), HUESO)
				pon(V(0.75, 3.8, 0.75), C(l * 3.5, 5.4, z * 3) * A(0, 0, l * 0.62), HUESO2)
				pon(V(2.2, 0.7, 0.7), C(l * 1.5, 6.9, z * 3) * A(0, 0, l * -0.12), HUESO)
			end
			pon(V(1.3, 1.2, 2.3), C(0, 7.1, z * 3), HUESO2)
		end
	end)
	for n, q in { { -10.2, -0.6 }, { -5.6, -4.8 }, { 3.6, -3.6 }, { -3.2, -5.6 } } do -- arena que se cuela del techo
		enPiso("Arena", q[1], q[2], function(pon) for i = 0, 3 do pon(V(6 - i * 1.6, 0.8, 5.4 - i * 1.4), C(0, 0.15 + i * 0.65, 0) * A(0, i * 0.5 + n, 0), if i % 2 == 0 then ARENA else ARENA2) end end)
		enTecho("Chorrito", q[1], q[2], function(pon) pon(V(0.5, 15, 0.5), C(0, -7.4, 0), ARENA, { alfa = 0.35 }) end)
	end
	return { capullos = { { -8.4, -4 }, { 3.6, 0.6 } }, telas = { 25, 188, 212 } }
end

-- Picnic: lo que se cayó del mantel y quedó enterrado
function ESTILOS.sobras()
	local AZUCAR, AZUCAR2, METAL, METAL2 = hex(0xF1EEE6), hex(0xDCD8CE), hex(0xB9BEC2), hex(0x8E959B)
	local VERDE, ROSA, CREMA = hex(0x6FA552), hex(0xD9718C), hex(0xEFE3C4)
	for n, q in { { -8.4, -2.6 }, { -6, -5.2 }, { -8, 1.6 }, { 1.4, -5.4 } } do -- terrones de azúcar: se trepan
		enPiso("Azucar", q[1], q[2], function(pon, r)
			pon(V(4.4, 4.4, 4.4), C(0, 2, 0) * A(0, 0.3 * n, 0), AZUCAR, { choca = true })
			pon(V(4, 4, 4), C(4.4, 1.7, 1) * A(0, 0.9, 0), AZUCAR2, { choca = true })
			if n % 2 == 1 then pon(V(3.8, 3.8, 3.8), C(1.6, 6, 0.4) * A(0, 1.2, 0), AZUCAR) end
			for i = 1, 5 do pon(V(0.7, 0.7, 0.7), C(r:NextNumber(-4, 5), 0.3, r:NextNumber(-4, 4)) * A(0, i, 0), AZUCAR2) end
		end, n)
	end
	enPiso("Corcholata", -4.6, -3.2, function(pon) -- tapa de refresco boca arriba
		for i = 0, 15 do
			local a = i / 16 * math.pi * 2
			pon(V(1.5, 1.7, 0.6), A(0, a, 0) * C(0, 0.8, 3.6) * A(0.25, 0, 0), if i % 2 == 0 then METAL else METAL2)
		end
		for i = 0, 2 do pon(V(6.6, 0.3, 2.9), C(0, 0.12 + i * 0.03, 0) * A(0, i * math.pi / 3, 0), CREMA) end
	end)
	enPared("Cuchara", 196, 6, function(pon) -- cuchara clavada en la tierra
		for i = 0, 3 do pon(V(1.5, 0.6, 4.2), C(0, 1.5 - i * 1.55, -i * 3.7) * A(-0.4, 0, 0), if i % 2 == 0 then METAL else METAL2) end
		pon(V(4.4, 0.6, 5.4), C(0, -5, -15.4), METAL)
		pon(V(3, 0.5, 3.8), C(0, -4.7, -15.4), METAL2)
	end)
	for n, q in { { -7, -0.4 }, { 3.2, -3.4 } } do -- popotes que atravesaron el techo
		enTecho("Popote", q[1], q[2], function(pon) for i = 0, 6 do pon(V(1.5, 1.5, 1.5), C(0, 0.4 - i * 1.45, 0), if i % 2 == 0 then VERDE else CREMA) end end, n)
	end
	for n, g in { 12, 40, 170, 216 } do -- dulces enterrados que brillan tantito
		enPared("Dulce", g, 6 + n % 2 * 5, function(pon)
			local color = if n % 2 == 0 then ROSA else hex(0x9BD96B)
			pon(V(3.4, 3, 2.4), C(0, 0, -0.4), color, { brilla = true, luz = color, alcance = 26, fuerza = 0.7 })
			for l = -1, 1, 2 do pon(V(1.6, 2.4, 0.5), C(l * 2.4, 0, -0.5) * A(0, 0, l * 0.3), color:Lerp(CREMA, 0.45)) end
		end, n)
	end
	for n = 1, 9 do -- migajas
		local a, d = n * 2.4, 3.6 + n % 4 * 1.3
		enPiso("Migaja", math.cos(a) * d, math.sin(a) * d, function(pon, r) for i = 1, 3 do pon(Vector3.one * r:NextNumber(0.6, 1.5), C(i * 1.5 - 3, 0.35, r:NextNumber(-1, 1)) * A(0, i, 0), if i == 2 then hex(0xC79B62) else hex(0xDDBB84)) end end, n)
	end
	return { capullos = { { -7.4, -4 }, { 3.6, 0.8 } }, telas = { 28, 184, 206 } }
end

function Cuevas.vestir(padre, solidas)
	mapa = Instance.new("Folder")
	mapa.Name, solidos = "Cueva", solidas
	mapa.Parent = padre
	rayo.FilterDescendantsInstances = { solidas, workspace.Terrain }
	local ok = ESTILOS[Config.CUEVA.estilo]()
	for n, q in ok.capullos do enTecho("Capullo", q[1], q[2], capullo, n) end
	for n, g in ok.telas do enPared("Tela", g, 17, tela, n) end
end

return Cuevas
