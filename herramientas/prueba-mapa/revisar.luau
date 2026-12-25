-- ¿el túnel de la araña sirve? Un cuerpo del tamaño de cada forma camina por cuadritos de 1.5 studs, siempre bajo tierra
do
local Config = require(game.ReplicatedStorage.Config)
local mundo, G, L = workspace.Mundo, 12, 1.5
local fl, ab = math.floor, math.abs
local function choca(c, tam, floja)
	local h = tam / 2
	for x = fl((c.X - h.X) / G), fl((c.X + h.X) / G) do for y = fl((c.Y - h.Y) / G), fl((c.Y + h.Y) / G) do for z = fl((c.Z - h.Z) / G), fl((c.Z + h.Z) / G) do
		for p in rejilla[clave(x, y, z)] or {} do
			if not p.d.CanCollide or not floja and p.d.Name == "Floja" or not bajo(p, mundo) then continue end
			local q, s = contra(p.d.CFrame, c - p.d.CFrame.p), p.d.Size / 2
			-- la caja del cuerpo vista desde la pieza
			local m = p.d.CFrame
			local r = v3(ab(m.x.X) * h.X + ab(m.x.Y) * h.Y + ab(m.x.Z) * h.Z, ab(m.y.X) * h.X + ab(m.y.Y) * h.Y + ab(m.y.Z) * h.Z, ab(m.z.X) * h.X + ab(m.z.Y) * h.Y + ab(m.z.Z) * h.Z)
			if ab(q.X) < s.X + r.X - 0.01 and ab(q.Y) < s.Y + r.Y - 0.01 and ab(q.Z) < s.Z + r.Z - 0.01 then return true end
		end
	end end end
	return false
end
-- pasos de "desde" a "hasta" sin subir de "techo", o nil si no hay por dónde. Prueba primero lo que acerca más
local function camino(desde, hasta, tam, floja, techo)
	local visto, colas, f = {}, {}, 0
	local mx, my, mz = hasta.X / L, hasta.Y / L, hasta.Z / L
	local function meter(x, y, z, pasos)
		local n = pasos + fl(ab(x - mx) + ab(y - my) + ab(z - mz))
		colas[n] = colas[n] or {}
		table.insert(colas[n], { x, y, z, pasos })
		f = math.min(f, n)
	end
	local x, y, z = fl(desde.X / L + 0.5), fl(desde.Y / L + 0.5), fl(desde.Z / L + 0.5)
	visto[clave(x, y, z)] = true
	meter(x, y, z, 0)
	while f < 3000 do
		local q = colas[f] and table.remove(colas[f])
		if not q then f += 1 continue end
		if (v3(q[1], q[2], q[3]) * L - hasta).Magnitude < 6 then return q[4] end
		for _, d in { { 1, 0, 0 }, { -1, 0, 0 }, { 0, 1, 0 }, { 0, -1, 0 }, { 0, 0, 1 }, { 0, 0, -1 } } do
			local a, b, c = q[1] + d[1], q[2] + d[2], q[3] + d[3]
			local k = clave(a, b, c)
			if visto[k] or b * L > techo then continue end
			visto[k] = true
			if not choca(v3(a, b, c) * L, tam, floja) then meter(a, b, c, q[4] + 1) end
		end
	end
	return nil
