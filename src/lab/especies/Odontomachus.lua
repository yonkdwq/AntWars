-- Mandíbula trampa: brinca con las pinzas abiertas a 180 grados y las cierra en la primera que encuentre.
local CAFE, ROJIZO, NEGRO, AMBAR = 0x4A2418, 0x6E3420, 0x24130F, 0xA8692F
local PINZA, PUNTA, BRILLO = 0x8E4A24, 0x3A1B12, 0x8A4A30
local MARFIL = Color3.fromRGB(240, 225, 195)

-- el brinco, por forma: Soldado, Major, Supermajor
local LARGO, TARDA = { 17, 19, 21 }, 0.45 -- studs hacia donde miras y segundos en el aire
local DANO, LANZA = { 28, 38, 50 }, { 44, 48, 52 }
local ATINA, FALLA = 6, 4 -- segundos de recarga
local ESTRELLA = 25 -- extra de la Supermajor si la estrella contra un muro

-- la primera enemiga en el camino entre "antes" y las puntas de las pinzas. Mira todo el tramo: en un brinco se avanza mucho entre una revisión y otra
local function enCamino(A, u, antes, dir)
	local s, pos = A.escala(u), A.pos(u)
	local largo = math.max(0, A.plano(pos - antes):Dot(dir)) + 3.6 * s
	local mejor, cerca
	for _, v in A.enemigos(u, pos, largo + 3 * s) do
		local d = A.pos(v) - antes
		local avance = A.plano(d):Dot(dir)
		local lado = (A.plano(d) - dir * avance).Magnitude
		if avance > 0 and avance < largo + A.radio(v) and lado < 1.6 * s + A.radio(v) and math.abs(d.Y) < 6 * s and (not cerca or avance < cerca) then
			mejor, cerca = v, avance
		end
	end
	return mejor
end

-- solo la Supermajor: si la que aventó pega contra un muro, le duele otra vez
local function estrellar(A, u, v, dir)
	task.spawn(function()
		for _ = 1, 9 do
			task.wait(0.05)
			if not A.viva(v) then return end
			if A.muro(v, dir, 1.5 + 2.4 * A.escala(v)) then
				A.fx("polvo", { pos = A.pos(v) + dir * 2, n = 14, fuerza = 20 })
				A.sonido("caida", v, 0.6)
				A.danar(u, v, ESTRELLA, "ESTRELLADA", { empuje = 0 })
				return
			end
		end
	end)
end

