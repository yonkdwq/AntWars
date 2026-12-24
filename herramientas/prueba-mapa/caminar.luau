-- ¿dónde se atoran las hormigas? Un cuerpo del tamaño de cada forma camina con las mismas reglas del juego
-- (Config.subida y Config.cuesta) y se anota dónde deja de avanzar y hacia cuántos lados puede salir de ahí.
-- PUNTOS (opcional) = lista de { x, z } en studs: solo se camina cerca de ellos. PARTE, PARTES = reparto entre procesos
do
local Config = require(game.ReplicatedStorage.Config)
local mundo, G = workspace.Mundo, 12
local fl, ab, max, min = math.floor, math.abs, math.max, math.min
local filtro = RaycastParams.new()
filtro.FilterDescendantsInstances = { mundo }
local enMundo = {}
for _, p in mundo:GetDescendants() do if p.d.CanCollide then enMundo[p] = true end end
-- la pared invisible de la orilla
for _, p in workspace.Mapa:GetDescendants() do if p.d.Name == "Borde" then enMundo[p] = true end end
local bordes = {}
for p in enMundo do if p.d.Name == "Borde" then table.insert(bordes, p) end end

local function rayo(o, d) return workspace:Raycast(o, d, filtro) end
-- cuánto hay que empujar la caja (centro c, ejes x y z, mitades hx hy hz) para sacarla de la pieza, o nil
local function empuje(c, ex, ey, ez, hx, hy, hz, p)
	local m, s = p.d.CFrame, p.d.Size / 2
	local d = c - m.p
	local mejor, eje
	local function prueba(a)
		local l = a.Magnitude
		if l < 1e-3 then return true end
		a = a / l
		local q = a:Dot(d)
		local r = ab(a:Dot(ex)) * hx + ab(a:Dot(ey)) * hy + ab(a:Dot(ez)) * hz + ab(a:Dot(m.x)) * s.X + ab(a:Dot(m.y)) * s.Y + ab(a:Dot(m.z)) * s.Z
		local falta = r - ab(q)
		if falta <= 0.001 then return false end
		if not mejor or falta < mejor - 0.001 then mejor, eje = falta, if q < 0 then -a else a end
		return true
	end
	for _, a in { m.x, m.y, m.z, ex, ey, ez } do if not prueba(a) then return nil end end
	if ab(m.y.Y) < 0.999 or ab(m.x:Dot(ex)) < 0.999 and ab(m.x:Dot(ez)) < 0.999 then
		for _, a in { m.x, m.y, m.z } do for _, b in { ex, ey, ez } do if not prueba(a:Cross(b)) then return nil end end end
	end
	return mejor, eje
end
local function cerca(c, r)
	local lista = {}
	for x = fl((c.X - r) / G), fl((c.X + r) / G) do for y = fl((c.Y - r) / G), fl((c.Y + r) / G) do for z = fl((c.Z - r) / G), fl((c.Z + r) / G) do
		for p in rejilla[clave(x, y, z)] or {} do if enMundo[p] then lista[p] = true end end
	end end end
	for _, p in bordes do lista[p] = true end
	return lista
end
local DT = 1 / 30
local function nuevo(pos, e) return { p = pos, v = v3(), e = e } end
-- un cuadro caminando hacia "dir"
local function paso(w, dir, vel)
	local e = w.e
	w.raiz = w.raiz or {}
	w.raiz.Position = w.p
	local sube = Config.subida(w.raiz, dir, e, filtro)
	local vy = w.v.Y
	local v
	if sube then v = v3(dir.X * vel, sube, dir.Z * vel)
	else
		v = Config.cuesta(w.raiz, dir, e, vel, filtro)
		if not v then
			local lado, alto = v3(-dir.Z, 0, dir.X), nil
			for _, q in { v3(), dir * e, dir * -e, lado * 0.9 * e, lado * -0.9 * e } do
				local t = rayo(w.p + q, v3(0, -1.75 * e - 0.2, 0))
				if t and t.Normal.Y > 0.02 then alto = max(alto or -math.huge, t.Position.Y) end
			end
			vy = if alto and vy < 6 then math.clamp((alto + 1.5 * e - w.p.Y) * 12, -20, 20) else vy - 196.2 * DT
			v = v3(dir.X * vel, max(vy, -90), dir.Z * vel)
		end
	end
	local ex, ey, ez = v3(-dir.Z, 0, dir.X), v3(0, 1, 0), dir
	local lista = cerca(w.p, 2 * e + 4)
	local n = math.ceil(v.Magnitude * DT / 0.6)
	w.toca = nil
	for _ = 1, n do
		w.p += v * (DT / n)
		for _ = 1, 4 do
			local peor, eje, quien = 0.002, nil, nil
			for p in lista do
				local f, a = empuje(w.p, ex, ey, ez, e, e / 2, 1.1 * e, p)
				if f and f > peor then peor, eje, quien = f, a, p end
			end
			if not eje then break end
			w.p += eje * peor
			local dentro = v:Dot(eje)
			if dentro < 0 then v -= eje * dentro end
			if eje.Y < 0.7 then w.toca = quien end
		end
	end
	w.v = v
end
local function libre(c, e)
	for p in cerca(c, 2 * e) do if empuje(c, v3(1), v3(0, 1), v3(0, 0, 1), e, e / 2, 1.1 * e, p) then return false end end
	return true
