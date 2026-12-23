-- Cabezona: la soldado es casi pura cabeza. Muele semillas y enemigas; las obreras chicas las encuentran y marcan con olor.
local MIEL, CANELA, ROJIZO, OSCURO = 0xB4713A, 0x8F5228, 0x9E4F24, 0x3A1F14
local BRILLO, NOCHE, CLARO = 0xC27A44, 0x241510, 0xD6A062
local OLOR = Color3.fromRGB(235, 160, 215)

-- grietas que tiene v (las hace cualquier cabezona al morder)
local function grietas(v)
	local g = v.mem and v.mem.grietas
	return if g and os.clock() < g.hasta then g.n else 0
end
-- una hormiga corre derecho hasta la enemiga y llega en t segundos
local function correrA(A, m, v, t)
	local d = A.plano(A.pos(v) - A.pos(m))
	local falta = d.Magnitude - A.radio(v) - 2
	A.mirar(m, A.pos(v))
	if falta > 1 then A.mover(m, d.Unit * falta / t, t) end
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
	pasiva = { nombre = "Muele semillas", texto = "Cada mordida tuya o de tus soldados le hace una grieta a la enemiga (hasta 3, duran 5 s). Muerdes 10 % más fuerte por grieta, y el Machaque las revienta." },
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
	poses = {
		-- levanta la cabezota con todo el cuerpo, la deja caer y se queda un momento atorada
		machaque = { { 0 }, { 0.16, Cuerpo = { 0, -0.3, 0.2, -6, 0, 0 }, Cabeza = { -8, 0, 0 } }, { 0.42, Cuerpo = { 0, 0.9, 0.9, 30, 0, 0 }, Cabeza = { 34, 0, 0 }, Mandibulas = 40, Patas1 = { 26, 0, 12 }, Gaster = { 22, 0, 0 } }, { 0.52, Cuerpo = { 0, 0.1, -1.3, -16, 0, 0 }, Cabeza = { -26, 0, 0 }, Mandibulas = -6, Gaster = { -34, 0, 0 }, Cola = { -16, 0, 0 }, Patas3 = { -14, 0, 0 } }, { 0.6, Cuerpo = { 0, 0.3, -1.2, -12, 0, 0 }, Cabeza = { -22, 0, 0 }, Gaster = { -20, 0, 0 } }, { 0.82, Cuerpo = { 0, 0.1, -1.1, -14, 0, 0 }, Cabeza = { -24, 0, 0 } }, { 0.92, Cuerpo = { 0, 0.3, -0.2, 4, 0, 0 }, Cabeza = { 8, 0, 0 } }, { 1.15 } },
		-- baja el abdomen y pinta el piso con la punta, meneándose; luego señala con la cabeza
		oler = { { 0 }, { 0.12, Cuerpo = { 0, 0, 0, 12, 0, 0 }, Gaster = { 30, 26, 0 }, Cola = { 20, 14, 0 }, Antenas = { 20, 0, 0 } }, { 0.24, Cuerpo = { 0, 0, 0, 12, 0, 0 }, Gaster = { 32, -26, 0 }, Cola = { 20, -14, 0 }, Antenas = { -20, 0, 0 } }, { 0.36, Cuerpo = { 0, 0, 0, 12, 0, 0 }, Gaster = { 30, 22, 0 }, Cola = { 20, 12, 0 }, Antenas = { 20, 0, 0 } }, { 0.5, Cuerpo = { 0, 0, -0.6, -4, 0, 0 }, Cabeza = { 18, 0, 0 }, Mandibulas = 42 }, { 0.8, Cuerpo = { 0, 0, -0.5, -4, 0, 0 }, Cabeza = { 16, 0, 0 }, Mandibulas = 42 }, { 1.05 } },
	},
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
		-- cáscaras de semilla que saltan al reventar las grietas
		cascaras = function(C, p)
			C.efectos.estallido({ pos = p.pos, n = 6 + p.n * 7, tam = 0.45 + p.n * 0.12, fuerza = 22 + p.n * 5, dura = 0.8, color = { Color3.fromRGB(230, 205, 160), Color3.fromRGB(190, 145, 95), Color3.fromRGB(95, 62, 40) } })
			C.sonido("muerte", p.pos, 1.5 - p.n * 0.15)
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
		-- puntitos de olor que aparecen uno tras otro y se van borrando
		rastro = function(C, p)
			local d = p.a - p.de
			local n = math.clamp(math.floor(d.Magnitude / 1.3), 3, 24)
			for i = 0, n do
				task.delay(i / n * 0.3, function()
					local lado = Vector3.new(-d.Z, 0, d.X).Unit * math.sin(i * 1.4) * 0.5
					local q = C.pieza({ Size = Vector3.new(0.7, 0.12, 0.7), Color = OLOR, Transparency = 0.25, CFrame = CFrame.new(p.de + d * (i / n) + lado + Vector3.new(0, 0.14, 0)) * CFrame.Angles(0, i, 0) }, 3.2)
					C.tween(q, 3, { Transparency = 1, Size = Vector3.new(1.3, 0.08, 1.3) }, "Quad", "In")
				end)
			end
		end,
	},
	habilidades = {
		{ nombre = "Machaque", texto = "Alza la cabezota y la deja caer: 20 / 28 / 38 a la que quede en medio y la mitad a las de al lado. Revienta las grietas (+20 % cada una; con 3, aturde) y rompe escudos y corazas. Luego se queda atorada un instante.",
			espera = 7, carga = 0.48, pose = "machaque", rango = 7,
			aviso = function(A, u, n)
				A.fx("aviso", { pos = A.frente(u, 3.8 * A.escala(u)), radio = 3.5 + 1.2 * n, dura = 0.48, color = Color3.fromRGB(255, 160, 60) })
				A.sonido("cavar", u, 0.6)
			end,
			usar = function(A, u, n)
				local s, r = A.escala(u), 3.5 + 1.2 * n
				local pos = A.frente(u, 3.8 * s)
				A.fxPropio(u, "rajada", { pos = pos, radio = r })
				A.fx("polvo", { pos = pos, n = 14, fuerza = 20 })
				A.fx("temblor", { fuerza = 0.8 + 0.4 * n, pos = pos })
				A.sonido("desplome", u, 1.1)
				A.sonido("golpe", u, 0.5)
				for i, v in A.enemigos(u, pos + Vector3.new(0, 1.5, 0), r) do
					local g = grietas(v)
					local dano = ({ 20, 28, 38 })[n] * (if i == 1 then 1 else 0.5) * (1 + 0.2 * g)
					local dura = A.tiene(v, "escudo") or A.tiene(v, "armadura")
					if dura then
						A.quitar(v, "escudo")
						A.quitar(v, "armadura")
						A.texto(v, "¡CÁSCARA ROTA!", Color3.fromRGB(255, 210, 140))
					end
					if g > 0 or dura then
						A.fxPropio(u, "cascaras", { pos = A.pos(v), n = math.max(g, if dura then 2 else 0) })
						if v.mem then v.mem.grietas = nil end
					end
					A.danar(u, v, dano, if g >= 3 then "¡CRAC!" else "MACHAQUE", { empuje = 0 })
					if g >= 3 then A.estado(v, "aturdida", 0.8, nil, u) else A.estado(v, "lenta", 1.5, 0.3, u) end
				end
				A.estado(u, "plantada", 0.35) -- atorada: el momento de castigarla
				A.ocupar(u, 0.45)
			end },
		{ nombre = "Alarma de olor", texto = "Una obrera chica corre hasta la enemiga y la marca con olor (recibe 15 % más, 6 s). Por ese rastro llegan 2 / 3 soldados cabezonas que pelean 10 s y también hacen grietas.",
			espera = 20, carga = 0.45, pose = "oler", rango = 24,
			aviso = function(A, u) A.sonido("romper", u, 1.8) end,
			usar = function(A, u, n)
				local v = A.objetivo(u, 28, 120)
				if not v then
					A.texto(u, "No huele a nadie", OLOR)
					return false
				end
				local s = A.escala(u)
				local salida = A.pies(u)
				local chica = A.invocar(u, { forma = 1, escala = 0.7, vida = 25, dano = 4, velocidad = 38, dura = 8, max = 5, pos = A.frente(u, 3.5 * s, 2 * s) })
				A.sonido("cavar", chica, 2)
				correrA(A, chica, v, 0.45)
				if not A.esperar(u, 0.48) or not A.viva(v) or not A.viva(chica) then return end
				A.estado(v, "marcada", 6, 0.15, u)
				A.texto(v, "¡INVASORA!", OLOR)
				A.fx("aura", { modelo = v.modelo, color = OLOR, n = 12, dura = 0.8 })
				A.fxPropio(u, "rastro", { de = A.pies(v), a = salida })
				A.sonido("alerta", u, 1.5)
				if not A.esperar(u, 0.4) then return end
				for i = 1, n do
					local m = A.invocar(u, { forma = 3, escala = 1.1, vida = 60, dano = 7, velocidad = 26, dura = 10, max = 5, pos = A.frente(u, -3 * s, (i - (n + 1) / 2) * 5) })
					m.f.alcance = 5 -- son chaparras: muerden de cerca
					A.fx("polvo", { pos = A.pies(m), n = 5 })
					if A.viva(v) then correrA(A, m, v, 0.55) end
				end
			end },
	},
}