end
-- rutas de los bots: cada tramo se camina en línea recta. Dice cuánto de más hay que rodear
for n, r in Config.PASOS do
	local puntos, malos = { Config.RUTA_SALIDA[4] }, {}
	for _, q in ipairs(r) do table.insert(puntos, q) end
	local peor = 1
	for c = 1, 2 do
		for m = 1, #puntos do
			local a, b = Config.punto(c, puntos[m][1], puntos[m][2], 0), if m < #puntos then Config.punto(c, puntos[m + 1][1], puntos[m + 1][2], 0) else Config.punto(3 - c, puntos[1][1], puntos[1][2], 0)
			for f, e in { 1, 2.2 } do
				local tam = v3(2 * e, e, 2 * e)
				-- del piso a un cuerpo de alto, donde ya no choque
				local function parado(p)
					local prm = RaycastParams.new()
					prm.FilterDescendantsInstances = { mundo }
					local t = workspace:Raycast(p + v3(0, 10, 0), v3(0, -60, 0), prm)
					local y = if t then t.Position.Y else 0
					for sube = 1, 8 do
						local q = v3(p.X, y + e * 0.5 + sube, p.Z)
						if not choca(q, tam, true) then return q end
					end
					return nil
				end
				local pa, pb = parado(a), parado(b)
				local pasos = pa and pb and camino(pa, pb, tam, true, 12)
				local d = b - a
				local recto = (ab(d.X) + ab(d.Z)) / L
				if not pasos or pasos > recto * 1.35 + 10 then table.insert(malos, ("lado %d tramo %d %s: %s pasos, recto %d"):format(c, m, if f == 1 then "Obrera" else "Supermajor", tostring(pasos), recto)) end
			end
		end
	end
	print("# ruta " .. n .. (if #malos == 0 then " bien" else " REVISAR " .. table.concat(malos, "; ")))
end
for c = 1, 2 do
	local function en(q, y) return Config.punto(c, q[1], q[2], 5) + v3(0, y or 3, 0) end
	local T = Config.TIERRA_FLOJA.tunel
	local cueva = Config.punto(c, Config.CAMARAS.cueva.i, Config.CAMARAS.cueva.k, 5) + v3(0, 3, 0)
	local desp = Config.punto(c, Config.CAMARAS.despensa.i, Config.CAMARAS.despensa.k, 5) + v3(0, 3, 0)
	local afuera = Config.punto(c, Config.RUTA_SALIDA[4][1], Config.RUTA_SALIDA[4][2], 0) + v3(0, 5, 0) -- frente al nido
	local partes = {}
	for f, e in { 1, 1.4, 1.7, 2.2 } do
		local tam = v3(2 * e, e, 2 * e)
		table.insert(partes, ("%s: baja %s, con tierra %s, sin tierra %s"):format(({ "Obrera", "Soldado", "Major", "Supermajor" })[f], tostring(camino(afuera, cueva, tam, true, 12)), tostring(camino(cueva, desp, tam, true, -12)), tostring(camino(cueva, desp, tam, false, -12))))
	end
	print("# tunel " .. c .. " | " .. table.concat(partes, " | "))
	-- hueco libre en la salida, visto de frente: ancho y alto en studs, a varias distancias hacia el túnel
	local s, e = en(T.sale), en(T.estrecho)
	local dir = (s - e) * v3(1, 0, 1)
	dir = dir.Unit
	local lado, anchos = v3(-dir.Z, 0, dir.X), {}
	for d = -18, 18, 3 do
		local p = s + dir * d
		if choca(p, v3(1, 1, 1), false) then table.insert(anchos, d .. ":lleno") continue end
		local a, b, w, k = 0, 0, 0, 0
		while a < 40 and not choca(p + lado * (a + 0.5), v3(0.5, 2, 0.5), false) do a += 0.5 end
		while b < 40 and not choca(p - lado * (b + 0.5), v3(0.5, 2, 0.5), false) do b += 0.5 end
		while w < 40 and not choca(p + v3(0, w + 0.5, 0), v3(1, 0.5, 1), false) do w += 0.5 end
		while k < 40 and not choca(p - v3(0, k + 0.5, 0), v3(1, 0.5, 1), false) do k += 0.5 end
		table.insert(anchos, ("%d:%gx%g"):format(d, a + b, w + k))
	end
	print("# boca " .. c .. " (studs hacia la despensa: ancho x alto) " .. table.concat(anchos, "  "))
	local g = mundo.TierraFloja["tunel" .. c]
	print("# tierra " .. c .. " terrones " .. #g:GetChildren() .. ", rocas " .. #mundo.Estrechos:GetChildren())
end
end
-- La cueva de la araña: cuánta tierra le queda de techo, y si se puede pasar de una bajada a la otra sin acercarse a ella
do
local Config = require(game.ReplicatedStorage.Config)
local filtro = RaycastParams.new()
filtro.FilterDescendantsInstances = { workspace.Mundo }
local B, R = Config.BLOQUE, math.sqrt(2)
local delgado, donde, corto, dondeCorto, celdas = 99, "", 99, "", 0
for u = -17, 17, 0.5 do for v = -12, 12, 0.5 do
	local x, z = (u + v) / R * B, (u - v) / R * B
	local piso = workspace:Raycast(v3(x, -30, z), v3(0, -12, 0), filtro)
	local techo = workspace:Raycast(v3(x, -30, z), v3(0, 29, 0), filtro)
	if not techo or not piso or piso.Position.Y > -31 then continue end
	local suelo = workspace:Raycast(v3(x, 60, z), v3(0, -90, 0), filtro)
	celdas += 1
	local g = suelo.Position.Y - techo.Position.Y
	if g > 0.1 and g < delgado then delgado, donde = g, ("u %g v %g"):format(u, v) end
end end
print(("# cueva: techo más delgado %.1f studs en %s, piso %d m"):format(delgado, donde, celdas))
-- rodeo: pasos de 1.5 studs en plano, del pie de una bajada al de la otra
local L = 1.5
for _, prueba in { { 0, 3 }, { 28, 3 }, { 28, 6 }, { 28, 8 }, { 28, 10 } } do -- { distancia a la araña, aire que se pide a cada lado }
	local lejos, aire = prueba[1], prueba[2]
	local a, b = Config.punto(1, Config.RAMPAS[2].a[1], Config.RAMPAS[2].a[2], 0), Config.punto(2, Config.RAMPAS[2].a[1], Config.RAMPAS[2].a[2], 0)
	local dir = (Config.punto(1, Config.RAMPAS[2].b[1], Config.RAMPAS[2].b[2], 0) - a) * v3(1, 0, 1)
	a, b = a - dir.Unit * 9, b + dir.Unit * 9
	local cola, visto, n, pasos = { { math.round(a.X / L), math.round(a.Z / L), 0 } }, {}, 1, nil
	while cola[n] do
		local q = cola[n]
		n += 1
		local p = v3(q[1] * L, 0, q[2] * L)
		if (p - b * v3(1, 0, 1)).Magnitude < 5 then pasos = q[3] break end
		for _, d in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
			local i, k = q[1] + d[1], q[2] + d[2]
			local w = v3(i * L, 0, k * L)
			if visto[i * 1000 + k] or w.Magnitude < lejos or w.Magnitude > 110 then continue end
			visto[i * 1000 + k] = true
			-- cabe una Supermajor si hay aire a los lados y arriba
			local libre = workspace:Raycast(v3(w.X, -31, w.Z), v3(0, 5, 0), filtro) == nil
			for _, e in { v3(aire, 0, 0), v3(-aire, 0, 0), v3(0, 0, aire), v3(0, 0, -aire) } do libre = libre and workspace:Raycast(v3(w.X, -31, w.Z), e, filtro) == nil end
			if libre then table.insert(cola, { i, k, q[3] + 1 }) end
		end
	end
	print(("# rodeo a %d studs de la araña, con %d libres a cada lado: %s"):format(lejos, aire, if pasos then pasos .. " pasos" else "NO se puede"))
end
end
