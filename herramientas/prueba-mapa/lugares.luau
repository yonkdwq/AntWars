-- ¿dónde nacen los bichos y es justo? Camina por la superficie desde cada nido en cuadros de 3 studs y dice, para cada lugar:
-- si nace sobre el piso, qué tan lejos queda de cada colonia, cuánto espacio libre tiene y qué otro bicho tiene más cerca.
-- TODOS = true escribe además todos los lugares posibles, sobre tierra, del lado de la colonia 1 ("L u v y suyo enemigo libre")
do
local Config, Mundo = require(game.ReplicatedStorage.Config), require(game.ServerScriptService.Mundo)
local fl, ab, R2, L = math.floor, math.abs, math.sqrt(2), 3
local filtro = RaycastParams.new()
filtro.FilterDescendantsInstances = { workspace.Mundo }
local function rayo(o, d) return workspace:Raycast(o, d, filtro) end
local function adentro(p)
	for q in rejilla[clave(fl(p.X / G), fl(p.Y / G), fl(p.Z / G))] or {} do
		if not q.d.CanCollide or not q.d.CanQuery or not bajo(q, workspace.Mundo) then continue end
		local c, s = contra(q.d.CFrame, p - q.d.CFrame.p), q.d.Size / 2
		if ab(c.X) < s.X and ab(c.Y) < s.Y and ab(c.Z) < s.Z then return true end
	end
	return false
