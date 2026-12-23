-- Cabezona: la soldado es casi pura cabeza. Muele semillas y enemigas, y pega con la cabezota.
local MIEL, CANELA, ROJIZO, OSCURO = 0xB4713A, 0x8F5228, 0x9E4F24, 0x3A1F14
local BRILLO, NOCHE, CLARO = 0xC27A44, 0x241510, 0xD6A062
-- el cabezazo, por forma: Soldado, Major, Supermajor
local DANO, EMPUJE = { 32, 45, 60 }, { 30, 36, 42 }
local AVANCE, TARDA = 7, 0.26 -- lo que se lanza (por escala: 7 = casi 2 cuerpos) y en cuántos segundos
local ATURDE = 1.5 -- segundos clavada de cabeza si no le da a nadie
local CAE, LEVANTA = 0.14, 0.42 -- de esos: lo que tarda en irse de boca, y en volver a caer de patas

local CABEZA = { 0.72, 1.25, 1.6, 1.92 } -- tamaño de la cabeza por forma

-- cuánto hay que subir el cuerpo para que la cabeza (de tamaño c) no atraviese el piso.
-- baja = grados que el cuerpo apunta hacia abajo; nuca = grados que la cabeza dobla además del cuerpo
local PUNTAS = { { 1.77, -0.1 }, { 1.67, -0.34 }, { 1.2, -0.5 }, { 0.2, -0.5 } } -- { al frente, arriba } desde el cuello
local function alza(c, baja, nuca)
	local a, b = math.rad(baja), math.rad(baja + nuca)
	local cuello, menor = 1.45 - 0.95 * math.sin(a) + 0.15 * math.cos(a), math.huge
	for _, q in PUNTAS do menor = math.min(menor, cuello + c * (q[2] * math.cos(b) - q[1] * math.sin(b))) end
	return math.max(0, -menor)
end
-- un cuadro: el cuerpo y la cabeza por ángulos, y las demás partes en "o"
local function cuadro(c, t, baja, nuca, y, z, o)
	local k = o or {}
	k[1] = t
	k.Cuerpo = { 0, alza(c, baja, nuca) + y, z, -baja, k.lado or 0, k.tuerce or 0 }
	k.Cabeza = { -nuca, k.sacude or 0, 0 }
	k.lado, k.tuerce, k.sacude = nil, nil, nil
	return k
