-- Hormiga tortuga: la soldado tapa la entrada del nido con el plato de la cabeza. Aquí, la puerta camina.
-- ¿"otra" está del lado de la cara de u?
local function deFrente(A, u, otra)
	local d = A.plano(A.pos(otra) - A.pos(u))
	return d.Magnitude < 0.1 or d.Unit:Dot(A.mira(u)) > 0.3
end
-- por forma: Soldado, Major, Supermajor
local DURA, ESPERA = { 3, 4, 5 }, 8 -- segundos cerrada, y de espera desde que se abre
local FRENO = 0.75 -- velocidad que pierde con la puerta cerrada
local DESTAPADA = 1.25 -- daño que recibe por atrás y por los lados mientras tanto

local modelo = {
	{ "Torax", "caja", 1.22, 0.62, 1.64, 0, 1.35, 0, 0x18191C },
	{ "Torax", "caja", 1.94, 0.38, 0.78, 0, 1.49, -0.47, 0x27282C },
	{ "Torax", "caja", 1.46, 0.12, 0.56, 0, 1.68, -0.47, 0x39393A },
	{ "Torax", "caja", 1.57, 0.33, 0.71, 0, 1.48, 0.38, 0x27282C },
	{ "Torax", "caja", 0.83, 0.48, 0.69, 0, 1.42, -1.03, 0x18191C },
	{ "Torax", "caja", 0.63, 0.36, 0.37, 0, 1.4, 0.97, 0x18191C },
	{ "Torax", "caja", 0.79, 0.39, 0.4, 0, 1.41, 1.33, 0x27282C },
	{ "Torax", "linea", 0.82, 1.57, -0.61, 1.15, 1.57, -0.78, 0.13, 0x594333, esp = true },
	{ "Torax", "linea", 0.7, 1.54, 0.51, 1, 1.55, 0.85, 0.17, 0x27282C, esp = true },
	{ "Cabeza", "caja", 1.65, 0.72, 1.35, 0, 1.45, -1.91, 0x18191C },
	{ "Cabeza", "caja", 1.32, 0.52, 0.61, 0, 1.42, -2.47, 0x27282C },
	{ "Cabeza", "caja", 1.39, 0.58, 0.48, 0, 1.52, -1.31, 0x27282C },
	{ "Cabeza", "caja", 0.23, 0.315, 0.37, 0.83, 1.54, -1.91, 0x040303, esp = true },
	{ "Cabeza", "caja", 0.045, 0.076, 0.078, 0.937, 1.61, -2, 0x696055, esp = true },
	{ "Disco", "caja", 1.53, 0.31, 2.04, 0, 1.86, -2.02, 0x27282C, rx = -22 },
	{ "Disco", "caja", 2, 0.31, 1.44, 0, 1.8489, -2.0155, 0x27282C, rx = -22 },
	{ "Disco", "caja", 1.13, 0.29, 2.31, 0, 1.8776, -2.0271, 0x18191C, rx = -22 },
	{ "Disco", "caja", 1.44, 0.042, 1.91, 0, 2.0176, -2.0837, 0x39393A, rx = -22 },
	{ "Disco", "caja", 0.29, 0.045, 1.3, 0.848, 2.0111, -2.0811, 0x39393A, esp = true, rx = -22 },
	{ "Disco", "caja", 1.16, 0.147, 0.163, 0, 1.6638, -3.1088, 0x594333, rx = -22 },
	{ "Disco", "caja", 0.27, 0.158, 0.197, 0.65, 1.71, -2.9678, 0x705039, esp = true, rx = -22 },
	{ "Disco", "caja", 0.19, 0.178, 0.239, 0.845, 1.7716, -2.7835, 0x594333, esp = true, rx = -22 },
	{ "Disco", "caja", 1.16, 0.147, 0.163, 0, 2.4752, -1.1005, 0x594333, rx = -22 },
	{ "Disco", "caja", 0.27, 0.158, 0.197, 0.65, 2.4105, -1.234, 0x705039, esp = true, rx = -22 },
	{ "Disco", "caja", 0.19, 0.178, 0.239, 0.845, 2.3267, -1.4094, 0x594333, esp = true, rx = -22 },
	{ "Disco", "caja", 0.15, 0.19, 1.31, 0.956, 2.0427, -2.0938, 0x634937, esp = true, rx = -22 },
	{ "Disco", "caja", 0.18, 0.024, 0.1584, 0.27, 2.3087, -1.4247, 0x201F20, esp = true, rx = -22 },
	{ "Disco", "caja", 0.139, 0.024, 0.1223, 0.53, 2.1963, -1.7029, 0x201F20, esp = true, rx = -22 },
	{ "Disco", "caja", 0.16, 0.024, 0.1408, 0.22, 2.1139, -1.9069, 0x201F20, esp = true, rx = -22 },
	{ "Disco", "caja", 0.2, 0.024, 0.176, 0.51, 1.979, -2.2406, 0x201F20, esp = true, rx = -22 },
	{ "Disco", "caja", 0.14, 0.024, 0.1232, 0.25, 1.8217, -2.6301, 0x201F20, esp = true, rx = -22 },
	{ "Disco", "caja", 0.119, 0.024, 0.1047, 0.82, 2.0876, -1.9718, 0x201F20, esp = true, rx = -22 },
	-- Labio posterior y dos motas visibles desde la cámara al cerrar.
	{ "Disco", "caja", 1.15, 0.107, 0.165, 0, 2.1269, -0.9803, 0x845332, rx = -22 },
	{ "Disco", "caja", 0.26, 0.095, 0.189, 0.648, 2.0661, -1.1067, 0x735036, esp = true, rx = -22 },
	{ "Disco", "caja", 0.202, 0.09, 0.205, 0.865, 1.9206, -1.4243, 0xA4703E, esp = true, rx = -22 },
	{ "MandibulaD", "linea", 0.32, 1.28, -2.61, 0.45, 1.19, -2.97, 0.19, 0x594333, esp = true },
	{ "MandibulaD", "linea", 0.45, 1.19, -2.97, 0.09, 1.17, -3.15, 0.15, 0x100F12, esp = true },
	{ "AntenaD", "linea", 0.69, 1.46, -2.29, 1.35, 1.57, -2.71, 0.125, 0x594333, esp = true },
	{ "AntenaD", "linea", 1.35, 1.57, -2.71, 1.58, 1.39, -3.54, 0.108, 0x18191C, esp = true },
	{ "AntenaD", "linea", 1.58, 1.39, -3.54, 1.61, 1.31, -3.82, 0.14, 0xAA7845, esp = true },
	{ "Gaster", "caja", 1.85, 0.79, 1.47, 0, 1.43, 2.34, 0x18191C },
	{ "Gaster", "caja", 2.09, 0.55, 1.02, 0, 1.47, 2.43, 0x27282C },
	{ "Gaster", "caja", 1.5, 0.18, 1.21, 0, 1.84, 2.36, 0x27282C },
	{ "Gaster", "caja", 1.34, 0.58, 0.38, 0, 1.43, 1.63, 0x27282C },
	{ "Gaster", "caja", 0.226, 0.14, 0.66, 0.938, 1.62, 2.25, 0x594333, esp = true },
	{ "Gaster", "caja", 0.195, 0.069, 0.258, 0.764, 1.82, 1.97, 0xAA7845, esp = true },
	{ "Cola", "caja", 1.54, 0.62, 0.48, 0, 1.43, 3.18, 0x18191C },
	{ "Cola", "caja", 1.04, 0.45, 0.29, 0, 1.43, 3.48, 0x27282C },
	{ "PataD1", "linea", 0.52, 1.26, -0.52, 1.49, 1.5, -1.15, 0.26, 0x51362A, esp = true },
	{ "PataD1", "linea", 1.49, 1.5, -1.15, 2, 0.117, -1.92, 0.185, 0x98542C, esp = true },
	{ "PataD1", "linea", 2, 0.117, -1.92, 2.27, 0.077, -2.26, 0.128, 0x39261F, esp = true },
	{ "PataD2", "linea", 0.52, 1.26, 0, 1.67, 1.54, 0.02, 0.26, 0x51362A, esp = true },
	{ "PataD2", "linea", 1.67, 1.54, 0.02, 2.36, 0.117, 0.08, 0.185, 0x98542C, esp = true },
	{ "PataD2", "linea", 2.36, 0.117, 0.08, 2.63, 0.077, 0.08, 0.128, 0x39261F, esp = true },
	{ "PataD3", "linea", 0.52, 1.26, 0.57, 1.51, 1.49, 1.34, 0.26, 0x51362A, esp = true },
	{ "PataD3", "linea", 1.51, 1.49, 1.34, 2, 0.117, 2.17, 0.185, 0x98542C, esp = true },
	{ "PataD3", "linea", 2, 0.117, 2.17, 2.27, 0.077, 2.51, 0.128, 0x39261F, esp = true },
}

