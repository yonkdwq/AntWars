-- Cosechadora: las semillas son su munición, su trampa y su comida. Tirarlas o molerlas: esa es la decisión.
local NEGRO, CAFE, BRILLO, PATA = 0x17110F, 0x2C1B15, 0x4A3B36, 0x43241A
local ROJO, ROJO_CLARO, ROJO_OSCURO, MANDIBULA = 0x8C2A1B, 0xA93C24, 0x6B1F15, 0x34110C
local GRANO, GRANO_CLARO, GRANO_OSCURO, VELLO = 0xD8AE52, 0xEFD48C, 0x8F6327, 0xC9A46A
local MAXIMO = 5
local C_GRANO, C_MIGA = Color3.fromRGB(216, 174, 82), Color3.fromRGB(238, 218, 170)

local function pintar(A, u)
	A.recurso(u, "Semillas", u.mem.semillas or 0, MAXIMO, C_GRANO)
	local hay = (u.mem.semillas or 0) > 0
	if u.mem.enBoca ~= hay then -- el grano se ve en las mandíbulas mientras le queden
		u.mem.enBoca = hay
		A.mostrar(u, "Semilla", hay)
	end
end
local function sumar(A, u, n)
	u.mem.semillas = math.clamp((u.mem.semillas or 0) + n, 0, MAXIMO)
	pintar(A, u)
end
-- adorno en el piso: ni choca ni tapa rayos
local function adorno(A, cf, tam, color, dura)
	local p = A.bloque({ cf = cf, tam = tam, color = color, dura = dura })
	p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
	return p
end
local function borrar(piezas) for _, p in piezas do p:Destroy() end end

-- la semilla se queda tirada: una cosechadora la recoge; una enemiga la pisa y se resbala
local function dejarSemilla(A, u, pos, s)
	pos = A.suelo(pos)
	local cf = CFrame.new(pos + Vector3.new(0, 0.38 * s, 0)) * CFrame.Angles(0, A.azar:NextNumber(0, 6), 0.12)
	local piezas = {
		adorno(A, cf, Vector3.new(0.75, 0.72, 1.3) * s, C_GRANO, 14.5),
		adorno(A, cf, Vector3.new(0.5, 0.5, 1.6) * s, Color3.fromRGB(239, 212, 140), 14.5),
		adorno(A, cf * CFrame.new(0, 0.36 * s, 0), Vector3.new(0.12, 0.06, 1.1) * s, Color3.fromRGB(143, 99, 39), 14.5),
	}
	task.spawn(function()
		task.wait(0.5)
		local hasta = os.clock() + 13.5
		while os.clock() < hasta do
			for _, a in A.aliadas(u, pos, 1.6 * s, true) do
				if a.especie.id == u.especie.id and not a.cria and (a.mem.semillas or 0) < MAXIMO then
					borrar(piezas)
					sumar(A, a, 1)
					A.sonido("poner", a, 1.5)
					A.texto(a, "+1 semilla", C_GRANO)
					return
				end
			end
			local v = A.enemigos(u, pos, 0.9 * s)[1]
			if v then
				borrar(piezas)
				local va = v.raiz.AssemblyLinearVelocity * Vector3.new(1, 0, 1)
				local patina = if va.Magnitude > 2 then va.Unit else v.raiz.CFrame.LookVector
				if A.estado(v, "paralizada", 0.6, nil, u) then
					A.texto(v, "¡RESBALÓN!", C_GRANO)
					A.empujar(v, A.pos(v) - patina, 26, 16)
				end
				A.danar(u, v, 6 + 2 * s, "RESBALÓN", { empuje = 0 })
				A.fx("estallido", { pos = pos + Vector3.new(0, 0.6, 0), color = { C_GRANO, C_MIGA }, n = 8, tam = 0.4 * s, fuerza = 16 })
				A.sonido("romper", pos, 1.5)
				return
			end
			task.wait(0.12)
		end
		borrar(piezas)
	end)
end

