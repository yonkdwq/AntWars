-- Hormiga tejedora: arbórea, zancuda y naranja con el abdomen verde. Cose hojas (y enemigas) con la seda de sus larvas.
local NARANJA, CLARO, QUEMADO, PUNTA = 0xD9782C, 0xEDA552, 0xA8501D, 0x3A170B
local VERDE, LIMA, MUSGO, OJO = 0x79B23A, 0xC3DB72, 0x4E8428, 0x140D0A
local CREMA, HUESO, AMBAR = 0xF3E8C8, 0xE2D2A4, 0xB9803F
local SEDA = Color3.fromRGB(245, 243, 230)
local HOJAS = { Color3.fromRGB(86, 138, 48), Color3.fromRGB(104, 156, 56), Color3.fromRGB(72, 120, 44), Color3.fromRGB(128, 164, 62) }
local PANELES, INCLINA = 10, 16
local nidos = {} -- solo cliente: el nido que tiene puesto cada hormiga

local function cosida(u, v)
	local c = u.mem.cosidas and u.mem.cosidas[v]
	return c ~= nil and os.clock() < c
end
local function nidoVivo(u)
	local z = u.mem.nido
	return if z and os.clock() < z.hasta then z else nil
end
-- guarda la larva, si no la volvió a sacar mientras tanto
local function sacarLarva(A, u)
	local mem = u.mem
	mem.larva = (mem.larva or 0) + 1
	local vez = mem.larva
	A.mostrar(u, "Larva", true)
	task.delay(1, function()
		if u.mem == mem and mem.larva == vez and u.modelo.Parent then A.mostrar(u, "Larva", false) end
	end)
end

