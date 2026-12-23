-- Hormiga bala: mantienes el botón para cargar la mandíbula; a carga máxima además pica, y el dolor regresa en punzadas.
local TINTO, RUBI, NEGRO, CARBON, CAFE = 0x4A1E16, 0x6B2C1E, 0x1E1211, 0x2F1A17, 0x5A3024
local PELO, OJO, BRILLO = 0xC9A06A, 0x0C0909, 0xA39A92
local VINO, UNA, CLARO, FILO = 0x86382A, 0x8E4A2A, 0xB5683A, 0xD08A50 -- mandíbulas más claras que la cabeza, para que se noten
local MIEL, HUESO = 0xE0912F, 0xFFE3AE -- aguijón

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

-- Cuatro cuerpos: no es la misma hormiga inflada. De obrera a Supermajor crecen sobre todo la cabeza, las mandíbulas y el aguijón.
-- Las bisagras de mandíbulas, antenas y patas salen del primer punto de su primera línea, así cada forma tiene las suyas.
local function variante(i)
	local torax = ({ 0.8, 1, 1.12, 1.24 })[i] -- anchos
	local cara, alto = ({ 0.78, 1, 1.2, 1.42 })[i], ({ 0.9, 1, 1.08, 1.18 })[i] -- cabeza: ancho y alto
	local panza = ({ 0.78, 1, 1.1, 1.24 })[i]
	local pata = ({ 0.2, 0.28, 0.34, 0.42 })[i] -- gruesos
	local g = ({ 0.23, 0.35, 0.45, 0.58 })[i]
	local largo = ({ 0.95, 1.3, 1.55, 1.9 })[i] -- mandíbula
	local pua, fila = ({ 1, 1.35, 1.6, 1.95 })[i], ({ 0.16, 0.25, 0.32, 0.42 })[i] -- aguijón: largo y grueso
	local lista = {}
	local function caja(grupo, w, h, d, x, y, z, color, par, rx, ry)
		table.insert(lista, { grupo, "caja", w, h, d, x, y, z, color, esp = par, rx = rx, ry = ry })
	end
	local function vara(grupo, x, y, z, u, v, w, t, color, sola)
		table.insert(lista, { grupo, "linea", x, y, z, u, v, w, t, color, esp = not sola })
	end
	local T, H, J, S = "Torax", "Cabeza", "MandibulaD", "Aguijon"

	-- tórax macizo, con los dos cuernitos de los hombros
	caja(T, 0.92 * torax, 0.84, 1.8, 0, 1.68, 0, TINTO)
	caja(T, 1.2 * torax, 0.86, 0.9, 0, 1.84, -0.56, RUBI, false, 6)
	caja(T, 0.74 * torax, 0.34, 0.84, 0, 2.17, 0.14, CARBON)
	caja(T, 0.88 * torax, 0.72, 0.6, 0, 1.76, 0.72, RUBI, false, 14)
	caja(T, 0.54, 0.5, 0.5, 0, 1.78, -1.08, NEGRO)
	local cuerno = ({ 0.2, 0.36, 0.5, 0.66 })[i]
	vara(T, 0.42 * torax, 2.18, -0.72, 0.42 * torax + cuerno * 0.62, 2.18 + cuerno, -0.76 - cuerno * 0.5, 0.17 + 0.03 * i, CARBON)
	if i >= 3 then caja(T, 0.3, 0.2, 0.74, 0.36 * torax, 2.29, -0.5, VINO, true, 6) end
	-- un solo nudo, alto y echado hacia adelante
	caja(T, 0.34, 0.34, 0.8, 0, 1.48, 1.42, NEGRO)
	caja(T, 0.68 * torax, 0.92, 0.44, 0, 1.84, 1.42, RUBI, false, -10)
	caja(T, 0.46 * torax, 0.2, 0.3, 0, 2.34, 1.31, CARBON, false, -10)

	-- cabeza cuadrada; en las grandes salen dos lóbulos atrás, que son los músculos de morder
	caja(H, 1.26 * cara, 0.98 * alto, 1.2, 0, 1.8, -1.84, TINTO)
	caja(H, 1.38 * cara, 0.74 * alto, 0.62, 0, 1.86, -1.66, CARBON)
	caja(H, 0.32 * cara, 0.22, 1.02, 0, 1.83 + 0.49 * alto, -1.8, CARBON)
	caja(H, 0.2, 0.24, 0.98, 0.42 * cara, 1.84 + 0.49 * alto, -1.86, VINO, true)
	caja(H, 0.96 * cara, 0.5, 0.36, 0, 1.6, -2.5, CAFE)
	caja(H, 0.24, 0.36, 0.38, 0.65 * cara, 2, -2.12, OJO, true)
	caja(H, 0.06, 0.12, 0.12, 0.65 * cara + 0.11, 2.1, -2.2, BRILLO, true)
	if i >= 3 then caja(H, 0.54 * cara, 0.8 * alto, 0.52, 0.4 * cara, 2.02, -1.3, RUBI, true) end
	if i == 4 then
		caja(H, 0.4, 0.5, 0.8, 0.66 * cara, 1.56, -1.74, VINO, true) -- quijadas
		caja(H, 0.5 * cara, 0.16, 0.46, 0, 1.92 + 0.49 * alto, -1.42, RUBI)
	end

	-- mandíbulas: salen hacia afuera, doblan y cierran en punta, con dientes por dentro
	local bx, z0 = 0.36 * cara, -2.52
	local ex, ez = bx + 0.3 * g + 0.16, z0 - largo * 0.52
	local px, pz = 0.09, z0 - largo
	vara(J, bx, 1.52, z0, ex, 1.47, ez, g * 1.12, UNA)
	vara(J, ex, 1.47, ez, px + 0.12, 1.42, pz + 0.14, g * 0.86, CLARO)
	vara(J, px + 0.16, 1.42, pz + 0.18, px, 1.4, pz, g * 0.5, NEGRO)
	vara(J, bx + 0.04, 1.54 + g * 0.5, z0 - 0.1, ex, 1.48 + g * 0.52, ez, g * 0.5, FILO)
	for n = 1, ({ 1, 2, 3, 3 })[i] do -- dientes sobre el borde de adentro
		local k = 0.02 + n * 0.24
		local x, z = ex + (px - ex) * k, ez + (pz - ez) * k
		vara(J, x - g * 0.2, 1.43, z + g * 0.12, x - g * 0.72, 1.41, z + g * 0.5, g * 0.3, NEGRO)
	end

	-- antenas
	vara("AntenaD", 0.36 * cara, 2.16, -2.34, 0.36 * cara + 0.92, 2.86, -2.62, 0.13 + 0.01 * i, TINTO)
	vara("AntenaD", 0.36 * cara + 0.92, 2.86, -2.62, 0.36 * cara + 1.28, 2.4, -3.8, 0.12, CAFE)

	-- abdomen de tonel, con la cintura después del primer anillo
	caja("Gaster", 1.14 * panza, 1.06, 0.74, 0, 1.72, 2.26, RUBI)
	caja("Gaster", 0.98 * panza, 0.9, 0.24, 0, 1.72, 2.7, CAFE)
	caja("Gaster", 1.48 * panza, 1.32, 0.64, 0, 1.78, 3.02, NEGRO)
	caja("Gaster", 1.06 * panza, 0.2, 0.52, 0, 2.46, 3.02, CARBON)
	if i == 4 then -- placas encimadas
		caja("Gaster", 1.2 * panza, 0.24, 0.3, 0, 2.5, 2.84, RUBI, false, 10)
		caja("Cola", 1.06 * panza, 0.22, 0.3, 0, 2.4, 3.6, RUBI, false, -10)
	end
	if i >= 3 then caja("Gaster", 0.72 * panza, 0.18, 0.5, 0, 2.29, 2.26, VINO) end
	caja("Cola", 1.38 * panza, 1.24, 0.1, 0, 1.76, 3.37, CAFE)
	caja("Cola", 1.32 * panza, 1.2, 0.6, 0, 1.76, 3.66, TINTO)
	caja("Cola", 0.94 * panza, 0.86, 0.5, 0, 1.68, 4.12, NEGRO)
	caja("Cola", 0.26 + fila, 0.24 + fila, 0.36, 0, 1.6, 4.44, CAFE)
	-- aguijón: a la vista siempre, y al cargar sale lo que falta
	local a = 4.05
	vara(S, 0, 1.6, a, 0, 1.58, a + 0.5 + pua * 0.45, fila, MIEL, true)
	vara(S, 0, 1.58, a + 0.5 + pua * 0.42, 0, 1.48, a + 0.5 + pua * 0.78, fila * 0.72, HUESO, true)
	vara(S, 0, 1.48, a + 0.5 + pua * 0.76, 0, 1.36, a + 0.5 + pua * 1.04, fila * 0.42, HUESO, true)
	if i >= 3 then caja(S, fila * 1.35, fila * 1.35, 0.14, 0, 1.58, a + 0.5 + pua * 0.36, CAFE) end

	-- pelos dorados parados
	vara(T, 0.24, 2.28, 0.3, 0.34, 2.68, 0.36, 0.05, PELO)
	vara(H, 0.24, 2.36, -1.56, 0.34, 2.78, -1.46, 0.05, PELO)
	vara("Gaster", 0.45, 2.48, 2.92, 0.58, 2.9, 2.98, 0.05, PELO)
	vara("Gaster", 0.74, 2, 3.1, 1.12, 2.24, 3.2, 0.05, PELO)
	vara("Cola", 0.4, 2.3, 3.7, 0.5, 2.7, 3.86, 0.05, PELO)
	vara("Cola", 0.64 * panza, 1.9, 3.8, 1.12, 2.1, 4, 0.05, PELO)

	-- patas: delgadas en la obrera, columnas en la Supermajor
	local k = 0.8 + 0.2 * torax
	for n, p in { { -0.6, 1.6, 2.45, -1.25, 2.4, -2.3 }, { 0.05, 1.75, 2.5, 0.08, 2.75, 0.2 }, { 0.62, 1.6, 2.6, 1.5, 2.45, 2.95 } } do
		local grupo = "PataD" .. n
		vara(grupo, 0.42 * torax, 1.5, p[1], p[2] * k, p[3], p[4], pata * 1.1, TINTO)
		vara(grupo, p[2] * k, p[3], p[4], p[5] * k, 0.16, p[6], pata * 0.72, CAFE)
		vara(grupo, p[5] * k, 0.13, p[6], p[5] * k + 0.3, 0.1, p[6] + (n - 2) * 0.32, 0.15, NEGRO)
	end
	return lista
