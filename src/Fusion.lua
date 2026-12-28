--!native
-- Vuelve a cubrir el suelo con menos cubos: junta vecinos del mismo tono en bloques más grandes. Lo que se ve y lo que
-- choca queda idéntico: por dentro de la tierra, donde nadie llega, los bloques sí se pueden encimar.
-- Solo toca los cubos "B" de workspace.Mundo; nunca la tierra floja ni los adornos.
-- Se llama una vez, cuando Nidos ya pintó y los adornos ya se colocaron.
local Fusion = {}

Fusion.CASI = 0.024 -- hasta cuánto se separan los tonos de un bloque (de 0 a 1, por canal). Queda el de en medio: nadie cambia más de 3 de 255
Fusion.LARGO, Fusion.ALTO = 48, 12 -- studs, lo más que mide un bloque. Más alto casi no ahorra y tarda el doble en calcular
-- afuera de la pared invisible nadie pisa: ahí las manchas de color son más grandes, del mismo tono
Fusion.FONDO = { desde = 3, mancha = 24, casi = 0.1 } -- bloques afuera de la orilla, studs, y qué tan distintos se emparejan

local ORDENES = { { 1, 2, 3 }, { 3, 2, 1 }, { 2, 1, 3 } } -- hacia dónde crece primero: 1 = X, 2 = alto, 3 = Z. Se queda la que tape más
local respiro = os.clock()
local function respirar()
	if os.clock() - respiro > 0.03 then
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
	local tierra = buffer.create(n * n * altos) -- 1 = ahí hay tierra, se vea o no
	for h = 0, altos - 1 do
		for k = 0, n - 1 do
			for i = 0, n - 1 do
				local v = ver(i, k, h // 2)
				if v == 1 or v == 2 and h % 2 == 1 then buffer.writeu8(tierra, donde(i, h, k), 1) end
			end
			respirar()
		end
	end
	local function lleno(i, h, k)
		if i < 0 or k < 0 or h < 0 or i >= n or k >= n or h >= altos then return ver(i, k, h // 2) == 1 end
		return buffer.readu8(tierra, donde(i, h, k)) == 1
	end
	-- los tonos que hay, cada cubo con el suyo
	local piezas, claves = {}, {}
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
	local CASI, LARGO, ALTO = Fusion.CASI, math.floor(Fusion.LARGO / L), math.floor(Fusion.ALTO / M)
	-- true si toda la rebanada es tierra y del mismo tono; en ese caso anota el rango de tonos y cuántas celdas nuevas tapa
	local R0, R1, G0, G1, B0, B1, suma = 0, 0, 0, 0, 0, 0, 0
	local function cabe(m, i0, i1, h0, h1, k0, k1)
		local a0, a1, b0, b1, c0, c1, s = R0, R1, G0, G1, B0, B1, 0
		local previo = 0
		for h = h0, h1 do
			for k = k0, k1 do
				local d = donde(i0, h, k)
				for i = i0, i1 do
					local id = buffer.readu16(celdas, d * 2)
					if id == 0 then
						if buffer.readu8(tierra, d) == 0 then return false end
					else
						if buffer.readu8(hecha, d) == 1 then return false end
						if id ~= previo then
							local w = piezas[id]
							if w.m ~= m then return false end
							a0, a1, b0, b1, c0, c1 = math.min(a0, w.r), math.max(a1, w.r), math.min(b0, w.g), math.max(b1, w.g), math.min(c0, w.b), math.max(c1, w.b)
							if a1 - a0 > CASI or b1 - b0 > CASI or c1 - c0 > CASI then return false end
							previo = id
						end
						s += 1
					end
					d += 1
				end
			end
		end
		R0, R1, G0, G1, B0, B1 = a0, a1, b0, b1, c0, c1
		suma += s
		return true
	end
	-- crece desde una celda, un eje a la vez, mientras quepa
	local function crecer(i, h, k, orden, q)
		local m, i0, i1, h0, h1, k0, k1 = q.m, i, i, h, h, k, k
		R0, R1, G0, G1, B0, B1, suma = q.r, q.r, q.g, q.g, q.b, q.b, 1
		for _, e in orden do
			if e == 1 then
				while i1 - i0 + 1 < LARGO and i1 < n - 1 and cabe(m, i1 + 1, i1 + 1, h0, h1, k0, k1) do i1 += 1 end
				while i1 - i0 + 1 < LARGO and i0 > 0 and cabe(m, i0 - 1, i0 - 1, h0, h1, k0, k1) do i0 -= 1 end
			elseif e == 2 then
				while h1 - h0 + 1 < ALTO and h1 < altos - 1 and cabe(m, i0, i1, h1 + 1, h1 + 1, k0, k1) do h1 += 1 end
				while h1 - h0 + 1 < ALTO and h0 > 0 and cabe(m, i0, i1, h0 - 1, h0 - 1, k0, k1) do h0 -= 1 end
			else
				while k1 - k0 + 1 < LARGO and k1 < n - 1 and cabe(m, i0, i1, h0, h1, k1 + 1, k1 + 1) do k1 += 1 end
				while k1 - k0 + 1 < LARGO and k0 > 0 and cabe(m, i0, i1, h0, h1, k0 - 1, k0 - 1) do k0 -= 1 end
			end
		end
		return suma, { i0, h0, k0 }, { i1, h1, k1 }, Color3.new((R0 + R1) / 2, (G0 + G1) / 2, (B0 + B1) / 2)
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