-- un pan en el piso: cura a la primera aliada herida que llegue; si lo pisa una enemiga, se deshace
local function dejarPan(A, u, pos, cura)
	pos = A.suelo(pos)
	local cf = CFrame.new(pos + Vector3.new(0, 0.5, 0)) * CFrame.Angles(0, A.azar:NextNumber(0, 6), 0)
	local piezas = {
		adorno(A, cf, Vector3.new(2.3, 1, 1.7), Color3.fromRGB(196, 140, 72), 12.5),
		adorno(A, cf * CFrame.new(0, 0.45, 0), Vector3.new(1.8, 0.7, 1.25), Color3.fromRGB(222, 176, 104), 12.5),
		adorno(A, cf * CFrame.new(-0.4, 0.8, 0) * CFrame.Angles(0, 0.5, 0), Vector3.new(0.2, 0.1, 1.05), Color3.fromRGB(247, 230, 188), 12.5),
		adorno(A, cf * CFrame.new(0.4, 0.8, 0) * CFrame.Angles(0, 0.5, 0), Vector3.new(0.2, 0.1, 1.05), Color3.fromRGB(247, 230, 188), 12.5),
	}
	A.fx("estallido", { pos = pos + Vector3.new(0, 0.5, 0), color = C_MIGA, n = 5, tam = 0.35, fuerza = 10 })
	task.spawn(function()
		local desde = os.clock()
		task.wait(0.5) -- que se vea antes de que se lo coman
		while os.clock() - desde < 12 do
			for _, a in A.aliadas(u, pos, 2.4, true) do
				if a.hum.Health < a.hum.MaxHealth - 1 then
					borrar(piezas)
					A.curar(u, a, cura, "PAN")
					A.estado(a, "regenera", 3, cura / 6, u)
					A.fx("estallido", { pos = pos + Vector3.new(0, 1, 0), color = C_MIGA, n = 9, tam = 0.4, fuerza = 14 })
					A.sonido("poner", pos, 0.8)
					return
				end
			end
			if A.enemigos(u, pos, 1.2)[1] then
				borrar(piezas)
				A.fx("polvo", { pos = pos + Vector3.new(0, 0.5, 0), n = 8, color = C_MIGA })
				A.sonido("romper", pos, 1.2)
				return
			end
			task.wait(0.15)
		end
		borrar(piezas)
	end)
end
-- lugares para el pan: a los pies de las heridas (la más grave primero) y, si sobran, alrededor
local function lugarPan(A, u, i, dados)
	local peor, menos
	for _, a in A.aliadas(u, A.pos(u), 26, true) do
		local k = a.hum.Health / a.hum.MaxHealth + (dados[a] or 0) * 0.3
		if a.hum.Health < a.hum.MaxHealth * 0.95 and k < 1.2 and (not menos or k < menos) then peor, menos = a, k end
	end
	if peor then
		dados[peor] = (dados[peor] or 0) + 1
		return if peor == u then A.frente(u, 0, (if i % 2 == 0 then 1.8 else -1.8) * A.escala(u)) else A.suelo(A.pos(peor))
	end
	local a = i * 1.26
	return A.suelo(A.pos(u) + Vector3.new(math.cos(a), 0, math.sin(a)) * (5 * A.escala(u)))
end