-- Se construyen una vez al cargar el módulo. El tamaño general lo da el laboratorio.
local function variante(obrera, hombros, abdomen, disco, apoyo, grosor)
	local partes = {}
	for _, original in modelo do
		local g = original[1]
		if obrera and g == "Disco" then continue end
		local p = table.clone(original)
		if g == "Torax" then
			if p[2] == "linea" then
				p[3] *= hombros
				p[6] *= hombros
			elseif p[7] > -0.9 and p[7] < 0.9 then
				p[3] *= hombros
			end
		elseif g == "Gaster" or g == "Cola" then
			p[3] *= abdomen
			p[6] *= abdomen
		elseif g == "Disco" then
			-- Ensanchar juntos el borde y los hoyuelos sin separarlos de la frente.
			p[3] *= disco
			p[6] *= disco
		elseif g:match("^Pata") then
			if p[3] > 1 then p[3] *= apoyo end
			p[6] *= apoyo
			if p[4] > 0.2 then p[9] *= grosor end
		end
		table.insert(partes, p)
	end
	if obrera then
		-- Frente baja y lisa en lugar del disco de la soldado.
		table.insert(partes, { "Cabeza", "caja", 1.28, 0.19, 1.02, 0, 1.84, -1.9, 0x303035 })
		table.insert(partes, { "Cabeza", "caja", 0.96, 0.12, 0.38, 0, 1.74, -2.48, 0x39393A })
	else
		-- Apoyo ancho del pronoto y un segundo escalón en las mayores.
		table.insert(partes, { "Torax", "caja", 1.24*hombros, 0.19, 0.54, 0, 1.68, 0.31, 0x303034 })
		if grosor > 1.25 then
			table.insert(partes, { "Torax", "caja", 1.54, 0.14, 0.49, 0, 1.76, -0.45, 0x39393A })
			table.insert(partes, { "Torax", "caja", 0.94, 0.47, 0.48, 0, 1.43, -1.04, 0x222224 })
		end
	end
	return partes