end
local formas = { variante(1), variante(2), variante(3), variante(4) }

-- carga llena: levanta el pecho, pinzas abiertas de par en par, y el abdomen doblado por debajo con el aguijón apuntando al frente
local function llena(t, tiembla)
	return { t, Cuerpo = { 0.05 * tiembla, 1.2, 0.45, 30, 0, 1.5 * tiembla }, Cabeza = { -16, 0, 0 }, Mandibulas = 62 + 2 * tiembla, Antenas = { 26, 0, 0 },
		Patas1 = { 16, 0, 6 }, Patas2 = { -15, -16, -34 }, Patas3 = { -10, -11, 1 },
		Gaster = { 106, 0, 0 }, Cola = { 52, 0, 0 }, Aguijon = { 0, 0, 0.5, 0, 0, 0 } }
end
local LLENA = llena(0, 0)
local function cargando()
	local p = {
		mantiene = true, entra = 0.1,
		{ 0 },
		-- primero levanta el pecho y luego mete el abdomen de un latigazo; el aguijón va guardado para no rascar el piso
		{ 0.6, Cuerpo = { 0, 1.2, 0.4, 30, 0, 0 }, Cabeza = { -16, 0, 0 }, Mandibulas = 26, Antenas = { 14, 0, 0 }, Patas1 = { 8, 0, 2 }, Patas2 = { -15, -16, -34 }, Patas3 = { -10, -11, 1 },
			Gaster = { -22, 0, 0 }, Cola = { 24, 0, 0 }, Aguijon = { 0, 0, -0.8, 0, 0, 0 } },
		{ 0.8, Cuerpo = { 0, 1.3, 0.4, 33, 0, 0 }, Cabeza = { -18, 0, 0 }, Mandibulas = 34, Antenas = { 18, 0, 0 }, Patas1 = { 12, 0, 4 }, Patas2 = { -27, -25, -39 }, Patas3 = { -16, -22, -3 },
			Gaster = { 104, 0, 0 }, Cola = { 62, 0, 0 }, Aguijon = { 0, 0, -0.8, 0, 0, 0 } },
		{ 1.3, Cuerpo = { 0, 1.2, 0.45, 30, 0, 0 }, Cabeza = { -16, 0, 0 }, Mandibulas = 54, Antenas = { 24, 0, 0 }, Patas1 = { 16, 0, 6 }, Patas2 = { -15, -16, -34 }, Patas3 = { -10, -11, 1 },
			Gaster = { 106, 0, 0 }, Cola = { 56, 0, 0 }, Aguijon = { 0, 0, -0.6, 0, 0, 0 } },
		llena(1.5, 0), -- CARGA: sale el aguijón
	}
	for k = 1, 28 do table.insert(p, llena(1.5 + k * 0.075, if k % 2 == 0 then 1 else -1)) end -- aguanta temblando
	return p
