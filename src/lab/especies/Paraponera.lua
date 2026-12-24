-- Hormiga bala: mantienes el botón para cargar la mandíbula; a carga máxima además pica, y el dolor regresa en punzadas.
local TINTO, RUBI, NEGRO, CARBON, CAFE = 0x4A1E16, 0x6B2C1E, 0x1E1211, 0x2F1A17, 0x5A3024
local PELO, UNA, OJO, BRILLO = 0xC9A06A, 0x8E5A38, 0x0C0909, 0x7E7470

local DOLOR = Color3.fromRGB(235, 70, 45)
-- por forma: Soldado, Major, Supermajor
local CARGA, AGUANTA = 1.5, 2 -- segundos para llenar la carga, y los que la puede sostener llena
local FRENO = 0.55 -- velocidad que pierde mientras carga
local MORDIDA = { { 16, 34 }, { 22, 46 }, { 30, 62 } } -- soltando luego luego, y casi llena
local PIQUETE, PUNZADA, CADA = { 34, 46, 62 }, { 12, 14, 16 }, 1.1 -- golpe a carga máxima; cada punzada y segundos entre ellas
local ESPERA = 7

-- n punzadas de dolor después del piquete: 1 / 2 / 3. Se acaban si la limpian ("bala" es un estado malo)
local function clavar(A, u, v, n)
	A.MALOS.bala = true
	if not A.estado(v, "bala", CADA * n + 0.3, 1, u) then return end
	local d = {}
	v.mem.bala = d
	task.spawn(function()
		for i = 1, n do
			task.wait(CADA - 0.6)
			if v.mem.bala ~= d or not A.viva(v) or not A.tiene(v, "bala") then return end
			A.fxPropio(u, "punzada", { modelo = v.modelo })
			task.wait(0.6)
			if v.mem.bala ~= d or not A.viva(v) then return end
			A.fxPropio(u, "espasmo", { modelo = v.modelo, k = i })
			A.sonido("herida", v, 0.8 + i * 0.15)
			A.danar(u, v, PUNZADA[n], "PUNZADA " .. i, { empuje = 0, tic = true })
			A.estado(v, "lenta", 0.6, 0.3, u)
		end
	end)
end

