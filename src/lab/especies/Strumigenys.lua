-- Diminuta emboscadora: quieta, con la trampa abierta. Atrae a su presa con olor, la levanta y la pica.
local MIEL, NARANJA, TOSTADO, OSCURO = 0xC98436, 0xB06A28, 0x8A4A1E, 0x4E2814
local ESPONJA, ESPONJA2, PELO, CLARO = 0xF6ECCB, 0xE2D2A2, 0xF3E3B4, 0xDDA04C
local CREMA = Color3.fromRGB(246, 236, 203)

-- se queda como estatua: camuflada y con las mandíbulas abiertas. "gracia" = segundos que aguanta moviéndose
local function esconder(A, u, gracia)
	u.mem.armada = true
	u.mem.hasta = os.clock() + (gracia or 1.5)
	A.pose(u, "emboscada")
	A.estado(u, "invisible", 1.3, 1, u)
end
local function descubrir(A, u, soltarPose)
	if not u.mem.armada then return end
	u.mem.armada, u.mem.quieta = false, 0
	A.quitar(u, "invisible")
	if soltarPose then A.pose(u, nil) end
end

return {
	nombre = "Hormiga trampa diminuta", cientifico = "Strumigenys", rol = "Asesina",
	lema = "No la ves. No se mueve. ¡Zas!",
	real = "Mide unos 2 o 3 milímetros y vive entre la hojarasca. Se queda inmóvil con las mandíbulas abiertas hasta que un colémbolo se acerca, lo atrapa de golpe, lo levanta del piso y lo pica. Lleva tejido esponjoso en la cintura; se cree que su olor podría atraer a las presas.",
	stats = { vida = 0.72, dano = 1.2, velocidad = 1.05, espera = 1.1, alcance = 0.85, escala = 0.62 },
	crece = { Cabeza = { 1, 1.04, 1.1, 1.16 } },
	articulaciones = {
		Cabeza = { 0, 1.55, -1.0 }, Gaster = { 0, 1.5, 2.1 }, Cola = { 0, 1.6, 3.4 },
		MandibulaD = { 0.2, 1.5, -3.5 }, AntenaD = { 0.42, 1.86, -3.05 },
	},
	modelo = {
		-- tórax chiquito y angosto
		{ "Torax", "caja", 0.7, 0.62, 1.3, 0, 1.52, 0, NARANJA },
		{ "Torax", "caja", 0.86, 0.62, 0.7, 0, 1.64, -0.42, MIEL, rx = -8 },
		{ "Torax", "caja", 0.36, 0.34, 0.44, 0, 1.52, -0.92, TOSTADO },
		{ "Torax", "linea", 0.2, 1.72, 0.62, 0.26, 1.96, 0.94, 0.1, TOSTADO, esp = true },
		-- cintura con dos nudos y sus esponjas crema: el rasgo de Strumigenys
		{ "Torax", "caja", 0.26, 0.26, 0.6, 0, 1.38, 0.92, TOSTADO },
		{ "Torax", "caja", 0.44, 0.46, 0.38, 0, 1.6, 1.12, MIEL },
		{ "Torax", "caja", 0.62, 0.42, 0.5, 0, 1.58, 1.64, MIEL },
		{ "Torax", "caja", 0.34, 0.4, 0.42, 0.34, 1.24, 1.18, ESPONJA, esp = true },
		{ "Torax", "caja", 0.44, 0.56, 0.52, 0.44, 1.3, 1.7, ESPONJA, esp = true },
		{ "Torax", "caja", 0.3, 0.3, 0.3, 0.62, 1.52, 1.86, ESPONJA2, esp = true },
		{ "Torax", "caja", 0.7, 0.3, 0.44, 0, 1.06, 1.5, ESPONJA2 },
		{ "Torax", "caja", 0.9, 0.24, 0.24, 0, 1.76, 2.0, ESPONJA },
		-- cabeza de corazón: dos lóbulos gordos atrás y hocico angosto al frente
		{ "Cabeza", "caja", 0.94, 0.86, 0.9, 0.46, 1.66, -1.62, MIEL, esp = true, ry = -14 },
		{ "Cabeza", "caja", 0.62, 0.64, 0.5, 0.66, 1.68, -1.2, NARANJA, esp = true, ry = -18 },
		{ "Cabeza", "caja", 1.36, 0.74, 0.8, 0, 1.62, -2.22, MIEL },
		{ "Cabeza", "caja", 1.0, 0.62, 0.66, 0, 1.58, -2.8, NARANJA },
		{ "Cabeza", "caja", 0.72, 0.44, 0.46, 0, 1.52, -3.28, TOSTADO },
		{ "Cabeza", "caja", 0.1, 0.1, 0.9, 0, 2.02, -1.94, TOSTADO },
		{ "Cabeza", "caja", 0.1, 0.16, 0.18, 0.67, 1.5, -2.42, 0x120A06, esp = true },
		-- pelitos en forma de cuchara
		{ "Cabeza", "caja", 0.16, 0.24, 0.07, 0.34, 2.18, -1.42, PELO, esp = true, rx = 20 },
		{ "Cabeza", "caja", 0.16, 0.24, 0.07, 0.74, 2.16, -1.6, PELO, esp = true, rx = 20, rz = -14 },
		{ "Cabeza", "caja", 0.16, 0.22, 0.07, 0.3, 2.06, -2.3, PELO, esp = true, rx = 24 },
		{ "Cabeza", "caja", 0.14, 0.2, 0.07, 0.2, 1.96, -2.86, PELO, esp = true, rx = 28 },
		{ "Cabeza", "caja", 0.24, 0.07, 0.16, 1.04, 1.74, -1.5, PELO, esp = true, rz = 16 },
		-- mandíbulas rectas y finas con tenedor en la punta
		{ "MandibulaD", "linea", 0.2, 1.5, -3.5, 0.32, 1.5, -4.3, 0.17, TOSTADO, esp = true },
		{ "MandibulaD", "linea", 0.32, 1.5, -4.3, 0.27, 1.5, -5.0, 0.15, TOSTADO, esp = true },
		{ "MandibulaD", "linea", 0.27, 1.56, -5.0, 0.05, 1.64, -5.14, 0.11, OSCURO, esp = true },
		{ "MandibulaD", "linea", 0.27, 1.46, -5.0, 0.05, 1.36, -5.1, 0.11, OSCURO, esp = true },
		{ "MandibulaD", "linea", 0.28, 1.5, -4.65, 0.14, 1.5, -4.68, 0.08, OSCURO, esp = true },
		-- antenas cortas con la punta gorda
		{ "AntenaD", "linea", 0.42, 1.86, -3.05, 1.12, 2.3, -2.7, 0.13, CLARO, esp = true },
		{ "AntenaD", "linea", 1.12, 2.3, -2.7, 1.36, 2.36, -3.2, 0.13, CLARO, esp = true },
		{ "AntenaD", "linea", 1.36, 2.36, -3.2, 1.5, 2.24, -3.9, 0.24, MIEL, esp = true },
		-- abdomen redondo y brillante, con rayitas donde empieza
		{ "Gaster", "caja", 1.3, 1.1, 0.5, 0, 1.6, 2.3, TOSTADO },
		{ "Gaster", "caja", 0.08, 0.06, 0.5, 0.2, 2.17, 2.32, ESPONJA2, esp = true },
		{ "Gaster", "caja", 0.08, 0.06, 0.4, 0.45, 2.17, 2.27, ESPONJA2, esp = true },
		{ "Gaster", "caja", 1.62, 1.36, 0.96, 0, 1.64, 2.94, OSCURO },
		{ "Gaster", "caja", 0.9, 0.08, 0.6, 0, 2.35, 2.96, TOSTADO },
		{ "Cola", "caja", 1.34, 1.12, 0.5, 0, 1.6, 3.6, OSCURO },
		{ "Cola", "caja", 0.8, 0.7, 0.36, 0, 1.54, 3.98, TOSTADO },
		{ "Cola", "linea", 0, 1.5, 4.1, 0, 1.4, 4.55, 0.11, CLARO },
		-- patas cortas
		{ "PataD1", "linea", 0.32, 1.42, -0.4, 1.2, 2.0, -0.95, 0.2, CLARO, esp = true },
		{ "PataD1", "linea", 1.2, 2.0, -0.95, 1.85, 0.1, -1.75, 0.14, MIEL, esp = true },
		{ "PataD2", "linea", 0.32, 1.42, 0.05, 1.35, 2.05, 0.1, 0.2, CLARO, esp = true },
		{ "PataD2", "linea", 1.35, 2.05, 0.1, 2.15, 0.1, 0.2, 0.14, MIEL, esp = true },
		{ "PataD3", "linea", 0.32, 1.42, 0.45, 1.25, 2.1, 1.1, 0.2, CLARO, esp = true },
		{ "PataD3", "linea", 1.25, 2.1, 1.1, 1.95, 0.1, 2.2, 0.14, MIEL, esp = true },
	},
	poses = {
		-- pegada al piso, antenas dobladas hacia atrás y la trampa abierta
		emboscada = { mantiene = true, { 0 }, { 0.3, Cuerpo = { 0, -0.55, 0, 3, 0, 0 }, Cabeza = { -4, 0, 0 }, Mandibulas = 84, Antenas = { -20, -70, 0 }, Patas = { 0, 0, 16 } } },
		-- agita las esponjas para soltar olor, sin moverse del lugar
		perfume = { { 0 }, { 0.15, Gaster = { -28, 0, 0 }, Cola = { -16, 0, 0 } }, { 0.25, Gaster = { -30, 16, 0 }, Cola = { -16, 12, 0 } }, { 0.35, Gaster = { -30, -16, 0 }, Cola = { -16, -12, 0 } }, { 0.45, Gaster = { -24, 10, 0 }, Mandibulas = 60 }, { 0.6 } },
		cerron = { { 0, Mandibulas = 84, Cuerpo = { 0, -0.5, 0, 0, 0, 0 } }, { 0.04, Mandibulas = -2, Cuerpo = { 0, 0, -1.4, -6, 0, 0 } }, { 0.16, Mandibulas = 0, Cuerpo = { 0, 0.3, -0.9, 10, 0, 0 }, Cabeza = { 22, 0, 0 } }, { 0.45 } },
		acecho = { { 0 }, { 0.2, Cuerpo = { 0, -0.6, 0.8, 6, 0, 0 }, Mandibulas = 90, Antenas = { -20, -70, 0 }, Patas3 = { 18, 0, 0 } }, { 0.3, Cuerpo = { 0, -0.2, -1.2, -6, 0, 0 }, Mandibulas = 90 }, { 0.34, Cuerpo = { 0, -0.1, -1.5, -6, 0, 0 }, Mandibulas = 6 }, { 0.6, Mandibulas = 6 } },
		-- la carga sobre la cabeza, mete el abdomen por debajo y pica
		alzar = { { 0, Mandibulas = 6 }, { 0.2, Cuerpo = { 0, 0.3, 0, 22, 0, 0 }, Cabeza = { 34, 0, 0 }, Mandibulas = 6, Patas1 = { 18, 0, 0 } }, { 0.42, Cuerpo = { 0, 0.7, 0.2, 30, 0, 0 }, Cabeza = { 36, 0, 0 }, Mandibulas = 6, Gaster = { 60, 0, 0 }, Cola = { 25, 0, 0 } }, { 0.52, Cuerpo = { 0, 1, 0, 38, 0, 0 }, Cabeza = { 38, 0, 0 }, Mandibulas = 6, Gaster = { 118, 0, 0 }, Cola = { 48, 0, 0 } }, { 0.8, Cuerpo = { 0, 0.9, 0, 34, 0, 0 }, Cabeza = { 36, 0, 0 }, Mandibulas = 6, Gaster = { 108, 0, 0 }, Cola = { 40, 0, 0 } }, { 0.98, Cuerpo = { 0, 0.3, 0.3, 26, 0, 0 }, Cabeza = { 48, 0, 0 }, Mandibulas = 70 }, { 1.25 } },
	},
	fx = {
		-- bolitas de olor que salen de la esponja y se abren por el piso
		olor = function(C, p)
			local r = C.raiz(p.modelo)
			if not r then return end
			local s = p.modelo:GetAttribute("Escala") or 1
			for i = 1, 20 do
				task.delay(i * 0.03, function()
					if not r.Parent then return end
					local desde = (r.CFrame * CFrame.new(0, 0, 1.7 * s)).Position
					local a = C.azar:NextNumber(0, math.pi * 2)
					local lejos = p.radio * C.azar:NextNumber(0.4, 1)
					local q = C.pieza({ Size = Vector3.one * C.azar:NextNumber(0.35, 0.8), Color = Color3.fromRGB(246, 236, 203), Transparency = 0.25, Position = desde })
					C.cuadros(1.1, function(k)
						local d = lejos * (1 - (1 - k) ^ 2)
						q.CFrame = CFrame.new(desde + Vector3.new(math.cos(a + k) * d, math.sin(k * 7) * 0.4 + 0.3, math.sin(a + k) * d)) * CFrame.Angles(k * 2, k * 3, 0)
						q.Transparency = 0.25 + k * 0.75
					end, function() q:Destroy() end)
				end)
			end
		end,
		-- destellito seco donde se cierran las puntas
		zas = function(C, p)
			local r = C.raiz(p.modelo)
			if not r then return end
			local s = p.modelo:GetAttribute("Escala") or 1
			local punta = (r.CFrame * CFrame.new(0, 0, -5 * s)).Position
			for i = 1, 10 do
				local a = i / 10 * math.pi * 2
				local d = r.CFrame:VectorToWorldSpace(Vector3.new(math.cos(a), math.sin(a), 0))
				local q = C.pieza({ Size = Vector3.new(0.18, 0.18, 1.6), Color = Color3.fromRGB(255, 246, 214), CFrame = CFrame.lookAt(punta + d * 0.6, punta + d * 5) }, 0.24)
				C.tween(q, 0.22, { CFrame = q.CFrame * CFrame.new(0, 0, -2.6), Size = Vector3.new(0.04, 0.04, 0.4), Transparency = 0.5 })
			end
			C.temblar(0.9, punta)
		end,
	},
	pasiva = { nombre = "Estatua", texto = "Quieta 1 s se camufla con la trampa abierta; si camina, le dura 1.5 s más. Esa mordida hace casi el doble de daño. Si mata, se vuelve a esconder. Si le pegan, la descubren." },
	alNacer = function(A, u) u.mem.quieta = 0 end,
	alPulso = function(A, u)
		local m, p = u.mem, A.pos(u)
		local quieta = m.lugar ~= nil and (p - m.lugar).Magnitude < 0.8
		m.lugar = p
		if os.clock() < (u.usando or 0) or A.tiene(u, "aturdida") then return end
		if quieta then
			m.quieta = (m.quieta or 0) + 0.5
			if m.quieta >= 1 then
				if m.armada then
					m.hasta = math.max(m.hasta, os.clock() + 1.5)
				else
					esconder(A, u)
				end
			end
		else
			m.quieta = 0
		end
		if m.armada then
			if os.clock() > m.hasta then descubrir(A, u, true) else A.estado(u, "invisible", 1.3, 1, u) end
		end
	end,
	antesDeMorder = function(A, u, v, n, opc)
		if not u.mem.armada then return n end
		descubrir(A, u)
		opc.empuje = 0
		A.pose(u, "cerron")
		A.fxPropio(u, "zas", { modelo = u.modelo })
		A.sonido("morder", u, 1.5)
		A.texto(u, "¡ZAS!", CREMA)
		return math.min(n * 1.9, v.hum.MaxHealth * 0.8)
	end,
	alRecibir = function(A, u, atacante, n, opc)
		u.mem.quieta = 0
		descubrir(A, u, true)
		return n
	end,
	alMatar = function(A, u, v)
		local m = u.mem
		task.delay(0.4, function()
			if A.viva(u) and u.mem == m and os.clock() > (u.usando or 0) then esconder(A, u, 2.5) end
		end)
	end,
	habilidades = {
		{ nombre = "Perfume de esponja", texto = "Se esconde al instante y suelta un olor que hace caminar hacia ella a 1 / 2 / 3 enemigas a menos de 16 / 19 / 23 studs. Sigue escondida 2.5 s: espera a que lleguen y muerde.",
			espera = 9, carga = 0.45, pose = "perfume", rango = 17,
			aviso = function(A, u, n)
				A.sonido("siseo", u, 2.3)
				A.fxPropio(u, "olor", { modelo = u.modelo, radio = ({ 16, 19, 23 })[n] })
			end,
			usar = function(A, u, n)
				local presas = {}
				for i, v in A.enemigos(u, A.pos(u), ({ 16, 19, 23 })[n]) do
					if i > n then break end
					table.insert(presas, v)
				end
				esconder(A, u, 2.5)
				if #presas == 0 then return end
				A.durante(u, 1.3, 0.2, function()
					for _, v in presas do
						if not A.viva(v) or A.tiene(v, "firme") or A.tiene(v, "inmune") then continue end
						local d = A.plano(A.pos(u) - A.pos(v))
						if d.Magnitude > A.radio(v) * 1.6 + 4 * A.escala(u) then
							A.mover(v, d.Unit * (15 + n), 0.22)
							A.mirar(v, A.pos(u))
						end
					end
					return not u.mem.armada -- ya mordió o la descubrieron: se acaba el olor
				end)
			end },
		{ nombre = "Levantar y picar", texto = "Atrapa a una (14 / 20), la carga en el aire 1 s aunque sea gigante, le clava el aguijón (22 / 32 y veneno 3 s) y la avienta por encima de su espalda.",
			espera = 16, carga = 0.32, pose = "acecho", rango = 7,
			cuando = function(A, u) return not u.mem.armada end, -- escondida, primero la mordida sorpresa
			aviso = function(A, u)
				descubrir(A, u)
				A.sonido("siseo", u, 1.9)
			end,
			usar = function(A, u, n)
				local v = A.objetivo(u, ({ 6, 8, 10 })[n], 100)
				if not v then A.sonido("morder", u, 1.6) return end
				u.usando = os.clock() + 1.1
				A.ocupar(u, 1.15)
				A.fxPropio(u, "zas", { modelo = u.modelo })
				A.sonido("morder", u, 1.4)
				A.danar(u, v, ({ 0, 14, 20 })[n], "¡TE TENGO!", { empuje = 0 })
				if not A.viva(v) then return end
				local carga = A.estado(v, "aturdida", 1, 1, u) and not A.tiene(v, "firme")
				A.estado(u, "plantada", 1, 1, u)
				A.pose(u, "alzar")
				local mira, picada = A.mira(u), false
				local lejos = A.radio(u) * 1.7 + A.radio(v) * 0.9
				local piso = A.pies(u).Y
				local empuje = A.plano(A.pos(u) + mira * lejos - A.pos(v)) / 0.33
				A.durante(u, 0.95, 0.08, function(t)
					if not A.viva(v) then return true end
					if carga then
						-- la sostiene frente a la cabeza: cada tironcito corrige hacia el punto donde debe ir
						local meta = A.pos(u) + mira * lejos
						local d = A.plano(meta - A.pos(v)) * 5
						if d.Magnitude > 40 then d = d.Unit * 40 end
						local tope = 3.2 + 1.6 * A.escala(u)
						local alto = piso + 1.5 * A.escala(v) + math.min(1, t / 0.3) * tope
						local sube = math.clamp((alto - A.pos(v).Y) / 0.1, -10, 30) + workspace.Gravity * 0.045
						if v.jugador then
							-- su posición llega tarde: en vez de corregir se manda la subida ya calculada, o saldría de más
							sube = (if t < 0.3 then tope / 0.33 else 0) + workspace.Gravity * 0.042
							d = if t < 0.3 then empuje else Vector3.zero
						end
						A.mover(v, Vector3.new(d.X, sube, d.Z), 0.12, true)
					end
					if not picada and t > 0.48 then
						picada = true
						A.sonido("aguijon", v, 1.2)
						A.fx("estallido", { pos = A.pos(v), color = CREMA, n = 7, fuerza = 14, tam = 0.35 })
						A.danar(u, v, ({ 0, 22, 32 })[n], "AGUIJÓN", { empuje = 0 })
						A.estado(v, "veneno", 3, ({ 0, 4, 6 })[n], u)
					end
				end)
				A.quitar(u, "plantada")
				if carga and A.viva(v) and A.viva(u) and not A.tiene(u, "aturdida") then
					A.mover(v, mira * -34 + Vector3.new(0, 26, 0), 0.4, true)
					A.pose(v, "giro", 1.2)
					A.sonido("alas", u, 1.8)
				end
			end },
	},
}
