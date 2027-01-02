-- Gigante sin reina: agarra y azota, y señala a una retadora para que la colonia la castigue.
local NEGRO, CARBON, BRILLO, REFLEJO = 0x141318, 0x201E26, 0x3B3845, 0x5B5869
local MANDIBULA, PATA, AGUIJON, OJO = 0x2E1712, 0x1B181C, 0x9A5426, 0x5A4638
local AMBAR = Color3.fromRGB(214, 168, 58)
local PLANO = Vector3.new(1, 0, 1)

-- rango 0 a 3: cada uno da 8 % más daño y 7 % menos daño recibido
local function rango(u) return u.mem.rango or 0 end
local function pintarRango(A, u) A.recurso(u, "Rango", rango(u), 3, AMBAR) end
local function subir(A, u)
	if rango(u) >= 3 then return end
	u.mem.rango = rango(u) + 1
	pintarRango(A, u)
	A.texto(u, if u.mem.rango >= 3 then "¡LA DOMINANTE!" else "¡SUBE DE RANGO!", AMBAR)
	A.pose(u, "erguida")
	A.sonido("alerta", u, 0.8)
end
local function bajar(A, u)
	if rango(u) <= 0 then return end
	u.mem.rango = rango(u) - 1
	pintarRango(A, u)
	A.texto(u, "SE ESCAPÓ: BAJAS DE RANGO", Color3.fromRGB(190, 190, 200))
end

-- las hermanas corren hacia la retadora, se le cuelgan de las patas y la jalan
local function castigo(A, u, v, n)
	local serie, hasta, hermanas = u.serie, os.clock() + 8, {}
	for i = 1, n do
		local lado = if n == 1 then 0 else (i - 1) / (n - 1) * 2 - 1
		hermanas[i] = A.invocar(u, { forma = 1, pos = A.frente(u, -4 * A.escala(u), lado * 6), escala = 1.15, vida = 45, dano = 6, velocidad = 33, dura = 8.5, max = 3, ia = "castiga" })
	end
	while os.clock() < hasta and A.viva(v) do
		local colgadas = 0
		for i, h in hermanas do
			if not A.viva(h) then continue end
			local d = (A.pos(h) - A.pos(v)) * PLANO
			if d.Magnitude > A.radio(v) + 5.5 then
				local a = i / n * math.pi * 2
				h.hum:MoveTo(A.pos(v) + Vector3.new(math.cos(a), 0, math.sin(a)) * (A.radio(v) + 2))
			else
				colgadas += 1
				h.hum:MoveTo(A.pos(h))
				A.mirar(h, A.pos(v))
				if os.clock() > (h.mem.tiron or 0) then
					h.mem.tiron = os.clock() + 0.9
					A.pose(h, "tiron")
					A.sonido("morder", h, 1.2)
					A.danar(h, v, 4 + n, "CASTIGO", { empuje = 0 })
				end
			end
		end
		if colgadas > 0 then A.estado(v, "lenta", 0.6, 0.18 * colgadas, u) end
		task.wait(0.2)
	end
	if not A.viva(u) or u.serie ~= serie then return end
	u.mem.retadora = nil
	if A.viva(v) then bajar(A, u) elseif not v.cria then subir(A, u) end
end

