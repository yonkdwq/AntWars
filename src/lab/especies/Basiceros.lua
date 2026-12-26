-- Hormiga de lodo: junta tierra, se vuelve suelo, y si la molestan deja un cadáver de mentira.
local BARRO, TIERRA, CLARO, HONDO = 0x6E5439, 0x54402C, 0x92764F, 0x3A2B1E
local HOJA, MUSGO, PELO = 0x8A5F2B, 0x5C5F38, 0xB59A6E
local TOPE = 5 -- costras que aguanta encima
local LODO, LODO2 = Color3.fromRGB(110, 84, 57), Color3.fromRGB(70, 53, 37)

local function costras(A, u, n)
	u.mem.costra = math.clamp(n, 0, TOPE)
	A.recurso(u, "Costra de lodo", u.mem.costra, TOPE, Color3.fromRGB(170, 130, 85))
end
local function bultos(A, u, si)
	for _, g in { "Lodo", "LodoCabeza", "LodoGaster" } do A.mostrar(u, g, si) end
end
local function salpicar(A, u, n, fuerza)
	A.fx("estallido", { pos = A.pos(u), n = n, color = { LODO, LODO2 }, fuerza = fuerza or 16, tam = 0.45 * A.escala(u), dura = 0.6 })
end
-- se tapa: invisible, lenta y pegada al piso. La siguiente mordida es la emboscada
local function tapar(A, u, segs, freno)
	bultos(A, u, true)
	u.mem.bajo = true
	A.estado(u, "invisible", segs, 1, u)
	A.estado(u, "lenta", segs, freno, u)
	A.pose(u, "enterrada")
end
local function destapar(A, u)
	if not u.mem.bajo then return end
	u.mem.bajo = nil
	A.quitar(u, "invisible")
	A.quitar(u, "lenta")
	bultos(A, u, false)
	A.pose(u, nil)
	salpicar(A, u, 12)
end
-- el cadáver falso era puro lodo: quien lo toque se queda pegada
local function reventar(A, r, atacante)
	r.mem.falsa = nil
	local n, pos = math.max(1, r.forma - 1), A.pos(r)
	for _, g in { "Torax", "Cabeza", "Gaster", "Cola", "Mandibula", "Antena", "Pata" } do A.mostrar(r, g, false) end
	A.fx("estallido", { pos = pos, n = 34, color = { LODO, LODO2, Color3.fromRGB(146, 118, 79) }, fuerza = 30, tam = 0.6 * A.escala(r), dura = 0.8 })
	A.fx("anillo", { pos = A.pies(r), radio = 8 + n, color = LODO, neon = false, alto = 1.6 })
	A.sonido("desplome", r, 1.5)
	A.texto(r, "¡ERA PURO LODO!", Color3.fromRGB(225, 185, 125))
	local lista = A.enemigos(r, pos, 8 + n)
	if A.viva(atacante) and not table.find(lista, atacante) then table.insert(lista, atacante) end
	for _, v in lista do
		-- va como "tic" para que el estallido no descubra a la verdadera
		A.danar(r, v, ({ 20, 28, 38 })[n], "LODO", { tic = true })
		A.estado(v, "enredada", 1.1, 1, r)
		A.estado(v, "lenta", 3, 0.35, r)
	end
end

