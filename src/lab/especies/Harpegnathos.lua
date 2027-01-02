-- Saltadora de la India: encadena brincos mientras atine (E) y reta a una sola rival a duelo de antenas (F).
local CANELA, OXIDO, CAFE, NOCHE, CARBON = 0xA65A2A, 0x8A4320, 0x5E2E1A, 0x2C1A15, 0x3E2720
local PAJA, MIEL, MARFIL, OJO, BRILLO = 0xE0AE5C, 0xC48A3C, 0xF0D9A8, 0x14100F, 0xA9B7C4

local ORO = Color3.fromRGB(255, 205, 110)
local GRIS = Color3.fromRGB(215, 210, 200)

local function enAire(A, v)
	local p = A.pos(v)
	return p.Y - A.suelo(p).Y > 1.5 * A.escala(v) + 2
end
local function poner(u, k, segs)
	u.esperas[k] = os.clock() + segs
	if u.jugador then u.jugador:SetAttribute("LabEspera" .. k, workspace:GetServerTimeNow() + segs) end
end
-- daño de habilidad que también cuenta para el duelo
local function pegar(A, u, v, n, etiqueta)
	local r = A.danar(u, v, n, etiqueta, { empuje = 0 })
	local d = u.mem.duelo
	if d and d.v == v then d.hecho += r end
	return r
end

local function coronar(A, u, n)
	local m = u.mem
	m.madre = os.clock() + 9
	A.pose(u, "coronada")
	A.mostrar(u, "Hinchado", true)
	A.sonido("evolucionar", u, 1.1)
	A.fx("aura", { modelo = u.modelo, color = ORO, n = 16, dura = 0.9 })
	A.texto(u, "¡REPRODUCTORA!", ORO)
	A.curar(u, u, ({ 0, 45, 70 })[n], "DUELO")
	A.estado(u, "furia", 9, 0.3, u)
	A.estado(u, "regenera", 9, 5, u)
end

