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

-- Tres claros: la araña vive entre las raíces de un árbol enorme
function ESTILOS.raices()
	local RAIZ, RAIZ2, RAIZ3 = hex(0x5E4433), hex(0x77573F), hex(0x4B3529)
	local MUSGO, MUSGO2 = hex(0x4F7038), hex(0x7C9A48)
	-- raíces que bajan por las paredes y se meten al piso
	for n, g in { 5, 20, 36, 52, 98, 164, 178, 192, 206, 222 } do
		enPared("Raiz", g, 11, function(pon, r)
			local x = 0
			for i = 0, 5 do
				local a = 2.6 - i * 0.2
				pon(V(a, 3.1, a), C(x, 5.5 - i * 2.7, 0.2 - i * 0.55) * A(0.2, 0, x * 0.05 + r:NextNumber(-0.12, 0.12)), if i % 2 == 0 then RAIZ else RAIZ2)
				x += r:NextNumber(-0.7, 0.7)
			end
			pon(V(0.9, 0.9, 5), C(x, -9.6, -4.6) * A(0.1, 0.4, 0), RAIZ3)
			if n % 2 == 0 then pon(V(2, 0.5, 2), C(0, 6.6, -1.6), MUSGO2) end
		end, n)
	end
	-- raicillas del techo
	for n = 1, 13 do
		local a, d = n * 2.4, 2.2 + n % 5 * 1.3
		enTecho("Raicilla", math.cos(a) * d, math.sin(a) * d * 0.8, function(pon, r)
			for i = 1, 3 do
				local l = r:NextNumber(2.5, 6)
				pon(V(0.6, l, 0.6), C(i * 1.3 - 2.6, -l / 2 + 0.4, r:NextNumber(-1.2, 1.2)) * A(r:NextNumber(-0.2, 0.2), 0, r:NextNumber(-0.2, 0.2)), if i == 2 then RAIZ3 else RAIZ2)
			end
		end, n)
	end
	-- musgo y tréboles que se colaron
	for n, q in { { -8, -2.4 }, { -6.2, -5 }, { -9, 0.5 }, { -4.8, -0.6 }, { 0.8, -4.4 }, { -3.4, -3.4 } } do
		enPiso("Musgo", q[1], q[2], function(pon, r)
			for i = 1, 4 do pon(V(r:NextNumber(2.4, 5), 0.35, r:NextNumber(2.4, 5)), C(r:NextNumber(-2.5, 2.5), 0.05 + i * 0.05, r:NextNumber(-2.5, 2.5)) * A(0, i, 0), if i % 2 == 0 then MUSGO else MUSGO2) end
			for i = 1, 3 do
				local a = i * 2.1 + n
				pon(V(0.3, 2.2, 0.3), C(math.cos(a) * 1.6, 1, math.sin(a) * 1.6), MUSGO)
				pon(V(1.7, 0.3, 1.7), C(math.cos(a) * 1.6, 2.2, math.sin(a) * 1.6) * A(0.15, a, 0), MUSGO2)
			end
		end, n)
	end
	return { capullos = { { -8, -4 }, { -3, -2.6 }, { 3.4, 1.4 } }, telas = { 12, 44, 185, 214 } }
end

-- Río seco: a donde se fue el agua. Una poza en medio y piedra que gotea
function ESTILOS.poza()
	local ROCA, ROCA2, CAL = hex(0x5C6468), hex(0x737B7C), hex(0xA9ADA2)
	local a = Config.CUEVA.poza
	-- el agua, en tiras cruzadas; el nivel queda poquito abajo del piso
	local y = -36.9
	for n = 0, 6 do
		local f = (n + 0.5) / 3.5 - 1
		local largo = 2 * a[1] * math.sqrt(1 - f * f)
		grupo("Poza", C(mundo(0, a[2] * f, y)) * A(0, math.pi / 4, 0), function(pon)
			pon(V(a[2] * 2 / 7 * B, 0.4, largo * B), C(), hex(0x2F6F76):Lerp(hex(0x4F9690), math.abs(f)), { alfa = 0.25 })
		end)
	end
	for n = 1, 12 do
		local g, d = n * 2.4, 0.25 + n % 4 * 0.18
		grupo("Reflejo", C(mundo(math.cos(g) * a[1] * d, math.sin(g) * a[2] * d, y + 0.24)) * A(0, math.pi / 4, 0), function(pon) pon(V(0.6, 0.1, 3 + n % 3 * 2), C(), hex(0xBFE3DA), { alfa = 0.45 }) end)
	end
	for n = 1, 17 do -- techo con picos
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
