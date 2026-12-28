--!native
-- El mapa. Se calcula en una cuadrícula de celdas y se dibuja de dos formas:
-- según Config.TERRENO: cubos de tres tamaños ("mixto"), terreno suave o cubos parejos.
local Config = require(game.ReplicatedStorage.Config)
local Piezas = require(game.ServerScriptService.Piezas)
local Hongos = require(game.ServerScriptService.Hongos)
local Fusion = require(game.ServerScriptService.Fusion)
local Bosque = Config.MAPA ~= "clasico" and require(game.ServerScriptService.Bosque) -- piezas de los mapas nuevos
local B, W, ALTO = Config.BLOQUE, Config.ANCHO, Config.ALTO
local CAPAS = ALTO + Config.PROFUNDO
local NI, NK = Config.NIDO.i, Config.NIDO.k -- cuánto se recorre el hormiguero respecto al mapa clásico
local Cuevas = require(game.ServerScriptService.Cuevas) -- adornos de la cueva de la araña en cada mapa
local AIRE, PASTO, TIERRA, HONDA, PIEDRA, REAL, MADRE, CAMINO, CUEVA, CUEVA_PISO = 0, 1, 2, 3, 4, 5, 6, 7, 8, 9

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
-- distancia de un punto al tramo a-b, en bloques
local function alTramo(i, k, a, b)
	local x, z = b[1] - a[1], b[2] - a[2]
	local t = math.clamp(((i - a[1]) * x + (k - a[2]) * z) / (x * x + z * z), 0, 1)
	return math.sqrt((i - a[1] - x * t) ^ 2 + (k - a[2] - z * t) ^ 2)
end
-- u = de un nido al otro (0 en el centro); v = hacia los lados
local function diagonal(i, k) return (i + k - (W - 1)) / math.sqrt(2), (i - k) / math.sqrt(2) end
local FRENTE = -diagonal(Config.BOCA.i, Config.BOCA.k) -- qué tan lejos del centro queda la boca de cada nido
-- Mapas con orilla propia: "dentro" es la distancia a la orilla en bloques, positiva adentro
local contorno
if Config.CONTORNO then
	contorno = {}
	for s = 1, -1, -2 do for _, p in Config.CONTORNO do table.insert(contorno, { p[1] * s, p[2] * s }) end end
