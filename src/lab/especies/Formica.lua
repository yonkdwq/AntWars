-- Hormiga roja de los bosques: artillería. Se para, mete el abdomen entre las patas y tira un chorro de ácido recto.
local ROJO, ROJO2, LADRILLO, NEGRO = 0xB5432A, 0x96331F, 0x7A2A1B, 0x1B1716
local HUMO, PLATA, PATA, PELO = 0x2C2725, 0x4A4341, 0x4F241A, 0xC9B58A
local ACIDO = { Color3.fromRGB(232, 240, 150), Color3.fromRGB(205, 222, 90) }
-- el chorro, por forma: Soldado, Major, Supermajor. El alcance no crece: solo el daño y el grosor
local ALCANCE, VELOCIDAD = 54, 95
local DANO, GROSOR = { 36, 48, 62 }, { 1.1, 1.5, 2 }
local ESPERA, FRENO = 3.5, 0.35 -- segundos entre chorros, y velocidad que pierde al disparar
local QUEMA, QUEMA_DURA = 3, 2 -- vida por segundo y segundos

-- punta del abdomen cuando está de pie: abajo, entre las patas
local function boca(A, u)
	local s = A.escala(u)
	return A.pos(u) + A.mira(u) * 1.9 * s + Vector3.new(0, 0.2 * s, 0)
end

