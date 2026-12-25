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
-- Una obrera inmóvil de cada colonia, parcialmente envuelta en la seda de la pared.
local function presa(pon, lado, t)
	local base = C(0, -5.45 * t, 1.11) * A(0, 0, lado * 0.47)
	local cuerpo = if lado == 1 then hex(0x78352D) else hex(0x423C50)
	local oscuro = hex(0x291F26)
	local function pieza(x, y, z, ancho, alto, fondo, giro, color)
		pon(V(ancho, alto, fondo), base * C(x, y, z) * A(0, 0, giro), color)
	end
	pieza(0, 1.5, 0, 1.48, 1.66, 1.24, 0, oscuro)
	pieza(0, 2.31, 0, 1.04, 0.36, 0.92, 0, oscuro)
	pieza(0, 0.5, 0, 0.46, 0.67, 0.44, 0, cuerpo)
	pieza(0, -0.25, 0, 0.93, 1.22, 0.85, 0, cuerpo)
	pieza(0.1, -1.47, 0, 1.27, 1.3, 1.1, 0.13, cuerpo)
	for s = -1, 1, 2 do
		pieza(0.1 + s * 0.46, -1.51, 0.55, 0.24, 0.27, 0.15, 0, oscuro)
		pieza(0.1 + s * 0.28, -2.19, 0.07, 0.21, 0.45, 0.23, -s * 0.25, oscuro)
		pieza(0.1 + s * 0.85, -2, 0.26, 1.1, 0.11, 0.11, -s * 0.51, oscuro)
		pieza(0.1 + s * 1.48, -2.55, 0.26, 0.12, 0.78, 0.12, s * 0.4, oscuro)
		for j = -1, 1 do
			local y = -0.23 + j * 0.53
			local x = 0.8 + j * 0.12
			pieza(s * x, y, 0.18, 1.05, 0.16, 0.18, s * j * 0.34, oscuro)
			pieza(s * (x + 0.33), y + j * 0.17 - 0.19, 0.23, 0.15, 0.58, 0.15, -s * 0.7, oscuro)
		end
	end
	pieza(0, 1.71, 0, 1.61, 0.46, 1.36, -0.12, SEDA2)
	pieza(0, 0.08, 0, 1.33, 0.43, 1.01, 0.21, SEDA)
	pieza(0, 0.65, 0.72, 3.85, 0.14, 0.11, -0.51, SEDA)
	pieza(0, -0.45, 0.64, 3.48, 0.13, 0.1, 0.34, SEDA2)
	-- Los cabos vuelven hasta la pared detrás de la red.
	for s = -1, 1, 2 do
		pieza(s * 1.64, 0.65 - s * 0.92, -0.23, 0.14, 0.14, 2, 0, SEDA)
		pieza(s * 1.6, -0.45 + s * 0.57, -0.26, 0.13, 0.13, 1.9, 0, SEDA2)
	end
end

