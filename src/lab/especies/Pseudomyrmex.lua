-- Hormiga de la acacia cornezuelo: delgada como avispa, de ojos enormes. Su árbol es su casa, su comida y su arma.
local OXIDO, MIEL, TOSTADO, CAFE = 0xB9592A, 0xD98A4A, 0x8E3F1F, 0x5C2A1A
local OSCURO, DORADO, OJO, BRILLO = 0x2A1611, 0xC98A45, 0x17110F, 0x4B4440
local AMARILLO, NARANJA = 0xF2B632, 0xE27A22
local CUERNO, MARFIL, RAMA = Color3.fromRGB(122, 62, 34), Color3.fromRGB(226, 200, 150), Color3.fromRGB(104, 82, 56)
local TRONCO, TRONCO2 = Color3.fromRGB(112, 90, 66), Color3.fromRGB(94, 74, 54)
local HOJA, HOJA2, BELT = Color3.fromRGB(88, 142, 54), Color3.fromRGB(116, 168, 66), Color3.fromRGB(246, 178, 44)
local PASO = 2.4 -- studs entre un par de espinas y el siguiente
local PLANO = Vector3.new(1, 0, 1)
local arboles, bocados = {}, {} -- solo cliente

local function arbolVivo(u)
	local a = u.mem.arbol
	return if a and os.clock() < a.hasta then a else nil
end
local function enTerritorio(A, u, v)
	local a = arbolVivo(u)
	return a ~= nil and ((A.pos(v) - a.pos) * PLANO).Magnitude < a.radio
end

-- una rama espinosa sale del piso de "de" hacia "dir". "ya" evita que dos ramas le peguen a la misma
local function brotar(A, u, de, dir, largo, n, ya)
	local pares = math.floor(largo / PASO)
	local mem = u.mem
	mem.espinadas = mem.espinadas or {}
	A.fxPropio(u, "rama", { de = de, dir = dir, pares = pares, dura = 4, tam = 0.85 + 0.15 * n })
	for i = 1, pares do
		local p = A.suelo(de + dir * PASO * i - Vector3.new(0, 23, 0))
		if i % 2 == 1 then A.sonido("romper", p, 1.5 + i * 0.05) end
		for _, v in A.enemigos(u, p, 2.7) do
			if ya[v] then continue end
			ya[v] = true
			mem.espinadas[v] = os.clock() + 4
			A.danar(u, v, ({ 20, 28, 38 })[n], "ESPINA", { empuje = 0 })
			A.estado(v, "sangrado", 3, 3 + n, u)
			A.empujar(v, p - dir * 2, 12, 20)
		end
		task.wait(0.045)
	end
	-- las espinas se quedan: cruzarlas cuesta
	local hasta, fin = os.clock() + 3.6 - pares * 0.045, de + dir * largo
	while os.clock() < hasta and u.mem == mem do
		for _, v in A.enemigos(u, (de + fin) / 2, largo / 2 + 3) do
			local d = (A.pos(v) - de) * PLANO
			local t = math.clamp(d:Dot(dir), 0, largo)
			if (d - dir * t).Magnitude < 1.6 + A.radio(v) * 0.7 then
				mem.espinadas[v] = os.clock() + 2
				A.estado(v, "lenta", 0.7, 0.45, u)
				A.estado(v, "sangrado", 1, 3 + n, u)
			end
		end
		task.wait(0.3)
	end
end

-- tamaño y lugar de un palito entre dos puntos
local function palo(a, b, g)
	return Vector3.new(g, g, (b - a).Magnitude + g * 0.4), CFrame.lookAt((a + b) / 2, b, if math.abs((b - a).Unit.Y) > 0.99 then Vector3.zAxis else Vector3.yAxis)
