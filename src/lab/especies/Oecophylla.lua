-- Hormiga tejedora: arbórea, zancuda y naranja con el abdomen verde. Frena enemigas con la seda de sus larvas.
local NARANJA, CLARO, QUEMADO, PUNTA = 0xD9782C, 0xEDA552, 0xA8501D, 0x3A170B
local VERDE, LIMA, MUSGO, OJO = 0x79B23A, 0xC3DB72, 0x4E8428, 0x140D0A
local CREMA, HUESO, AMBAR = 0xF3E8C8, 0xE2D2A4, 0xB9803F
local SEDA = Color3.fromRGB(245, 243, 230)
-- por forma: Soldado, Major, Supermajor
local DANO, LENTA = { 14, 20, 28 }, { 2, 2.5, 3 } -- y segundos que la deja lenta
local FRENO = 0.5 -- cuánto le baja la velocidad (0.5 = camina a la mitad)
local REPITE, FRENO_REPITE = 4, 0.25 -- si otra seda le cae antes de que pasen estos segundos libre, solo la frena esto
local ALCANCE, VELOCIDAD, GROSOR = 38, 85, 1.4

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

return {
	nombre = "Hormiga tejedora", cientifico = "Oecophylla smaragdina", rol = "Control",
	lema = "Un hilo de seda en las patas y caminas a la mitad.",
	real = "Vive en los árboles, dentro de hojas vivas. Las obreras se agarran de la cintura unas a otras y hacen cadenas para doblar la hoja. Luego la cosen moviendo a sus larvas de un lado a otro, porque solo ellas sueltan seda.",
	stats = { vida = 0.96, dano = 1.04, velocidad = 1.15, alcance = 1.1, escala = 0.98 },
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
	poses = {
		-- mueve a la larva de lado a lado, como lanzadera, y suelta la puntada
		tejer = { { 0 }, { 0.1, Cabeza = { 4, 30, 0 }, Larva = { 0, 20, 0 }, Cuerpo = { 0, 0.15, 0.2, 6, 0, 0 }, Mandibulas = 6 },
			{ 0.21, Cabeza = { 4, -30, 0 }, Larva = { 0, -20, 0 }, Cuerpo = { 0, 0.2, 0.3, 8, 0, 0 }, Mandibulas = 6 },
			{ 0.34, Cabeza = { 26, 12, 0 }, Larva = { 20, 0, 0 }, Cuerpo = { 0, 0.4, 0.8, 16, 0, 0 }, Patas1 = { 28, 0, 0 }, Gaster = { -25, 0, 0 } },
			{ 0.45, Cabeza = { -14, 0, 0 }, Larva = { -10, 0, 0 }, Cuerpo = { 0, -0.2, -1.0, -8, 0, 0 }, Gaster = { 12, 0, 0 } }, { 0.85 } },
	},
	habilidades = {
		{ nombre = "Seda", texto = "Saca una larva y dispara un hilo recto, de alcance medio: 14 / 20 / 28, y deja a la primera que toque caminando a la mitad de velocidad por 2 / 2.5 / 3 s. No la paraliza: puede moverse, morder y usar su habilidad.",
			espera = 8, carga = 0.45, pose = "tejer", rango = 33,
			aviso = function(A, u)
				sacarLarva(A, u)
				A.sonido("alas", u, 1.4)
			end,
			usar = function(A, u, n)
				local e = A.escala(u)
				local desde = A.pos(u) + A.mira(u) * 3 * e + Vector3.new(0, 0.3 * e, 0)
				A.sonido("siseo", u, 2.4)
				A.tirar(u, { desde = desde, dir = A.mira(u), g = 0, vel = VELOCIDAD, radio = GROSOR, dura = ALCANCE / VELOCIDAD, color = SEDA, tam = 0.45 + 0.1 * e, rastro = true,
					alPegar = function(v)
						A.fxPropio(u, "hebra", { a = u.modelo, b = v.modelo })
						A.sonido("alas", v, 1.9)
						A.danar(u, v, DANO[n], "SEDA", { empuje = 0 })
						-- a la reina y a los pulgones, que no caminan, no hay qué frenarles
						local repetida = os.clock() < (v.mem.seda or 0)
						if v.fija or not A.estado(v, "lenta", LENTA[n], if repetida then FRENO_REPITE else FRENO, u) then return end
						v.mem.seda = os.clock() + LENTA[n] + REPITE
						A.fxPropio(u, "madeja", { modelo = v.modelo, dura = LENTA[n] })
					end })
			end },
	},
	fx = {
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
		-- hilos de seda enredados en las patas: van con ella mientras camina lenta
		madeja = function(C, p)
			local s = p.modelo and p.modelo:GetAttribute("Escala") or 1
			for i = 1, 3 do
				local q = C.pieza({ Size = Vector3.new(1.9, 0.16, 0.16) * s, Color = SEDA })
				C.cuadros(p.dura, function(k)
					local r = C.raiz(p.modelo)
					-- se acaba antes si algo le quitó lo lenta
					if not r or (k > 0.1 and not (p.modelo:GetAttribute("Estados") or ""):find("lenta")) then error("ya no") end
					local abre = math.min(1, k * 8)
					q.Size = Vector3.new(3.6 * abre + 0.05, 0.16, 0.16) * s
					q.CFrame = r.CFrame * CFrame.new(0, (i * 0.12 - 0.85) * s, (i - 2) * 1.1 * s) * CFrame.Angles(0, math.rad(i * 25 - 50), math.rad(i % 2 * 24 - 12))
					q.Transparency = math.max(0, k * 5 - 4)
				end, function() q:Destroy() end)
			end
		end,
	},
}