end
local function dentro(i, k)
	local u, v = diagonal(i, k)
	if Config.dentro then return Config.dentro(u, v) end
	local menor, si = math.huge, false
	for n, a in contorno do
		local b = contorno[n % #contorno + 1]
		menor = math.min(menor, alTramo(u, v, a, b))
		if (a[2] > v) ~= (b[2] > v) and u < (b[1] - a[1]) * (v - a[2]) / (b[2] - a[2]) + a[1] then si = not si end
	end
	return if si then menor else -menor
end
-- qué tan adentro del camino o de una vereda está un punto, en bloques. Negativo = afuera
local function enCamino(i, k)
	local u, v = diagonal(i, k)
	if Config.enCamino then return Config.enCamino(u, v) end
	local orilla = math.noise(i * 0.31, k * 0.31, 9.3) * 2.2 + math.noise(i * 0.8, k * 0.8, 2.1) * 1.2
	local m = if Config.CAMINOS then -9 elseif math.abs(u) < FRENTE + 1 then Config.CAMINO - math.abs(v) - orilla else -9
	for c = 1, 2 do
		local ii, kk = if c == 1 then i else W - 1 - i, if c == 1 then k else W - 1 - k
		if Config.CAMINOS then
			local s = if c == 1 then 1 else -1
			for _, r in Config.CAMINOS do
				for n = 1, #r.puntos - 1 do m = math.max(m, r.medio - alTramo(u * s, v * s, r.puntos[n], r.puntos[n + 1]) - orilla) end
			end
		end
		for _, t in Config.VEREDAS do m = math.max(m, 1.6 - alTramo(ii, kk, t[1], t[2]) - orilla * 0.3) end
	end
	return m
end
local function esCamino(i, k) return enCamino(i, k) > 0 end
local function altura(i, k)
	if Config.altura then -- la forma la da el mapa; aquí solo se emparejan los PLANOS y se cierran las orillas
		local h = Config.altura(i, k)
		if Config.alturaCompleta then return math.clamp(h, -3, ALTO - 1) end
		for _, p in Config.PLANOS do
			for c = 1, 2 do
				local pi, pk = if c == 1 then p[1] else W - 1 - p[1], if c == 1 then p[2] else W - 1 - p[2]
				h *= suave(math.sqrt((i - pi) ^ 2 + (k - pk) ^ 2), p[3], p[3] + 4)
			end
		end
		if Config.orilla then -- orilla propia del mapa: recibe qué tan afuera está el punto, en bloques
			local u, v = diagonal(i, k)
			return math.clamp(Config.orilla(u, v, ruidoJusto(i, k, 0.2, 6.2) - dentro(i, k), h), -3, ALTO - 1)
		end
		local loma = 7 * suave(ruidoJusto(i, k, 0.2, 6.2) - dentro(i, k), -1, 4)
		return math.clamp(if loma > 0 then math.max(h, loma) else h, -3, ALTO - 1) -- negativa = zanja o cauce
	end
	local h = math.clamp(0.2 + ruidoJusto(i, k, 0.085, 3.3) * 1.5, 0, 1.6)
	-- la cresta separa los dos nidos: se cruza por el camino, por el túnel o por el tronco
	local u, lado = diagonal(i, k)
	local v = math.abs(lado)
	local caida = math.exp(-(u / 5.2) ^ 2)
	if lado > 0 then caida += (math.exp(-(u / 6.8) ^ 6) - caida) * (1 - suave(math.abs(v - 18.6), 3.5, 6.5)) end -- pared parada donde entra el túnel, para que se vea el hueco
	local cresta = (5.6 + ruidoJusto(i, k, 0.16, 8.1) * 1.3) * caida * suave(v, 8, 13)
	if lado > 0 then cresta *= 1 + 0.3 * (1 - suave(math.abs(v - 19), 2, 6)) end -- techo más grueso sobre el túnel
	h = math.max(h, cresta)
	if math.abs(u) < FRENTE + 5 then h *= suave(v, Config.CAMINO + 1, Config.CAMINO + 4) end
	if lado < 0 then h *= 1 - (1 - suave(math.abs(v - 19.5), 4.5, 7)) * (1 - suave(math.abs(u), 8, 11)) end -- hueco del tronco
	for _, p in Config.PLANOS do
		for c = 1, 2 do
			local pi, pk = if c == 1 then p[1] else W - 1 - p[1], if c == 1 then p[2] else W - 1 - p[2]
			h *= suave(math.sqrt((i - pi) ^ 2 + (k - pk) ^ 2), p[3], p[3] + 4)
		end
	end
	return math.max(h, 7 * suave(v + ruidoJusto(i, k, 0.2, 6.2), Config.ORILLA - 1, Config.ORILLA + 4)) -- lomas que cierran los lados
end
---------------------------------------------------------------- forma de la cueva de la araña (ver CUEVA en mapas/LEEME.md)
local FONDO_CUEVA = math.floor(Config.CAMARAS.cueva.capa + 1.4) -- última capa de aire: su piso queda en y = -36
-- Regresa qué tan adentro de la cueva está un punto, en bloques (negativo = en la pared), y qué tan alto es ahí el techo
local function formaCueva(u, v)
	local dentroDe, alto = -99, 0
	local function sumar(d, techo, curva)
		dentroDe = math.max(dentroDe, d)
		if d > 0 then alto = math.max(alto, techo * math.sqrt(1 - (1 - math.min(1, d / curva)) ^ 2)) end
	end
	for s = 1, -1, -2 do
		local x, z = u * s, v * s
		for _, q in Config.CUEVA.salas or {} do
			local a, b = x - q[1], z - q[2]
			if q.caja then -- cuarto de paredes rectas: va derecho con los cubos, por eso se mide en i, k
				local i, k = math.abs(a + b) / math.sqrt(2), math.abs(a - b) / math.sqrt(2)
				sumar(math.min(q[3] - i, q[4] - k), q.alto or 4.3, 0.5)
			else
				sumar((1 - math.sqrt((a / q[3]) ^ 2 + (b / q[4]) ^ 2)) * math.min(q[3], q[4]), q.alto or 4.3, 2.2)
			end
		end
		for _, q in Config.CUEVA.galerias or {} do
			for n = 1, #q - 1 do sumar(q.radio - alTramo(x, z, q[n], q[n + 1]), q.alto or 3.4, math.min(2, q.radio)) end
		end
	end
	return dentroDe, alto
end
-- 1 = fondo de la poza, 0 = piso seco. Un óvalo { ru, rv } con su isla y sus vados, o un cauce { puntos, medio }. Con "capa" no se cava: es agua que apenas moja el piso
local function hondoPoza(u, v)
	local q = Config.CUEVA.poza
	if not q then return 0 end
	local h = 0
	if q.puntos then
		for s = 1, -1, -2 do for n = 1, #q.puntos - 1 do
			h = math.max(h, 1 - suave(alTramo(u * s, v * s, q.puntos[n], q.puntos[n + 1]), q.medio - 0.5, q.medio + 0.5))
		end end
	else
		h = 1 - suave(math.sqrt((u / q[1]) ^ 2 + (v / q[2]) ^ 2), 0.88, 1.12)
	end
	if q.isla then h = math.min(h, suave(math.sqrt(u * u + v * v), q.isla - 0.5, q.isla + 0.5)) end
	for _, t in q.vados or {} do for s = 1, -1, -2 do h = math.min(h, suave(alTramo(u * s, v * s, t[1], t[2]), t[3] - 0.5, t[3] + 0.5)) end end
	return h
end
-- qué tan metido está un punto en la bajada a la cueva: avance desde el pie y distancia al centro, en bloques
local function enBajada(i, k)
	local r = Config.RAMPAS[2]
	local x, z = r.b[1] - r.a[1], r.b[2] - r.a[2]
	local l = math.sqrt(x * x + z * z)
	local a, b = i - r.a[1], k - r.a[2]
	return (a * x + b * z) / l, math.abs(a * z - b * x) / l, l
end

local densidad = buffer.create(W * W * CAPAS) -- 0 = aire, 255 = lleno. Le da la forma al terreno suave
local alturas = {}

local function generar()
	local rng = Random.new(11)
	-- ruido suave: hace irregulares las orillas, como tierra excavada
	local function ruido(i, k, capa) return math.noise((i - NI) * 0.43, (k - NK) * 0.43, capa * 0.43 + 5) end
	for k = 0, W - 1 do
		for i = 0, W - 1 do
			local h = altura(i, k)
			-- montículo de tierra sacada: rodea la boca y deja libre el frente
			local monte = 0
			for c = 1, 2 do
				local ii, kk = if c == 1 then i else W - 1 - i, if c == 1 then k else W - 1 - k
				local x, z = ii - Config.BOCA.i, kk - Config.BOCA.k
				local u, v = x * 0.874 + z * 0.486, math.abs(x * 0.486 - z * 0.874) -- a lo largo de la rampa y hacia los lados
				-- loma de hormiguero: punta redonda, faldas largas y disparejas, como tierra que se fue sacando
				local rumbo = math.atan2(z, x)
				local surcos = math.noise(math.cos(rumbo) * 2.3, math.sin(rumbo) * 2.3, 6.4) * 1.9
				local d = math.max(0, math.sqrt((u + 4.6) ^ 2 + v * v) + surcos + ruido(ii, kk, 0) * 1.1)
				local perfil = 5.4 * math.exp(-(d / 5.6) ^ 2) + 0.9 * (1 - suave(d, 5, 11))
				-- la loma baja redonda hacia la boca y se abre en dos brazos a los lados
				local centro, brazos = 1 - suave(u, -4.5, 0), 1 - suave(u, -1, 4.5)
				local frente = centro + (brazos - centro) * suave(v, 1.6, 4.2)
				monte = math.max(monte, perfil * frente)
				-- lomita con boca sobre la bajada a la cueva: sin ella era un hoyo plano que no se veía de lejos
				local r = Config.RAMPAS[2]
				local dx, dz = r.b[1] - r.a[1], r.b[2] - r.a[2]
				local l = math.sqrt(dx * dx + dz * dz)
				local px, pz = ii - r.b[1], kk - r.b[2]
				local s, t = (px * dx + pz * dz) / l, math.abs(px * dz - pz * dx) / l
				local e = math.sqrt((s + 4.4) ^ 2 + t * t) + ruido(ii, kk, 2) * 0.9
				local tapa, orillas = 1 - suave(s, -3.4, -0.6), 1 - suave(s, -1.5, 2.5)
				monte = math.max(monte, (r.loma or 3.7) * math.exp(-(e / 4.6) ^ 2) * (tapa + (orillas - tapa) * suave(t, 1.8, 3.6)))
			end
			if not contorno or monte > (if Config.orilla and h < 0 then 0.6 else 0.05) then h = math.max(h, monte) end -- lejos de las lomas se respetan los hoyos
			local camino = monte < 0.4 and esCamino(i, k)			alturas[i + k * W] = h
			for capa = 1 - ALTO, Config.PROFUNDO do
				local idx = indice(i, k, capa)
				local lleno = math.clamp(h + capa, 0, 1)
				local t = AIRE
				if lleno >= 0.5 then
					local arriba = h + capa - 1 < 0.5
					t = if arriba then (if camino then CAMINO elseif (Config.MAPA ~= "Picnic" or monte > 0.75) and monte > 0.55 + ruido(math.min(i, W - 1 - i), math.min(k, W - 1 - k), 3) * 1.1 then TIERRA else PASTO) elseif capa <= 4 then TIERRA else HONDA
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
		local reina = Config.CAMARAS.reina
		for i = NI, NI + 20 do for k = NK, NK + 20 do for capa = 2, 9 do
			if pared(reina, i, k, capa, 1.2) < 0.5 then
				local veta = math.noise((i - NI) * 0.3, (k - NK) * 0.3, capa * 0.7)
				llenar(lugar(c, i, k, capa), if veta > 0.12 then TIERRA elseif veta < -0.15 then HONDA else REAL)
			end
		end end end		-- cámaras. La de la araña tiene su propia forma: se talla una sola vez, porque ya sale girada
		for nombre, cam in Config.CAMARAS do
			if nombre == "cueva" then continue end
			local mas = 2
			for i = math.floor(cam.i - cam.ri) - mas, math.ceil(cam.i + cam.ri) + mas do
				for k = math.floor(cam.k - cam.rk) - mas, math.ceil(cam.k + cam.rk) + mas do
					for capa = 2, Config.PROFUNDO - 1 do vaciar(lugar(c, i, k, capa), pared(cam, i, k, capa, 0)) end
				end
			end
		end
		local mitadMapa = (W - 1) / 2
		local function chueco(i, k, s) return (math.noise(i * 0.37, k * 0.37, s) - math.noise((W - 1 - i) * 0.37, (W - 1 - k) * 0.37, s)) * 0.55 end -- cambia de signo al girar: los dos lados quedan iguales
		for i = math.floor(mitadMapa) - 17, math.ceil(mitadMapa) + 17 do
			for k = math.floor(mitadMapa) - 17, math.ceil(mitadMapa) + 17 do
				local u, v = diagonal(i, k)
				local d, alto = formaCueva(u, v)
				if d < -1 then continue end
				if not Config.CUEVA.lisa then
					d, alto = formaCueva(u + chueco(i, k, 2.6), v + chueco(i, k, 8.6)) -- orillas disparejas, como tierra excavada
					alto = math.max(0, alto - math.max(0, ruidoJusto(i, k, 0.5, 4.4)) * 0.9)
				end
				if d <= 0 then continue end
				for capa = 2, FONDO_CUEVA do vaciar(indice(i, k, capa), FONDO_CUEVA + 1 - capa - alto) end
			end
		end
		-- tazón de la reina: baja un cubo en el centro
		local sala, bajo = Config.CAMARAS.reina, math.floor(Config.CAMARAS.reina.capa + 1.4) + 1
		for i = NI, NI + 20 do for k = NK, NK + 20 do
			local d = math.sqrt((i - sala.i) ^ 2 + (k - sala.k) ^ 2)
			vaciar(lugar(c, i, k, bajo), suave(d, Config.TAZON.fondo, Config.TAZON.orilla))
		end end
		-- túneles curvos: una "brocha" redonda que sigue cada camino
		for _, t in Config.TUNELES do
			for n = 1, if t.solo and c == 2 then 0 else #t - 1 do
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
		-- rampas: se vacía el pasillo y luego se pone encima un piso liso (ver "rampas")
		for _, r in Config.RAMPAS do
			local a, b = Vector2.new(r.a[1], r.a[2]), Vector2.new(r.b[1], r.b[2])
			local largo, dir = (b - a).Magnitude, (b - a).Unit
			for i = math.floor(math.min(a.X, b.X)) - 6, math.ceil(math.max(a.X, b.X)) + 6 do
				for k = math.floor(math.min(a.Y, b.Y)) - 6, math.ceil(math.max(a.Y, b.Y)) + 6 do
					local d = Vector2.new(i, k) - a
					local s, lado = d:Dot(dir), math.abs(d.X * dir.Y - d.Y * dir.X)
					local mitad = r.medio + 1.8 * (1 - suave(s, 0, 4)) -- la base se abre como embudo
					if s > -3 and s < largo + 4 and lado < mitad + 1.5 then
						local t = math.clamp(s / largo, 0, 1)
						local piso = r.a[3] + (r.b[3] - r.a[3]) * t
						local plano = piso
						piso += Config.canal(r, s, lado) / B
						if s > 0 and s < largo + 1.6 and lado < r.medio + 0.5 then piso += 0.6 end -- hueco para el piso liso
						for capa = 1 - ALTO, 8 do
							local hondo = capa - 0.5
							-- por arriba es un arco, no una caja
							local arco = (math.sqrt((lado / (mitad + 0.2)) ^ 2 + (math.max(0, plano - hondo) / (r.alto + 0.6)) ^ 2) - 1) * 2.6
							vaciar(lugar(c, i, k, capa), math.max(arco, hondo - piso) + 0.5)
						end
					end
				end
			end
		end
		-- talud: donde la bajada sale a la cueva, la tierra se derrama a los lados en vez de quedar cortada a plomo
		for i = 0, W - 1 do for k = 0, W - 1 do
			local s, lado, largo = enBajada(i, k)
			local r = Config.RAMPAS[2]
			if s < 0 or s > largo or lado < r.medio + 0.55 or lado > r.medio + 4.5 then continue end
			local sube = s / largo * FONDO_CUEVA - (lado - r.medio - 0.55) * 1.7 + ruido(i, k, 3) * 0.5
			for capa = 2, FONDO_CUEVA do
				local lleno = math.clamp(sube - (FONDO_CUEVA - capa), 0, 1)
				local idx = lugar(c, i, k, capa)
				if idx and lleno * 255 > buffer.readu8(densidad, idx) then
					buffer.writeu8(densidad, idx, math.round(lleno * 255))
					if lleno >= 0.5 then buffer.writeu8(tipos, idx, TIERRA) end
				end
			end
		end end
		-- columnas de tierra: angostas en medio y anchas donde tocan el piso y el techo
		for _, col in Config.COLUMNAS do
			for i = math.floor(math.min(col[1][1], col[2][1])) - 4, math.ceil(math.max(col[1][1], col[2][1])) + 4 do
				for k = math.floor(math.min(col[1][2], col[2][2])) - 4, math.ceil(math.max(col[1][2], col[2][2])) + 4 do
					for capa = 1, 7 do
						local grosor = col[3] + 0.12 * (capa - 4.5) ^ 2
						local v = math.clamp(grosor - alTramo(i, k, col[1], col[2]) + 0.5, 0, 1)
						local idx = lugar(c, i, k, capa)
						if v * 255 > buffer.readu8(densidad, idx) then
							buffer.writeu8(densidad, idx, math.round(v * 255))
							if v >= 0.5 then buffer.writeu8(tipos, idx, TIERRA) end
						end
					end
				end
			end
		end
	end
	-- pilares de la cueva, su poza, y al final el color de sus paredes y su piso
	local q, fondo = Config.CUEVA, FONDO_CUEVA
	for i = math.floor((W - 1) / 2) - 18, math.ceil((W - 1) / 2) + 18 do
		for k = math.floor((W - 1) / 2) - 18, math.ceil((W - 1) / 2) + 18 do
			local u, v = diagonal(i, k)
			local metido, poza = formaCueva(u, v), hondoPoza(u, v)
			local s1, lado1, largo = enBajada(i, k)
			local s2, lado2 = enBajada(W - 1 - i, W - 1 - k)
			if lado2 < lado1 and s2 > -3 or s1 < -3 then s1, lado1 = s2, lado2 end
			-- la bajada cambia de color poco a poco: arriba es tierra del mapa y abajo, piedra de la cueva
			local cambio = if s1 > 2.5 and s1 < largo and lado1 < Config.RAMPAS[2].medio + 1.4 then 3.4 + ruido(math.min(i, W - 1 - i), math.min(k, W - 1 - k), 7) * 1.5 else 99
			for capa = 2, fondo + 2 do
				local idx = indice(i, k, capa)
				for _, p in q.pilares or {} do -- { u, v, radio } o { u, v, radio, u2, v2 }: columna o muro
					for s = -1, 1, 2 do
						local a = { p[1], p[2] }
						local lejos = if p[4] then alTramo(u * s, v * s, a, { p[4], p[5] }) else math.sqrt((u * s - p[1]) ^ 2 + (v * s - p[2]) ^ 2)
						local lleno = math.clamp(p[3] + 0.13 * (capa - 4.5) ^ 2 - lejos + 0.5, 0, 1)
						if capa <= fondo and lleno * 255 > buffer.readu8(densidad, idx) then
							buffer.writeu8(densidad, idx, math.round(lleno * 255))
							if lleno >= 0.5 then buffer.writeu8(tipos, idx, CUEVA) end
						end
					end
				end
				if capa == fondo + 1 and poza > 0 and metido > 0 and not q.poza.capa then vaciar(idx, 1 - poza) end
				local t = buffer.readu8(tipos, idx)
				-- el suelo de afuera no se pinta, aunque el cauce pase cerca del techo: tampoco sus escalones, por eso cuentan los vecinos
				local tapado = true
				for a = -1, 1 do for b = -1, 1 do
					if alturas[i + a + (k + b) * W] + capa - 1 < 0.5 then tapado = false end
				end end
				if tapado and t ~= AIRE and t ~= REAL and t ~= MADRE and (metido > -1.9 and cambio == 99 or capa > cambio or capa > 3 and s1 > -3 and s1 < largo and lado1 < Config.RAMPAS[2].medio + 5) then
					buffer.writeu8(tipos, idx, if capa > fondo then CUEVA_PISO else CUEVA)
				end
			end
		end
	end
end

---------------------------------------------------------------- colores
local PISADA, ORILLA, MEZCLA = 101, 102, 103 -- tonos que solo se ven: ver TONOS
-- Material y paleta por bloque ya construido. No se subdivide el terreno.
local mat, rgb = Enum.Material, Color3.fromRGB
local biomas = {
	clasico = { rgb(99, 152, 67), rgb(159, 114, 75) },
	Picnic = { rgb(122, 176, 76), rgb(171, 127, 86) },
	Tocon = { rgb(90, 133, 69), rgb(162, 117, 76) },
	RioSeco = { rgb(138, 146, 75), rgb(158, 118, 81) },
	Pantano = { rgb(112, 132, 72), rgb(139, 122, 92) },
	Sabana = { rgb(190, 168, 102), rgb(176, 138, 100) },
}
local paleta = biomas[Config.MAPA] or biomas.clasico
local grava, orilla = rgb(160, 148, 130), rgb(150, 122, 90)
-- Mosaico 16 x 16. Cada dígito elige el tono de un bloque ya fusionado.
-- Se evalúa al construir, sin texturas por cara ni trabajo por fotograma.
local mosaico = {
	"1111222111100011", "0111122111000110", "0011111111111110", "1110111001112211",
	"2210011000111222", "2211111101111112", "1122111111221101", "1112211011221001",
	"0111110001110000", "0110011011111100", "1110001112211111", "2111011122211112",
	"2211111111110022", "1122100111100011", "1112110000111111", "1111121100111111",
}
local relieve = { Desierto = 0.045, Picnic = 0.012, Sabana = 0.048, Tocon = 0.05, RioSeco = 0.052, Pantano = 0.042 }
local contraste = relieve[Config.MAPA] or 0.045
local function acabado(tipo, col, base)
	if tipo == PIEDRA or tipo == MADRE then return mat.Concrete, col:Lerp(rgb(107, 103, 102), 0.19) end
	if tipo == CUEVA or tipo == CUEVA_PISO or tipo == HONDA or tipo == TIERRA or tipo == REAL then
		return mat.SmoothPlastic, col:Lerp(rgb(103, 81, 70), 0.16)
	end
	if Config.MAPA == "Desierto" then
		return mat.SmoothPlastic, col:Lerp(rgb(207, 138, 74), 0.18)
	end
	if typeof(tipo) == "Color3" then
		if Config.MAPA == "Tocon" or Config.MAPA == "Sabana" then return mat.Concrete, col end
		if Config.MAPA == "Picnic" then
			-- El tejido de Fabric oscurece el mantel y oculta los cuadros.
			return mat.SmoothPlastic, Color3.new(col.R, col.G * 0.88 + col.G ^ 4 * 0.12, col.B * 0.94)
		end
		if Config.MAPA == "RioSeco" then
			if tipo == grava then return mat.Concrete, rgb(156, 135, 107) end
			if tipo == orilla then return mat.Concrete, rgb(129, 96, 72) end
		end
		return mat.SmoothPlastic, col
	end
	if tipo == PASTO then return mat.SmoothPlastic, col:Lerp(paleta[1], 0.65) end
	if tipo == MEZCLA then return mat.SmoothPlastic, paleta[1]:Lerp(paleta[2], 0.45) end
	if tipo == PISADA then return mat.Concrete, paleta[2]:Lerp(rgb(232, 190, 136), 0.27) end
	if tipo == ORILLA then return mat.Concrete, paleta[2]:Lerp(rgb(74, 56, 36), 0.34) end
	if tipo == CAMINO then return mat.Concrete, paleta[2] end
	return if base == mat.Sand then mat.SmoothPlastic else base, col
end

-- Rampas: se camina sobre un piso liso invisible y se ven cubitos de tierra que siguen la subida
local function rampas(adorno)
	local rng = Random.new(5)
	-- para hallar hoyos: solo lo que se ve, sin los pisos invisibles que se crean aquí
	local vistos = RaycastParams.new()
	vistos.FilterType = Enum.RaycastFilterType.Include
	vistos.FilterDescendantsInstances = carpeta:GetChildren()
	local function invisible(tam, marco)
		local p = Instance.new("Part")
		p.Name = "Rampa"
		p.Anchored, p.CanTouch, p.CastShadow = true, false, false
		p.Transparency = 1
		p.Size, p.CFrame = tam, marco
		p.Parent = carpeta
		return p
	end
	for c = 1, 2 do
		for _, r in Config.RAMPAS do
			local a = Config.punto(c, r.a[1], r.a[2], 0) - Vector3.new(0, r.a[3] * B, 0)
			local b = Config.punto(c, r.b[1], r.b[2], 0) - Vector3.new(0, r.b[3] * B, 0)
			local plano = (b - a) * Vector3.new(1, 0, 1)
			local dir, llano, ancho = plano.Unit, plano.Magnitude, (r.medio * 2 + 1.2) * B
			-- piso en canal, hecho con placas lisas: más hondo en medio y alto en las orillas
			local derecha = dir:Cross(Vector3.yAxis)
			local function en(s, x)
				return a + dir * s + derecha * x + Vector3.new(0, (b.Y - a.Y) * s / llano - Config.canal(r, math.max(0, s) / B, math.abs(x) / B), 0)
			end
			local cortesS, cortesX = if r.abierta then { -1, 0.55 * llano, 0.7 * llano, 0.85 * llano, llano } else { -1, 0, 0.1 * llano, 0.2 * llano, 0.3 * llano, 0.55 * llano, 0.7 * llano, 0.85 * llano, llano }, { -1, -0.72, -0.36, 0.36, 0.72, 1 }
			for m = 1, #cortesS - 1 do
				for n = 1, #cortesX - 1 do
					local s0, s1, x0, x1 = cortesS[m], cortesS[m + 1], cortesX[n] * ancho / 2, cortesX[n + 1] * ancho / 2
					local p00, p01, p10, p11 = en(s0, x0), en(s0, x1), en(s1, x0), en(s1, x1)
					local frente, lateral = (p10 + p11 - p00 - p01) / 2, (p01 + p11 - p00 - p10) / 2
					local arriba = lateral:Cross(frente).Unit
					invisible(Vector3.new(lateral.Magnitude + 0.2, 5, frente.Magnitude + 0.2), CFrame.fromMatrix((p00 + p01 + p10 + p11) / 4, frente.Unit:Cross(arriba), arriba) * CFrame.new(0, -2.5, 0))
				end
			end
			invisible(Vector3.new(ancho, 5, 2.6 * B), CFrame.lookAt(b, b + dir) * CFrame.new(0, -2.48, -1.3 * B))
			-- borde liso junto a cada pared: quien sube pegado se desliza en vez de atorarse en los cubos.
			-- Solo donde de verdad hay pared: donde la rampa se abre a los cuartos quedaba un muro invisible en el aire
			local rumbo = CFrame.lookAt(a, b)
			-- Regresa a cuánto del centro está la pared, o nil
			local function hayPared(p, x)
				local centro, lejos = p - derecha * x, 0
				for _, alto in { 2.5, 6 } do
					local t = workspace:Raycast(centro + Vector3.new(0, alto, 0), derecha * math.sign(x) * (math.abs(x) + 7), vistos)
					if not t then return nil end
					lejos = math.max(lejos, t.Distance)
				end
				return lejos
			end
			-- "alto" y "sube": medida del borde y cuánto queda su centro sobre la línea de p0 a p1
			-- relleno: tapa también el hueco que queda entre el borde y la pared. Ahí se metían las que alguien aventaba, y no salían
			local function borde(p0, p1, alto, sube, relleno)
				local tramos = math.max(1, math.round((p1 - p0).Magnitude / 3))
				local inicio
				local huecos = {} -- studs del borde a la pared en cada tramo
				local rumboBorde, afuera = (p1 - p0).Unit, derecha * math.sign((p0 - a):Dot(derecha))
				-- una pared de q0 a q1 que crece "grueso" hacia afuera
				local function placa(q0, q1, grueso)
					local cf = CFrame.lookAt(q0:Lerp(q1, 0.5), q1)
					local haciaAfuera = if cf.RightVector:Dot(afuera) > 0 then 1 else -1
					invisible(Vector3.new(1 + grueso, alto, (q1 - q0).Magnitude), cf * CFrame.new(haciaAfuera * (grueso - 1) / 2, sube, 0))
				end
				for n = 1, tramos + 1 do
					local p = p0:Lerp(p1, (n - 0.5) / tramos)
					local x = (p - a):Dot(derecha)
					local pared = n <= tramos and hayPared(p, x)
					if pared then huecos[n] = math.max(1, pared - math.abs(x) + 0.5) end
					if pared and not inicio then inicio = n - 1 end
					if not pared and inicio then
						local q0, q1 = p0:Lerp(p1, inicio / tramos), p0:Lerp(p1, (n - 1) / tramos)
						if relleno then
							-- en las dos puntas entra en diagonal, para que la que va pegada a la pared resbale en vez de toparse
							local largo = (q1 - q0).Magnitude
							local d0, d1 = math.min(huecos[inicio + 1], largo / 2), math.min(huecos[n - 1], largo / 2)
							placa(q0 + afuera * d0, q0 + rumboBorde * d0, math.max(1, d0 * 0.71))
							placa(q1 + afuera * d1, q1 - rumboBorde * d1, math.max(1, d1 * 0.71))
							for k = inicio + 1, n - 1 do
								local desde = math.max(d0, (k - inicio - 1) * largo / (n - 1 - inicio))
								local hasta = math.min(largo - d1, (k - inicio) * largo / (n - 1 - inicio))
								if hasta > desde then placa(q0 + rumboBorde * desde, q0 + rumboBorde * hasta, huecos[k]) end
							end
						else
							placa(q0, q1, 1)
						end
						inicio = nil
					end
				end
			end
			for _, lado in { -1, 1 } do
				local x, largo = lado * ((r.medio - 0.5) * B + 1), (b - a).Magnitude
				borde(rumbo * Vector3.new(x, 0, -3.9 * B), rumbo * Vector3.new(x, 0, 1.3 * B - largo), 11, 2.5, true)
				-- y en la base, en diagonal, siguiendo el embudo
				-- si es "abierta" va corta y a 45 grados: deja libre la vuelta hacia los cuartos
				borde(rumbo * (if r.abierta then Vector3.new(x + lado * 1.1 * B, 0, -2.8 * B) else Vector3.new(x + lado * 1.7 * B, 0, 0)), rumbo * Vector3.new(x - lado * 0.4, 0, -4 * B), 8, 4)
			end
			local L, radio = B / 2, llano / 2 + ancho
			local medio = a:Lerp(b, 0.5)
			for x = math.floor((medio.X - radio) / L), math.ceil((medio.X + radio) / L) do
				for z = math.floor((medio.Z - radio) / L), math.ceil((medio.Z + radio) / L) do
					local px, pz = (x + 0.5) * L, (z + 0.5) * L
					local d = Vector3.new(px - a.X, 0, pz - a.Z)
					local s, lado = d:Dot(dir), math.abs(d.X * dir.Z - d.Z * dir.X)
					-- afuera de la boca faltaban cubos: se pisaba el piso invisible sobre un hoyo
					local dentro, hoyo = s > -1 and s < llano + 1.6 * B and lado < ancho / 2 + 0.7, false
					if not dentro and s >= llano and s < llano + 3 * B and lado < ancho / 2 + 1 then
						local t = workspace:Raycast(Vector3.new(px, b.Y + 2, pz), Vector3.new(0, -14, 0), vistos)
						hoyo = not t or t.Position.Y < b.Y - 0.5
					end
					if dentro or hoyo then
						local y = a.Y + (b.Y - a.Y) * math.clamp(s / llano, 0, 1) - Config.canal(r, s / B, lado / B)
						local veta = math.noise(px * 0.06, pz * 0.06, 3.1) + rng:NextNumber(-0.25, 0.25)
						local tipo = if y > -5 and rng:NextNumber() < 0.35 then PASTO elseif veta > 0.18 then TIERRA elseif veta < -0.22 then HONDA else CAMINO
						local p = Instance.new("Part")
						p.Name = "Tierra"
						p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
						p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
						p.Material = Enum.Material.SmoothPlastic
						-- apenas más anchos que su lugar: justo a la medida, sus caras parpadeaban con las de los muros
						local ancha = L + (if (x + z) % 2 == 0 then 0.06 else 0.12)
						-- en la orilla que da a un cuarto más hondo llega hasta el piso: si no, se veía hueca por debajo
						local grueso = 5
						if dentro and (lado > ancho / 2 - L * 1.5 or s < L) then
							local t = workspace:Raycast(Vector3.new(px, y - 4.5, pz), Vector3.new(0, -9, 0), vistos)
							if t then grueso = math.max(5, y - t.Position.Y + 0.3) end
							-- lo que pasa del piso liso también choca: así nadie se mete debajo de la rampa
							if grueso > 5.5 then invisible(Vector3.new(L, grueso - 4, L), CFrame.new(px, y - 4 - (grueso - 4) / 2, pz)) end
						end
						p.Size = Vector3.new(ancha, grueso, ancha)
						p.Position = Vector3.new(px, y - grueso / 2 + (if hoyo then -0.1 else rng:NextNumber(-0.3, 0.15)), pz)
						p.Color = Config.TIPOS[tipo].color:Lerp(Color3.new(), rng:NextNumber(0, 0.1))
						if not r.abierta then -- a la cueva: del camino de afuera al piso de adentro, sin manchas que parezcan un hoyo
							local _, camino = acabado(CAMINO, Config.TIPOS[CAMINO].color, p.Material)
							local arriba = if y > -5 and tipo == PASTO then camino:Lerp(paleta[1], 0.5) else camino
							p.Color = arriba:Lerp(Config.TIPOS[CUEVA_PISO].color, suave(1 - s / llano + veta * 0.12, 0.25, 0.8)):Lerp(Color3.new(), 0.02 + rng:NextNumber(0, 0.1))
						end
						p.Parent = adorno
					end
				end
			end
		end
	end
end---------------------------------------------------------------- terreno suave
local FUERA = 12 -- cubos de paisaje alrededor del mapa, para que no se vea el vacío
local MATERIAL = {
	[PASTO] = Enum.Material.Grass, [TIERRA] = Enum.Material.Ground, [HONDA] = Enum.Material.Mud,
	[PIEDRA] = Enum.Material.Rock, [REAL] = Enum.Material.Sandstone, [MADRE] = Enum.Material.Basalt, [CAMINO] = Enum.Material.Sand,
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
			if Config.orilla then h = alturas[ii + kk * W] end -- sigue a la altura de la orilla, sin lomas de fondo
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
-- tonos que solo se ven (en las celdas siguen siendo camino o pasto): el centro va pisado y claro,
-- la orilla oscura y luego tierra con pasto, para que el camino no termine en un corte
local TONOS = { [PISADA] = Color3.fromRGB(170, 130, 88), [ORILLA] = Color3.fromRGB(128, 95, 59), [MEZCLA] = Color3.fromRGB(113, 120, 60) }
local TEMA = Config.TEMA -- mapas que no son de pasto: { suelo = { claro, oscuro }, seco = Color3 }
local function tonoSuelo(x, z)
	-- el mapa puede pintar zonas suyas (arena, hojarasca): devuelve un Color3 o nil
	local propio = Config.tonoSuelo and Config.tonoSuelo(diagonal(x / B + W / 2 - 0.5, z / B + W / 2 - 0.5))
	if propio then return propio end
	local m = enCamino(x / B + W / 2 - 0.5, z / B + W / 2 - 0.5)
	if m < -1.4 then return PASTO end
	m += math.noise(x / 5.3, z / 5.3, 2.2) * 0.9
	return if m > 1.7 then PISADA elseif m > 0.5 then CAMINO elseif m > -0.1 then ORILLA elseif m > -0.65 then MEZCLA else PASTO
end
-- cerca de la bajada a la cueva, sin llegar al cuarto de la araña
local function juntoABajada(x, z)
	local r = Config.RAMPAS[2]
	for c = 1, 2 do
		local a, b = Config.punto(c, r.a[1], r.a[2], 0), Config.punto(c, r.b[1], r.b[2], 0)
		local d, dir = Vector3.new(x - a.X, 0, z - a.Z), ((b - a) * Vector3.new(1, 0, 1)).Unit
		local s, lado = d:Dot(dir), math.abs(d.X * dir.Z - d.Z * dir.X)
		if s > 12 and s < (b - a).Magnitude + 20 and lado < 30 then return true end
	end
	return false
end
-- true si es la pura piel de una loma con pasto: ahí un costado de tierra se veía como un parche cuadrado
local function pielDeLoma(x, techo, z)
	local i, k = math.floor(x / B + W / 2), math.floor(z / B + W / 2)
	if techo < 0.5 or i < 0 or k < 0 or i >= W or k >= W then return false end
	local h = alturas[i + k * W]
	if h * B - techo > 9 then return false end
	for capa = 1 - ALTO, 1 do
		local t = buffer.readu8(tipos, indice(i, k, capa))
		if t ~= AIRE then return t == PASTO end
	end
	return false
end
-- Grandes de 6 studs donde todo está lleno, medianos de 3 en las orillas y escalones de 1.5
-- sobre el piso, para que las subidas se caminen. Solo se crean los que se ven.
local rejilla
local function apilar()
	local liso, L = campo(), B / 2
	local boca, sala = Config.punto(1, Config.BOCA.i, Config.BOCA.k, 0), Config.punto(1, NI + 11, NK + 12, 0)
	local mx, mz = Config.CORRIMIENTO.X, Config.CORRIMIENTO.Z
	local function muestra(x, y, z)
		local v = liso(x, y, z)
		if v < 0.06 or v > 0.94 then return v end
		local X, Z = if x > 0 then -x else x, if x > 0 then -z else z
		local fuerza = 0
		if y > 2.5 and (X - boca.X) ^ 2 + (Z - boca.Z) ^ 2 < 66 ^ 2 then fuerza = 0.2
		elseif y < -3 and (X - sala.X) ^ 2 + (Z - sala.Z) ^ 2 < 98 ^ 2 then fuerza = 0.3 * suave(y, -34, -27) end -- el piso queda parejo
		if fuerza == 0 then return v end
		X, Z = X - mx, Z - mz
		return v + (math.noise(X / 13, y / 9, Z / 13) + 0.6 * math.noise(X / 5.3, y / 5.3, Z / 5.3 + 7)) * fuerza
	end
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
	rejilla = { n = n, pisos = pisos, lado = L, medio = medio, techo = ALTO * B, ver = ver, enorme = 24 } -- para Fusion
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
			local clave = table.concat({ p.c.Y, p.t.Y, p.c[otro], p.t[otro], if type(p.tipo) == "number" then p.tipo else tostring(p.tipo) }, "|")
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
		local textura = Config.TEXTURA[tipo] or (typeof(tipo) == "Color3" or not Config.TIPOS[tipo]) and Config.TEXTURA.otro
		p.Material = if textura then Enum.Material[textura] else Enum.Material.SmoothPlastic
		p.Size, p.Position = tam, centroB
		local tono
		local col = if typeof(tipo) == "Color3" then tipo else TONOS[tipo] or Config.TIPOS[tipo].color
		if tipo == PASTO then -- zonas de pasto más seco y más húmedo, en vez de un solo verde
			local n = math.noise(centroB.X / 47, centroB.Z / 47, 5.5) * 1.5
			col = col:Lerp(if TEMA then TEMA.suelo[if n > 0 then 1 else 2] elseif n > 0 then Color3.fromRGB(134, 160, 66) else Color3.fromRGB(66, 122, 62), math.min(0.6, math.abs(n)))
		end
		if textura then
			local material, color = acabado(tipo, col, p.Material)
			if material ~= p.Material then
				p.CustomPhysicalProperties = p.CurrentPhysicalProperties
				p.Material = material
			end
			col = color
			-- Escalones discretos de color, sin ruido fino ni vetas en cada cara.
			local fila = mosaico[(centroB.Z // L) % 16 + 1]
			local grano = string.byte(fila, (centroB.X // L) % 16 + 1) - 49
			tono = 0.99 + grano * contraste
		else
			tono = 0.92 + (math.floor(centroB.X * 7.3 + centroB.Y * 13.7 + centroB.Z * 29.1) % 97) / 97 * 0.12
		end

		p.Color = Color3.new(math.min(1, col.R * tono), math.min(1, col.G * tono), math.min(1, col.B * tono))
		p.Parent = carpeta
		cuenta += 1
		if cuenta % 1000 == 0 then task.wait() end
	end
	-- el suelo del camino se parte en cuadros de 3 studs para que su orilla sea dispareja. No cambia la forma
	local function vestir(pos, tam, tipo)
		local techo = pos.Y + tam.Y / 2
		if (tipo == TIERRA or tipo == PIEDRA) and pielDeLoma(pos.X, techo, pos.Z) then tipo = PASTO end
		-- Picnic: alrededor de la bajada a la cueva, el bloque de hasta arriba es tela; de ahí para abajo, tierra
		if Config.MAPA == "Picnic" and tipo ~= PASTO and tipo ~= CAMINO and techo >= -0.5 and juntoABajada(pos.X, pos.Z)
			and alturas[math.floor(pos.X / B + W / 2) + math.floor(pos.Z / B + W / 2) * W] * B - techo < 4.6 then tipo = PASTO end
		if tipo ~= PASTO and tipo ~= CAMINO or techo < (if contorno then -10 else -0.5) then bloque(pos, tam, tipo) return end
		if tam.X <= L then bloque(pos, tam, tonoSuelo(pos.X, pos.Z)) return end
		local t = {}
		for x = -1, 1, 2 do for z = -1, 1, 2 do table.insert(t, { x * L / 2, z * L / 2, tonoSuelo(pos.X + x * L / 2, pos.Z + z * L / 2) }) end end
		if t[1][3] == t[2][3] and t[2][3] == t[3][3] and t[3][3] == t[4][3] then bloque(pos, tam, t[1][3]) return end
		for _, q in t do bloque(pos + Vector3.new(q[1], 0, q[2]), Vector3.new(L, tam.Y, L), q[3]) end
	end
	local function poner(i, k, c, a, h)
		local pos = Vector3.new((i + a / 2) * L - medio, ALTO * B - (c + h / 2) * L, (k + a / 2) * L - medio)
		vestir(pos, Vector3.new(a, h, a) * L, tipoDe(pos.X, pos.Y, pos.Z))
	end
	local function escalon(i, k, c, a)
		local pos = Vector3.new((i + a / 2) * L - medio, ALTO * B - (c + 0.75) * L, (k + a / 2) * L - medio)
		-- en el Picnic se mira el escalón mismo: un bloque abajo ya es tierra y dejaba parches cafés en el mantel
		vestir(pos, Vector3.new(a, 0.5, a) * L, tipoDe(pos.X, if Config.MAPA == "Picnic" then pos.Y else pos.Y - L, pos.Z))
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
			if i < 0 or k < 0 or i >= W or k >= W or contorno and (i + G > W or k + G > W) then -- lo último cierra la rendija cuando W no es múltiplo de 4
				local x, z = (i + G / 2) * B - medio, (k + G / 2) * B - medio
				local y = if Config.orilla then -4 * L else 0 -- con orilla propia, afuera puede ir bajo el agua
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
	local c = p.Color
	if TEMA and p.Material ~= Enum.Material.Neon and c.G > c.R * 1.02 and c.G > c.B * 1.15 then p.Color = TEMA.seco:Lerp(Color3.new(), math.clamp(0.75 - c.G * 1.1, 0, 0.5)) end -- lo verde se secó
	p.Parent = padre
	return p
end

-- cuánto bajar algo de ese radio para que ninguna orilla quede en el aire en una cuesta
local function asentar(pos, radio, tope)
	local baja = 0
	for n = 0, 7 do
		local a = n * math.pi / 4
		local t = workspace:Raycast(pos + Vector3.new(math.cos(a) * radio, 6, math.sin(a) * radio), Vector3.new(0, -30, 0), rayoPiso)
		if t then baja = math.max(baja, pos.Y - t.Position.Y) end
	end
	return Vector3.new(0, math.min(baja, tope), 0)
end

-- matas, piedritas y restos sueltos que quedaron con una orilla en el aire: bajan hasta tocar, y si el hueco es
-- casi tan alto como ellos, se quitan
local SUELTOS = { Mata = true, Guijarro = true, Resto = true, Piedra = true }
local function apoyar(padre)
	for _, p in padre:GetChildren() do
		if not SUELTOS[p.Name] then continue end
		local s, cf = p.Size / 2, p.CFrame
		local caida = math.abs(cf.RightVector.Y) * s.X + math.abs(cf.UpVector.Y) * s.Y + math.abs(cf.LookVector.Y) * s.Z
		local hueco = 0
		for _, e in { { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 }, { 0, 0 } } do
			local q = cf * Vector3.new(e[1] * s.X * 0.9, -s.Y, e[2] * s.Z * 0.9)
			local t = workspace:Raycast(Vector3.new(q.X, p.Position.Y + 0.05, q.Z), Vector3.new(0, -40, 0), rayoPiso)
			hueco = math.max(hueco, if t then p.Position.Y - caida - t.Position.Y else 40)
		end
		if hueco > caida * 1.3 then p:Destroy() elseif hueco > 0.1 then p.CFrame = cf - Vector3.new(0, hueco, 0) end
	end
end

-- pone una pieza de modelos/ en los dos lados del mapa
local function colocar(nombre, i, k, giro, hundir, material, padre, solo, tam)
	tam = if typeof(tam) == "Vector3" then tam else Vector3.one * (tam or 1)
	local molde = Piezas[nombre]
	for c = 1, if solo then 1 else 2 do
		local pie = Mundo.piso(c, i, k, 1 - ALTO)
		if nombre ~= "TroncoHueco" then pie -= asentar(pie, if nombre == "PastoAlto" then 5 else 9, 5) end
		local base = CFrame.new(pie - Vector3.new(0, hundir, 0)) * CFrame.Angles(0, giro + (if c == 2 then math.pi else 0), 0)
		local grupo = Instance.new("Model")
		grupo.Name = nombre
		for _, d in molde do
			if typeof(d) == "table" then
				parte(grupo, { Size = d[1] * tam, CFrame = base * (d[2] - d[2].Position + d[2].Position * tam), Color = Color3.fromHex(string.format("%06X", d[3])), Material = material, CanCollide = molde.solido, CanQuery = molde.solido })
			end
		end
		if nombre == "TroncoHueco" then -- la pared sobresale de su base en las puntas y por fuera: sin este relleno invisible te atoras debajo al trepar
			for x = -1, 1, 2 do
				parte(grupo, { Size = Vector3.new(9.5, 7, 58) * tam, CFrame = base * CFrame.new(Vector3.new(15.25 * x, 3.5, 0) * tam), Transparency = 1, CanCollide = true, CanQuery = true, CastShadow = false })
			end
		end
		grupo.Parent = padre
	end
end

-- Hongos: el servidor los vuelve sólidos cuando ya está todo puesto, para que lo que se coloca con rayos
-- no caiga sobre un sombrero. Van a "Mundo" para que se puedan trepar
local macizos = {}
function Mundo.endurecerHongos()
	for _, p in workspace.Mapa:GetDescendants() do -- los que pone Nidos
		if p:GetAttribute("Macizo") then table.insert(macizos, p) end
	end
	for _, p in macizos do
		p:SetAttribute("Macizo", nil)
		p.CanCollide, p.CanQuery = true, true
		p.Parent = carpeta
	end
	table.clear(macizos)
end

-- donde el mapa no quiere hierbas ni piedritas (sobre un mantel, por ejemplo)
local function limpio(u, v) return Config.limpio ~= nil and Config.limpio(u, v) end
local function plantas(padre)
	local rng = Random.new(29)
	local function color(a, b) return a:Lerp(b, rng:NextNumber()) end
	-- lugar libre de la superficie; devuelve los dos puntos espejo
	local function lugar(lejosNido)
		local vueltas = 0
		while true do
			vueltas += 1
			assert(vueltas < 20000, "el mapa no tiene dónde poner plantas")
			local i, k = rng:NextNumber(1, W - 2), rng:NextNumber(1, W - 2)
			local a, b = Mundo.piso(1, i, k, 1 - ALTO), Mundo.piso(2, i, k, 1 - ALTO)
			local u, v = diagonal(i, k)
			-- nada tapa la vista de un nido al otro, ni las bocas de los desvíos
			local libre = (math.abs(v) > 10 or math.abs(u) > FRENTE + 10) and math.abs(v) < Config.ORILLA - 2
			if contorno then libre = dentro(i, k) > 2 and enCamino(i, k) < -3 and not (Config.libre and not (Config.libre(u, v) and Config.libre(-u, -v))) end
			for c = 1, 2 do
				local ii, kk = if c == 1 then i else W - 1 - i, if c == 1 then k else W - 1 - k
				if ((a - Config.punto(c, Config.BOCA.i, Config.BOCA.k, 0)) * Vector3.new(1, 0, 1)).Magnitude < lejosNido then libre = false end
				for _, e in Config.ENTRADAS do if math.sqrt((ii - e[1]) ^ 2 + (kk - e[2]) ^ 2) < 8 then libre = false end end
				for _, t in Config.VEREDAS do if alTramo(ii, kk, t[1], t[2]) < 3.6 then libre = false end end
				for _, z in Config.LIBRES or {} do
					local s = if c == 1 then 1 else -1
					if math.sqrt((u * s - z[1]) ^ 2 + (v * s - z[2]) ^ 2) < z[3] then libre = false end
				end
				for n = 1, if contorno then 0 else 3 do if alTramo(ii, kk, Config.PASOS[3][n], Config.PASOS[3][n + 1]) < 5 then libre = false end end -- el tronco
			end			if libre and a.Y > -4 and b.Y > -4 then return { CFrame.new(a), CFrame.new(b) * CFrame.Angles(0, math.pi, 0) }, i, k end
		end
	end	local function giro() return CFrame.Angles(0, rng:NextNumber(0, 2 * math.pi), 0) end
	-- pone un modelo de Piezas; tam lo agranda o achica. Con "tono", el sombrero rojo del hongo toma ese color y brilla por debajo
	local function planta(nombre, base, tam, tono)
		base -= asentar(base.Position, 4 * tam, 5)
		if nombre == "Hongo" and tono and Hongos.tonoExterior(Config.MAPA) then
			return Hongos.exterior(padre, base, tam, Config.MAPA, macizos)
		end
		local grupo = Instance.new("Model")
		grupo.Name = nombre
		for _, d in Piezas[nombre] do
			if typeof(d) == "table" then
				local p = parte(grupo, { Size = d[1] * tam, CFrame = base * (d[2].Rotation + d[2].Position * tam), Color = Color3.fromHex(string.format("%06X", d[3])) })
				if tono then
					local h, sat, v = p.Color:ToHSV()
					if d[3] == 0xFFDEA9 then
						p.Color, p.Material = tono:Lerp(Color3.new(), 0.1), Enum.Material.Neon
					elseif sat > 0.65 then -- los tres pisos del sombrero
						local th, ts, tv = tono:ToHSV()
						p.Color = Color3.fromHSV(th, ts, tv * (v * 0.95))
					end
				end
				if nombre == "Hongo" and d[1].Y > 0.5 then table.insert(macizos, p) end
			end
		end
		grupo.Parent = padre
	end
	-- hongos grandes propios del mapa: { u, v, tamaño, tono }. Van una sola vez
	for n, h in Config.HONGOS or {} do
		local pos = Mundo.piso(1, (W - 1) / 2 + (h[1] + h[2]) / math.sqrt(2), (W - 1) / 2 + (h[1] - h[2]) / math.sqrt(2), 1 - ALTO)
		planta("Hongo", CFrame.new(pos - Vector3.new(0, 1, 0)) * CFrame.Angles(0, n, 0), h[3], h[4])
	end
	for _ = 1, if TEMA then 0 else 5 do -- flores altas como árboles
		local tam, g = rng:NextNumber(0.75, 1.1), giro()
		for _, l in (lugar(50)) do planta("Flor", l * g * CFrame.new(0, -0.4, 0), tam) end
	end
	for n = 1, if TEMA then 0 else 5 do -- grupitos de tréboles
		local _, i, k = lugar(50)
		for m = 1, 3 do
			local a, tam, g = m * 2.1 + rng:NextNumber(), if m == 1 then 0.95 else rng:NextNumber(0.45, 0.7), giro()
			local di, dk = math.cos(a) * 1.3, math.sin(a) * 1.3
			for c = 1, 2 do
				if n % 2 == 1 then planta("Trebol", CFrame.new(Mundo.piso(c, i + di, k + dk, 1 - ALTO) - Vector3.new(0, 0.4, 0)) * CFrame.Angles(0, if c == 2 then math.pi else 0, 0) * g, tam) end
			end
		end
	end
	-- los desvíos se reconocen por sus hongos grandes que brillan y piedras a los lados
	local function entrada(c, i, k, di, dk, ancho, cueva, escala)
		local signo = if c == 1 then 1 else -1
		local lado = Vector3.new(-dk, 0, di).Unit * signo
		local centro = Config.punto(c, i, k, 0)
		local tono = Hongos.tonoExterior(Config.MAPA) or Config.colorDesvio(centro, cueva) -- plantas, foco y luciérnagas del mismo tono
		-- luciérnagas: se ven de lejos y dicen por dónde se entra
		local aire = parte(padre, { Name = "Luciernagas", Size = Vector3.new(26, 20, 26), Transparency = 1, Position = Mundo.piso(c, i, k, 1 - ALTO) + Vector3.new(0, 11, 0) })
		local chispas = Instance.new("ParticleEmitter")
		chispas.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		chispas.Color, chispas.LightEmission, chispas.LightInfluence = ColorSequence.new(tono), 0.5, 0
		chispas.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.3, 1.3), NumberSequenceKeypoint.new(1, 0) })
		chispas.Lifetime, chispas.Rate = NumberRange.new(3, 6), 9
		chispas.Speed, chispas.SpreadAngle = NumberRange.new(0.6, 2), Vector2.new(180, 180)
		chispas.Parent = aire
		for n, s in { -1, 1 } do
			local pie = Config.punto(c, i, k, 0) + lado * s * ancho
			local function piso(x, z)
				local t = workspace:Raycast(pie + Vector3.new(x, 60, z), Vector3.new(0, -120, 0), rayoPiso)
				return if t then t.Position else pie
			end
			planta("Hongo", CFrame.new(piso(0, 0) - Vector3.new(0, 0.4, 0)) * CFrame.Angles(0, n, 0), 0.95 * escala, tono)
			planta("Hongo", CFrame.new(piso(7, 5) - Vector3.new(0, 0.4, 0)) * CFrame.Angles(0, n * 2, 0), 0.55 * escala, tono)
			for m = 1, 3 do
				local tam = rng:NextNumber(1.8, 3.4)
				local donde = piso(math.cos(m * 2.1) * 5, math.sin(m * 2.1) * 5)
				parte(padre, { Name = "Piedra", Size = Vector3.new(tam, tam * 0.8, tam), CFrame = CFrame.new(donde - asentar(donde, tam * 0.7, 4) + Vector3.new(0, tam * 0.2, 0)) * CFrame.Angles(0, m, 0), Color = Color3.fromRGB(104, 100, 98):Lerp(Color3.new(), rng:NextNumber(0, 0.25)) })
			end
			local foco = parte(padre, { Name = "Brillo", Size = Vector3.one, Transparency = 1, Position = piso(0, 0) + Vector3.new(0, 7, 0) })
			local luz = Instance.new("PointLight")
			luz.Color, luz.Range, luz.Brightness = tono:Lerp(Color3.fromRGB(255, 205, 150), 0.45), 30, 1.3
			luz.Parent = foco
		end
	end
	for _, e in Config.ENTRADAS do
		for c = 1, if e.solo then 1 else 2 do entrada(c, e[1], e[2], e[3], e[4], e.ancho or 25, e.cueva, e.tam or 1) end
	end
	-- honguitos que brillan a la orilla de cada vereda, del color del desvío al que llevan
	for _, t in Config.VEREDAS do
		local a, b = Vector2.new(t[1][1], t[1][2]), Vector2.new(t[2][1], t[2][2])
		local dir = (b - a).Unit
		for n = 1, math.floor((b - a).Magnitude / 5) do
			local q = a + dir * (n * 5 - 2) + Vector2.new(-dir.Y, dir.X) * (if n % 2 == 0 then 2 else -2)
			for m = 1, 2 do
				local s, x, z = if m == 1 then 1.15 else rng:NextNumber(0.5, 0.8), rng:NextNumber(-0.35, 0.35), rng:NextNumber(-0.35, 0.35)
				for c = 1, 2 do
					local pos = Mundo.piso(c, q.X + x, q.Y + z, 1 - ALTO)
					local tono = Config.colorDesvio(pos, t.cueva)
					local _, solidas = Hongos.chico(padre, CFrame.new(pos - Vector3.new(0, 0.1, 0)) * CFrame.Angles(0, math.noise(pos.X, pos.Z, 4) * 5, 0), s, tono, Config.MAPA, m == 1)
					if m == 1 then table.move(solidas, 1, #solidas, #macizos + 1, macizos) end
				end
			end
		end
	end
	-- restos de batallas viejas en el campo: patas, cabezas y corazas de las dos colonias
	for _ = 1, 26 do
		local u, v = rng:NextNumber(-11, 11), rng:NextNumber(-6.5, 6.5)
		local suelo = Mundo.piso(1, (W - 1) / 2 + (u + v) / math.sqrt(2), (W - 1) / 2 + (u - v) / math.sqrt(2), 1 - ALTO)
		local tono = Config.COLONIAS[rng:NextInteger(1, 2)].color:Lerp(Color3.fromRGB(38, 30, 28), rng:NextNumber(0.45, 0.7))
		for _, r in { Config.RAMPAS[2] } do -- en la bajada a la cueva quedarían en el aire
			for c = 1, 2 do
				if ((suelo - Config.punto(c, r.b[1], r.b[2], 0)) * Vector3.new(1, 0, 1)).Magnitude < 30 then suelo = nil break end
			end
		end
		if not suelo then continue end
		local base = CFrame.new(suelo - asentar(suelo, 2, 2)) * giro()
		if rng:NextNumber() < 0.4 then
			local t = rng:NextNumber(1.2, 2)
			parte(padre, { Name = "Resto", Size = Vector3.new(t, t * 0.7, t * 1.1), CFrame = base * CFrame.new(0, t * 0.2, 0) * CFrame.Angles(0.3, 0, 0.4), Color = tono })
			parte(padre, { Name = "Resto", Size = Vector3.new(0.3, 0.3, t), CFrame = base * CFrame.new(t * 0.4, t * 0.3, -t * 0.9) * CFrame.Angles(0, 0.4, 0), Color = tono, CastShadow = false })
		end
		for n = 1, rng:NextInteger(1, 3) do
			local l = rng:NextNumber(1.6, 3)
			parte(padre, { Name = "Resto", Size = Vector3.new(0.3, 0.3, l), CFrame = base * CFrame.new(rng:NextNumber(-2.5, 2.5), 0.15, rng:NextNumber(-2.5, 2.5)) * CFrame.Angles(0, n * 1.9, 0), Color = tono, CastShadow = false })
		end
	end
	-- polvo que flota bajo sobre el campo
	for _, p in { { -10, -2 }, { -4, 4 }, { 0, -4 }, { 4, 4 }, { 10, 2 }, { 0, 1 } } do
		local i, k = (W - 1) / 2 + (p[1] + p[2]) / math.sqrt(2), (W - 1) / 2 + (p[1] - p[2]) / math.sqrt(2)
		local nube = parte(padre, { Name = "Polvo", Transparency = 1, Size = Vector3.new(44, 1, 44), Position = Mundo.piso(1, i, k, 1 - ALTO) + Vector3.new(0, 2, 0) })
		local e = Instance.new("ParticleEmitter")
		e.Texture = "rbxasset://textures/particles/smoke_main.dds"
		e.Color = ColorSequence.new(Color3.fromRGB(196, 176, 146))
		e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 10), NumberSequenceKeypoint.new(1, 22) })
		e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.86), NumberSequenceKeypoint.new(0.7, 0.88), NumberSequenceKeypoint.new(1, 1) })
		e.Lifetime, e.Rate = NumberRange.new(7, 11), 1.6
		e.Speed, e.RotSpeed, e.Rotation = NumberRange.new(0.5, 1.5), NumberRange.new(-8, 8), NumberRange.new(0, 360)
		e.Acceleration = Vector3.new(0.5, 0, 0.3)
		e.LightInfluence = 1
		e.Parent = nube
	end	-- pasto bajito en el camino y sus orillas: lo rompe sin tapar la vista
	for _ = 1, if TEMA then 45 else 150 do
		local u, v = rng:NextNumber(-FRENTE, FRENTE), rng:NextNumber(-7, 7)
		if Config.CAMINOS then -- en estos mapas el camino no va recto: se escoge un tramo y se reparte a sus lados
			local r = Config.CAMINOS[rng:NextInteger(1, #Config.CAMINOS)].puntos
			local n, t, s = rng:NextInteger(1, #r - 1), rng:NextNumber(), if rng:NextNumber() < 0.5 then 1 else -1
			u = (r[n][1] + (r[n + 1][1] - r[n][1]) * t + rng:NextNumber(-7, 7)) * s
			v = (r[n][2] + (r[n + 1][2] - r[n][2]) * t + v) * s
		end
		local i, k = (W - 1) / 2 + (u + v) / math.sqrt(2), (W - 1) / 2 + (u - v) / math.sqrt(2)
		local pos = Mundo.piso(1, i, k, 1 - ALTO)
		if pos.Y > -0.5 and not limpio(u, v) and (math.abs(v) > 2.5 or rng:NextNumber() < 0.4) then
			local tono = color(Color3.fromRGB(84, 138, 54), Color3.fromRGB(132, 176, 74))
			for n = 1, 3 do
				local alto = rng:NextNumber(1, 2.4)
				parte(padre, { Name = "Mata", Size = Vector3.new(0.8, alto, 0.4), CFrame = CFrame.new(pos) * CFrame.Angles(0, n * 2.1 + u, 0) * CFrame.new(0, 0, 0.7) * CFrame.Angles(0.3, 0, 0) * CFrame.new(0, alto / 2 - 0.5, 0), Color = tono, CastShadow = false })
			end
		end
	end
	-- piedritas medio enterradas y pasto en la orilla del camino y de las veredas. Con su propio azar,
	-- para no mover las demás plantas
	local suelto, puestas = Random.new(77), 0
	for _ = 1, 2600 do
		if puestas >= (if TEMA then 45 else 110) then break end
		local i, k = suelto:NextNumber(2, W - 3), suelto:NextNumber(2, W - 3)
		local m = enCamino(i, k)
		if m < -0.7 or m > 0.6 then continue end
		local pos = Mundo.piso(1, i, k, 1 - ALTO)
		if math.abs(pos.Y) > 2 or limpio(diagonal(i, k)) then continue end
		puestas += 1
		if puestas % 3 == 0 then
			for _ = 1, suelto:NextInteger(2, 4) do
				local t = suelto:NextNumber(0.6, 1.9)
				local q = pos + Vector3.new(suelto:NextNumber(-2.5, 2.5), 0, suelto:NextNumber(-2.5, 2.5))
				q -= asentar(q, t * 0.6, 2)
				parte(padre, { Name = "Guijarro", Size = Vector3.new(t * 1.25, t * 0.7, t), CFrame = CFrame.new(q + Vector3.new(0, t * 0.12, 0)) * CFrame.Angles(suelto:NextNumber(-0.15, 0.15), suelto:NextNumber(0, 6), 0), CastShadow = false,
					Color = Color3.fromRGB(122, 112, 100):Lerp(Color3.fromRGB(150, 122, 90), suelto:NextNumber()) })
			end
		else
			local tono = Color3.fromRGB(84, 138, 54):Lerp(Color3.fromRGB(140, 172, 74), suelto:NextNumber())
			for n = 1, 4 do
				local alto = suelto:NextNumber(1.2, 3)
				parte(padre, { Name = "Mata", Size = Vector3.new(0.7, alto, 0.35), CFrame = CFrame.new(pos) * CFrame.Angles(0, n * 1.6 + i, 0) * CFrame.new(0, 0, 0.6) * CFrame.Angles(0.35, 0, 0) * CFrame.new(0, alto / 2 - 0.5, 0), Color = tono, CastShadow = false })
			end
		end
	end
	for _, p in Config.PULGONES do -- la casa de los pulgones
		for c = 1, 2 do
			local q = c == 2 and p.gemela or p
			local base = CFrame.new(Mundo.piso(c, q[1], q[2], 1 - ALTO) - Vector3.new(0, 0.4, 0)) * CFrame.Angles(0, if c == 2 then math.pi else 0, 0)
			planta("Trebol", base * CFrame.new(-5, 0, 0), 1.3)
			planta("Trebol", base * CFrame.new(4, 0, 4) * CFrame.Angles(0, 2, 0), 1)
		end
	end
	for _ = 1, 12 do -- matitas
		local tono = color(Color3.fromRGB(85, 140, 50), Color3.fromRGB(140, 180, 75))
		local hojas = {}
		for n = 1, 3 do hojas[n] = { rng:NextNumber(3.5, 8), CFrame.Angles(0, n * 2.1 + rng:NextNumber(), 0) * CFrame.Angles(rng:NextNumber(0.1, 0.4), 0, 0) } end
		for _, l in (lugar(38)) do
			for _, h in hojas do parte(padre, { Name = "Mata", Size = Vector3.new(1, h[1], 0.4), CFrame = l * h[2] * CFrame.new(0, h[1] / 2 - 0.4, 0), Color = tono, CastShadow = false }) end
		end
	end
end

---------------------------------------------------------------- bosque: solo en los mapas nuevos
local function uvPiso(u, v)
	local pos = Mundo.piso(1, (W - 1) / 2 + (u + v) / math.sqrt(2), (W - 1) / 2 + (u - v) / math.sqrt(2), 1 - ALTO)
	return pos
end
-- pone una pieza de Bosque y su gemela girada. "giro" en grados
-- rayo de sol: varias capas de luz que se abren hacia el piso y se desvanecen arriba, con polvo flotando.
-- De noche lo apaga Cielo.lua
local function rayoDeSol(padre, u, v, tam)
	local pie = uvPiso(u, v)
	local caja = parte(padre, { Name = "RayoDeSol", Transparency = 1, Size = Vector3.new(26, 50, 26) * tam, Position = pie + Vector3.new(0, 25 * tam, 0) })
	local function punta(d)
		local a = Instance.new("Attachment")
		a.Position = caja.CFrame:PointToObjectSpace(pie + d)
		a.Parent = caja
		return a
	end
	for n, c in { { 0, 0, 30, 0.86 }, { 5, 3, 16, 0.84 }, { -7, -2, 11, 0.86 }, { 2, -8, 7, 0.82 } } do
		local b = Instance.new("Beam")
		b.Attachment0, b.Attachment1 = punta(Vector3.new(c[1] + 62, 190, c[2] + 34)), punta(Vector3.new(c[1], -1, c[2]) * tam)
		b.FaceCamera, b.Segments = true, 20 -- con un solo tramo no se dibuja lo de en medio
		b.Width0, b.Width1 = c[3] * 0.55 * tam, c[3] * tam
		b.Color = ColorSequence.new(Color3.fromRGB(255, 236, 184))
		b.LightEmission, b.LightInfluence, b.ZOffset = 0.8, 0, n * 0.2
		b.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.45, c[4] + 0.06), NumberSequenceKeypoint.new(0.85, c[4]), NumberSequenceKeypoint.new(1, 1) })
		b.Parent = caja
	end
	local polvo = Instance.new("ParticleEmitter")
	polvo.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	polvo.Color, polvo.LightEmission = ColorSequence.new(Color3.fromRGB(255, 240, 200)), 0.6
	polvo.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 0.5), NumberSequenceKeypoint.new(1, 0) })
	polvo.Lifetime, polvo.Rate = NumberRange.new(4, 8), 10
	polvo.Speed, polvo.SpreadAngle = NumberRange.new(0.3, 1), Vector2.new(180, 180)
	polvo.Parent = caja