end

return {
	nombre = "Hormiga tortuga", cientifico = "Cephalotes varians", rol = "Tanque",
	lema = "Su cabeza es la puerta del nido, y camina hacia ti.",
	real = "La soldado tiene la cabeza en forma de plato y con ella tapa la entrada del nido, como una puerta viva que se abre solo para sus hermanas. Vive en ramas huecas. Si se cae del árbol, planea y dirige la caída, con el abdomen por delante, para regresar al tronco.",
	stats = { vida = 1.25, dano = 0.78, velocidad = 0.92 },
	crece = { Cabeza = { 0.85, 1, 1.05, 1.10 } },
	padres = { Disco = "Cabeza" },
	articulaciones = {
		Cabeza = { 0, 1.45, -1.91 }, Disco = { 0, 1.86, -2.02 }, Gaster = { 0, 1.38, 1.5 }, Cola = { 0, 1.4, 2.9 },
		MandibulaD = { 0.32, 1.28, -2.61 }, AntenaD = { 0.69, 1.46, -2.29 },
	},
	modelo = modelo,
	modelosPorForma = {
		variante(true, 0.81, 0.76, 1, 0.91, 0.81),
		modelo,
		variante(false, 1.11, 1.05, 1.09, 1.05, 1.16),
		variante(false, 1.24, 1.12, 1.18, 1.11, 1.32),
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
		-- El disco sigue la cabeza. Las antenas se recogen antes de cerrar.
		cerrar = {
			{ 0, Cabeza = { 0, 0, 0, 0, 0, 0 }, Antenas = { 0, 0, 0 }, Patas1 = { 0, 0, 0 }, Patas3 = { 0, 0, 0 }, Gaster = { 0, 0, 0 } },
			{ 0.09, Cabeza = { 0, 0, 0, 7, 0, 0 }, Antenas = { 0, -12, 0 }, Patas1 = { 0, 5, 0 }, Patas3 = { 0, -5, 0 }, Gaster = { 1, 0, 0 } },
			{ 0.25, Cabeza = { 0, 0.1, 0, -59, 0, 0 }, Antenas = { 0, -65, 0 }, Patas1 = { 0, -14, 0 }, Patas3 = { 0, 14, 0 }, Gaster = { -5, 0, 0 } },
			{ 0.3, Cabeza = { 0, 0.12, 0, -64, 0, 0 }, Antenas = { 0, -72, 0 }, Patas1 = { 0, -16, 0 }, Patas3 = { 0, 17, 0 }, Gaster = { -6, 0, 0 } },
		},
		puerta = {
			mantiene = true,
			{ 0, Cabeza = { 0, 0.12, 0, -64, 0, 0 }, Antenas = { 0, -72, 0 }, Patas1 = { 0, -16, 0 }, Patas3 = { 0, 17, 0 }, Gaster = { -6, 0, 0 } },
			{ 0.08, Cabeza = { 0, 0.12, 0, -61, 0, 0 }, Antenas = { 0, -72, 0 }, Patas1 = { 0, -16, 0 }, Patas3 = { 0, 17, 0 }, Gaster = { -6, 0, 0 } },
			{ 0.19, Cabeza = { 0, 0.12, 0, -64, 0, 0 }, Antenas = { 0, -72, 0 }, Patas1 = { 0, -16, 0 }, Patas3 = { 0, 17, 0 }, Gaster = { -6, 0, 0 } },
		},
		abrir = {
			{ 0, Cabeza = { 0, 0.12, 0, -64, 0, 0 }, Antenas = { 0, -72, 0 }, Patas1 = { 0, -16, 0 }, Patas3 = { 0, 17, 0 }, Gaster = { -6, 0, 0 } },
			{ 0.105, Cabeza = { 0, 0.12, 0, -53, 0, 0 }, Antenas = { 0, -57, 0 }, Patas1 = { 0, -13, 0 }, Patas3 = { 0, 13, 0 }, Gaster = { -5, 0, 0 } },
			{ 0.29, Cabeza = { 0, 0, 0, 5, 0, 0 }, Antenas = { 0, -8, 0 }, Patas1 = { 0, 0, 0 }, Patas3 = { 0, 0, 0 }, Gaster = { 0, 0, 0 } },
			{ 0.46, Cabeza = { 0, 0, 0, 0, 0, 0 }, Antenas = { 0, 0, 0 }, Patas1 = { 0, 0, 0 }, Patas3 = { 0, 0, 0 }, Gaster = { 0, 0, 0 } },
		},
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
