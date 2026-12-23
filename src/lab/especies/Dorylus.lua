-- Dorylus: soldado ciega con sables. Se prende y no suelta, y llama al río de la marabunta.
local ROJO, VINO, NEGRO, BRILLO, SABLE, CAOBA = 0x6E2113, 0x4A140D, 0x260C09, 0x8F3420, 0x1C0A08, 0x7E3A20
local C_CUERPO, C_CABEZA, C_SABLE = Color3.fromRGB(60, 18, 12), Color3.fromRGB(118, 38, 22), Color3.fromRGB(28, 10, 8)

-- cabeza con sables que se queda clavada (cliente)
local function cabezaSuelta(C, s, dura)
	local ps = {
		{ C.pieza({ Size = Vector3.new(1.5, 1, 1.4) * s, Color = C_CABEZA }, dura), CFrame.new(0, 0, 0.9 * s) },
		{ C.pieza({ Size = Vector3.new(1.1, 0.25, 1.1) * s, Color = Color3.fromRGB(143, 52, 32) }, dura), CFrame.new(0, 0.55 * s, 0.9 * s) },
		{ C.pieza({ Size = Vector3.new(0.22, 0.22, 1.7) * s, Color = C_SABLE }, dura), CFrame.new(0.45 * s, -0.05 * s, -0.5 * s) * CFrame.Angles(0, 0.35, 0) },
		{ C.pieza({ Size = Vector3.new(0.22, 0.22, 1.7) * s, Color = C_SABLE }, dura), CFrame.new(-0.45 * s, 0.05 * s, -0.5 * s) * CFrame.Angles(0, -0.35, 0) },
	}
	return function(cf) for _, x in ps do x[1].CFrame = cf * x[2] end end
end