end
return {
	nombre = "Hormiga bala", cientifico = "Paraponera clavata", rol = "Cazadora",
	lema = "Aprieta, aguanta… y clávale la bala.",
	real = "Vive en las selvas de Centro y Sudamérica. Su piquete es de los más dolorosos que se conocen: el dolor llega en oleadas y puede durar un día. Cuando la molestan frota partes de su cuerpo y chilla, y ese aviso se alcanza a oír.",
	stats = { vida = 1.22, dano = 1.2, velocidad = 0.92, espera = 1.2, escala = 1.08 },
	padres = { Aguijon = "Cola" },
	articulaciones = { Cabeza = { 0, 1.8, -1.2 }, Gaster = { 0, 1.6, 1.85 }, Cola = { 0, 1.75, 3.1 } },
	modelo = formas[2],
	modelosPorForma = formas,

	poses = {
		cargando = cargando(),
		-- se le va encima, la prensa con las mandíbulas y le clava el aguijón por debajo (pega a los 0.12 s); luego lo hunde y bombea
		bala = {
			entra = 0.04,
			LLENA,
			{ 0.05, Cuerpo = { 0, 1.3, 0, 33, 0, 0 }, Cabeza = { -10, 0, 0 }, Mandibulas = 68, Antenas = { 30, 0, 0 }, Patas1 = { 28, 0, 0 }, Patas2 = { -27, -25, -39 }, Patas3 = { -16, -22, -3 }, Gaster = { 98, 0, 0 }, Cola = { 46, 0, 0 }, Aguijon = { 0, 0, 0.3, 0, 0, 0 } },
			{ 0.12, Cuerpo = { 0, 1.3, -1.2, 34, 0, 0 }, Cabeza = { -30, 0, 0 }, Mandibulas = 0, Antenas = { 42, 0, 0 }, Patas1 = { 30, 0, 0 }, Patas2 = { -43, -33, -50 }, Patas3 = { -17, -22, -3 }, Gaster = { 108, 0, 0 }, Cola = { 46, 0, 0 }, Aguijon = { 0, 0, 0.6, 0, 0, 0 } },
			{ 0.22, Cuerpo = { 0, 1.2, -1.4, 31, 0, 0 }, Cabeza = { -28, 0, 0 }, Mandibulas = 0, Antenas = { 36, 0, 0 }, Patas1 = { 14, 0, 0 }, Patas2 = { -43, -34, -47 }, Patas3 = { -16, -22, -3 }, Gaster = { 114, 0, 0 }, Cola = { 52, 0, 0 }, Aguijon = { 0, 0, 0.25, 0, 0, 0 } },
			{ 0.4, Cuerpo = { 0, 1.3, -1.2, 34, 0, 0 }, Cabeza = { -30, 0, 0 }, Mandibulas = 0, Antenas = { 34, 0, 0 }, Patas1 = { 18, 0, 0 }, Patas2 = { -43, -33, -50 }, Patas3 = { -17, -22, -3 }, Gaster = { 108, 0, 0 }, Cola = { 48, 0, 0 }, Aguijon = { 0, 0, 0.5, 0, 0, 0 } },
			{ 0.46, Cuerpo = { 0, 1.3, -0.8, 34, 0, 0 }, Cabeza = { -20, 0, 0 }, Mandibulas = 10, Antenas = { 26, 0, 0 }, Patas1 = { 14, 0, 0 }, Patas2 = { -27, -25, -39 }, Patas3 = { -16, -22, -3 }, Gaster = { 104, 0, 0 }, Cola = { 62, 0, 0 }, Aguijon = { 0, 0, -0.8, 0, 0, 0 } },
			{ 0.6, Cuerpo = { 0, 1.2, -0.2, 30, 0, 0 }, Cabeza = { -14, 0, 0 }, Mandibulas = 12, Patas1 = { 8, 0, 2 }, Patas2 = { -15, -16, -34 }, Patas3 = { -10, -11, 1 }, Gaster = { -22, 0, 0 }, Cola = { 24, 0, 0 }, Aguijon = { 0, 0, -0.8, 0, 0, 0 } },
			{ 0.85 },
		},
		-- soltó antes: puro mordisco, sin sacar el aguijón
		tarascada = {
			entra = 0.05,
			{ 0, Cuerpo = { 0, 0.1, 0.3, 5, 0, 0 }, Mandibulas = 45 },
			{ 0.1, Cuerpo = { 0, -0.1, -1.1, -7, 0, 0 }, Cabeza = { -6, 0, 0 }, Mandibulas = 0, Antenas = { 25, 0, 0 }, Patas1 = { -2, -17, 9 }, Patas2 = { -8, -13, -3 }, Patas3 = { 0, -14, -10 } },
			{ 0.18, Cuerpo = { 0, 0, -0.8, 3, 0, 0 }, Cabeza = { 6, 0, 0 }, Mandibulas = 0 },
			{ 0.42 },
		},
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