return {
	nombre = "Saltadora de la India", cientifico = "Harpegnathos saltator", rol = "Asesina",
	lema = "Brinca, te avienta al aire y ahí mismo te atrapa.",
	real = "Salta varias veces el largo de su cuerpo y puede atrapar presas en el aire. Cuando falta la reina, las obreras se baten en duelos de antenas y las ganadoras empiezan a poner huevos. A ellas se les encoge el cerebro, y les vuelve a crecer si dejan de ser reproductoras.",
	stats = { vida = 0.78, dano = 1.14, velocidad = 1.12, espera = 0.9, escala = 0.95 },
	salto = 1.8,
	crece = { Cabeza = { 0.96, 1, 1.02, 1.05 } }, -- no tiene castas de obreras: todas son iguales
	articulaciones = {
		Cabeza = { 0, 1.75, -1.2 }, Gaster = { 0, 1.6, 1.62 }, Cola = { 0, 1.62, 3.0 },
		MandibulaD = { 0.26, 1.62, -2.75 }, AntenaD = { 0.2, 2.02, -2.6 },
	},
	padres = { Hinchado = "Gaster" }, ocultos = { "Hinchado" },
	modelo = {
		-- tórax delgado, como de avispa
		{ "Torax", "caja", 0.66, 0.62, 1.7, 0, 1.66, 0, OXIDO },
		{ "Torax", "caja", 0.78, 0.66, 0.74, 0, 1.76, -0.6, CANELA, rx = 8 },
		{ "Torax", "caja", 0.54, 0.26, 0.56, 0, 2.02, 0.02, CANELA },
		{ "Torax", "caja", 0.58, 0.56, 0.6, 0, 1.68, 0.68, CAFE, rx = 16 },
		{ "Torax", "caja", 0.34, 0.36, 0.5, 0, 1.76, -1.08, CAFE },
		{ "Torax", "caja", 0.2, 0.22, 0.4, 0, 1.5, 1.08, CAFE },
		{ "Torax", "caja", 0.5, 0.7, 0.44, 0, 1.72, 1.36, CANELA },
		-- cabeza alargada con los ojos hasta adelante
		{ "Cabeza", "caja", 0.84, 0.72, 1.44, 0, 1.76, -1.95, OXIDO },
		{ "Cabeza", "caja", 0.66, 0.2, 1.1, 0, 2.14, -1.82, CANELA },
		{ "Cabeza", "caja", 0.7, 0.56, 0.36, 0, 1.74, -1.32, CAFE },
		{ "Cabeza", "caja", 0.5, 0.28, 0.24, 0, 1.56, -2.72, MIEL },
		{ "Cabeza", "caja", 0.34, 0.6, 0.6, 0.45, 1.98, -2.38, OJO, esp = true },
		{ "Cabeza", "caja", 0.08, 0.2, 0.18, 0.61, 2.14, -2.5, BRILLO, esp = true },
		-- pinzas de sable: largas, delgadas y curvadas hacia arriba
		{ "MandibulaD", "linea", 0.26, 1.62, -2.75, 0.34, 1.42, -3.35, 0.22, MIEL, esp = true },
		{ "MandibulaD", "linea", 0.34, 1.42, -3.35, 0.34, 1.42, -3.95, 0.19, PAJA, esp = true },
		{ "MandibulaD", "linea", 0.34, 1.42, -3.95, 0.28, 1.72, -4.5, 0.17, PAJA, esp = true },
		{ "MandibulaD", "linea", 0.28, 1.72, -4.5, 0.2, 2.2, -4.85, 0.14, PAJA, esp = true },
		{ "MandibulaD", "linea", 0.2, 2.2, -4.85, 0.1, 2.72, -4.98, 0.1, MARFIL, esp = true },
		{ "MandibulaD", "caja", 0.16, 0.16, 0.1, 0.2, 1.52, -3.6, MARFIL, esp = true },
		-- antenas largas: son sus espadas en el duelo
		{ "AntenaD", "linea", 0.2, 2.02, -2.6, 0.85, 3.0, -3.0, 0.11, MIEL, esp = true },
		{ "AntenaD", "linea", 0.85, 3.0, -3.0, 1.25, 2.85, -3.9, 0.1, PAJA, esp = true },
		{ "AntenaD", "linea", 1.25, 2.85, -3.9, 1.4, 2.4, -4.6, 0.09, PAJA, esp = true },
		-- abdomen largo y oscuro
		{ "Gaster", "caja", 0.72, 0.72, 0.4, 0, 1.64, 1.86, CAFE },
		{ "Gaster", "caja", 0.96, 0.94, 0.7, 0, 1.68, 2.35, NOCHE },
		{ "Gaster", "caja", 0.86, 0.84, 0.16, 0, 1.68, 2.76, MIEL },
		{ "Gaster", "caja", 0.68, 0.16, 0.6, 0, 2.16, 2.34, CARBON },
		{ "Cola", "caja", 0.94, 0.92, 0.62, 0, 1.66, 3.16, NOCHE },
		{ "Cola", "caja", 0.7, 0.68, 0.5, 0, 1.62, 3.66, CARBON },
		{ "Cola", "caja", 0.4, 0.38, 0.32, 0, 1.58, 4.02, CAFE },
		{ "Cola", "linea", 0, 1.56, 4.1, 0, 1.44, 4.6, 0.08, OJO },
		-- la reproductora: el abdomen se hincha y se le asoma la piel clara entre las placas
		{ "Hinchado", "caja", 1.42, 1.32, 0.46, 0, 1.72, 2.12, NOCHE },
		{ "Hinchado", "caja", 1.34, 1.24, 0.3, 0, 1.72, 2.46, MARFIL },
		{ "Hinchado", "caja", 1.6, 1.46, 0.5, 0, 1.74, 2.8, NOCHE },
		{ "Hinchado", "caja", 1.42, 1.3, 0.3, 0, 1.72, 3.16, MARFIL },
		{ "Hinchado", "caja", 1.34, 1.22, 0.42, 0, 1.7, 3.5, NOCHE },
		-- patas claras; las de atrás, de resorte
		{ "PataD1", "linea", 0.3, 1.5, -0.62, 1.3, 2.35, -1.2, 0.19, MIEL, esp = true },
		{ "PataD1", "linea", 1.3, 2.35, -1.2, 2.05, 0.08, -2.2, 0.13, PAJA, esp = true },
		{ "PataD2", "linea", 0.3, 1.5, 0.05, 1.4, 2.75, 0.45, 0.24, MIEL, esp = true },
		{ "PataD2", "linea", 1.4, 2.75, 0.45, 2.3, 0.08, 0.1, 0.14, PAJA, esp = true },
		{ "PataD3", "linea", 0.3, 1.5, 0.62, 1.3, 3.1, 1.85, 0.27, MIEL, esp = true },
		{ "PataD3", "linea", 1.3, 3.1, 1.85, 1.95, 1.0, 2.95, 0.17, PAJA, esp = true },
		{ "PataD3", "linea", 1.95, 1.0, 2.95, 2.25, 0.08, 3.4, 0.11, MARFIL, esp = true },
	},

	pasiva = { nombre = "Caza al vuelo", texto = "Brinca casi el doble de alto y le pega 40 % más fuerte a quien esté en el aire." },
	antesDeMorder = function(A, u, v, n)
		if enAire(A, v) then
			A.texto(v, "¡AL VUELO!", ORO)
			return n * 1.4
		end
		return n
	end,
	alMorder = function(A, u, v, n)
		local d = u.mem.duelo
		if d and d.v == v then d.hecho += n end
	end,
	alRecibir = function(A, u, atacante, n)
		local d = u.mem.duelo
		if not d then return n end
		if atacante == d.v then
			d.recibido += n
			return n
		end
		return n * 0.4 -- las demás respetan el duelo
	end,
	alPulso = function(A, u)
		local m = u.mem
		if not m.madre then return end
		local falta = m.madre - os.clock()
		if falta > 0 then
			A.recurso(u, "Reproductora", falta, 9, ORO)
		else
			m.madre = nil
			A.mostrar(u, "Hinchado", false)
			A.recurso(u, nil)
		end
	end,

	poses = {
		-- resorte: se aplasta, sale disparada, y cierra las pinzas de abajo hacia arriba
		resorte = {
			{ 0 },
			{ 0.2, Cuerpo = { 0, -0.95, 0.7, 12, 0, 0 }, Cabeza = { -14, 0, 0 }, Mandibulas = 32, Antenas = { 30, 0, 0 }, Patas3 = { 0, 25, 0 }, Patas2 = { 0, 14, 0 } },
			{ 0.32, Cuerpo = { 0, 0.4, -0.4, 26, 0, 0 }, Cabeza = { -18, 0, 0 }, Mandibulas = 40, Antenas = { 55, 0, 0 }, Patas1 = { 35, 0, 0 }, Patas2 = { -30, 0, 0 }, Patas3 = { -50, 0, 0 }, Gaster = { 14, 0, 0 } },
			{ 0.54, Cuerpo = { 0, 0, -0.5, -12, 0, 0 }, Cabeza = { -26, 0, 0 }, Mandibulas = 40, Antenas = { 40, 0, 0 }, Patas1 = { 25, 0, 0 }, Patas3 = { -20, 0, 0 } },
			{ 0.62, Cuerpo = { 0, 0.5, -0.8, 18, 0, 0 }, Cabeza = { 34, 0, 0 }, Mandibulas = 0 },
			{ 0.95 },
		},
		-- la tercera: en vez de aventar hacia arriba, azota contra el piso
		azote = {
			{ 0, Cuerpo = { 0, 0.9, -0.3, 24, 0, 0 }, Cabeza = { 34, 0, 0 }, Mandibulas = 4 },
			{ 0.12, Cuerpo = { 0, 1.1, 0, 28, 0, 0 }, Cabeza = { 38, 0, 0 }, Mandibulas = 0 },
			{ 0.22, Cuerpo = { 0, -0.4, -0.8, -16, 0, 0 }, Cabeza = { -36, 0, 0 }, Mandibulas = 0, Gaster = { -25, 0, 0 } },
			{ 0.6 },
		},
		-- se para alta, con las antenas en guardia
		reto = {
			{ 0 },
			{ 0.25, Cuerpo = { 0, 0.9, 0.5, 18, 0, 0 }, Cabeza = { 6, 0, 0 }, Antenas = { 55, 0, 0 }, Mandibulas = 25, Patas1 = { 20, 0, 0 } },
			{ 0.5, Cuerpo = { 0, 0.9, 0.5, 18, 0, 0 }, Cabeza = { 6, 0, 0 }, Antenas = { 55, 0, 0 }, Mandibulas = 25, Patas1 = { 20, 0, 0 } },
			{ 0.75 },
		},
		-- un paso al frente y azota a la otra con las antenas, derecha e izquierda
		antenazo = {
			{ 0, Antenas = { 30, 0, 0 } },
			{ 0.2, Cuerpo = { 0, 0.6, 0.5, 14, 0, 0 }, AntenaD = { 62, -20, 0 }, AntenaI = { 62, 20, 0 } },
			{ 0.3, Cuerpo = { 0, 0.3, -0.9, -6, 10, 0 }, AntenaD = { -48, 20, 0 }, AntenaI = { 50, 20, 0 } },
			{ 0.4, Cuerpo = { 0, 0.3, -0.7, -6, -10, 0 }, AntenaD = { 50, -20, 0 }, AntenaI = { -48, -20, 0 } },
			{ 0.5, Cuerpo = { 0, 0.3, -0.9, -6, 10, 0 }, AntenaD = { -48, 20, 0 }, AntenaI = { 50, 20, 0 } },
			{ 0.75, Cuerpo = { 0, 0, 0.5, 4, 0, 0 }, Antenas = { 30, 0, 0 } },
			{ 0.95 },
		},
		coronada = {
			{ 0 },
			{ 0.25, Cuerpo = { 0, 1.0, 0.2, 24, 0, 0 }, Antenas = { 60, 0, 0 }, Mandibulas = 40, Gaster = { 14, 0, 0 } },
			{ 0.8, Cuerpo = { 0, 1.0, 0.2, 24, 0, 0 }, Antenas = { 60, 0, 0 }, Mandibulas = 40, Gaster = { 14, 0, 0 } },
			{ 1.1 },
		},
		-- la que pierde agacha la cabeza y las antenas
		sumisa = {
			{ 0 },
			{ 0.25, Cuerpo = { 0, -0.8, 0.4, -6, 0, 0 }, Cabeza = { -24, 0, 0 }, Antenas = { -50, 0, 0 } },
			{ 1.3, Cuerpo = { 0, -0.8, 0.4, -6, 0, 0 }, Cabeza = { -24, 0, 0 }, Antenas = { -50, 0, 0 } },
			{ 1.6 },
		},
	},

	fx = {
		-- dos azotes finos que se cruzan entre las cabezas
		latigazo = function(C, p)
			local a, b = C.raiz(p.a), C.raiz(p.b)
			if not a or not b then return end
			local s = p.a:GetAttribute("Escala") or 1
			local base = CFrame.lookAt(a.Position, Vector3.new(b.Position.X, a.Position.Y, b.Position.Z)) * CFrame.new(0, 0.9 * s, -4 * s)
			for i, lado in { 1, -1 } do
				task.delay((i - 1) * 0.1, function()
					local q = C.pieza({ Size = Vector3.new(0.1, 0.1, 3) * s, Color = Color3.fromRGB(240, 215, 165), CFrame = base * CFrame.Angles(0.5, lado * 0.8, 0), Transparency = 0.2 }, 0.2)
					C.tween(q, 0.18, { CFrame = base * CFrame.Angles(-0.5, -lado * 0.8, 0), Transparency = 1 })
					C.sonido("golpe", base.Position, 1.9 + i * 0.2)
				end)
			end
			C.efectos.estallido({ pos = b.Position + (a.Position - b.Position).Unit * 2, color = Color3.fromRGB(225, 200, 150), n = 5, tam = 0.3 * s, fuerza = 12, dura = 0.35 })
		end,
	},

	habilidades = {
		{ nombre = "Salto encadenado", texto = "Salta 17 / 20 / 24 pasos y cierra las pinzas: 12 / 16 / 20 de daño y la avienta hacia arriba. Si atina puede saltar otra vez al instante; la tercera la azota contra el piso. Si falla, espera.",
			espera = 7, carga = 0.22, pose = "resorte", rango = 17,
			aviso = function(A, u) A.sonido("morder", u, 1.5) end,
			usar = function(A, u, n)
				local m, s = u.mem, A.escala(u)
				local paso = if m.vence and os.clock() < m.vence then m.cadena + 1 else 1
				local vez = (m.vez or 0) + 1
				m.vez, m.vence = vez, nil
				local largo = ({ 17, 20, 24 })[n] * (if m.madre then 0.7 else 1) -- reproductora: más fuerte, pero brinca menos
				local v, t, destino = A.objetivo(u, largo, 80), 0.34, nil
				if v then
					-- calcula dónde va a estar, también si viene cayendo
					local vel, p = v.raiz.AssemblyLinearVelocity, A.pos(v)
					local lugar = p + A.plano(vel) * t * 0.6
					local piso = A.suelo(lugar)
					local alto = if enAire(A, v) then math.clamp(p.Y + vel.Y * t - workspace.Gravity * t * t / 2 - piso.Y - 1.5 * A.escala(v), 0, 14) else 0
					local d = A.plano(lugar - A.pos(u))
					local dir = if d.Magnitude > 0.1 then d.Unit else A.mira(u)
					local abajo = A.suelo(A.pos(u) + dir * math.max(0, d.Magnitude - A.radio(v) - 3 * s))
					destino = Vector3.new(abajo.X, math.max(abajo.Y, piso.Y + alto), abajo.Z)
					A.mirar(u, p)
				else
					destino = A.frente(u, largo * 0.85)
				end
				A.ocupar(u, t + 0.15)
				A.fx("polvo", { pos = A.pies(u), n = 6 })
				A.sonido("alas", u, 1.8)
				A.saltar(u, destino, t, function()
					local cerca = 4.2 * s + 2
					local b = if v and A.viva(v) and A.plano(A.pos(v) - A.pos(u)).Magnitude - A.radio(v) < cerca then v else A.enCono(u, cerca, 90)[1]
					if not b then return end
					local aire = enAire(A, b)
					local dano = ({ 12, 16, 20 })[n] * (if aire then 1.4 else 1) * (if paso == 3 then 1.4 else 1)
					A.sonido("morder", u, 0.9 + paso * 0.2)
					A.fx("tajo", { modelo = u.modelo, color = Color3.fromRGB(245, 225, 175), tam = 0.8 })
					if aire then A.texto(b, "¡EN EL AIRE!", ORO) end
					pegar(A, u, b, dano, if paso == 3 then "AZOTE" else "PINZA " .. paso)
					if paso < 3 then
						if A.viva(b) and not A.tiene(b, "firme") then A.mover(b, Vector3.new(0, 64 / A.escala(b) ^ 0.25, 0), 0.12, true) end
						m.cadena, m.vence = paso, os.clock() + 2.2
						poner(u, 1, 0)
						task.delay(2.2, function()
							-- no la siguió: ahora sí espera
							if A.viva(u) and u.mem == m and m.vez == vez and not (u.jugador and u.jugador:GetAttribute("LabSinEsperas")) then poner(u, 1, 6) end
						end)
					else
						A.pose(u, "azote")
						if A.viva(b) then
							if not A.tiene(b, "firme") then A.mover(b, Vector3.new(0, -80, 0), 0.15) end
							A.estado(b, "enredada", 0.7, 1, u)
						end
						task.wait(0.18)
						A.fx("polvo", { pos = A.pies(b), n = 14, fuerza = 20 })
						A.fx("temblor", { fuerza = 0.9, pos = A.pos(u) })
						A.sonido("golpe", u, 0.6)
					end
				end)
				return true
			end },
		{ nombre = "Duelo de antenas", texto = "Reta a una sola rival por 3 s: la azota tres veces con las antenas (11 / 15). Gana quien haga más daño; si la rival se sale del ruedo, pierde. Al ganar se vuelve reproductora 9 s: se cura 45 / 70, pega 30 % más, pero brinca menos. Si pierde, queda débil.",
			espera = 20, carga = 0.45, pose = "reto", rango = 10,
			cuando = function(A, u) return not u.mem.duelo and not u.mem.madre and u.hum.Health > u.hum.MaxHealth * 0.25 end,
			aviso = function(A, u) A.sonido("alerta", u, 1.5) end,
			usar = function(A, u, n)
				if u.mem.duelo then return false end
				local v = A.objetivo(u, 13, 100)
				if not v then
					A.texto(u, "No hay a quién retar", GRIS)
					return false
				end
				local m = u.mem
				local d = { v = v, hecho = 0, recibido = 0 }
				m.duelo = d
				local ruedo, centro = 15 + A.radio(v), (A.pos(u) + A.pos(v)) / 2
				A.texto(v, "¡DUELO!", ORO)
				local z = A.charco(u, { pos = A.suelo(centro), radio = ruedo, dura = 3.4, tipo = "anillo", color = Color3.fromRGB(205, 165, 105), alfa = 0.1 })
				local huyo, sigue = false, true
				local function rumbo()
					local x = A.plano(A.pos(v) - A.pos(u))
					return if x.Magnitude > 0.1 then x.Unit else A.mira(u)
				end
				for _ = 1, 3 do
					A.mirar(u, A.pos(v))
					A.pose(u, "antenazo")
					sigue = A.esperar(u, 0.3)
					if not sigue or not A.viva(v) then break end
					if A.plano(A.pos(v) - A.pos(u)).Magnitude - A.radio(v) < 13 then
						A.fxPropio(u, "latigazo", { a = u.modelo, b = v.modelo })
						pegar(A, u, v, ({ 0, 11, 15 })[n], "ANTENAZO")
						-- una avanza y la otra retrocede, como en los duelos de verdad
						A.mover(u, rumbo() * 16, 0.14)
						if A.viva(v) and not A.tiene(v, "firme") then A.mover(v, rumbo() * 18, 0.14) end
					end
					sigue = A.esperar(u, 0.4)
					if not sigue or not A.viva(v) then break end
					A.mover(u, rumbo() * -14, 0.14)
					sigue = A.esperar(u, 0.3)
					if not sigue then break end
					if A.plano(A.pos(v) - centro).Magnitude > ruedo + 2 then huyo = true break end
				end
				z.fin()
				if m.duelo == d then m.duelo = nil end
				if not sigue or u.mem ~= m then return true end
				if huyo then A.texto(v, "HUYÓ", GRIS) end
				if huyo or not A.viva(v) or d.hecho >= d.recibido then
					coronar(A, u, n)
					if A.viva(v) then
						A.estado(v, "debil", 4, 0.25, u)
						A.pose(v, "agachada")
						task.wait(1)
						if A.viva(v) then A.pose(v, nil) end
					end
				else
					A.pose(u, "sumisa")
					A.texto(u, "PERDIÓ EL DUELO", GRIS)
					A.estado(u, "debil", 4, 0.25, u)
				end
				return true
			end },
	},
}
