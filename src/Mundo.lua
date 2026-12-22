-- Mundo de cubos. Guarda todas las celdas en memoria, pero solo crea las piezas
-- que se ven (las que tocan aire), para que no pese.
local Config = require(game.ReplicatedStorage.Config)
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

local function generar()
	local rng = Random.new(11)
	buffer.fill(tipos, 0, AIRE)
	for capa = 1, Config.PROFUNDO do
		for k = 0, W - 1 do
			for i = 0, W - 1 do
				local t = if capa == 1 then PASTO elseif capa <= 4 then TIERRA else HONDA
				local r = rng:NextNumber()
				if capa == Config.PROFUNDO then t = MADRE
				elseif capa > 1 and r < capa * 0.008 then t = PIEDRA end
				buffer.writeu8(tipos, indice(i, k, capa), t)
			end
		end
	end
	local function poner(c, i, k, capa, t)
		if c == 2 then i, k = W - 1 - i, W - 1 - k end
		local idx = indice(i, k, capa)
		if idx then buffer.writeu8(tipos, idx, t) end
	end
	-- ruido suave: hace irregulares las orillas, como tierra excavada
	local function ruido(i, k, capa) return math.noise(i * 0.43, k * 0.43, capa * 0.43 + 5) end
	local function dentro(cam, i, k, capa, extra)
		local x, z, y = (i - cam.i) / (cam.ri + extra), (k - cam.k) / (cam.rk + extra), (capa - cam.capa) / (cam.rc + extra)
		return x * x + y * y + z * z + ruido(i, k, capa) * 0.45 < 1 and capa <= math.floor(cam.capa + 1.4) + extra
	end
	for c = 1, 2 do
		-- montículo de tierra sacada, más alto cerca del hoyo
		for i = 8, 22 do for k = 8, 22 do
			local d = math.sqrt((i - 15) ^ 2 + (k - 14.5) ^ 2) + ruido(i, k, 0) * 2.4
			local alto = if d < 3.4 then 2 elseif d < 5.2 then 1 else 0
			for h = 1, alto do poner(c, i, k, 1 - h, TIERRA) end
			if alto > 0 then poner(c, i, k, 1, TIERRA) end
		end end
		-- borde de tierra que marca la entrada trasera
		local boca = Config.BOCA_TRASERA
		if Config.ENTRADA_TRASERA then for i = boca.i - 5, boca.i + 5 do for k = boca.k - 5, boca.k + 5 do
			local d = math.sqrt((i - boca.i) ^ 2 + (k - boca.k) ^ 2) + ruido(i, k, 0) * 1.5
			if d < 4.4 then poner(c, i, k, 1, TIERRA) end
			if d > 2.6 and d < 3.8 then poner(c, i, k, 0, TIERRA) end
		end end end
		-- cáscara dura alrededor de la reina
		local reina, nacimiento = Config.CAMARAS.reina, Config.CAMARAS.nacimiento
		for i = 5, 21 do for k = 13, 30 do for capa = 6, Config.PROFUNDO - 1 do
			if dentro(reina, i, k, capa, 1.2) or dentro(nacimiento, i, k, capa, 1.2) then poner(c, i, k, capa, REAL) end
		end end end
		-- cámaras
		for _, cam in Config.CAMARAS do
			for i = 1, 28 do for k = 1, 29 do for capa = 2, Config.PROFUNDO - 1 do
				if dentro(cam, i, k, capa, 0) then poner(c, i, k, capa, AIRE) end
			end end end
		end
		-- túneles curvos: una "brocha" redonda que sigue cada camino
		for _, t in Config.TUNELES do
			for n = 1, if t.trasera and not Config.ENTRADA_TRASERA then 0 else #t - 1 do
				local a, b = Vector3.new(t[n][1], t[n][3], t[n][2]), Vector3.new(t[n + 1][1], t[n + 1][3], t[n + 1][2])
				local pasos = math.ceil((b - a).Magnitude * 3)
				for s = 0, pasos do
					local p = a:Lerp(b, s / pasos)
					for i = math.floor(p.X) - 2, math.floor(p.X) + 3 do
						for k = math.floor(p.Z) - 2, math.floor(p.Z) + 3 do
							for capa = math.max(-3, math.floor(p.Y) - 2), math.min(Config.PROFUNDO - 1, math.floor(p.Y) + 3) do
								local r = (t.radio or Config.RADIO_TUNEL) + math.max(0, ruido(i, k, capa)) * 0.5
								if (Vector3.new(i, capa, k) - p).Magnitude <= r then poner(c, i, k, capa, AIRE) end
							end
						end
					end
				end
			end
		end
		-- los túneles muerden el piso de la reina: se rellena para que quede parejo
		for i = 4, 22 do for k = 13, 29 do
			local idx = if c == 1 then indice(i, k, Config.PROFUNDO - 1) else indice(W - 1 - i, W - 1 - k, Config.PROFUNDO - 1)
			if buffer.readu8(tipos, idx) == AIRE then buffer.writeu8(tipos, idx, REAL) end
		end end
	end