return {
	nombre = "Hormiga bala", cientifico = "Paraponera clavata", rol = "Cazadora",
	lema = "Aprieta, aguanta… y clávale la bala.",
	real = "Vive en las selvas de Centro y Sudamérica. Su piquete es de los más dolorosos que se conocen: el dolor llega en oleadas y puede durar un día. Cuando la molestan frota partes de su cuerpo y chilla, y ese aviso se alcanza a oír.",
	stats = { vida = 1.05, dano = 1.05, velocidad = 0.92, espera = 1.2, escala = 1.08 },
	crece = { Cabeza = { 0.96, 1, 1.04, 1.08 }, Gaster = { 1, 1, 1.02, 1.05 } }, -- las obreras cambian de tamaño, casi no de forma
	articulaciones = {
		Cabeza = { 0, 1.8, -1.2 }, Gaster = { 0, 1.6, 1.85 }, Cola = { 0, 1.75, 3.1 },
		MandibulaD = { 0.42, 1.5, -2.5 }, AntenaD = { 0.34, 2.12, -2.3 },
	},
	modelo = {
		-- tórax macizo con dos cuernitos en los hombros (rasgo de Paraponera)
		{ "Torax", "caja", 1.06, 0.86, 1.7, 0, 1.68, 0, TINTO },
		{ "Torax", "caja", 1.2, 0.84, 0.86, 0, 1.86, -0.58, RUBI, rx = 6 },
		{ "Torax", "caja", 0.86, 0.36, 0.8, 0, 2.18, 0.1, TINTO },
		{ "Torax", "caja", 0.92, 0.74, 0.62, 0, 1.78, 0.7, RUBI, rx = 14 },
		{ "Torax", "caja", 0.54, 0.5, 0.46, 0, 1.8, -1.08, NEGRO },
		{ "Torax", "linea", 0.44, 2.2, -0.75, 0.66, 2.56, -0.95, 0.22, CARBON, esp = true },
		-- un solo nudo, alto y grueso
		{ "Torax", "caja", 0.36, 0.34, 0.5, 0, 1.5, 1.12, NEGRO },
		{ "Torax", "caja", 0.72, 0.98, 0.5, 0, 1.82, 1.46, RUBI, rx = -8 },
		{ "Torax", "caja", 0.44, 0.4, 0.34, 0, 1.56, 1.78, NEGRO },
		-- cabeza cuadrada de frente dura
		{ "Cabeza", "caja", 1.32, 1.0, 1.16, 0, 1.82, -1.82, TINTO },
		{ "Cabeza", "caja", 1.42, 0.7, 0.62, 0, 1.92, -1.6, CARBON },
		{ "Cabeza", "caja", 0.42, 0.26, 1.0, 0, 2.34, -1.8, RUBI },
		{ "Cabeza", "caja", 0.24, 0.22, 0.9, 0.44, 2.32, -1.82, RUBI, esp = true },
		{ "Cabeza", "caja", 0.86, 0.46, 0.3, 0, 1.58, -2.44, CAFE },
		{ "Cabeza", "caja", 0.24, 0.36, 0.36, 0.66, 2.0, -2.02, OJO, esp = true },
		{ "Cabeza", "caja", 0.06, 0.12, 0.12, 0.78, 2.1, -2.1, BRILLO, esp = true },
		-- mandíbulas gruesas y triangulares
		{ "MandibulaD", "linea", 0.42, 1.5, -2.5, 0.62, 1.44, -3.05, 0.36, UNA, esp = true },
		{ "MandibulaD", "linea", 0.62, 1.44, -3.05, 0.12, 1.4, -3.5, 0.26, NEGRO, esp = true },
		{ "MandibulaD", "caja", 0.26, 0.16, 0.16, 0.34, 1.44, -3.0, NEGRO, esp = true },
		{ "AntenaD", "linea", 0.34, 2.12, -2.3, 1.2, 2.75, -2.6, 0.15, TINTO, esp = true },
		{ "AntenaD", "linea", 1.2, 2.75, -2.6, 1.5, 2.2, -3.7, 0.13, CAFE, esp = true },
		-- abdomen de tonel con cintura después del primer anillo
		{ "Gaster", "caja", 1.16, 1.08, 0.72, 0, 1.72, 2.26, TINTO },
		{ "Gaster", "caja", 1.0, 0.92, 0.2, 0, 1.72, 2.68, CAFE },
		{ "Gaster", "caja", 1.5, 1.36, 0.62, 0, 1.78, 3.0, NEGRO },
		{ "Gaster", "caja", 1.1, 0.2, 0.5, 0, 2.48, 3.0, CARBON },
		{ "Cola", "caja", 1.36, 1.24, 0.62, 0, 1.76, 3.52, TINTO },
		{ "Cola", "caja", 1.4, 1.28, 0.1, 0, 1.76, 3.36, CAFE },
		{ "Cola", "caja", 0.94, 0.86, 0.5, 0, 1.68, 4.02, NEGRO },
		{ "Cola", "caja", 0.46, 0.42, 0.34, 0, 1.6, 4.4, CAFE },
		{ "Cola", "linea", 0, 1.56, 4.5, 0, 1.3, 5.3, 0.14, PELO },
		-- pelos dorados parados
		{ "Torax", "linea", 0.3, 2.3, -0.3, 0.42, 2.72, -0.36, 0.05, PELO, esp = true },
		{ "Torax", "linea", 0.24, 2.3, 0.3, 0.34, 2.68, 0.36, 0.05, PELO, esp = true },
		{ "Torax", "linea", 0.2, 2.25, 1.46, 0.3, 2.66, 1.54, 0.05, PELO, esp = true },
		{ "Cabeza", "linea", 0.24, 2.4, -1.5, 0.34, 2.8, -1.42, 0.05, PELO, esp = true },
		{ "Cabeza", "linea", 0.24, 2.4, -2.1, 0.32, 2.76, -2.22, 0.05, PELO, esp = true },
		{ "Gaster", "linea", 0.45, 2.5, 2.9, 0.58, 2.92, 2.96, 0.05, PELO, esp = true },
		{ "Gaster", "linea", 0.74, 2.0, 3.1, 1.12, 2.24, 3.2, 0.05, PELO, esp = true },
		{ "Cola", "linea", 0.4, 2.34, 3.6, 0.5, 2.74, 3.76, 0.05, PELO, esp = true },
		{ "Cola", "linea", 0.66, 1.9, 3.7, 1.0, 2.1, 3.9, 0.05, PELO, esp = true },
		{ "Cola", "linea", 0.26, 2.06, 4.1, 0.36, 2.42, 4.34, 0.05, PELO, esp = true },
		-- patas gruesas
		{ "PataD1", "linea", 0.48, 1.5, -0.6, 1.6, 2.45, -1.25, 0.32, TINTO, esp = true },
		{ "PataD1", "linea", 1.6, 2.45, -1.25, 2.45, 0.1, -2.3, 0.21, CAFE, esp = true },
		{ "PataD2", "linea", 0.48, 1.5, 0.05, 1.75, 2.5, 0.08, 0.32, TINTO, esp = true },
		{ "PataD2", "linea", 1.75, 2.5, 0.08, 2.85, 0.1, 0.2, 0.21, CAFE, esp = true },
		{ "PataD3", "linea", 0.48, 1.5, 0.62, 1.6, 2.6, 1.5, 0.32, TINTO, esp = true },
		{ "PataD3", "linea", 1.6, 2.6, 1.5, 2.55, 0.1, 2.95, 0.21, CAFE, esp = true },
	},

	poses = {
		-- se abraza a la presa, sube el cuerpo y mete el abdomen por debajo como lanza
		bala = {
			{ 0, Cuerpo = { 0, 0.7, 0.9, 16, 0, 0 }, Mandibulas = 60, Gaster = { 60, 0, 0 }, Cola = { 30, 0, 0 } },
			{ 0.06, Cuerpo = { 0, 1.2, 0.8, 26, 0, 0 }, Cabeza = { -18, 0, 0 }, Mandibulas = 40, Patas1 = { 35, 0, 0 }, Antenas = { 35, 0, 0 }, Gaster = { 28, 0, 0 }, Cola = { -20, 0, 0 } },
			{ 0.14, Cuerpo = { 0, 1.3, -1.3, 42, 0, 0 }, Cabeza = { -34, 0, 0 }, Mandibulas = 0, Patas1 = { 20, 0, 0 }, Antenas = { 35, 0, 0 }, Gaster = { 92, 0, 0 }, Cola = { 55, 0, 0 } },
			{ 0.5, Cuerpo = { 0, 1.2, -1.1, 40, 0, 0 }, Cabeza = { -32, 0, 0 }, Mandibulas = 0, Patas1 = { 20, 0, 0 }, Antenas = { 35, 0, 0 }, Gaster = { 98, 0, 0 }, Cola = { 60, 0, 0 } },
			{ 0.85 },
		},
		-- abre las mandíbulas cada vez más y tiembla; se queda así hasta soltar
		cargando = { mantiene = true, { 0 }, { 0.75, Cuerpo = { 0, 0.3, 0.5, 8, 0, 0 }, Mandibulas = 30, Cabeza = { 6, 0, 0 }, Gaster = { 20, 0, 0 } }, { 1.5, Cuerpo = { 0, 0.7, 0.9, 16, 0, 0 }, Mandibulas = 60, Cabeza = { 10, 0, 0 }, Patas1 = { 20, 0, 0 }, Gaster = { 55, 0, 0 }, Cola = { 25, 0, 0 } }, { 2, Cuerpo = { 0.08, 0.7, 0.9, 16, 0, 2 }, Mandibulas = 64, Cabeza = { 10, 0, 0 }, Patas1 = { 20, 0, 0 }, Gaster = { 60, 0, 0 }, Cola = { 30, 0, 0 } }, { 2.5, Cuerpo = { -0.08, 0.7, 0.9, 16, 0, -2 }, Mandibulas = 60, Cabeza = { 10, 0, 0 }, Patas1 = { 20, 0, 0 }, Gaster = { 55, 0, 0 }, Cola = { 25, 0, 0 } }, { 3.5, Cuerpo = { 0.08, 0.7, 0.9, 16, 0, 2 }, Mandibulas = 64, Cabeza = { 10, 0, 0 }, Patas1 = { 20, 0, 0 }, Gaster = { 60, 0, 0 }, Cola = { 30, 0, 0 } } },
		-- soltó antes: puro mordisco
		tarascada = { { 0, Cuerpo = { 0, 0.3, 0.5, 8, 0, 0 }, Mandibulas = 40 }, { 0.08, Cuerpo = { 0, 0, -1.2, -8, 0, 0 }, Mandibulas = -4, Cabeza = { -8, 0, 0 } }, { 0.4 } },
	},

	fx = {
		-- medio segundo antes: el dolor se junta en el cuerpo de la picada
		punzada = function(C, p)
			local s = p.modelo and p.modelo:GetAttribute("Escala") or 1
			for i = 1, 10 do
				local a = i / 10 * math.pi * 2
				local q = C.pieza({ Size = Vector3.one * 0.32 * s, Color = Color3.fromRGB(190, 45, 35), Transparency = 1 }, 0.7)
				C.cuadros(0.6, function(k)
					local r = C.raiz(p.modelo)
					if not r then error("ya no") end
					local lejos = (1 - k * k) * 4.2 * s
					q.CFrame = CFrame.new(r.Position + Vector3.new(math.cos(a) * lejos, 0.2 * s, math.sin(a) * lejos)) * CFrame.Angles(0, -a, 0)
					q.Transparency = 0.75 - k * 0.65
				end, function() q:Destroy() end)
			end
		end,
		-- y estalla: la picada se retuerce
		espasmo = function(C, p)
			local r = C.raiz(p.modelo)
			if not r then return end
			local s = p.modelo:GetAttribute("Escala") or 1
			C.efectos.estallido({ pos = r.Position, color = { Color3.fromRGB(235, 70, 45), Color3.fromRGB(140, 25, 22), Color3.fromRGB(255, 170, 90) }, n = 7 + p.k * 4, tam = 0.4 * s, fuerza = 15 + p.k * 5, dura = 0.5 })
			local union
			for _, x in p.modelo:GetDescendants() do
				if x:IsA("Motor6D") and x.Name == "Lab_Cuerpo" then union = x break end
			end
			if not union then return end
			C.cuadros(0.6, function(k)
				local f = (1 - k) * (0.14 + p.k * 0.05)
				union.Transform = CFrame.new(0, C.azar:NextNumber(-f, f) * s, 0) * CFrame.Angles(C.azar:NextNumber(-f, f), C.azar:NextNumber(-f, f) * 1.4, C.azar:NextNumber(-f, f) * 1.4)
			end, function() union.Transform = CFrame.identity end)
		end,
		-- el aguijón: una lanza clara que sale por debajo y se clava en la presa
		lanza = function(C, p)
			local a, b = C.raiz(p.modelo), C.raiz(p.victima)
			if not a or not b then return end
			local s = p.modelo:GetAttribute("Escala") or 1
			local q = C.pieza({ Size = Vector3.one * 0.1, Color = Color3.fromRGB(255, 225, 170), Material = Enum.Material.Neon })
			C.cuadros(0.4, function(k)
				local de, hasta = a.CFrame * Vector3.new(0, -0.6 * s, -1.2 * s), b.Position
				local d = hasta - de
				if d.Magnitude < 0.1 then return end
				local largo = d.Magnitude * math.min(1, k * 6)
				local g = 0.34 * s * (1 - k * 0.8)
				q.Size = Vector3.new(g, g, largo)
				q.CFrame = CFrame.lookAt(de + d.Unit * largo / 2, hasta)
				q.Transparency = math.max(0, k - 0.6) * 2.5
			end, function() q:Destroy() end)
		end,
	},

	habilidades = {
		{ nombre = "Mandíbula cargada", texto = "Mantén el botón: abre la mandíbula mientras caminas lento, y al soltar muerde más fuerte (de 16 / 22 / 30 a 34 / 46 / 62). A carga máxima (1.5 s, brilla) también clava el aguijón: 34 / 46 / 62 y 1 / 2 / 3 punzadas de dolor. Aguanta llena 2 s; si no la sueltas, se le pasa.",
			espera = ESPERA, carga = 0, ocupa = CARGA + AGUANTA + 0.5, mantener = true, rango = 9,
			usar = function(A, u, n)
				local t0, llena = os.clock(), false
				local lista = Color3.fromRGB(255, 215, 90)
				local serie = u.serie
				A.ocupar(u, CARGA + AGUANTA + 0.3)
				A.estado(u, "pesada", CARGA + AGUANTA + 0.3, FRENO, u)
				A.pose(u, "cargando")
				A.sonido("cavar", u, 1.6)
				local function terminar()
					A.recurso(u, nil)
					A.quitar(u, "pesada")
				end
				while not u.soltada do
					local t = os.clock() - t0
					A.recurso(u, if llena then "¡SUELTA!" else "Carga", math.min(t, CARGA), CARGA, if llena then lista else DOLOR)
					if not llena and t >= CARGA then
						llena = true
						A.fx("aura", { modelo = u.modelo, color = lista, n = 14, dura = 0.6 })
						A.texto(u, "¡LISTA!", lista)
						A.sonido("aguijon", u, 0.7)
					end
					if t > CARGA + AGUANTA then -- se cansó
						terminar()
						A.pose(u, nil)
						u.proxima = os.clock() + 0.3
						return ESPERA / 2
					end
					if not u.jugador and llena and u.blanco and A.viva(u.blanco) then -- la bot suelta cuando ya alcanza
						A.mirar(u, A.pos(u.blanco))
						if (A.pos(u.blanco) - A.pos(u)).Magnitude - A.radio(u.blanco) < u.f.alcance then break end
					end
					if not A.esperar(u, 0.05) or A.tiene(u, "agarrada") then
						if u.serie == serie then terminar() A.pose(u, nil) end
						return ESPERA / 2
					end
				end
				terminar()
				local k = math.min(1, (os.clock() - t0) / CARGA)
				A.pose(u, if llena then "bala" else "tarascada")
				u.proxima = os.clock() + 0.5
				if not A.esperar(u, 0.12) then return end
				local v = A.objetivo(u, u.f.alcance + 2, 100)
				A.sonido("morder", u, 0.6)
				if not v then return ESPERA end
				if not llena then
					local m = MORDIDA[n]
					A.danar(u, v, m[1] + (m[2] - m[1]) * k, "MORDIDA CARGADA", { empuje = 0 })
					return ESPERA
				end
				A.sonido("aguijon", u, 0.6)
				A.fxPropio(u, "lanza", { modelo = u.modelo, victima = v.modelo })
				A.fx("estallido", { pos = A.pos(v), color = { DOLOR, Color3.fromRGB(240, 225, 190) }, n = 14, tam = 0.45 * A.escala(u), fuerza = 22, dura = 0.45 })
				A.danar(u, v, PIQUETE[n], "¡BALA!", { empuje = 0 })
				if A.viva(v) then clavar(A, u, v, n) end
				return ESPERA
			end },
	},
}