end
-- agua poco honda: tablas que no chocan, reflejos claros, espuma justo donde toca la orilla y hojas flotando
local function charco(padre, a)
	local y, azar = a.nivel * B, Random.new(17)
	local function en(u, v, alto) return CFrame.new((u + v) / math.sqrt(2) * B, y + (alto or 0), (u - v) / math.sqrt(2) * B) * CFrame.Angles(0, math.pi / 4, 0) end
	for n = 0, 11 do
		local f = (n + 0.5) / 6 - 1
		local largo = 2 * a.ru * 1.08 * math.sqrt(1 - f ^ 2)
		parte(padre, { Name = "Agua", Size = Vector3.new(a.rv * 1.08 / 6 * B, 0.4, largo * B), CFrame = en(a.u, a.v + a.rv * 1.08 * f), Color = (if a.tono then a.tono[1] else Color3.fromRGB(58, 116, 122)):Lerp(if a.tono then a.tono[2] else Color3.fromRGB(78, 138, 136), math.abs(f)), Transparency = a.transparencia or 0.22, Reflectance = a.brillo or 0.12, CastShadow = false })
	end
	for n = 1, if a.reflejos == false then 0 else 34 do -- reflejos alargados
		local g, r = azar:NextNumber(0, 2 * math.pi), math.sqrt(azar:NextNumber()) * 0.86
		parte(padre, { Name = "Reflejo", Size = Vector3.new(azar:NextNumber(0.5, 1.3), 0.12, azar:NextNumber(3, 11)), CFrame = en(a.u + math.cos(g) * a.ru * r, a.v + math.sin(g) * a.rv * r, 0.18 + n % 5 * 0.02), Color = Color3.fromRGB(168, 208, 198), Transparency = 0.55, CastShadow = false })
	end
	for n = 0, 71, (if a.espumaLigera then 3 else 1) do -- espuma: sale del centro y se detiene donde el piso asoma
		local g = n / 72 * 2 * math.pi
		for r = 0.6, 1.15, 0.02 do
			local u, v = a.u + math.cos(g) * a.ru * r, a.v + math.sin(g) * a.rv * r
			if uvPiso(u, v).Y > y - 0.3 then
				if uvPiso(u, v).Y < y + 8 then
					parte(padre, { Name = "Espuma", Size = Vector3.new(azar:NextNumber(2, 3.4), 0.2, azar:NextNumber(3, 5.5)), CFrame = en(u, v, 0.24 + n % 3 * 0.03), Color = a.espuma or Color3.fromRGB(206, 226, 212), Transparency = if a.espumaLigera then 0.76 else 0.35, CastShadow = false })
				end
				break
			end
		end
	end
	for n = 1, if a.hojas == false then 0 else 7 do -- hojas redondas
		local g, t = n * 0.9 + 0.4, azar:NextNumber(5, 9)
		local base = en(a.u + math.cos(g) * a.ru * 0.78, a.v + math.sin(g) * a.rv * 0.72, 0.42) * CFrame.Angles(0, n, 0)
		for m = 0, 1 do
			parte(padre, { Name = "Nenufar", Size = Vector3.new(t, 0.3, t * 0.62), CFrame = base * CFrame.Angles(0, m * math.pi / 2, 0) + Vector3.new(0, m * 0.03, 0), Color = if n % 2 == 0 then Color3.fromRGB(88, 132, 62) else Color3.fromRGB(110, 150, 70), CastShadow = false })
		end
	end