end
-- par de cuernos de toro, unidos de abajo: agrega { tamaño, cf, color } a la lista
local function cuernos(lista, cf, s, orden)
	for _, x in { -1, 1 } do
		local a, b, c = cf * Vector3.zero, cf * Vector3.new(x * 0.75 * s, 0.75 * s, 0), cf * Vector3.new(x * 0.95 * s, 2.1 * s, 0)
		local t1, c1 = palo(a, b, 0.46 * s)
		local t2, c2 = palo(b, c, 0.26 * s)
		table.insert(lista, { t1, c1, CUERNO, orden })
		table.insert(lista, { t2, c2, MARFIL, orden })
	end
end
-- crece desde "base", se queda y al final se encoge. orden (0 a 1) = cuándo le toca salir
local function crecer(C, lista, base, dura, sale, vivo, alFinal)
	for _, x in lista do x.p = C.pieza({ Size = Vector3.one * 0.05, Color = x[3], CFrame = CFrame.new(base - Vector3.new(0, 5, 0)) }) end
	local quieta = false
	C.cuadros(dura, function(k)
		if vivo and not vivo() then error("otro") end
		local t = k * dura
		local seca = math.clamp((dura - t) / 0.5, 0, 1)
		if quieta and seca >= 1 then return end
		quieta = t > sale + 0.25
		for _, x in lista do
			local s = math.clamp((t - x[4] * sale) / 0.18, 0, 1)
			s = (if s < 1 then s * (1.5 - 0.5 * s) * (1 + 0.35 * math.sin(s * math.pi)) else 1) * seca
			local raiz = x[5] or base
			x.p.Size = x[1] * math.max(0.02, s)
			x.p.CFrame = CFrame.new(raiz:Lerp(x[2].Position, s)) * x[2].Rotation
			x.p.Transparency = if s <= 0.02 then 1 else 0
		end
	end, function()
		for _, x in lista do x.p:Destroy() end
		if alFinal then alFinal() end
	end)
end

