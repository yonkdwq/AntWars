-- Eciton burchellii: caza en manada. Da la señal y las de al lado arrancan con ella.
local MARFIL, CREMA, SOMBRA, CAFE, OSCURO, NARANJA, GARFIO = 0xEBD3A2, 0xF6E7C4, 0xC79A62, 0x4B2617, 0x2E1710, 0x9A4F22, 0x4A1D0E
local POLVO = Color3.fromRGB(226, 190, 130)
-- por forma: Soldado, Major, Supermajor
local CUANTAS = { 2, 3, 4 } -- aliadas a las que les alcanza
local RADIO, RAPIDEZ, DURA = 26, 0.2, 3 -- studs, fracción de velocidad y segundos. No se acumula

-- Cuatro castas, como en la hormiga real: obrera oscura de pinzas cortas, porteadora zancuda con hoz (Soldado)
-- y las que en la vida real llaman soldado, de cabeza enorme y garfios (Major y Supermajor). `crece` agranda la cabeza junto con sus bisagras.
local function variante(i)
	local soldado = i >= 3 -- las de los garfios
	local ancho = ({ 0.82, 0.92, 1.08, 1.22 })[i]
	local zancada = ({ 0.88, 1.08, 1.04, 1.1 })[i]
	local grueso = ({ 0.17, 0.2, 0.235, 0.275 })[i]
	local panza = ({ 0.8, 0.9, 1, 1.12 })[i]
	local lomo = ({ 0x4B2617, 0x5E2F1A, 0x733A1E, 0x7A3E20 })[i]
	local vientre = ({ 0x3A1C12, 0x7A3D1C, NARANJA, NARANJA })[i]
	local lista = {}
	local function caja(grupo, w, h, d, x, y, z, color, par, rx, ry)
		table.insert(lista, { grupo, "caja", w, h, d, x, y, z, color, esp = par, rx = rx, ry = ry })
	end
	local function vara(grupo, a, b, grosor, color)
		table.insert(lista, { grupo, "linea", a[1], a[2], a[3], b[1], b[2], b[3], grosor, color, esp = true })
	end
	-- cadena de varas que se adelgaza. puntos = { { x, y, z, grosor, color }, … }
	local function curva(grupo, puntos)
		for n = 1, #puntos - 1 do vara(grupo, puntos[n], puntos[n + 1], puntos[n][4], puntos[n][5]) end
	end
	local T, H, J = "Torax", "Cabeza", "MandibulaD"

	-- tórax largo y delgado, de corredora
	caja(T, 0.76 * ancho, 0.68, 1.9, 0, 1.68, 0, CAFE)
	caja(T, 0.98 * ancho, 0.66, 0.86, 0, 1.86, -0.6, lomo, false, -7)
	caja(T, 0.62 * ancho, 0.18, 0.7, 0, 2.21, -0.56, ({ 0x5C3020, 0x74401F, 0x935028, 0x9C562B })[i], false, -7)
	caja(T, 0.68 * ancho, 0.3, 0.62, 0, 1.98, 0.2, lomo, false, 6)
	caja(T, 0.7 * ancho, 0.58, 0.6, 0, 1.62, 0.82, OSCURO, false, 14)
	caja(T, 0.44 * ancho, 0.42, 0.52, 0, 1.78, -1.16, OSCURO)
	caja(T, 0.1, 0.24, 0.12, 0.2 * ancho, 1.98, 1.04, lomo, true, 32) -- dos espinas cortas atrás
	-- cintura de dos nudos
	caja(T, 0.42 * ancho, 0.58, 0.3, 0, 1.64, 1.32, lomo)
	caja(T, 0.5 * ancho, 0.5, 0.32, 0, 1.6, 1.69, OSCURO)

	if soldado then
		-- cabeza en forma de corazón: los dos lóbulos de atrás son el músculo de los garfios. La Major es dorada; la Supermajor, de marfil
		local cara, brillo, boca = ({ 0xDDB06C, MARFIL })[i - 2], ({ 0xEFCB8E, CREMA })[i - 2], ({ 0xB07A40, SOMBRA })[i - 2]
		caja(H, 1.36, 0.96, 1.18, 0, 1.84, -1.95, cara)
		caja(H, 1.56, 0.7, 0.84, 0, 1.87, -1.8, cara)
		caja(H, 0.68, 0.88, 0.7, 0.42, 1.97, -1.46, cara, true, 6)
		caja(H, 0.54, 0.14, 0.92, 0.33, 2.41, -1.66, brillo, true, 5)
		caja(H, 0.94, 0.18, 0.56, 0, 2.27, -2.24, brillo, false, -16)
		caja(H, 0.1, 0.06, 0.9, 0, 2.34, -1.66, boca)
		caja(H, 1.02, 0.42, 0.26, 0, 1.6, -2.56, boca)
		caja(H, 0.62, 0.2, 0.18, 0, 1.36, -2.62, 0x7A3A1C)
		caja(H, 0.1, 0.3, 0.2, 0.13, 2.02, -2.55, boca, true)
		caja(H, 0.44, 0.5, 0.42, 0.5, 1.53, -2.5, 0x7A3A1C, true)
		caja(H, 0.06, 0.14, 0.14, 0.77, 2.0, -2.0, 0x120A08, true) -- el ojo es apenas un punto
		-- garfios: salen hacia afuera, bajan y la punta regresa hacia la cara, como anzuelo
		curva(J, {
			{ 0.5, 1.55, -2.5, 0.35, 0x8A3C1E },
			{ 0.98, 1.62, -2.92, 0.33, 0x7A3218 },
			{ 1.22, 1.62, -3.48, 0.3, 0x672812 },
			{ 1.26, 1.52, -4.06, 0.265, 0x54200F },
			{ 1.1, 1.38, -4.58, 0.225, GARFIO },
			{ 0.76, 1.26, -4.92, 0.18, 0x3A150B },
			{ 0.36, 1.2, -4.96, 0.13, 0x2A0E07 },
			{ 0.12, 1.22, -4.7, 0.075, 0x1E0A06 },
			{ 0.08, 1.26, -4.42 },
		})
		if i == 4 then
			-- la más grande: lóbulos más altos, quijada ancha y una cresta a lo largo del garfio
			caja(H, 0.42, 0.14, 0.52, 0.35, 2.52, -1.52, 0xFFF6DF, true, 5)
			caja(H, 0.24, 0.42, 0.5, 0.72, 1.62, -2.12, SOMBRA, true)
			curva(J, {
				{ 0.92, 1.79, -2.86, 0.15, 0xB5552B },
				{ 1.22, 1.79, -3.48, 0.13, 0x9C4522 },
				{ 1.26, 1.67, -4.02 },
			})
		end
	else
		-- cabeza angosta y larga; la porteadora ya empieza a aclararse
		local cara, frente, boca = ({ 0x55291A, 0xA8622E })[i], ({ 0x6B3622, 0xC98445 })[i], ({ 0x3A1C12, 0x7A3D1C })[i]
		caja(H, 1.16, 0.9, 1.28, 0, 1.82, -1.88, cara)
		caja(H, ({ 1.3, 1.44 })[i], 0.66, 0.8, 0, 1.84, -1.88, cara)
		caja(H, 0.84, 0.18, 0.94, 0, 2.29, -1.86, frente)
		caja(H, 0.44, 0.6, 0.36, 0.34, 1.9, -1.32, cara, true)
		caja(H, 0.94, 0.42, 0.26, 0, 1.6, -2.54, boca)
		caja(H, 0.09, 0.3, 0.2, 0.13, 2.0, -2.52, boca, true)
		caja(H, 0.06, 0.13, 0.13, ({ 0.64, 0.71 })[i], 2.02, -2.06, 0x120A08, true)
		if i == 2 then
			-- hoz mediana con un diente: con ella carga las presas
			caja(H, 0.38, 0.42, 0.3, 0.48, 1.56, -2.48, boca, true)
			curva(J, {
				{ 0.5, 1.55, -2.5, 0.3, 0x7A3218 },
				{ 0.84, 1.58, -2.98, 0.26, 0x6B2A14 },
				{ 0.86, 1.52, -3.5, 0.22, GARFIO },
				{ 0.58, 1.44, -3.9, 0.17, 0x35130A },
				{ 0.18, 1.42, -4.02 },
			})
			vara(J, { 0.8, 1.52, -3.3 }, { 0.5, 1.5, -3.42 }, 0.13, 0x35130A)
		else
			-- pinzas cortas y anchas, de trabajo
			curva(J, {
				{ 0.5, 1.55, -2.5, 0.27, 0x7A3218 },
				{ 0.6, 1.55, -2.9, 0.23, GARFIO },
				{ 0.36, 1.5, -3.26, 0.17, 0x35130A },
				{ 0.1, 1.48, -3.36 },
			})
			vara(J, { 0.52, 1.52, -2.94 }, { 0.24, 1.5, -3.04 }, 0.13, 0x35130A)
		end
	end
	-- antenas: salen juntas, al centro de la cara
	curva("AntenaD", {
		{ 0.24, 2.1, -2.5, 0.15, NARANJA },
		{ 0.92, 2.72, -2.72, 0.125, NARANJA },
		{ 1.36, 2.42, -3.5, 0.14, 0xB9672F },
		{ 1.42, 2.22, -3.86 },
	})

	-- abdomen angosto y anillado
	caja("Gaster", 0.88 * panza, 0.8, 0.5, 0, 1.6, 2.02, vientre)
	caja("Gaster", 1.2 * panza, 1.08, 0.96, 0, 1.68, 2.6, vientre)
	caja("Gaster", 1.24 * panza, 1.12, 0.12, 0, 1.68, 2.32, OSCURO)
	caja("Gaster", 0.82 * panza, 0.16, 0.6, 0, 2.24, 2.68, ({ 0x55291A, 0x96502A, 0xB9672F, 0xB9672F })[i])
	caja("Cola", 1.06 * panza, 0.94, 0.62, 0, 1.68, 3.32, vientre)
	caja("Cola", 1.1 * panza, 0.98, 0.1, 0, 1.68, 3.1, OSCURO)
	caja("Cola", 0.94 * panza, 0.84, 0.08, 0, 1.67, 3.65, OSCURO)
	caja("Cola", 0.7 * panza, 0.62, 0.4, 0, 1.64, 3.8, vientre)
	table.insert(lista, { "Cola", "linea", 0, 1.6, 3.95, 0, 1.5, 4.3, 0.12, 0x1E0A06 })

	-- patas larguísimas que acaban en gancho: con ellos se cuelgan unas de otras
	for n, p in { { -0.6, 1.5, 2.62, -1.5, 2.45, -2.6 }, { 0.05, 1.72, 2.68, 0, 2.9, 0.1 }, { 0.7, 1.52, 2.72, 1.7, 2.5, 3.05 } } do
		local grupo, dir = "PataD" .. n, n - 2
		local cadera = { 0.32 * ancho, 1.56, p[1] }
		local rodilla = { p[2] * zancada, p[3], p[4] * zancada }
		local tobillo = { p[5] * zancada, 0.34, p[6] * zancada }
		local pie = { tobillo[1] + 0.34, 0.09, tobillo[3] + dir * 0.36 }
		vara(grupo, cadera, rodilla, grueso, lomo)
		vara(grupo, rodilla, tobillo, grueso * 0.68, if i == 1 then 0x7A3D1C else NARANJA)
		vara(grupo, tobillo, pie, 0.11, OSCURO)
	end
	return lista