end
local VEL = { 29, 24 }
local function hacia(n, de) local a = 2 * math.pi * n / de return v3(math.cos(a), 0, math.sin(a)) end
local W = Config.ANCHO * Config.BLOQUE / 2
local function dentroMapa(x, z)
	-- media vuelta basta: el otro lado es igual, salvo lo que va una sola vez, que cae en las dos mitades
	local dentro = false
	local c, R2, B = Config.CONTORNO, math.sqrt(2), Config.BLOQUE
	local u, v = (x + z) / R2 / B, (x - z) / R2 / B
	for n, a in c do
		local b = c[n % #c + 1]
		if (a[2] > v) ~= (b[2] > v) and u < (b[1] - a[1]) * (v - a[2]) / (b[2] - a[2]) + a[1] then dentro = not dentro end
	end
	return dentro
end
local grupos, caminatas = {}, 0
local PASO = PASO_REJILLA or 14
local function probar(x, z, f)
	local e = ({ 1, 2.2 })[f]
	local t = rayo(v3(x, 14, z), v3(0, -40, 0))
	if not t or t.Position.Y < -12 then return end
	local inicio = t.Position + v3(0, 1.7 * e, 0)
	if not libre(inicio, e) then return end
	for d = 1, 8 do
		local w, dir = nuevo(inicio, e), hacia(d + 0.37, 8)
		caminatas += 1
		local marca = w.p
		for n = 1, 30 * (if PUNTOS then 3 else 5) do
			paso(w, dir, VEL[f])
			if n % 30 == 0 then
				if (w.p - marca).Magnitude < 1.5 then
					local salidas, mejor = 0, 0
					for s = 1, 12 do
						local q = nuevo(w.p, e)
						for _ = 1, 45 do paso(q, hacia(s, 12), VEL[f]) end
						local l = ((q.p - w.p) * v3(1, 0, 1)).Magnitude
						mejor = max(mejor, l)
						if l > 8 then salidas += 1 end
					end
					local k = f .. ":" .. fl(w.p.X / 8) .. ":" .. fl(w.p.Z / 8)
					local g = grupos[k]
					if not g then g = { f = f, n = 0, salidas = 99 } grupos[k] = g end
					g.n += 1
					if salidas < g.salidas then g.salidas, g.p, g.dir, g.toca, g.mejor = salidas, w.p, dir, w.toca, mejor end
					break
				end
				marca = w.p
			end
		end
	end
end
local turno = 0
local function reparte(x, z)
	turno += 1
	if turno % (PARTES or 1) ~= (PARTE or 0) then return end
	for f = 1, 2 do probar(x, z, f) end
end
if TRAMOS then -- { x, z, x, z, ... }: camina de punto en punto y dice hasta dónde llega cada forma
	for n, q in TRAMOS do
		if (n - 1) % (PARTES or 1) ~= (PARTE or 0) then continue end
		for f, e in { 1, 1.4, 1.7, 2.2 } do
			local t = rayo(v3(q[1], 14, q[2]), v3(0, -40, 0))
			local w, llega, alto = nuevo(t.Position + v3(0, 1.7 * e, 0), e), true, -99
			for m = 3, #q, 2 do
				local meta, cuadros = v3(q[m], 0, q[m + 1]), 0
				while true do
					local d = (meta - w.p) * v3(1, 0, 1)
					if d.Magnitude < 3 then break end
					cuadros += 1
					if cuadros > 240 then llega = false break end
					paso(w, d.Unit, Config.FORMAS[f].velocidad)
					alto = max(alto, w.p.Y)
				end
				if not llega then break end
			end
			print(("# tramo %d %s: %s, termina en (%.0f, %.1f, %.0f), lo más alto %.1f%s"):format(n, Config.FORMAS[f].nombre, if llega then "llega" else "NO LLEGA", w.p.X, w.p.Y, w.p.Z, alto,
				if not llega and w.toca then (" contra %s %.1fx%.1fx%.1f"):format(w.toca.d.Name, w.toca.d.Size.X, w.toca.d.Size.Y, w.toca.d.Size.Z) else ""))
		end
	end
elseif PUNTOS then
	for _, q in PUNTOS do for a = -12, 12, 6 do for b = -12, 12, 6 do reparte(q[1] + a, q[2] + b) end end end
else
	for x = -W, W, PASO do for z = -W, W, PASO do if dentroMapa(x, z) then reparte(x, z) end end end
end
local lista = {}
for _, g in grupos do table.insert(lista, g) end
table.sort(lista, function(a, b) return a.salidas < b.salidas end)
for _, g in lista do
	if g.salidas > (if PUNTOS then 12 else 6) then continue end
	local q, R2 = g.p, math.sqrt(2)
	local t = g.toca
	print(("# atorada %s (%d, %d, %d) u %.1f v %.1f salidas %d/12 (%.0f studs) veces %d contra %s %s"):format(if g.f == 1 then "Obrera" else "Supermajor", q.X, q.Y, q.Z, (q.X + q.Z) / R2 / 6, (q.X - q.Z) / R2 / 6, g.salidas, g.mejor, g.n,
		if t then t.d.Name .. "/" .. t.padre.d.Name else "nada", if t then ("%.1fx%.1fx%.1f en y %.1f"):format(t.d.Size.X, t.d.Size.Y, t.d.Size.Z, t.d.CFrame.p.Y) else ""))
end
print("# caminatas " .. caminatas)
end