end
-- detrás de los troncos de la orilla: más troncos y copas, cada fila más pálida, para que no se vea hueco el fondo
local function fondo(padre)
	local azar = Random.new(88)
	for fila = 1, 2 do
		local cuantos = if fila == 1 then 34 else 44
		for n = 1, cuantos do
			local g = (n + azar:NextNumber(-0.3, 0.3)) / cuantos * 2 * math.pi
			local r = 20
			while r < 90 and dentro((W - 1) / 2 + (math.cos(g) + math.sin(g)) * r / math.sqrt(2), (W - 1) / 2 + (math.cos(g) - math.sin(g)) * r / math.sqrt(2)) > -(if fila == 1 then 17 else 27) do r += 1 end
			local x, z = (math.cos(g) + math.sin(g)) * r / math.sqrt(2) * B, (math.cos(g) - math.sin(g)) * r / math.sqrt(2) * B
			local palido, w = Color3.fromRGB(150, 146, 130), azar:NextNumber(26, 44)
			local alto = azar:NextNumber(170, 240)
			local base = CFrame.new(x, 0, z) * CFrame.Angles(0, -g, azar:NextNumber(-0.05, 0.05))
			parte(padre, { Name = "Fondo", Size = Vector3.new(w, alto, w * 0.8), CFrame = base * CFrame.new(0, alto / 2 - 20, 0), Color = Color3.fromRGB(84, 64, 50):Lerp(palido, 0.18 + fila * 0.2), CastShadow = false })
			parte(padre, { Name = "Fondo", Size = Vector3.new(w * 1.7, azar:NextNumber(30, 62), w * 1.5), CFrame = base * CFrame.Angles(0, 0.4, 0) * CFrame.new(w * 0.7, 12, 0), Color = Color3.fromRGB(66, 96, 54):Lerp(palido, fila * 0.2), CastShadow = false })
			parte(padre, { Name = "Fondo", Size = Vector3.new(w * 3.2, azar:NextNumber(34, 54), w * 2.6), CFrame = base * CFrame.Angles(0, 0.7, 0) * CFrame.new(0, alto - 34 + azar:NextNumber(-16, 10), 0), Color = Color3.fromRGB(70, 98, 58):Lerp(palido, 0.05 + fila * 0.2), CastShadow = false })
		end
	end
