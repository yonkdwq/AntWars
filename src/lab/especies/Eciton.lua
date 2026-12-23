-- Eciton burchellii: caza en manada. Da la señal y las de al lado arrancan con ella.
local MARFIL, CREMA, SOMBRA, CAFE, OSCURO, NARANJA, GARFIO = 0xEBD3A2, 0xF6E7C4, 0xC79A62, 0x4B2617, 0x2E1710, 0x9A4F22, 0x4A1D0E
local POLVO = Color3.fromRGB(226, 190, 130)
-- por forma: Soldado, Major, Supermajor
local CUANTAS = { 2, 3, 4 } -- aliadas a las que les alcanza
local RADIO, RAPIDEZ, DURA = 26, 0.2, 3 -- studs, fracción de velocidad y segundos. No se acumula

return {
	nombre = "Hormiga legionaria", cientifico = "Eciton burchellii", rol = "Apoyo",
	lema = "¡Todas juntas, ya!",
	real = "No construye nido: miles de obreras se enganchan de las patas y forman un vivaque vivo que protege a la reina. También hacen puentes con sus cuerpos para que las demás pasen. Cazan en un frente enorme con forma de abanico, y las soldado tienen mandíbulas como garfios.",
	stats = { vida = 0.85, dano = 0.84, velocidad = 1.1, alcance = 1.15 },
	crece = { Cabeza = { 0.68, 1.05, 1.2, 1.36 }, Mandibula = { 0.42, 1, 1.05, 1.1 } },
	articulaciones = {
		Cabeza = { 0, 1.8, -1.2 }, Gaster = { 0, 1.55, 1.75 }, Cola = { 0, 1.65, 3.05 },
		MandibulaD = { 0.5, 1.55, -2.5 }, AntenaD = { 0.3, 2.15, -2.35 },
	},
	modelo = {
		-- tórax largo y delgado, de corredora
		{ "Torax", "caja", 0.78, 0.7, 1.9, 0, 1.68, 0, CAFE },
		{ "Torax", "caja", 0.92, 0.62, 0.8, 0, 1.86, -0.62, CAFE, rx = -6 },
		{ "Torax", "caja", 0.62, 0.2, 1.3, 0, 2.08, -0.25, 0x63351F },
		{ "Torax", "caja", 0.66, 0.6, 0.6, 0, 1.6, 0.85, OSCURO, rx = 14 },
		{ "Torax", "caja", 0.42, 0.4, 0.5, 0, 1.78, -1.15, OSCURO },
		-- cintura de dos nudos
		{ "Torax", "caja", 0.44, 0.56, 0.32, 0, 1.6, 1.32, CAFE },
		{ "Torax", "caja", 0.5, 0.5, 0.3, 0, 1.6, 1.68, OSCURO },
		-- cabeza clara, enorme y lisa
		{ "Cabeza", "caja", 1.36, 1.0, 1.24, 0, 1.86, -1.92, MARFIL },
		{ "Cabeza", "caja", 1.56, 0.76, 0.76, 0, 1.92, -1.76, MARFIL },
		{ "Cabeza", "caja", 0.98, 0.24, 0.96, 0, 2.36, -1.88, CREMA },
		{ "Cabeza", "caja", 0.5, 0.62, 0.34, 0.42, 1.96, -1.3, MARFIL, esp = true },
		{ "Cabeza", "caja", 1.0, 0.42, 0.24, 0, 1.6, -2.58, SOMBRA },
		{ "Cabeza", "caja", 0.44, 0.46, 0.32, 0.5, 1.56, -2.52, 0x7A3A1C, esp = true },
		{ "Cabeza", "caja", 0.1, 0.13, 0.13, 0.76, 2.1, -2.02, 0x120A08, esp = true }, -- el ojo es apenas un punto
		-- garfios larguísimos: salen, bajan y regresan
		{ "MandibulaD", "linea", 0.5, 1.55, -2.5, 1.06, 1.6, -3.1, 0.3, GARFIO, esp = true },
		{ "MandibulaD", "linea", 1.06, 1.6, -3.1, 1.2, 1.5, -3.95, 0.26, GARFIO, esp = true },
		{ "MandibulaD", "linea", 1.2, 1.5, -3.95, 0.86, 1.32, -4.7, 0.22, 0x35130A, esp = true },
		{ "MandibulaD", "linea", 0.86, 1.32, -4.7, 0.3, 1.28, -4.98, 0.18, 0x35130A, esp = true },
		{ "MandibulaD", "linea", 0.3, 1.28, -4.98, 0.08, 1.36, -4.66, 0.13, 0x1E0A06, esp = true },
		{ "AntenaD", "linea", 0.3, 2.15, -2.35, 1.0, 2.75, -2.55, 0.15, NARANJA, esp = true },
		{ "AntenaD", "linea", 1.0, 2.75, -2.55, 1.35, 2.35, -3.55, 0.12, NARANJA, esp = true },
		-- abdomen angosto, naranja oscuro
		{ "Gaster", "caja", 0.9, 0.8, 0.5, 0, 1.6, 2.0, NARANJA },
		{ "Gaster", "caja", 1.22, 1.08, 0.95, 0, 1.68, 2.6, NARANJA },
		{ "Gaster", "caja", 1.26, 1.12, 0.12, 0, 1.68, 2.32, CAFE },
		{ "Gaster", "caja", 0.84, 0.16, 0.8, 0, 2.24, 2.62, 0xB9672F },
		{ "Cola", "caja", 1.08, 0.94, 0.62, 0, 1.68, 3.3, NARANJA },
		{ "Cola", "caja", 1.12, 0.98, 0.1, 0, 1.68, 3.08, CAFE },
		{ "Cola", "caja", 0.7, 0.6, 0.4, 0, 1.64, 3.74, CAFE },
		{ "Cola", "linea", 0, 1.6, 3.9, 0, 1.5, 4.25, 0.12, 0x1E0A06 },
		-- patas larguísimas
		{ "PataD1", "linea", 0.36, 1.6, -0.6, 1.6, 2.65, -1.5, 0.22, CAFE, esp = true },
		{ "PataD1", "linea", 1.6, 2.65, -1.5, 2.6, 0.1, -2.7, 0.14, NARANJA, esp = true },
		{ "PataD2", "linea", 0.36, 1.6, 0.05, 1.8, 2.7, 0.0, 0.22, CAFE, esp = true },
		{ "PataD2", "linea", 1.8, 2.7, 0.0, 3.0, 0.1, 0.1, 0.14, NARANJA, esp = true },
		{ "PataD3", "linea", 0.36, 1.55, 0.7, 1.6, 2.75, 1.7, 0.22, CAFE, esp = true },
		{ "PataD3", "linea", 1.6, 2.75, 1.7, 2.7, 0.1, 3.2, 0.14, NARANJA, esp = true },
	},
	poses = {
		-- se alza abriendo los garfios y los azota hacia el frente
		senal = { { 0 }, { 0.22, Cuerpo = { 0, 0.8, 0.5, 28, 0, 0 }, Cabeza = { 18, 0, 0 }, Mandibulas = 55, Patas1 = { 35, 0, 0 }, Antenas = { 30, 0, 0 } }, { 0.36, Cuerpo = { 0, -0.2, -0.9, -8, 0, 0 }, Cabeza = { -8, 0, 0 }, Mandibulas = 0 }, { 0.7 } },
	},
	habilidades = {
		{ nombre = "Arremetida en manada", texto = "Da la señal y las 2 / 3 / 4 aliadas más cercanas corren 20 % más rápido durante 3 s. No se acumula con otra legionaria. A ella no le toca: es para el equipo.",
			espera = 12, carga = 0.3, pose = "senal", rango = 30,
			cuando = function(A, u) return #A.aliadas(u, A.pos(u), RADIO) >= 1 end,
			aviso = function(A, u) A.sonido("alerta", u, 1.7) end,
			usar = function(A, u, n)
				local van = 0
				for _, v in A.aliadas(u, A.pos(u), RADIO) do
					if van >= CUANTAS[n] then break end
					if not v.fija and not A.tiene(v, "rapida") then
						van += 1
						A.estado(v, "rapida", DURA, RAPIDEZ, u)
						A.fx("lazo", { a = u.modelo, b = v.modelo, color = POLVO, grosor = 0.25, dura = 0.35 })
						A.fx("aura", { modelo = v.modelo, color = POLVO, n = 8, dura = 0.6 })
					end
				end
				if van == 0 then
					A.texto(u, "No hay aliadas cerca", POLVO)
					return false
				end
				A.fx("anillo", { pos = A.pies(u), radio = RADIO * 0.5, color = POLVO, neon = false, dura = 0.4 })
				A.sonido("romper", u, 1.4)
			end },
	},
}