end
-- todo es un solo movimiento: cabezazo -> impacto (si le da) o clavada -> levanta (si no). "suave" no frena en cada
-- cuadro y "entra" son los segundos que tarda en pasar de como venía a la pose nueva
local poses = {}
for n = 1, 3 do
	local c = CABEZA[n + 1]
	-- se agacha con la cabeza atrás, sale estirada, da el latigazo y, si no encuentra a nadie, la cabeza la va jalando de boca
	poses["cabezazo" .. n] = {
		suave = true, entra = 0.08,
		{ 0 },
		cuadro(c, 0.14, -9, -24, -0.2, 0.9, { Mandibulas = 34, Antenas = { 40, 0, 0 }, Gaster = { -14, 0, 0 }, Patas1 = { 0, 16, 0 }, Patas2 = { 0, 14, 0 }, Patas3 = { 0, 12, 0 } }),
		cuadro(c, 0.22, -12, -30, -0.24, 1.15, { Mandibulas = 42, Antenas = { 50, 0, 0 }, Gaster = { -18, 0, 0 }, Patas1 = { 0, 22, 0 }, Patas2 = { 0, 18, 0 }, Patas3 = { 0, 16, 0 } }),
		cuadro(c, 0.31, 3, -14, 0.35, -0.3, { Mandibulas = 30, Antenas = { 58, 0, 0 }, Gaster = { 6, 0, 0 }, Patas1 = { 0, 10, 14 }, Patas2 = { 0, -26, 6 }, Patas3 = { 0, -38, 6 } }),
		cuadro(c, 0.4, 7, 20, 0.2, -1, { Mandibulas = -4, Antenas = { 30, 0, 0 }, Gaster = { -14, 0, 0 }, Patas1 = { 0, -16, 16 }, Patas2 = { 0, -34, 12 }, Patas3 = { 0, -42, 12 } }),
		cuadro(c, 0.52, 14, 22, 0, -1.1, { Mandibulas = -4, Antenas = { 10, 0, 0 }, Gaster = { -22, 0, 0 }, Patas1 = { 0, -24, 8 }, Patas2 = { 0, -26, 16 }, Patas3 = { 0, -34, 20 } }),
		cuadro(c, 0.68, 26, 19, 0, -1.2, { Mandibulas = 2, Antenas = { 0, 0, 0 }, Gaster = { -14, 0, 0 }, Patas1 = { 0, -10, 10 }, Patas2 = { 0, -10, 26 }, Patas3 = { 0, -20, 32 } }),
		cuadro(c, 0.86, 46, 12, 0, -1.35, { Mandibulas = 6, Antenas = { -10, 0, 0 }, Gaster = { -4, 0, 0 }, Patas1 = { 0, 10, 18 }, Patas2 = { 0, 8, 34 }, Patas3 = { 0, -6, 40 } }),
		cuadro(c, 1.15, 60, 8, 0, -1.4, { Mandibulas = 8, Antenas = { -14, 0, 0 }, Gaster = { 0, 0, 0 }, Patas1 = { 0, 14, 22 }, Patas2 = { 0, 10, 36 }, Patas3 = { 0, 0, 42 } }),
		{ 1.6 }, -- por si la interrumpen a medio camino: vuelve sola a sus patas
	}
	-- le dio: se frena de golpe contra la otra, el abdomen le pega el jalón, rebota y sacude la cabeza
	poses["impacto" .. n] = {
		suave = true, entra = 0.1,
		cuadro(c, 0, 9, 14, 0, -1.1, { Mandibulas = -4, Gaster = { -34, 0, 0 }, Antenas = { -30, 0, 0 }, Patas1 = { 0, 18, 0 }, Patas2 = { 0, 12, 0 }, Patas3 = { 0, -10, 6 } }),
		cuadro(c, 0.11, 10, 12, 0, -1.05, { Mandibulas = -4, Gaster = { -38, 0, 0 }, Antenas = { -36, 0, 0 }, Patas1 = { 0, 20, 0 }, Patas2 = { 0, 14, 0 }, Patas3 = { 0, -10, 6 } }),
		cuadro(c, 0.24, -11, -16, 0.1, 0.5, { Mandibulas = 22, Gaster = { -4, 0, 0 }, Antenas = { 34, 0, 0 }, Patas1 = { 0, 14, 16 }, Patas2 = { 0, 10, 0 }, Patas3 = { 0, 8, 0 } }),
		cuadro(c, 0.4, 4, 6, -0.16, 0.2, { sacude = 14, Mandibulas = 6, Gaster = { -10, 0, 0 }, Antenas = { -10, 0, 0 } }),
		cuadro(c, 0.52, 1, 0, 0, 0.05, { sacude = -12, Gaster = { 3, 0, 0 }, Antenas = { 12, 0, 0 } }),
		cuadro(c, 0.64, 0, 0, 0, 0, { sacude = 7 }),
		{ 0.82 },
	}
	-- no le dio: termina de caer cada vez más rápido, se entierra, rebota y se queda pataleando de cabeza
	local clavada = { suave = true, mantiene = true, entra = CAE, acelera = true }
	for i = 0, 26 do
		local t = i * 0.07
		local q = math.max(0, t - CAE)
		local golpe, cansa = math.exp(-5 * q), 0.45 + 0.55 * math.exp(-0.9 * q)
		local baja = 90 + 9 * golpe * math.cos(q * 19)
		local mece = 9 * (1 - math.exp(-6 * q)) * cansa * math.sin(q * 7)
		local k = { lado = mece, tuerce = 7 * (1 - golpe) * math.sin(q * 4.6), Mandibulas = 10 + 5 * math.sin(q * 9) }
		k.Gaster = { -6 - 30 * golpe * math.cos(q * 17 - 0.9), -1.3 * mece, 0 } -- el abdomen llega tarde a todo
		k.Antenas = { -30 + 12 * math.sin(q * 11), 0, 10 * math.sin(q * 8) }
		for p = 1, 3 do
			for l = -1, 1, 2 do
				local fase = p * 2.1 + (if l == 1 then 0 else math.pi)
				-- las patas se abren con el golpe y luego patalean, cada una a su tiempo
				k["Pata" .. (if l == 1 then "D" else "I") .. p] = { 24 * cansa * math.sin(q * 15 + fase), l * 26 * cansa * math.cos(q * 15 + fase) * (1 - golpe), l * (24 + 24 * golpe + 9 * math.sin(q * 15 + fase + 1)) }
			end
		end
		table.insert(clavada, cuadro(c, t, baja, 0, -0.05 - 0.22 * golpe, -1.6, k))
	end
	poses["clavada" .. n] = clavada
	-- hace fuerza, se destapa de un jalón, cae de patas y se sacude la tierra
	poses["levanta" .. n] = {
		suave = true, entra = 0.08,
		cuadro(c, 0, 92, 0, -0.05, -1.6, { Mandibulas = 8, Gaster = { 0, 0, 0 }, Patas = { 0, 0, 24 } }),
		cuadro(c, 0.12, 98, 0, -0.16, -1.6, { Mandibulas = 0, Gaster = { 20, 0, 0 }, Patas = { 0, 24, 8 } }),
		cuadro(c, 0.24, 66, -10, 0.25, -1.1, { Mandibulas = 26, Gaster = { -16, 0, 0 }, Patas = { 0, -8, 36 } }),
		cuadro(c, 0.36, 18, -16, 0.5, -0.4, { Mandibulas = 24, Gaster = { -22, 0, 0 }, Patas = { 0, 6, 26 } }),
		cuadro(c, 0.46, -4, 6, -0.3, 0, { Mandibulas = 0, Gaster = { 4, 0, 0 }, Patas = { 0, 0, 10 } }),
		cuadro(c, 0.58, 1, -6, 0.05, 0, { sacude = 18, Antenas = { 20, 0, 0 }, Gaster = { -5, 0, 0 } }),
		cuadro(c, 0.69, 0, -4, 0, 0, { sacude = -16, Antenas = { -14, 0, 0 } }),
		cuadro(c, 0.8, 0, 0, 0, 0, { sacude = 8 }),
		{ 0.95 },
	}