return {
	nombre = "Hormiga del cornezuelo", cientifico = "Pseudomyrmex ferruginea", rol = "Control",
	lema = "Planta su acacia y nadie se la toca.",
	real = "Vive en México y Centroamérica, dentro de las espinas huecas de la acacia cornezuelo. El árbol le da néctar y unos bocados amarillos llamados cuerpos de Belt. A cambio, ella pica a todo animal que se acerque y corta las plantas que crecen alrededor.",
	stats = { vida = 0.8, dano = 0.85, velocidad = 1.22, espera = 0.85, escala = 0.96 },
	salto = 1.15,
	crece = { Gaster = { 1, 1.02, 1.05, 1.08 }, Cabeza = { 1, 1, 1.03, 1.05 } },
	articulaciones = {
		Cabeza = { 0, 1.75, -1.55 }, Gaster = { 0, 1.55, 2.35 }, Cola = { 0, 1.55, 3.6 },
		MandibulaD = { 0.22, 1.6, -3.1 }, AntenaD = { 0.2, 1.95, -2.95 }, Belt = { 0, 1.55, -3.5 },
	},
	padres = { Belt = "Cabeza" }, ocultos = { "Belt" },
	modelo = {
		-- tórax largo y angosto, aplanado por arriba
		{ "Torax", "caja", 0.7, 0.6, 0.9, 0, 1.68, -0.85, OXIDO },
		{ "Torax", "caja", 0.54, 0.16, 0.8, 0, 2.0, -0.85, MIEL },
		{ "Torax", "caja", 0.36, 0.36, 0.44, 0, 1.7, -1.42, TOSTADO },
		{ "Torax", "caja", 0.5, 0.48, 0.56, 0, 1.64, -0.2, TOSTADO },
		{ "Torax", "caja", 0.6, 0.56, 0.84, 0, 1.68, 0.42, OXIDO },
		{ "Torax", "caja", 0.44, 0.16, 0.7, 0, 1.98, 0.4, MIEL },
		-- cintura de avispa: dos nudos separados
		{ "Torax", "caja", 0.2, 0.22, 0.56, 0, 1.45, 1.05, TOSTADO },
		{ "Torax", "caja", 0.36, 0.42, 0.42, 0, 1.6, 1.36, OXIDO },
		{ "Torax", "caja", 0.18, 0.2, 0.3, 0, 1.46, 1.7, CAFE },
		{ "Torax", "caja", 0.46, 0.44, 0.4, 0, 1.56, 1.98, OXIDO },
		{ "Torax", "caja", 0.22, 0.22, 0.3, 0, 1.52, 2.26, CAFE },
		-- cabeza alargada con ojos enormes a los lados y tres ojitos arriba
		{ "Cabeza", "caja", 0.92, 0.7, 1.36, 0, 1.78, -2.3, OXIDO },
		{ "Cabeza", "caja", 0.72, 0.2, 1.1, 0, 2.14, -2.26, MIEL },
		{ "Cabeza", "caja", 0.74, 0.54, 0.34, 0, 1.68, -3.0, MIEL },
		{ "Cabeza", "caja", 0.3, 0.54, 0.96, 0.46, 1.92, -2.32, OJO, esp = true },
		{ "Cabeza", "caja", 0.08, 0.16, 0.3, 0.6, 2.04, -2.52, BRILLO, esp = true },
		{ "Cabeza", "caja", 0.12, 0.08, 0.12, 0.14, 2.27, -1.86, OSCURO, esp = true },
		{ "Cabeza", "caja", 0.12, 0.08, 0.12, 0, 2.27, -2.04, OSCURO },
		-- mandíbulas cortas y antenas cortas
		{ "MandibulaD", "linea", 0.24, 1.6, -3.12, 0.32, 1.56, -3.42, 0.2, TOSTADO, esp = true },
		{ "MandibulaD", "linea", 0.32, 1.56, -3.42, 0.08, 1.54, -3.62, 0.16, OSCURO, esp = true },
		{ "AntenaD", "linea", 0.2, 1.95, -2.98, 0.66, 2.36, -3.36, 0.12, MIEL, esp = true },
		{ "AntenaD", "linea", 0.66, 2.36, -3.36, 0.86, 1.96, -4.3, 0.12, TOSTADO, esp = true },
		-- abdomen largo que termina en punta, con anillos y aguijón
		{ "Gaster", "caja", 0.7, 0.62, 0.5, 0, 1.56, 2.6, CAFE },
		{ "Gaster", "caja", 0.94, 0.84, 0.76, 0, 1.6, 3.12, CAFE },
		{ "Gaster", "caja", 0.98, 0.88, 0.14, 0, 1.6, 2.82, DORADO },
		{ "Gaster", "caja", 0.97, 0.87, 0.12, 0, 1.6, 3.42, DORADO },
		{ "Cola", "caja", 0.86, 0.76, 0.6, 0, 1.58, 3.78, CAFE },
		{ "Cola", "caja", 0.89, 0.79, 0.12, 0, 1.58, 4.02, DORADO },
		{ "Cola", "caja", 0.64, 0.56, 0.46, 0, 1.55, 4.3, OSCURO },
		{ "Cola", "caja", 0.38, 0.34, 0.36, 0, 1.5, 4.68, CAFE },
		{ "Cola", "linea", 0, 1.48, 4.8, 0, 1.34, 5.4, 0.12, DORADO },
		-- patas finas y pegadas, de corredora
		{ "PataD1", "linea", 0.3, 1.5, -1.0, 1.15, 1.95, -1.75, 0.22, OXIDO, esp = true },
		{ "PataD1", "linea", 1.15, 1.95, -1.75, 1.85, 0.1, -2.6, 0.14, MIEL, esp = true },
		{ "PataD2", "linea", 0.3, 1.5, -0.1, 1.3, 2.0, 0.0, 0.22, OXIDO, esp = true },
		{ "PataD2", "linea", 1.3, 2.0, 0.0, 2.15, 0.1, 0.2, 0.14, MIEL, esp = true },
		{ "PataD3", "linea", 0.3, 1.5, 0.6, 1.25, 2.1, 1.5, 0.22, OXIDO, esp = true },
		{ "PataD3", "linea", 1.25, 2.1, 1.5, 2.05, 0.1, 2.7, 0.14, MIEL, esp = true },
		-- cuerpo de Belt que lleva en la boca cuando come
		{ "Belt", "caja", 0.46, 0.42, 0.6, 0, 1.52, -3.86, AMARILLO },
		{ "Belt", "caja", 0.3, 0.28, 0.24, 0, 1.54, -4.24, NARANJA },
	},
	pasiva = { nombre = "Aguijón de guardiana", texto = "Si la enemiga pisó tus espinas o está en el terreno de tu acacia, tu mordida también la pica: veneno 3 s." },
	alMorder = function(A, u, v)
		local e = u.mem.espinadas
		if not ((e and e[v] and os.clock() < e[v]) or enTerritorio(A, u, v)) then return end
		A.estado(v, "veneno", 3, 3 + u.forma * 1.5, u)
		A.pose(u, "piquete")
		A.sonido("aguijon", u, 1.5)
	end,
	poses = {
		-- clava el aguijón en la tierra y de ahí sale la rama
		clavar = { { 0 }, { 0.2, Cuerpo = { 0, 1.3, 0.3, 34, 0, 0 }, Cabeza = { -14, 0, 0 }, Gaster = { 30, 0, 0 }, Patas1 = { 40, 0, 0 }, Antenas = { 20, 0, 0 } },
			{ 0.3, Cuerpo = { 0, 1.5, 0.2, 38, 0, 0 }, Cabeza = { -14, 0, 0 }, Gaster = { 45, 0, 0 }, Cola = { 25, 0, 0 }, Patas1 = { 45, 0, 0 } },
			{ 0.4, Cuerpo = { 0, 0.2, -0.5, 14, 0, 0 }, Cabeza = { 6, 0, 0 }, Gaster = { 70, 0, 0 }, Cola = { 45, 0, 0 }, Mandibulas = 30 },
			{ 0.58, Cuerpo = { 0, 0.2, -0.5, 14, 0, 0 }, Gaster = { 70, 0, 0 }, Cola = { 45, 0, 0 }, Mandibulas = 30 }, { 0.85 } },
		-- escarba con la cabeza y las patas de adelante, y brinca hacia atrás cuando brota el árbol
		sembrar = { { 0 }, { 0.14, Cuerpo = { 0, -0.4, -0.5, -20, 0, 0 }, Cabeza = { -20, 14, 0 }, PataD1 = { 35, 0, 0 } },
			{ 0.28, Cuerpo = { 0, -0.4, -0.5, -20, 0, 0 }, Cabeza = { -20, -14, 0 }, PataI1 = { 35, 0, 0 } },
			{ 0.42, Cuerpo = { 0, -0.5, -0.6, -22, 0, 0 }, Cabeza = { -24, 10, 0 }, PataD1 = { 35, 0, 0 }, Gaster = { -20, 0, 0 } },
			{ 0.6, Cuerpo = { 0, 0.9, 0.9, 30, 0, 0 }, Cabeza = { 14, 0, 0 }, Patas1 = { 40, 0, 0 }, Mandibulas = 40, Gaster = { 10, 0, 0 } }, { 1.05 } },
		-- piquete rápido de avispa
		piquete = { { 0 }, { 0.1, Cuerpo = { 0, 0.7, 0, 18, 0, 0 }, Gaster = { 75, 0, 0 }, Cola = { 40, 0, 0 } }, { 0.18, Cuerpo = { 0, 0.7, -0.6, 20, 0, 0 }, Gaster = { 100, 0, 0 }, Cola = { 55, 0, 0 } }, { 0.4 } },
	},
	habilidades = {
		{ nombre = "Rama de cuernos", texto = "Clava el aguijón y brota una hilera de espinas: 20 / 28 / 38 y sangrado. Se queda 3.5 s y frena a quien la cruce. Con tu acacia plantada, brota otra desde el árbol.",
			espera = 8, carga = 0.4, pose = "clavar", rango = 14,
			aviso = function(A, u, n)
				local m = A.mira(u)
				A.fx("linea", { de = A.pies(u) + m * 3 + Vector3.new(0, 0.15, 0), a = A.pies(u) + m * (3 + ({ 14, 17, 22 })[n]) + Vector3.new(0, 0.15, 0), color = Color3.fromRGB(150, 110, 70), grosor = 1, dura = 0.45, neon = false })
				A.sonido("cavar", u, 1.7)
			end,
			usar = function(A, u, n)
				local largo, m, ya = ({ 14, 17, 22 })[n], A.mira(u), {}
				local arbol = arbolVivo(u)
				A.sonido("aguijon", u, 0.9)
				if arbol then
					-- la segunda rama busca a la misma enemiga desde el árbol
					local v = A.objetivo(u, 30, 120)
					local d = ((if v then A.pos(v) else A.pos(u) + m * largo) - arbol.pos) * PLANO
					if d.Magnitude > 2 and d.Magnitude < 34 then task.spawn(brotar, A, u, arbol.pos + d.Unit, d.Unit, largo * 0.8, n, ya) end
				end
				task.spawn(brotar, A, u, A.pies(u) + m * (1.5 + 1.2 * A.escala(u)), m, largo, n, ya)
			end },
		{ nombre = "Acacia cornezuelo", texto = "Siembra tu árbol por 12 s: al brotar pega 24 / 34. En su terreno corres 25 % más y pegas 20 % más. Deja caer bocados amarillos: el que lo pise de tu equipo se cura 14 / 18.",
			espera = 22, carga = 0.6, pose = "sembrar", rango = 12,
			aviso = function(A, u)
				u.mem.semilla = A.frente(u, 4 + 2.6 * A.escala(u))
				A.fx("aviso", { pos = u.mem.semilla, radio = 6, dura = 0.6, color = Color3.fromRGB(230, 170, 60) })
				A.fx("polvo", { pos = u.mem.semilla, n = 8 })
				A.sonido("cavar", u, 1.1)
			end,
			usar = function(A, u, n)
				local mem, pos = u.mem, u.mem.semilla or A.frente(u, 8)
				local viejo = mem.arbol
				if viejo then
					viejo.zona.fin()
					viejo.tronco:Destroy()
				end
				local dura, cura = 12, ({ 0, 14, 18 })[n]
				local arbol = { pos = pos, radio = ({ 0, 14, 17 })[n], hasta = os.clock() + dura }
				mem.arbol = arbol
				A.fxPropio(u, "acacia", { modelo = u.modelo, pos = pos, dura = dura, tam = 0.9 + 0.1 * n })
				A.fx("temblor", { fuerza = 0.8, pos = pos })
				A.fx("polvo", { pos = pos, n = 14, fuerza = 20 })
				A.sonido("desplome", pos, 1.7)
				for _, v in A.enemigos(u, pos, 6) do
					A.danar(u, v, ({ 0, 24, 34 })[n], "ACACIA", { empuje = 0 })
					A.empujar(v, pos, 34, 20)
				end
				arbol.tronco = A.bloque({ cf = CFrame.new(pos + Vector3.new(0, 5, 0)), tam = Vector3.new(1.8, 10, 1.8), alfa = 1, dura = dura })
				arbol.zona = A.charco(u, { pos = pos, radio = arbol.radio, dura = dura, cada = 0.4, tipo = "anillo", color = Color3.fromRGB(176, 128, 74), alfa = 0.15,
					aliada = function(v)
						if v ~= u or u.mem.arbol ~= arbol then return end
						A.estado(u, "rapida", 0.7, 0.25, u)
						A.estado(u, "furia", 0.7, 0.2, u)
					end })
				local caidos, sig, num = {}, os.clock() + 1, 0
				while os.clock() < arbol.hasta and mem.arbol == arbol and u.mem == mem and A.viva(u) do
					if os.clock() > sig and os.clock() < arbol.hasta - 1.5 then
						sig += 2.1
						num += 1
						local a, r = A.azar:NextNumber(0, math.pi * 2), A.azar:NextNumber(4, 8)
						local b = { pos = pos + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r), id = u.modelo.Name .. tostring(u.serie) .. "_" .. num .. "_" .. math.floor(arbol.hasta * 10), desde = os.clock() + 0.5 }
						table.insert(caidos, b)
						A.fxPropio(u, "bocado", { id = b.id, modelo = u.modelo, de = pos + Vector3.new(math.cos(a) * 3, 9, math.sin(a) * 3), a = b.pos, dura = arbol.hasta - os.clock() })
					end
					for i = #caidos, 1, -1 do
						local b = caidos[i]
						-- come la más herida de las que lo estén pisando; con la vida llena se queda ahí
						local quien
						for _, v in A.aliadas(u, b.pos, 2.4, true) do
							if os.clock() > b.desde and v.hum.Health < v.hum.MaxHealth - 1 and (not quien or v.hum.Health / v.hum.MaxHealth < quien.hum.Health / quien.hum.MaxHealth) then quien = v end
						end
						if quien then
							table.remove(caidos, i)
							A.fxPropio(u, "comido", { id = b.id })
							A.curar(u, quien, cura, "BELT")
							A.sonido("adn", quien, 1.3)
							if quien == u then
								A.mostrar(u, "Belt", true)
								task.delay(0.8, function() if u.mem == mem and u.modelo.Parent then A.mostrar(u, "Belt", false) end end)
							end
						end
					end
					task.wait(0.12)
				end
			end },
	},
	fx = {
		-- rama tirada en el piso que va sacando pares de cuernos
		rama = function(C, p)
			local base = CFrame.lookAt(p.de, p.de + p.dir)
			local lista = {}
			for i = 1, p.pares do
				local o, z = (i - 1) / p.pares, -i * PASO
				local zig = if i % 2 == 0 then 0.35 else -0.35
				local aqui = base * CFrame.new(zig, 0, z)
				local t, c = palo((base * CFrame.new(-zig, 0.2, z + PASO)).Position, (base * CFrame.new(zig, 0.2, z)).Position, 0.42 * p.tam)
				table.insert(lista, { t, c, RAMA, o, aqui.Position })
				local n0 = #lista
				cuernos(lista, aqui * CFrame.Angles(math.rad(-12), math.rad(C.azar:NextNumber(-35, 35)), 0), p.tam * C.azar:NextNumber(0.95, 1.25), o)
				if i % 2 == 0 then table.insert(lista, { Vector3.new(1.5, 0.12, 0.6), aqui * CFrame.new(-zig * 3, 0.5, 0.8) * CFrame.Angles(0, zig, zig), HOJA2, o }) end
				for k = n0 + 1, #lista do lista[k][5] = aqui.Position end
			end
			crecer(C, lista, p.de, p.dura, p.pares * 0.045)
		end,
		acacia = function(C, p)
			local yo = {}
			arboles[p.modelo] = yo
			for id, b in table.clone(bocados) do if b.modelo == p.modelo then bocados[id] = nil end end
			local s, lista = p.tam, {}
			local pie = CFrame.new(p.pos) * CFrame.Angles(0, C.azar:NextNumber(0, 6.28), 0)
			local codos = { Vector3.new(0, -0.2, 0), Vector3.new(0.35, 3.6, 0.2) * s, Vector3.new(-0.25, 7, -0.2) * s, Vector3.new(0.1, 10.4, 0.1) * s }
			for i = 1, 3 do
				local t, c = palo(pie * codos[i], pie * codos[i + 1], (1.75 - i * 0.35) * s)
				table.insert(lista, { t, c, if i == 2 then TRONCO2 else TRONCO, (i - 1) * 0.2 })
			end
			for i = 1, 8 do
				local y = (3.4 + i * 0.85) * s
				local cf = pie * CFrame.new(0, y, 0) * CFrame.Angles(0, i * 2.4, 0) * CFrame.Angles(math.rad(22), 0, 0)
				local largo, o = (4.6 - i * 0.22) * s, 0.3 + i * 0.06
				local t, c = palo(cf.Position, cf * Vector3.new(0, 0, -largo), 0.34 * s)
				table.insert(lista, { t, c, RAMA, o })
				cuernos(lista, cf * CFrame.new(0, 0.1, -largo * 0.45), 0.62 * s, o + 0.05)
				-- hojas de pluma: hileras de foliolos a los lados, con su bocado amarillo en la punta
				for k = 1, 2 do
					local h = cf * CFrame.new(0, 0.1, -largo * (0.5 + k * 0.25)) * CFrame.Angles(math.rad(-26), 0, math.rad(if k == 1 then 7 else -7))
					table.insert(lista, { Vector3.new(3.4 - k * 0.6, 0.16, 0.85) * s, h, if k == 1 then HOJA else HOJA2, o + 0.1 })
					if k == 2 then
						for _, x in { -1, 1 } do table.insert(lista, { Vector3.new(0.32, 0.26, 0.4) * s, h * CFrame.new(x * 1.25 * s, 0, 0), BELT, o + 0.15 }) end
					end
				end
			end
			table.insert(lista, { Vector3.new(3, 0.18, 1) * s, pie * CFrame.new(0, 10.6 * s, 0), HOJA2, 0.8 })
			table.insert(lista, { Vector3.new(1, 0.18, 2.8) * s, pie * CFrame.new(0.1, 10.8 * s, 0), HOJA, 0.85 })
			crecer(C, lista, p.pos, p.dura, 0.35, function() return arboles[p.modelo] == yo end, function()
				if arboles[p.modelo] == yo then arboles[p.modelo] = nil end
			end)
		end,
		bocado = function(C, p)
			local q = C.pieza({ Size = Vector3.new(0.9, 0.8, 1.2), Color = BELT, Position = p.de }, p.dura)
			local r = C.pieza({ Size = Vector3.new(0.6, 0.55, 0.5), Color = Color3.fromRGB(226, 122, 34), Position = p.de }, p.dura)
			local yo = { q, r }
			yo.modelo = p.modelo
			bocados[p.id] = yo
			C.cuadros(p.dura, function(k)
				if bocados[p.id] ~= yo then error("ya no") end
				local t = k * p.dura
				local c = math.min(1, t / 0.5)
				local y = if c < 1 then p.de.Y + (p.a.Y + 0.5 - p.de.Y) * c * c else p.a.Y + 0.5 + math.abs(math.sin((t - 0.5) * 7)) * math.max(0, 1 - (t - 0.5) * 1.4)
				local cf = CFrame.new(p.de.X + (p.a.X - p.de.X) * c, y, p.de.Z + (p.a.Z - p.de.Z) * c) * CFrame.Angles((1 - c) * 5, 0.7, 0)
				q.CFrame, r.CFrame = cf, cf * CFrame.new(0, 0, -0.7)
			end, function()
				bocados[p.id] = nil
				q:Destroy()
				r:Destroy()
			end)
		end,
		comido = function(C, p)
			local b = bocados[p.id]
			if not b then return end
			bocados[p.id] = nil
			C.efectos.estallido({ pos = b[1].Position, color = BELT, n = 6, tam = 0.35, fuerza = 10, dura = 0.4 })
		end,
	},
}
