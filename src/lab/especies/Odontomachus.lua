-- Mandíbula trampa: abre las pinzas a 180 grados, las traba y las suelta de golpe.
local CAFE, ROJIZO, NEGRO, AMBAR = 0x4A2418, 0x6E3420, 0x24130F, 0xA8692F
local PINZA, PUNTA, BRILLO = 0x8E4A24, 0x3A1B12, 0x8A4A30
local MARFIL = Color3.fromRGB(240, 225, 195)

local function plano(v) return Vector3.new(v.X, 0, v.Z) end

-- deja las pinzas abiertas y trabadas: el siguiente mordisco es un chasquido
local function armar(A, u)
	u.mem.armada, u.mem.corre = true, false
	A.pose(u, "abierta")
end
local function soltar(u) u.mem.armada, u.mem.corre, u.mem.cierre = false, false, os.clock() end

-- sale volando: tumba a las que encuentre en el camino y, si se topa con un muro, se estrella
local function lanzar(A, u, v, dir, n)
	if not A.viva(v) or A.tiene(v, "firme") or A.tiene(v, "inmune") then return end
	local s = A.escala(v)
	A.mover(v, dir * ({ 62, 72, 84 })[n] / math.sqrt(s) + Vector3.new(0, 34, 0), 0.45, true)
	A.pose(v, "giro", 1.4)
	task.spawn(function()
		local filtro = RaycastParams.new()
		filtro.FilterType = Enum.RaycastFilterType.Include
		filtro.FilterDescendantsInstances = { workspace.Mundo }
		local ya = { [v] = true }
		for _ = 1, 10 do
			task.wait(0.05)
			if not A.viva(v) then return end
			local pos = A.pos(v)
			for _, otra in A.enemigos(u, pos, 2.4 * s) do
				if not ya[otra] then
					ya[otra] = true
					A.danar(u, otra, ({ 10, 15, 21 })[n], "BOLICHE", { empuje = 0 })
					A.empujar(otra, pos - dir * 3, 36, 22)
				end
			end
			if workspace:Raycast(pos, dir * (1.5 + 2.4 * s), filtro) then
				A.fx("polvo", { pos = pos + dir * 2 * s, n = 14, fuerza = 20 })
				A.fx("temblor", { fuerza = 1, pos = pos })
				A.sonido("caida", v, 0.6)
				A.danar(u, v, ({ 12, 18, 25 })[n], "ESTRELLADA", { empuje = 0 })
				A.estado(v, "aturdida", 0.6, 1, u)
				return
			end
		end
	end)
end

