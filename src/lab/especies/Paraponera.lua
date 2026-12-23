-- Hormiga bala: un solo piquete (Q) cuyo dolor regresa en oleadas, y un chillido (F) que las despierta.
local TINTO, RUBI, NEGRO, CARBON, CAFE = 0x4A1E16, 0x6B2C1E, 0x1E1211, 0x2F1A17, 0x5A3024
local PELO, UNA, OJO, BRILLO = 0xC9A06A, 0x8E5A38, 0x0C0909, 0x7E7470

local DOLOR = Color3.fromRGB(235, 70, 45)
local CADA = { 2.5, 3, 3.5, 3.5 } -- segundos entre oleada y oleada
local CUANTO = { 0.7, 1, 1.4, 1.8 } -- cada una duele más que la anterior

-- el dolor de v: vive en su memoria, así se borra si renace. Se acaba si la limpian ("bala" es un estado malo)
local function clavar(A, u, v, base, oleadas)
	A.MALOS.bala = true
	local total = 1
	for i = 1, oleadas do total += CADA[i] end
	if not A.estado(v, "bala", total, 1, u) then return end
	local d = { sig = os.clock() + CADA[1] }
	v.mem.bala = d
	task.spawn(function()
		for i = 1, oleadas do
			if i > 1 then d.sig = os.clock() + CADA[i] end
			local aviso = false
			while os.clock() < d.sig do
				task.wait(0.1)
				if v.mem.bala ~= d or not A.viva(v) or not A.tiene(v, "bala") then return end
				if not aviso and d.sig - os.clock() < 0.6 then
					aviso = true
					A.fxPropio(u, "punzada", { modelo = v.modelo })
				end
			end
			if v.mem.bala ~= d or not A.viva(v) then return end
			A.fxPropio(u, "espasmo", { modelo = v.modelo, k = i })
			A.sonido("herida", v, 0.8 + i * 0.15)
			A.danar(u, v, base * CUANTO[i], "OLEADA " .. i, { empuje = 0, perfora = true })
			if not A.viva(v) then return end
			A.estado(v, "lenta", 0.8, 0.75, u) -- se retuerce
			A.estado(v, "debil", 1.6, 0.3, u)
		end
		if v.mem.bala == d then
			v.mem.bala = nil
			A.quitar(v, "bala")
		end
	end)
end
local function adolorida(A, v)
	return if v.mem and v.mem.bala and A.tiene(v, "bala") then v.mem.bala else nil
end

