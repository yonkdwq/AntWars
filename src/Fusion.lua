--!native
-- Vuelve a cubrir el suelo con menos cubos: junta vecinos del mismo tono en bloques más grandes. Lo que se ve y lo que
-- choca queda idéntico: por dentro de la tierra, donde nadie llega, los bloques sí se pueden encimar.
-- Solo toca los cubos "B" de workspace.Mundo; nunca la tierra floja ni los adornos.
-- Se llama una vez, cuando Nidos ya pintó y los adornos ya se colocaron.
local Fusion = {}

Fusion.CASI = 0.024 -- hasta cuánto se separan los tonos de un bloque (de 0 a 1, por canal). Queda el de en medio: nadie cambia más de 3 de 255
Fusion.LARGO = 48 -- studs, lo más que mide un bloque
-- afuera de la pared invisible nadie pisa: ahí las manchas de color son más grandes, del mismo tono
Fusion.FONDO = { desde = 3, mancha = 24, casi = 0.1 } -- bloques afuera de la orilla, studs, y qué tan distintos se emparejan

local ORDENES = { { 1, 3, 2 }, { 3, 1, 2 }, { 2, 1, 3 }, { 2, 3, 1 }, { 1, 2, 3 }, { 3, 2, 1 } } -- 1 = X, 2 = alto, 3 = Z
local respiro = os.clock()
local function respirar()
	if os.clock() - respiro > 0.012 then
		task.wait()
		respiro = os.clock()
	end
end