return {
	nombre = "Hormiga cosechadora", cientifico = "Messor barbarus", rol = "Tiradora",
	lema = "Te tira la semilla... y con la que sobra hace pan.",
	real = "Vive de semillas: hace caminos larguísimos para cargarlas y las guarda en graneros bajo tierra. Las grandes tienen una cabeza roja enorme, llena de músculo, para partirlas. Mastican el grano con saliva hasta hacer una pasta que se conoce como pan de hormiga.",
	stats = { vida = 1.08, dano = 1.06, velocidad = 0.88, espera = 1.1 },
	lejos = 17,
	crece = { Cabeza = { 0.78, 1, 1.28, 1.52 }, Gaster = { 1.05, 1, 0.98, 0.96 } },
	articulaciones = {
		Cabeza = { 0, 1.75, -1.0 }, Gaster = { 0, 1.6, 1.8 }, Cola = { 0, 1.7, 2.95 },
		MandibulaD = { 0.5, 1.5, -2.5 }, AntenaD = { 0.42, 2.25, -2.2 }, Semilla = { 0, 1.5, -3.1 },
	},
	padres = { Semilla = "Cabeza" },
	modelo = {
		-- tórax negro con joroba al frente
		{ "Torax", "caja", 0.96, 0.8, 1.6, 0, 1.6, 0, NEGRO },
		{ "Torax", "caja", 1.18, 0.84, 0.86, 0, 1.86, -0.46, CAFE },
		{ "Torax", "caja", 0.8, 0.12, 0.6, 0, 2.32, -0.46, BRILLO },
		{ "Torax", "caja", 0.78, 0.46, 0.5, 0, 1.92, 0.16, NEGRO },
		{ "Torax", "caja", 0.84, 0.6, 0.6, 0, 1.76, 0.6, CAFE },
		{ "Torax", "caja", 0.5, 0.46, 0.44, 0, 1.74, -1.0, NEGRO },
		-- cintura de dos nudos
		{ "Torax", "caja", 0.3, 0.3, 0.9, 0, 1.45, 1.2, NEGRO },
		{ "Torax", "caja", 0.5, 0.66, 0.32, 0, 1.74, 1.14, CAFE },
		{ "Torax", "caja", 0.66, 0.58, 0.34, 0, 1.66, 1.6, NEGRO },
		-- cabezota roja, cuadrada y con surco
		{ "Cabeza", "caja", 1.5, 1.1, 1.2, 0, 1.86, -1.85, ROJO },
		{ "Cabeza", "caja", 0.68, 0.96, 0.44, 0.4, 1.92, -1.16, ROJO, esp = true },
		{ "Cabeza", "caja", 1.66, 0.72, 0.8, 0, 1.76, -1.95, ROJO_OSCURO },
		{ "Cabeza", "caja", 0.58, 0.2, 1.1, 0.36, 2.44, -1.72, ROJO_CLARO, esp = true },
		{ "Cabeza", "caja", 1.0, 0.44, 0.32, 0, 1.62, -2.52, ROJO_OSCURO },
		{ "Cabeza", "caja", 0.12, 0.28, 0.28, 0.77, 2.26, -1.95, 0x0B0707, esp = true },
		{ "Cabeza", "linea", 0.3, 1.36, -2.3, 0.36, 1.06, -2.75, 0.07, VELLO, esp = true },
		-- mandíbulas cortas y anchas, de molino
		{ "MandibulaD", "linea", 0.5, 1.5, -2.5, 0.78, 1.46, -2.92, 0.42, MANDIBULA, esp = true },
		{ "MandibulaD", "linea", 0.78, 1.46, -2.92, 0.5, 1.44, -3.3, 0.36, MANDIBULA, esp = true },
		{ "AntenaD", "linea", 0.42, 2.25, -2.2, 1.12, 2.8, -2.5, 0.13, ROJO_OSCURO, esp = true },
		{ "AntenaD", "linea", 1.12, 2.8, -2.5, 1.25, 2.3, -3.3, 0.12, PATA, esp = true },
		-- grano de trigo entre las mandíbulas
		{ "Semilla", "caja", 0.72, 0.68, 1.15, 0, 1.52, -3.35, GRANO },
		{ "Semilla", "caja", 0.5, 0.5, 1.5, 0, 1.52, -3.35, GRANO_CLARO },
		{ "Semilla", "caja", 0.1, 0.06, 1.0, 0, 1.88, -3.35, GRANO_OSCURO },
		-- abdomen negro y brillante
		{ "Gaster", "caja", 1.2, 1.0, 0.5, 0, 1.64, 2.02, NEGRO },
		{ "Gaster", "caja", 1.66, 1.38, 0.9, 0, 1.72, 2.56, NEGRO },
		{ "Gaster", "caja", 1.1, 0.12, 0.8, 0, 2.43, 2.5, BRILLO },
		{ "Gaster", "caja", 1.7, 1.42, 0.1, 0, 1.72, 2.96, CAFE },
		{ "Cola", "caja", 1.4, 1.16, 0.56, 0, 1.7, 3.26, NEGRO },
		{ "Cola", "caja", 0.9, 0.74, 0.36, 0, 1.66, 3.66, CAFE },
		-- patas firmes de cargadora
		{ "PataD1", "linea", 0.46, 1.5, -0.5, 1.4, 2.25, -1.1, 0.28, CAFE, esp = true },
		{ "PataD1", "linea", 1.4, 2.25, -1.1, 2.1, 0.1, -2.0, 0.18, PATA, esp = true },
		{ "PataD2", "linea", 0.46, 1.5, 0.05, 1.55, 2.3, 0.05, 0.28, CAFE, esp = true },
		{ "PataD2", "linea", 1.55, 2.3, 0.05, 2.4, 0.1, 0.1, 0.18, PATA, esp = true },
		{ "PataD3", "linea", 0.46, 1.5, 0.55, 1.45, 2.35, 1.3, 0.28, CAFE, esp = true },
		{ "PataD3", "linea", 1.45, 2.35, 1.3, 2.25, 0.1, 2.5, 0.18, PATA, esp = true },
	},
	pasiva = { nombre = "Cosecha", texto = "Junta una semilla cada 3 segundos (hasta 5). Las que tiró se quedan en el piso: si pasa encima, las recupera; si las pisa una enemiga, se resbala." },
	alNacer = function(A, u)
		u.mem.semillas, u.mem.cuenta = 3, 0
		pintar(A, u)
	end,
	alPulso = function(A, u)
		if u.cria or (u.mem.semillas or 0) >= MAXIMO then return end
		u.mem.cuenta = (u.mem.cuenta or 0) + 1
		if u.mem.cuenta >= 6 then
			u.mem.cuenta = 0
			sumar(A, u, 1)
		end
	end,
	poses = {
		-- echa la cabezota atrás y la suelta como catapulta
		lanzar = {
			{ 0 },
			{ 0.24, Cabeza = { 42, 0, 0 }, Cuerpo = { 0, 0.5, 0.8, 20, 0, 0 }, Patas1 = { 22, 0, 0 }, Gaster = { 12, 0, 0 } },
			{ 0.35, Cabeza = { -30, 0, 0 }, Cuerpo = { 0, 0, -0.9, -9, 0, 0 }, Mandibulas = 50, Gaster = { -14, 0, 0 } },
			{ 0.5, Cabeza = { -20, 0, 0 }, Cuerpo = { 0, 0, -0.6, -6, 0, 0 }, Mandibulas = 40 },
			{ 0.85 },
		},
		-- un mordisco de molino: abre, tritura de lado a lado
		moler = {
			{ 0, Cabeza = { -14, 0, 0 }, Mandibulas = 6 },
			{ 0.09, Cabeza = { 10, 12, 0 }, Mandibulas = 42, Cuerpo = { 0, 0.15, 0.1, 5, 0, 0 } },
			{ 0.18, Cabeza = { -22, 0, 0 }, Mandibulas = -8, Cuerpo = { 0, -0.2, -0.2, -5, 0, 0 } },
			{ 0.28, Cabeza = { -14, -12, 0 }, Mandibulas = 6 },
			{ 0.42 },
		},
	},
	habilidades = {
		{ nombre = "Semillazo", texto = "Avienta una semilla dura en parábola: 28 / 40 / 56 y empuja; a las de junto, 10 / 14 / 20. Gasta 1 semilla, que se queda en el piso para recogerla... o para que se resbalen.",
			espera = 5, carga = 0.35, pose = "lanzar", rango = 26,
			cuando = function(A, u) return (u.mem.semillas or 0) > 0 end,
			usar = function(A, u, n)
				if (u.mem.semillas or 0) < 1 then
					A.texto(u, "SIN SEMILLAS", Color3.fromRGB(200, 200, 200))
					return false
				end
				local s = A.escala(u)
				local meta = A.punto(u, ({ 24, 28, 32 })[n], 60)
				sumar(A, u, -1)
				A.mostrar(u, "Semilla", false)
				u.mem.enBoca = false
				u.mem.cuenta = 0
				task.delay(0.6, function() if A.viva(u) and u.mem.semillas then pintar(A, u) end end)
				A.sonido("romper", u, 1.7)
				local function pegar(v, pos)
					if v then
						A.danar(u, v, ({ 28, 40, 56 })[n], "SEMILLAZO", { empuje = 0 })
						A.empujar(v, A.pos(u), 40, 18)
					end
					for _, x in A.enemigos(u, pos, 4 + n) do
						if x ~= v then A.danar(u, x, ({ 10, 14, 20 })[n], "GOLPE") end
					end
					A.fx("polvo", { pos = pos, n = 9, fuerza = 16 })
					A.sonido("golpe", pos, 0.8)
					-- rebota a un lado de la que golpeó: hay que ir por ella
					local m = A.mira(u)
					local lado = Vector3.new(-m.Z, 0, m.X) * (if A.azar:NextNumber() < 0.5 then 1 else -1)
					dejarSemilla(A, u, if v then pos + lado * (A.radio(v) + 2.5) + m * 1.5 else pos, 0.8 + 0.2 * s)
				end
				A.tirar(u, { hacia = meta, desde = A.pos(u) + A.mira(u) * 3.4 * s + Vector3.new(0, 1.2 * s, 0), vel = 52, g = 95, radio = 1.4 + 0.2 * n, dura = 2.2,
					color = C_GRANO, tam = Vector3.new(0.75, 0.72, 1.35) * (0.4 + 0.6 * s), rastro = true,
					alPegar = pegar, alCaer = function(pos) pegar(nil, pos) end })
			end },
		{ nombre = "Pan de hormiga", texto = "Se planta y muele hasta 3 / 5 semillas. Cada una es un pan que cura 18 / 22 y un poco más en 3 segundos. Los avienta a los pies de las heridas. Ojo: las enemigas los aplastan.",
			espera = 14, carga = 0.3, pose = "moler", rango = 30,
			cuando = function(A, u)
				if (u.mem.semillas or 0) < 3 then return false end
				for _, a in A.aliadas(u, A.pos(u), 24, true) do
					if a.hum.Health < a.hum.MaxHealth * 0.6 then return true end
				end
				return false
			end,
			aviso = function(A, u) A.sonido("cavar", u, 0.7) end,
			usar = function(A, u, n)
				local k, dados = math.min(u.mem.semillas or 0, ({ 0, 3, 5 })[n]), {}
				if k < 1 then
					A.texto(u, "SIN SEMILLAS", Color3.fromRGB(200, 200, 200))
					return false
				end
				A.estado(u, "plantada", k * 0.3 + 0.1, nil, u)
				A.ocupar(u, k * 0.3 + 0.2)
				for i = 1, k do
					A.pose(u, "moler")
					A.sonido("cavar", u, 0.8 + i * 0.08)
					if not A.esperar(u, 0.3) then return end -- si la aturden, se queda con lo que no molió
					sumar(A, u, -1)
					local boca = A.pos(u) + A.mira(u) * 3.4 * A.escala(u) + Vector3.new(0, 0.6, 0)
					A.fx("estallido", { pos = boca, color = { C_MIGA, C_GRANO }, n = 7, tam = 0.35 * A.escala(u), fuerza = 12, dura = 0.45 })
					local function poner(pos) dejarPan(A, u, pos, ({ 0, 18, 22 })[n]) end
					A.tirar(u, { hacia = lugarPan(A, u, i, dados), desde = boca, vel = 26, g = 80, radio = 0.1, dura = 2.5, color = Color3.fromRGB(222, 176, 104), tam = 1.2,
						alPegar = function(_, pos) poner(pos) end, alCaer = poner })
				end
			end },
	},
}