return {
	nombre = "Hormiga bala", cientifico = "Paraponera clavata", rol = "Cazadora",
	lema = "Un piquete. El dolor regresa cuando ya lo habías olvidado.",
	real = "Vive en las selvas de Centro y Sudamérica. Su piquete es de los más dolorosos que se conocen: el dolor llega en oleadas y puede durar un día. Cuando la molestan frota partes de su cuerpo y chilla, y ese aviso se alcanza a oír.",
	stats = { vida = 1.15, dano = 1.12, velocidad = 0.92, espera = 1.2, escala = 1.08 },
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

	pasiva = { nombre = "Donde más duele", texto = "Cada mordida a una enemiga que ya picó le adelanta 1 s la siguiente oleada de dolor." },
	alMorder = function(A, u, v)
		local d = adolorida(A, v)
		if d then d.sig -= 1 end
	end,

	poses = {
		-- se abraza a la presa, sube el cuerpo y mete el abdomen por debajo como lanza
		bala = {
			{ 0 },
			{ 0.3, Cuerpo = { 0, 1.2, 0.8, 26, 0, 0 }, Cabeza = { -18, 0, 0 }, Mandibulas = 40, Patas1 = { 35, 0, 0 }, Antenas = { 35, 0, 0 }, Gaster = { 28, 0, 0 }, Cola = { -20, 0, 0 } },
			{ 0.42, Cuerpo = { 0, 1.3, -1.3, 42, 0, 0 }, Cabeza = { -34, 0, 0 }, Mandibulas = 0, Patas1 = { 20, 0, 0 }, Antenas = { 35, 0, 0 }, Gaster = { 92, 0, 0 }, Cola = { 55, 0, 0 } },
			{ 0.66, Cuerpo = { 0, 1.2, -1.1, 40, 0, 0 }, Cabeza = { -32, 0, 0 }, Mandibulas = 0, Patas1 = { 20, 0, 0 }, Antenas = { 35, 0, 0 }, Gaster = { 98, 0, 0 }, Cola = { 60, 0, 0 } },
			{ 1.0 },
		},
		-- se afianza y frota el abdomen contra la cintura, rapidísimo; luego suelta el chillido
		chillido = {
			{ 0 },
			{ 0.1, Cuerpo = { 0, -0.3, 0.3, -4, 0, 0 }, Gaster = { -22, 0, 0 }, Mandibulas = 12 },
			{ 0.17, Cuerpo = { 0, -0.3, 0.3, -4, 0, 0 }, Gaster = { 6, 0, 0 }, Mandibulas = 12 },
			{ 0.24, Cuerpo = { 0, -0.3, 0.3, -4, 0, 0 }, Gaster = { -24, 0, 0 }, Mandibulas = 18 },
			{ 0.31, Cuerpo = { 0, -0.3, 0.3, -4, 0, 0 }, Gaster = { 6, 0, 0 }, Mandibulas = 18 },
			{ 0.38, Cuerpo = { 0, -0.3, 0.3, -4, 0, 0 }, Gaster = { -26, 0, 0 }, Mandibulas = 24 },
			{ 0.45, Cuerpo = { 0, -0.3, 0.3, -4, 0, 0 }, Gaster = { 6, 0, 0 }, Mandibulas = 24 },
			{ 0.58, Cuerpo = { 0, 0.9, -0.3, 24, 0, 0 }, Cabeza = { 8, 0, 0 }, Gaster = { -30, 0, 0 }, Mandibulas = 50, Patas1 = { 30, 0, 0 }, Antenas = { 45, 0, 0 } },
			{ 0.95, Cuerpo = { 0, 0.9, -0.3, 22, 0, 0 }, Cabeza = { 8, 0, 0 }, Gaster = { -20, 0, 0 }, Mandibulas = 50, Patas1 = { 30, 0, 0 }, Antenas = { 45, 0, 0 } },
			{ 1.25 },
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
		-- frotar: polvito y rayitas que vibran en la cintura
		frotar = function(C, p)
			for i = 0, 5 do
				task.delay(i * 0.08, function()
					local r = C.raiz(p.modelo)
					if not r then return end
					local s = p.modelo:GetAttribute("Escala") or 1
					for _, lado in { -1, 1 } do
						local q = C.pieza({ Size = Vector3.new(0.08, 0.5, 0.08) * s, Color = Color3.fromRGB(235, 205, 150), CFrame = r.CFrame * CFrame.new(lado * 0.7 * s, 1.0 * s, 1.7 * s) * CFrame.Angles(0, 0, -lado * 0.5) }, 0.2)
						C.tween(q, 0.18, { CFrame = q.CFrame * CFrame.new(lado * 0.9 * s, 0.7 * s, 0), Transparency = 1 })
					end
					C.sonido("siseo", r.Position, 2 + i * 0.12)
				end)
			end
		end,
		-- el sonido se ve como arcos de aire que empujan el polvo
		onda = function(C, p)
			for v = 0, 2 do
				task.delay(v * 0.11, function()
					C.efectos.anillo({ pos = p.pos, radio = p.radio * (1 - v * 0.12), color = Color3.fromRGB(225, 200, 160), neon = false, dura = 0.42, alto = 0.6, tam = 0.45 })
				end)
			end
			C.efectos.estallido({ pos = p.pos, color = Color3.fromRGB(150, 125, 95), n = 12, fuerza = 24, tam = 0.6, dura = 0.6 })
			C.temblar(1, p.pos)
		end,
	},

	habilidades = {
		{ nombre = "Piquete bala", texto = "Se abraza a una enemiga y la pica: 14 / 19 / 26 de daño. El dolor regresa 3 veces, a los 2.5, 5.5 y 9 s, cada vez más fuerte (la última pega 10 / 14 / 18), y la deja lenta y débil un momento. Si la limpian, se acaba.",
			espera = 9, carga = 0.42, pose = "bala", rango = 7,
			cuando = function(A, u) return u.blanco ~= nil and not adolorida(A, u.blanco) end,
			aviso = function(A, u) A.sonido("siseo", u, 2.3) end,
			usar = function(A, u, n)
				local v = A.objetivo(u, u.f.alcance + 2.5, 100)
				if not v then
					A.embestir(u, 4, 0.12)
					return false
				end
				A.jalar(u, A.pos(v), 0.1, A.radio(v) + 2.6 * A.escala(u))
				A.sonido("aguijon", u, 0.6)
				A.fx("estallido", { pos = A.pos(v), color = { DOLOR, Color3.fromRGB(240, 225, 190) }, n = 12, tam = 0.45 * A.escala(u), fuerza = 20, dura = 0.45 })
				A.danar(u, v, ({ 14, 19, 26 })[n], "¡BALA!", { empuje = 0 })
				if A.viva(v) then
					A.estado(v, "enredada", 0.5, 1, u)
					local avisada = u.mem.chillo and os.clock() < u.mem.chillo
					u.mem.chillo = nil
					clavar(A, u, v, ({ 7, 10, 13 })[n], if avisada then 4 else 3)
				end
				return true
			end },
		{ nombre = "Chillido", texto = "Frota el cuerpo y chilla: las enemigas a 15 / 18 pasos se echan para atrás (10 / 16 de daño). A las que ya picó les despierta la siguiente oleada en ese instante. Su próximo piquete trae una oleada más.",
			espera = 15, carga = 0.55, pose = "chillido", rango = 12,
			aviso = function(A, u, n)
				A.fxPropio(u, "frotar", { modelo = u.modelo })
				A.fx("aviso", { pos = A.pies(u), radio = ({ 0, 15, 18 })[n], dura = 0.55, color = Color3.fromRGB(225, 170, 100) })
			end,
			usar = function(A, u, n)
				local r = ({ 0, 15, 18 })[n]
				A.fxPropio(u, "onda", { pos = A.pies(u), radio = r })
				A.sonido("siseo", u, 2.6)
				A.sonido("alas", u, 2.2)
				u.mem.chillo = os.clock() + 7
				for _, v in A.enemigos(u, A.pos(u), r) do
					A.danar(u, v, ({ 0, 10, 16 })[n], "CHILLIDO", { empuje = 0 })
					if A.viva(v) then
						local d = adolorida(A, v)
						if d then d.sig = math.min(d.sig, os.clock() + 0.25) end
						-- no salen volando: retroceden aunque no quieran
						if not A.tiene(v, "firme") and not A.tiene(v, "inmune") then
							local lejos = A.plano(A.pos(v) - A.pos(u))
							lejos = if lejos.Magnitude > 0.1 then lejos.Unit else A.mira(u)
							A.mover(v, lejos * 30 / math.sqrt(A.escala(v)), 0.6)
						end
					end
				end
				return true
			end },
	},
}