return {
	nombre = "Hormiga de mandíbula trampa", cientifico = "Odontomachus bauri", rol = "Cazadora",
	lema = "Brinca, chasquea y te manda a volar.",
	real = "Abre las mandíbulas 180 grados y las deja trabadas; unos pelitos largos son el gatillo. Se cierran a más de 100 km/h, en menos de un milisegundo. Si las cierra contra el piso o contra una intrusa, sale disparada por los aires y así escapa.",
	stats = { vida = 0.95, dano = 1.08, velocidad = 1.15, alcance = 1.1 },
	padres = { Gatillo = "Cabeza" },
	crece = { Cabeza = { 0.94, 1, 1.06, 1.12 }, Mandibula = { 0.92, 1, 1.08, 1.16 } },
	articulaciones = {
		Cabeza = { 0, 1.75, -1.2 }, Gaster = { 0, 1.55, 1.75 }, Cola = { 0, 1.62, 3.1 },
		MandibulaD = { 0.2, 1.62, -3.2 }, AntenaD = { 0.3, 2.05, -2.85 },
	},
	modelo = {
		-- tórax delgado y largo, con el pronoto abombado
		{ "Torax", "caja", 0.78, 0.7, 2.0, 0, 1.62, 0, CAFE },
		{ "Torax", "caja", 0.94, 0.74, 0.86, 0, 1.8, -0.62, ROJIZO, rx = -10 },
		{ "Torax", "caja", 0.6, 0.4, 0.84, 0, 1.96, 0.22, ROJIZO, rx = 6 },
		{ "Torax", "caja", 0.62, 0.5, 0.6, 0, 1.78, 0.86, CAFE, rx = 14 },
		{ "Torax", "caja", 0.4, 0.4, 0.6, 0, 1.72, -1.2, NEGRO },
		-- pecíolo: un cono que termina en espina, rasgo de Odontomachus
		{ "Torax", "caja", 0.28, 0.28, 0.9, 0, 1.44, 1.35, NEGRO },
		{ "Torax", "caja", 0.5, 0.66, 0.4, 0, 1.76, 1.42, ROJIZO },
		{ "Torax", "caja", 0.32, 0.4, 0.28, 0, 2.2, 1.46, CAFE },
		{ "Torax", "linea", 0, 2.3, 1.46, 0, 2.72, 1.62, 0.13, NEGRO },
		-- cabeza larga: angosta atrás, ancha donde van los ojos y con un surco en medio
		{ "Cabeza", "caja", 0.98, 0.74, 1.3, 0, 1.76, -1.9, ROJIZO },
		{ "Cabeza", "caja", 0.36, 0.6, 0.5, 0.32, 1.8, -1.36, CAFE, esp = true },
		{ "Cabeza", "caja", 1.3, 0.82, 0.84, 0, 1.76, -2.56, ROJIZO },
		{ "Cabeza", "caja", 0.42, 0.14, 1.5, 0.27, 2.19, -2.2, BRILLO, esp = true },
		{ "Cabeza", "caja", 0.1, 0.1, 1.6, 0, 2.15, -2.1, NEGRO },
		{ "Cabeza", "caja", 0.92, 0.6, 0.36, 0, 1.66, -3.08, CAFE },
		{ "Cabeza", "caja", 0.24, 0.36, 0.4, 0.68, 1.96, -2.72, 0x0B0807, esp = true },
		{ "Cabeza", "caja", 0.08, 0.1, 0.12, 0.79, 2.06, -2.8, 0xD8C8B0, esp = true },
		-- pelitos gatillo
		{ "Gatillo", "linea", 0.07, 1.36, -3.2, 0.12, 1.24, -4.5, 0.05, 0xE8C890, esp = true },
		-- pinzas larguísimas, juntas al centro, con dientes doblados en la punta
		{ "MandibulaD", "caja", 0.3, 0.34, 0.34, 0.21, 1.62, -3.3, PUNTA, esp = true },
		{ "MandibulaD", "linea", 0.21, 1.62, -3.3, 0.36, 1.64, -4.4, 0.25, PINZA, esp = true },
		{ "MandibulaD", "linea", 0.36, 1.64, -4.4, 0.34, 1.6, -5.5, 0.22, PINZA, esp = true },
		{ "MandibulaD", "linea", 0.34, 1.6, -5.5, 0.07, 1.5, -5.68, 0.18, PUNTA, esp = true },
		{ "MandibulaD", "linea", 0.34, 1.68, -5.3, 0.1, 1.74, -5.36, 0.14, PUNTA, esp = true },
		{ "MandibulaD", "linea", 0.33, 1.62, -4.9, 0.17, 1.62, -4.94, 0.1, PUNTA, esp = true },
		{ "MandibulaD", "linea", 0.33, 1.63, -4.55, 0.19, 1.63, -4.58, 0.09, PUNTA, esp = true },
		-- antenas largas y delgadas
		{ "AntenaD", "linea", 0.3, 2.05, -2.85, 1.15, 2.95, -3.2, 0.12, AMBAR, esp = true },
		{ "AntenaD", "linea", 1.15, 2.95, -3.2, 1.75, 2.45, -4.7, 0.1, AMBAR, esp = true },
		-- abdomen angosto y brillante, con aguijón
		{ "Gaster", "caja", 0.9, 0.86, 0.5, 0, 1.62, 1.95, CAFE },
		{ "Gaster", "caja", 1.28, 1.14, 1.0, 0, 1.7, 2.6, NEGRO },
		{ "Gaster", "caja", 0.86, 0.12, 0.8, 0, 2.31, 2.56, ROJIZO },
		{ "Gaster", "caja", 1.3, 1.16, 0.1, 0, 1.7, 3.06, BRILLO },
		{ "Cola", "caja", 1.14, 1.0, 0.72, 0, 1.68, 3.46, NEGRO },
		{ "Cola", "caja", 0.74, 0.66, 0.4, 0, 1.64, 3.96, CAFE },
		{ "Cola", "linea", 0, 1.6, 4.1, 0, 1.5, 4.62, 0.12, 0xC98A4A },
		-- patas muy largas: es corredora
		{ "PataD1", "linea", 0.36, 1.5, -0.6, 1.55, 2.6, -1.4, 0.24, ROJIZO, esp = true },
		{ "PataD1", "linea", 1.55, 2.6, -1.4, 2.35, 0.55, -2.5, 0.16, AMBAR, esp = true },
		{ "PataD1", "linea", 2.35, 0.55, -2.5, 2.65, 0.1, -2.95, 0.12, AMBAR, esp = true },
		{ "PataD2", "linea", 0.36, 1.5, 0.05, 1.8, 2.65, 0.05, 0.24, ROJIZO, esp = true },
		{ "PataD2", "linea", 1.8, 2.65, 0.05, 2.75, 0.55, 0.15, 0.16, AMBAR, esp = true },
		{ "PataD2", "linea", 2.75, 0.55, 0.15, 3.15, 0.1, 0.2, 0.12, AMBAR, esp = true },
		{ "PataD3", "linea", 0.36, 1.5, 0.65, 1.6, 2.75, 1.6, 0.24, ROJIZO, esp = true },
		{ "PataD3", "linea", 1.6, 2.75, 1.6, 2.5, 0.55, 3.0, 0.16, AMBAR, esp = true },
		{ "PataD3", "linea", 2.5, 0.55, 3.0, 2.8, 0.1, 3.5, 0.12, AMBAR, esp = true },
	},
	poses = {
		-- se agacha, abre todo y así vuela
		brinco = { mantiene = true, { 0 }, { 0.12, Cuerpo = { 0, -0.45, 0.6, 5, 0, 0 }, Mandibulas = 60 }, { 0.22, Cuerpo = { 0, 0, 0, 14, 0, 0 }, Cabeza = { 6, 0, 0 }, Mandibulas = 90, Antenas = { 30, 0, 0 }, Patas3 = { 25, 0, 0 } }, { 0.6, Cuerpo = { 0, 0, 0, -8, 0, 0 }, Cabeza = { 8, 0, 0 }, Mandibulas = 90, Antenas = { 45, 0, 0 }, Patas3 = { 10, 0, 0 } } },
		cerron = { { 0, Mandibulas = 90 }, { 0.04, Mandibulas = -3, Cuerpo = { 0, 0, -0.9, -8, 0, 0 }, Cabeza = { -8, 0, 0 } }, { 0.15, Cuerpo = { 0, 0.5, 0.8, 16, 0, 0 }, Cabeza = { 16, 0, 0 }, Antenas = { 40, 0, 0 }, Patas1 = { 20, 0, 0 } }, { 0.5 } },
	},
	fx = {
		-- las dos pinzas barren el aire y chocan en medio
		chasquido = function(C, p)
			local r = C.raiz(p.modelo)
			if not r then return end
			local s = p.modelo:GetAttribute("Escala") or 1
			local base = r.CFrame * CFrame.new(0, 0.15 * s, -3.2 * s)
			for lado = -1, 1, 2 do
				for i = 1, 7 do
					local a = lado * math.rad(88 - i * 12)
					local q = C.pieza({ Size = Vector3.new(0.5, 0.1, 0.9) * s, Color = Color3.fromRGB(240, 225, 195), Transparency = 0.75 - i * 0.07, CFrame = base * CFrame.Angles(0, -a, 0) * CFrame.new(0, 0, -2.3 * s) }, 0.24)
					C.tween(q, 0.22, { Transparency = 1, Size = Vector3.new(0.7, 0.03, 0.2) * s })
				end
			end
			local punta = (base * CFrame.new(0, 0, -2.6 * s)).Position
			for i = 1, 8 do
				local a = i / 8 * math.pi * 2
				local d = r.CFrame:VectorToWorldSpace(Vector3.new(math.cos(a), math.sin(a), 0))
				local q = C.pieza({ Size = Vector3.new(0.14, 0.14, 1) * s, Color = Color3.new(1, 1, 1), CFrame = CFrame.lookAt(punta + d * 0.4 * s, punta + d * 3 * s) }, 0.2)
				C.tween(q, 0.18, { CFrame = q.CFrame * CFrame.new(0, 0, -2 * s), Size = Vector3.new(0.04, 0.04, 0.3) * s, Transparency = 0.6 })
			end
			C.temblar(p.fuerza or 1, punta)
		end,
	},
	habilidades = {
		{ nombre = "Brinco de mandíbula", texto = "Un brinco hacia donde miras, con las pinzas abiertas. Si encuentra a una enemiga, se cierran: 28 / 38 / 50 y la avienta (solo a una). Recarga 6 s si atina y 4 s si falla. La Supermajor hace 25 más si la estrella contra un muro.",
			espera = ATINA, carga = 0.12, ocupa = 0.8, mueve = true, pose = "brinco", rango = 17,
			aviso = function(A, u) A.sonido("aguijon", u, 0.6) end,
			usar = function(A, u, n)
				local presa
				local serie = u.serie
				A.ocupar(u, TARDA + 0.1)
				A.fx("polvo", { pos = A.pies(u), n = 8 })
				A.sonido("cavar", u, 1.4)
				local dir, antes = A.mira(u), A.pos(u)
				A.colar(u, true) -- no se queda parada encima de nadie; los muros sí la paran
				A.saltar(u, A.frente(u, LARGO[n]), TARDA)
				A.durante(u, TARDA + 0.08, 0.03, function()
					presa = enCamino(A, u, antes, dir)
					antes = A.pos(u)
					return presa ~= nil or A.presa(u)
				end)
				if u.serie == serie and not u.agarre then A.separar(u) end
				if not A.viva(u) or u.serie ~= serie then return end
				if not presa or A.presa(u) then
					A.pose(u, nil)
					return FALLA
				end
				A.mover(u, dir * -16 - Vector3.new(0, 12, 0), 0.2) -- el chasquido la echa para atrás, como a las de verdad
				A.pose(u, "cerron")
				A.fxPropio(u, "chasquido", { modelo = u.modelo, fuerza = 1.2 })
				A.sonido("morder", u, 0.5)
				A.sonido("golpe", presa, 0.6)
				A.fx("estallido", { pos = A.pos(presa), color = MARFIL, n = 10, fuerza = 26, tam = 0.4 })
				A.danar(u, presa, DANO[n], "¡CHASQUIDO!", { empuje = 0 })
				if A.aventar(u, presa, dir, LANZA[n], 26, 0.35) and n == 3 then estrellar(A, u, presa, dir) end
				return ATINA
			end },
	},
}