end

-- punto del piso bajo (i, k) buscando hacia abajo desde "capa"
function Mundo.piso(colonia, i, k, capa)
	local p = Config.punto(colonia, i, k, capa) + Vector3.new(0, B / 2, 0)
	local idx = Mundo.indiceDe(p)
	while idx and buffer.readu8(tipos, idx) == AIRE do
		p -= Vector3.new(0, B, 0)
		idx = Mundo.indiceDe(p)
	end
	return Vector3.new(p.X, p.Y + B / 2, p.Z)
end
local function adornos(padre)
	local function parte(props)
		local p = Instance.new("Part")
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		for x, v in props do p[x] = v end
		p.Parent = padre
		return p
	end
	for c, col in Config.COLONIAS do
		local function hongo(i, k, capa)
			local pos = Mundo.piso(c, i, k, capa)
			parte({ Name = "Tallo", Size = Vector3.new(0.8, 2, 0.8), Position = pos + Vector3.new(0, 1, 0), Color = Color3.fromRGB(225, 215, 190) })
			local copa = parte({ Name = "Copa", Size = Vector3.new(2.4, 1.2, 2.4), Position = pos + Vector3.new(0, 2.6, 0), Color = col.brillo:Lerp(Color3.new(), 0.3), Material = Enum.Material.Neon, CastShadow = false })
			local luz = Instance.new("PointLight")
			luz.Color = col.brillo:Lerp(Color3.new(1, 0.93, 0.82), 0.8)
			luz.Range, luz.Brightness = 40, 1.1
			luz.Parent = copa
		end
		for _, h in { { 10, 5, 6 }, { 16, 5, 6 }, { 14, 8, 6 }, { 4, 8, 7 }, { 6, 10, 7 }, { 22, 6, 6 }, { 24, 8, 6 }, { 9, 19, 10 }, { 17, 19, 10 }, { 11, 23, 10 }, { 15, 23, 10 }, { 13, 12, 4 }, { 9, 12, 8 } } do
			hongo(h[1], h[2], h[3])
		end
		for i = 3, 6 do for k = 8, 10 do
			parte({ Name = "Huevo", Size = Vector3.new(1.4, 1.4, 2.4), Position = Mundo.piso(c, i, k, 7) + Vector3.new(0, 0.7, 0), Color = Color3.fromRGB(240, 232, 210) })
			parte({ Name = "Reserva", Size = Vector3.one * 2, Position = Mundo.piso(c, i + 18, k - 2, 6) + Vector3.new(0, 1, 0), Color = Color3.fromRGB(120, 180, 60) })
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
	local lado = W * B
	for _, d in { Vector3.new(1, 0, 0), Vector3.new(-1, 0, 0), Vector3.new(0, 0, 1), Vector3.new(0, 0, -1) } do
		parte({ Name = "Borde", Transparency = 1, CanCollide = true, Size = Vector3.new(math.abs(d.Z) * lado + 4, 240, math.abs(d.X) * lado + 4), Position = d * (lado / 2 + 2) + Vector3.new(0, 40, 0) })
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
	generar()
	original = buffer.create(buffer.len(tipos))
	buffer.copy(original, 0, tipos)
	adornos(mapa)
	local n = 0
	for idx = 0, W * W * CAPAS - 1 do
		if buffer.readu8(tipos, idx) ~= AIRE then
			refrescar(idx)
			if piezas[idx] then
				n += 1
				if n % 1000 == 0 then task.wait() end
			end
		end
	end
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