end
local function sembrar(padre, nombre, u, v, giro, tam, semilla, solo, y)
	if nombre == "RayoDeSol" then return rayoDeSol(padre, u, v, tam or 1) end
	for s = 1, if solo then 1 else 2 do
		local signo = if s == 1 then 1 else -1
		local pos = uvPiso(u * signo, v * signo)
		-- en lo parejo no se hunde: baja solo si una orilla quedaría en el aire
		if y then pos = Vector3.new(pos.X, y, pos.Z) -- a una altura fija: lo que flota en el agua
		else pos -= asentar(pos, Bosque.CATALOGO[nombre].radio * (tam or 1) * 0.5, 3) end
		Bosque.poner(padre, carpeta, nombre, CFrame.new(pos) * CFrame.Angles(0, math.rad(giro) + (if s == 2 then math.pi else 0), 0), { tam = tam, semilla = semilla })
	end
end
local function bosque(padre)
	-- cubos propios del mapa, en studs desde el centro: { tamaño, CFrame, color, choca, transparencia, false = sin sombra }
	local function lejos(u, v) return dentro((W - 1) / 2 + (u + v) / math.sqrt(2), (W - 1) / 2 + (u - v) / math.sqrt(2)) end
	for _, m in if Config.macizos then Config.macizos(lejos) else {} do
		parte(if m[4] then carpeta else padre, { Name = "Macizo", Size = m[1], CFrame = m[2], Color = m[3], CanCollide = m[4], CanQuery = m[4], Transparency = m[5], CastShadow = if m[6] == false then false else nil })
	end
	for _, a in Config.AGUA or {} do if a.antes then charco(padre, a) end end -- antes que lo que flota: la espuma busca la orilla
	for _, d in Config.BOSQUE or {} do sembrar(padre, d[1], d[2], d[3], d[4], d[5], d[6], d.solo, d.y) end
	for _, a in Config.AGUA or {} do if not a.cueva and not a.antes then charco(padre, a) end end
	if not TEMA and Config.FONDO ~= false then fondo(padre) end
	-- la orilla: troncos gigantes afuera de la pared invisible, helechos y hongos altos al pie
	local rng, puestos = Random.new(63), table.clone(Config.APARTADOS or {})
	local function afuera(nombre, cuantos, cerca, lejos, hueco)
		local hay = 0
		for _ = 1, 4000 do
			if hay >= cuantos then break end
			local i, k = rng:NextNumber(-8, W + 7), rng:NextNumber(-8, W + 7)
			local u, v = diagonal(i, k)
			local d = -dentro(i, k)
			if u > 0 or d < cerca or d > lejos then continue end
			local libre = true
			for _, p in puestos do
				if math.sqrt((u - p[1]) ^ 2 + (v - p[2]) ^ 2) < hueco + p[3] or math.sqrt((u + p[1]) ^ 2 + (v + p[2]) ^ 2) < hueco + p[3] then libre = false end
			end
			if not libre then continue end
			hay += 1
			table.insert(puestos, { u, v, hueco })
			-- de frente al mapa: su cara es -Z
			local x, z = u + v, u - v
			sembrar(padre, nombre, u, v, math.deg(math.atan2(x, z)), rng:NextNumber(0.85, 1.15), hay)
		end
	end
	if Config.BORDE then -- la orilla propia del mapa: { pieza, cuántas, distancia mínima y máxima afuera, hueco entre ellas }
		for _, d in Config.BORDE do afuera(d[1], d[2], d[3], d[4], d[5]) end
	elseif TEMA then
		afuera("Mesa", 15, 8, 12, 5)
		afuera("Saguaro", 8, 2.5, 6, 2)
		afuera("Nopal", 7, 2.2, 6, 1.6)
	else
		afuera("TroncoGigante", 13, 7, 11, 5)
		afuera("HongoSombrilla", 6, 2.5, 6, 2)
		afuera("Helecho", 14, 2.2, 6, 1.6)
	end
	-- relleno que se atraviesa: hojas secas, hierba y musgo. Nunca sobre las bajadas
	for nombre, cuantos in if Config.RELLENO then Config.RELLENO elseif TEMA then { Matojo = 9 } else { HojaSeca = 14, Hierba = 20, Musgo = 10 } do
		local azar, hay = Random.new(#nombre * 7), 0
		for _ = 1, 3000 do
			if hay >= cuantos then break end
			local i, k = azar:NextNumber(2, W - 3), azar:NextNumber(2, W - 3)
			local u, v = diagonal(i, k)
			local libre = u < 0 and dentro(i, k) > 2 and math.sqrt((i - Config.BOCA.i) ^ 2 + (k - Config.BOCA.k) ^ 2) > 6
			for c = 1, 2 do
				local r = Config.RAMPAS[2]
				if alTramo(if c == 1 then i else W - 1 - i, if c == 1 then k else W - 1 - k, r.a, r.b) < 5 then libre = false end
			end
			for _, a in Config.AGUA or {} do
				if a.cueva then continue end
				for s = -1, 1, 2 do if ((u * s - a.u) / a.ru) ^ 2 + ((v * s - a.v) / a.rv) ^ 2 < 1.4 then libre = false end end
			end
			-- tampoco encima de troncos y piedras
			if not libre or limpio(u, v) or uvPiso(u, v).Y > 8 or uvPiso(-u, -v).Y > 8 then continue end
			hay += 1
			sembrar(padre, nombre, u, v, azar:NextNumber(0, 360), azar:NextNumber(0.85, 1.2), hay)
		end
	end
end

local function adornos(padre)
	for c, col in Config.COLONIAS do
		local function hongo(i, k, capa, brillo, di, dk)
			local pos = Mundo.piso(c, i + (di or 0), k + (dk or 0), capa)
			-- tamaños variados, sin azar para que los dos nidos salgan iguales
			local n = math.floor(i * 7 + k * 13)
			local copa, solidas = Hongos.grande(padre, CFrame.new(pos) * CFrame.Angles(0, n * 1.3 + (if c == 2 then math.pi else 0), 0), 1.05 + n % 5 * 0.19, brillo)
			table.move(solidas, 1, #solidas, #macizos + 1, macizos)
			local luz = Instance.new("PointLight")
			luz.Color = brillo:Lerp(Color3.new(1, 0.93, 0.82), 0.8)
			luz.Range, luz.Brightness = 40, 1.1
			luz.Parent = copa
		end
		for _, h in { { 3.7, 13.6, 5 }, { 4.8, 6, 5 }, { 11, 3.9, 5 }, { 21.6, 6.4, 5 }, { 21, 9.8, 5 }, { 4.7, 21.4, 5 }, { 9.4, 22.2, 5 } } do			hongo(h[1], h[2], h[3], col.brillo, NI, NK)
		end		for _, h in Config.LUCES_NEUTRALES do hongo(h[1], h[2], h[3], Config.colorDesvio(Config.punto(c, h[1], h[2], h[3]))) end
		for i = 0, 3 do for k = 0, 2 do -- cría y reservas, cada una en su rincón
			parte(padre, { Name = "Huevo", Size = Vector3.new(1.4, 1.4, 2.4), Position = Mundo.piso(c, NI + 5.8 + i * 0.6, NK + 21.2 + k * 0.7, 5) + Vector3.new(0, 0.7, 0), Color = Color3.fromRGB(240, 232, 210) })
			parte(padre, { Name = "Reserva", Size = Vector3.one * 2, Position = Mundo.piso(c, NI + 18.6 + i * 0.6, NK + 5.2 + k * 0.6, 5) + Vector3.new(0, 1, 0), Color = Color3.fromRGB(120, 180, 60) })
		end end
		local rng = Random.new(41)
		for _ = 1, 26 do -- raíces que cuelgan del techo de la sala
			local ang, r = rng:NextNumber(0, 2 * math.pi), rng:NextNumber(1.5, 7.2)
			local desde = Config.punto(c, NI + 10 + math.cos(ang) * r, NK + 10.5 + math.sin(ang) * r, 5)
			local techo = workspace:Raycast(desde, Vector3.new(0, 40, 0), rayoPiso)
			if techo then
				local largo, giro = rng:NextNumber(3, 7), rng:NextNumber(-0.3, 0.3)
				parte(padre, { Name = "Raiz", Size = Vector3.new(0.9, largo, 0.9), CFrame = CFrame.new(techo.Position) * CFrame.Angles(giro, ang, 0) * CFrame.new(0, 0.6 - largo / 2, 0), Color = Color3.fromRGB(112, 82, 56) })
			end
		end
		-- de la última a la primera: Nidos y Crias esperan "Aparicion2" para empezar
		for n = #Config.APARICIONES, 1, -1 do
			local a = Config.APARICIONES[n]
			local s = Instance.new("SpawnLocation")
			s.Name = "Aparicion" .. (if n > 1 then n .. "_" else "") .. c
			s.Anchored, s.CanCollide, s.CanQuery, s.Neutral = true, false, false, true
			s.Transparency, s.Duration = 1, 2
			s.Size = Vector3.new(10, 1, 10)
			local pos, frente = Mundo.piso(c, a.i, a.k, a.capa - 1) + Vector3.new(0, 1, 0), Config.punto(c, a.sale[1], a.sale[2], 0)
			s.CFrame = CFrame.lookAt(pos, Vector3.new(frente.X, pos.Y, frente.Z)) -- mirando hacia la salida
			s.Parent = padre
		end
	end
	plantas(padre)
	if Bosque then bosque(padre) end
	-- las piezas sólidas van en "Mundo" para que los rayos las vean como pared
	for _, p in Config.PIEZAS do
		local solido = Piezas[p[1]].solido
		colocar(p[1], p[2], p[3], math.rad(p[4]), if solido then 1.2 else 0.5, Enum.Material.SmoothPlastic, if solido then carpeta else padre, p.solo, p.tam)
	end
	local lado = W * B
	if contorno then -- una pared invisible por cada lado de la orilla, dos bloques afuera
		local vuelta = 0
		for n, a in contorno do
			local b = contorno[n % #contorno + 1]
			vuelta += a[1] * b[2] - b[1] * a[2]
		end
		vuelta = math.sign(vuelta)
		for n, a in contorno do
			local b, previo, luego = contorno[n % #contorno + 1], contorno[(n - 2) % #contorno + 1], contorno[(n + 1) % #contorno + 1]
			local x, z = b[1] - a[1], b[2] - a[2]
			local l = math.sqrt(x * x + z * z)
			x, z = x / l, z / l
			-- en las esquinas que salen se alarga para que no quede rendija; en las que entran, no
			local function sale(p, q, r) return ((q[1] - p[1]) * (r[2] - q[2]) - (q[2] - p[2]) * (r[1] - q[1])) * vuelta > 0 end
			local s0, s1 = if sale(previo, a, b) then -4 else 0, l + (if sale(a, b, luego) then 4 else 0)
			local function en(s)
				local u, v = a[1] + x * s + z * 2 * vuelta, a[2] + z * s - x * 2 * vuelta
				return Vector3.new((u + v) / math.sqrt(2) * B, 77, (u - v) / math.sqrt(2) * B) -- empieza en y = -6: más abajo partiría los hormigueros, que se salen de la orilla
			end
			local p, q = en(s0), en(s1)
			parte(padre, { Name = "Borde", Transparency = 1, CanCollide = true, CollisionGroup = if Config.MARCHA then "Orilla" else nil, Size = Vector3.new(4, 166, (q - p).Magnitude), CFrame = CFrame.lookAt(p:Lerp(q, 0.5), q) })
			-- donde un cauce cruza la orilla, el piso queda abajo de esa pared: ahí se baja hasta el fondo, o se salen por debajo
			local desde, fondo
			for s = s0, s1 + 1 do
				local bajo = 0
				if s <= s1 then
					local r = en(s)
					for x = -1, 1 do for z = -1, 1 do -- también los vecinos: la pared mide 4 studs de ancho y va en diagonal
						local i, k = math.floor(r.X / B + W / 2) + x, math.floor(r.Z / B + W / 2) + z
						if i >= 0 and k >= 0 and i < W and k < W then bajo = math.min(bajo, alturas[i + k * W] * B) end
					end end
				end
				if bajo < -5.5 then
					desde, fondo = desde or s, math.min(fondo or 0, bajo)
				elseif desde then
					local c, d = en(math.max(s0, desde - 1)), en(math.min(s1, s))
					local centro = Vector3.new((c.X + d.X) / 2, (fondo - 8) / 2, (c.Z + d.Z) / 2)
					parte(padre, { Name = "Borde", Transparency = 1, CanCollide = true, Size = Vector3.new(4, 4 - fondo, (d - c).Magnitude), CFrame = CFrame.lookAt(centro, centro + d - c) })
					desde, fondo = nil, nil
				end
			end
		end
	end
	for _, s in if contorno then {} else { -1, 1 } do -- paredes invisibles a los lados
		local v = s * (Config.ORILLA + 2) * B / math.sqrt(2)
		parte(padre, { Name = "Borde", Transparency = 1, CanCollide = true, Size = Vector3.new(4, 240, lado * 1.5), CFrame = CFrame.new(v, 40, -v) * CFrame.Angles(0, math.pi / 4, 0) })
	end	for _, d in { Vector3.new(1, 0, 0), Vector3.new(-1, 0, 0), Vector3.new(0, 0, 1), Vector3.new(0, 0, -1) } do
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
	rampas(mapa)
	adornos(mapa)
	apoyar(mapa)
	Cuevas.vestir(mapa, carpeta, hondoPoza)
	return n
end
-- junta los cubos vecinos: misma forma, menos piezas. Va al final, cuando Nidos ya pintó y todo está colocado
local fundido = false
function Mundo.fundir()
	if fundido or Config.TERRENO ~= "mixto" then return end
	fundido = true
	return Fusion.unir(carpeta, rejilla, if contorno or Config.dentro then function(p) return -dentro(p.X / B + W / 2 - 0.5, p.Z / B + W / 2 - 0.5) end else nil)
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