return {
	nombre = "Hormiga de mandíbula trampa", cientifico = "Odontomachus bauri", rol = "Cazadora",
	lema = "Un chasquido y te manda a volar. O sale volando ella.",
	real = "Abre las mandíbulas 180 grados y las deja trabadas; unos pelitos largos son el gatillo. Se cierran a más de 100 km/h, en menos de un milisegundo. Si las cierra contra el piso o contra una intrusa, sale disparada por los aires y así escapa.",
	stats = { vida = 0.85, dano = 0.95, velocidad = 1.15, alcance = 1.1 },
	padres = { Gatillo = "Cabeza" },
	crece = { Cabeza = { 0.94, 1, 1.06, 1.12 }, Mandibula = { 0.92, 1, 1.08, 1.16 } },
	articulaciones = {
		Cabeza = { 0, 1.75, -1.2 }, Gaster = { 0, 1.55, 1.75 }, Cola = { 0, 1.62, 3.1 },
		MandibulaD = { 0.2, 1.62, -3.2 }, AntenaD = { 0.3, 2.05, -2.85 },
	},
	modelo = {
		-- tórax delgado y largo, con el pronoto abombado
		{ "Torax", "caja", 0.78, 0.7, 2.0, 0, 1.62, 0, CAFE },
		{ "Torax", "caja", 0.94, 0.74, 0.86, 0, 1.8, -0.62, ROJIZO, rx = -10 },
		{ "Torax", "caja", 0.6, 0.4, 0.84, 0, 1.96, 0.22, ROJIZO, rx = 6 },
		{ "Torax", "caja", 0.62, 0.5, 0.6, 0, 1.78, 0.86, CAFE, rx = 14 },
		{ "Torax", "caja", 0.4, 0.4, 0.6, 0, 1.72, -1.2, NEGRO },
		-- pecíolo: un cono que termina en espina, rasgo de Odontomachus
		{ "Torax", "caja", 0.28, 0.28, 0.9, 0, 1.44, 1.35, NEGRO },
		{ "Torax", "caja", 0.5, 0.66, 0.4, 0, 1.76, 1.42, ROJIZO },
		{ "Torax", "caja", 0.32, 0.4, 0.28, 0, 2.2, 1.46, CAFE },
		{ "Torax", "linea", 0, 2.3, 1.46, 0, 2.72, 1.62, 0.13, NEGRO },
		-- cabeza larga: angosta atrás, ancha donde van los ojos y con un surco en medio
		{ "Cabeza", "caja", 0.98, 0.74, 1.3, 0, 1.76, -1.9, ROJIZO },
		{ "Cabeza", "caja", 0.36, 0.6, 0.5, 0.32, 1.8, -1.36, CAFE, esp = true },
		{ "Cabeza", "caja", 1.3, 0.82, 0.84, 0, 1.76, -2.56, ROJIZO },
		{ "Cabeza", "caja", 0.42, 0.14, 1.5, 0.27, 2.19, -2.2, BRILLO, esp = true },
		{ "Cabeza", "caja", 0.1, 0.1, 1.6, 0, 2.15, -2.1, NEGRO },
		{ "Cabeza", "caja", 0.92, 0.6, 0.36, 0, 1.66, -3.08, CAFE },
		{ "Cabeza", "caja", 0.24, 0.36, 0.4, 0.68, 1.96, -2.72, 0x0B0807, esp = true },
		{ "Cabeza", "caja", 0.08, 0.1, 0.12, 0.79, 2.06, -2.8, 0xD8C8B0, esp = true },
		-- pelitos gatillo
		{ "Gatillo", "linea", 0.07, 1.36, -3.2, 0.12, 1.24, -4.5, 0.05, 0xE8C890, esp = true },
		-- pinzas larguísimas, juntas al centro, con dientes doblados en la punta
		{ "MandibulaD", "caja", 0.3, 0.34, 0.34, 0.21, 1.62, -3.3, PUNTA, esp = true },
		{ "MandibulaD", "linea", 0.21, 1.62, -3.3, 0.36, 1.64, -4.4, 0.25, PINZA, esp = true },
		{ "MandibulaD", "linea", 0.36, 1.64, -4.4, 0.34, 1.6, -5.5, 0.22, PINZA, esp = true },
		{ "MandibulaD", "linea", 0.34, 1.6, -5.5, 0.07, 1.5, -5.68, 0.18, PUNTA, esp = true },
		{ "MandibulaD", "linea", 0.34, 1.68, -5.3, 0.1, 1.74, -5.36, 0.14, PUNTA, esp = true },
		{ "MandibulaD", "linea", 0.33, 1.62, -4.9, 0.17, 1.62, -4.94, 0.1, PUNTA, esp = true },
		{ "MandibulaD", "linea", 0.33, 1.63, -4.55, 0.19, 1.63, -4.58, 0.09, PUNTA, esp = true },
		-- antenas largas y delgadas
		{ "AntenaD", "linea", 0.3, 2.05, -2.85, 1.15, 2.95, -3.2, 0.12, AMBAR, esp = true },
		{ "AntenaD", "linea", 1.15, 2.95, -3.2, 1.75, 2.45, -4.7, 0.1, AMBAR, esp = true },
		-- abdomen angosto y brillante, con aguijón
		{ "Gaster", "caja", 0.9, 0.86, 0.5, 0, 1.62, 1.95, CAFE },
		{ "Gaster", "caja", 1.28, 1.14, 1.0, 0, 1.7, 2.6, NEGRO },
		{ "Gaster", "caja", 0.86, 0.12, 0.8, 0, 2.31, 2.56, ROJIZO },
		{ "Gaster", "caja", 1.3, 1.16, 0.1, 0, 1.7, 3.06, BRILLO },
		{ "Cola", "caja", 1.14, 1.0, 0.72, 0, 1.68, 3.46, NEGRO },
		{ "Cola", "caja", 0.74, 0.66, 0.4, 0, 1.64, 3.96, CAFE },
		{ "Cola", "linea", 0, 1.6, 4.1, 0, 1.5, 4.62, 0.12, 0xC98A4A },
		-- patas muy largas: es corredora
		{ "PataD1", "linea", 0.36, 1.5, -0.6, 1.55, 2.6, -1.4, 0.24, ROJIZO, esp = true },
		{ "PataD1", "linea", 1.55, 2.6, -1.4, 2.35, 0.55, -2.5, 0.16, AMBAR, esp = true },
		{ "PataD1", "linea", 2.35, 0.55, -2.5, 2.65, 0.1, -2.95, 0.12, AMBAR, esp = true },
		{ "PataD2", "linea", 0.36, 1.5, 0.05, 1.8, 2.65, 0.05, 0.24, ROJIZO, esp = true },
		{ "PataD2", "linea", 1.8, 2.65, 0.05, 2.75, 0.55, 0.15, 0.16, AMBAR, esp = true },
		{ "PataD2", "linea", 2.75, 0.55, 0.15, 3.15, 0.1, 0.2, 0.12, AMBAR, esp = true },
		{ "PataD3", "linea", 0.36, 1.5, 0.65, 1.6, 2.75, 1.6, 0.24, ROJIZO, esp = true },
		{ "PataD3", "linea", 1.6, 2.75, 1.6, 2.5, 0.55, 3.0, 0.16, AMBAR, esp = true },
		{ "PataD3", "linea", 2.5, 0.55, 3.0, 2.8, 0.1, 3.5, 0.12, AMBAR, esp = true },
	},
	poses = {
		abierta = { mantiene = true, { 0 }, { 0.22, Mandibulas = 90 } },
		-- se agacha, abre todo y así corre
		carga = { mantiene = true, { 0 }, { 0.22, Cuerpo = { 0, -0.35, 0.9, 5, 0, 0 }, Cabeza = { 6, 0, 0 }, Mandibulas = 98, Antenas = { 30, 0, 0 }, Patas3 = { 20, 0, 0 } }, { 0.35, Cuerpo = { 0, -0.2, -0.3, -6, 0, 0 }, Cabeza = { 8, 0, 0 }, Mandibulas = 90, Antenas = { 45, 0, 0 } } },
		cerron = { { 0, Mandibulas = 90 }, { 0.04, Mandibulas = -3, Cuerpo = { 0, 0, -0.9, -8, 0, 0 }, Cabeza = { -8, 0, 0 } }, { 0.15, Cuerpo = { 0, 0.5, 0.8, 16, 0, 0 }, Cabeza = { 16, 0, 0 }, Antenas = { 40, 0, 0 }, Patas1 = { 20, 0, 0 } }, { 0.5 } },
		-- mete la cabeza al piso, chasquea y da una maroma completa hacia atrás en el aire
		maroma = { { 0 }, { 0.2, Cuerpo = { 0, 0.5, 0.2, -30, 0, 0 }, Cabeza = { -42, 0, 0 }, Mandibulas = 90, Gaster = { -25, 0, 0 } }, { 0.3, Cuerpo = { 0, 0.3, 0.1, -34, 0, 0 }, Cabeza = { -48, 0, 0 }, Mandibulas = 90, Gaster = { -28, 0, 0 } }, { 0.34, Cuerpo = { 0, 0.6, 0.2, 0, 0, 0 }, Cabeza = { -30, 0, 0 }, Mandibulas = -3 },
			{ 0.65, Cuerpo = { 0, 0, 0, 190, 0, 0 }, Gaster = { 35, 0, 0 }, Patas = { 0, 0, -25 } }, { 0.98, Cuerpo = { 0, 0, 0, 360, 0, 0 } }, { 1.02, Cuerpo = { 0, -0.5, 0, 360, 0, 0 } }, { 1.14, Cuerpo = { 0, 0, 0, 360, 0, 0 } } },
	},
	fx = {
		-- las dos pinzas barren el aire y chocan en medio
		chasquido = function(C, p)
			local r = C.raiz(p.modelo)
			if not r then return end
			local s = p.modelo:GetAttribute("Escala") or 1
			local base = r.CFrame * CFrame.new(0, 0.15 * s, -3.2 * s) * CFrame.Angles(if p.abajo then -0.9 else 0, 0, 0)
			for lado = -1, 1, 2 do
				for i = 1, 7 do
					local a = lado * math.rad(88 - i * 12)
					local q = C.pieza({ Size = Vector3.new(0.5, 0.1, 0.9) * s, Color = Color3.fromRGB(240, 225, 195), Transparency = 0.75 - i * 0.07, CFrame = base * CFrame.Angles(0, -a, 0) * CFrame.new(0, 0, -2.3 * s) }, 0.24)
					C.tween(q, 0.22, { Transparency = 1, Size = Vector3.new(0.7, 0.03, 0.2) * s })
				end
			end
			local punta = (base * CFrame.new(0, 0, -2.6 * s)).Position
			for i = 1, 8 do
				local a = i / 8 * math.pi * 2
				local d = r.CFrame:VectorToWorldSpace(Vector3.new(math.cos(a), math.sin(a), 0))
				local q = C.pieza({ Size = Vector3.new(0.14, 0.14, 1) * s, Color = Color3.new(1, 1, 1), CFrame = CFrame.lookAt(punta + d * 0.4 * s, punta + d * 3 * s) }, 0.2)
				C.tween(q, 0.18, { CFrame = q.CFrame * CFrame.new(0, 0, -2 * s), Size = Vector3.new(0.04, 0.04, 0.3) * s, Transparency = 0.6 })
			end
			C.temblar(p.fuerza or 1, punta)
		end,
	},
	pasiva = { nombre = "Trampa cargada", texto = "Si pasa 3 s sin cerrar las pinzas, se le abren a 180 grados y quedan trabadas. Esa mordida truena: 50 % más daño y avienta a la enemiga." },
	alNacer = function(A, u) soltar(u) end,
	alPulso = function(A, u)
		if not u.mem.armada and os.clock() - (u.mem.cierre or 0) > 3 and os.clock() > (u.usando or 0) and not A.tiene(u, "aturdida") then
			armar(A, u)
			A.sonido("aguijon", u, 0.7)
		elseif u.mem.corre and os.clock() > (u.usando or 0) then
			armar(A, u) -- le cortaron la carrera: se endereza con la trampa puesta
		end
	end,
	antesDeMorder = function(A, u, v, n, opc)
		if not u.mem.armada then return n end
		soltar(u)
		u.mem.trueno = true
		opc.empuje = 0
		return math.min(n * 1.5, v.hum.MaxHealth * 0.8)
	end,
	alMorder = function(A, u, v, n)
		if not u.mem.trueno then return end
		u.mem.trueno = false
		A.pose(u, "cerron")
		A.fxPropio(u, "chasquido", { modelo = u.modelo, fuerza = 0.7 })
		A.sonido("morder", u, 0.6)
		A.empujar(v, A.pos(u), 44, 20)
	end,
	alMatar = function(A, u)
		if u.mem.trueno then u.mem.trueno = false A.pose(u, "cerron") A.fxPropio(u, "chasquido", { modelo = u.modelo, fuerza = 0.7 }) end
	end,
	habilidades = {
		{ nombre = "Chasquido brutal", texto = "Corre con las pinzas abiertas y las cierra en la primera que toque: 28 / 40 / 55 y la manda a volar. La que vuela tumba a las demás (10 / 15 / 21) y si pega en un muro se estrella (12 / 18 / 25 y queda aturdida 0.6 s).",
			espera = 8, carga = 0.35, pose = "carga", rango = 17,
			aviso = function(A, u)
				u.mem.armada, u.mem.corre = true, true -- la pasiva no debe cambiar la pose a media carrera
				A.sonido("aguijon", u, 0.6)
				A.fx("polvo", { pos = A.pies(u), n = 6 })
			end,
			usar = function(A, u, n)
				local s, dura, presa = A.escala(u), 0.5, nil
				A.ocupar(u, dura + 0.35)
				u.usando = os.clock() + dura
				A.embestir(u, ({ 19, 23, 28 })[n], dura)
				A.durante(u, dura, 0.04, function()
					presa = A.enCono(u, 5 * s, 100)[1]
					return presa ~= nil
				end)
				if not A.viva(u) or A.tiene(u, "aturdida") then return end
				if not presa then armar(A, u) return end -- falló: se queda con la trampa puesta
				A.mover(u, Vector3.zero, 0.08)
				soltar(u)
				A.mirar(u, A.pos(presa))
				A.pose(u, "cerron")
				A.fxPropio(u, "chasquido", { modelo = u.modelo, fuerza = 1.6 })
				A.sonido("morder", u, 0.5)
				A.sonido("golpe", presa, 0.6)
				local dir = plano(A.pos(presa) - A.pos(u))
				dir = if dir.Magnitude > 0.2 then dir.Unit else A.mira(u)
				A.fx("estallido", { pos = A.pos(presa), color = MARFIL, n = 10, fuerza = 26, tam = 0.4 })
				A.danar(u, presa, ({ 28, 40, 55 })[n], "¡CHASQUIDO!", { empuje = 0 })
				lanzar(A, u, presa, dir, n)
			end },
		{ nombre = "Salto de mandíbula", texto = "Chasquea contra el piso y sale volando 20 / 25 studs hacia atrás; se zafa de redes y parálisis. A la que tenga enfrente le pega 22 / 34 y la empuja. Cae con la trampa ya cargada.",
			espera = 14, carga = 0.3, pose = "maroma", rango = 9,
			cuando = function(A, u) return u.hum.Health < u.hum.MaxHealth * 0.6 end,
			aviso = function(A, u) A.sonido("aguijon", u, 0.8) end,
			usar = function(A, u, n)
				local s, t = A.escala(u), 0.7
				for _, e in { "paralizada", "enredada", "lenta" } do A.quitar(u, e) end
				soltar(u)
				A.ocupar(u, t)
				u.usando = os.clock() + t
				A.fxPropio(u, "chasquido", { modelo = u.modelo, abajo = true, fuerza = 1.3 })
				A.sonido("morder", u, 0.5)
				A.sonido("romper", u, 1.2)
				A.fx("polvo", { pos = A.frente(u, 3.5 * s), n = 16, fuerza = 22 })
				for _, v in A.enCono(u, 5.5 * s, 110) do
					A.danar(u, v, ({ 0, 22, 34 })[n], "REBOTE", { empuje = 0 })
					A.empujar(v, A.pos(u), 46, 22)
				end
				A.estado(u, "firme", t, 1, u) -- en el aire nadie la mueve
				A.saltar(u, A.frente(u, -({ 0, 20, 25 })[n]), t, function()
					A.fx("polvo", { pos = A.pies(u), n = 12 })
					A.sonido("caida", u, 0.9)
					task.wait(0.15)
					if A.viva(u) and u.mem then armar(A, u) end
				end)
			end },
	},
}
