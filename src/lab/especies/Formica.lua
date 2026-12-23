-- Hormiga roja de los bosques: artillería. Se para, mete el abdomen entre las patas y tira ácido en arco.
local ROJO, ROJO2, LADRILLO, NEGRO = 0xB5432A, 0x96331F, 0x7A2A1B, 0x1B1716
local HUMO, PLATA, PATA, PELO = 0x2C2725, 0x4A4341, 0x4F241A, 0xC9B58A
local ACIDO = { Color3.fromRGB(232, 240, 150), Color3.fromRGB(205, 222, 90) }
local SOL = Color3.fromRGB(255, 190, 80)
local AVISO = Color3.fromRGB(235, 215, 70)

-- la enemiga más alineada con la mira (no la más cercana): así se puede escoger a quién tirarle
local function apuntar(A, u, alcance)
	if u.blanco and A.viva(u.blanco) then return u.blanco end
	local m, mejor, fino = A.mira(u), nil, 0.93
	for _, v in A.enemigos(u, A.pos(u), alcance) do
		local d = A.plano(A.pos(v) - A.pos(u))
		local c = if d.Magnitude > 1 then d.Unit:Dot(m) else 1
		if c > fino then mejor, fino = v, c end
	end
	return mejor
end
-- la que quedó oliendo a ácido: hacia ella tira la colonia
local function olorosa(A, u)
	local v = u.mem.olor
	if v and os.clock() < (u.mem.olorHasta or 0) and A.viva(v) and (A.pos(v) - A.pos(u)).Magnitude < 75 then return v end
	return nil
end
-- punta del abdomen cuando está de pie: abajo, entre las patas
local function boca(A, u)
	local s = A.escala(u)
	return A.pos(u) + A.mira(u) * 1.9 * s + Vector3.new(0, 0.2 * s, 0)
end

