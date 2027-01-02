-- Hormiga amazona: siembra la confusión, perfora cabezas y se lleva las pupas para que le sirvan.
local ROJO, VIVO, OSCURO, LUZ, SABLE = 0xA83218, 0xC8451F, 0x6E1C10, 0xE88650, 0x3E100A
local SEDA, SEDAC = 0xE3D2A6, 0xF3E8C8
local PLANO = Vector3.new(1, 0, 1)
local OLOR = Color3.fromRGB(214, 170, 96)
local HUEVO = Color3.fromRGB(243, 226, 180)

-- confundida = no puede morder. Lo pone el olor
local function confundida(A, v) return A.tiene(v, "inofensiva") ~= nil end

local function sirvientas(A, u)
	local n = 0
	for _, x in u.crias or {} do if A.viva(x) then n += 1 end end
	return n
end

return {
	nombre = "Hormiga amazona", cientifico = "Polyergus rufescens", rol = "Control",
	lema = "No sabe ni comer sola: te roba las crías y las pone a trabajar.",
	real = "Sus mandíbulas son sables tan finos que no sirven para comer ni para cuidar crías: solo para pelear. En las tardes de verano sale en columnas a saquear nidos de Formica y se lleva las pupas; las que nacen en su nido la alimentan y trabajan para ella. Si una defensora se resiste, le perfora la cabeza con los sables.",
	stats = { vida = 0.92, dano = 1.08, velocidad = 1.1, espera = 1.05 },
	crece = { Cabeza = { 0.96, 1, 1.05, 1.1 }, Mandibula = { 0.9, 1, 1.08, 1.15 } },
	articulaciones = {
		Cabeza = { 0, 1.75, -1.15 }, Gaster = { 0, 1.55, 1.45 }, Cola = { 0, 1.8, 3.0 },
		MandibulaD = { 0.42, 1.5, -2.4 }, AntenaD = { 0.26, 2.0, -2.35 }, Pupa = { 0, 1.4, -2.6 },
	},
	padres = { Pupa = "Cabeza" },
	ocultos = { "Pupa" },
	modelo = {
		-- tórax esbelto con joroba atrás
		{ "Torax", "caja", 0.8, 0.72, 1.8, 0, 1.6, 0, ROJO },
		{ "Torax", "caja", 1.02, 0.66, 0.86, 0, 1.84, -0.62, VIVO, rx = -10 },
		{ "Torax", "caja", 0.6, 0.14, 0.62, 0, 2.2, -0.6, LUZ, rx = -10 },
		{ "Torax", "caja", 0.68, 0.3, 0.42, 0, 1.92, 0.08, OSCURO },
		{ "Torax", "caja", 0.86, 0.82, 0.62, 0, 1.92, 0.62, VIVO, rx = 12 },
		{ "Torax", "caja", 0.5, 0.12, 0.4, 0, 2.36, 0.56, LUZ, rx = 12 },
		{ "Torax", "caja", 0.4, 0.4, 0.46, 0, 1.72, -1.12, OSCURO },
		{ "Torax", "caja", 0.62, 1.02, 0.28, 0, 1.82, 1.2, VIVO, rx = -6 },
		{ "Torax", "caja", 0.3, 0.3, 0.46, 0, 1.5, 1.3, OSCURO },
		-- cabeza cuadrada, lisa, con la frente brillante
		{ "Cabeza", "caja", 1.24, 0.92, 1.3, 0, 1.8, -1.85, VIVO },
		{ "Cabeza", "caja", 1.38, 0.72, 0.7, 0, 1.84, -1.6, ROJO },
		{ "Cabeza", "caja", 0.86, 0.2, 0.92, 0, 2.28, -1.82, LUZ },
		{ "Cabeza", "caja", 1.06, 0.6, 0.3, 0, 1.7, -2.54, ROJO },
		{ "Cabeza", "caja", 0.5, 0.26, 0.12, 0, 1.92, -2.72, OSCURO },
		{ "Cabeza", "caja", 0.12, 0.34, 0.36, 0.66, 2.02, -2.1, 0x120808, esp = true },
		-- sables: largos, curvos y sin un solo diente; las puntas se cruzan
		{ "MandibulaD", "linea", 0.42, 1.5, -2.45, 0.9, 1.46, -3.0, 0.24, SABLE, esp = true },
		{ "MandibulaD", "linea", 0.9, 1.46, -3.0, 1.0, 1.42, -3.65, 0.2, SABLE, esp = true },
		{ "MandibulaD", "linea", 1.0, 1.42, -3.65, 0.76, 1.4, -4.25, 0.16, OSCURO, esp = true },
		{ "MandibulaD", "linea", 0.76, 1.4, -4.25, 0.3, 1.38, -4.62, 0.12, OSCURO, esp = true },
		{ "MandibulaD", "linea", 0.3, 1.38, -4.62, 0.05, 1.38, -4.7, 0.07, LUZ, esp = true },
		{ "AntenaD", "linea", 0.26, 2.0, -2.35, 1.05, 2.75, -2.75, 0.14, ROJO, esp = true },
		{ "AntenaD", "linea", 1.05, 2.75, -2.75, 1.5, 2.45, -3.7, 0.12, VIVO, esp = true },
		-- abdomen rojo lustroso con orillas claras
		{ "Gaster", "caja", 1.08, 0.94, 0.56, 0, 1.68, 1.86, ROJO },
		{ "Gaster", "caja", 1.5, 1.26, 0.94, 0, 1.78, 2.46, VIVO },
		{ "Gaster", "caja", 1.54, 1.3, 0.1, 0, 1.78, 2.16, LUZ },
		{ "Gaster", "caja", 0.9, 0.16, 0.6, 0, 2.44, 2.5, LUZ },
		{ "Gaster", "caja", 1.0, 0.2, 1.0, 0, 1.12, 2.4, OSCURO },
		{ "Cola", "caja", 1.36, 1.12, 0.6, 0, 1.78, 3.18, ROJO },
		{ "Cola", "caja", 1.56, 1.32, 0.1, 0, 1.78, 2.92, LUZ },
		{ "Cola", "caja", 0.92, 0.76, 0.4, 0, 1.76, 3.64, VIVO },
		{ "Cola", "caja", 0.4, 0.36, 0.26, 0, 1.72, 3.92, OSCURO },
		-- patas de corredora
		{ "PataD1", "linea", 0.42, 1.5, -0.55, 1.5, 2.55, -1.35, 0.24, VIVO, esp = true },
		{ "PataD1", "linea", 1.5, 2.55, -1.35, 2.4, 0.1, -2.45, 0.15, OSCURO, esp = true },
		{ "PataD2", "linea", 0.42, 1.5, 0.05, 1.7, 2.65, 0.05, 0.24, VIVO, esp = true },
		{ "PataD2", "linea", 1.7, 2.65, 0.05, 2.85, 0.1, 0.2, 0.15, OSCURO, esp = true },
		{ "PataD3", "linea", 0.42, 1.5, 0.6, 1.6, 2.75, 1.6, 0.24, VIVO, esp = true },
		{ "PataD3", "linea", 1.6, 2.75, 1.6, 2.6, 0.1, 3.2, 0.15, OSCURO, esp = true },
		-- pupa robada: capullo de seda, atravesado en los sables
		{ "Pupa", "caja", 1.5, 0.74, 0.74, 0, 1.4, -3.6, SEDA },
		{ "Pupa", "caja", 1.1, 0.84, 0.84, 0, 1.4, -3.6, SEDAC },
		{ "Pupa", "caja", 0.3, 0.46, 0.46, 0.84, 1.4, -3.6, SEDA },
		{ "Pupa", "caja", 0.2, 0.36, 0.36, -0.84, 1.4, -3.6, 0x4A3A2A },
	},
	pasiva = { nombre = "Saqueadora", texto = "Al vencer a una enemiga le roba una pupa y nace una sirvienta de esa especie (hasta 3, duran 16 s). Pelean por ti y cada 2 s te dan de comer: 3 / 4 / 5 / 7 de vida cada una." },
	alMatar = function(A, u, v)
		if u.cria or v.cria or not v.especie then return end -- las sirvientas no saquean y las crías no dejan pupa
		local especie, serie, f = v.especie.id, u.serie, u.forma
		A.mostrar(u, "Pupa", true)
		A.texto(u, "¡PUPA ROBADA!", HUEVO)
		A.sonido("adn", u, 0.8)
		u.mem.carga = os.clock() + 1.3
		task.delay(1.35, function()
			if not A.viva(u) or u.serie ~= serie then return end
			if os.clock() >= (u.mem.carga or 0) then A.mostrar(u, "Pupa", false) end
			u.mem.lado = -(u.mem.lado or 1)
			local pos = A.frente(u, 1, u.mem.lado * (3 + A.radio(u)))
			A.fxPropio(u, "eclosion", { pos = pos, s = A.escala(u) })
			A.sonido("romper", pos, 1.7)
			A.invocar(u, { especie = especie, forma = 1, pos = pos, dura = 16, vida = ({ 35, 45, 60, 80 })[f], dano = ({ 6, 8, 10, 13 })[f], escala = 0.62 + f * 0.12, max = 3 })
		end)
	end,
	alPulso = function(A, u)
		if u.cria then return end
		local n = sirvientas(A, u)
		if n > 0 or u.mem.hubo then
			u.mem.hubo = n > 0
			if n > 0 then A.recurso(u, "Sirvientas", n, 3, HUEVO) else A.recurso(u, nil) end
		end
		u.mem.cuenta = (u.mem.cuenta or 0) + 1
		if u.mem.cuenta % 4 ~= 0 or n == 0 or u.hum.Health >= u.hum.MaxHealth then return end
		local cuanto = 0
		for _, x in u.crias do
			if A.viva(x) and (A.pos(x) - A.pos(u)).Magnitude < 26 then
				cuanto += ({ 3, 4, 5, 7 })[u.forma]
				A.fxPropio(u, "bocado", { de = x.modelo, a = u.modelo })
			end
		end
		if cuanto > 0 then A.curar(u, u, cuanto, "COMIDA") end
	end,
	poses = {
		-- alza la cabeza con los sables bien abiertos, se lanza y los cierra
		estocada = {
			{ 0 },
			{ 0.24, Cuerpo = { 0, 0.35, 1.0, 15, 0, 0 }, Cabeza = { 20, 0, 0 }, Mandibulas = 62, Antenas = { 45, 0, 0 }, Gaster = { 18, 0, 0 }, Patas1 = { 18, 0, 0 } },
			{ 0.35, Cuerpo = { 0, 0.35, 1.2, 17, 0, 0 }, Cabeza = { 24, 0, 0 }, Mandibulas = 68, Antenas = { 50, 0, 0 }, Gaster = { 20, 0, 0 }, Patas1 = { 20, 0, 0 } },
			{ 0.44, Cuerpo = { 0, 0, -1.4, -6, 0, 0 }, Cabeza = { -4, 0, 0 }, Mandibulas = 60, Gaster = { -14, 0, 0 } },
			{ 0.5, Cuerpo = { 0, -0.1, -1.6, -9, 0, 0 }, Cabeza = { -14, 0, 0 }, Mandibulas = -14, Gaster = { -18, 0, 0 } },
			{ 0.66, Cuerpo = { 0, 0, -1.2, -5, 0, 0 }, Cabeza = { -4, 0, 16 }, Mandibulas = -14 },
			{ 0.78, Cuerpo = { 0, 0, -0.7, 0, 0, 0 }, Cabeza = { 6, 0, -12 }, Mandibulas = -8 },
			{ 1.0 },
		},
		-- agacha el pecho, alza el abdomen y lo sacude de lado a lado para soltar el olor
		propaganda = {
			{ 0 },
			{ 0.26, Cuerpo = { 0, -0.3, 0, -14, 0, 0 }, Gaster = { -58, 0, 0 }, Cola = { -26, 0, 0 }, Cabeza = { 20, 0, 0 } },
			{ 0.42, Cuerpo = { 0, -0.3, 0, -14, 0, 0 }, Gaster = { -66, 34, 0 }, Cola = { -30, 12, 0 }, Cabeza = { 20, 0, 0 }, Mandibulas = 40 },
			{ 0.62, Cuerpo = { 0, -0.3, 0, -14, 0, 0 }, Gaster = { -66, -34, 0 }, Cola = { -30, -12, 0 }, Cabeza = { 20, 0, 0 }, Mandibulas = 40 },
			{ 0.82, Cuerpo = { 0, -0.3, 0, -14, 0, 0 }, Gaster = { -66, 34, 0 }, Cola = { -30, 12, 0 }, Cabeza = { 20, 0, 0 }, Mandibulas = 40 },
			{ 1.0, Cuerpo = { 0, -0.2, 0, -8, 0, 0 }, Gaster = { -40, 0, 0 }, Cola = { -14, 0, 0 } },
			{ 1.25 },
		},
	},
	fx = {
		-- los dos sables que se cruzan frente a ella
		sables = function(C, p)
			local r = C.raiz(p.modelo)
			if not r then return end
			local s = p.modelo:GetAttribute("Escala") or 1
			for lado = -1, 1, 2 do
				for i = 0, 5 do
					task.delay(i * 0.014, function()
						if not r.Parent then return end
						local x, z = lado * (2.3 - i * 0.52), -2.9 - math.sin(i / 5 * math.pi * 0.6) * 2.1
						local q = C.pieza({ Size = Vector3.new(0.75, 0.12, 0.34) * s, Color = if i < 4 then Color3.fromRGB(255, 214, 176) else Color3.fromRGB(196, 52, 30), Transparency = 0.1, CFrame = r.CFrame * CFrame.new(x * s, (0.1 + lado * 0.12) * s, z * s) * CFrame.Angles(0, lado * (1.1 - i * 0.2), 0) }, 0.26)
						C.tween(q, 0.24, { Transparency = 1, Size = Vector3.new(0.9, 0.03, 0.05) * s })
					end)
				end
			end
		end,
		-- el capullo se abre
		eclosion = function(C, p)
			for i = 1, 9 do
				local q = C.pieza({ Size = Vector3.new(0.7, 0.14, 0.5) * p.s, Color = Color3.fromRGB(236, 220, 178), Position = p.pos + Vector3.new(0, 0.8 * p.s, 0) }, 0.8)
				local a = i / 9 * math.pi * 2
				local fin = p.pos + Vector3.new(math.cos(a), 0, math.sin(a)) * 2.2 * p.s + Vector3.new(0, 0.1, 0)
				local de = q.Position
				C.cuadros(0.45, function(k)
					q.CFrame = CFrame.new(de:Lerp(fin, k) + Vector3.new(0, math.sin(k * math.pi) * 1.4 * p.s, 0)) * CFrame.Angles(k * 5, a, 0)
				end, function() C.tween(q, 0.3, { Transparency = 1 }) end)
			end
		end,
		-- gota de comida que va de la sirvienta a su boca
		bocado = function(C, p)
			local a, b = C.raiz(p.de), C.raiz(p.a)
			if not a or not b then return end
			local s = p.a:GetAttribute("Escala") or 1
			local q = C.pieza({ Size = Vector3.one * 0.5, Color = Color3.fromRGB(238, 190, 90), Position = a.Position }, 0.8)
			local de = a.Position + Vector3.new(0, 1, 0)
			C.cuadros(0.5, function(k)
				if not b.Parent then error("ya no") end
				local fin = (b.CFrame * CFrame.new(0, 0, -2.4 * s)).Position
				q.Position = de:Lerp(fin, k) + Vector3.new(0, math.sin(k * math.pi) * 3, 0)
			end, function() q:Destroy() end)
		end,
		-- volutas de olor que salen de la punta del abdomen
		olor = function(C, p)
			for i = 1, 16 do
				task.delay(i * 0.035, function()
					local r = C.raiz(p.modelo)
					if not r then return end
					local s = p.modelo:GetAttribute("Escala") or 1
					local a = i * 2.4
					local q = C.pieza({ Size = Vector3.one * 0.5 * s, Color = Color3.fromRGB(226, 190, 122), Transparency = 0.35, Position = (r.CFrame * CFrame.new(0, 3 * s, 1.8 * s)).Position }, 0.9)
					C.tween(q, 0.85, { Position = q.Position + Vector3.new(math.cos(a) * p.radio * 0.7, -1.6 * s, math.sin(a) * p.radio * 0.7), Size = Vector3.one * 1.7 * s, Transparency = 1, Orientation = Vector3.new(0, 140, 60) })
				end)
			end
		end,
	},
	habilidades = {
		{ nombre = "Estocada de sables", texto = "Se lanza y clava los sables en la cabeza: 28 / 38 / 50 sin que sirvan armadura ni escudo, aturde un instante y deja sangrando. A una confundida le atina a la nuca: 40 % más.",
			espera = 7, carga = 0.35, pose = "estocada", rango = 9,
			aviso = function(A, u) A.sonido("morder", u, 0.55) end,
			usar = function(A, u, n)
				local s = A.escala(u)
				local v = A.objetivo(u, ({ 11, 13, 16 })[n], 80)
				local lejos = 8
				if v then lejos = math.clamp(((A.pos(v) - A.pos(u)) * PLANO).Magnitude - A.radio(v) - 2.4 * s, 1.5, 12) end
				A.embestir(u, lejos, 0.13)
				if not A.esperar(u, 0.13) then return end
				A.fxPropio(u, "sables", { modelo = u.modelo })
				A.sonido("morder", u, 0.85)
				v = if v and A.viva(v) and ((A.pos(v) - A.pos(u)) * PLANO).Magnitude - A.radio(v) < 4 * s + 1.5 then v else A.objetivo(u, 3.4 * s, 80)
				if not v then return end
				local nuca = confundida(A, v)
				A.danar(u, v, ({ 28, 38, 50 })[n] * (if nuca then 1.4 else 1), if nuca then "¡EN LA NUCA!" else "PERFORA", { perfora = true, empuje = 0 })
				A.estado(v, "aturdida", ({ 0.4, 0.5, 0.7 })[n], 1, u)
				A.estado(v, "sangrado", 3, ({ 2, 3, 4 })[n], u)
				A.sonido("aguijon", v, 0.8)
				A.fx("estallido", { pos = A.pos(v) + Vector3.new(0, A.escala(v), 0), color = { Color3.fromRGB(196, 52, 30), Color3.fromRGB(255, 214, 176) }, n = 8, tam = 0.45, fuerza = 18, dura = 0.4 })
			end },
		{ nombre = "Olor de propaganda", texto = "Alza el abdomen y suelta un olor que revuelve a las defensoras 4 s: adentro nadie puede morderte y se muerden entre ellas (9 / 12 por mordida). Si está sola, camina lento y perdida. Las que caigan también te dejan su pupa.",
			espera = 18, carga = 0.42, pose = "propaganda", rango = 10,
			cuando = function(A, u) return #A.enemigos(u, A.pos(u), 13) >= 2 or u.hum.Health < u.hum.MaxHealth * 0.6 end,
			aviso = function(A, u, n)
				A.fx("aviso", { pos = A.pies(u), radio = 11 + n * 2, dura = 0.42, color = OLOR })
				A.sonido("siseo", u, 0.7)
				A.fxPropio(u, "olor", { modelo = u.modelo, radio = 11 + n * 2 })
			end,
			usar = function(A, u, n)
				local radio, dano = 11 + n * 2, ({ 0, 9, 12 })[n]
				local turno = {}
				A.charco(u, { pos = A.pies(u), radio = radio, dura = 4, cada = 0.3, tipo = "nube", color = OLOR, alfa = 0.84, alto = 4 + n,
					enemiga = function(v)
						if A.tiene(v, "inmune") then return end
						A.estado(v, "inofensiva", 0.8, 1, u)
						if not turno[v] then
							turno[v] = os.clock() + A.azar:NextNumber(0.1, 0.7)
							A.texto(v, "¿?", OLOR)
							return
						end
						if os.clock() < turno[v] then return end
						turno[v] = os.clock() + 1.1
						local otra
						for _, w in A.enemigos(u, A.pos(v), 9) do
							if w ~= v then otra = w break end
						end
						if not otra then
							A.estado(v, "lenta", 1.4, 0.4, u) -- sola: anda perdida
							return
						end
						A.mirar(v, A.pos(otra))
						A.pose(v, "embestida")
						task.delay(0.2, function()
							if not A.viva(v) or not A.viva(otra) or not A.viva(u) then return end
							A.sonido("morder", v, 1.2)
							A.danar(u, otra, dano, "TRAICIÓN", { empuje = 0 })
						end)
					end })
			end },
	},
}