-- r: la cuadrícula con la que Mundo puso los cubos: { n, pisos, lado, medio, techo, ver }
-- fuera(pos): cuántos bloques afuera de la orilla queda ese punto (negativo = adentro), o nil
function Fusion.unir(carpeta, r, fuera)
	respiro = os.clock()
	local n, altos, L, ver = r.n, r.pisos * 2, r.lado, r.ver
	local M = L / 2 -- el alto de una celda: medio cubo chico, lo que mide un escalón
	local function donde(i, h, k) return i + k * n + h * n * n end
	local function lleno(i, h, k)
		local v = ver(i, k, h // 2)
		return v == 1 or v == 2 and h % 2 == 1
	end
	-- los tonos que hay, cada cubo con el suyo
	local piezas, claves, cuantas = {}, {}, 0
	for _, p in carpeta:GetChildren() do
		if p.Name ~= "B" or not p:IsA("Part") or p.Size.X >= r.enorme or #p:GetChildren() > 0 then continue end
		local fisica = p.CustomPhysicalProperties
		local material = tostring(p.Material) .. "|" .. tostring(fisica)
		claves[material] = claves[material] or { p.Material, fisica }
		local c = p.Color
		table.insert(piezas, { p = p, m = material, r = c.R, g = c.G, b = c.B })
	end
	if #piezas > 65000 then return end
	if fuera then
		local F, manchas = Fusion.FONDO, {}
		for _, q in piezas do
			local c = q.p.Position
			if c.Y < -7 or fuera(c) <= F.desde then continue end
			local x, z = c.X // F.mancha, c.Z // F.mancha
			q.lejos = math.abs(c.X - (x + 0.5) * F.mancha) + math.abs(c.Z - (z + 0.5) * F.mancha)
			local clave = q.m .. x .. "," .. z
			manchas[clave] = manchas[clave] or {}
			table.insert(manchas[clave], q)
		end
		for _, lista in manchas do
			table.sort(lista, function(a, b) return a.lejos < b.lejos end)
			local tonos = {}
			for _, q in lista do
				local mio
				for _, t in tonos do
					if math.max(math.abs(t.r - q.r), math.abs(t.g - q.g), math.abs(t.b - q.b)) <= F.casi then mio = t break end
				end
				if mio then q.r, q.g, q.b = mio.r, mio.g, mio.b else table.insert(tonos, q) end
			end
		end
	end
	-- de qué cubo es cada celda que toca aire. 0 = nada o tierra de adentro, que puede tapar cualquiera
	local celdas = buffer.create(n * n * altos * 2)
	local vistas = {}
	for id, q in piezas do
		local c, t = q.p.Position, q.p.Size
		local i0, k0, h0 = math.round((c.X - t.X / 2 + r.medio) / L), math.round((c.Z - t.Z / 2 + r.medio) / L), math.round((r.techo - c.Y - t.Y / 2) / M)
		for h = h0, h0 + math.round(t.Y / M) - 1 do
			for k = k0, k0 + math.round(t.Z / L) - 1 do
				for i = i0, i0 + math.round(t.X / L) - 1 do
					if not (lleno(i - 1, h, k) and lleno(i + 1, h, k) and lleno(i, h, k - 1) and lleno(i, h, k + 1) and lleno(i, h - 1, k) and lleno(i, h + 1, k)) then
						buffer.writeu16(celdas, donde(i, h, k) * 2, id)
						table.insert(vistas, vector.create(i, h, k))
					end
				end
			end
		end
		if id % 200 == 0 then respirar() end
	end
	local hecha = buffer.create(n * n * altos) -- 1 = ya tiene bloque
	local topes = { n - 1, altos - 1, n - 1 }
	local pasos = { math.floor(Fusion.LARGO / L), math.floor(Fusion.LARGO / M), math.floor(Fusion.LARGO / L) }
	-- crece desde una celda, un eje a la vez, mientras todo lo que agregue sea tierra y del mismo tono
	local function crecer(i, h, k, orden, q)
		local a, b = { i, h, k }, { i, h, k }
		local r0, r1, g0, g1, b0, b1 = q.r, q.r, q.g, q.g, q.b, q.b
		local nuevas = 1
		for _, e in orden do
			for signo = 1, -1, -2 do
				while b[e] - a[e] + 1 < pasos[e] do
					local x = if signo == 1 then b[e] + 1 else a[e] - 1
					if x < 0 or x > topes[e] then break end
					local p0, p1 = { a[1], a[2], a[3] }, { b[1], b[2], b[3] }
					p0[e], p1[e] = x, x
					local ok, suma = true, 0
					local R0, R1, G0, G1, B0, B1 = r0, r1, g0, g1, b0, b1
					for hh = p0[2], p1[2] do
						for kk = p0[3], p1[3] do
							for ii = p0[1], p1[1] do
								local d = donde(ii, hh, kk)
								local id = buffer.readu16(celdas, d * 2)
								if id == 0 then
									if not lleno(ii, hh, kk) then ok = false break end
								else
									local w = piezas[id]
									if w.m ~= q.m or buffer.readu8(hecha, d) == 1 then ok = false break end
									R0, R1, G0, G1, B0, B1 = math.min(R0, w.r), math.max(R1, w.r), math.min(G0, w.g), math.max(G1, w.g), math.min(B0, w.b), math.max(B1, w.b)
									if math.max(R1 - R0, G1 - G0, B1 - B0) > Fusion.CASI then ok = false break end
									suma += 1
								end
							end
							if not ok then break end
						end
						if not ok then break end
					end
					-- una rebanada de pura tierra de adentro no tapa nada nuevo, pero puede haber más adelante: se prueba y ya
					if not ok then break end
					r0, r1, g0, g1, b0, b1 = R0, R1, G0, G1, B0, B1
					nuevas += suma
					if signo == 1 then b[e] = x else a[e] = x end
				end
			end
		end
		return nuevas, a, b, Color3.new((r0 + r1) / 2, (g0 + g1) / 2, (b0 + b1) / 2)
	end
	local bloques = {}
	for x, v in vistas do
		local i, h, k = v.x, v.y, v.z
		local d = donde(i, h, k)
		if buffer.readu8(hecha, d) == 1 then continue end
		local q = piezas[buffer.readu16(celdas, d * 2)]
		local mejor, a, b, color = 0, nil, nil, nil
		for _, orden in ORDENES do
			local s, a1, b1, c1 = crecer(i, h, k, orden, q)
			if s > mejor then mejor, a, b, color = s, a1, b1, c1 end
		end
		for hh = a[2], b[2] do for kk = a[3], b[3] do for ii = a[1], b[1] do
			local e = donde(ii, hh, kk)
			if buffer.readu16(celdas, e * 2) ~= 0 then buffer.writeu8(hecha, e, 1) end
		end end end
		table.insert(bloques, { a, b, color, q.m })
		if x % 20 == 0 then respirar() end
	end
	if #bloques >= #piezas then return #piezas, #piezas end
	-- los mismos cubos, estirados; los que sobran se quitan al final, cuando su lugar ya está cubierto
	for x, o in bloques do
		local p, a, b, m = piezas[x].p, o[1], o[2], claves[o[4]]
		local i, h, k = b[1] - a[1] + 1, b[2] - a[2] + 1, b[3] - a[3] + 1
		p.Material, p.CustomPhysicalProperties, p.Color = m[1], m[2], o[3]
		p.Size = Vector3.new(i * L, h * M, k * L)
		p.Position = Vector3.new((a[1] + i / 2) * L - r.medio, r.techo - (a[2] + h / 2) * M, (a[3] + k / 2) * L - r.medio)
	end
	for x = #bloques + 1, #piezas do
		piezas[x].p:Destroy()
		if x % 1000 == 0 then task.wait() end
	end
	return #piezas, #bloques
end

return Fusion