return {
	nombre = "Marabunta africana", cientifico = "Dorylus", rol = "Control",
	lema = "No te ve. Tampoco te suelta.",
	real = "Es ciega: se guía por el olor y el tacto. Marcha en columnas de millones, con las soldado a los lados en guardia y los sables abiertos. Muerde tan fuerte que no suelta ni muerta: en África oriental se ha usado su mordida para cerrar heridas, quitándole el cuerpo y dejando la cabeza como puntada.",
	stats = { vida = 1.14, dano = 1.16, velocidad = 0.95, espera = 1.15, alcance = 1.2 },
	crece = { Cabeza = { 0.68, 1, 1.18, 1.38 }, Mandibula = { 0.6, 1, 1.05, 1.1 } },
	articulaciones = {
		Cabeza = { 0, 1.5, -1.15 }, Gaster = { 0, 1.35, 1.6 }, Cola = { 0, 1.4, 3.1 },
		MandibulaD = { 0.52, 1.4, -2.75 }, MandibulaI = { -0.52, 1.4, -2.75 }, AntenaD = { 0.36, 1.86, -2.65 },
	},
	modelo = {
		-- tórax bajo, plano y largo
		{ "Torax", "caja", 0.92, 0.66, 1.8, 0, 1.42, 0, VINO },
		{ "Torax", "caja", 1.08, 0.6, 0.86, 0, 1.52, -0.55, ROJO },
		{ "Torax", "caja", 0.7, 0.16, 1.5, 0, 1.84, -0.1, BRILLO },
		{ "Torax", "caja", 0.8, 0.62, 0.62, 0, 1.4, 0.78, VINO },
		{ "Torax", "caja", 0.48, 0.42, 0.46, 0, 1.5, -1.12, NEGRO },
		{ "Torax", "caja", 0.62, 0.66, 0.4, 0, 1.4, 1.32, NEGRO }, -- un solo nudo, grueso
		-- cabezota lisa sin ojos, con las esquinas de atrás salidas
		{ "Cabeza", "caja", 1.56, 0.98, 1.5, 0, 1.56, -1.98, ROJO },
		{ "Cabeza", "caja", 1.74, 0.76, 0.9, 0, 1.6, -2.16, ROJO },
		{ "Cabeza", "caja", 0.6, 0.72, 0.5, 0.5, 1.6, -1.16, ROJO, rx = 6, esp = true },
		{ "Cabeza", "caja", 0.46, 0.2, 1.3, 0.38, 2.05, -1.9, BRILLO, esp = true },
		{ "Cabeza", "caja", 0.14, 0.14, 1.2, 0, 2.03, -1.95, VINO }, -- surco de en medio
		{ "Cabeza", "caja", 1.2, 0.4, 0.24, 0, 1.36, -2.8, VINO },
		{ "Cabeza", "caja", 0.42, 0.44, 0.36, 0.56, 1.4, -2.72, NEGRO, esp = true },
		-- sables: largos, delgados y cruzados en la punta
		{ "MandibulaD", "linea", 0.52, 1.4, -2.75, 0.86, 1.42, -3.4, 0.36, SABLE, esp = true },
		{ "MandibulaD", "linea", 0.86, 1.42, -3.4, 0.84, 1.4, -4.4, 0.27, SABLE, esp = true },
		{ "MandibulaD", "linea", 0.84, 1.4, -4.4, 0.3, 1.45, -5.3, 0.2, 0x3A1610 },
		{ "MandibulaD", "linea", 0.3, 1.45, -5.3, -0.4, 1.48, -5.75, 0.12, 0x5A2A1C },
		{ "MandibulaI", "linea", -0.84, 1.4, -4.4, -0.3, 1.28, -5.3, 0.2, 0x3A1610 },
		{ "MandibulaI", "linea", -0.3, 1.28, -5.3, 0.4, 1.24, -5.75, 0.12, 0x5A2A1C },
		{ "MandibulaD", "linea", 0.8, 1.4, -3.6, 0.42, 1.4, -3.82, 0.17, SABLE, esp = true }, -- el diente de adentro
		-- antenas cortas y gruesas, siempre tanteando el piso
		{ "AntenaD", "linea", 0.36, 1.86, -2.65, 1.12, 2.0, -3.0, 0.2, CAOBA, esp = true },
		{ "AntenaD", "linea", 1.12, 2.0, -3.0, 1.5, 0.95, -3.75, 0.16, CAOBA, esp = true },
		-- abdomen largo como salchicha, con anillos
		{ "Gaster", "caja", 1.06, 0.92, 0.56, 0, 1.38, 1.86, VINO },
		{ "Gaster", "caja", 1.3, 1.12, 1.0, 0, 1.42, 2.56, ROJO },
		{ "Gaster", "caja", 1.34, 1.16, 0.1, 0, 1.42, 2.3, NEGRO },
		{ "Gaster", "caja", 1.34, 1.16, 0.1, 0, 1.42, 2.8, NEGRO },
		{ "Cola", "caja", 1.26, 1.06, 0.8, 0, 1.4, 3.4, ROJO },
		{ "Cola", "caja", 1.3, 1.1, 0.1, 0, 1.4, 3.32, NEGRO },
		{ "Cola", "caja", 1.04, 0.86, 0.5, 0, 1.36, 3.98, VINO },
		{ "Cola", "caja", 0.6, 0.5, 0.3, 0, 1.3, 4.32, NEGRO },
		-- patas cortas, cuerpo pegado al piso
		{ "PataD1", "linea", 0.42, 1.36, -0.6, 1.45, 1.95, -1.25, 0.28, CAOBA, esp = true },
		{ "PataD1", "linea", 1.45, 1.95, -1.25, 2.15, 0.1, -2.0, 0.18, VINO, esp = true },
		{ "PataD2", "linea", 0.42, 1.36, 0.05, 1.6, 1.95, 0.1, 0.28, CAOBA, esp = true },
		{ "PataD2", "linea", 1.6, 1.95, 0.1, 2.4, 0.1, 0.25, 0.18, VINO, esp = true },
		{ "PataD3", "linea", 0.42, 1.36, 0.65, 1.45, 2.0, 1.4, 0.28, CAOBA, esp = true },
		{ "PataD3", "linea", 1.45, 2.0, 1.4, 2.25, 0.1, 2.5, 0.18, VINO, esp = true },
	},
	pasiva = { nombre = "Ni muerta suelta", texto = "Si te matan de cerca, tu cabeza se queda clavada en la asesina: sangra y camina 25 % más lento 6 s. Y como cazas por el olor, ninguna invisible se te esconde a 16 studs." },
	alPulso = function(A, u)
		for _, v in A.enemigos(u, A.pos(u), 16) do
			if A.tiene(v, "invisible") then
				A.quitar(v, "invisible")
				A.texto(v, "¡TE OLIÓ!", Color3.fromRGB(255, 150, 90))
			end
		end
	end,
	alMorir = function(A, u, asesina)
		if not asesina or asesina == u or not A.viva(asesina) or (A.pos(asesina) - A.pos(u)).Magnitude > 24 then return end
		A.estado(asesina, "sangrado", 6, 6, u)
		A.estado(asesina, "lenta", 6, 0.25, u)
		A.fxPropio(u, "clavada", { victima = asesina.modelo, desde = A.pos(u), escala = A.escala(u), dura = 6 })
		A.sonido("morder", asesina, 0.7)
	end,
	poses = {
		abrir = { { 0 }, { 0.28, Cuerpo = { 0, -0.25, 1, 5, 0, 0 }, Cabeza = { 14, 0, 0 }, Mandibulas = 48, Antenas = { -30, 0, 0 }, Patas3 = { 0, -12, 0 } }, { 0.38, Cuerpo = { 0, -0.1, -0.4, -4, 0, 0 }, Mandibulas = 55 }, { 0.66, Cuerpo = { 0, 0, -0.9, -5, 0, 0 }, Cabeza = { 4, 0, 0 }, Mandibulas = 50 }, { 0.8 } },
		cerrar = { { 0, Mandibulas = 50 }, { 0.07, Mandibulas = -6, Cabeza = { -14, 0, 0 }, Cuerpo = { 0, 0, -0.9, -8, 0, 0 } }, { 0.32, Mandibulas = -4, Cabeza = { -6, 0, 0 }, Cuerpo = { 0, 0, -0.5, -4, 0, 0 } }, { 0.45 } },
		sacudeD = { { 0, Mandibulas = -6 }, { 0.16, Mandibulas = -6, Cabeza = { 10, 24, 10 }, Cuerpo = { 0.3, 0.1, 0, 0, 9, 6 }, Gaster = { 0, -18, 0 } }, { 0.38, Mandibulas = -6 }, { 0.44 } },
		sacudeI = { { 0, Mandibulas = -6 }, { 0.16, Mandibulas = -6, Cabeza = { -10, -24, -10 }, Cuerpo = { -0.3, 0.1, 0, 0, -9, -6 }, Gaster = { 0, 18, 0 } }, { 0.38, Mandibulas = -6 }, { 0.44 } },
		arranca = { { 0, Mandibulas = -6 }, { 0.12, Mandibulas = -6, Cabeza = { -18, 0, 0 }, Cuerpo = { 0, -0.2, -0.5, -8, 0, 0 } }, { 0.26, Cabeza = { 34, 0, 14 }, Cuerpo = { 0, 0.5, 1, 20, 0, 0 }, Mandibulas = 30 }, { 0.65 } },
		llamar = { { 0 }, { 0.18, Cuerpo = { 0, 0.7, 0.4, 26, 0, 0 }, Mandibulas = 50, Patas1 = { 30, 0, 0 }, Gaster = { 20, 0, 0 } }, { 0.3, Cuerpo = { 0, -0.3, 0, -6, 0, 0 }, Mandibulas = 20 }, { 0.46, Cuerpo = { 0, 0.8, 0.4, 28, 0, 0 }, Mandibulas = 60, Patas1 = { 35, 0, 0 }, Gaster = { 20, 0, 0 } }, { 0.6, Cuerpo = { 0, -0.4, -0.7, -10, 0, 0 }, Cabeza = { -10, 0, 0 }, Mandibulas = 45 }, { 1 } },
	},
	habilidades = {
		{ nombre = "Puntada", texto = "Se lanza con los sables abiertos y se prende: viajas pegada a la víctima 1.6 / 2 / 2.4 s, sacudiéndola (8 cada 0.4 s) y frenándola. A las más chicas que tú las clava al piso 1 s. Al final arranca: 10 / 15 / 20 y sangra. Solo la suelta un aturdimiento.",
			espera = 9, carga = 0.38, pose = "abrir", rango = 12,
			aviso = function(A, u) A.sonido("siseo", u, 0.8) end,
			usar = function(A, u, n)
				local s, e = u.serie, A.escala(u)
				local dist = ({ 14, 16, 19 })[n]
				local pinza = ({ 3.9, 4.4, 5 })[n] * e -- a qué distancia queda la víctima: en medio de los sables
				local dir = A.mira(u)
				local b = A.objetivo(u, dist + 3, 80)
				if b then
					local d = A.plano(A.pos(b) - A.pos(u))
					if d.Magnitude > 0.5 then
						dir = d.Unit
						dist = math.min(dist, math.max(1, d.Magnitude - pinza))
					end
				end
				A.mover(u, dir * dist / 0.28, 0.28)
				A.fx("polvo", { pos = A.pies(u), n = 6 })
				local v
				for _ = 1, 10 do -- por pasos y no por reloj: con retraso de red también alcanza
					for _, x in A.enCono(u, pinza + 1, 110) do v = x break end
					if v or not A.esperar(u, 0.04) then break end
				end
				if not A.viva(u) or u.serie ~= s then return end
				A.pose(u, "cerrar")
				A.sonido("morder", u, 0.75)
				if not v then return end -- mordió el aire: gasta la espera completa
				local dura = ({ 1.6, 2, 2.4 })[n]
				A.ocupar(u, dura + 0.2)
				A.texto(v, "¡PRENDIDA!", Color3.fromRGB(255, 110, 80))
				A.fx("temblor", { fuerza = 0.8, pos = A.pos(u) })
				A.fx("estallido", { pos = A.pos(v), color = C_CABEZA, n = 8, tam = 0.5 })
				A.estado(v, "lenta", dura, 0.45, u)
				if v.forma < u.forma then A.estado(v, "enredada", 1, nil, u) end
				local lado, tic, t1 = 1, os.clock(), os.clock()
				while os.clock() - t1 < dura and A.viva(v) do
					if os.clock() >= tic then
						tic += 0.4
						lado = -lado
						A.pose(u, if lado > 0 then "sacudeD" else "sacudeI")
						A.sonido("herida", v, 1.3)
						A.danar(u, v, 8, "PRENDIDA", { empuje = 0 })
						if not A.viva(v) then break end
					end
					-- sigue a la víctima aunque corra: va colgada de los sables
					local d = A.plano(A.pos(u) - A.pos(v))
					if d.Magnitude > 30 then break end
					local lejos = math.max(pinza, 2.4 * e + 1.7 * A.escala(v))
					local meta = A.pos(v) + (if d.Magnitude > 0.2 then d.Unit else -dir) * lejos
					local vel = A.plano(meta - A.pos(u)) / 0.14 + A.plano(v.raiz.AssemblyLinearVelocity) * 0.8
					if vel.Magnitude > 75 then vel = vel.Unit * 75 end
					A.mover(u, vel, 0.16)
					A.mirar(u, A.pos(v))
					if not A.esperar(u, 0.08) then return end -- la aturdieron, murió o cambió: suelta
				end
				if not A.viva(v) then return end
				A.pose(u, "arranca")
				if not A.esperar(u, 0.2) or not A.viva(v) then return end
				A.danar(u, v, ({ 10, 15, 20 })[n], "ARRANCA")
				A.estado(v, "sangrado", 3, 3 + n, u)
				A.fx("estallido", { pos = A.pos(v), color = { Color3.fromRGB(150, 25, 20), C_CABEZA }, n = 14, fuerza = 26, tam = 0.6 })
				A.sonido("romper", v, 1.3)
			end },
		{ nombre = "Río de marabunta", texto = "Golpea el suelo y la columna pasa 4 s por donde miras: arrastra a las enemigas con la corriente, 5 / 7 cada medio segundo. Tú y las tuyas corren 35 % más adentro. Se escapa saliendo por un lado.",
			espera = 20, carga = 0.6, pose = "llamar", rango = 16,
			aviso = function(A, u, n)
				local m = A.mira(u)
				local largo, ancho = ({ 0, 38, 46 })[n], ({ 0, 10, 12 })[n]
				u.mem.rio = { o = A.pies(u) - m * 12, m = m, largo = largo, ancho = ancho }
				A.fxPropio(u, "franja", { o = u.mem.rio.o, m = m, largo = largo, ancho = ancho, dura = 0.6 })
				A.sonido("alerta", u, 0.8)
				A.fx("temblor", { fuerza = 0.7, pos = A.pos(u) })
			end,
			usar = function(A, u, n)
				local r = u.mem.rio
				if not r then return false end
				local DURA = 4
				A.fxPropio(u, "rio", { o = r.o, m = r.m, largo = r.largo, ancho = r.ancho, dura = DURA })
				A.sonido("desplome", u, 1.5)
				A.fx("temblor", { fuerza = 1.4, pos = A.pos(u) })
				local function adentro(x, frente)
					local d = A.plano(A.pos(x) - r.o)
					local av = d:Dot(r.m)
					return av > -2 and av < frente and (d - r.m * av).Magnitude < r.ancho / 2 + A.radio(x) * 0.4
				end
				local t0 = os.clock()
				while os.clock() - t0 < DURA and u.raiz.Parent do
					local frente = math.min(r.largo, 14 + (os.clock() - t0) * 40)
					local medio = r.o + r.m * r.largo / 2 + Vector3.new(0, 2, 0)
					for _, v in A.enemigos(u, medio, r.largo / 2 + 8) do
						if adentro(v, frente) then
							A.danar(u, v, ({ 0, 5, 7 })[n], "MARABUNTA", { empuje = 0 })
							A.estado(v, "lenta", 0.7, 0.3, u)
							-- empujones, no cadenas: entre uno y otro puede caminar y salirse
							if A.viva(v) and v ~= u.mem.presa and not A.tiene(v, "firme") and not A.tiene(v, "inmune") then
								A.mover(v, r.m * 28 / math.sqrt(A.escala(v)), 0.26)
							end
						end
					end
					for _, x in A.aliadas(u, medio, r.largo / 2 + 8, true) do
						if adentro(x, frente) then A.estado(x, "rapida", 0.8, 0.35, u) end
					end
					A.sonido("cavar", r.o + r.m * math.min(frente, r.largo) * 0.6, 1.8)
					task.wait(0.5)
				end
			end },
	},
	fx = {
		clavada = function(C, p)
			local poner = cabezaSuelta(C, (p.escala or 1) * 0.75, p.dura + 0.2)
			local lado = Vector3.new(0, 0, 1)
			local r0 = C.raiz(p.victima)
			if r0 then
				local d = r0.CFrame:PointToObjectSpace(p.desde) * Vector3.new(1, 0, 1)
				if d.Magnitude > 0.1 then lado = d.Unit end
			end
			C.cuadros(p.dura, function(k)
				local r = C.raiz(p.victima)
				if not r then error("fin") end
				local s = p.victima:GetAttribute("Escala") or 1
				local en = lado * 1.3 * s + Vector3.new(0, 0.5 * s, 0)
				poner(r.CFrame * CFrame.lookAt(en, Vector3.new(0, 0.2 * s, 0)) * CFrame.Angles(0, 0, math.sin(k * 40) * 0.05))
			end)
		end,
		-- por dónde va a pasar la columna
		franja = function(C, p)
			local cf = CFrame.lookAt(p.o, p.o + p.m)
			for i = 0, 9 do
				local q = C.pieza({ Size = Vector3.new(p.ancho, 0.14, p.largo / 10 - 0.5), CFrame = cf * CFrame.new(0, 0.12, -(i + 0.5) * p.largo / 10), Color = Color3.fromRGB(150, 60, 35), Transparency = 1 }, p.dura + 0.4)
				task.delay(i * 0.04, function() C.tween(q, 0.2, { Transparency = 0.62 }) end)
				task.delay(p.dura, function() C.tween(q, 0.35, { Transparency = 1 }) end)
			end
		end,
		-- la columna: obreras corriendo en medio y soldado de guardia en las orillas con los sables arriba
		rio = function(C, p)
			local base, lista = CFrame.lookAt(p.o, p.o + p.m), {}
			local VEL = 30
			for i = 1, 46 do
				local s = C.azar:NextNumber(0.8, 1.35)
				lista[i] = {
					a = C.pieza({ Size = Vector3.new(0.7, 0.6, 1.9) * s, Color = C_CUERPO:Lerp(C_CABEZA, C.azar:NextNumber(0, 0.5)) }, p.dura + 1.5),
					b = C.pieza({ Size = Vector3.new(2.1, 0.14, 0.7) * s, Color = C_SABLE }, p.dura + 1.5),
					c = C.pieza({ Size = Vector3.new(0.9, 0.7, 0.7) * s, Color = C_CABEZA }, p.dura + 1.5),
					x = C.azar:NextNumber(-0.46, 0.46) * p.ancho, z = C.azar:NextNumber(0, p.largo), f = C.azar:NextNumber(0, 6), s = s, v = C.azar:NextNumber(0.85, 1.15),
				}
			end
			local guardias = {}
			for i = 1, 10 do
				local lado = if i % 2 == 0 then 1 else -1
				local poner = cabezaSuelta(C, 0.9, p.dura + 1)
				local cuerpo = C.pieza({ Size = Vector3.new(0.9, 0.8, 2.2), Color = C_CUERPO }, p.dura + 1)
				guardias[i] = { poner = poner, cuerpo = cuerpo, z = (i - 0.5) / 10 * p.largo, x = lado * (p.ancho / 2 + 1.2), lado = lado }
			end
			C.cuadros(p.dura + 1, function(k)
				local t = k * (p.dura + 1)
				local frente = math.min(p.largo, 14 + t * 40)
				for _, h in lista do
					local z = (h.z + t * VEL * h.v) % p.largo
					-- al principio nadie va más adelante que el frente; al final la cola se acaba de ir
					local fuera = z > frente or (t > p.dura and z < (t - p.dura) * p.largo)
					local cf = base * CFrame.new(h.x + math.sin(t * 5 + h.f) * 0.5, 0.75 * h.s + math.abs(math.sin(t * 17 + h.f)) * 0.35, -z) * CFrame.Angles(0, math.sin(t * 6 + h.f) * 0.2, 0)
					h.a.CFrame, h.b.CFrame, h.c.CFrame = cf, cf * CFrame.new(0, -0.3, 0) * CFrame.Angles(0, math.sin(t * 30 + h.f) * 0.35, 0), cf * CFrame.new(0, 0.05, -1.2 * h.s)
					local alfa = if fuera then 1 else 0
					h.a.Transparency, h.b.Transparency, h.c.Transparency = alfa, alfa, alfa
				end
				for i, g in guardias do
					local sube = if g.z < frente and t < p.dura then math.min(1, (frente - g.z) / 6) else 0
					local cf = base * CFrame.new(g.x, -2.5 + 3.6 * sube, -g.z) * CFrame.Angles(0, -g.lado * math.pi / 2, 0) * CFrame.Angles(0.45 + math.sin(t * 7 + i) * 0.12, 0, 0)
					g.poner(cf * CFrame.new(0, 0, -1.4))
					g.cuerpo.CFrame = cf * CFrame.new(0, -0.2, 1)
				end
			end)
		end,
	},
}