-- amarra a la primera con las que tenga cerca. La seda aguanta unos segundos: si una se aleja, regresa de un tirón
local function coser(A, u, v, n)
	local nido = nidoVivo(u)
	local centro, radio, cuantas = A.pos(v), 11, 2
	if nido and (A.pos(v) * Vector3.new(1, 0, 1) - nido.pos * Vector3.new(1, 0, 1)).Magnitude < nido.radio then
		centro, radio, cuantas = nido.pos, nido.radio, 4
	end
	local grupo = { v }
	for _, w in A.enemigos(u, centro, radio) do
		if w ~= v and #grupo < cuantas then table.insert(grupo, w) end
	end
	A.fxPropio(u, "hebra", { a = u.modelo, b = v.modelo })
	A.sonido("alas", v, 1.9)
	local mem, dura = u.mem, 3.5
	mem.cosidas = mem.cosidas or {}
	local medio = Vector3.zero
	for _, w in grupo do medio += A.pos(w) / #grupo end
	local cantidad = ({ 20, 28, 38 })[n]
	for i, w in grupo do
		mem.cosidas[w] = os.clock() + dura
		A.jalar(w, medio, 0.28, 2.2 * A.escala(w))
		A.estado(w, "enredada", if #grupo > 1 then 0.8 else 1.1, nil, u)
		A.estado(w, "lenta", dura, 0.3, u)
		if grupo[i + 1] then A.fx("lazo", { a = w.modelo, b = grupo[i + 1].modelo, color = SEDA, grosor = 0.3, dura = dura, neon = false }) end
		A.fxPropio(u, "madeja", { modelo = w.modelo, dura = dura })
		A.danar(u, w, cantidad, "COSIDA", { empuje = 0 })
	end
	if #grupo < 2 then
		A.charco(u, { pos = A.pies(v), radio = 3.2 * A.escala(v), dura = 1.6, color = SEDA, tipo = "red" })
		return
	end
	local hasta = os.clock() + dura
	task.wait(0.4)
	while os.clock() < hasta and u.mem == mem do
		local vivas, c = {}, Vector3.zero
		for _, w in grupo do if A.viva(w) then table.insert(vivas, w) end end
		if #vivas < 2 then return end
		for _, w in vivas do c += A.pos(w) / #vivas end
		for _, w in vivas do
			local deja = 3 + 2 * A.escala(w)
			if ((A.pos(w) - c) * Vector3.new(1, 0, 1)).Magnitude > deja + 1.5 then A.jalar(w, c, 0.2, deja) end
		end
		task.wait(0.2)
	end
end

-- hoja parada sobre su base: { ancho, alto, largo de cada tramo, altura del centro, qué tan salido }
local TRAMOS = { { 0.72, 0.34, 0.16, 0 }, { 1.08, 0.4, 0.48, 0.03 }, { 0.62, 0.3, 0.8, -0.03 }, { 0.05, 0.98, 0.5, 0.22 } }
local function hacerHoja(C, i, ancho, alto)
	local h = {}
	for k, t in TRAMOS do
		local color = HOJAS[i % #HOJAS + 1]
		if k == 4 then color = Color3.fromRGB(196, 206, 122) elseif k == 3 then color = color:Lerp(Color3.fromRGB(170, 176, 70), 0.25) end
		h[k] = { p = C.pieza({ Size = Vector3.new(ancho * t[1], alto * t[2], 0.4), Color = color, CFrame = CFrame.new(0, -50, 0) }), y = alto * t[3], z = t[4] }
	end
	return h
end
local function ponerHoja(h, bisagra, grados, alfa)
	local cf = bisagra * CFrame.Angles(math.rad(grados), 0, 0)
	for _, x in h do
		x.p.CFrame = cf * CFrame.new(0, x.y, x.z)
		x.p.Transparency = alfa
	end
end

return {
	nombre = "Hormiga tejedora", cientifico = "Oecophylla smaragdina", rol = "Control",
	lema = "Cose a dos enemigas juntas y cierra un nido de hojas alrededor.",
	real = "Vive en los árboles, dentro de hojas vivas. Las obreras se agarran de la cintura unas a otras y hacen cadenas para doblar la hoja. Luego la cosen moviendo a sus larvas de un lado a otro, porque solo ellas sueltan seda.",
	stats = { vida = 0.92, dano = 0.94, velocidad = 1.15, alcance = 1.1, escala = 0.98 },
	salto = 1.3,
	crece = { Cabeza = { 0.94, 1, 1.07, 1.14 }, MandibulaD = { 0.95, 1, 1.08, 1.15 } },
	articulaciones = {
		Cabeza = { 0, 2.5, -1.45 }, Gaster = { 0, 2.3, 1.95 }, Cola = { 0, 2.62, 2.95 },
		MandibulaD = { 0.3, 2.42, -2.95 }, AntenaD = { 0.26, 2.85, -2.75 }, Larva = { 0, 2.35, -3.6 },
	},
	padres = { Larva = "Cabeza" }, ocultos = { "Larva" },
	modelo = {
		-- tórax delgado, con cintura de silla de montar
		{ "Torax", "caja", 0.74, 0.68, 0.86, 0, 2.42, -0.72, NARANJA },
		{ "Torax", "caja", 0.56, 0.22, 0.7, 0, 2.76, -0.7, CLARO },
		{ "Torax", "caja", 0.34, 0.36, 0.56, 0, 2.46, -1.3, QUEMADO },
		{ "Torax", "caja", 0.36, 0.36, 0.66, 0, 2.28, -0.05, QUEMADO },
		{ "Torax", "caja", 0.6, 0.6, 0.78, 0, 2.38, 0.55, NARANJA },
		{ "Torax", "caja", 0.46, 0.2, 0.6, 0, 2.7, 0.52, CLARO, rx = 8 },
		-- pecíolo larguísimo y bajo
		{ "Torax", "caja", 0.22, 0.24, 1.1, 0, 2.2, 1.35, QUEMADO },
		{ "Torax", "caja", 0.34, 0.32, 0.42, 0, 2.28, 1.5, NARANJA },
		-- cabeza ancha atrás y angosta adelante, ojos grandes
		{ "Cabeza", "caja", 1.32, 0.8, 0.62, 0, 2.6, -2.0, NARANJA },
		{ "Cabeza", "caja", 1.1, 0.82, 0.7, 0, 2.58, -2.45, NARANJA },
		{ "Cabeza", "caja", 0.78, 0.66, 0.4, 0, 2.5, -2.88, CLARO },
		{ "Cabeza", "caja", 0.8, 0.2, 0.86, 0, 3.0, -2.2, CLARO },
		{ "Cabeza", "caja", 0.42, 0.42, 0.26, 0.42, 2.56, -1.72, QUEMADO, esp = true },
		{ "Cabeza", "caja", 0.24, 0.46, 0.52, 0.55, 2.76, -2.46, OJO, esp = true },
		-- mandíbulas largas de cizalla que se cruzan
		{ "MandibulaD", "linea", 0.3, 2.42, -2.95, 0.58, 2.36, -3.45, 0.24, QUEMADO, esp = true },
		{ "MandibulaD", "linea", 0.58, 2.36, -3.45, 0.1, 2.32, -4.0, 0.18, PUNTA, esp = true },
		{ "MandibulaD", "linea", 0.46, 2.35, -3.5, 0.2, 2.33, -3.55, 0.13, PUNTA, esp = true },
		-- antenas larguísimas
		{ "AntenaD", "linea", 0.26, 2.85, -2.75, 1.25, 4.0, -3.2, 0.12, QUEMADO, esp = true },
		{ "AntenaD", "linea", 1.25, 4.0, -3.2, 1.7, 3.2, -5.0, 0.1, CLARO, esp = true },
		-- abdomen chico, verde manzana, levantado
		{ "Gaster", "caja", 0.7, 0.62, 0.5, 0, 2.4, 2.1, MUSGO, rx = -14 },
		{ "Gaster", "caja", 1.12, 1.0, 0.72, 0, 2.56, 2.58, VERDE, rx = -14 },
		{ "Gaster", "caja", 1.16, 1.04, 0.12, 0, 2.5, 2.3, LIMA, rx = -14 },
		{ "Gaster", "caja", 0.78, 0.2, 0.7, 0, 3.12, 2.72, LIMA, rx = -14 },
		{ "Cola", "caja", 0.74, 0.2, 0.6, 0, 3.32, 3.32, LIMA, rx = -14 },
		{ "Cola", "caja", 1.18, 1.06, 0.66, 0, 2.74, 3.2, VERDE, rx = -14 },
		{ "Cola", "caja", 1.22, 1.1, 0.12, 0, 2.66, 2.93, LIMA, rx = -14 },
		{ "Cola", "caja", 0.9, 0.8, 0.44, 0, 2.88, 3.68, MUSGO, rx = -14 },
		{ "Cola", "caja", 0.94, 0.84, 0.1, 0, 2.82, 3.52, LIMA, rx = -14 },
		{ "Cola", "caja", 0.42, 0.38, 0.3, 0, 2.96, 3.98, LIMA, rx = -14 },
		-- patas de zancuda: fémur, tibia y tarso
		{ "PataD1", "linea", 0.32, 2.25, -0.9, 1.6, 3.55, -2.0, 0.22, NARANJA, esp = true },
		{ "PataD1", "linea", 1.6, 3.55, -2.0, 2.65, 1.2, -3.1, 0.15, CLARO, esp = true },
		{ "PataD1", "linea", 2.65, 1.2, -3.1, 3.05, 0.1, -3.7, 0.12, QUEMADO, esp = true },
		{ "PataD2", "linea", 0.32, 2.25, 0.0, 1.85, 3.65, -0.1, 0.22, NARANJA, esp = true },
		{ "PataD2", "linea", 1.85, 3.65, -0.1, 3.1, 1.2, -0.1, 0.15, CLARO, esp = true },
		{ "PataD2", "linea", 3.1, 1.2, -0.1, 3.65, 0.1, -0.2, 0.12, QUEMADO, esp = true },
		{ "PataD3", "linea", 0.32, 2.25, 0.65, 1.65, 3.7, 1.8, 0.22, NARANJA, esp = true },
		{ "PataD3", "linea", 1.65, 3.7, 1.8, 2.75, 1.2, 3.1, 0.15, CLARO, esp = true },
		{ "PataD3", "linea", 2.75, 1.2, 3.1, 3.2, 0.1, 3.8, 0.12, QUEMADO, esp = true },
		-- la larva: gusanito gordo con la cabeza al frente, por donde sale la seda
		{ "Larva", "caja", 0.44, 0.44, 0.36, 0, 2.32, -3.62, CREMA },
		{ "Larva", "caja", 0.52, 0.52, 0.34, 0, 2.27, -3.94, HUESO },
		{ "Larva", "caja", 0.48, 0.48, 0.36, 0, 2.29, -4.26, CREMA },
		{ "Larva", "caja", 0.38, 0.38, 0.3, 0, 2.38, -4.56, HUESO },
		{ "Larva", "caja", 0.22, 0.22, 0.2, 0, 2.46, -4.78, AMBAR },
	},
	pasiva = { nombre = "Fuerza de cadena", texto = "Tu mordida jala en vez de empujar. A las cosidas les duele 25 % más, y la compañera de costura siente una tercera parte." },
	antesDeMorder = function(A, u, v, n, opc)
		opc.empuje = 0
		return if cosida(u, v) then n * 1.25 else n
	end,
	alMorder = function(A, u, v, n)
		A.jalar(v, A.pos(u), 0.16, A.radio(u) + A.radio(v) + 2.4 * A.escala(u))
		if not cosida(u, v) then return end
		for w in table.clone(u.mem.cosidas) do
			if w ~= v and cosida(u, w) and A.viva(w) then A.danar(u, w, n / 3, "HILO", { empuje = 0 }) end
		end
	end,
	poses = {
		-- mueve a la larva de lado a lado, como lanzadera, y suelta la puntada
		tejer = { { 0 }, { 0.1, Cabeza = { 4, 30, 0 }, Larva = { 0, 20, 0 }, Cuerpo = { 0, 0.15, 0.2, 6, 0, 0 }, Mandibulas = 6 },
			{ 0.21, Cabeza = { 4, -30, 0 }, Larva = { 0, -20, 0 }, Cuerpo = { 0, 0.2, 0.3, 8, 0, 0 }, Mandibulas = 6 },
			{ 0.34, Cabeza = { 26, 12, 0 }, Larva = { 20, 0, 0 }, Cuerpo = { 0, 0.4, 0.8, 16, 0, 0 }, Patas1 = { 28, 0, 0 }, Gaster = { -25, 0, 0 } },
			{ 0.45, Cabeza = { -14, 0, 0 }, Larva = { -10, 0, 0 }, Cuerpo = { 0, -0.2, -1.0, -8, 0, 0 }, Gaster = { 12, 0, 0 } }, { 0.85 } },
		-- se estira, muerde la orilla de la hoja y la jala con todo el cuerpo
		jalon = { { 0 }, { 0.28, Cuerpo = { 0, 1.0, -0.6, 40, 0, 0 }, Cabeza = { 14, 0, 0 }, Patas1 = { 48, 0, 0 }, Mandibulas = 38, Antenas = { 25, 0, 0 } },
			{ 0.5, Cuerpo = { 0, 1.1, -0.8, 44, 0, 0 }, Cabeza = { 18, 0, 0 }, Patas1 = { 55, 0, 0 }, Mandibulas = 0 },
			{ 0.7, Cuerpo = { 0, -0.5, 1.1, -10, 0, 0 }, Cabeza = { -18, 0, 0 }, Patas1 = { -15, 0, 0 }, Gaster = { -50, 0, 0 }, Cola = { -25, 0, 0 } },
			{ 0.95, Cuerpo = { 0, -0.4, 0.9, -8, 0, 0 }, Cabeza = { -8, 16, 0 }, Gaster = { -40, 0, 0 } }, { 1.3 } },
	},
	habilidades = {
		{ nombre = "Puntada", texto = "Saca una larva y dispara su seda: 20 / 28 / 38. Cose a la que pegue con otra que tenga cerca: 3.5 s amarradas, y si se separan regresan de un tirón. Dentro de tu nido cose hasta 4.",
			espera = 8, carga = 0.45, pose = "tejer", rango = 22,
			aviso = function(A, u)
				sacarLarva(A, u)
				A.sonido("alas", u, 1.4)
			end,
			usar = function(A, u, n)
				local e, lejos = A.escala(u), ({ 24, 28, 34 })[n]
				local desde = A.pos(u) + A.mira(u) * 4.6 * e + Vector3.new(0, 0.9 * e, 0)
				local v = A.objetivo(u, lejos, 60)
				A.sonido("siseo", u, 2.4)
				A.tirar(u, { desde = desde, hacia = if v then A.pos(v) else nil, vel = 85, radio = 2, dura = lejos / 85 + 0.05, color = SEDA, tam = 0.45 + 0.1 * e, rastro = true,
					alPegar = function(w) task.spawn(coser, A, u, w, n) end })
			end },
		{ nombre = "Nido de hojas", texto = "Dobla hojas en círculo y las cose en un nido 5 / 6 s. Nadie entra, nadie sale y tapa los tiros. Adentro: las enemigas andan lentas y las tuyas se curan 7 / 9 por segundo. Cerrarlo pega 22 / 32.",
			espera = 20, carga = 0.7, pose = "jalon", rango = 11,
			aviso = function(A, u, n)
				local r = ({ 12, 12, 15 })[n]
				local pos = A.frente(u, 5)
				u.mem.siembra = pos
				sacarLarva(A, u)
				A.fxPropio(u, "brotes", { pos = pos, radio = r, dura = 0.75 })
				A.fx("aviso", { pos = pos, radio = r, dura = 0.7, color = Color3.fromRGB(190, 215, 90) })
				A.sonido("cavar", u, 1.3)
			end,
			usar = function(A, u, n)
				local r, dura = ({ 12, 12, 15 })[n], ({ 5, 5, 6 })[n]
				local pos, alto, mem = u.mem.siembra or A.frente(u, 5), r * 1.05, u.mem
				if mem.nido then for _, p in mem.nido.muros do p:Destroy() end end
				local nido = { pos = pos, radio = r, hasta = os.clock() + dura, muros = {} }
				mem.nido = nido
				A.fxPropio(u, "nido", { modelo = u.modelo, pos = pos, radio = r, alto = alto, dura = dura })
				A.sonido("poner", pos, 0.7)
				A.fx("polvo", { pos = pos, n = 14, fuerza = 18, color = HOJAS[2] })
				for _, v in A.enemigos(u, pos, r + 1) do
					A.jalar(v, pos, 0.24, r * 0.45)
					A.danar(u, v, ({ 0, 22, 32 })[n], "ENVUELTA", { empuje = 0 })
					A.estado(v, "enredada", 0.6, nil, u)
				end
				-- las suyas que quedaron en la orilla también entran
				for _, v in A.aliadas(u, pos, r + 1, true) do A.jalar(v, pos, 0.24, r * 0.6) end
				task.wait(0.26)
				if mem.nido ~= nido then return end
				local ancho = 2 * r * math.tan(math.pi / PANELES) + 0.8
				for i = 1, PANELES do
					local cf = CFrame.new(pos) * CFrame.Angles(0, i / PANELES * math.pi * 2, 0) * CFrame.new(0, 0, -r) * CFrame.Angles(math.rad(INCLINA), 0, 0) * CFrame.new(0, alto / 2, 0)
					table.insert(nido.muros, A.bloque({ cf = cf, tam = Vector3.new(ancho, alto, 1), alfa = 1, dura = dura - 0.3 }))
				end
				while os.clock() < nido.hasta - 0.3 and mem.nido == nido do
					for _, v in A.enemigos(u, pos, r) do A.estado(v, "lenta", 0.8, 0.3, u) end
					for _, v in A.aliadas(u, pos, r, true) do A.estado(v, "regenera", 0.8, ({ 0, 7, 9 })[n], u) end
					task.wait(0.4)
				end
			end },
	},
	fx = {
		-- las hojas salen acostadas alrededor: todavía puedes salirte
		brotes = function(C, p)
			local ancho = 2 * p.radio * math.tan(math.pi / PANELES)
			for i = 1, PANELES do
				local h = hacerHoja(C, i, ancho, p.radio * 1.05)
				local bisagra = CFrame.new(p.pos) * CFrame.Angles(0, i / PANELES * math.pi * 2, 0) * CFrame.new(0, 0, -p.radio)
				C.cuadros(p.dura, function(k)
					local s = math.min(1, k * 1.6)
					ponerHoja(h, bisagra * CFrame.new(0, -0.6 + 0.9 * s, 0), -88 + math.sin(k * 14 + i) * 4 + k * 12, 0)
				end, function() for _, x in h do x.p:Destroy() end end)
			end
		end,
		-- se levantan de golpe, quedan cosidas y al final se abren
		nido = function(C, p)
			local lista, puntadas = {}, {}
			local yo = { fin = false }
			if nidos[p.modelo] then nidos[p.modelo].fin = true end
			nidos[p.modelo] = yo
			local paso = math.pi * 2 / PANELES
			local ancho = 2 * p.radio * math.tan(math.pi / PANELES)
			for i = 1, PANELES do
				local a = i * paso
				table.insert(lista, { h = hacerHoja(C, i, ancho, p.alto), b = CFrame.new(p.pos) * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -p.radio) })
				for k = 1, 3 do
					local y = p.alto * (0.14 + k * 0.2)
					local r = p.radio - math.tan(math.rad(INCLINA)) * y + 0.5
					local cf = CFrame.new(p.pos) * CFrame.Angles(0, a + paso / 2, 0) * CFrame.new(0, y, -r) * CFrame.Angles(math.rad(INCLINA), 0, math.rad(if k % 2 == 0 then 28 else -28))
					local q = C.pieza({ Size = Vector3.new(0.1, 0.22, 0.5), CFrame = cf, Color = SEDA })
					table.insert(puntadas, { q = q, cf = cf })
					task.delay(0.25 + k * 0.1 + i * 0.02, function() if q.Parent then C.tween(q, 0.15, { Size = Vector3.new(ancho * 0.5, 0.22, 0.95) }, "Back") end end)
				end
			end
			C.cuadros(p.dura, function(k)
				if yo.fin then error("otro nido") end
				local t = k * p.dura
				local falta = p.dura - t
				local g, alfa = INCLINA, 0
				if t < 0.24 then
					local s = t / 0.24
					g = -76 + (INCLINA + 76) * s * s
				elseif t < 0.5 then g = INCLINA + math.sin((t - 0.24) * 24) * 5 * (0.5 - t) / 0.26 end
				if falta < 0.6 then
					local s = 1 - falta / 0.6
					g, alfa = INCLINA - 95 * s * s, s
				end
				local cam = workspace.CurrentCamera.CFrame.Position - p.pos
				cam = Vector3.new(cam.X, 0, cam.Z)
				for _, x in lista do
					-- las hojas que quedan entre la cámara y el nido se ven a medias, para no tapar la pelea
					local fuera = x.b.Position - p.pos
					local tapa = cam.Magnitude > 1 and cam.Unit:Dot(fuera.Unit) > 0.25
					ponerHoja(x.h, x.b, g, math.max(alfa, if tapa then 0.72 else 0))
				end
				for _, x in puntadas do x.q.Transparency = alfa end
			end, function()
				if nidos[p.modelo] == yo then nidos[p.modelo] = nil end
				for _, x in lista do for _, y in x.h do y.p:Destroy() end end
				for _, x in puntadas do x.q:Destroy() end
			end)
			C.sonido("alas", p.pos, 1.2)
		end,
		-- hilo que sale de la boca de la larva hasta la primera cosida, y se revienta
		hebra = function(C, p)
			local s = p.a and p.a:GetAttribute("Escala") or 1
			local q = C.pieza({ Size = Vector3.one * 0.1, Color = SEDA })
			C.cuadros(0.5, function(k)
				local a, b = C.raiz(p.a), C.raiz(p.b)
				if not a or not b then error("ya no") end
				local de = a.CFrame * Vector3.new(0, 0.9 * s, -4.7 * s)
				local d = (b.Position - de).Magnitude
				local g = 0.24 * (1 - k * 0.7)
				q.Size = Vector3.new(g, g, d)
				q.CFrame = CFrame.lookAt((de + b.Position) / 2, b.Position + Vector3.new(0, 0.01, 0))
			end, function() q:Destroy() end)
		end,
		-- vueltas de seda alrededor de la cosida
		madeja = function(C, p)
			local s = p.modelo and p.modelo:GetAttribute("Escala") or 1
			for i = 1, 3 do
				local q = C.pieza({ Size = Vector3.new(1.9, 0.16, 0.16) * s, Color = SEDA })
				C.cuadros(p.dura, function(k)
					local r = C.raiz(p.modelo)
					if not r then error("ya no") end
					local abre = math.min(1, k * 8)
					q.Size = Vector3.new(1.9 * abre + 0.05, 0.16, 0.16) * s
					q.CFrame = r.CFrame * CFrame.new(0, (0.25 + i * 0.12) * s, (i - 2) * 0.75 * s) * CFrame.Angles(0, math.rad(i * 25 - 50), math.rad(i % 2 * 24 - 12))
					q.Transparency = math.max(0, k * 5 - 4)
				end, function() q:Destroy() end)
			end
		end,
	},
}