-- telaraña de rincón, hecha de tiras
local function tela(pon, r, lado)
	local t = r:NextNumber(0.9, 1.25)
	if lado then presa(pon, lado, t) end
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
	-- ¿se ve desde arriba, aunque sea un canto o un costado? Se tira un rayo del cielo en cada esquina, por dentro y por fuera
	local function asoma(p)
		local t, cielo = p.Size / 2, 30
		for x = -1, 1 do for z = -1, 1 do for _, sale in { -0.3, 0.4 } do
			local toca = workspace:Raycast(p.Position + V(x * (t.X + sale), t.Y + cielo, z * (t.Z + sale)), V(0, -cielo - t.Y * 2, 0), rayo)
			if not toca or toca.Position.Y < p.Position.Y + t.Y + 0.1 then return true end
		end end end
		return false
	end
	for _, p in solidos:GetChildren() do
		if p.Name ~= "B" or p.Position.Y > -6 then continue end
		local x, z = p.Position.X / B, p.Position.Z / B
		local c, gris = Vector2.new((x + z) / math.sqrt(2), (x - z) / math.sqrt(2)), p.Color
		if c.Magnitude > 13.5 or gris.R < gris.B * 1.12 then continue end
		if p.Position.Y > -17 and asoma(p) then continue end -- es el fondo del cauce, no la cueva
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
	local TABLA, TABLA2, TABLA3, CORAZON, CREMA = hex(0x7A5638), hex(0x94693F), hex(0x553A28), hex(0xB58D5E), hex(0xD9CBA0)
	local LUZ, HOYO = hex(0xC6E070), hex(0x24180F)
	local GRADOS = Config.CUEVA.salientes[1][1] -- hacia dónde se alarga el tronco
	local r = Random.new(7)
	-- medidas en studs: x = a lo largo del tronco, q = de lado; s = -1 es el lado repetido
	local largo, ancho = mundo(math.cos(math.rad(GRADOS)), math.sin(math.rad(GRADOS)), 0).Unit, mundo(math.cos(math.rad(GRADOS + 90)), math.sin(math.rad(GRADOS + 90)), 0).Unit
	local function punto(x, q, y) return largo * x + ancho * q + V(0, y, 0) end
	-- vetas: tiras largas que siguen la madera. Avanza mientras la pared vaya derecha; donde hay un hueco (túnel, bajada) se corta
	local function vetas(q, y, hacia, grueso, saca)
		local n, x = r:NextInteger(0, 3), -72 + r:NextNumber(0, 6)
		local function toca(x2)
			local de = punto(x2, q, y)
			local t = workspace:Raycast(de, hacia * 70, rayo)
			local d = if t then (t.Position - de).Magnitude else 0
			if t and t.Instance.Transparency >= 1 then return nil end -- el piso invisible de la bajada no es pared
			if hacia.Y == 0 and x2 > 34 and d > 20 then return nil end -- el pasillo de la bajada se deja limpio
			return if d > 4 then d else nil
		end
		while x < 72 do
			local a, fin, lista = toca(x), nil, {}
			local tope = x + r:NextNumber(22, 44)
			local x2 = x + 4
			while a and x2 <= math.min(tope, 74) do
				local b = toca(x2)
				if not b or math.abs(b - (lista[#lista] or a)) > 5 then break end
				table.insert(lista, b)
				local bien = true
				for i, d in lista do if math.abs(a + (b - a) * i / #lista - d) > 1.7 then bien = false end end
				if not bien then break end
				fin, x2 = b, x2 + 4
			end
			local hasta = x2 - 4
			if fin and hasta - x >= 8 then
				n += 1
				local color = ({ TABLA, TABLA2, TABLA3, TABLA, CORAZON:Lerp(TABLA2, 0.6) })[n % 5 + 1]
				local sale = saca + r:NextNumber(0, 0.5)
				for s = 1, -1, -2 do
					local giro = A(0, if s < 0 then math.pi else 0, 0)
					local p1, p2 = punto(x + 0.2, q, y) + hacia * (a - sale), punto(hasta - 0.2, q, y) + hacia * (fin - sale)
					grupo("Veta", giro * CFrame.lookAt((p1 + p2) / 2, p2), function(pon)
						local l = (p2 - p1).Magnitude
						if hacia.Y == 0 then pon(V(5, grueso, l), C(-2.5, 0, 0), color) else pon(V(grueso, 4, l), C(0, 2, 0), color) end
					end)
				end
			end
			x = math.max(hasta, x + 4)
		end
	end
	for n, y in { -31, -28.4, -25.6, -23, -20, -17.4, -14.6 } do vetas(0, y, ancho, if n % 2 == 0 then 1.5 else 2.3, if n % 2 == 0 then 0.6 else 1.5) end
	for n = 0, 5 do vetas(4 + n * 7, -21, V(0, 1, 0), 2.6 + n % 2 * 1.6, 0.7) end
	-- las dos puntas: el tronco cortado, con sus anillos y el corazón podrido
	for s = 1, -1, -2 do
		local t = workspace:Raycast(punto(0, 0, -23) * V(0, 1, 0), largo * s * 100, rayo)
		if t then
			grupo("Anillos", CFrame.lookAt(t.Position, t.Position - largo * s) * C(0, 0.6, -2.5), function(pon)
				local colores = { TABLA3, CORAZON, TABLA3, CREMA:Lerp(CORAZON, 0.5), TABLA, CORAZON, TABLA3, HOYO }
				for i, color in colores do
					local d = ({ 30, 27.5, 21.5, 19.5, 14, 12, 7.5, 5.5 })[i]
					for g = 0, 3 do pon(V(d, d * 0.414, 5), C(0, 0, 2 - i * 0.3 - g * 0.04) * A(0, 0, g * math.pi / 4), color) end -- cuatro tablas cruzadas hacen un anillo de ocho lados
				end
				for g = 1, 3 do pon(V(0.6, 6, 0.4), A(0, 0, g * 2.1 + 0.3) * C(0, 6, -2.85), HOYO) end -- rajadas
			end)
		end
	end
	-- repisas de hongo que alumbran por debajo
	for n, q in { { 181, 9 }, { 203, 8 }, { 265, 9 }, { 106, 9 }, { 160, 8 } } do
		enPared("Repisa", q[1], q[2], function(pon, az)
			for i = 0, 2 do
				local t = 8 - i * 1.7
				local cf = C(az:NextNumber(-1.6, 1.6), i * 2.7, -1.2)
				pon(V(t, 0.8, t * 0.7 + 3), cf * C(0, 0, 1.5 - t * 0.1), CREMA:Lerp(TABLA2, i * 0.18))
				pon(V(t * 0.62, 0.7, t * 0.7), cf * C(0, 0.12, -t * 0.26), CREMA)
				pon(V(t * 0.8, 0.45, t * 0.66 + 3), cf * C(0, -0.55, 1.5 - t * 0.14), LUZ, { brilla = true, luz = if i == 0 and n ~= 3 and n < 5 then LUZ else nil, alcance = 40, fuerza = 1.1 })
			end
		end, n)
	end
	-- montones de aserrín y astillas
	for n, q in { { -9.4, -1.6 }, { -6.4, 0.6 }, { -7.4, -3.4 }, { 1.2, -5 }, { -2.4, 3.6 } } do
		enPiso("Aserrin", q[1], q[2], function(pon, az)
			for i = 0, 2 do pon(V(8 - i * 2.5, 0.9, 7 - i * 2.2), C(0, 0.2 + i * 0.75, 0) * A(0, i * 0.6, 0), CORAZON:Lerp(CREMA, i * 0.2)) end
			for i = 1, 3 do pon(V(0.6, 0.5, az:NextNumber(3, 5)), C(az:NextNumber(-3.5, 3.5), 0.6, az:NextNumber(-3.5, 3.5)) * A(0, i * 1.4, 0), if i == 2 then TABLA3 else TABLA2) end
		end, n)
	end
	return { capullos = { { -4.4, -2.4 }, { 3.8, 0.8 } }, telas = { 80, 170 } }
end

-- Desierto: arenisca con cristales y los huesos de una lagartija. Es la cueva más ligera: menos de 350 piezas y 6 luces
function ESTILOS.cristales()
	local HUESO, HUESO2, CUENCA = hex(0xE4D8BC), hex(0xC8B896), hex(0x4A3428)
	local LILA, LILA2, LILA3 = hex(0xB48CF0), hex(0x9C76DC), hex(0xDCC8FB)
	local MENTA, MENTA2, MENTA3 = hex(0x7DDCC2), hex(0x5DBCA4), hex(0xC9F5E8)
	local ARENA, ARENA2, ROCA = hex(0xE3C48D), hex(0xCFAA6C), hex(0x9C6C40)
	-- racimo: uno alto en medio y los demás abiertos alrededor, cada vez más chicos. Cada cristal es un prisma con punta en filo
	local function racimo(lila, cuantos, alto, luz)
		local tonos = if lila then { LILA, LILA2, LILA3 } else { MENTA, MENTA2, MENTA3 }
		return function(pon, r)
			for i = 1, cuantos do
				local l = if i == 1 then alto else alto * (0.82 - i * 0.075) * r:NextNumber(0.9, 1.1)
				local g = 0.5 + l * 0.17
				local cf = A(0, i * 2.4, 0) * A(if i == 1 then 0.06 else 0.24 + i * 0.075, 0, 0) * C(0, 0, if i == 1 then 0 else alto * 0.09) * A(0, i * 0.7, 0)
				pon(V(g, l + 1, g), cf * C(0, l / 2 - 0.5, 0), tonos[i % 2 + 1])
				pon(V(g * 0.94, g * 0.68, g * 0.68), cf * C(0, l, 0) * A(math.pi / 4, 0, 0), tonos[3], { brilla = true, luz = if luz and i == 1 then tonos[1] else nil, alcance = 34 })
			end
			pon(V(alto * 0.62, 4.4, alto * 0.54), C(0, -1.45, 0) * A(0, 0.5, 0), ROCA) -- la piedra de donde salen: honda, para que no quede volada en un escalón
		end
	end
	-- { u, v, lila, cristales, alto, luz }
	for n, q in { { -6.7, -4, true, 6, 11, true }, { -6.9, 3, false, 6, 9.5, true }, { 1.8, -6, false, 4, 6.5 }, { -10.2, -3, true, 4, 6.5 }, { -5.3, -3.9, false, 3, 4 } } do
		enPiso("Cristal", q[1], q[2], racimo(q[3], q[4], q[5], q[6]), n)
	end
	-- en la pared crecen de lado. Grados que no se repitan al sumar 180, para que no salgan dos encimados
	for n, q in { { 110, true }, { 14, false, true } } do
		enPared("Cristal", q[1], 11, function(pon, r)
			racimo(q[2], 3, 6.5, q[3])(function(tam, cf, color, op) pon(tam, A(-math.pi / 2, 0, 0) * cf, color, op) end, r)
		end, n)
	end
	-- costillar medio enterrado: una fila de arcos anchos, y se pasa por dentro
	enPiso("Costillar", -7, -1.1, function(pon)
		local function hueso(a, b, z, grosor, color) -- de un punto { x, y } a otro
			local x, y = b[1] - a[1], b[2] - a[2]
			pon(V(grosor, math.sqrt(x * x + y * y) + 0.6, grosor), C((a[1] + b[1]) / 2, (a[2] + b[2]) / 2, z) * A(0, 0, math.atan2(-x, y)), color)
		end
		for n, t in { 0.86, 1, 0.97, 0.8 } do
			local z = n * 4 - 10
			for l = -1, 1, 2 do
				local p = { { l * 7.4 * t, -1 }, { l * 8.8 * t, 5 * t }, { l * 6.4 * t, 10.4 * t }, { l * 0.6, 12.6 * t } }
				hueso(p[1], p[2], z, 0.95, HUESO2)
				hueso(p[2], p[3], z, 1.1, HUESO)
				hueso(p[3], p[4], z, 1.25, HUESO)
			end
			pon(V(1.9, 1.9, 2.6), C(0, 12.7 * t, z), HUESO2) -- vértebra
			pon(V(0.7, 1.8, 1.1), C(0, 12.7 * t + 1.4, z + 0.4) * A(0.4, 0, 0), HUESO)
		end
		-- el cráneo se rodó a un lado de la entrada
		local c = C(-12, 0, -7.5) * A(0, -0.9, 0.08)
		pon(V(5, 4.6, 4.6), c * C(0, 2.1, 0), HUESO)
		pon(V(3.6, 2.2, 4), c * C(0, 1.5, -3.8), HUESO2)
		pon(V(3.2, 0.7, 6.6), c * C(0, 0.1, -2.4), HUESO)
		for l = -1, 1, 2 do pon(V(1.4, 1.3, 1.4), c * C(l * 2, 3.3, -1.8), CUENCA) end
	end)
	-- arena que se cuela por una grieta: el hilo se abre al caer y hace un montoncito
	for n, q in { { -9.6, -1.2 }, { 2.9, -5.2 } } do
		enPiso("Arena", q[1], q[2], function(pon)
			local piso, techo = buscar(q[1], q[2], V(0, -30, 0)), buscar(q[1], q[2], V(0, 30, 0))
			for i = 0, 2 do pon(V(6.4 - i * 2.1, if i == 0 then 3.4 else 0.9, 5.8 - i * 1.9), C(0, if i == 0 then -1.2 else 0.15 + i * 0.7, 0) * A(0, i * 0.5 + n, 0), if i % 2 == 0 then ARENA2 else ARENA) end
			if not (piso and techo) then return end
			local alto = techo.Y - piso.Y
			pon(V(2.6, 0.7, 1.9), C(0, alto - 0.1, 0) * A(0, 0.4, 0), CUENCA) -- la grieta
			for i = 0, 1 do pon(V(0.45 + i * 0.25, alto / 2 + 0.2, 0.45 + i * 0.25), C(0, alto * (3 - i * 2) / 4, 0) * A(0, i * 0.5, 0), ARENA, { alfa = 0.1 + i * 0.2 }) end
			for i = 1, 3 do pon(Vector3.one * (0.4 + i * 0.12), C(math.cos(i * 2.4) * (0.2 + i * 0.1), alto * (1 - i * 0.23), math.sin(i * 2.4) * (0.2 + i * 0.1)) * A(i, i, 0), if i % 2 == 0 then ARENA else ARENA2) end -- granos sueltos
		end)
	end
	return { capullos = { { -8.4, -4 }, { 3.6, 0.6 } }, telas = { 34, 163 } }
end

-- Picnic: lo que se cayó del mantel y quedó enterrado
function ESTILOS.sobras()
	local AZUCAR, AZUCAR2, BRILLO = hex(0xF3F0E9), hex(0xE2DED5), hex(0xFFFFFF)
	local METAL, METAL2, METAL3 = hex(0xC3C8CB), hex(0x969DA2), hex(0xDDE1E2)
	local ROJO, ROJO2, CREMA, CREMA2 = hex(0xA8323C), hex(0x84242E), hex(0xF0E6CC), hex(0xDACDAE)
	local VERDE, ROSA, LIMA = hex(0x5F9E50), hex(0xDB6F92), hex(0x9CCB5C)
	local GALLETA, GALLETA2, CHOCO, PAN = hex(0xC9975A), hex(0xB07F47), hex(0x43291E), hex(0xE0C08A)
	-- dulce envuelto, acostado de lado: cuerpo redondo con rayas y la envoltura torcida en las puntas
	local function dulce(pon, color, op)
		pon(V(5, 3.6, 4.6), C(), color, op)
		pon(V(4.8, 4.6, 3.6), C(), color)
		pon(V(5.8, 3, 3), C(), color:Lerp(CREMA, 0.25))
		for l = -1, 1, 2 do
			local claro = color:Lerp(CREMA, 0.8)
			pon(V(0.8, 3.8, 4.8), C(l * 1.3, 0, 0), claro, { brilla = true, luz = if l == 1 then color:Lerp(CREMA, 0.4) else nil, alcance = 28, fuerza = 0.8 })
			pon(V(0.8, 4.8, 3.8), C(l * 1.3, 0, 0), claro, { brilla = true })
			pon(V(1, 1.3, 1.3), C(l * 3.2, 0, 0), color:Lerp(CREMA, 0.5))
			for i = -1, 1 do pon(V(2.6, 1.5, 0.5), C(l * 3.4, 0, i * 0.12) * A(0, 0, l * i * 0.62) * C(l * 1.4, 0, 0) * A(i * 0.4, 0, 0), if i == 0 then color else color:Lerp(CREMA, 0.55)) end
		end
	end
	-- terrón de azúcar: cubo macizo con granitos que se asoman por el frente y por arriba
	local function terron(pon, t, cf, r, color, tapado)
		pon(V(t, t, t), cf, color, { choca = true })
		for i = -1, 1, 2 do
			pon(V(0.9, 0.9, 0.3), cf * C(i * t * 0.27, r:NextNumber(-0.3, 0.3) * t, -t / 2), BRILLO)
			if not tapado then pon(V(0.9, 0.3, 0.9), cf * C(i * t * 0.25, t / 2, r:NextNumber(-0.3, 0.3) * t), BRILLO) end
		end
	end
	-- lo que se recarga en la pared va primero: los terrones chocan y le estorbarían al rayo
	for n, q in { { 166, 14 }, { 287, 11 } } do
		enPared("Dulce", q[1], q[2], function(pon)
			dulce(function(tam, cf, color, op) pon(tam, C(0, 0, -1) * A(0.2, 0, 0.35) * cf, color, op) end, if n == 1 then LIMA else ROSA)
		end, n)
	end
	-- corcholata parada contra la pared, con una hormiga pintada
	enPiso("Corcholata", -8, 0.3, function(pon)
		local cf = C(0, 5.2, 0.3) * A(0.28, 0, 0.12)
		for i = -3, 3 do pon(V(1.62, 2 * math.sqrt(31 - (i * 1.6) ^ 2), 0.9), cf * C(i * 1.6, 0, 0), ROJO) end
		for i = 1, 18 do pon(V(1.5, 1.1, 2), cf * A(0, 0, i * math.pi / 9) * C(0, 5.7, 0.7) * A(-0.3, 0, 0), if i % 2 == 0 then METAL else ROJO2) end
		for i, t in { 1.9, 1.4, 2.4 } do pon(V(t, t, 0.3), cf * C(0, 4.4 - i * 2.1, -0.5), CREMA) end
		for i = -1, 1 do pon(V(6, 0.5, 0.26), cf * C(0, 0.2 + i * 0.2, -0.46) * A(0, 0, i * 0.5), CREMA) end
	end)
	-- media galleta con chispas
	enPiso("Galleta", -7.2, 2.5, function(pon, r)
		local cf = C(0, 1.6, 0.6) * A(0.35, 0, -0.1)
		for i = -3, 3 do pon(V(1.72, 2 * math.sqrt(33 - (i * 1.7) ^ 2), 1.7 - math.abs(i) * 0.12), cf * C(i * 1.7, 0, 0), if i % 2 == 0 then GALLETA else GALLETA2) end
		for i, p in { { -3, 1.4 }, { -1.4, 3.6 }, { 0.6, 1.6 }, { 2, 4 }, { 3.6, 1.6 }, { -0.9, 0 } } do pon(V(1.1, 1.1, 0.6), cf * C(p[1], p[2], -0.8) * A(0, 0, i), CHOCO) end
	end)
	-- cuchara recargada en la pared: la pala en el piso, todavía con azúcar
	enPiso("Cuchara", -5.8, -2.6, function(pon)
		pon(V(6.8, 0.5, 6.2), C(0, 0.6, 0), METAL2)
		pon(V(4.6, 0.46, 9), C(0, 0.6, 0), METAL2)
		for i = 1, 12 do
			local a = i * math.pi / 6
			pon(V(2.6, 1.3, 0.7), C(math.sin(a) * 3.8, 1.2, math.cos(a) * 4.9) * A(0, math.atan2(math.sin(a) * 4.9, math.cos(a) * 3.8), 0), if i % 2 == 0 then METAL else METAL3)
		end
		for i, a in { 1.5, 1.7, 2.2, 3, 2 } do pon(V(a, 0.9, if i == 5 then 0.9 else 3.8), C(0, 1.4, 4.7) * A(-0.95, 0, 0) * C(0, 0, if i == 5 then 15.1 else i * 3.7 - 2), if i % 2 == 0 then METAL3 else METAL) end
		pon(V(4.2, 0.9, 5.4), C(0, 1.2, -0.2) * A(0, 0.2, 0), AZUCAR2)
		pon(V(2.5, 0.9, 3.2), C(0.2, 2, 0) * A(0, 0.6, 0), AZUCAR)
	end)
	-- popote doblado que baja del techo, y otro recargado en la pared
	local function popote(pon, largo, dobla)
		for i = 1, largo do pon(V(1.7, 1.9, 1.7), C(0, i * 1.9 - 1.5, 0), if i % 2 == 0 then VERDE else CREMA) end
		local alto = largo * 1.9 - 0.5
		for i = 1, 3 do pon(V(2, 0.6, 2), C(i * 0.25, alto + i * 0.65 - 0.3, 0) * A(0, 0, -i * 0.25), if i % 2 == 0 then CREMA else VERDE) end -- el fuelle
		for i = 1, dobla do pon(V(1.7, 1.9, 1.7), C(0.9, alto + 1.7, 0) * A(0, 0, -1) * C(0, i * 1.9 - 0.9, 0), if i % 2 == 0 then VERDE else CREMA) end
		pon(V(1.1, 0.1, 1.1), C(0.9, alto + 1.7, 0) * A(0, 0, -1) * C(0, dobla * 1.9 + 0.08, 0), CHOCO)
	end
	enTecho("Popote", 3, -4.2, function(pon) popote(function(tam, cf, color, op) pon(tam, A(math.pi, 0, 0.1) * cf, color, op) end, 3, 2) end)
	enPiso("Popote", -8.2, -1, function(pon) popote(function(tam, cf, color, op) pon(tam, C(0, -0.8, 0) * A(0.12, 0, -0.35) * cf, color, op) end, 7, 2) end)
	-- la punta del mantel, que se coló por el techo
	enTecho("Mantel", -5.6, 0.2, function(pon)
		for i = 0, 4 do
			for j = 0, 4 - i do -- cuadros de lado, con la esquina hacia abajo y un doblez a la mitad
				pon(V(2.66, 2.66, 0.25), C(0, -7.2, 0) * A(0, if i == j then 0 elseif i > j then 0.3 else -0.3, math.pi / 4) * C(i * 2.6, j * 2.6, (i + j) * 0.03), if (i + j) % 2 == 0 then ROJO else CREMA)
			end
		end
	end)
	-- terrones: el montón del fondo y uno suelto para cubrirse
	enPiso("Azucar", -9, -2.3, function(pon, r)
		terron(pon, 5.2, C(-2.65, -0.8, 0), r, AZUCAR) -- de este lado el piso está un escalón más abajo
		terron(pon, 5.2, C(2.65, 2.3, 0), r, AZUCAR2, true)
		terron(pon, 4.8, C(2.5, 7.25, 0.3) * A(0, 0.3, 0), r, AZUCAR)
	end, 3)
	enPiso("Azucar", -4.1, -3.6, function(pon, r)
		terron(pon, 5, C(0, 2.3, 0) * A(0, 0.4, 0), r, AZUCAR)
		for i = 1, 4 do pon(Vector3.one * 0.8, C(r:NextNumber(3, 4.5) * (if i % 2 == 0 then 1 else -1), 0.3, r:NextNumber(-3, 3)) * A(0, i, 0), AZUCAR2) end
	end, 5)
	enPiso("Dulce", -5.3, 1.8, function(pon) dulce(function(tam, cf, color, op) pon(tam, C(0, 1.9, 0) * A(0, 0.5, 0.08) * cf, color, op) end, ROSA, { choca = true }) end)
	for n, q in { { -3.4, -1.6 }, { -2.6, 3.4 }, { 2.6, -4 } } do -- migajas de pan con su costra
		enPiso("Migaja", q[1], q[2], function(pon, r)
			for i = 1, 3 do
				local t = r:NextNumber(0.9, 1.9)
				pon(V(t * 1.2, t, t), A(0, i * 2.1 + n, 0) * C(0, t * 0.4, r:NextNumber(1.2, 3)), if i == 2 then GALLETA2 else PAN)
			end
		end, n)
	end
	return { capullos = { { -4.2, -3 }, { 3.2, -1.8 } }, telas = { 205, 178 } }
end

-- Tocón: debajo de un tocón enorme que se pudre. El micelio blanco sale de la raíz de en medio, cruza el techo y baja por las paredes,
-- entre galerías de escarabajo. Todo va pegado a las orillas y nada choca. Ligera: menos de 350 piezas (con capullos y telas) y 6 luces
function ESTILOS.micelio()
	local HILO, HILO2, PALIDO, PALIDO2 = hex(0xEFE9D8), hex(0xD6CDB4), hex(0xE6DDBE), hex(0xC9BC94)
	local LUZ, HOYO = hex(0xDDE8A0), hex(0x2B1D14)
	local RAIZ, RAIZ2, RAIZ3 = hex(0x8C7862), hex(0x75624E), hex(0x5C4A3A)
	local LARVA, LARVA2, CABEZA = hex(0xF2EAD0), hex(0xDCCFA8), hex(0x7E4A2C)
	local SERRIN, SERRIN2 = hex(0xD0AE78), hex(0xB8935E)
	-- Una rama de micelio crece sobre una superficie plana { x, y } en studs y "rayar" la lleva a la pared o al techo.
	-- Va recta mientras no se entierre ni quede muy volada; los escalones los cruza de lado. "abre" dice cuántas veces se parte en dos
	local function rama(rayar, x, y, rumbo, largo, grueso, abre, r, color)
		grupo(if color then "Galeria" else "Micelio", C(), function(pon)
			local function crecer(x0, y0, rum, l, g, faltan)
				local puntos, dir, cortada = {}, nil, false
				local curva = r:NextNumber(-0.035, 0.035)
				for i = 0, math.floor(l) do
					local de, hacia = rayar(x0, y0)
					local t = workspace:Raycast(de, hacia, rayo)
					local antes = puntos[#puntos]
					if t and antes and math.abs((t.Position - antes):Dot(hacia.Unit)) > 1 then -- escalón: se busca su filo para doblarse justo ahí
						local a, b, pa, pb = 1, 0, antes, t.Position -- cuánto hay que regresarse hacia el punto anterior
						for _ = 1, 4 do
							local m = (a + b) / 2
							local de2, hacia2 = rayar(x0 - math.cos(rum - curva) * m, y0 - math.sin(rum - curva) * m)
							local t2 = workspace:Raycast(de2, hacia2, rayo)
							if not t2 then break end
							if math.abs((t2.Position - antes):Dot(hacia.Unit)) > 1 then b, pb = m, t2.Position else a, pa = m, t2.Position end
						end
						table.insert(puntos, pa)
						table.insert(puntos, pb)
					end
					if not t or t.Instance.Transparency >= 1 or (antes and (t.Position - antes).Magnitude > 6.6) then
						cortada = true
						break
					end
					table.insert(puntos, t.Position)
					dir = hacia.Unit
					rum += curva
					x0, y0 = x0 + math.cos(rum), y0 + math.sin(rum)
				end
				local a, total = 1, #puntos
				while a < total do
					local b = a + 1
					while b < total and b - a < 12 do
						local bien = true
						for i = a + 1, b do
							local d = (puntos[a]:Lerp(puntos[b + 1], (i - a) / (b + 1 - a)) - puntos[i]):Dot(dir)
							if d > 0.35 or d < -2.6 then bien = false end
						end
						if not bien then break end
						b += 1
					end
					local p, q = puntos[a], puntos[b]
					local ancho = g * (1 - 0.3 * b / total)
					if (q - p).Magnitude > 0.5 then pon(V(ancho, ancho * 0.7, (q - p).Magnitude + ancho * 0.6), CFrame.lookAt((p + q) / 2, q, if math.abs((q - p).Unit:Dot(dir)) > 0.95 then V(dir.Z, dir.X, dir.Y) else -dir), color or (if faltan % 2 == 0 then HILO else HILO2)) end
					a = b
				end
				if cortada then return end -- se topó con un hueco: ahí se acaba
				if faltan > 0 then
					for lado = -1, 1, 2 do crecer(x0, y0, rum + lado * r:NextNumber(0.32, 0.6), l * r:NextNumber(0.6, 0.85), g * 0.66, faltan - 1) end
				end
			end
			crecer(x, y, rumbo, largo, grueso, abre)
		end)
	end
	-- por el techo, desde la raíz: { rumbo en grados, largo, veces que se abre }
	for n, q in { { 168, 24, 2 }, { 218, 17, 1 }, { 262, 15, 1 } } do
		for s = 1, -1, -2 do
			rama(function(x, y) return mundo(x / B * s, y / B * s), V(0, 30, 0) end, math.cos(math.rad(q[1])) * 5, math.sin(math.rad(q[1])) * 5, math.rad(q[1]), q[2], 1.3, q[3], Random.new(n * 7))
		end
	end
	-- abanicos en la pared: { grados, alto, rumbo, largo, veces que se abre }
	local function pared(grados, s)
		return function(x, y)
			local g = math.rad(grados) + x / 58
			return V(0, -33 + y, 0), mundo(math.cos(g) * s, math.sin(g) * s, 0).Unit * 85
		end
	end
	for n, q in { { 184, 1, 1.5, 6, 2 }, { 109, 1, 1.5, 7, 1 } } do
		for s = 1, -1, -2 do rama(pared(q[1], s), 0, q[2], q[3], q[4], 1.2, q[5], Random.new(n * 5)) end
	end
	-- galería de escarabajo: un surco con sus túneles de lado
	for s = 1, -1, -2 do
		local r = Random.new(3)
		rama(pared(203, s), 0, 3, 1.57, 11, 1.7, 0, r, HOYO)
		for i = 0, 2 do
			for l = -1, 1, 2 do rama(pared(203, s), l * 0.6, 5.5 + i * 2.7, 1.57 - l * 1.2, 5 - math.abs(i - 1), 1.1, 0, r, HOYO) end
		end
	end
	-- la raíz del tocón: cortita y arriba de la araña, no estorba el paso
	local techo = buscar(0, 0, V(0, 30, 0))
	if techo then
		grupo("Raiz", C(0, techo.Y, 0) * A(0, 0.5, 0), function(pon)
			for i, q in { { 11, 5, 0, 0, RAIZ2 }, { 8, 4, 0.5, 3.4, RAIZ }, { 5.4, 3.4, 0.2, 6, RAIZ2 }, { 3.2, 2.8, 0.7, 8.2, RAIZ } } do
				pon(V(q[1], q[2], q[1] * 0.88), C(q[3], -q[4], 0) * A(0.05, i * 0.4, 0.05), q[5])
			end
			for i = 0, 4 do -- raíces de lado, que se meten a la tierra
				local cf = A(0, i * math.pi * 0.4 + 0.3, 0)
				pon(V(3.4, 3, 9), cf * C(0, -1.4, -7) * A(0.12, 0, 0.2), if i % 2 == 0 then RAIZ3 else RAIZ)
			end
			for i = 0, 3 do pon(V(0.7, 6.4, 0.5), A(0, i * math.pi / 2 + 0.7, 0) * C(0, -4.6, -3.5) * A(0.42, 0, 0.25), HILO) end
		end)
	end
	-- hongos pálidos que alumbran por debajo: uno grande y uno chico
	for n, q in { { -8.5, 0.4, 8.5 }, { -7.7, 2.2, 6 }, { -5.2, -3.9, 5.5 } } do
		enPiso("Hongos", q[1], q[2], function(pon, r)
			for i = 0, 1 do
				local h = q[3] * (1 - i * 0.48)
				local t = 1.6 + h * 0.52
				local cf = C(math.cos(i * 2.3 + n) * i * 2.7, 0, math.sin(i * 2.3 + n) * i * 2.7) * A(0, i, r:NextNumber(-0.1, 0.1))
				pon(V(0.5 + h * 0.11, h + 1, 0.5 + h * 0.11), cf * C(0, h / 2 - 0.5, 0), PALIDO2)
				pon(V(t * 0.84, 0.4, t * 0.84), cf * C(0, h - 0.1, 0), LUZ, { brilla = true, luz = if i == 0 then LUZ else nil, alcance = 38, fuerza = 1.1 })
				pon(V(t, 0.7, t), cf * C(0, h + 0.4, 0), PALIDO)
				if i == 0 then pon(V(t * 0.62, 0.7, t * 0.62), cf * C(0, h + 1, 0), HILO) end
			end
		end, n)
	end
	-- larvas de escarabajo, gordas y enrolladas en C
	for n, q in { { -6.6, 2.3, 1 }, { -4, -3.4, 0.8 } } do
		enPiso("Larva", q[1], q[2], function(pon)
			local t = q[3]
			for i = 0, 5 do
				local a, g = i * 0.82 + n * 1.9, ({ 1.7, 2.2, 2.5, 2.5, 2.2, 1.6 })[i + 1] * t
				pon(V(g, g * 0.95, 1.75 * t), A(0, -a, 0) * C(2.1 * t, g * 0.45, 0), if i == 0 then CABEZA elseif i % 2 == 0 then LARVA2 else LARVA)
			end
		end, n)
	end
	-- el aserrín que sacaron, amontonado abajo
	for n, q in { { -7, -2.4 }, { -2.2, 4.4 } } do
		enPiso("Aserrin", q[1], q[2], function(pon)
			for i = 0, 2 do pon(V(6.6 - i * 2.1, if i == 0 then 2.4 else 0.9, 6 - i * 1.9), C(0, if i == 0 then -0.7 else 0.1 + i * 0.7, 0) * A(0, i * 0.55 + n, 0), if i % 2 == 0 then SERRIN2 else SERRIN) end
		end, n)
	end
	return { capullos = { { 3.6, -2.2 } }, telas = { 34 } }
end

-- Pantano: una cueva encharcada donde lo único que alumbra es el moho. Luz verde azulada, piedras de río y limo que escurre
function ESTILOS.limo()
	local ROCA, ROCA2, ROCA3 = hex(0x71807A), hex(0x5C6B64), hex(0x8A978B)
	local MUSGO, MUSGO2 = hex(0x4F6B36), hex(0x71893F)
	local MENTA, HUESO, HUESO2, BRILLO = hex(0x7DDCC2), hex(0xDCDCC2), hex(0xB9C0A2), hex(0xC4F2E2)
	local LIMO, LIMO2 = hex(0x86B79A), hex(0x6A9C84)
	local AGUA = hex(0x35574F)
	local RAIZ, RAIZ2 = hex(0x2B2724), hex(0x3B342E)
	-- moho mucilaginoso: dedos pálidos que salen juntos de una mancha y se abren; la yema es más gorda y alumbra
	local function dedos(cuantos, alto, luz)
		return function(pon, r)
			pon(V(alto * 0.8, 1.3, alto * 0.62), C(0, -0.35, 0) * A(0, 0.4, 0), MUSGO:Lerp(LIMO2, 0.4))
			for i = 1, cuantos do
				local l = if i == 1 then alto else alto * (0.86 - i * 0.07) * r:NextNumber(0.92, 1.08)
				local g = 0.75 + l * 0.09
				local cf = A(0, i * 2.4, 0) * C(0, 0, if i == 1 then 0 else alto * 0.2) * A(if i == 1 then 0.05 else 0.24 + i * 0.05, 0, 0)
				pon(V(g, l + 0.6, g), cf * C(0, l / 2 - 0.3, 0), if i % 2 == 0 then HUESO2 else HUESO)
				pon(V(g * 1.3, g * 1.4, g * 1.3), cf * C(0, l + g * 0.4, 0) * A(-0.12, 0.3, 0), if i % 3 == 2 then MENTA else BRILLO, { brilla = true, luz = if luz and i == 1 then MENTA else nil, alcance = 36, fuerza = 1 })
			end
		end
	end
	-- canto rodado: tres cubos cruzados para que se vea redondo, y su gorro de musgo
	local function canto(pon, x, y, z, t, giro, color, musgo, choca)
		local cf = C(x, y, z) * A(giro * 0.3, giro, 0.12 - giro * 0.2)
		pon(V(t * 1.3, t * 0.62, t * 0.82), cf, color, { choca = choca })
		pon(V(t * 0.92, t * 0.68, t * 1.1), cf * C(0, 0.1, 0), color:Lerp(ROCA3, 0.3))
		if t > 5 then pon(V(t * 0.94, t * 0.88, t * 0.8), cf * A(0, 0.1, 0), color:Lerp(ROCA3, 0.6)) end
		if musgo then
			pon(V(t * 0.98, 1.1, t * 0.84), cf * C(t * 0.03, t * 0.42, 0) * A(0, 0.35, 0), musgo)
			if t < 5 then return end
			pon(V(t * 0.34, t * 0.42, 0.8), cf * C(t * 0.12, t * 0.26, -t * 0.42) * A(0, 0.1, 0), musgo:Lerp(MUSGO, 0.5)) -- escurre por el frente
		end
	end
	-- el montón del fondo, con moho creciendo encima, y otro más chico
	enPiso("Cantos", -9.3, -2.3, function(pon, r)
		canto(pon, -5.8, 2.2, 1.2, 6.6, 0.45, ROCA2, MUSGO, true)
		canto(pon, 2.8, 2.5, 1.4, 7.8, -0.35, ROCA, nil, true)
		canto(pon, -1.6, 7, 2.4, 5.8, 0.7, ROCA3, MUSGO2)
		canto(pon, -1.8, 0.6, -3.4, 3.8, 0.9, ROCA3, MUSGO2)
		dedos(5, 6.5, true)(function(tam, cf, color, op) pon(tam, C(3.4, 5.7, 0.8) * cf, color, op) end, r)
	end)
	enPiso("Cantos", -7.8, 1.1, function(pon)
		canto(pon, 0, 1.6, 1, 6, 0.4, ROCA, MUSGO, true)
		canto(pon, 4.4, 0.7, -0.6, 3.6, -0.5, ROCA2, MUSGO2)
	end)
	enPiso("Moho", -6.9, 2.2, dedos(5, 6.5, true))
	enPared("Moho", 298, 13, function(pon, r) -- en la pared sale de lado
		dedos(4, 5, true)(function(tam, cf, color, op) pon(tam, A(-math.pi / 2 + 0.35, 0, 0) * cf, color, op) end, r)
	end)
	-- velo de limo: tiras juntas de distinto largo, y dos hilos con su gota
	for n, q in { { -7.6, -2.9 }, { -5.4, 0.9 }, { 1.4, -4.6 } } do
		enTecho("Velo", q[1], q[2], function(pon, r)
			for i = -2, 1 do
				local l = 8.5 - math.abs(i + 0.8) * 2.4 + r:NextNumber(-0.6, 0.6)
				pon(V(1.5, l, 0.35), C(i * 1.42 + 0.5, 0.3 - l / 2, (i % 2) * 0.4) * A(0, i * 0.12, 0), if i % 2 == 0 then LIMO else LIMO2, { alfa = 0.3 })
			end
			for l = -1, 1, 2 do
				local h = 8.5 + l * 1.6
				pon(V(0.22, h, 0.22), C(l * 1.9 - 0.4, -h / 2, 0.9), LIMO)
				pon(V(0.8, 1.1, 0.8), C(l * 1.9 - 0.4, -h - 0.4, 0.9) * A(0, 0.5, 0), BRILLO, { brilla = true })
			end
		end, n)
	end
	-- raíces negras: bajan del techo dando vueltas y se clavan en el piso
	local function raiz(u, v, u2, v2, grueso, vuelta, giros, partes)
		for s = 1, -1, -2 do
			local techo, piso = buscar(u * s, v * s, V(0, 30, 0)), buscar(u2 * s, v2 * s, V(0, -30, 0))
			if not (techo and piso) then continue end
			local function punto(t)
				local a, d = vuelta + t * giros, math.sin(t * math.pi) * 1.5 + 0.3
				return techo:Lerp(piso, t) + V(math.cos(a) * d * s, 1 - t * 2, math.sin(a) * d * s)
			end
			grupo("Raiz", C(), function(pon)
				for i = 1, partes do
					local a, b = punto((i - 1) / partes), punto(i / partes)
					local g = grueso * (1.2 - math.sin(i / partes * math.pi) * 0.45)
					pon(V(g, g * 0.94, (b - a).Magnitude + g * 0.45), CFrame.lookAt((a + b) / 2, b) * A(0, 0, i * 0.3), if i % 2 == 0 then RAIZ else RAIZ2)
				end
			end)
		end
	end
	raiz(-8, -0.4, -8.6, -0.2, 2.5, 0, 6, 7)
	raiz(-7.4, 0.3, -8, -0.7, 1.4, 2, 4, 5)
	raiz(1.1, -6, 1.1, -6.5, 2.2, 1, 6, 6)
	-- huevos de rana: gelatina con un punto oscuro adentro, amontonados contra la pared
	enPiso("Huevos", 2.6, -5.4, function(pon, r)
		for i, p in { { -3, 1, 0 }, { 0, 1.1, -1 }, { 3, 1, 0.1 }, { -1.5, 3.5, 1 }, { 1.6, 3.6, 0.7 }, { 0.1, 6, 1.4 } } do
			local t, cf = r:NextNumber(2.4, 2.8), C(p[1], p[2], p[3]) * A(r:NextNumber(-0.15, 0.15), i * 0.5, 0)
			pon(V(t, t, t), cf, if i % 2 == 0 then LIMO:Lerp(HUESO, 0.4) else LIMO, { alfa = 0.6 })
			pon(V(1.5, 1.5, 1.5), cf * A(0, 0.4, 0), RAIZ, { luz = if i == 6 then LIMO else nil, alcance = 24, fuerza = 0.8 })
		end
	end)
	-- charquitos: planos, no estorban
	for n, q in { { -5.2, -0.6 }, { 2.2, -3.6 } } do
		enPiso("Charco", q[1], q[2], function(pon)
			pon(V(9, 0.3, 4.4), C(0, -0.03, 0), AGUA)
			pon(V(5.6, 0.3, 7.4), C(0.7, -0.05, 0.3), AGUA)
			pon(V(2.6, 0.06, 0.4), C(-1.6, 0.13, -0.8), BRILLO, { alfa = 0.4 })
		end, n)
	end
	return { capullos = { { -5.6, -3.4 }, { 3.6, 0.6 } }, telas = { 163, 204 } }
end

-- Sabana: la parte de abajo del termitero. Jardines de hongo como panal, que es lo que cultivan las termitas, y galerías en la pared.
-- Todo pegado a las orillas y nada choca. Ligera: menos de 350 piezas (con capullos y telas) y 6 luces
function ESTILOS.termitas()
	local PANAL, PANAL2, PANAL3 = hex(0xC9A874), hex(0xB48F5C), hex(0xDCC294)
	local BLANCO, BLANCO2, LUZ = hex(0xF6F1E2), hex(0xE2D9C0), hex(0xF3E3A8)
	local BARRO, BARRO2, BARRO3, HOYO = hex(0xA06A4E), hex(0x8A5842), hex(0xB88062), hex(0x2A1A15)
	-- jardín: pisos de panal corridos, con hoyitos entre uno y otro y bolitas de hongo que alumbran
	local function jardin(t, luz)
		return function(pon, r)
			for i = 0, 3 do
				local a, y = (7.4 - i * 1.4) * t, (0.5 + i * 1.75) * t
				local cf = C(r:NextNumber(-0.4, 0.4) * t, y, r:NextNumber(-0.3, 0.3) * t) * A(0, i * 0.55, 0)
				pon(V(a, 1.3 * t, a * 0.72), cf, if i % 2 == 0 then PANAL else PANAL2)
				pon(V(a * 0.72, 1.2 * t, a), cf, if i % 2 == 0 then PANAL2 else PANAL)
				pon(V(a * 0.62, 0.7 * t, a * 0.62), cf * C(0, 0.95 * t, 0), HOYO)
			end
			for i = 1, 7 do
				local g, piso = i * 2.4, i % 3
				local d, b = (3.3 - piso * 0.75) * t, r:NextNumber(0.75, 1.15) * t
				pon(V(b, b, b), C(math.cos(g) * d, (1.4 + piso * 1.75) * t, math.sin(g) * d) * A(0, g, 0), if i % 2 == 0 then BLANCO else BLANCO2, if i % 3 == 0 then { brilla = true } else nil)
			end
			pon(V(1.7, 1.5, 1.7) * t, C(0, 7.3 * t, 0) * A(0, 0.5, 0), LUZ, { brilla = true, luz = if luz then LUZ else nil, alcance = 38, fuerza = 1 })
			pon(V(2.7, 0.8, 2.7) * t, C(0, 8.2 * t, 0) * A(0, 0.3, 0), PANAL3)
		end
	end
	-- { u, v, tamaño, luz }
	for n, q in { { -8.7, 0.6, 1.15, true }, { -7.2, -3.6, 0.95, true }, { -6.6, 3.1, 0.8, true }, { 2, -5.7, 0.7 } } do
		enPiso("Jardin", q[1], q[2], jardin(q[3], q[4]), n)
	end
	-- galerías: tubos de barro que suben por la pared, con su boca negra
	for n, q in { { 186, 5 }, { 216, 4 }, { 106, 4 }, { 150, 3 } } do
		enPared("Galeria", q[1], 2, function(pon, r)
			local x = 0
			for i = 0, q[2] do
				local y = i * 2.7
				pon(V(2.6, 3, 2), C(x, y, 0) * A(0, 0, r:NextNumber(-0.2, 0.2)), if i % 2 == 0 then BARRO else BARRO3)
				x += r:NextNumber(-0.9, 0.9)
			end
			local y = (q[2] + 1) * 2.7
			pon(V(4.6, 4.2, 1.8), C(x, y, 0), BARRO2)
			pon(V(2.4, 2.2, 0.5), C(x, y, -0.8), HOYO)
		end, n)
	end
	-- arcos de barro en el techo, como costillas del termitero
	for n, q in { { -4.6, -0.8 }, { -6.8, 1.6 }, { 1.4, -3.8 } } do
		enTecho("Colmillo", q[1], q[2], function(pon) punta(pon, 0, 0, 6 + n, 2.8, -1, { BARRO, BARRO3, BARRO2 }) end, n)
	end
	-- montoncitos de huevos, alargados y pálidos
	for n, q in { { -5.2, -4.4 }, { -3.4, 4.2 } } do
		enPiso("Huevos", q[1], q[2], function(pon, r)
			for i = 1, 8 do
				local g, d = i * 2.4, if i < 6 then 1.6 else 0.6
				pon(V(0.9, 0.85, 1.7), C(math.cos(g) * d, if i < 6 then 0.35 else 1, math.sin(g) * d) * A(0, r:NextNumber(0, 3), 0), if i % 2 == 0 then BLANCO else BLANCO2)
			end
		end, n)
	end
	return { capullos = { { -5.8, -2.2 }, { 3.6, 0.6 } }, telas = { 34, 166 } }
end

function Cuevas.vestir(padre, solidas)
	mapa = Instance.new("Folder")
	mapa.Name, solidos = "Cueva", solidas
	mapa.Parent = padre
	rayo.FilterDescendantsInstances = { solidas, workspace.Terrain }
	local ok = ESTILOS[Config.CUEVA.estilo]()
	for n, q in ok.capullos do enTecho("Capullo", q[1], q[2], capullo, n) end
	local cantidad = 0
	for n, g in ok.telas do
		enPared("Tela", g, 17, function(pon, r)
			cantidad += 1
			tela(pon, r, if cantidad == 1 then 1 elseif cantidad == 2 then -1 else nil)
		end, n)
	end
end

return Cuevas
