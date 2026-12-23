-- Hormiga tortuga: la soldado tapa la entrada del nido con el plato de la cabeza. Aquí, la puerta camina.
local NEGRO, CARBON, PARDO, AMBAR = 0x1D1816, 0x2E2623, 0x4B2F20, 0xB9803A
local PLATO, PLATO2, CREMA, PATA = 0x5E3420, 0x74432A, 0xD9B476, 0x8A5428
local ORILLA, ORILLA2 = 0x9A6630, 0x8E5C2B

-- ¿"otra" está del lado de la cara de u?
local function deFrente(A, u, otra)
	local d = A.plano(A.pos(otra) - A.pos(u))
	return d.Magnitude < 0.1 or d.Unit:Dot(A.mira(u)) > 0.3
end
-- por forma: Soldado, Major, Supermajor
local DURA, ESPERA = { 3, 4, 5 }, 8 -- segundos cerrada, y de espera desde que se abre
local FRENO = 0.75 -- velocidad que pierde con la puerta cerrada
local DESTAPADA = 1.25 -- daño que recibe por atrás y por los lados mientras tanto

return {
	nombre = "Hormiga tortuga", cientifico = "Cephalotes varians", rol = "Tanque",
	lema = "Su cabeza es la puerta del nido, y camina hacia ti.",
	real = "La soldado tiene la cabeza en forma de plato y con ella tapa la entrada del nido, como una puerta viva que se abre solo para sus hermanas. Vive en ramas huecas. Si se cae del árbol, planea y dirige la caída, con el abdomen por delante, para regresar al tronco.",
	stats = { vida = 1.25, dano = 0.78, velocidad = 0.92 },
	crece = { Cabeza = { 0.85, 0.95, 1.05, 1.12 }, Disco = { 1, 0.95, 1.1, 1.25 } },
	padres = { Disco = "Cabeza" },
	articulaciones = {
		Cabeza = { 0, 1.4, -1.1 }, Disco = { 0, 1.7, -2.1 }, Gaster = { 0, 1.38, 1.5 }, Cola = { 0, 1.4, 2.9 },
		MandibulaD = { 0.2, 1.12, -2.45 }, AntenaD = { 0.62, 1.3, -1.95 },
	},
	modelo = {
		-- tórax bajito y aplanado, con placas que salen a los lados como caparazón
		{ "Torax", "caja", 1.3, 0.56, 1.7, 0, 1.35, 0, NEGRO },
		{ "Torax", "caja", 2.0, 0.24, 0.8, 0, 1.55, -0.5, CARBON },
		{ "Torax", "caja", 2.24, 0.12, 0.62, 0, 1.52, -0.5, AMBAR },
		{ "Torax", "caja", 1.6, 0.26, 0.42, 0, 1.56, 0.1, NEGRO },
		{ "Torax", "caja", 1.76, 0.22, 0.5, 0, 1.53, 0.56, CARBON },
		{ "Torax", "caja", 1.94, 0.1, 0.36, 0, 1.51, 0.56, AMBAR },
		{ "Torax", "caja", 1.1, 0.1, 1.2, 0, 1.69, -0.08, 0x3B322E },
		{ "Torax", "linea", 0.95, 1.52, -0.72, 1.62, 1.6, -1.05, 0.18, CREMA, esp = true },
		{ "Torax", "linea", 0.95, 1.52, -0.2, 1.55, 1.6, 0.02, 0.17, CREMA, esp = true },
		{ "Torax", "linea", 0.8, 1.54, 0.7, 1.42, 1.72, 1.2, 0.18, CREMA, esp = true },
		-- cintura de dos nudos, cada uno con su espina
		{ "Torax", "caja", 0.9, 0.36, 0.28, 0, 1.4, 1.0, CARBON },
		{ "Torax", "caja", 1.06, 0.34, 0.28, 0, 1.38, 1.33, NEGRO },
		{ "Torax", "linea", 0.45, 1.44, 1.0, 0.95, 1.55, 1.2, 0.15, AMBAR, esp = true },
		{ "Torax", "linea", 0.52, 1.42, 1.33, 0.88, 1.48, 1.5, 0.13, AMBAR, esp = true },
		{ "Torax", "caja", 0.6, 0.4, 0.5, 0, 1.38, -1.05, NEGRO },
		-- cabeza ancha detrás del plato
		{ "Cabeza", "caja", 1.36, 0.6, 0.95, 0, 1.4, -1.65, CARBON },
		{ "Cabeza", "caja", 1.1, 0.42, 0.5, 0, 1.24, -2.2, NEGRO },
		{ "Cabeza", "caja", 0.14, 0.24, 0.3, 0.72, 1.36, -1.55, 0x0A0808, esp = true },
		-- el plato: octágono hundido, con la orilla levantada
		{ "Disco", "caja", 1.88, 0.78, 0.2, 0, 1.8, -2.2, PLATO, rx = 36 },
		{ "Disco", "caja", 1.88, 0.78, 0.23, 0, 1.8, -2.2, PLATO, rx = 36, rz = 45 },
		{ "Disco", "caja", 1.88, 0.78, 0.26, 0, 1.8, -2.2, PLATO, rx = 36, rz = 90 },
		{ "Disco", "caja", 1.88, 0.78, 0.29, 0, 1.8, -2.2, PLATO, rx = 36, rz = 135 },
		{ "Disco", "caja", 1.04, 1.04, 0.1, 0, 1.872, -2.299, PLATO2, rx = 36 },
		{ "Disco", "caja", 1.04, 1.04, 0.13, 0, 1.872, -2.299, PLATO2, rx = 36, rz = 45 },
		{ "Disco", "caja", 0.84, 0.24, 0.42, 0, 2.64, -1.689, ORILLA, rx = 36 },
		{ "Disco", "caja", 0.86, 0.23, 0.4, -0.693, 2.408, -1.857, ORILLA2, rx = 36, rz = 45, esp = true },
		{ "Disco", "caja", 0.84, 0.24, 0.42, -0.98, 1.847, -2.265, ORILLA, rx = 36, rz = 90, esp = true },
		{ "Disco", "caja", 0.86, 0.23, 0.4, -0.693, 1.286, -2.672, ORILLA2, rx = 36, rz = 135, esp = true },
		{ "Disco", "caja", 0.84, 0.24, 0.42, 0, 1.054, -2.841, ORILLA, rx = 36, rz = 180 },
		{ "Disco", "caja", 0.16, 0.16, 0.08, 0.45, 2.252, -2.057, NEGRO, rx = 36, esp = true },
		{ "Disco", "caja", 0.16, 0.16, 0.08, 0.5, 1.605, -2.527, NEGRO, rx = 36, esp = true },
		-- mandíbulas chiquitas, casi escondidas bajo el plato
		{ "MandibulaD", "linea", 0.2, 1.1, -2.45, 0.34, 1.0, -2.85, 0.18, PARDO, esp = true },
		{ "MandibulaD", "linea", 0.34, 1.0, -2.85, 0.08, 0.96, -3.02, 0.14, NEGRO, esp = true },
		{ "AntenaD", "linea", 0.62, 1.3, -1.95, 1.3, 1.5, -2.2, 0.13, PATA, esp = true },
		{ "AntenaD", "linea", 1.3, 1.5, -2.2, 1.5, 1.3, -2.95, 0.15, AMBAR, esp = true },
		-- abdomen plano, en forma de escudo, con orilla clara y manchas
		{ "Gaster", "caja", 1.9, 0.72, 0.6, 0, 1.4, 1.85, NEGRO },
		{ "Gaster", "caja", 2.24, 0.66, 1.0, 0, 1.42, 2.45, CARBON },
		{ "Gaster", "caja", 2.42, 0.14, 0.86, 0, 1.5, 2.2, AMBAR },
		{ "Gaster", "caja", 1.6, 0.14, 1.1, 0, 1.8, 2.36, 0x3B322E },
		{ "Gaster", "caja", 0.4, 0.08, 0.46, 0.6, 1.87, 2.05, CREMA, esp = true },
		{ "Cola", "caja", 1.84, 0.58, 0.5, 0, 1.4, 3.1, NEGRO },
		{ "Cola", "caja", 1.96, 0.1, 0.36, 0, 1.46, 3.06, PARDO },
		{ "Cola", "caja", 1.16, 0.44, 0.4, 0, 1.38, 3.5, CARBON },
		{ "Cola", "caja", 0.5, 0.28, 0.24, 0, 1.36, 3.78, PARDO },
		-- patas cortas y anchas, pegadas al piso
		{ "PataD1", "linea", 0.55, 1.2, -0.55, 1.5, 1.34, -1.05, 0.32, PARDO, esp = true },
		{ "PataD1", "linea", 1.5, 1.34, -1.05, 2.0, 0.1, -1.6, 0.2, PATA, esp = true },
		{ "PataD2", "linea", 0.55, 1.2, 0.05, 1.7, 1.34, 0.08, 0.32, PARDO, esp = true },
		{ "PataD2", "linea", 1.7, 1.34, 0.08, 2.3, 0.1, 0.12, 0.2, PATA, esp = true },
		{ "PataD3", "linea", 0.55, 1.2, 0.55, 1.5, 1.34, 1.2, 0.32, PARDO, esp = true },
		{ "PataD3", "linea", 1.5, 1.34, 1.2, 2.05, 0.1, 1.95, 0.2, PATA, esp = true },
	},
	pasiva = { nombre = "Da la cara", texto = "Las mordidas resbalan en el plato: de frente te hacen 25 % menos daño (obrera, sin plato: 10 %). Nunca les des la espalda." },
	-- la obrera de verdad no tiene plato: le sale a la soldado
	alNacer = function(A, u) A.mostrar(u, "Disco", u.forma > 1) end,
	alRecibir = function(A, u, atacante, n, opc)
		-- lo que llega de frente ni entra aquí: lo detiene el estado "puerta" (Laboratorio)
		if A.tiene(u, "puerta") then return n * DESTAPADA end
		if opc.mordida and deFrente(A, u, atacante) then return n * (if u.forma > 1 then 0.75 else 0.9) end
		return n
	end,
	alTapar = function(A, u, atacante)
		if os.clock() < (u.mem.toc or 0) then return end
		u.mem.toc = os.clock() + 0.15
		A.fxPropio(u, "toc", { modelo = u.modelo, desde = A.pos(atacante) })
	end,
	poses = {
		-- se agacha, mete las patas y baja la cabeza hasta que el plato queda derecho
		cerrar = { { 0 }, { 0.12, Cuerpo = { 0, 0.3, 0.7, 14, 0, 0 }, Cabeza = { 22, 0, 0 }, Antenas = { 0, -30, 0 } }, { 0.3, Cuerpo = { 0, 0.15, -0.3, 6, 0, 0 }, Cabeza = { -46, 0, 0 }, Gaster = { 14, 0, 0 }, Antenas = { 0, -60, 0 }, Patas1 = { 0, -18, 0 }, Patas3 = { 0, -22, 0 } }, { 0.8, Cuerpo = { 0, 0.15, -0.3, 6, 0, 0 }, Cabeza = { -46, 0, 0 }, Gaster = { 14, 0, 0 }, Antenas = { 0, -60, 0 } }, { 1 } },
		puerta = { mantiene = true, { 0, Cuerpo = { 0, 0.15, -0.3, 6, 0, 0 }, Cabeza = { -46, 0, 0 }, Gaster = { 14, 0, 0 }, Antenas = { 0, -60, 0 }, Patas1 = { 0, -18, 0 }, Patas3 = { 0, -22, 0 } }, { 0.12, Cuerpo = { 0, 0.05, -0.1, 6, 0, 0 }, Cabeza = { -46, 0, 0 }, Gaster = { 14, 0, 0 }, Antenas = { 0, -60, 0 }, Patas1 = { 0, -18, 0 }, Patas3 = { 0, -22, 0 } } },
		abrir = { { 0, Cuerpo = { 0, 0.05, -0.1, 6, 0, 0 }, Cabeza = { -46, 0, 0 }, Gaster = { 14, 0, 0 } }, { 0.3, Cabeza = { 10, 0, 0 } }, { 0.5 } },
	},
	fx = {
		-- astillas y un aro que salen del plato cuando algo choca con él
		toc = function(C, p)
			local r = C.raiz(p.modelo)
			if not r then return end
			local s = p.modelo:GetAttribute("Escala") or 1
			local d = (p.desde - r.Position) * Vector3.new(1, 0, 1)
			d = if d.Magnitude > 0.1 then d.Unit else r.CFrame.LookVector
			local pos = r.Position + d * 2.9 * s
			C.sonido("poner", pos, 0.8 + C.azar:NextNumber(0, 0.25))
			C.sonido("morder", pos, 0.6)
			C.efectos.estallido({ pos = pos, n = 6, tam = 0.35 * s, fuerza = 16, dura = 0.4, color = { Color3.fromRGB(185, 128, 58), Color3.fromRGB(217, 180, 118) } })
			local mira = CFrame.lookAt(pos, pos + d)
			for i = 1, 8 do
				local a = i / 8 * math.pi * 2
				local q = C.pieza({ Size = Vector3.new(0.7, 0.12, 0.12) * s, Color = Color3.fromRGB(240, 205, 140), Transparency = 0.2, CFrame = mira * CFrame.Angles(0, 0, a) * CFrame.new(0, 0.5 * s, 0) }, 0.3)
				C.tween(q, 0.28, { CFrame = mira * CFrame.Angles(0, 0, a) * CFrame.new(0, 1.7 * s, 0), Transparency = 1 })
			end
		end,
	},
	habilidades = {
		{ nombre = "Puerta viva", texto = "Cierra el paso con el plato de la cabeza 3 / 4 / 5 s y avanza muy lento. De frente no le entra nada: ni mordidas, ni ácido, ni embestidas. Por atrás y por los lados le duele 25 % más. No muerde mientras tapa.",
			espera = ESPERA, carga = 0.3, ocupa = 5.4, pose = "cerrar", rango = 10,
			cuando = function(A, u) return u.blanco ~= nil and (u.blanco.jugador ~= nil or u.blanco.blanco == u) end,
			aviso = function(A, u) A.sonido("cavar", u, 0.7) end,
			usar = function(A, u, n)
				local dura, serie = DURA[n], u.serie
				A.ocupar(u, dura)
				A.estado(u, "puerta", dura, 1, u)
				A.estado(u, "pesada", dura, FRENO, u)
				A.pose(u, "puerta")
				A.sonido("caida", u, 0.6)
				A.fx("polvo", { pos = A.frente(u, 2.5 * A.escala(u)), n = 8 })
				A.durante(u, dura, 0.1, function(t)
					A.recurso(u, "Puerta", dura - t, dura, Color3.fromRGB(230, 170, 80))
					return A.presa(u) -- la abrieron por atrás
				end)
				if u.serie ~= serie then return end
				A.recurso(u, nil)
				A.quitar(u, "puerta")
				A.quitar(u, "pesada")
				if not A.viva(u) then return end
				A.pose(u, "abrir")
				u.proxima = os.clock() + 0.3
			end },
	},
}