end
local function uv(p) return (p.X + p.Z) / R2 / 6, (p.X - p.Z) / R2 / 6 end
local C = Config.CONTORNO
local function orilla(u, v) -- bloques hasta el límite del mapa, negativo afuera
	if not C then return Config.ORILLA - ab(v) end
	local pts, si, menor = {}, false, 99
	for s = 1, -1, -2 do for _, q in C do table.insert(pts, { q[1] * s, q[2] * s }) end end
	for n, a in pts do
		local b = pts[n % #pts + 1]
		if (a[2] > v) ~= (b[2] > v) and u < (b[1] - a[1]) * (v - a[2]) / (b[2] - a[2]) + a[1] then si = not si end
		local x, y = b[1] - a[1], b[2] - a[2]
		local t = math.clamp(((u - a[1]) * x + (v - a[2]) * y) / (x * x + y * y), 0, 1)
		menor = math.min(menor, math.sqrt((u - a[1] - x * t) ^ 2 + (v - a[2] - y * t) ^ 2))
	end
	return if si then menor else -menor
end
local W = fl(Config.ANCHO * 6 / 2 / L)
local cel = {}
for i = -W, W do for k = -W, W do
	local l, y = {}, 40
	if orilla(uv(v3(i * L, 0, k * L))) > 0 then
		for _ = 1, 5 do
			local t = rayo(v3(i * L, y, k * L), v3(0, -9 - y, 0))
			if not t then break end
			if not rayo(t.Position + v3(0, 0.1, 0), v3(0, 3, 0)) then table.insert(l, { i = i, k = k, y = t.Position.Y }) end
			y = t.Position.Y - 0.5
			while y > -9 and adentro(v3(i * L, y, k * L)) do y -= 1 end
			if y <= -8 then break end
		end
	end
	cel[i * 1000 + k] = l
end end
local function camino(desde)
	local b, mn = nil, 99
	for di = -2, 2 do for dk = -2, 2 do for _, c in cel[(fl(desde.X / L + 0.5) + di) * 1000 + fl(desde.Z / L + 0.5) + dk] or {} do
		local d = (v3(c.i * L, c.y, c.k * L) - desde).Magnitude
		if d < mn then b, mn = c, d end
	end end end
	local D, cubos, f, tope = { [b] = 0 }, { [0] = { b } }, 0, 0
	while f <= tope do
		local lista, j = cubos[f], 1
		while lista and j <= #lista do
			local c = lista[j]
			j += 1
			if fl(D[c]) ~= f then continue end
			for di = -1, 1 do for dk = -1, 1 do
				if di == 0 and dk == 0 then continue end
				for _, e in cel[(c.i + di) * 1000 + c.k + dk] or {} do
					local dy = e.y - c.y
					if dy > 5 or dy < -14 then continue end
					local nd = D[c] + math.sqrt(di * di + dk * dk) * L + math.max(0, dy) * 0.9
					if D[e] and D[e] <= nd + 0.01 then continue end
					local yy = math.max(c.y, e.y) + 1.6
					if rayo(v3(c.i * L, yy, c.k * L), v3(di * L, 0, dk * L)) then continue end
					if dy < -0.5 and rayo(v3(e.i * L, yy, e.k * L), v3(0, -(yy - e.y - 0.3), 0)) then continue end
					if dy > 0.5 and rayo(v3(c.i * L, c.y + 0.5, c.k * L), v3(0, yy - c.y - 0.5, 0)) then continue end
					D[e] = nd
					local n = fl(nd)
					cubos[n] = cubos[n] or {}
					table.insert(cubos[n], e)
					tope = math.max(tope, n)
				end
			end end
		end
		f += 1
	end
	return D
end
local boca, D = Config.RUTA_SALIDA[3], {}
for c = 1, 2 do D[c] = camino(rayo(Config.punto(c, boca[1], boca[2], 0) + v3(0, 12, 0), v3(0, -40, 0)).Position) end
local function lejos(d, q)
	local mn
	for di = -2, 2 do for dk = -2, 2 do for _, c in cel[(fl(q.X / L + 0.5) + di) * 1000 + fl(q.Z / L + 0.5) + dk] or {} do
		if d[c] and ab(c.y - q.Y) < 4 then
			local e = d[c] + (v3(c.i * L, q.Y, c.k * L) - q).Magnitude
			if not mn or e < mn then mn = e end
		end
	end end end
	return mn or 9999
end
-- de 24 puntos alrededor (el paseo del bicho), a cuántos llega sin pared ni hoyo
local function libre(q)
	local n = 0
	for a = 0, 11 do for _, r in { 4, 9 } do
		local d = v3(math.cos(a / 6 * math.pi) * r, 0, math.sin(a / 6 * math.pi) * r)
		local t = rayo(q + d + v3(0, 5, 0), v3(0, -30, 0))
		if not rayo(q + v3(0, 4, 0), d) and t and ab(t.Position.Y - q.Y) < 3.6 then n += 1 end
	end end
	return n
end
local casas = {}
local function mete(que, c, p) table.insert(casas, { que = que, c = c, q = (Mundo.suelo or Mundo.piso)(c, p[1], p[2], p[3]) }) end
for que, lista in { escarabajo = Config.ESCARABAJOS, acorazado = Config.ACORAZADOS, termita = Config.TERMITAS or {}, soldado = Config.TERMITAS_SOLDADO or {} } do
	for _, p in lista do for c = 1, if p.solo then 1 else 2 do mete(que, c, p) end end
end
for n, p in Config.PULGONES do for c = 1, 2 do mete("pulgon" .. n, c, c == 2 and p.gemela or p) end end
mete("centro", 1, Config.PULGON_TRONCO)
table.sort(casas, function(a, b) return if a.que == b.que then a.c < b.c else a.que < b.que end)
for n, h in casas do
	local u, v = uv(h.q)
	local cerca, quien = 9999, ""
	for m, o in casas do local d = (o.q - h.q).Magnitude if m ~= n and d < cerca then cerca, quien = d, o.que .. "." .. o.c end end
	local t = rayo(h.q + v3(0, 0.5, 0), v3(0, -4, 0))
	local mal = adentro(h.q + v3(0, 1, 0)) or not t or h.q.Y - t.Position.Y > 1
	print(("# %-11s %d  u %5.1f v %5.1f y %5.1f  nido1 %3.0f nido2 %3.0f  libre %2d/24  orilla %4.1f  cerca %3.0f %s%s"):format(h.que, h.c, u, v, h.q.Y, lejos(D[1], h.q), lejos(D[2], h.q), libre(h.q), orilla(u, v), cerca, quien, if mal then "  MAL: no queda sobre el piso" else ""))
end
if TODOS then
	for u = -26, 0 do for v = -24, 24 do
		if orilla(u, v) < 2.4 then continue end
		local m = (Config.ANCHO - 1) / 2
		local q = (Mundo.suelo or Mundo.piso)(1, m + (u + v) / R2, m + (u - v) / R2, 0)
		local a = lejos(D[1], q)
		local t = rayo(q + v3(0, 0.5, 0), v3(0, -4, 0))
		if a < 9999 and t and t.Instance.Name == "B" then print(("L %d %d %.1f %.0f %.0f %d %.1f"):format(u, v, q.Y, a, lejos(D[2], q), libre(q), orilla(u, v))) end
	end end
end
end