return {
	nombre = "Hormiga roja de los bosques", cientifico = "Formica rufa", rol = "Tiradora",
	lema = "Párate al sol, apunta lejos y que llueva ácido.",
	real = "Hace montículos enormes de agujas de pino. Las obreras se asolean arriba y meten ese calor al nido. No tiene aguijón: si algo amenaza el montículo, muchas se paran, pasan el abdomen entre las patas y lanzan ácido fórmico al aire.",
	stats = { vida = 0.8, dano = 0.75, velocidad = 1.05 },
	lejos = 26,
	crece = { Cabeza = { 0.94, 1, 1.05, 1.1 }, Gaster = { 0.95, 1, 1.05, 1.1 } },
	articulaciones = {
		Cabeza = { 0, 1.78, -1.15 }, Gaster = { 0, 1.6, 1.4 }, Cola = { 0, 1.7, 2.95 },
		MandibulaD = { 0.32, 1.48, -2.42 }, AntenaD = { 0.26, 2.05, -2.2 },
	},
	modelo = {
		-- tórax rojo con cintura marcada: joroba, hundido y joroba
		{ "Torax", "caja", 0.86, 0.7, 1.0, 0, 1.64, -0.35, ROJO2 },
		{ "Torax", "caja", 1.04, 0.6, 0.76, 0, 1.86, -0.6, ROJO, rx = -10 },
		{ "Torax", "caja", 0.8, 0.22, 0.5, 0, 2.16, -0.62, ROJO, rx = -10 },
		{ "Torax", "caja", 0.42, 0.1, 0.44, 0, 2.27, -0.6, NEGRO, rx = -10 },
		{ "Torax", "caja", 0.6, 0.5, 0.44, 0, 1.66, 0.2, LADRILLO },
		{ "Torax", "caja", 0.8, 0.66, 0.7, 0, 1.68, 0.64, ROJO, rx = 14 },
		{ "Torax", "caja", 0.56, 0.2, 0.44, 0, 2.02, 0.56, ROJO, rx = 14 },
		{ "Torax", "caja", 0.38, 0.38, 0.42, 0, 1.74, -1.1, LADRILLO },
		-- cintura: una sola escama parada
		{ "Torax", "caja", 0.28, 0.26, 0.56, 0, 1.44, 1.2, LADRILLO },
		{ "Torax", "caja", 0.64, 0.7, 0.2, 0, 1.76, 1.2, ROJO, rx = -6 },
		{ "Torax", "caja", 0.36, 0.2, 0.18, 0, 2.16, 1.22, ROJO2, rx = -6 },
		-- cabeza: mejillas rojas y frente oscura
		{ "Cabeza", "caja", 1.2, 0.7, 1.08, 0, 1.68, -1.84, ROJO },
		{ "Cabeza", "caja", 0.92, 0.66, 0.4, 0, 1.78, -1.28, LADRILLO },
		{ "Cabeza", "caja", 1.0, 0.4, 0.94, 0, 2.02, -1.76, NEGRO },
		{ "Cabeza", "caja", 0.7, 0.16, 0.66, 0, 2.27, -1.7, HUMO },
		{ "Cabeza", "caja", 0.34, 0.3, 0.1, 0, 1.9, -2.36, NEGRO },
		{ "Cabeza", "caja", 0.74, 0.4, 0.3, 0, 1.56, -2.44, ROJO2 },
		{ "Cabeza", "caja", 0.14, 0.34, 0.42, 0.56, 1.98, -1.8, 0x070606, esp = true },
		{ "MandibulaD", "linea", 0.32, 1.48, -2.45, 0.46, 1.42, -2.9, 0.22, LADRILLO, esp = true },
		{ "MandibulaD", "linea", 0.46, 1.42, -2.9, 0.1, 1.4, -3.16, 0.17, NEGRO, esp = true },
		{ "AntenaD", "linea", 0.26, 2.05, -2.25, 0.9, 2.75, -2.6, 0.12, ROJO2, esp = true },
		{ "AntenaD", "linea", 0.9, 2.75, -2.6, 1.05, 2.35, -3.6, 0.1, PATA, esp = true },
		-- abdomen redondo y ahumado, con brillo plateado de pelitos
		{ "Gaster", "caja", 0.9, 0.8, 0.3, 0, 1.68, 1.5, LADRILLO },
		{ "Gaster", "caja", 1.4, 1.16, 0.5, 0, 1.74, 1.78, NEGRO },
		{ "Gaster", "caja", 1.86, 1.36, 0.94, 0, 1.76, 2.4, NEGRO },
		{ "Gaster", "caja", 1.44, 1.72, 0.9, 0, 1.76, 2.38, HUMO },
		{ "Gaster", "caja", 1.9, 1.4, 0.09, 0, 1.76, 2.06, PLATA },
		{ "Gaster", "caja", 1.9, 1.4, 0.09, 0, 1.76, 2.56, PLATA },
		{ "Gaster", "caja", 0.8, 0.12, 0.6, 0, 2.66, 2.34, PLATA },
		{ "Cola", "caja", 1.56, 1.26, 0.5, 0, 1.74, 3.05, NEGRO },
		{ "Cola", "caja", 1.6, 1.3, 0.09, 0, 1.74, 3.06, PLATA },
		{ "Cola", "caja", 1.1, 0.9, 0.42, 0, 1.72, 3.45, HUMO },
		{ "Cola", "caja", 0.58, 0.5, 0.3, 0, 1.68, 3.78, NEGRO },
		-- boquilla del ácido con su corona de pelos
		{ "Cola", "caja", 0.26, 0.26, 0.26, 0, 1.66, 4.0, PELO },
		{ "Cola", "caja", 0.44, 0.08, 0.16, 0, 1.66, 4.04, PELO },
		{ "Cola", "caja", 0.08, 0.44, 0.16, 0, 1.66, 4.05, PELO },
		-- patas largas y delgadas
		{ "PataD1", "linea", 0.4, 1.5, -0.55, 1.45, 2.5, -1.35, 0.23, ROJO2, esp = true },
		{ "PataD1", "linea", 1.45, 2.5, -1.35, 2.2, 0.5, -2.3, 0.15, PATA, esp = true },
		{ "PataD1", "linea", 2.2, 0.5, -2.3, 2.4, 0.08, -2.75, 0.11, NEGRO, esp = true },
		{ "PataD2", "linea", 0.4, 1.5, 0.05, 1.6, 2.55, 0.05, 0.23, ROJO2, esp = true },
		{ "PataD2", "linea", 1.6, 2.55, 0.05, 2.55, 0.5, 0.2, 0.15, PATA, esp = true },
		{ "PataD2", "linea", 2.55, 0.5, 0.2, 2.95, 0.08, 0.3, 0.11, NEGRO, esp = true },
		{ "PataD3", "linea", 0.4, 1.5, 0.6, 1.5, 2.6, 1.5, 0.23, ROJO2, esp = true },
		{ "PataD3", "linea", 1.5, 2.6, 1.5, 2.35, 0.5, 2.8, 0.15, PATA, esp = true },
		{ "PataD3", "linea", 2.35, 0.5, 2.8, 2.6, 0.08, 3.25, 0.11, NEGRO, esp = true },
	},
	pasiva = { nombre = "Baño de sol", texto = "Quieta juntas calor (barra Sol, hasta 3). El Chorro gasta el sol: cada punto es un chorro extra." },
	alNacer = function(A, u)
		u.mem.sol, u.mem.lugar = 0, A.pos(u)
		if not u.cria then A.recurso(u, "Sol", 0, 3, SOL) end
	end,
	alPulso = function(A, u)
		if u.cria then return end
		local m = u.mem
		local quieta = A.plano(A.pos(u) - (m.lugar or A.pos(u))).Magnitude < 1.2
		m.lugar = A.pos(u)
		local antes = m.sol or 0
		m.sol = if quieta then math.min(3, antes + 0.5) else math.max(0, antes - 0.1)
		if m.sol == antes then return end
		A.recurso(u, "Sol", m.sol, 3, SOL)
		if m.sol == 3 then
			A.fx("aura", { modelo = u.modelo, color = SOL, n = 8, dura = 0.8 })
			A.sonido("adn", u, 0.8)
		end
	end,
	poses = {
		-- se agacha, se para de golpe con el abdomen al frente, retrocede por el disparo y baja
		chorro = {
			{ 0 },
			{ 0.16, Cuerpo = { 0, -0.45, 0.3, -7, 0, 0 }, Gaster = { 25, 0, 0 }, Antenas = { -30, 0, 0 } },
			{ 0.45, Cuerpo = { 0, 1.25, 0.5, 46, 0, 0 }, Gaster = { 118, 0, 0 }, Cola = { 26, 0, 0 }, Cabeza = { -34, 0, 0 }, Mandibulas = 38, Patas1 = { 30, 0, -12 }, Patas2 = { -18, 0, 0 }, Patas3 = { -42, 0, 0 } },
			{ 0.55, Cuerpo = { 0, 1.35, 1.0, 54, 0, 0 }, Gaster = { 104, 0, 0 }, Cola = { 10, 0, 0 }, Cabeza = { -38, 0, 0 }, Mandibulas = 48, Patas1 = { 45, 0, -16 }, Patas2 = { -22, 0, 0 }, Patas3 = { -50, 0, 0 } },
			{ 0.85, Cuerpo = { 0, 1.25, 0.6, 46, 0, 0 }, Gaster = { 118, 0, 0 }, Cola = { 26, 0, 0 }, Cabeza = { -34, 0, 0 }, Mandibulas = 30, Patas1 = { 30, 0, -12 }, Patas2 = { -18, 0, 0 }, Patas3 = { -42, 0, 0 } },
			{ 1.2 },
		},
		-- la colonia de pie, tirando sin bajarse
		erguida = {
			mantiene = true,
			{ 0 },
			{ 0.18, Cuerpo = { 0, -0.4, 0.2, -6, 0, 0 }, Gaster = { 25, 0, 0 } },
			{ 0.5, Cuerpo = { 0, 1.35, 0.6, 52, 0, 0 }, Gaster = { 116, 0, 0 }, Cola = { 26, 0, 0 }, Cabeza = { -36, 0, 0 }, Mandibulas = 42, Patas1 = { 40, 0, -14 }, Patas2 = { -20, 0, 0 }, Patas3 = { -48, 0, 0 } },
		},
	},
	fx = {
		-- montículo de agujas de pino que brota y luego se hunde
		monticulo = function(C, p)
			local AGUJAS = { Color3.fromRGB(133, 92, 52), Color3.fromRGB(104, 70, 41), Color3.fromRGB(160, 118, 70), Color3.fromRGB(96, 104, 52) }
			for i = 1, 46 do
				local a, d = C.azar:NextNumber(0, 6.28), math.sqrt(C.azar:NextNumber()) * p.radio
				local alto = p.alto * (1 - (d / p.radio) ^ 2)
				local fin = CFrame.new(p.pos + Vector3.new(math.cos(a) * d, alto, math.sin(a) * d)) * CFrame.Angles(C.azar:NextNumber(-0.5, 0.5), C.azar:NextNumber(0, 6.28), 0)
				local q = C.pieza({ Size = Vector3.new(0.24, 0.24, C.azar:NextNumber(2.4, 4.6)), CFrame = fin - Vector3.new(0, p.alto + 1.5, 0), Color = AGUJAS[i % 4 + 1] }, p.dura + 0.5)
				C.tween(q, 0.35 + C.azar:NextNumber(0, 0.2), { CFrame = fin }, "Back", "Out")
				task.delay(p.dura, function() if q.Parent then C.tween(q, 0.45, { CFrame = fin - Vector3.new(0, p.alto + 1.5, 0) }, "Quad", "In") end end)
			end
		end,
		-- chorro en arco: gotas alargadas una tras otra
		arco = function(C, p)
			for i = 1, 4 do
				task.delay((i - 1) * 0.05, function()
					local meta = p.a + Vector3.new(C.azar:NextNumber(-0.8, 0.8), 0, C.azar:NextNumber(-0.8, 0.8))
					local g = (0.62 - i * 0.09) * p.s
					local q = C.pieza({ Size = Vector3.new(g, g, g * 3), Color = ACIDO[i % 2 + 1], Position = p.de, Transparency = 0.1 })
					local function lugar(k) return p.de:Lerp(meta, k) + Vector3.new(0, 4 * p.alto * k * (1 - k), 0) end
					C.cuadros(p.t, function(k)
						q.CFrame = CFrame.lookAt(lugar(k), lugar(k + 0.03))
					end, function()
						q:Destroy()
						C.efectos.estallido({ pos = meta + Vector3.new(0, 0.4, 0), color = ACIDO, n = 2, tam = 0.45, fuerza = 13, dura = 0.4 })
					end)
				end)
			end
		end,
	},
	habilidades = {
		{ nombre = "Chorro de ácido", texto = "Se para y tira ácido en arco hasta 32 / 38 / 44 pasos, por encima de muros: 24 / 32 / 42. De cerca pega la mitad. La que mojas queda oliendo a alarma 7 s. Cada punto de Sol suma un chorro de 6 / 8 / 10.",
			espera = 5, carga = 0.45, pose = "chorro", rango = 32,
			aviso = function(A, u)
				A.estado(u, "plantada", 0.7)
				A.sonido("siseo", u, 1.9)
			end,
			usar = function(A, u, n)
				local alcance = 26 + n * 6
				local v = apuntar(A, u, alcance)
				local fija = A.frente(u, alcance * 0.75)
				local sol = math.floor(u.mem.sol or 0)
				u.mem.sol = 0
				A.recurso(u, "Sol", 0, 3, SOL)
				A.ocupar(u, 0.3 + sol * 0.17)
				if sol > 0 then A.estado(u, "plantada", 0.2 + sol * 0.17) end
				local origen = A.pos(u)
				local function mojar(pos, dano, primero)
					pos = A.suelo(pos)
					A.fx("estallido", { pos = pos + Vector3.new(0, 0.5, 0), color = ACIDO, n = if primero then 12 else 5, fuerza = 18, tam = 0.55 })
					A.sonido("herida", pos, 1.6)
					for _, e in A.enemigos(u, pos, 2.6 + n * 0.5) do
						local lejos = A.plano(A.pos(e) - origen).Magnitude > 11
						A.danar(u, e, if lejos then dano else dano / 2, if lejos then "CHORRO" else "MUY CERCA", { empuje = 0 })
						A.estado(e, "acido", 3, 2 + n, u)
						if primero and A.viva(e) and u.mem.olor ~= e then
							u.mem.olor = e
							A.estado(e, "marcada", 7, 0.08, u)
						end
						if u.mem.olor == e then u.mem.olorHasta = os.clock() + 7 end
					end
					if primero then
						A.charco(u, { pos = pos, radio = 2.6 + n * 0.5, dura = 2.5, color = ACIDO[2], alfa = 0.45, enemiga = function(e) A.estado(e, "acido", 1, 2 + n, u) end })
					end
				end
				for i = 0, sol do
					local primero = i == 0
					local dano = if primero then ({ 24, 32, 42 })[n] else ({ 6, 8, 10 })[n]
					local meta = if A.viva(v) then A.pos(v) else fija
					A.sonido("siseo", u, 1.2 + i * 0.2)
					A.tirar(u, { desde = boca(A, u), hacia = meta, vel = 52, g = 85, radio = 0.9, dura = 2, color = ACIDO[1], tam = (if primero then 0.7 else 0.42) * A.escala(u), rastro = true,
						alPegar = function(_, pos) mojar(pos, dano, primero) end, alCaer = function(pos) mojar(pos, dano, primero) end })
					if i < sol and not A.esperar(u, 0.17) then return end
				end
			end },
		{ nombre = "Andanada del montículo", texto = "Brota un montículo de agujas de pino y 4 / 6 hermanas se paran contigo a tirar 3 andanadas: 12 / 15 cada una. Le tiran a la que huele a tu ácido, aunque corra. Si matan hermanas, pega menos.",
			espera = 20, carga = 0.6, pose = "erguida", rango = 38,
			cuando = function(A, u) return olorosa(A, u) ~= nil or (u.blanco ~= nil and (A.pos(u.blanco) - A.pos(u)).Magnitude > 14) end,
			aviso = function(A, u, n)
				A.estado(u, "plantada", 2.6)
				local s, m, total = A.escala(u), A.mira(u), ({ 0, 4, 6 })[n]
				A.fxPropio(u, "monticulo", { pos = A.suelo(A.pos(u) - m * 4.5 * s), radio = 6 * s, alto = 0.9 * s, dura = 2.9 })
				A.sonido("cavar", u, 0.8)
				A.sonido("alerta", u, 1.7)
				u.mem.bateria = {}
				for i = 1, total do
					local a = (i - (total + 1) / 2) * (3 / total)
					local dir = CFrame.Angles(0, a, 0):VectorToWorldSpace(-m)
					local x = A.invocar(u, { forma = 1, escala = 0.62 * s, vida = 35, dano = 5, dura = 3.4, max = 6, ia = "bateria", pos = A.pos(u) + dir * 5.8 * s })
					u.mem.bateria[i] = x
					A.pose(x, "erguida", 0.9 + (i % 3) * 0.15)
				end
			end,
			usar = function(A, u, n)
				local serie, radio, bateria = u.serie, 7 + n * 0.5, u.mem.bateria or {}
				local v = olorosa(A, u) or apuntar(A, u, 44)
				local fija = A.frente(u, 26)
				A.ocupar(u, 1.7)
				for ola = 1, 3 do
					local meta = A.suelo(if A.viva(v) then A.pos(v) else fija)
					if A.viva(v) then fija = meta end
					local tiran = { u }
					for _, x in bateria do if A.viva(x) then table.insert(tiran, x) end end
					A.fx("aviso", { pos = meta, radio = radio, color = AVISO, dura = 0.8 })
					A.sonido("siseo", u, 0.9 + ola * 0.2)
					for i, x in tiran do
						local a = i / #tiran * math.pi * 2 + ola
						local r = radio * (if i % 2 == 0 then 0.75 else 0.35)
						A.fxPropio(u, "arco", { de = boca(A, x), a = meta + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r), t = 0.7, alto = 9 + i % 3, s = A.escala(x) })
					end
					local fuerza = #tiran / (#bateria + 1)
					task.delay(0.8, function()
						if u.serie ~= serie then return end
						A.sonido("herida", meta, 1.2 + ola * 0.15)
						for _, e in A.enemigos(u, meta, radio) do
							A.danar(u, e, ({ 0, 12, 15 })[n] * fuerza, "LLUVIA", { empuje = 0 })
							A.estado(e, "acido", 2, 2 + n, u)
						end
					end)
					if not A.esperar(u, 0.55) then break end
				end
				if A.viva(u) and u.serie == serie then
					A.pose(u, nil)
					A.quitar(u, "plantada")
				end
			end },
	},
}