end

-- grietas que tiene v (las hace cualquier cabezona al morder)
local function grietas(v)
	local g = v.mem and v.mem.grietas
	return if g and os.clock() < g.hasta then g.n else 0
end
return {
	nombre = "Cabezona", cientifico = "Pheidole dentata", rol = "Tanque",
	lema = "Todo cabeza. Y la cabeza pega.",
	real = "Tiene dos castas muy distintas: obreras chicas y soldados con una cabeza enorme, llena de músculo para cerrar las mandíbulas. Cuando una obrera chica se topa con una hormiga de fuego, deja un rastro de olor hasta el nido y las soldados llegan a cortar en pedazos a la invasora. Muchas de sus parientes muelen semillas con esa cabeza.",
	stats = { vida = 1.08, dano = 1.02, velocidad = 0.86, espera = 1.12 },
	formas = { { vida = 75, dano = 11, velocidad = 33, escala = 0.85, espera = 0.5 } }, -- la obrera chica es otra cosa: ligera y rápida
	crece = { Cabeza = { 0.72, 1.25, 1.6, 1.92 }, Gaster = { 0.95, 1, 1, 1 } },
	articulaciones = {
		Cabeza = { 0, 1.6, -0.95 }, Gaster = { 0, 1.5, 1.6 }, Cola = { 0, 1.52, 2.75 },
		MandibulaD = { 0.42, 1.45, -2.55 }, AntenaD = { 0.4, 1.92, -2.4 },
	},
	modelo = {
		-- tórax chiquito, jorobado al frente
		{ "Torax", "caja", 0.8, 0.66, 1.4, 0, 1.45, 0, CANELA },
		{ "Torax", "caja", 0.94, 0.56, 0.72, 0, 1.74, -0.36, MIEL },
		{ "Torax", "caja", 0.62, 0.14, 0.5, 0, 2.06, -0.36, BRILLO },
		{ "Torax", "caja", 0.68, 0.46, 0.5, 0, 1.56, 0.56, CANELA },
		{ "Torax", "linea", 0.24, 1.72, 0.66, 0.34, 2.1, 0.9, 0.13, OSCURO, esp = true },
		-- cintura de dos nudos
		{ "Torax", "caja", 0.28, 0.24, 0.8, 0, 1.36, 1.1, CANELA },
		{ "Torax", "caja", 0.44, 0.56, 0.22, 0, 1.6, 1.02, MIEL },
		{ "Torax", "caja", 0.56, 0.42, 0.26, 0, 1.52, 1.4, MIEL },
		{ "Torax", "caja", 0.44, 0.42, 0.4, 0, 1.56, -0.86, OSCURO },
		-- cabeza descomunal: dos lóbulos de músculo partidos por un surco
		{ "Cabeza", "caja", 1.24, 0.94, 1.16, 0, 1.66, -1.83, ROJIZO },
		{ "Cabeza", "caja", 0.62, 1.02, 0.8, 0.42, 1.8, -1.36, ROJIZO, esp = true },
		{ "Cabeza", "caja", 0.46, 0.8, 0.34, 0.42, 1.82, -0.92, CANELA, esp = true },
		{ "Cabeza", "caja", 0.46, 0.2, 1.0, 0.34, 2.26, -1.5, BRILLO, esp = true },
		{ "Cabeza", "caja", 0.36, 0.36, 1.2, 0.62, 2.06, -1.56, ROJIZO, rz = 45, esp = true },
		{ "Cabeza", "caja", 0.36, 0.36, 1.1, 0.6, 1.32, -1.66, CANELA, rz = 45, esp = true },
		{ "Cabeza", "caja", 1.5, 0.56, 0.94, 0, 1.68, -1.76, ROJIZO },
		{ "Cabeza", "caja", 1.04, 0.3, 0.62, 0, 2.04, -2.22, BRILLO, rx = -34 },
		{ "Cabeza", "caja", 0.12, 0.1, 1.3, 0, 2.15, -1.45, OSCURO },
		{ "Cabeza", "caja", 0.05, 0.06, 0.92, 0.24, 2.35, -1.48, CANELA, esp = true },
		{ "Cabeza", "caja", 0.05, 0.06, 0.8, 0.42, 2.35, -1.44, CANELA, esp = true },
		{ "Cabeza", "caja", 0.96, 0.56, 0.28, 0, 1.54, -2.48, CANELA },
		{ "Cabeza", "caja", 0.5, 0.2, 0.12, 0, 1.5, -2.66, OSCURO },
		{ "Cabeza", "caja", 0.08, 0.18, 0.2, 0.76, 1.8, -2.02, NOCHE, esp = true },
		-- mandíbulas cortas y gordas, de moler
		{ "MandibulaD", "linea", 0.42, 1.45, -2.55, 0.6, 1.4, -2.92, 0.4, OSCURO, esp = true },
		{ "MandibulaD", "linea", 0.6, 1.4, -2.92, 0.22, 1.36, -3.22, 0.34, NOCHE, esp = true },
		{ "MandibulaD", "caja", 0.12, 0.2, 0.16, 0.1, 1.36, -3.12, CLARO, esp = true },
		-- antenas delgadas con maza de tres piezas
		{ "AntenaD", "linea", 0.4, 1.92, -2.4, 0.95, 2.3, -2.55, 0.1, CANELA, esp = true },
		{ "AntenaD", "linea", 0.95, 2.3, -2.55, 1.12, 2.05, -3.0, 0.09, MIEL, esp = true },
		{ "AntenaD", "linea", 1.12, 2.05, -3.0, 1.16, 1.86, -3.4, 0.14, CLARO, esp = true },
		-- abdomen chico y ovalado
		{ "Gaster", "caja", 1.08, 0.9, 0.6, 0, 1.5, 1.9, CANELA },
		{ "Gaster", "caja", 1.34, 1.06, 0.8, 0, 1.54, 2.38, OSCURO },
		{ "Gaster", "caja", 1.38, 1.1, 0.12, 0, 1.54, 2.1, MIEL },
		{ "Gaster", "caja", 0.96, 0.14, 0.66, 0, 2.12, 2.36, CANELA },
		{ "Cola", "caja", 1.1, 0.86, 0.46, 0, 1.52, 2.94, OSCURO },
		{ "Cola", "caja", 1.14, 0.9, 0.1, 0, 1.52, 2.78, MIEL },
		{ "Cola", "caja", 0.66, 0.54, 0.32, 0, 1.5, 3.28, CANELA },
		{ "Cola", "caja", 0.2, 0.2, 0.2, 0, 1.48, 3.5, OSCURO },
		-- patas delgadas: parece imposible que carguen esa cabeza
		{ "PataD1", "linea", 0.38, 1.4, -0.45, 1.5, 2.05, -0.75, 0.22, MIEL, esp = true },
		{ "PataD1", "linea", 1.5, 2.05, -0.75, 2.3, 0.1, -1.35, 0.15, CANELA, esp = true },
		{ "PataD2", "linea", 0.38, 1.4, 0.05, 1.5, 2.1, 0.15, 0.22, MIEL, esp = true },
		{ "PataD2", "linea", 1.5, 2.1, 0.15, 2.4, 0.1, 0.3, 0.15, CANELA, esp = true },
		{ "PataD3", "linea", 0.38, 1.4, 0.5, 1.35, 2.1, 1.2, 0.22, MIEL, esp = true },
		{ "PataD3", "linea", 1.35, 2.1, 1.2, 2.15, 0.1, 2.3, 0.15, CANELA, esp = true },
	},
	pasiva = { nombre = "Muele semillas", texto = "Cada mordida tuya le hace una grieta a la enemiga (hasta 3, duran 5 s). Muerdes 10 % más fuerte por grieta." },
	antesDeMorder = function(A, u, v, n) return n * (1 + 0.1 * grietas(v)) end,
	alMorder = function(A, u, v)
		if not A.viva(v) or not v.mem then return end
		local antes = grietas(v)
		v.mem.grietas = { n = math.min(3, antes + 1), hasta = os.clock() + 5 }
		if antes < 3 then
			A.fxPropio(u, "grieta", { modelo = v.modelo, n = antes + 1 })
			if antes == 2 then A.texto(v, "¡AGRIETADA!", Color3.fromRGB(255, 210, 140)) end
		end
	end,
	poses = poses,
	fx = {
		-- rayas oscuras sobre el lomo de la mordida: una por grieta
		grieta = function(C, p)
			local r = C.raiz(p.modelo)
			if not r then return end
			local s = p.modelo:GetAttribute("Escala") or 1
			C.sonido("morder", r.Position, 0.55 + 0.12 * p.n)
			C.efectos.estallido({ pos = r.Position + Vector3.new(0, s, 0), n = 5, tam = 0.28 * s, fuerza = 12, dura = 0.45, color = { Color3.fromRGB(230, 205, 160), Color3.fromRGB(60, 40, 30) } })
			local rayas = {}
			local z0 = ({ -0.5, 0.35, 1.9 })[p.n] or 0
			for i = 1, 4 do
				rayas[i] = { q = C.pieza({ Size = Vector3.new(0.13, 0.1, 0.62) * s, Color = Color3.fromRGB(250, 225, 175), Material = Enum.Material.Neon }), cf = CFrame.new(((i - 2.5) * 0.42) * s, (1.05 + (i % 2) * 0.05) * s, (z0 + (i % 2) * 0.24) * s) * CFrame.Angles(0, if i % 2 == 0 then 0.9 else 2.2, 0) }
			end
			C.cuadros(4.8, function(k)
				local rr = C.raiz(p.modelo)
				if not rr or p.modelo.Humanoid.Health <= 0 then error("ya no") end
				for _, x in rayas do
					x.q.CFrame = rr.CFrame * x.cf
					x.q.Transparency = math.max(0, k - 0.7) * 3.3
				end
			end, function() for _, x in rayas do x.q:Destroy() end end)
		end,
		-- estrellitas dando vueltas alrededor de la que quedó clavada
		mareo = function(C, p)
			local r = C.raiz(p.modelo)
			if not r then return end
			local s, estrellas = p.modelo:GetAttribute("Escala") or 1, {}
			for i = 1, 5 do estrellas[i] = C.pieza({ Size = Vector3.new(0.45, 0.45, 0.12) * s, Color = Color3.fromRGB(255, 222, 90), Material = Enum.Material.Neon }) end
			C.cuadros(p.dura, function(k)
				local rr = C.raiz(p.modelo)
				if not rr or p.modelo.Humanoid.Health <= 0 then error("ya no") end
				for i, q in estrellas do
					local a = k * p.dura * 5 + i / #estrellas * math.pi * 2
					q.CFrame = CFrame.new(rr.Position + rr.CFrame.LookVector * 1.6 * s + Vector3.new(math.cos(a) * 2.4, 2.6 + math.sin(a * 2) * 0.25, math.sin(a) * 2.4) * s) * CFrame.Angles(0, -a, math.pi / 4)
				end
			end, function() for _, q in estrellas do q:Destroy() end end)
		end,
		-- rajadas en el piso donde cayó la cabeza
		rajada = function(C, p)
			for i = 1, 9 do
				local a = i / 9 * math.pi * 2 + C.azar:NextNumber(-0.2, 0.2)
				local largo = p.radio * C.azar:NextNumber(0.55, 0.95)
				local en = CFrame.new(p.pos + Vector3.new(0, 0.08, 0)) * CFrame.Angles(0, a, 0)
				local q = C.pieza({ Size = Vector3.new(0.5, 0.08, 0.3), Color = Color3.fromRGB(52, 40, 28), CFrame = en * CFrame.new(0, 0, -0.5) }, 2.4)
				C.tween(q, 0.14, { Size = Vector3.new(0.34, 0.08, largo), CFrame = en * CFrame.new(0, 0, -largo / 2) })
				task.delay(1.6, function() C.tween(q, 0.7, { Transparency = 1 }) end)
			end
		end,
	},
	habilidades = {
		{ nombre = "Cabezazo", texto = "Se lanza al frente con la cabeza: 32 / 45 / 60 a la primera que tope, y la avienta. Si no le da a nadie, se queda clavada de cabeza y aturdida 1.5 s.",
			espera = 6, carga = 0.22, ocupa = 1.6, mueve = true, rango = 8,
			aviso = function(A, u, n)
				A.pose(u, "cabezazo" .. n)
				A.sonido("cavar", u, 0.6)
			end,
			usar = function(A, u, n)
				local s = A.escala(u)
				A.ocupar(u, TARDA + 0.45)
				A.embestir(u, AVANCE * s, TARDA)
				A.fx("polvo", { pos = A.frente(u, -1.4 * s), n = 7, fuerza = 12 }) -- el empujón de las patas
				local presa
				-- espera un poco más de lo que dura: el servidor ve llegar a la jugadora con retraso
				A.durante(u, TARDA + 0.35, 0.03, function()
					presa = A.topa(u, 1.5 * s)[1]
					return presa ~= nil
				end)
				if not A.viva(u) or A.presa(u) then return end
				if presa then
					A.pose(u, "impacto" .. n)
					A.mover(u, Vector3.zero, 0.06)
					local dir = A.plano(A.pos(presa) - A.pos(u))
					dir = if dir.Magnitude > 0.2 then dir.Unit else A.mira(u)
					A.fx("estallido", { pos = A.pos(presa), color = { Color3.fromRGB(230, 205, 160), Color3.fromRGB(95, 62, 40) }, n = 12, fuerza = 24, tam = 0.5 })
					A.fx("temblor", { fuerza = 0.5 + 0.3 * n, pos = A.pos(u) })
					A.sonido("golpe", u, 0.5)
					A.danar(u, presa, DANO[n], "CABEZAZO", { empuje = 0 })
					A.aventar(u, presa, dir, EMPUJE[n], 14)
					return
				end
				local serie = u.serie
				A.estado(u, "aturdida", ATURDE, nil, u)
				A.pose(u, "clavada" .. n)
				-- la tierra vuela cuando la cabeza toca el piso, no antes
				task.wait(CAE - 0.07) -- el aviso tarda un poco en llegar a las pantallas
				if not A.viva(u) or u.serie ~= serie then return end
				local pos = A.frente(u, 2.6 * s)
				A.fxPropio(u, "mareo", { modelo = u.modelo, dura = ATURDE - CAE - 0.25 })
				A.fx("temblor", { fuerza = 0.2 + 0.15 * n, pos = pos })
				A.fxPropio(u, "rajada", { pos = pos, radio = 1.6 * s })
				A.fx("polvo", { pos = pos, n = 12, fuerza = 16 })
				A.sonido("desplome", u, 1.3)
				A.texto(u, "¡CLAVADA!", Color3.fromRGB(255, 210, 140))
				task.wait(ATURDE - CAE + 0.07 - LEVANTA)
				if A.viva(u) and u.serie == serie then A.pose(u, "levanta" .. n) end
			end },
	},
}
