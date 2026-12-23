-- Cabezona: la soldado es casi pura cabeza. Muele semillas y enemigas, y pega con la cabezota.
local MIEL, CANELA, ROJIZO, OSCURO = 0xB4713A, 0x8F5228, 0x9E4F24, 0x3A1F14
local BRILLO, NOCHE, CLARO = 0xC27A44, 0x241510, 0xD6A062
-- el cabezazo, por forma: Soldado, Major, Supermajor
local DANO, EMPUJE = { 32, 45, 60 }, { 30, 36, 42 }
local AVANCE, TARDA = 7, 0.26 -- lo que se lanza (por escala: 7 = casi 2 cuerpos) y en cuántos segundos
local ATURDE = 1.5 -- segundos clavada de cabeza si no le da a nadie

local CABEZA = { 0.72, 1.25, 1.6, 1.92 } -- tamaño de la cabeza por forma

-- clavada: el cuerpo parado a 90 grados con la cabeza enterrada en el piso. "sube" depende de qué tan larga es la cabeza
local function parada(t, sube, giro, lado, pata)
	return { t, Cuerpo = { 0, sube, -1.6, -90 + giro, lado, 0 }, Cabeza = { 0, 0, 0 }, Mandibulas = 10, Gaster = { -14 - giro, lado, 0 }, Antenas = { -40, 0, 0 }, Patas1 = { pata, 0, 20 }, Patas2 = { -pata, 0, 24 }, Patas3 = { pata, 0, 20 } }
end
local poses = {
	-- echa la cabeza atrás y se avienta con ella por delante
	cabezazo = { { 0 }, { 0.22, Cuerpo = { 0, 0.4, 0.9, 16, 0, 0 }, Cabeza = { 28, 0, 0 }, Mandibulas = 40, Patas1 = { 20, 0, 0 }, Gaster = { 16, 0, 0 } }, { 0.36, Cuerpo = { 0, 0, -0.9, -10, 0, 0 }, Cabeza = { -22, 0, 0 }, Mandibulas = -4, Gaster = { -22, 0, 0 } }, { 0.7 } },
}
for n = 1, 3 do
	local sube = 1.77 * CABEZA[n + 1] - 0.5
	-- entra de golpe, se tambalea y patalea en el aire
	local clavada = { mantiene = true, { 0, Cuerpo = { 0, 0, -0.9, -10, 0, 0 }, Cabeza = { -22, 0, 0 } }, parada(0.14, sube, -8, 0, 0) }
	for i = 1, 12 do
		local v = if i % 2 == 0 then 1 else -1
		table.insert(clavada, parada(0.14 + i * 0.2, sube, v * 3, v * 9 * math.max(0.3, 1 - i * 0.08), v * 26))
	end
	poses["clavada" .. n] = clavada
	poses["levanta" .. n] = { parada(0, sube, 0, 0, 0), { 0.3 } } -- se despega y cae de patas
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
			espera = 6, carga = 0.22, ocupa = 1.6, mueve = true, pose = "cabezazo", rango = 8,
			aviso = function(A, u) A.sonido("cavar", u, 0.6) end,
			usar = function(A, u, n)
				local s = A.escala(u)
				A.ocupar(u, TARDA + 0.45)
				A.embestir(u, AVANCE * s, TARDA)
				local presa
				-- espera un poco más de lo que dura: el servidor ve llegar a la jugadora con retraso
				A.durante(u, TARDA + 0.35, 0.03, function()
					presa = A.topa(u, 1.5 * s)[1]
					return presa ~= nil
				end)
				if not A.viva(u) or A.presa(u) then return end
				if presa then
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
				local pos, serie = A.frente(u, 2.6 * s), u.serie
				A.estado(u, "aturdida", ATURDE, nil, u)
				A.pose(u, "clavada" .. n)
				A.fxPropio(u, "mareo", { modelo = u.modelo, dura = ATURDE })
				A.fxPropio(u, "rajada", { pos = pos, radio = 1.6 * s })
				A.fx("polvo", { pos = pos, n = 12, fuerza = 16 })
				A.sonido("desplome", u, 1.3)
				A.texto(u, "¡CLAVADA!", Color3.fromRGB(255, 210, 140))
				task.wait(ATURDE)
				if A.viva(u) and u.serie == serie then A.pose(u, "levanta" .. n) end
			end },
	},
}