return {
	nombre = "Hormiga roja de los bosques", cientifico = "Formica rufa", rol = "Tiradora",
	lema = "Apunta bien y no dejes que se te acerquen.",
	real = "Hace montículos enormes de agujas de pino. Las obreras se asolean arriba y meten ese calor al nido. No tiene aguijón: si algo amenaza el montículo, muchas se paran, pasan el abdomen entre las patas y lanzan ácido fórmico al aire.",
	stats = { vida = 0.92, dano = 0.65, velocidad = 1.05 },
	lejos = 41,
	crece = { Cabeza = { 0.94, 1, 1.05, 1.1 }, Gaster = { 0.95, 1, 1.05, 1.1 } },
	articulaciones = {
		Cabeza = { 0, 1.78, -1.15 }, Gaster = { 0, 1.6, 1.4 }, Cola = { 0, 1.7, 2.95 },
		MandibulaD = { 0.32, 1.48, -2.42 }, AntenaD = { 0.26, 2.05, -2.2 },
	},
	modelo = {
		-- tórax rojo con cintura marcada: joroba, hundido y joroba
		{ "Torax", "caja", 0.86, 0.7, 1.0, 0, 1.64, -0.35, ROJO2 },
		{ "Torax", "caja", 1.04, 0.6, 0.76, 0, 1.86, -0.6, ROJO, rx = -10 },
		{ "Torax", "caja", 0.8, 0.22, 0.5, 0, 2.16, -0.62, ROJO, rx = -10 },
		{ "Torax", "caja", 0.42, 0.1, 0.44, 0, 2.27, -0.6, NEGRO, rx = -10 },
		{ "Torax", "caja", 0.6, 0.5, 0.44, 0, 1.66, 0.2, LADRILLO },
		{ "Torax", "caja", 0.8, 0.66, 0.7, 0, 1.68, 0.64, ROJO, rx = 14 },
		{ "Torax", "caja", 0.56, 0.2, 0.44, 0, 2.02, 0.56, ROJO, rx = 14 },
		{ "Torax", "caja", 0.38, 0.38, 0.42, 0, 1.74, -1.1, LADRILLO },
		-- cintura: una sola escama parada
		{ "Torax", "caja", 0.28, 0.26, 0.56, 0, 1.44, 1.2, LADRILLO },
		{ "Torax", "caja", 0.64, 0.7, 0.2, 0, 1.76, 1.2, ROJO, rx = -6 },
		{ "Torax", "caja", 0.36, 0.2, 0.18, 0, 2.16, 1.22, ROJO2, rx = -6 },
		-- cabeza: mejillas rojas y frente oscura
		{ "Cabeza", "caja", 1.2, 0.7, 1.08, 0, 1.68, -1.84, ROJO },
		{ "Cabeza", "caja", 0.92, 0.66, 0.4, 0, 1.78, -1.28, LADRILLO },
		{ "Cabeza", "caja", 1.0, 0.4, 0.94, 0, 2.02, -1.76, NEGRO },
		{ "Cabeza", "caja", 0.7, 0.16, 0.66, 0, 2.27, -1.7, HUMO },
		{ "Cabeza", "caja", 0.34, 0.3, 0.1, 0, 1.9, -2.36, NEGRO },
		{ "Cabeza", "caja", 0.74, 0.4, 0.3, 0, 1.56, -2.44, ROJO2 },
		{ "Cabeza", "caja", 0.14, 0.34, 0.42, 0.56, 1.98, -1.8, 0x070606, esp = true },
		{ "MandibulaD", "linea", 0.32, 1.48, -2.45, 0.46, 1.42, -2.9, 0.22, LADRILLO, esp = true },
		{ "MandibulaD", "linea", 0.46, 1.42, -2.9, 0.1, 1.4, -3.16, 0.17, NEGRO, esp = true },
		{ "AntenaD", "linea", 0.26, 2.05, -2.25, 0.9, 2.75, -2.6, 0.12, ROJO2, esp = true },
		{ "AntenaD", "linea", 0.9, 2.75, -2.6, 1.05, 2.35, -3.6, 0.1, PATA, esp = true },
		-- abdomen redondo y ahumado, con brillo plateado de pelitos
		{ "Gaster", "caja", 0.9, 0.8, 0.3, 0, 1.68, 1.5, LADRILLO },
		{ "Gaster", "caja", 1.4, 1.16, 0.5, 0, 1.74, 1.78, NEGRO },
		{ "Gaster", "caja", 1.86, 1.36, 0.94, 0, 1.76, 2.4, NEGRO },
		{ "Gaster", "caja", 1.44, 1.72, 0.9, 0, 1.76, 2.38, HUMO },
		{ "Gaster", "caja", 1.9, 1.4, 0.09, 0, 1.76, 2.06, PLATA },
		{ "Gaster", "caja", 1.9, 1.4, 0.09, 0, 1.76, 2.56, PLATA },
		{ "Gaster", "caja", 0.8, 0.12, 0.6, 0, 2.66, 2.34, PLATA },
		{ "Cola", "caja", 1.56, 1.26, 0.5, 0, 1.74, 3.05, NEGRO },
		{ "Cola", "caja", 1.6, 1.3, 0.09, 0, 1.74, 3.06, PLATA },
		{ "Cola", "caja", 1.1, 0.9, 0.42, 0, 1.72, 3.45, HUMO },
		{ "Cola", "caja", 0.58, 0.5, 0.3, 0, 1.68, 3.78, NEGRO },
		-- boquilla del ácido con su corona de pelos
		{ "Cola", "caja", 0.26, 0.26, 0.26, 0, 1.66, 4.0, PELO },
		{ "Cola", "caja", 0.44, 0.08, 0.16, 0, 1.66, 4.04, PELO },
		{ "Cola", "caja", 0.08, 0.44, 0.16, 0, 1.66, 4.05, PELO },
		-- patas largas y delgadas
		{ "PataD1", "linea", 0.4, 1.5, -0.55, 1.45, 2.5, -1.35, 0.23, ROJO2, esp = true },
		{ "PataD1", "linea", 1.45, 2.5, -1.35, 2.2, 0.5, -2.3, 0.15, PATA, esp = true },
		{ "PataD1", "linea", 2.2, 0.5, -2.3, 2.4, 0.08, -2.75, 0.11, NEGRO, esp = true },
		{ "PataD2", "linea", 0.4, 1.5, 0.05, 1.6, 2.55, 0.05, 0.23, ROJO2, esp = true },
		{ "PataD2", "linea", 1.6, 2.55, 0.05, 2.55, 0.5, 0.2, 0.15, PATA, esp = true },
		{ "PataD2", "linea", 2.55, 0.5, 0.2, 2.95, 0.08, 0.3, 0.11, NEGRO, esp = true },
		{ "PataD3", "linea", 0.4, 1.5, 0.6, 1.5, 2.6, 1.5, 0.23, ROJO2, esp = true },
		{ "PataD3", "linea", 1.5, 2.6, 1.5, 2.35, 0.5, 2.8, 0.15, PATA, esp = true },
		{ "PataD3", "linea", 2.35, 0.5, 2.8, 2.6, 0.08, 3.25, 0.11, NEGRO, esp = true },
	},
	poses = {
		-- se agacha, se para de golpe con el abdomen al frente, retrocede por el disparo y baja
		chorro = {
			{ 0 },
			{ 0.16, Cuerpo = { 0, -0.45, 0.3, -7, 0, 0 }, Gaster = { 25, 0, 0 }, Antenas = { -30, 0, 0 } },
			{ 0.45, Cuerpo = { 0, 1.25, 0.5, 46, 0, 0 }, Gaster = { 118, 0, 0 }, Cola = { 26, 0, 0 }, Cabeza = { -34, 0, 0 }, Mandibulas = 38, Patas1 = { 30, 0, -12 }, Patas2 = { -18, 0, 0 }, Patas3 = { -42, 0, 0 } },
			{ 0.55, Cuerpo = { 0, 1.35, 1.0, 54, 0, 0 }, Gaster = { 104, 0, 0 }, Cola = { 10, 0, 0 }, Cabeza = { -38, 0, 0 }, Mandibulas = 48, Patas1 = { 45, 0, -16 }, Patas2 = { -22, 0, 0 }, Patas3 = { -50, 0, 0 } },
			{ 0.85, Cuerpo = { 0, 1.25, 0.6, 46, 0, 0 }, Gaster = { 118, 0, 0 }, Cola = { 26, 0, 0 }, Cabeza = { -34, 0, 0 }, Mandibulas = 30, Patas1 = { 30, 0, -12 }, Patas2 = { -18, 0, 0 }, Patas3 = { -42, 0, 0 } },
			{ 1.2 },
		},
	},
	habilidades = {
		{ nombre = "Chorro de ácido", texto = "Se para y tira un chorro recto hacia donde mira, hasta 54 pasos: 36 / 48 / 62 a la primera que toque, y quema 2 s. No pasa muros. Al crecer sale más grueso, no más lejos. Muerde flojo y aguanta poco: que no se te acerquen.",
			espera = ESPERA, carga = 0.45, pose = "chorro", rango = 44,
			aviso = function(A, u)
				A.estado(u, "pesada", 0.7, FRENO, u) -- más lenta, pero puede seguir caminando y girar para apuntar
				A.sonido("siseo", u, 1.9)
			end,
			usar = function(A, u, n)
				local s, g = A.escala(u), GROSOR[n]
				A.ocupar(u, 0.3)
				A.sonido("siseo", u, 1.2)
				A.tirar(u, { desde = boca(A, u), dir = A.mira(u), vel = VELOCIDAD, g = 0, radio = g, dura = ALCANCE / VELOCIDAD, color = ACIDO[1], tam = Vector3.new(g * 0.8, g * 0.8, 5 * s), rastro = true, neon = true,
					alPegar = function(v, pos)
						A.fx("estallido", { pos = pos, color = ACIDO, n = 12, fuerza = 18, tam = 0.55 })
						A.sonido("herida", pos, 1.6)
						A.danar(u, v, DANO[n], "ÁCIDO", { empuje = 0 })
						A.estado(v, "acido", QUEMA_DURA, QUEMA, u)
					end,
					alCaer = function(pos) A.fx("estallido", { pos = pos, color = ACIDO, n = 8, fuerza = 14, tam = 0.45 }) end })
			end },
	},
}