return {
	nombre = "Hormiga de lodo", cientifico = "Basiceros singularis", rol = "Asesina",
	lema = "No la viste. La pisaste.",
	real = "Vive entre la hojarasca de las selvas de América tropical. Tiene dos capas de pelos que raspan y sujetan tierra hasta que parece parte del suelo. Es de las hormigas más lentas que se conocen, y si la molestan se queda inmóvil un buen rato.",
	stats = { vida = 0.95, dano = 1.1, velocidad = 0.72, espera = 1.15 },
	salto = 0.7,
	articulaciones = {
		Cabeza = { 0, 1.3, -1.2 }, Gaster = { 0, 1.2, 1.75 }, Cola = { 0, 1.25, 3.0 },
		MandibulaD = { 0.3, 1.1, -2.75 }, AntenaD = { 0.36, 1.5, -2.45 },
	},
	padres = { LodoCabeza = "Cabeza", LodoGaster = "Gaster" },
	ocultos = { "Lodo", "LodoCabeza", "LodoGaster" },
	modelo = {
		-- tórax angosto, bajito y lleno de terrones chuecos
		{ "Torax", "caja", 0.86, 0.7, 1.9, 0, 1.25, 0, BARRO },
		{ "Torax", "caja", 1.06, 0.62, 0.72, 0, 1.4, -0.62, TIERRA, rx = -6, rz = 4 },
		{ "Torax", "caja", 0.7, 0.3, 0.66, 0.08, 1.7, -0.08, BARRO, ry = 14, rz = -6 },
		{ "Torax", "caja", 0.78, 0.5, 0.6, 0, 1.42, 0.66, TIERRA, rx = 12, rz = -5 },
		{ "Torax", "caja", 0.36, 0.22, 0.4, -0.26, 1.76, -0.62, CLARO, ry = 25 },
		{ "Torax", "caja", 0.3, 0.2, 0.34, 0.3, 1.72, 0.62, CLARO, ry = -30, rz = 12 },
		{ "Torax", "caja", 0.34, 0.4, 0.5, 0.5, 1.26, -0.2, CLARO, ry = 16, rz = -18 },
		{ "Torax", "caja", 0.32, 0.36, 0.44, -0.48, 1.24, 0.3, HONDO, ry = -20, rz = 14 },
		{ "Torax", "caja", 0.42, 0.42, 0.4, 0, 1.3, -1.15, HONDO },
		-- cintura larga de dos nudos
		{ "Torax", "caja", 0.28, 0.28, 0.62, 0, 1.12, 1.15, HONDO },
		{ "Torax", "caja", 0.5, 0.52, 0.34, 0, 1.24, 1.34, BARRO, rz = 6 },
		{ "Torax", "caja", 0.62, 0.46, 0.3, 0, 1.2, 1.7, TIERRA, rz = -5 },
		-- cabeza larga de cuña: ancha atrás, angosta en la boca
		{ "Cabeza", "caja", 1.46, 0.74, 0.76, 0, 1.38, -1.62, TIERRA },
		{ "Cabeza", "caja", 1.06, 0.64, 0.6, 0, 1.32, -2.16, BARRO, rx = 4 },
		{ "Cabeza", "caja", 0.8, 0.5, 0.42, 0, 1.22, -2.58, TIERRA, rx = 8 },
		{ "Cabeza", "caja", 0.5, 0.36, 0.44, 0.52, 1.52, -1.34, BARRO, esp = true, ry = 18 },
		{ "Cabeza", "caja", 0.3, 0.3, 0.42, -0.72, 1.24, -1.7, CLARO, ry = 14, rz = 20 },
		{ "Cabeza", "caja", 0.6, 0.18, 0.54, -0.14, 1.8, -1.6, CLARO, ry = 20, rz = 5 },
		{ "Cabeza", "caja", 0.34, 0.16, 0.36, 0.26, 1.7, -2.12, MUSGO, ry = -24 },
		{ "Cabeza", "caja", 0.12, 0.18, 0.18, 0.54, 1.44, -2.2, 0x120D0A, esp = true },
		{ "MandibulaD", "linea", 0.3, 1.1, -2.75, 0.4, 1.06, -3.02, 0.26, HONDO, esp = true },
		{ "MandibulaD", "linea", 0.4, 1.06, -3.02, 0.08, 1.05, -3.38, 0.2, HONDO, esp = true },
		-- antenas gruesas en forma de mazo
		{ "AntenaD", "linea", 0.36, 1.5, -2.45, 1.0, 1.86, -2.3, 0.18, TIERRA, esp = true },
		{ "AntenaD", "linea", 1.0, 1.86, -2.3, 1.2, 1.5, -3.1, 0.14, BARRO, esp = true },
		{ "AntenaD", "linea", 1.18, 1.52, -2.95, 1.22, 1.4, -3.3, 0.22, CLARO, esp = true },
		-- abdomen de costal, con el primer anillo enorme
		{ "Gaster", "caja", 1.0, 0.76, 0.4, 0, 1.24, 2.0, TIERRA },
		{ "Gaster", "caja", 1.42, 1.02, 1.0, 0, 1.32, 2.58, BARRO, rz = 3 },
		{ "Gaster", "caja", 0.9, 0.22, 0.62, 0.2, 1.88, 2.5, TIERRA, ry = 16, rz = -4 },
		{ "Gaster", "caja", 0.46, 0.24, 0.4, -0.42, 1.84, 2.78, CLARO, ry = -20 },
		{ "Gaster", "caja", 0.4, 0.5, 0.56, 0.68, 1.2, 2.72, CLARO, ry = 12, rz = -16 },
		{ "Gaster", "caja", 0.36, 0.42, 0.5, -0.7, 1.4, 2.34, MUSGO, ry = -18, rz = 12 },
		{ "Gaster", "caja", 0.7, 0.07, 1.1, 0.34, 2.06, 2.74, HOJA, rx = 8, ry = 38, rz = -14 },
		{ "Cola", "caja", 1.12, 0.82, 0.5, 0, 1.28, 3.24, TIERRA, rz = -4 },
		{ "Cola", "caja", 0.7, 0.52, 0.36, 0, 1.22, 3.62, BARRO },
		{ "Cola", "caja", 0.3, 0.24, 0.22, 0, 1.16, 3.86, HONDO },
		-- pelos de mazo que asoman entre el lodo
		{ "Torax", "linea", 0.3, 1.7, -0.7, 0.46, 2.08, -0.78, 0.09, PELO, esp = true },
		{ "Torax", "linea", 0.28, 1.7, 0.5, 0.42, 2.04, 0.62, 0.09, PELO, esp = true },
		{ "Cabeza", "linea", 0.46, 1.7, -1.46, 0.66, 2.06, -1.36, 0.09, PELO, esp = true },
		{ "Gaster", "linea", 0.56, 1.8, 2.3, 0.78, 2.16, 2.26, 0.09, PELO, esp = true },
		{ "Cola", "linea", 0.4, 1.66, 3.2, 0.54, 1.98, 3.34, 0.09, PELO, esp = true },
		-- patas cortas y gordas, siempre pegadas al piso
		{ "PataD1", "linea", 0.4, 1.2, -0.6, 1.2, 1.66, -1.1, 0.3, TIERRA, esp = true },
		{ "PataD1", "linea", 1.2, 1.66, -1.1, 1.8, 0.1, -1.7, 0.2, BARRO, esp = true },
		{ "PataD2", "linea", 0.4, 1.2, 0.05, 1.32, 1.68, 0.1, 0.3, TIERRA, esp = true },
		{ "PataD2", "linea", 1.32, 1.68, 0.1, 2.0, 0.1, 0.2, 0.2, BARRO, esp = true },
		{ "PataD3", "linea", 0.4, 1.2, 0.6, 1.2, 1.7, 1.24, 0.3, TIERRA, esp = true },
		{ "PataD3", "linea", 1.2, 1.7, 1.24, 1.85, 0.1, 2.1, 0.2, BARRO, esp = true },
		{ "PataD1", "caja", 0.36, 0.3, 0.34, 1.2, 1.7, -1.1, CLARO, esp = true, ry = 25, rz = 10 },
		{ "PataD2", "caja", 0.34, 0.32, 0.38, 1.34, 1.72, 0.1, HONDO, esp = true, ry = 15, rz = -12 },
		{ "PataD3", "caja", 0.38, 0.3, 0.34, 1.2, 1.74, 1.24, CLARO, esp = true, ry = -25, rz = 10 },
		-- lo que se echa encima al taparse: terrones, musgo y una hoja seca
		{ "Lodo", "caja", 1.5, 0.5, 1.5, 0.06, 1.86, 0.1, BARRO, ry = 12, rz = 5 },
		{ "Lodo", "caja", 1.3, 0.12, 2.1, -0.1, 2.18, 0.3, HOJA, ry = 28, rz = -7 },
		{ "Lodo", "caja", 0.12, 0.1, 2.0, -0.1, 2.27, 0.3, HONDO, ry = 28, rz = -7 },
		{ "LodoCabeza", "caja", 1.2, 0.4, 1.0, 0.05, 1.92, -1.8, TIERRA, ry = -14 },
		{ "LodoCabeza", "caja", 0.5, 0.2, 0.5, 0.2, 2.16, -1.7, MUSGO, ry = 30 },
		{ "LodoGaster", "caja", 1.4, 0.44, 1.2, -0.05, 2.04, 2.7, TIERRA, ry = 18 },
		{ "LodoGaster", "caja", 0.56, 0.22, 0.6, 0.3, 2.3, 2.6, MUSGO, ry = -22 },
	},

	pasiva = { nombre = "Costra de lodo", texto = "Quieta junta costra, hasta 5. Cada una le quita 6 % a los golpes y hace más fuerte su emboscada. Cada golpe le tumba una." },
	alNacer = function(A, u)
		if not u.cria then costras(A, u, 2) end
	end,
	alPulso = function(A, u)
		if u.cria then return end
		local rapidez = A.plano(u.raiz.AssemblyLinearVelocity).Magnitude
		if u.mem.bajo then
			if not A.tiene(u, "invisible") then
				destapar(A, u)
			elseif rapidez > 3 then
				-- un hilito de tierra: la pista para quien se fije
				A.fx("polvo", { pos = A.pies(u), n = 2, fuerza = 5, tam = 0.4 * A.escala(u), color = LODO })
			end
		end
		if rapidez < 3 and u.mem.costra < TOPE and os.clock() > (u.mem.golpeada or 0) + 1.5 then
			costras(A, u, u.mem.costra + 1)
			A.fx("polvo", { pos = A.pies(u), n = 3, fuerza = 6, tam = 0.35 * A.escala(u), color = LODO })
		end
	end,
	antesDeMorder = function(A, u, v, n, opc)
		if u.cria or not u.mem.bajo then return n end
		local extra = ({ 14, 14, 20, 26 })[u.forma] + u.mem.costra * 3
		if A.tiene(v, "enredada") then extra *= 1.3 end
		opc.emboscada = true
		destapar(A, u)
		costras(A, u, 0)
		-- nunca mata de un golpe a una que esté llena
		return math.max(n, math.min(n + extra, v.hum.MaxHealth * 0.9))
	end,
	alMorder = function(A, u, v, n, opc)
		if not opc or not opc.emboscada then return end
		A.texto(v, "¡EMBOSCADA!", Color3.fromRGB(235, 180, 110))
		A.pose(u, "tarascada")
		A.fx("tajo", { modelo = u.modelo, color = Color3.fromRGB(190, 150, 100), tam = 1 })
		A.fx("temblor", { fuerza = 0.8, pos = A.pos(v) })
		A.sonido("romper", v, 0.8)
		A.estado(v, "enredada", 0.8, 1, u)
	end,
	alRecibir = function(A, u, atacante, n, opc)
		if u.cria then
			if not u.mem.falsa then return n end
			reventar(A, u, atacante)
			u.hum.Health = 0 -- se deshace sin que salga un número de daño
			return 0
		end
		u.mem.golpeada = os.clock()
		if u.mem.bajo then
			destapar(A, u)
			A.texto(u, "¡DESCUBIERTA!", Color3.fromRGB(255, 200, 120))
		end
		local c = u.mem.costra or 0
		if c > 0 then
			costras(A, u, c - 1)
			salpicar(A, u, 5, 14)
		end
		return n * (1 - 0.06 * c)
	end,

	poses = {
		-- se echa la tierra encima con las patas de adelante y se aplasta
		taparse = {
			{ 0 },
			{ 0.16, Cuerpo = { 0, 0.15, 0, 10, 0, 0 }, Patas1 = { 0, 45, 30 }, Cabeza = { 10, 0, 0 } },
			{ 0.3, Cuerpo = { 0, -0.35, 0, -4, 0, 0 }, Patas1 = { 0, -35, 10 }, Patas3 = { 0, 35, 10 }, Cabeza = { -14, 0, 0 } },
			{ 0.45, Cuerpo = { 0, -0.55, 0, 0, 0, 0 }, Cabeza = { -6, 0, 0 }, Antenas = { 0, 60, 0 } },
			{ 0.7, Cuerpo = { 0, -0.55, 0, 0, 0, 0 }, Antenas = { 0, 60, 0 } },
		},
		enterrada = { mantiene = true, { 0, Cuerpo = { 0, -0.55, 0, 0, 0, 0 }, Antenas = { 0, 60, 0 } }, { 0.2, Cuerpo = { 0, -0.6, 0, 0, 0, 0 }, Antenas = { 0, 60, 0 }, Cabeza = { -5, 0, 0 } } },
		tarascada = {
			{ 0, Cuerpo = { 0, 0, -0.9, 12, 0, 0 }, Cabeza = { 16, 0, 0 }, Mandibulas = 50 },
			{ 0.08, Cuerpo = { 0, 0.1, -1.4, -10, 0, 0 }, Cabeza = { -16, 0, 0 } },
			{ 0.2, Cuerpo = { 0, 0, -1.1, -6, 14, 0 }, Cabeza = { -10, 0, 0 } },
			{ 0.32, Cuerpo = { 0, 0, -0.8, -6, -14, 0 }, Cabeza = { -10, 0, 0 } },
			{ 0.6 },
		},
		-- tiembla, se va de lado y encoge las patas
		desplome = {
			{ 0 },
			{ 0.1, Cuerpo = { 0, 0.1, 0, 6, 0, -12 } },
			{ 0.2, Cuerpo = { 0, 0, 0, -4, 0, 16 }, Patas1 = { 0, 0, 15 } },
			{ 0.4, Cuerpo = { 0, -0.55, 0, 0, 8, 98 }, Cabeza = { -22, 0, 0 }, Gaster = { 28, 0, 0 }, Cola = { 20, 0, 0 }, Antenas = { -40, 40, 0 }, Patas1 = { 0, -25, -58 }, Patas2 = { 0, 0, -62 }, Patas3 = { 0, 25, -58 } },
			{ 0.6, Cuerpo = { 0, -0.55, 0, 0, 8, 98 }, Cabeza = { -22, 0, 0 }, Gaster = { 28, 0, 0 }, Cola = { 20, 0, 0 }, Antenas = { -40, 40, 0 }, Patas1 = { 0, -25, -58 }, Patas2 = { 0, 0, -62 }, Patas3 = { 0, 25, -58 } },
		},
		muerta = {
			mantiene = true,
			{ 0, Cuerpo = { 0, -0.55, 0, 0, 8, 98 }, Cabeza = { -22, 0, 0 }, Gaster = { 28, 0, 0 }, Cola = { 20, 0, 0 }, Antenas = { -40, 40, 0 }, Patas1 = { 0, -25, -58 }, Patas2 = { 0, 0, -62 }, Patas3 = { 0, 25, -58 } },
			{ 0.1, Cuerpo = { 0, -0.55, 0, 0, 8, 98 }, Cabeza = { -22, 0, 0 }, Gaster = { 28, 0, 0 }, Cola = { 20, 0, 0 }, Antenas = { -40, 40, 0 }, Patas1 = { 0, -25, -58 }, Patas2 = { 0, 0, -62 }, Patas3 = { 0, 25, -58 } },
		},
	},

	habilidades = {
		{ nombre = "Una con el suelo", texto = "Se tapa de lodo: invisible y lenta por 6 / 7 / 8 s. Su primera mordida es una emboscada: 14 / 20 / 26 más, 3 por cada costra, y deja pegada a la víctima. Si le pegan, la descubren.",
			espera = 10, carga = 0.45, pose = "taparse", rango = 34,
			cuando = function(A, u)
				local b = u.blanco
				return not u.mem.bajo and b ~= nil and (A.pos(b) - A.pos(u)).Magnitude > 13
			end,
			aviso = function(A, u)
				A.sonido("cavar", u, 0.7)
				A.fx("polvo", { pos = A.pies(u), n = 14, fuerza = 14, tam = 0.6 * A.escala(u), color = LODO })
			end,
			usar = function(A, u, n)
				A.fxPropio(u, "monton", { pos = A.pies(u), s = A.escala(u) })
				A.sonido("poner", u, 0.6)
				tapar(A, u, 5 + n, 0.35)
			end },
		{ nombre = "Hacerse la muerta", texto = "Cae tiesa y deja un cadáver de puro lodo mientras se escurre invisible 5 s. Quien muerda el cadáver lo revienta: 28 / 38 alrededor y todas quedan pegadas. Su siguiente mordida también es emboscada.",
			espera = 18, carga = 0.4, pose = "desplome", rango = 15,
			cuando = function(A, u) return not u.mem.bajo and u.hum.Health < u.hum.MaxHealth * 0.65 end,
			aviso = function(A, u) A.sonido("muerte", u, 0.9) end,
			usar = function(A, u, n)
				local r = A.invocar(u, { especie = "Basiceros", forma = u.forma, escala = A.escala(u), pos = A.pies(u), dura = 7, vida = u.hum.MaxHealth, ia = "quieta", max = 1 })
				r.mem.falsa = true
				for _, t in { 0, 0.12, 0.3, 0.6 } do -- se repite por si el cuerpo le llega tarde a algún cliente
					task.delay(t, function()
						if not A.viva(r) then return end
						A.pose(r, "muerta")
						r.modelo:SetAttribute("Escondida", true) -- sin barra de vida: un cadáver no tiene
					end)
				end
				salpicar(A, u, 10)
				tapar(A, u, 5, 0.1)
			end },
	},

	fx = {
		-- terrones que brotan alrededor y se aplanan: queda un montoncito donde se tapó
		monton = function(C, p)
			for i = 1, 14 do
				local a, d = i / 14 * math.pi * 2, C.azar:NextNumber(1.2, 2.6) * p.s
				local t = C.azar:NextNumber(0.35, 0.75) * p.s
				local q = C.pieza({ Size = Vector3.new(t, 0.1, t), Color = if i % 2 == 0 then LODO else LODO2, CFrame = CFrame.new(p.pos + Vector3.new(math.cos(a) * d, 0.05, math.sin(a) * d)) * CFrame.Angles(0, a * 3, 0) }, 3)
				C.tween(q, 0.18, { Size = Vector3.new(t, t * 0.9, t) }, "Back", "Out")
				task.delay(1.2, function() if q.Parent then C.tween(q, 1.6, { Size = Vector3.new(t, 0.05, t), Transparency = 1 }) end end)
			end
		end,
	},
}
