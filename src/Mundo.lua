--!native
-- El mapa. Se calcula en una cuadrícula de celdas y se dibuja de dos formas:
-- según Config.TERRENO: cubos de tres tamaños ("mixto"), terreno suave o cubos parejos.
local Config = require(game.ReplicatedStorage.Config)
local Piezas = require(game.ServerScriptService.Piezas)
local B, W, ALTO = Config.BLOQUE, Config.ANCHO, Config.ALTO
local CAPAS = ALTO + Config.PROFUNDO
local AIRE, PASTO, TIERRA, HONDA, PIEDRA, REAL, MADRE = 0, 1, 2, 3, 4, 5, 6

local Mundo = {}
local tipos = buffer.create(W * W * CAPAS)
local original
local piezas, golpes, cambiadas = {}, {}, {}
local carpeta

-- capa: 1 = superficie, 0 y negativas = aire de arriba
local function indice(i, k, capa)
	local c = capa + ALTO - 1
	if i < 0 or k < 0 or i >= W or k >= W or c < 0 or c >= CAPAS then return nil end
	return i + k * W + c * W * W
end
local function celda(idx) return idx % W, idx // W % W, idx // (W * W) - ALTO + 1 end
local function centro(idx)
	local i, k, capa = celda(idx)
	return Vector3.new((i - W / 2 + 0.5) * B, (0.5 - capa) * B, (k - W / 2 + 0.5) * B)
end

function Mundo.indiceDe(pos)
	return indice(math.floor(pos.X / B + W / 2), math.floor(pos.Z / B + W / 2), math.floor(-pos.Y / B) + 1)
end
Mundo.centro = centro
function Mundo.tipo(idx) return buffer.readu8(tipos, idx) end

local DIRS = { { 1, 0, 0 }, { -1, 0, 0 }, { 0, 1, 0 }, { 0, -1, 0 }, { 0, 0, 1 }, { 0, 0, -1 } }
local function vecinos(idx, f)
	local i, k, capa = celda(idx)
	for _, d in DIRS do
		local v = indice(i + d[1], k + d[2], capa + d[3])
		if v then f(v) end
	end
end

local function visible(idx)
	local si = false
	vecinos(idx, function(v) if buffer.readu8(tipos, v) == AIRE then si = true end end)
	return si
end

local function refrescar(idx)
	if Config.TERRENO ~= "parejo" then return end
	local t = buffer.readu8(tipos, idx)
	local p = piezas[idx]
	if t == AIRE or not visible(idx) then
		if p then p:Destroy() piezas[idx] = nil end
		return
	end
	if not p then
		p = Instance.new("Part")
		p.Name = "B"
		p.Anchored = true
		p.Size = Vector3.one * B
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.CanTouch = false
		p.Position = centro(idx)
	end
	-- cada cubo varía un poquito de tono, para que se lea la cuadrícula
	local tono = 0.9 + (idx * 7919 % 97) / 97 * 0.14
	local c = Config.TIPOS[t].color
	p.Color = Color3.new(math.min(1, c.R * tono), math.min(1, c.G * tono), math.min(1, c.B * tono))
	p.Material = Enum.Material.SmoothPlastic
	if not piezas[idx] then
		piezas[idx] = p
		p.Parent = carpeta
	end
end