return {
	nombre = "Hormiga gigante sin reina", cientifico = "Dinoponera gigantea", rol = "Tanque",
	lema = "Aquí no hay reina: manda la que gana.",
	real = "De las hormigas más grandes del mundo: las obreras pasan de 3 cm. No tienen reina; una obrera dominante es la que pone huevos. En su pariente Dinoponera quadriceps, la dominante unta con el aguijón a la que la reta, y las demás la sujetan y la castigan.",
	stats = { vida = 1.35, dano = 1.1, velocidad = 0.82, espera = 1.2, escala = 1.1 },
	articulaciones = {
		Cabeza = { 0, 1.8, -1.25 }, Gaster = { 0, 1.55, 1.75 }, Cola = { 0, 1.7, 3.3 },
		MandibulaD = { 0.42, 1.55, -2.7 }, AntenaD = { 0.28, 2.25, -2.5 },
	},
	modelo = {
		-- tórax largo y macizo
		{ "Torax", "caja", 1.0, 0.85, 2.0, 0, 1.7, 0, NEGRO },
		{ "Torax", "caja", 1.14, 0.78, 0.86, 0, 1.92, -0.66, CARBON, rx = -8 },
		{ "Torax", "caja", 0.13, 0.06, 0.62, 0.32, 2.33, -0.68, REFLEJO, rx = -8, esp = true },
		{ "Torax", "caja", 0.8, 0.5, 0.6, 0, 2.0, 0.05, NEGRO },
		{ "Torax", "caja", 0.94, 0.8, 0.8, 0, 1.88, 0.66, CARBON },
		{ "Torax", "caja", 0.12, 0.06, 0.54, 0.26, 2.3, 0.64, REFLEJO, esp = true },
		{ "Torax", "caja", 0.46, 0.42, 0.5, 0, 1.76, -1.2, NEGRO },
		-- nudo alto y cuadrado entre tórax y abdomen
		{ "Torax", "caja", 0.36, 0.34, 0.8, 0, 1.45, 1.4, NEGRO },
		{ "Torax", "caja", 0.66, 1.16, 0.52, 0, 1.92, 1.42, CARBON },
		{ "Torax", "caja", 0.44, 0.06, 0.12, 0, 2.52, 1.42, REFLEJO },
		-- cabeza grande y larga
		{ "Cabeza", "caja", 1.4, 0.98, 1.36, 0, 1.84, -2.02, NEGRO },
		{ "Cabeza", "caja", 1.18, 0.76, 0.34, 0, 1.88, -1.25, CARBON },
		{ "Cabeza", "caja", 1.02, 0.14, 1.08, 0, 2.36, -1.96, BRILLO },
		{ "Cabeza", "caja", 0.16, 0.06, 0.8, 0.34, 2.45, -1.9, REFLEJO, esp = true },
		{ "Cabeza", "caja", 0.12, 0.2, 0.46, 0.17, 2.42, -2.46, CARBON, esp = true },
		{ "Cabeza", "caja", 0.12, 0.32, 0.3, 0.69, 2.0, -2.32, OJO, esp = true },
		{ "Cabeza", "caja", 0.78, 0.5, 0.36, 0, 1.68, -2.78, CARBON },
		-- mandíbulas largas con dientes
		{ "MandibulaD", "linea", 0.42, 1.55, -2.7, 0.84, 1.5, -3.3, 0.32, MANDIBULA, esp = true },
		{ "MandibulaD", "linea", 0.84, 1.5, -3.3, 0.16, 1.46, -4.0, 0.26, MANDIBULA, esp = true },
		{ "MandibulaD", "linea", 0.66, 1.49, -3.42, 0.36, 1.48, -3.3, 0.12, AGUIJON, esp = true },
		{ "MandibulaD", "linea", 0.42, 1.48, -3.66, 0.16, 1.47, -3.55, 0.12, AGUIJON, esp = true },
		-- antenas larguísimas en codo
		{ "AntenaD", "linea", 0.28, 2.25, -2.5, 1.2, 3.1, -2.75, 0.15, PATA, esp = true },
		{ "AntenaD", "linea", 1.2, 3.1, -2.75, 1.42, 2.5, -4.1, 0.12, BRILLO, esp = true },
		-- abdomen en dos tambores con una cintura marcada y aguijón a la vista
		{ "Gaster", "caja", 1.3, 1.26, 0.92, 0, 1.76, 2.2, NEGRO },
		{ "Gaster", "caja", 0.16, 0.08, 0.68, 0.36, 2.41, 2.2, REFLEJO, esp = true },
		{ "Gaster", "caja", 1.0, 0.96, 0.24, 0, 1.74, 2.72, 0x4A3A30 },
		{ "Gaster", "caja", 1.5, 1.42, 0.9, 0, 1.78, 3.2, CARBON },
		{ "Gaster", "caja", 0.18, 0.08, 0.66, 0.42, 2.51, 3.2, REFLEJO, esp = true },
		{ "Cola", "caja", 1.24, 1.16, 0.56, 0, 1.74, 3.86, NEGRO },
		{ "Cola", "caja", 0.8, 0.76, 0.44, 0, 1.7, 4.3, CARBON },
		{ "Cola", "linea", 0, 1.66, 4.45, 0, 1.5, 5.15, 0.13, AGUIJON },
		-- patas largas y gruesas
		{ "PataD1", "linea", 0.5, 1.6, -0.65, 1.75, 2.7, -1.35, 0.32, CARBON, esp = true },
		{ "PataD1", "linea", 1.75, 2.7, -1.35, 2.5, 0.55, -2.35, 0.22, PATA, esp = true },
		{ "PataD1", "linea", 2.5, 0.55, -2.35, 2.75, 0.1, -2.95, 0.14, OJO, esp = true },
		{ "PataD2", "linea", 0.5, 1.6, 0.05, 1.95, 2.8, 0.1, 0.32, CARBON, esp = true },
		{ "PataD2", "linea", 1.95, 2.8, 0.1, 2.85, 0.55, 0.25, 0.22, PATA, esp = true },
		{ "PataD2", "linea", 2.85, 0.55, 0.25, 3.3, 0.1, 0.3, 0.14, OJO, esp = true },
		{ "PataD3", "linea", 0.5, 1.6, 0.7, 1.8, 2.9, 1.6, 0.32, CARBON, esp = true },
		{ "PataD3", "linea", 1.8, 2.9, 1.6, 2.7, 0.55, 2.9, 0.22, PATA, esp = true },
		{ "PataD3", "linea", 2.7, 0.55, 2.9, 3.0, 0.1, 3.5, 0.14, OJO, esp = true },
	},
	pasiva = { nombre = "Aquí manda la que gana", texto = "Vencer a una de tu tamaño o más grande, o a tu retadora, te sube de rango (hasta 3). Cada rango: 8 % más daño y 7 % menos daño recibido. Si tu retadora se escapa, bajas uno." },
	alNacer = function(A, u) pintarRango(A, u) end,
	alMatar = function(A, u, v)
		if u.cria or v == u.mem.retadora then return end -- lo de la retadora lo cuenta el castigo
		if v.forma and v.forma >= u.forma and not v.cria then subir(A, u) end
	end,
	antesDeMorder = function(A, u, v, n) return n * (1 + 0.08 * rango(u)) end,
	alRecibir = function(A, u, atacante, n) return n * (1 - 0.07 * rango(u)) end,
	poses = {
		-- abre, cierra, levanta a la rival y la azota
		azote = {
			{ 0 },
			{ 0.2, Cuerpo = { 0, -0.2, 0.7, -5, 0, 0 }, Cabeza = { 14, 0, 0 }, Mandibulas = 48, Antenas = { -30, 0, 0 } },
			{ 0.35, Cuerpo = { 0, 0, -1.1, -4, 0, 0 }, Cabeza = { -6, 0, 0 }, Mandibulas = -6 },
			{ 0.62, Cuerpo = { 0, 1.4, 0.2, 40, 0, 0 }, Cabeza = { 32, 0, 0 }, Mandibulas = -6, Patas1 = { 40, 0, 0 }, Gaster = { 14, 0, 0 } },
			{ 0.8, Cuerpo = { 0, 1.5, 0.3, 43, 0, 0 }, Cabeza = { 36, 0, 0 }, Mandibulas = -6, Patas1 = { 40, 0, 0 }, Gaster = { 14, 0, 0 } },
			{ 0.95, Cuerpo = { 0, -0.5, -0.8, -11, 0, 0 }, Cabeza = { -24, 0, 0 }, Mandibulas = 30, Gaster = { -14, 0, 0 } },
			{ 1.45 },
		},
		-- mete el abdomen por debajo, brinca encima y unta el aguijón
		untar = {
			{ 0 },
			{ 0.24, Cuerpo = { 0, 0.5, 0.6, 12, 0, 0 }, Gaster = { 60, 0, 0 }, Cola = { 35, 0, 0 }, Antenas = { 25, 0, 0 } },
			{ 0.4, Cuerpo = { 0, 1.2, -1.0, 26, 0, 0 }, Gaster = { 98, 0, 0 }, Cola = { 60, 0, 0 }, Cabeza = { -20, 0, 0 } },
			{ 0.52, Cuerpo = { 0.2, 1.2, -1.0, 26, 9, 0 }, Gaster = { 98, 14, 0 }, Cola = { 60, 0, 0 }, Cabeza = { -20, 0, 0 } },
			{ 0.64, Cuerpo = { -0.2, 1.2, -1.0, 26, -9, 0 }, Gaster = { 98, -14, 0 }, Cola = { 60, 0, 0 }, Cabeza = { -20, 0, 0 } },
			{ 1.05 },
		},
		-- postura de dominante: alta, con las antenas azotando
		erguida = {
			{ 0 },
			{ 0.25, Cuerpo = { 0, 0.9, 0.2, 24, 0, 0 }, Mandibulas = 45, Antenas = { 35, 0, 0 }, Patas1 = { 30, 0, 0 } },
			{ 0.4, Cuerpo = { 0, 0.9, 0.2, 24, 0, 0 }, Mandibulas = 45, Antenas = { -25, 0, 0 }, Patas1 = { 30, 0, 0 } },
			{ 0.55, Cuerpo = { 0, 0.9, 0.2, 24, 0, 0 }, Mandibulas = 45, Antenas = { 35, 0, 0 }, Patas1 = { 30, 0, 0 } },
			{ 0.9 },
		},
		-- colgada de una pata, jalando hacia atrás
		tiron = {
			{ 0 },
			{ 0.12, Cuerpo = { 0, -0.2, -0.7, -6, 0, 0 }, Mandibulas = -6 },
			{ 0.35, Cuerpo = { 0, -0.35, 0.8, 8, 10, 0 }, Cabeza = { -12, 0, 0 }, Mandibulas = -6 },
			{ 0.55, Cuerpo = { 0, -0.35, 0.7, 8, -10, 0 }, Cabeza = { -12, 0, 0 }, Mandibulas = -6 },
			{ 0.8 },
		},
	},
	fx = {
		-- untada de ámbar pegada al lomo de la retadora, que va goteando
		retadora = function(C, p)
			local r = C.raiz(p.modelo)
			local h = p.modelo and p.modelo:FindFirstChildOfClass("Humanoid")
			if not r or not h then return end
			local s, manchas, gota = p.modelo:GetAttribute("Escala") or 1, {}, 0
			for i = 1, 8 do
				local z = -1.9 + i * 0.55
				local q = C.pieza({ Size = Vector3.new(C.azar:NextNumber(0.4, 0.8), 0.16, C.azar:NextNumber(0.35, 0.6)) * s, Color = Color3.fromRGB(214, 168, 58):Lerp(Color3.fromRGB(120, 80, 25), C.azar:NextNumber(0, 0.5)), Transparency = 0.15 }, p.dura + 0.5)
				manchas[i] = { q, CFrame.new(C.azar:NextNumber(-0.4, 0.4) * s, (0.85 + C.azar:NextNumber(0, 0.25)) * s, z * s) * CFrame.Angles(0, C.azar:NextNumber(0, 3), C.azar:NextNumber(-0.4, 0.4)) }
			end
			C.cuadros(p.dura, function(_, dt)
				if not r.Parent or h.Health <= 0 then error("ya") end
				for _, m in manchas do m[1].CFrame = r.CFrame * m[2] end
				gota += dt or 0
				if gota > 0.3 then
					gota = 0
					local m = manchas[C.azar:NextInteger(1, #manchas)][1]
					local q = C.pieza({ Size = Vector3.one * 0.22 * s, Color = m.Color, Position = m.Position }, 0.55)
					C.tween(q, 0.5, { Position = m.Position - Vector3.new(0, 1.9 * s, 0), Size = Vector3.new(0.35, 0.06, 0.35) * s }, "Quad", "In")
				end
			end, function() for _, m in manchas do m[1]:Destroy() end end)
		end,
	},
	habilidades = {
		{ nombre = "Azote de gigante", texto = "Prensa a la de enfrente, la levanta por el aire y la azota contra el piso: 34 / 48 / 66. A las que estén donde cae: 14 / 20 / 28, y quedan lentas.",
			espera = 9, carga = 0.35, pose = "azote", rango = 8,
			aviso = function(A, u) A.sonido("morder", u, 0.55) end,
			usar = function(A, u, n)
				local s = A.escala(u)
				local v = A.objetivo(u, ({ 8, 10, 13 })[n], 90)
				if not v then return false end
				local k = 1 + 0.08 * rango(u)
				A.ocupar(u, 0.9)
				A.sonido("golpe", u, 0.7)
				A.danar(u, v, ({ 12, 16, 20 })[n] * k, "PRENSA", { empuje = 0 })
				local cae = A.frente(u, 4.4 * s)
				local volando = A.viva(v) and not A.tiene(v, "firme") and not A.tiene(v, "inmune")
				if volando then
					A.estado(v, "aturdida", 0.65, nil, u)
					A.saltar(v, cae, 0.6)
				end
				A.fx("aviso", { pos = cae, radio = 7 + 2 * n, dura = 0.6, color = Color3.fromRGB(255, 160, 60) })
				if not A.esperar(u, 0.6) then return end
				if volando and A.viva(v) then
					A.danar(u, v, ({ 22, 32, 46 })[n] * k, "¡AZOTE!", { empuje = 0 })
				end
				A.fx("anillo", { pos = cae, radio = 7 + 2 * n, color = Color3.fromRGB(150, 120, 80), neon = false, alto = 2.5 })
				A.fx("polvo", { pos = cae, n = 20, fuerza = 26, tam = 1.2 })
				A.fx("temblor", { fuerza = 1 + n * 0.4, pos = cae })
				A.sonido("desplome", cae, 0.9)
				for _, x in A.enemigos(u, cae, 7 + 2 * n) do
					if x ~= v then
						A.danar(u, x, ({ 14, 20, 28 })[n] * k, "TEMBLOR", { empuje = 0 })
						A.empujar(x, cae, 34, 22)
						A.estado(x, "lenta", 2, 0.3, u)
					end
				end
			end },
		{ nombre = "¡Retadora!", texto = "Unta a una rival con el aguijón: 22 / 30 de daño, y 8 segundos recibe 20 % más daño de todas. 2 / 3 hermanas salen a colgarse de sus patas. Si cae, subes de rango; si se escapa, bajas.",
			espera = 18, carga = 0.4, pose = "untar", rango = 9,
			cuando = function(A, u) return u.mem.retadora == nil and u.blanco ~= nil and not u.blanco.cria end,
			aviso = function(A, u) A.sonido("siseo", u, 0.7) end,
			usar = function(A, u, n)
				if u.mem.retadora then return false end
				local v = A.objetivo(u, ({ 0, 11, 14 })[n], 100)
				if not v then return false end
				A.danar(u, v, ({ 0, 22, 30 })[n] * (1 + 0.08 * rango(u)), "AGUIJÓN", { empuje = 0 })
				A.sonido("aguijon", v, 0.8)
				if not A.viva(v) then
					if not v.cria then subir(A, u) end
					return
				end
				u.mem.retadora = v
				A.estado(v, "marcada", 8, 0.2, u)
				A.texto(v, "¡RETADORA!", AMBAR)
				A.fxPropio(u, "retadora", { modelo = v.modelo, dura = 8 })
				A.sonido("alerta", u, 1.1)
				for _, x in A.aliadas(u, A.pos(u), 30) do A.estado(x, "rapida", 2.5, 0.25, u) end
				task.spawn(castigo, A, u, v, n)
			end },
	},
}