end
local formas = { variante(1), variante(2), variante(3), variante(4) }

return {
	nombre = "Hormiga legionaria", cientifico = "Eciton burchellii", rol = "Apoyo",
	lema = "¡Todas juntas, ya!",
	real = "No construye nido: miles de obreras se enganchan de las patas y forman un vivaque vivo que protege a la reina. También hacen puentes con sus cuerpos para que las demás pasen. Cazan en un frente enorme con forma de abanico, y las soldado tienen mandíbulas como garfios.",
	stats = { vida = 0.85, dano = 0.84, velocidad = 1.1, alcance = 1.15 },
	crece = { Cabeza = { 0.8, 1.05, 1.2, 1.38 }, Mandibula = { 0.9, 1, 1.08, 1.18 } },
	articulaciones = {
		Cabeza = { 0, 1.8, -1.2 }, Gaster = { 0, 1.55, 1.75 }, Cola = { 0, 1.65, 3.05 },
		MandibulaD = { 0.5, 1.55, -2.5 }, AntenaD = { 0.24, 2.1, -2.5 },
	},
	modelo = formas[2],
	modelosPorForma = formas,
	poses = {
		-- se alza sobre las patas de atrás con los garfios abiertos y los cierra de golpe al dar la señal (0.3 = carga)
		senal = { { 0 },
			{ 0.2, Cuerpo = { 0, 0.75, 0.6, 27, 0, 0 }, Cabeza = { 14, 0, 0 }, Mandibulas = 48, Gaster = { -8, 0, 0 }, Antenas = { 30, 0, 0 }, Patas1 = { 20, 0, 24 }, Patas2 = { -14, 0, -16 }, Patas3 = { -20, 0, -2 } },
			{ 0.3, Cuerpo = { 0, -0.15, -0.9, -6, 0, 0 }, Cabeza = { 4, 0, 0 }, Mandibulas = -6, Gaster = { -10, 0, 0 }, Antenas = { -10, 0, 0 }, Patas1 = { 6, 0, 5 }, Patas2 = { 6, 0, 2 }, Patas3 = { 6, 0, 2 } },
			{ 0.42, Cuerpo = { 0, -0.05, -0.5, -2, 0, 0 }, Mandibulas = 10, Patas1 = { 2, 0, 0 }, Patas3 = { 2, 0, 0 } },
			{ 0.7 } },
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