-- suelo de la superficie, en capas sobre y = 0. Es igual para las dos colonias (girado 180 grados)
local function suave(x, a, b)
	local t = math.clamp((x - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end
local function ruidoJusto(i, k, f, s)
	return math.noise(i * f, k * f, s) + math.noise((W - 1 - i) * f, (W - 1 - k) * f, s)
end
local function altura(i, k)
	local h = math.clamp(0.4 + ruidoJusto(i, k, 0.085, 3.3) * 2.2, 0, 3)
	-- la cresta separa los dos nidos: se cruza por el centro, por sus túneles o por los troncos
	local m = (W - 1) / 2
	local u, v = (i + k - 2 * m) / math.sqrt(2), math.abs(i - k) / math.sqrt(2)
	local cresta = (5.6 + ruidoJusto(i, k, 0.16, 8.1) * 1.3) * math.exp(-(u / 5.2) ^ 2) * suave(v, 6.5, 12) * (1 - suave(v, 25, 29))
	h = math.max(h, cresta)
	for _, p in Config.PLANOS do
		for c = 1, 2 do
			local pi, pk = if c == 1 then p[1] else W - 1 - p[1], if c == 1 then p[2] else W - 1 - p[2]
			h *= suave(math.sqrt((i - pi) ^ 2 + (k - pk) ^ 2), p[3], p[3] + 5)
		end
	end
	return h
end

local densidad = buffer.create(W * W * CAPAS) -- 0 = aire, 255 = lleno. Le da la forma al terreno suave
local alturas = {}

local function generar()
	local rng = Random.new(11)
	-- ruido suave: hace irregulares las orillas, como tierra excavada
	local function ruido(i, k, capa) return math.noise(i * 0.43, k * 0.43, capa * 0.43 + 5) end
	for k = 0, W - 1 do
		for i = 0, W - 1 do
			local h = altura(i, k)
			-- montículo de tierra sacada, más alto cerca del hoyo
			local monte = 0
			for c = 1, 2 do
				local ii, kk = if c == 1 then i else W - 1 - i, if c == 1 then k else W - 1 - k
				local d = math.sqrt((ii - 15) ^ 2 + (kk - 14.5) ^ 2) + ruido(ii, kk, 0) * 2.4
				monte = math.max(monte, math.clamp((6.4 - d) * 0.8, 0, 2.4))
			end
			h = math.max(h, monte)
			alturas[i + k * W] = h
			for capa = 1 - ALTO, Config.PROFUNDO do
				local idx = indice(i, k, capa)
				local lleno = math.clamp(h + capa, 0, 1)
				local t = AIRE
				if lleno >= 0.5 then
					local arriba = h + capa - 1 < 0.5
					t = if arriba then (if monte > 0.4 then TIERRA else PASTO) elseif capa <= 4 then TIERRA else HONDA
					if capa == Config.PROFUNDO then t = MADRE
					elseif capa > 1 and rng:NextNumber() < capa * 0.008 then t = PIEDRA end
				end
				buffer.writeu8(tipos, idx, t)
				buffer.writeu8(densidad, idx, math.round(lleno * 255))
			end
		end
	end
	local function lugar(c, i, k, capa)
		if c == 2 then i, k = W - 1 - i, W - 1 - k end
		return indice(i, k, capa)
	end
	local function llenar(idx, t)
		buffer.writeu8(tipos, idx, t)
		buffer.writeu8(densidad, idx, 255)
	end
	-- resto = cuánto de la celda queda lleno (menos de la mitad cuenta como aire)
	local function vaciar(idx, resto)
		if not idx or resto >= 1 then return end
		buffer.writeu8(densidad, idx, math.min(buffer.readu8(densidad, idx), math.round(math.max(0, resto) * 255)))
		if resto <= 0.5 then buffer.writeu8(tipos, idx, AIRE) end
	end
	-- menor que 0.5 = dentro de la cámara
	local function pared(cam, i, k, capa, extra)
		if capa > math.floor(cam.capa + 1.4) + extra then return 1 end
		local x, z, y = (i - cam.i) / (cam.ri + extra), (k - cam.k) / (cam.rk + extra), (capa - cam.capa) / (cam.rc + extra)
		local d = math.sqrt(math.max(0, x * x + y * y + z * z + ruido(i, k, capa) * 0.45))
		return (d - 1) * cam.rc + 0.5
	end
	for c = 1, 2 do
		-- cáscara dura alrededor de la reina
		local reina, nacimiento = Config.CAMARAS.reina, Config.CAMARAS.nacimiento
		for i = 5, 21 do for k = 13, 30 do for capa = 6, Config.PROFUNDO - 1 do
			if pared(reina, i, k, capa, 1.2) < 0.5 or pared(nacimiento, i, k, capa, 1.2) < 0.5 then llenar(lugar(c, i, k, capa), REAL) end
		end end end
		-- cámaras
		for _, cam in Config.CAMARAS do
			for i = math.floor(cam.i - cam.ri) - 2, math.ceil(cam.i + cam.ri) + 2 do
				for k = math.floor(cam.k - cam.rk) - 2, math.ceil(cam.k + cam.rk) + 2 do
					for capa = 2, Config.PROFUNDO - 1 do vaciar(lugar(c, i, k, capa), pared(cam, i, k, capa, 0)) end
				end
			end
		end
		-- túneles curvos: una "brocha" redonda que sigue cada camino
		for _, t in Config.TUNELES do
			for n = 1, if t.trasera and not Config.ENTRADA_TRASERA then 0 else #t - 1 do
				local a, b = Vector3.new(t[n][1], t[n][3], t[n][2]), Vector3.new(t[n + 1][1], t[n + 1][3], t[n + 1][2])
				local pasos = math.ceil((b - a).Magnitude * 3)
				for s = 0, pasos do
					local p = a:Lerp(b, s / pasos)
					for i = math.floor(p.X) - 3, math.floor(p.X) + 4 do
						for k = math.floor(p.Z) - 3, math.floor(p.Z) + 4 do
							for capa = math.max(1 - ALTO, math.floor(p.Y) - 3), math.min(t.piso or Config.PROFUNDO - 1, math.floor(p.Y) + 4) do
								local r = (t.radio or Config.RADIO_TUNEL) + math.max(0, ruido(i, k, capa)) * 0.5
								vaciar(lugar(c, i, k, capa), math.max((Vector3.new(i, capa, k) - p).Magnitude - r, capa - p.Y - 1.3) + 0.5) -- piso parejo
							end
						end
					end
				end
			end
		end
		-- los túneles muerden el piso de la reina: se rellena para que quede parejo
		for i = 4, 22 do for k = 13, 29 do
			local idx = lugar(c, i, k, Config.PROFUNDO - 1)
			if buffer.readu8(densidad, idx) < 255 then llenar(idx, REAL) end
		end end
	end
end

---------------------------------------------------------------- terreno suave
local FUERA = 12 -- cubos de paisaje alrededor del mapa, para que no se vea el vacío
local MATERIAL = {
	[PASTO] = Enum.Material.Grass, [TIERRA] = Enum.Material.Ground, [HONDA] = Enum.Material.Mud,
	[PIEDRA] = Enum.Material.Rock, [REAL] = Enum.Material.Sandstone, [MADRE] = Enum.Material.Basalt,
}

local function tipoEn(i, k, capa)
	if i < 0 or k < 0 or i >= W or k >= W then return if capa > 1 then TIERRA else PASTO end
	i, k, capa = math.clamp(i, 0, W - 1), math.clamp(k, 0, W - 1), math.clamp(capa, 1 - ALTO, Config.PROFUNDO)
	for _, d in { { 0, 0, 0 }, { 0, 0, 1 }, { 0, 0, -1 }, { 1, 0, 0 }, { -1, 0, 0 }, { 0, 1, 0 }, { 0, -1, 0 } } do
		local idx = indice(i + d[1], k + d[2], capa + d[3])
		local t = if idx then buffer.readu8(tipos, idx) else AIRE
		if t ~= AIRE then return t end
	end
	return TIERRA
end

-- qué tan lleno está cualquier punto del mundo (0 a 1), mezclando cada celda con sus vecinas
local function campo()
	local N = W + 2 * FUERA
	local total = CAPAS + 2 -- una capa de aire arriba y una llena abajo
	local lleno = buffer.create(N * N * total)
	for k = 0, N - 1 do
		for i = 0, N - 1 do
			local ii, kk = math.clamp(i - FUERA, 0, W - 1), math.clamp(k - FUERA, 0, W - 1)
			local lejos = math.max(math.abs(i - FUERA - ii), math.abs(k - FUERA - kk))
			local h = math.max(0, alturas[ii + kk * W]) + 6.5 * suave(lejos, 0, FUERA - 1) + math.noise(i * 0.13, k * 0.13, 1.7) * math.min(lejos, 5) * 0.7
			for c = 0, total - 1 do
				local v
				if c == 0 then v = 0
				elseif c == total - 1 then v = 255
				elseif lejos == 0 then v = buffer.readu8(densidad, ii + kk * W + (c - 1) * W * W)
				else v = math.round(math.clamp(h + c - ALTO, 0, 1) * 255) end
				buffer.writeu8(lleno, i + k * N + c * N * N, v)
			end
		end
	end
	local leer = buffer.readu8
	-- celda y peso para una coordenada en unidades de celda
	local function partir(x, maximo)
		local a = math.clamp(math.floor(x), 0, maximo - 2)
		return a, math.clamp(x - a, 0, 1)
	end
	return function(x, y, z)
		local ia, wi = partir(x / B + N / 2 - 0.5, N)
		local ka, wk = partir(z / B + N / 2 - 0.5, N)
		local ca, wc = partir(0.5 - y / B + ALTO, total)
		local p = ia + ka * N + ca * N * N
		local q = p + N * N
		local arriba = (leer(lleno, p) * (1 - wi) + leer(lleno, p + 1) * wi) * (1 - wk) + (leer(lleno, p + N) * (1 - wi) + leer(lleno, p + N + 1) * wi) * wk
		local abajo = (leer(lleno, q) * (1 - wi) + leer(lleno, q + 1) * wi) * (1 - wk) + (leer(lleno, q + N) * (1 - wi) + leer(lleno, q + N + 1) * wi) * wk
		return (arriba * (1 - wc) + abajo * wc) / 255
	end
end

local function tipoDe(x, y, z)
	return tipoEn(math.floor(x / B + W / 2), math.floor(z / B + W / 2), math.floor(-y / B) + 1)
end

local function esculpir()
	local terreno, muestra, V = workspace.Terrain, campo(), 4
	for t, m in MATERIAL do terreno:SetMaterialColor(m, Config.TIPOS[t].color) end
	local medio = (W + 2 * FUERA) * B // V // 2 -- cubitos de terreno desde el centro a la orilla
	local yMin, yMax = -math.ceil(Config.PROFUNDO * B / V), math.floor(ALTO * B / V)
	for x0 = -medio, medio - 1, 8 do
		local mats, ocup = {}, {}
		for x = x0, math.min(x0 + 7, medio - 1) do
			local mx, ox = {}, {}
			for y = yMin, yMax - 1 do
				local my, oy = {}, {}
				for z = -medio, medio - 1 do
					local px, py, pz = (x + 0.5) * V, (y + 0.5) * V, (z + 0.5) * V
					local o = math.clamp(0.5 + (muestra(px, py, pz) - 0.5) * 1.5, 0, 1)
					table.insert(oy, if o > 0.02 then o else 0)
					table.insert(my, if o > 0.02 then MATERIAL[tipoDe(px, py, pz)] else Enum.Material.Air)
				end
				table.insert(mx, my)
				table.insert(ox, oy)
			end
			table.insert(mats, mx)
			table.insert(ocup, ox)
		end
		terreno:WriteVoxels(Region3.new(Vector3.new(x0, yMin, -medio) * V, Vector3.new(x0 + #mats, yMax, medio) * V), V, mats, ocup)
		task.wait()
	end
end

---------------------------------------------------------------- cubos de tres tamaños
-- Grandes de 6 studs donde todo está lleno, medianos de 3 en las orillas y escalones de 1.5
-- sobre el piso, para que las subidas se caminen. Solo se crean los que se ven.
local function apilar()
	local muestra, L = campo(), B / 2
	local n, pisos, medio = W * 2, CAPAS * 2, W * B / 2
	local fino = buffer.create(n * n * pisos) -- 0 = aire, 1 = lleno, 2 = escalón
	local function donde(i, k, c) return i + k * n + c * n * n end
	for c = 0, pisos - 1 do
		local y = ALTO * B - (c + 0.5) * L
		for k = 0, n - 1 do
			for i = 0, n - 1 do
				if muestra((i + 0.5) * L - medio, y, (k + 0.5) * L - medio) >= 0.5 then buffer.writeu8(fino, donde(i, k, c), 1) end
			end
		end
	end
	for c = 0, pisos - 2 do
		local y = ALTO * B - (c + 1) * L + L * 0.25
		for k = 0, n - 1 do
			for i = 0, n - 1 do
				if buffer.readu8(fino, donde(i, k, c)) == 0 and buffer.readu8(fino, donde(i, k, c + 1)) == 1
					and muestra((i + 0.5) * L - medio, y, (k + 0.5) * L - medio) >= 0.5 then
					buffer.writeu8(fino, donde(i, k, c), 2)
				end
			end
		end
	end
	local function ver(i, k, c)
		if c < 0 then return 0 end
		if c >= pisos then return 1 end
		if i < 0 or k < 0 or i >= n or k >= n then return if c < ALTO * 2 + 2 then 0 else 1 end
		return buffer.readu8(fino, donde(i, k, c))
	end
	-- true si algún lado del bloque (a = ancho, h = alto, en medios cubos) toca aire
	local function seVe(i, k, c, a, h)
		for x = 0, a - 1 do
			for z = 0, a - 1 do
				if ver(i + x, k + z, c - 1) == 0 or ver(i + x, k + z, c + h) == 0 then return true end
			end
			for y = 0, h - 1 do
				if ver(i + x, k - 1, c + y) ~= 1 or ver(i + x, k + a, c + y) ~= 1 or ver(i - 1, k + x, c + y) ~= 1 or ver(i + a, k + x, c + y) ~= 1 then return true end
			end
		end
		return false
	end
	local cuenta, piezas = 0, {}
	local function bloque(centroB, tam, tipo) table.insert(piezas, { c = centroB, t = tam, tipo = tipo }) end
	-- une vecinos iguales en un solo bloque más largo: misma forma con muchas menos piezas
	local function unir(eje, otro)
		local filas, orden = {}, {}
		for _, p in piezas do
			local clave = table.concat({ p.c.Y, p.t.Y, p.c[otro], p.t[otro], p.tipo }, "|")
			if not filas[clave] then
				filas[clave] = {}
				table.insert(orden, clave)
			end
			table.insert(filas[clave], p)
		end
		local nuevas = {}
		for _, clave in orden do
			local fila = filas[clave]
			table.sort(fila, function(a, b) return a.c[eje] < b.c[eje] end)
			local ultimo
			for _, p in fila do
				local largo = ultimo and ultimo.t[eje] + p.t[eje]
				if ultimo and largo <= B * 2 and math.abs(p.c[eje] - ultimo.c[eje] - largo / 2) < 0.01 then
					local v = if eje == "X" then Vector3.xAxis else Vector3.zAxis
					ultimo.c += v * (p.t[eje] / 2)
					ultimo.t += v * p.t[eje]
				else
					ultimo = p
					table.insert(nuevas, p)
				end
			end
		end
		piezas = nuevas
	end
	local function dibujar(centroB, tam, tipo)
		local p = Instance.new("Part")
		p.Name = "B"
		p.Anchored, p.CanTouch = true, false
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.Material = Enum.Material.SmoothPlastic
		p.Size, p.Position = tam, centroB
		local tono = 0.92 + (math.floor(centroB.X * 7.3 + centroB.Y * 13.7 + centroB.Z * 29.1) % 97) / 97 * 0.12
		local col = Config.TIPOS[tipo].color
		p.Color = Color3.new(math.min(1, col.R * tono), math.min(1, col.G * tono), math.min(1, col.B * tono))
		p.Parent = carpeta
		cuenta += 1
		if cuenta % 1000 == 0 then task.wait() end
	end
	local function poner(i, k, c, a, h)
		local pos = Vector3.new((i + a / 2) * L - medio, ALTO * B - (c + h / 2) * L, (k + a / 2) * L - medio)
		bloque(pos, Vector3.new(a, h, a) * L, tipoDe(pos.X, pos.Y, pos.Z))
	end
	local function escalon(i, k, c, a)
		local pos = Vector3.new((i + a / 2) * L - medio, ALTO * B - (c + 0.75) * L, (k + a / 2) * L - medio)
		bloque(pos, Vector3.new(a, 0.5, a) * L, tipoDe(pos.X, pos.Y - L, pos.Z))
	end
	for c = 0, pisos - 1, 2 do
		for k = 0, n - 1, 2 do
			for i = 0, n - 1, 2 do
				local llenos, gradas = { 0, 0 }, { 0, 0 }
				for h = 0, 1 do
					for x = 0, 1 do
						for z = 0, 1 do
							local v = ver(i + x, k + z, c + h)
							if v == 1 then llenos[h + 1] += 1 elseif v == 2 then gradas[h + 1] += 1 end
						end
					end
				end
				if llenos[1] + llenos[2] == 8 then
					if seVe(i, k, c, 2, 2) then poner(i, k, c, 2, 2) end
				else
					for h = 0, 1 do
						if llenos[h + 1] == 4 then
							if seVe(i, k, c + h, 2, 1) then poner(i, k, c + h, 2, 1) end
						elseif gradas[h + 1] == 4 then
							escalon(i, k, c + h, 2)
						elseif llenos[h + 1] + gradas[h + 1] > 0 then
							for x = 0, 1 do
								for z = 0, 1 do
									local v = ver(i + x, k + z, c + h)
									if v == 1 and seVe(i + x, k + z, c + h, 1, 1) then poner(i + x, k + z, c + h, 1, 1)
									elseif v == 2 then escalon(i + x, k + z, c + h, 1) end
								end
							end
						end
					end
				end
			end
		end
	end
	unir("X", "Z")
	unir("Z", "X")
	-- lomas de fondo, afuera del mapa, con bloques enormes
	local G = 4
	for k = -FUERA, W + FUERA - 1, G do
		for i = -FUERA, W + FUERA - 1, G do
			if i < 0 or k < 0 or i >= W or k >= W then
				local x, z = (i + G / 2) * B - medio, (k + G / 2) * B - medio
				local y = 0
				while y < ALTO * B - L and muestra(x, y + L / 2, z) >= 0.5 do y += L end
				bloque(Vector3.new(x, y - 24, z), Vector3.new(G * B, 48, G * B), PASTO)
			end
		end
	end
	for _, p in piezas do dibujar(p.c, p.t, p.tipo) end
	return cuenta
end
---------------------------------------------------------------- adornos
local rayoPiso = RaycastParams.new()
rayoPiso.FilterType = Enum.RaycastFilterType.Include

-- punto del piso bajo (i, k) buscando hacia abajo desde "capa"
function Mundo.piso(colonia, i, k, capa)
	local p = Config.punto(colonia, i, k, capa) + Vector3.new(0, B / 2, 0)
	local toque = workspace:Raycast(p, Vector3.new(0, -80, 0), rayoPiso)
	if toque then return toque.Position end
	local idx = Mundo.indiceDe(p)
	while idx and buffer.readu8(tipos, idx) == AIRE do
		p -= Vector3.new(0, B, 0)
		idx = Mundo.indiceDe(p)
	end
	return Vector3.new(p.X, p.Y + B / 2, p.Z)
end

local function parte(padre, props)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Material = Enum.Material.SmoothPlastic
	for x, v in props do p[x] = v end
	p.Parent = padre
	return p
end

-- pone una pieza de modelos/ en los dos lados del mapa
local function colocar(nombre, i, k, giro, hundir, material, padre)
	local molde = Piezas[nombre]
	for c = 1, 2 do
		local base = CFrame.new(Mundo.piso(c, i, k, 1 - ALTO) - Vector3.new(0, hundir, 0)) * CFrame.Angles(0, giro + (if c == 2 then math.pi else 0), 0)
		local grupo = Instance.new("Model")
		grupo.Name = nombre
		for _, d in molde do
			if typeof(d) == "table" then
				parte(grupo, { Size = d[1], CFrame = base * d[2], Color = Color3.fromHex(string.format("%06X", d[3])), Material = material, CanCollide = molde.solido, CanQuery = molde.solido })
			end
		end
		grupo.Parent = padre
	end
end

local function plantas(padre)
	local rng = Random.new(29)
	local function color(a, b) return a:Lerp(b, rng:NextNumber()) end
	-- lugar libre de la superficie; devuelve los dos puntos espejo
	local function lugar(lejosNido)
		while true do
			local i, k = rng:NextNumber(1, W - 2), rng:NextNumber(1, W - 2)
			local a, b = Mundo.piso(1, i, k, 1 - ALTO), Mundo.piso(2, i, k, 1 - ALTO)
			local libre = Vector3.new(a.X, 0, a.Z).Magnitude > 30
			for c = 1, 2 do
				if ((a - Config.punto(c, 53.4, 9.6, 0)) * Vector3.new(1, 0, 1)).Magnitude < 36 then libre = false end -- los troncos
				if ((a - Config.punto(c, 15, 15, 0)) * Vector3.new(1, 0, 1)).Magnitude < lejosNido then libre = false end
			end
			if libre and a.Y > -4 and b.Y > -4 then return { CFrame.new(a), CFrame.new(b) * CFrame.Angles(0, math.pi, 0) } end
		end
	end
	local function giro() return CFrame.Angles(0, rng:NextNumber(0, 2 * math.pi), 0) end
	for _ = 1, 9 do -- flores altas como árboles
		local alto, g = rng:NextNumber(15, 26), giro() * CFrame.Angles(rng:NextNumber(-0.12, 0.12), 0, 0)
		local petalo = ({ Color3.fromRGB(245, 240, 235), Color3.fromRGB(235, 130, 160), Color3.fromRGB(170, 130, 225), Color3.fromRGB(250, 205, 80) })[rng:NextInteger(1, 4)]
		for _, l in lugar(50) do
			local o = l * g
			local verde = Color3.fromRGB(85, 140, 60)
			parte(padre, { Name = "Tallo", Size = Vector3.new(1.1, alto, 1.1), CFrame = o * CFrame.new(0, alto / 2 - 0.5, 0), Color = verde })
			for lado = -1, 1, 2 do
				parte(padre, { Name = "Hoja", Size = Vector3.new(6, 0.4, 2.6), CFrame = o * CFrame.new(2.8 * lado, alto * 0.3, 0) * CFrame.Angles(0, 0, 0.5 * lado), Color = verde })
			end
			for n = 1, 5 do
				parte(padre, { Name = "Petalo", Size = Vector3.new(2.8, 0.6, 4.4), CFrame = o * CFrame.new(0, alto, 0) * CFrame.Angles(0, n * math.pi * 0.4, 0) * CFrame.new(0, 0, -3) * CFrame.Angles(0.25, 0, 0), Color = petalo })
			end
			parte(padre, { Name = "Centro", Size = Vector3.new(3, 1.4, 3), CFrame = o * CFrame.new(0, alto + 0.2, 0), Color = if petalo.G > 0.75 and petalo.B < 0.5 then Color3.fromRGB(120, 75, 35) else Color3.fromRGB(245, 190, 60) })
		end
	end
	for _ = 1, 55 do -- matitas
		local tono = color(Color3.fromRGB(85, 140, 50), Color3.fromRGB(140, 180, 75))
		local hojas = {}
		for n = 1, 3 do hojas[n] = { rng:NextNumber(3.5, 8), CFrame.Angles(0, n * 2.1 + rng:NextNumber(), 0) * CFrame.Angles(rng:NextNumber(0.1, 0.4), 0, 0) } end
		for _, l in lugar(38) do
			for _, h in hojas do parte(padre, { Name = "Mata", Size = Vector3.new(1, h[1], 0.4), CFrame = l * h[2] * CFrame.new(0, h[1] / 2 - 0.4, 0), Color = tono, CastShadow = false }) end
		end
	end
end

local function adornos(padre)
	for c, col in Config.COLONIAS do
		local function hongo(i, k, capa, brillo)
			local pos = Mundo.piso(c, i, k, capa)
			parte(padre, { Name = "Tallo", Size = Vector3.new(0.8, 2.4, 0.8), Position = pos + Vector3.new(0, 1, 0), Color = Color3.fromRGB(225, 215, 190) })
			local copa = parte(padre, { Name = "Copa", Size = Vector3.new(2.4, 1.2, 2.4), Position = pos + Vector3.new(0, 2.6, 0), Color = brillo:Lerp(Color3.new(), 0.3), Material = Enum.Material.Neon, CastShadow = false })
			local luz = Instance.new("PointLight")
			luz.Color = brillo:Lerp(Color3.new(1, 0.93, 0.82), 0.8)
			luz.Range, luz.Brightness = 40, 1.1
			luz.Parent = copa
		end
		for _, h in { { 10, 5, 6 }, { 16, 5, 6 }, { 14, 8, 6 }, { 4, 8, 7 }, { 6, 10, 7 }, { 22, 6, 6 }, { 24, 8, 6 }, { 9, 19, 10 }, { 17, 19, 10 }, { 11, 23, 10 }, { 15, 23, 10 }, { 13, 12, 4 }, { 9, 12, 8 } } do
			hongo(h[1], h[2], h[3], col.brillo)
		end
		for _, h in Config.LUCES_NEUTRALES do hongo(h[1], h[2], h[3], Color3.fromRGB(120, 235, 190)) end
		for i = 3, 6 do for k = 8, 10 do
			parte(padre, { Name = "Huevo", Size = Vector3.new(1.4, 1.4, 2.4), Position = Mundo.piso(c, i, k, 7) + Vector3.new(0, 0.7, 0), Color = Color3.fromRGB(240, 232, 210) })
			parte(padre, { Name = "Reserva", Size = Vector3.one * 2, Position = Mundo.piso(c, i + 18, k - 2, 6) + Vector3.new(0, 1, 0), Color = Color3.fromRGB(120, 180, 60) })
		end end
		local s = Instance.new("SpawnLocation")
		s.Name = "Aparicion" .. c
		s.Anchored, s.CanCollide, s.CanQuery, s.Neutral = true, false, false, true
		s.Transparency, s.Duration = 1, 2
		s.Size = Vector3.new(12, 1, 12)
		local a = Config.APARICION
		s.CFrame = CFrame.new(Mundo.piso(c, a.i, a.k, a.capa) + Vector3.new(0, 1, 0)) * CFrame.Angles(0, if c == 1 then 0 else math.pi, 0) -- mirando a la reina
		s.Parent = padre
	end
	-- la colina: el disco cambia de color según quién la tiene
	local centroMapa = (W - 1) / 2
	parte(padre, { Name = "Colina", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.5, Config.COLINA_RADIO * 2, Config.COLINA_RADIO * 2),
		CFrame = CFrame.new(Mundo.piso(1, centroMapa, centroMapa, 1 - ALTO) + Vector3.new(0, 0.15, 0)) * CFrame.Angles(0, 0, math.pi / 2),
		Color = Color3.fromRGB(235, 235, 225), Material = Enum.Material.Neon, Transparency = 0.7, CastShadow = false })
	-- postes en la orilla: el pasto tapa el disco cuando lo ves desde el suelo
	local marcas = Instance.new("Folder")
	marcas.Name = "Marcas"
	marcas.Parent = padre
	for n = 1, 12 do
		local a, celda = n * math.pi / 6, Config.COLINA_RADIO / B
		parte(marcas, { Name = "Marca", Size = Vector3.new(1.4, 7, 1.4), Color = Color3.fromRGB(235, 235, 225), Material = Enum.Material.Neon, CastShadow = false,
			CFrame = CFrame.new(Mundo.piso(1, centroMapa + math.cos(a) * celda, centroMapa + math.sin(a) * celda, 1 - ALTO) + Vector3.new(0, 2.5, 0)) * CFrame.Angles(0, -a, 0) })
	end
	plantas(padre)
	-- las piezas sólidas van en "Mundo" para que los rayos las vean como pared
	for _, p in Config.PIEZAS do
		local solido = Piezas[p[1]].solido
		colocar(p[1], p[2], p[3], math.rad(p[4]), if solido then 1.2 else 0.5,
			if p[1] == "TroncoHueco" then Enum.Material.Wood elseif solido then Enum.Material.Slate else Enum.Material.SmoothPlastic, if solido then carpeta else padre)
	end
	local lado = W * B
	for _, d in { Vector3.new(1, 0, 0), Vector3.new(-1, 0, 0), Vector3.new(0, 0, 1), Vector3.new(0, 0, -1) } do
		parte(padre, { Name = "Borde", Transparency = 1, CanCollide = true, Size = Vector3.new(math.abs(d.Z) * lado + 4, 240, math.abs(d.X) * lado + 4), Position = d * (lado / 2 + 2) + Vector3.new(0, 40, 0) })
	end
end

function Mundo.construir()
	for _, n in { "Mundo", "Mapa" } do
		local v = workspace:FindFirstChild(n)
		if v then v:Destroy() end
	end
	carpeta = Instance.new("Folder")
	carpeta.Name = "Mundo"
	carpeta.Parent = workspace
	local mapa = Instance.new("Folder")
	mapa.Name = "Mapa"
	mapa.Parent = workspace
	rayoPiso.FilterDescendantsInstances = { carpeta, workspace.Terrain }
	generar()
	original = buffer.create(buffer.len(tipos))
	buffer.copy(original, 0, tipos)
	local n = 0
	workspace.Terrain:Clear()
	if Config.TERRENO == "suave" then
		esculpir()
	elseif Config.TERRENO == "mixto" then
		n = apilar()
	else
		for idx = 0, W * W * CAPAS - 1 do
			if buffer.readu8(tipos, idx) ~= AIRE then
				refrescar(idx)
				if piezas[idx] then
					n += 1
					if n % 1000 == 0 then task.wait() end
				end
			end
		end
	end
	adornos(mapa)
	return n
end
-- deja el mapa como al inicio, tocando solo lo que cambió
function Mundo.restaurar()
	local lista = cambiadas
	cambiadas, golpes = {}, {}
	for idx in lista do buffer.writeu8(tipos, idx, buffer.readu8(original, idx)) end
	for idx in lista do
		refrescar(idx)
		vecinos(idx, refrescar)
	end
end

-- devuelve el tipo de bloque si se rompió
function Mundo.golpear(idx, fuerza)
	local t = buffer.readu8(tipos, idx)
	if t == AIRE or t == MADRE then return nil end
	golpes[idx] = (golpes[idx] or 0) + fuerza
	local dureza = Config.TIPOS[t].dureza
	if golpes[idx] < dureza then
		cambiadas[idx] = true -- para que restaurar también le quite lo oscuro
		local p = piezas[idx]
		if p then p.Color = p.Color:Lerp(Color3.new(0, 0, 0), 0.22) end
		return nil
	end
	golpes[idx] = nil
	cambiadas[idx] = true
	buffer.writeu8(tipos, idx, AIRE)
	refrescar(idx)
	vecinos(idx, refrescar)
	return t
end

function Mundo.poner(idx)
	if buffer.readu8(tipos, idx) ~= AIRE then return false end
	local apoyo = false
	vecinos(idx, function(v) if buffer.readu8(tipos, v) ~= AIRE then apoyo = true end end)
	if not apoyo then return false end
	cambiadas[idx] = true
	golpes[idx] = nil
	buffer.writeu8(tipos, idx, TIERRA)
	refrescar(idx)
	vecinos(idx, refrescar)
	return true
end

return Mundo
